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

workspace=
workspace_identity=
helper=
stage=preflight
original_mask=$(umask)
umask 077

# Write a diagnostic for the current stage without changing standard output.
report() {
    printf 'bootstrap (%s): %s\n' "$stage" "$*" >&2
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

# Refresh only in the background. Each administrative command still uses sudo.
refresh_authorization() {
    sleeper=
    trap stop_refresh_timer TERM HUP
    while :; do
        sleep "$REFRESH_INTERVAL" &
        sleeper=$!
        wait "$sleeper" || break
        sleeper=
        sudo -n -v || break
    done
    report "Authorization refresh failed. Further administrative operations may fail."
}

# Restore the caller's file creation mask outside our private workspace.
administrative() (
    umask "$original_mask"
    sudo -n "$@"
)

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
    require_commands "Missing startup tool:" sudo apt-get dpkg-query id mktemp stat \
        sha256sum grep sed sort uniq cmp mv env ln rm chmod mkdir sleep tee || return 1
    user_id=$(id -u) && [ "$user_id" -gt 0 ] || {
        report "Run as a standard user"
        return 1
    }
    distribution=$(sed -n 's/^ID="*\([a-z0-9-]*\)"*$/\1/p' /etc/os-release)
    case "$distribution" in
    ubuntu | debian) ;;
    *)
        report "Unsupported distribution: $distribution"
        return 1
        ;;
    esac
    workspace=$(mktemp -d /tmp/stratum.XXXXXXXXXX) || return 1
    workspace_identity=$(stat -c '%d:%i:%u' -- "$workspace") || return 1
    [ "$(stat -c '%a:%u' -- "$workspace")" = "700:$user_id" ]
}

# Fetch URL $1 into file $2. Only publish a complete, nonempty HTTP 200
# response. The first curl option disables the caller's curl configuration.
download() {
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

# Arguments after the manager are fixed package names from this script.
install_missing() {
    manager=$1
    shift
    missing=
    for package; do
        status=$(dpkg-query -W -f='${Status}' "$package" 2>/dev/null) || {
            # dpkg-query returns 1 for an unknown package.
            if [ "$?" -ne 1 ]; then
                report "Cannot query installed status of $package"
                return 1
            fi
            status=missing
        }
        case "$status" in
        'install ok installed' | 'hold ok installed') continue ;;
        esac
        missing="$missing $package"
    done
    [ -n "$missing" ] || return 0
    if [ "$indexes_ready" = no ]; then
        administrative apt-get --error-on=any update || return 1
        indexes_ready=yes
    fi
    report "Installing:$missing"
    # Split only the fixed list above. Never add user input to it.
    # shellcheck disable=SC2086
    administrative env -i PATH="$PATH" HOME=/root TERM="${TERM:-dumb}" \
        DEBIAN_FRONTEND=noninteractive "$manager" -y --no-install-recommends \
        --no-remove install $missing </dev/null
}

