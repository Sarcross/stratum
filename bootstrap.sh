#!/bin/sh
# Standalone Stratum bootstrapper. Keep the production entry point self-contained.
PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH
unset CURL_CA_BUNDLE SSL_CERT_FILE SSL_CERT_DIR
unset CDPATH ENV BASH_ENV TAR_OPTIONS GZIP APT_CONFIG DPKG_ROOT DPKG_ADMINDIR
readonly RELEASE_URL=https://github.com/Sarcross/stratum/releases/latest/download/stratum.tar.gz
readonly FAST_URL=https://raw.githubusercontent.com/ilikenwf/apt-fast/1f55b476b568f8589df8c040c2c1afd4a2384c4f/apt-fast
readonly FAST_DIGEST=4df71b8bba3d2553e3450833f6626560d5c5022e5866a6816b53f131c99904b2
readonly FAST_BINARY=/usr/local/bin/apt-fast
readonly FAST_CONFIG=/etc/apt-fast.conf
readonly FAST_CACHE=/var/cache/apt-fast-stratum
readonly REFRESH_INTERVAL=60

# Functions written as name() ( ... ) run in a subshell so their variables
# and traps stay private. Functions using braces share the caller's state.

# Preflight records the workspace for cleanup, even on partial failure.
workspace=
workspace_identity=

# The coordinator and signal handlers supervise both child processes.
helper=
framework=
interrupted=

# The entry point saves the mask. Each stage sets its diagnostic context.
original_mask=
stage=preflight

# detect_distribution supplies the host identity for APT and guest checks.
distribution=
origin=
codename=

# Only refresh_indexes marks the verified index list ready for reuse.
indexes_ready=no

# --- Diagnostics and process lifecycle ---

# Write a diagnostic for the current stage without changing standard output.
report() {
    printf 'bootstrap (%s): %s\n' "$stage" "$*" >&2
}

# Remember the pre-launch exit status ($2). Once setup.sh is running,
# forward the signal ($1) and let the framework decide its own exit status.
# shellcheck disable=SC2329
stop_requested() {
    interrupted=$2
    if [ -n "$framework" ]; then
        kill -s "$1" "$framework" 2>/dev/null || :
    fi
}

# Stop the refresh process and remove only the workspace we created.
# Save the exit status first so cleanup errors cannot mask the original result.
# shellcheck disable=SC2329
cleanup() {
    result=$?
    trap - 0
    trap '' HUP INT TERM
    stage=cleanup
    if [ -n "$helper" ]; then
        kill -TERM "$helper" 2>/dev/null || :
        wait "$helper" 2>/dev/null || :
    fi
    if [ -n "$workspace" ]; then
        if [ -n "$workspace_identity" ] && [ ! -L "$workspace" ] &&
            [ "$(stat -c '%d:%i:%u' -- "$workspace")" = "$workspace_identity" ]; then
            rm -rf -- "$workspace" || report "Could not remove $workspace"
        else
            report "Workspace identity changed. Check $workspace manually."
        fi
    fi
    exit "$result"
}

# End the refresh helper promptly even when it is waiting for its timer.
# shellcheck disable=SC2329
stop_refresh_timer() {
    if [ -n "$sleeper" ]; then
        kill "$sleeper" 2>/dev/null || :
        wait "$sleeper" 2>/dev/null || :
    fi
    exit 0
}

# Run in the background. A failed non-interactive refresh leaves a marker
# for the parent and warns the user even while the framework is running.
refresh_authorization() {
    sleeper=
    trap stop_refresh_timer TERM HUP
    while :; do
        sleep "$REFRESH_INTERVAL" &
        sleeper=$!
        wait "$sleeper" || break
        sudo -n -v || break
        sleeper=
    done
    : >"$workspace/expired"
    report "Authorization refresh failed. Further administrative operations may require authentication."
    exit 1
}

# --- Administrative commands ---

# Check the helper and the sudo timestamp before starting dependent work.
# A signal may arrive during sudo, so check for interruption again afterward.
authorized() {
    [ -z "$interrupted" ] || return 1
    if [ -f "$workspace/expired" ] || ! kill -0 "$helper" 2>/dev/null || ! sudo -n -v; then
        report "Cannot maintain sudo authorization"
        return 1
    fi
    [ -z "$interrupted" ]
}

# Run one command and its arguments under sudo with the caller's file mask.
# The script's stricter mask is reserved for private bootstrap files.
administrative() {
    authorized || return 1
    (
        umask "$original_mask"
        sudo -n "$@"
    )
}

# --- Platform and preflight ---

# Set the repository origin and release codename used to check APT policy.
detect_distribution() {
    # Read identifiers as data, never as shell commands.
    distribution=$(sed -n 's/^ID="*\([a-z0-9-]*\)"*$/\1/p' /etc/os-release) || return 1
    codename=$(sed -n 's/^VERSION_CODENAME="*\([a-z0-9-]*\)"*$/\1/p' /etc/os-release) || return 1
    case "$distribution" in
    ubuntu) origin=Ubuntu ;;
    debian) origin=Debian ;;
    *)
        report "Unverified distribution: $distribution"
        return 1
        ;;
    esac
    case "$codename" in '' | *[!a-z0-9-]*)
        report "Unknown distribution release"
        return 1
        ;;
    esac
}

# Require every command following the diagnostic prefix in $1.
require_commands() {
    command_error=$1
    shift
    for required_command; do
        command -v "$required_command" >/dev/null || {
            report "$command_error $required_command"
            return 1
        }
    done
}

# Record the workspace for cleanup and verify it belongs to user ID $1.
create_workspace() {
    workspace=$(mktemp -d /tmp/stratum.XXXXXXXXXX) || return 1
    workspace_identity=$(stat -c '%d:%i:%u' -- "$workspace") || return 1
    [ "$(stat -c '%a:%u' -- "$workspace")" = "700:$1" ] || return 1
    [ -w "$workspace" ]
}

# Validate the original arguments and user before requesting privileges.
preflight() {
    [ "$#" -eq 0 ] || {
        report "Usage: bootstrap.sh (no arguments)"
        return 1
    }
    [ -t 0 ] && [ -t 1 ] || {
        report "Interactive terminal required"
        return 1
    }
    require_commands "Missing startup tool:" sudo apt-get apt-cache apt-config dpkg dpkg-query \
        id mktemp stat sha256sum grep sed sort uniq cmp mv cut tr \
        env ln rm chmod mkdir sleep tee || return 1
    user_id=$(id -u) && [ "$user_id" -gt 0 ] || {
        report "Run as a standard user"
        return 1
    }
    detect_distribution || return 1
    create_workspace "$user_id"
}

# --- Downloads and file verification ---

# Fetch URL $1 into file $2. Only publish a complete, nonempty HTTP 200
# response. The first curl option disables the caller's curl configuration.
download() {
    authorized || return 1
    download_url=$1
    download_destination=$2
    transfer_status=0
    download_response=$(curl -q --fail --silent --show-error \
        --location --max-redirs 5 \
        --cacert /etc/ssl/certs/ca-certificates.crt \
        --proto '=https' --proto-redir '=https' \
        --connect-timeout 20 --max-time 300 \
        --output "$download_destination.part" --write-out '%{http_code}' "$download_url") || transfer_status=$?
    if [ "$download_url" = "$RELEASE_URL" ] && [ "$download_response" = 404 ]; then
        report "GitHub returned 404 for stratum.tar.gz on the latest release."
        report "Bootstrap packages remain installed. Retry when the release asset is available."
        return 1
    fi
    [ "$transfer_status" = 0 ] && [ "$download_response" = 200 ] || return 1
    [ -s "$download_destination.part" ] || return 1
    mv -- "$download_destination.part" "$download_destination"
}