# Establish the tools needed by APT-Fast, release handling and setup.sh.
prepare_packages() {
    install_missing apt-get bash curl ca-certificates tar gzip \
        aria2 util-linux findutils grep sed ncurses-bin || return 1
    require_commands "Unavailable:" bash curl tar gzip aria2c flock find tput || return 1
    protected_path /etc/ssl/certs/ca-certificates.crt || return 1
    [ -s /etc/ssl/certs/ca-certificates.crt ]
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

# Include guest utilities in the same installation as Whiptail.
prepare_terminal_packages() {
    use_guest_packages=no
    set -- whiptail
    if can_install_guest_packages; then
        use_guest_packages=yes
        report "VirtualBox detected. Checking Ubuntu Guest Additions."
        set -- "$@" virtualbox-guest-utils virtualbox-guest-x11
    fi

    install_missing "$fast_manager" "$@" || return 1
    command -v whiptail >/dev/null || return 1
    if [ "$use_guest_packages" = yes ]; then
        if ! command -v VBoxClient >/dev/null || ! command -v VBoxControl >/dev/null; then
            report "Guest packages installed but VBoxClient or VBoxControl is unavailable."
            return 1
        fi
        report "Guest Additions installed. Restart the VM if needed and enable sharing on the host."
    fi
}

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

# Prefer an existing system installation. Its administrator owns its settings.
prepare_apt_fast() {
    fast_manager=
    for binary in "$FAST_BINARY" /usr/bin/apt-fast; do
        if [ -e "$binary" ] || [ -L "$binary" ]; then
            protected_path "$binary" && [ -f "$binary" ] && [ -x "$binary" ] || return 1
            [ -z "$fast_manager" ] || return 1
            fast_manager=$binary
        fi
    done
    if [ -n "$fast_manager" ]; then
        report "Using $fast_manager with the administrator's configuration."
        return 0
    fi

    # Install only into protected locations. Preserve ambiguous partial installs.
    protected_path "${FAST_BINARY%/*}" || return 1
    protected_path "${FAST_CONFIG%/*}" || return 1
    protected_path "${FAST_CACHE%/*}" || return 1
    if [ -d /usr/local/etc ]; then
        protected_path /usr/local/etc && [ -x /usr/local/etc ] || return 1
    fi
    for alternate in /usr/local/etc/apt-fast.conf /usr/sbin/apt-fast /usr/local/sbin/apt-fast; do
        [ ! -e "$alternate" ] && [ ! -L "$alternate" ] || return 1
    done
    download "$FAST_URL" "$workspace/apt-fast" || return 1
    matches_digest "$workspace/apt-fast" "$FAST_DIGEST" || {
        report "APT-Fast SHA-256 verification failed"
        return 1
    }

    configuration=$(printf '%s\n' \
        _APTMGR=apt-get _MAXNUM=3 _MAXCONPERSRV=2 _SPLITCON=2 \
        "LCK_FILE=$FAST_CACHE/lock" "DLLIST=$FAST_CACHE/list" "DLDIR=$FAST_CACHE/downloads") || return 1
    printf '%s\n' "$configuration" >"$workspace/config" || return 1
    config_hash=$(printf '%s\n' "$configuration" | sha256sum) || return 1
    if [ -e "$FAST_CONFIG" ]; then
        protected_path "$FAST_CONFIG" && [ -f "$FAST_CONFIG" ] || return 1
        cmp -s "$workspace/config" "$FAST_CONFIG" || return 1
    else
        [ ! -L "$FAST_CONFIG" ] && [ ! -e "$FAST_CACHE" ] && [ ! -L "$FAST_CACHE" ] || return 1
        publish_file "$workspace/config" "$FAST_CONFIG" "${config_hash%% *}" 0644 || return 1
    fi
    if [ ! -e "$FAST_CACHE" ]; then
        administrative mkdir -m 700 "$FAST_CACHE" || return 1
    fi
    protected_path "$FAST_CACHE" && [ "$(stat -c %a "$FAST_CACHE")" = 700 ] || return 1
    if ! administrative test -e "$FAST_CACHE/downloads"; then
        administrative mkdir -m 700 "$FAST_CACHE/downloads" || return 1
    fi
    # GNU stat 41c0:0 means a directory with mode 0700 and root ownership.
    metadata=$(administrative stat -c '%f:%u' "$FAST_CACHE/downloads") || return 1
    [ "$metadata" = 41c0:0 ] || return 1
    leftovers=$(administrative find "$FAST_CACHE" -mindepth 1 ! -path "$FAST_CACHE/downloads" -print -quit) || return 1
    [ -z "$leftovers" ] || return 1
    publish_file "$workspace/apt-fast" "$FAST_BINARY" "$FAST_DIGEST" 0755 || return 1
    fast_manager=$FAST_BINARY
}

# Inspect every entry before extraction. Keep normalized names separate
# from the directories implied by nested paths, so order does not matter.
inspect_archive() (
    cd "$workspace" || exit 1
    # List with -P so tar leaves absolute names visible for rejection.
    tar -tzvPf release.tar.gz --numeric-owner --quoting-style=escape >listing 2>warnings || exit 1
    [ ! -s warnings ] || exit 1
    : >members || exit 1
    : >files || exit 1
    : >parents || exit 1
    metadata='[-d][rwx-]{9} +[0-9]+/[0-9]+ +[0-9]+ [0-9-]+ [0-9:]+'
    grep -Ev "^$metadata [a-zA-Z0-9_./+-]+$" listing >/dev/null && exit 1
    [ "$?" = 1 ] || exit 1
    while read -r mode _ _ _ _ name; do
        case "$mode" in
        d*) name=${name%/} ;;
        -*) ;;
        *) exit 1 ;;
        esac
        # Strip leading ./ and reject path traversal and interior dot entries.
        case "$name" in
        '' | /* | *//*) exit 1 ;;
        esac
        while [ "${name#./}" != "$name" ]; do name=${name#./}; done
        if [ "$name" = . ]; then
            [ "$mode" = "${mode#-}" ] || exit 1
        else
            case "/$name/" in
            */../* | */./* | *//*) exit 1 ;;
            esac
        fi
        printf '%s\n' "$name" >>members || exit 1
        case "$mode" in
        -*) printf '%s\n' "$name" >>files || exit 1 ;;
        esac
        while [ "${name%/*}" != "$name" ]; do
            name=${name%/*}
            printf '%s\n' "$name" >>parents || exit 1
        done
    done <listing
    sort members >sorted || exit 1
    uniq -d sorted >duplicates || exit 1
    [ ! -s duplicates ] || exit 1
    # grep status 1 means no file is also used as a directory.
    grep -Fxf files parents >/dev/null && exit 1
    [ "$?" = 1 ] || exit 1
    grep -Fxq setup.sh files && grep -Fxq VERSION files
)

# Extract into a fresh private directory and check the handoff files.
extract_release() (
    root=$workspace/release
    mkdir "$root" || exit 1
    tar -xzf "$workspace/release.tar.gz" -C "$root" \
        --no-same-owner --no-same-permissions --keep-old-files || exit 1
    [ -f "$root/setup.sh" ] && [ -r "$root/setup.sh" ] && [ -x "$root/setup.sh" ] || exit 1
    [ -f "$root/VERSION" ] && [ -r "$root/VERSION" ] && [ -s "$root/VERSION" ]
)

# Prepare the host and release before entering the framework.
bootstrap() {
    preflight "$@" || return 1
    stage=authentication
    sudo -v || return 1
    refresh_authorization </dev/null &
    helper=$!

    stage=dependencies
    indexes_ready=no
    prepare_packages || return 1
    stage=apt-fast
    prepare_apt_fast || {
        report "Check APT-Fast installation, configuration and ownership"
        return 1
    }
    stage=terminal
    prepare_terminal_packages || return 1

    stage=download
    download "$RELEASE_URL" "$workspace/release.tar.gz" || return 1
    stage=validation
    LC_ALL=C inspect_archive || return 1
    stage=extraction
    LC_ALL=C extract_release || return 1
    cd "$workspace/release" || return 1
}

trap cleanup 0
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
if ! bootstrap "$@"; then
    report "Stopped. Check the preceding diagnostics before retrying."
    exit 1
fi

stage=framework
umask "$original_mask"
PATH="$PATH:/usr/local/bin" ./setup.sh
result=$?
cd / || report "Could not leave release directory"
exit "$result"