# Walk absolute path $1 up to the root. Each component must be owned by
# root and must not be a symbolic link or writable by group or others.
protected_path() (
    path=$1
    while [ -n "$path" ]; do
        [ ! -L "$path" ] || exit 1
        mode=$(stat -c '%u:%a' -- "$path") || exit 1
        # stat prints owner:mode. Octal digits 0, 1, 4 and 5 exclude write.
        case "$mode" in
        0:[0-7][0145][0145]) ;;
        *) exit 1 ;;
        esac
        path=${path%/*}
    done
)

# Compare the SHA-256 of file $1 with the expected hexadecimal digest $2.
matches_digest() (
    digest=$(sha256sum <"$1") || exit 1
    [ "${digest%% *}" = "$2" ]
)

# --- APT sources and package policy ---

# Return success for a fully installed package, including a package on hold.
installed() {
    case "$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null)" in
    'install ok installed' | 'hold ok installed') return 0 ;;
    *) return 1 ;;
    esac
}

# Search file $1 for pattern $2 and report diagnostic $3 on a match.
# Only grep status 1 means the file was readable and contained no match.
reject_unsafe_setting() {
    if grep -Eiq "$2" "$1"; then
        report "$3"
        return 1
    else
        [ "$?" -eq 1 ]
    fi
}

# Require the standard APT source locations and reject trust overrides.
check_sources() (
    source_paths=$(apt-config shell list Dir::Etc::sourcelist/f parts Dir::Etc::sourceparts/d) || exit 1
    [ "$source_paths" = "list='/etc/apt/sources.list'
parts='/etc/apt/sources.list.d/'" ] || {
        report "Unsupported APT source paths"
        exit 1
    }
    if [ -d /etc/apt/sources.list.d ]; then
        [ -r /etc/apt/sources.list.d ] && [ -x /etc/apt/sources.list.d ] || exit 1
    fi
    apt-config dump >"$workspace/options" || exit 1
    unsafe_options='(AllowUnauthenticated|AllowInsecureRepositories|AllowDowngradeToInsecureRepositories|AllowWeakRepositories)'
    enabled_option='.*"(true|yes|1)"'
    reject_unsafe_setting "$workspace/options" "$unsafe_options$enabled_option" "Insecure APT settings" || exit 1

    unsafe_sources='(trusted|allow-insecure|allow-weak|allow-downgrade-to-insecure)'
    enabled_source='[[:space:]]*[:=][[:space:]]*(yes|true|1)'
    for source_file in /etc/apt/sources.list /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources; do
        [ -e "$source_file" ] || continue
        [ -r "$source_file" ] || exit 1
        reject_unsafe_setting "$source_file" "$unsafe_sources$enabled_source" \
            "Unsafe repository override in $source_file" || exit 1
    done
)

# Match the comma-separated fields of one release against the detected host.
release_matches_host() {
    case ",$1," in
    *",o=$origin,"*) ;;
    *)
        report "Unexpected repository origin"
        return 1
        ;;
    esac
    case ",$1," in
    *",n=$codename,"* | *",n=$codename-security,"* | *",n=$codename-updates,"*) return 0 ;;
    *)
        report "Unexpected repository suite"
        return 1
        ;;
    esac
}

# Validate policy file $1 and save approved indexes for candidate checks.
validate_package_indexes() (
    # Bind each package index to its own release record. The dpkg status
    # database is local state, never a source for new packages.
    : >"$workspace/indexes" || exit 1
    index_record=
    while read -r keyword fields; do
        case "$keyword" in
        [0-9]* | -[0-9]*)
            [ -z "$index_record" ] || exit 1
            case "$fields" in
            /var/lib/dpkg/status) continue ;;
            http://*" Packages" | https://*" Packages") index_record=$fields ;;
            *) exit 1 ;;
            esac
            ;;
        release)
            if [ "$fields" = a=now ] && [ -z "$index_record" ]; then continue; fi
            [ -n "$index_record" ] || exit 1
            release_matches_host "$fields" || exit 1
            printf '%s\n' "$index_record" >>"$workspace/indexes" || exit 1
            index_record=
            ;;
        esac
    done <"$1"
    [ -z "$index_record" ] && [ -s "$workspace/indexes" ] || exit 1
)

# Refresh once per run. Save the approved indexes for per-package checks.
refresh_indexes() {
    [ "$indexes_ready" = no ] || return 0
    check_sources || return 1
    administrative apt-get --error-on=any update || return 1
    LC_ALL=C apt-cache policy >"$workspace/policy" || return 1
    validate_package_indexes "$workspace/policy" || return 1
    indexes_ready=yes
}

# Confirm that package $1 has candidate version $2 and that each source
# for that version appears in the verified index list.
check_candidate() (
    LC_ALL=C apt-cache policy "$1" >"$workspace/candidate" || exit 1
    candidate=
    selected=no
    matched=no
    while read -r field rest; do
        if [ "$field" = Candidate: ]; then
            candidate=$rest
            [ "$candidate" = "$2" ] || exit 1
            continue
        fi

        case "$rest" in
        *" Packages")
            [ "$selected" = yes ] || continue
            grep -Fxq -- "$rest" "$workspace/indexes" || exit 1
            matched=yes
            continue
            ;;
        esac

        # A version heading selects the following source lines.
        selected=no
        if [ "$field" = "$candidate" ]; then
            selected=yes
        fi
    done <"$workspace/candidate"
    [ "$matched" = yes ]
)

# --- Package transactions ---

# Accept one complete C-locale APT summary. Packages left untouched are
# harmless. Require zero upgrades and removals in either output format.
check_install_summary() (
    traditional='0 upgraded, [0-9]+ newly installed, 0 to remove( and|,) [0-9]+ not upgraded\.'
    labelled='Upgrading: 0, Installing: [0-9]+, Removing: 0, Not Upgrading: [0-9]+'
    summary_start='^[[:space:]]*([0-9]+ upgraded,|Upgrading: [0-9]+,)'
    count=$(grep -Ec "$summary_start" "$workspace/transaction") || count=0
    if [ "$count" != 1 ]; then
        report "Expected one APT simulation summary. No packages installed."
        exit 1
    fi
    summary=$(grep -E "$summary_start" "$workspace/transaction") || exit 1
    if ! printf '%s\n' "$summary" | grep -Eq "^[[:space:]]*($traditional|$labelled)[[:space:]]*$"; then
        report "Cannot rule out removals or upgrades. APT reported: $summary"
        exit 1
    fi
)

# Check every simulated installation, including dependencies, then verify
# that the transaction accounts for every requested package in "$@".
check_transaction() (
    : >"$workspace/verified" || exit 1
    while read -r action dependency version details; do
        [ "$action" = Inst ] || continue
        # An Inst line starts with "Inst package (version ...".
        case "$version" in
        "("[0-9]*) ;;
        *) exit 1 ;;
        esac
        check_candidate "$dependency" "${version#(}" || {
            report "Cannot verify $dependency in $details"
            exit 1
        }
        printf '%s\n' "${dependency%%:*}" >>"$workspace/verified" || exit 1
    done <"$workspace/transaction"
    for requested; do
        grep -Fxq "$requested" "$workspace/verified" || exit 1
    done
)

# Simulate the requested packages in "$@" with native APT before any install.
validate_installation() {
    LC_ALL=C apt-get -s --no-install-recommends --no-remove install "$@" >"$workspace/transaction" || return 1
    check_install_summary || return 1
    check_transaction "$@"
}

# Invoke manager $1 with the validated packages in the remaining arguments.
execute_installation() {
    if [ "$1" = "$FAST_BINARY" ]; then
        verify_fast_installation || return 1
    fi

    install_manager=$1
    shift
    # Limit automatic confirmation to the checked transaction. Keep debconf
    # and package scripts off the terminal without affecting sudo or setup.sh.
    administrative env -i PATH="$PATH" HOME=/root TERM="${TERM:-dumb}" \
        DEBIAN_FRONTEND=noninteractive "$install_manager" -y --no-install-recommends \
        --no-remove install "$@" </dev/null
}

# Install the missing packages after checking a native APT simulation.
# The first argument selects apt-get or the verified APT-Fast executable.
install_missing() {
    package_manager=$1
    shift
    # The loop visits the original arguments once. Remove each package
    # from the front and append it to the back only if it needs installation.
    for package; do
        shift
        if ! installed "$package"; then
            set -- "$@" "$package"
        fi
    done
    [ "$#" -gt 0 ] || return 0
    refresh_indexes || return 1
    validate_installation "$@" || return 1
    execute_installation "$package_manager" "$@" || return 1
    for package; do
        installed "$package" || return 1
    done
}

# Establish the tools needed by APT-Fast, release handling and setup.sh.
prepare_packages() {
    install_missing apt-get bash curl ca-certificates tar gzip \
        aria2 util-linux findutils grep sed ncurses-bin || return 1
    require_commands "Unavailable:" bash curl tar gzip aria2c flock find tput || return 1
    protected_path /etc/ssl/certs/ca-certificates.crt || return 1
    [ -s /etc/ssl/certs/ca-certificates.crt ] || return 1
    LC_ALL=C aria2c --version >"$workspace/aria" || return 1
    grep -q 'sha-256' "$workspace/aria"
}

# --- Terminal and VirtualBox packages ---

# Require a positive VirtualBox identity. Some guests report KVM through
# the paravirtualization interface but retain the VirtualBox DMI product.
is_virtualbox_guest() {
    # A container may expose its host's DMI data and hypervisor.
    command -v systemd-detect-virt >/dev/null || return 1
    if systemd-detect-virt --container --quiet; then
        return 1
    else
        [ "$?" -eq 1 ] || return 1
    fi
    if [ "$(systemd-detect-virt --vm 2>/dev/null)" = oracle ]; then
        return 0
    fi
    product_name=/sys/class/dmi/id/product_name
    [ -r "$product_name" ] && grep -Fxq VirtualBox "$product_name"
}

# Skip the distribution packages when an Oracle ISO installation exists
# or its usual location cannot be inspected safely.
can_install_guest_packages() {
    [ "$distribution" = ubuntu ] && is_virtualbox_guest || return 1
    if [ -e /opt ] && { [ ! -r /opt ] || [ ! -x /opt ]; }; then
        report "Cannot inspect /opt for existing Guest Additions. Skipping guest packages."
        return 1
    fi
    for installation in /opt/VBoxGuestAdditions-*; do
        if [ -d "$installation" ] || [ -L "$installation" ]; then
            report "Existing Oracle Guest Additions detected. Keeping that installation."
            return 1
        fi
    done
}

# Include guest utilities in the same checked transaction as Whiptail.
prepare_terminal_packages() {
    use_guest_packages=no
    set -- whiptail
    if can_install_guest_packages; then
        use_guest_packages=yes
        report "VirtualBox detected. Checking Ubuntu Guest Additions."
        set -- "$@" virtualbox-guest-utils virtualbox-guest-x11
    fi

    install_missing "$FAST_BINARY" "$@" || return 1
    command -v whiptail >/dev/null || return 1
    if [ "$use_guest_packages" = yes ]; then
        if ! command -v VBoxClient >/dev/null || ! command -v VBoxControl >/dev/null; then
            report "Guest packages installed but VBoxClient or VBoxControl is unavailable."
            return 1
        fi
        report "Guest Additions installed. Restart the VM if needed and enable sharing on the host."
    fi
}

# --- APT-Fast configuration and installation ---

# Check the APT-Fast configuration in $1 without executing it. Require
# exactly one assignment for every allowed key before privileged use.
validate_fast_configuration() (
    # Require literal assignments, including explicit safe cache locations.
    # Reject NUL bytes before feeding text to a shell read loop.
    tr -d '\000' <"$1" >"$workspace/text" && cmp -s "$1" "$workspace/text" || exit 1
    # Pad names with spaces so the membership checks match whole keys.
    keys=' '
    while IFS= read -r assignment || [ -n "$assignment" ]; do
        case "$assignment" in
        '' | '#'*) continue ;;
        _APTMGR=apt-get | LCK_FILE="$FAST_CACHE/lock" | DLLIST="$FAST_CACHE/list" | DLDIR="$FAST_CACHE/downloads") ;;
        _MAXNUM=[2-5] | _MAXCONPERSRV=[1-4] | _SPLITCON=[1-4]) ;;
        *) exit 1 ;;
        esac
        key=${assignment%%=*}
        case "$keys" in *" $key "*) exit 1 ;; esac
        keys="$keys$key "
    done <"$1"
    for key in _APTMGR LCK_FILE DLLIST DLDIR _MAXNUM _MAXCONPERSRV _SPLITCON; do
        case "$keys" in *" $key "*) ;; *) exit 1 ;; esac
    done
)

# Stage file $1 next to destination $2, verify the staged digest against
# $3, then set mode $4. A hard link fails if the destination already exists.
# The subshell's exit trap removes the staging name on either outcome.
publish_file() (
    source_file=$1
    destination=$2
    expected_digest=$3
    file_mode=$4
    staged=$(administrative mktemp "${destination}.XXXXXXXXXX") || exit 1
    trap 'sudo -n rm -f -- "$staged" || report "Check staging file $staged"' 0
    trap 'exit 1' HUP INT TERM
    administrative tee "$staged" <"$source_file" >/dev/null || exit 1
    staged_hash=$(administrative sha256sum "$staged") || exit 1
    [ "${staged_hash%% *}" = "$expected_digest" ] || exit 1
    administrative chmod "$file_mode" "$staged" || exit 1
    administrative ln -T -- "$staged" "$destination"
)

# APT-Fast can read configuration that the invoking user cannot see.
# Require searchable parent directories before ruling out shadow files.
check_fast_conflicts() (
    for alternate in /usr/local/etc/apt-fast.conf /usr/bin/apt-fast \
        /usr/sbin/apt-fast /usr/local/sbin/apt-fast; do
        directory=${alternate%/*}
        protected_path "${directory%/*}" && [ -x "${directory%/*}" ] || exit 1
        [ ! -L "$directory" ] || exit 1
        if [ -e "$directory" ]; then
            protected_path "$directory" && [ -d "$directory" ] && [ -x "$directory" ] || exit 1
        fi
        if [ -e "$alternate" ] || [ -L "$alternate" ]; then
            report "Resolve conflicting installation at $alternate"
            exit 1
        fi
    done
)

# Permit a new installation or a known, protected pair of files. Any
# existing file must pass verification even after a partial installation.
validate_existing_fast() {
    check_fast_conflicts || return 1
    for target in "$FAST_CONFIG" "$FAST_BINARY"; do
        protected_path "${target%/*}" && [ ! -L "$target" ] || return 1
        if dpkg-query -S "$target" >/dev/null 2>&1; then
            report "Refusing to modify package-managed $target"
            return 1
        else
            [ "$?" -eq 1 ] || return 1
        fi
        [ -e "$target" ] || continue
        protected_path "$target" && [ -f "$target" ] || return 1
        if [ "$target" = "$FAST_BINARY" ]; then
            [ -x "$target" ] && matches_digest "$target" "$FAST_DIGEST" || return 1
        else
            validate_fast_configuration "$target" || return 1
        fi
    done
}

# Require protected ancestors and a private APT-Fast cache.
validate_fast_cache_directory() {
    protected_path "$FAST_CACHE" || return 1
    [ "$(stat -c %a "$FAST_CACHE")" = 700 ]
}

# Establish the cache before publishing the executable.
prepare_fast_cache() {
    if [ ! -e "$FAST_CACHE" ]; then
        administrative mkdir -m 700 "$FAST_CACHE" || return 1
    fi
    validate_fast_cache_directory || return 1
    if ! administrative test -e "$FAST_CACHE/downloads"; then
        administrative mkdir -m 700 "$FAST_CACHE/downloads" || return 1
    fi
}

# Recheck both installed files and the private cache before using APT-Fast.
verify_fast_installation() {
    validate_existing_fast || return 1
    [ -f "$FAST_BINARY" ] && [ -f "$FAST_CONFIG" ] || return 1
    validate_fast_cache_directory || return 1

    # GNU stat %f encodes file type and permissions together. Hex 41c0
    # means directory (4000) plus mode 0700 (01c0). UID 0 means root.
    download_metadata=$(administrative stat -c '%f:%u' "$FAST_CACHE/downloads") || return 1
    [ "$download_metadata" = 41c0:0 ] || return 1

    # Refuse leftover state instead of letting the downloader move or delete it.
    leftovers=$(administrative find "$FAST_CACHE" -mindepth 1 ! -path "$FAST_CACHE/downloads" -print -quit) &&
        [ -z "$leftovers" ]
}

# Write literal defaults only for a new configuration. Hash the intended
# bytes independently of the temporary file used to stage them.
create_fast_configuration() {
    [ ! -e "$FAST_CACHE" ] && [ ! -L "$FAST_CACHE" ] || return 1
    configuration=$(printf '%s\n' \
        _APTMGR=apt-get _MAXNUM=3 _MAXCONPERSRV=2 _SPLITCON=2 \
        "LCK_FILE=$FAST_CACHE/lock" "DLLIST=$FAST_CACHE/list" "DLDIR=$FAST_CACHE/downloads") || return 1
    printf '%s\n' "$configuration" >"$workspace/config" || return 1
    config_hash=$(printf '%s\n' "$configuration" | sha256sum) || return 1
    publish_file "$workspace/config" "$FAST_CONFIG" "${config_hash%% *}" 0644 || return 1
}

# Verify the pinned download before publishing any new system files.
# Install configuration and private directories before the executable.
prepare_apt_fast() {
    validate_existing_fast || return 1
    protected_path "${FAST_CACHE%/*}" || return 1
    if [ ! -f "$FAST_BINARY" ]; then
        if ! download "$FAST_URL" "$workspace/apt-fast" ||
            ! matches_digest "$workspace/apt-fast" "$FAST_DIGEST"; then
            report "APT-Fast retrieval or SHA-256 verification failed"
            return 1
        fi
    fi

    if [ ! -f "$FAST_CONFIG" ]; then
        create_fast_configuration || return 1
    fi
    prepare_fast_cache || return 1
    if [ ! -f "$FAST_BINARY" ]; then
        publish_file "$workspace/apt-fast" "$FAST_BINARY" "$FAST_DIGEST" 0755 || return 1
    fi
    verify_fast_installation
}

# --- Release inspection and extraction ---

# Reject repeated lines in file $1. Check sort and uniq separately because
# a POSIX pipeline can hide a failure in its first command.
require_unique_lines() {
    sort "$1" >"$workspace/sorted" || return 1
    uniq -d "$workspace/sorted" >"$workspace/duplicates" || return 1
    [ ! -s "$workspace/duplicates" ]
}

# Validate compressed archive $1 and capture its complete listing.
create_archive_listing() {
    gzip -t "$1" || return 1
    # -P only for listing so unsafe names remain visible. Escape control bytes.
    tar -tzvPf "$1" --numeric-owner --quoting-style=escape >"$workspace/listing" 2>"$workspace/warnings" &&
        [ ! -s "$workspace/warnings" ] || return 1
}

# Parse listing record $1 into member_type and member_name. Both values
# stay inside the inspection subshell. An empty name denotes the root.
parse_archive_member() {
    # GNU tar prints mode, numeric owner/group, size, date, time and name.
    # Match the full line so an escaped name or unsupported type fails closed.
    metadata='.[rwx-]{9} +[0-9]+/[0-9]+ +[0-9]+ [0-9-]+ [0-9:]+'
    allowed_name='[A-Za-z0-9_./+-]+'
    case "$1" in
    -*) member_type=f ;;
    d*) member_type=d ;;
    *) return 1 ;;
    esac
    # Reject ambiguous records instead of splitting untrusted text into fields.
    member_name=$(printf '%s\n' "$1" | sed -nE "s|^$metadata ($allowed_name)$|\\1|p") || return 1
    case "$member_name" in '' | /* | *//* | */../* | ../* | */.. | ..) return 1 ;; esac
    # Treat ./file and file as the same destination.
    while [ "${member_name#./}" != "$member_name" ]; do member_name=${member_name#./}; done
    if [ "$member_type" = d ]; then
        member_name=${member_name%/}
        case "$member_name" in '' | .)
            member_name=
            return 0
            ;;
        esac
    fi
    case "/$member_name/" in */./* | *//*) return 1 ;; esac
}

# Record explicit member $2 of type $1 and all its implied directories.
record_archive_member() {
    printf '%s\n' "$2" >>"$workspace/members" || return 1
    printf '%s %s\n' "$1" "$2" >>"$workspace/tree" || return 1
    ancestor=$2
    while [ "${ancestor%/*}" != "$ancestor" ]; do
        ancestor=${ancestor%/*}
        printf 'd %s\n' "$ancestor" >>"$workspace/tree" || return 1
    done
}

# Build the explicit member list and tree, allowing only one root entry.
build_archive_inventory() {
    root_seen=no
    : >"$workspace/members" || return 1
    : >"$workspace/tree" || return 1
    while IFS= read -r record; do
        parse_archive_member "$record" || return 1
        if [ -z "$member_name" ]; then
            [ "$root_seen" = no ] || return 1
            root_seen=yes
            continue
        fi
        record_archive_member "$member_type" "$member_name" || return 1
    done <"$workspace/listing"
}

# Produce the expected tree for the post-extraction comparison.
validate_archive_inventory() {
    # First reject repeated member names. Then collapse identical directory
    # entries and reject paths used as both a directory and a regular file.
    require_unique_lines "$workspace/members" || return 1
    sort -u "$workspace/tree" >"$workspace/expected" || return 1
    cut -c3- "$workspace/expected" >"$workspace/paths" || return 1
    require_unique_lines "$workspace/paths" || return 1
    grep -Fxq 'f setup.sh' "$workspace/expected" || return 1
    grep -Fxq 'f VERSION' "$workspace/expected"
}

# Inspect the entire release before permitting extraction.
inspect_archive() (
    create_archive_listing "$workspace/release.tar.gz" || exit 1
    build_archive_inventory || exit 1
    validate_archive_inventory
)

# Extract as the invoking user into a new directory. Compare the actual
# names and types with the inventory before allowing setup.sh to run.
extract_release() (
    root=$workspace/release
    mkdir "$root" || exit 1
    tar -xzf "$workspace/release.tar.gz" -C "$root" \
        --no-same-owner --no-same-permissions --keep-old-files || exit 1
    find "$root" -mindepth 1 -printf '%y %P\n' >"$workspace/actual" || exit 1
    sort "$workspace/actual" >"$workspace/sorted" || exit 1
    cmp -s "$workspace/expected" "$workspace/sorted" || exit 1

    [ -f "$root/setup.sh" ] && [ -r "$root/setup.sh" ] && [ -x "$root/setup.sh" ] || exit 1
    [ -f "$root/VERSION" ] && [ -r "$root/VERSION" ] && [ -s "$root/VERSION" ]
)

# --- Framework handoff ---

# Start setup.sh in the release root and exit with its exact status.
# Only a failure before the handoff returns to the bootstrap coordinator.
launch_framework() {
    cd "$workspace/release" && authorized || return 1
    stage=framework
    umask "$original_mask"
    # POSIX asynchronous lists otherwise lose interactive stdin and ignore INT.
    # Save terminal input on descriptor 3 for the child, then close both copies.
    exec 3<&0
    PATH="$PATH:${FAST_BINARY%/*}" env --default-signal=INT --default-signal=QUIT ./setup.sh <&3 3<&- &
    framework=$!
    exec 3<&-

    # A trapped signal can interrupt wait before the child actually exits.
    # Wait again in that case so cleanup cannot race a running framework.
    while :; do
        interrupted=
        wait "$framework"
        child_status=$?
        [ -n "$interrupted" ] && [ "$child_status" -gt 128 ] || break
    done
    framework=
    cd / || report "Could not leave release directory"
    exit "$child_status"
}

# --- Bootstrap coordinator ---

# Run the stages in order. Each stage sets the diagnostic context before
# doing work. Failures return to the entry point and trigger the exit trap.
bootstrap() {
    preflight "$@" && [ -z "$interrupted" ] || return 1

    stage=authentication
    sudo -v && [ -z "$interrupted" ] && sudo -n -v || return 1
    refresh_authorization </dev/null &
    helper=$!

    stage=dependencies
    authorized || return 1
    prepare_packages || return 1

    stage=apt-fast
    if ! authorized || ! prepare_apt_fast; then
        report "Check APT-Fast installation and protected configuration"
        return 1
    fi

    stage=terminal
    authorized || return 1
    prepare_terminal_packages || return 1

    stage=download
    download "$RELEASE_URL" "$workspace/release.tar.gz" || return 1

    stage=validation
    authorized || return 1
    LC_ALL=C inspect_archive || return 1

    stage=extraction
    authorized || return 1
    LC_ALL=C extract_release || return 1

    stage=handoff
    launch_framework
}

# --- Entry point ---

original_mask=$(umask)
umask 077
trap cleanup 0
trap 'stop_requested HUP 129' HUP
trap 'stop_requested INT 130' INT
trap 'stop_requested TERM 143' TERM
bootstrap "$@"
report "Stopped. Check the preceding diagnostics before retrying."
exit "${interrupted:-1}"
