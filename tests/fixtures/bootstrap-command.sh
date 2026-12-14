#!/bin/sh
# One dispatcher in a private PATH. Only local file operations are delegated.
set -eu
: "${sandbox:?}" "${scenario:?}"
name=${0##*/}
printf '%s %s\n' "$name" "$*" >>"$sandbox/events"

# Create test workspaces and staging files only under the sandbox. Put a
# marker beside the extraction root so cleanup can check for escaped writes.
simulate_mktemp() {
    case "$*" in
    "-d $sandbox/tmp/"*)
        workspace=$(/usr/bin/mktemp "$@")
        echo sentinel >"$workspace/outside"
        echo "$workspace"
        ;;
    "$sandbox/host/"*) exec /usr/bin/mktemp "$@" ;;
    *) exit 97 ;;
    esac
}

# Simulate sudo validation and refresh. Delegate only the listed commands
# in the private PATH. Check install flags without invoking the real manager.
simulate_sudo() {
    if [ "$1" = -v ]; then
        [ "$scenario" != denied ]
        exit
    fi
    [ "$1" = -n ]
    shift
    case "$1" in
    -v)
        [ "$scenario" != expired ] && [ ! -f "$sandbox/expire" ]
        exit
        ;;
    env)
        # env -i PATH=... HOME=... TERM=... DEBIAN_FRONTEND=... manager flags
        [ "$2" = -i ] && [ "$6" = DEBIAN_FRONTEND=noninteractive ] || exit 97
        shift 6
        manager=$1
        [ "$2" = -y ] && [ "$3" = --no-install-recommends ] &&
            [ "$4" = --no-remove ] && [ "$5" = install ] || exit 97
        shift 5
        case "$manager" in
        apt-get) [ "$*" = curl ] || exit 97 ;;
        "$sandbox/host/usr/local/bin/apt-fast")
            [ "$scenario" != install_failure ] && [ "$scenario" != guest_failure ] || exit 1
            ;;
        *) exit 97 ;;
        esac
        for package; do
            case "$package" in
            curl | whiptail | virtualbox-guest-utils | virtualbox-guest-x11) : >"$sandbox/$package" ;;
            *) exit 97 ;;
            esac
        done
        exit 0
        ;;
    apt-get | mktemp | tee | sha256sum | chmod | ln | mkdir | test | stat | rm | find) exec "$@" ;;
    *) exit 97 ;;
    esac
}

# Emulate the source location query and the trust settings dump.
simulate_apt_config() {
    if [ "$1" = shell ]; then
        [ "$scenario" != other_paths ] || exit 1
        echo "list='/etc/apt/sources.list'
parts='/etc/apt/sources.list.d/'"
    elif [ "$scenario" = insecure ]; then
        echo 'APT::Get::AllowUnauthenticated "true";'
    fi
}

# Return global index records for a bare policy query, or a candidate and
# its source when the caller asks about a specific package.
simulate_apt_cache() {
    if [ "$#" -eq 1 ]; then
        echo '100 /var/lib/dpkg/status
release a=now
500 https://example.invalid noble/main amd64 Packages'
        echo "release o=${repository:-Ubuntu},n=noble"
        case "$scenario" in
        multi_source | later_source)
            echo '500 https://mirror.invalid noble/main amd64 Packages'
            echo 'release o=Ubuntu,n=noble'
            ;;
        esac
        if [ "$scenario" = missing_origin ]; then echo '500 https://other.invalid noble/main amd64 Packages'; fi
    elif [ "$2" = virtualbox-guest-x11 ]; then
        echo 'Candidate: 2.0
2.0 500
500 https://example.invalid noble/main amd64 Packages'
    else
        echo 'Candidate: 1.0
1.0 500'
        if [ "$scenario" = wrong_candidate ]; then
            echo '500 https://other.invalid noble/main amd64 Packages'
        else
            echo '500 https://example.invalid noble/main amd64 Packages'
            case "$scenario" in
            multi_source) echo '500 https://mirror.invalid noble/main amd64 Packages' ;;
            later_source) echo '500 https://unknown.invalid noble/main amd64 Packages' ;;
            esac
        fi
    fi
}

# Simulate index refresh, transaction preview and native installation.
# The preview receives the first requested package as its fifth argument.
simulate_apt_get() {
    case "$1" in
    -s)
        package_count=$(($# - 4))
        case "$scenario" in
        install_failure) echo '0 upgraded, 1 newly installed, 0 to remove, 5 not upgraded.' ;;
        upgrade) echo '1 upgraded, 1 newly installed, 0 to remove and 5 not upgraded.' ;;
        removal) echo '  Upgrading: 0, Installing: 1, Removing: 1, Not Upgrading: 5' ;;
        unknown_summary) echo 'Unknown simulation format' ;;
        mixed_summary)
            echo '0 upgraded, 1 newly installed, 0 to remove and 5 not upgraded.'
            echo '1 upgraded, 1 newly installed, 0 to remove and 5 not upgraded.'
            ;;
        *)
            if [ "$5" = whiptail ]; then
                echo 'Summary:'
                echo "  Upgrading: 0, Installing: $package_count, Removing: 0, Not Upgrading: 5"
            else
                echo "0 upgraded, $package_count newly installed, 0 to remove and 5 not upgraded."
            fi
            ;;
        esac
        shift 4
        for package; do
            version=1.0
            if [ "$package" = virtualbox-guest-x11 ]; then version=2.0; fi
            echo "Inst $package ($version Ubuntu:noble [amd64])"
        done
        ;;
    --error-on=any) [ "$scenario" != update_failure ] ;;
    *) exit 97 ;;
    esac
}

# Simulate file ownership and package status, including held Bash and the
# packages that can transition from missing to installed during a test.
simulate_dpkg_query() {
    [ "$1" != -S ] || exit 1
    case "$3" in curl | whiptail | virtualbox-guest-utils | virtualbox-guest-x11) [ -e "$sandbox/$3" ] || exit 1 ;; esac
    if [ "$3" = bash ]; then
        echo 'hold ok installed'
    else
        echo 'install ok installed'
    fi
}

# Require the intended trust settings and return local bytes or the selected
# transfer failure. Never contact either endpoint.
simulate_curl() {
    [ -z "${CURL_CA_BUNDLE-}${SSL_CERT_DIR-}${SSL_CERT_FILE-}" ] || exit 97
    case "$*" in *"--cacert $sandbox/host/etc/ssl/certs/ca-certificates.crt "*) ;; *) exit 97 ;; esac
    case "$*" in
    '-q --fail '*"--proto =https --proto-redir =https "*) ;;
    *) exit 97 ;;
    esac
    while [ "$1" != --output ]; do shift; done
    # After --output, the destination is $2 and the URL is $5.
    case "$5" in
    https://raw.githubusercontent.com/ilikenwf/apt-fast/*/apt-fast)
        printf 'fixture\n' >"$2"
        if [ "$scenario" = tampered ]; then echo bad >>"$2"; fi
        ;;
    https://github.com/Sarcross/stratum/releases/latest/download/stratum.tar.gz)
        case "$scenario" in
        tls) exit 60 ;;
        redirect) exit 1 ;;
        http | guest_http)
            echo 404
            exit 22
            ;;
        partial)
            echo incomplete >"$2"
            exit 18
            ;;
        interrupted) kill -TERM "$PPID" ;;
        hangup) kill -HUP "$PPID" ;;
        interrupt) kill -INT "$PPID" ;;
        refresh_loss)
            : >"$sandbox/expire"
            sleep 0.3
            ;;
        esac
        cat "$sandbox/release" >"$2"
        ;;
    *) exit 97 ;;
    esac
    echo 200
}

# Report simulated root ownership for the test host while preserving actual
# permission bits. Workspace identity comes from the real stat utility.
simulate_stat() {
    case "$*" in
    *"$sandbox/host/"*)
        case "$2" in
        %u:%a)
            printf '0:'
            /usr/bin/stat -c %a "$4"
            ;;
        %f:%u) /usr/bin/stat -c '%f:0' "$3" ;;
        *) /usr/bin/stat "$@" ;;
        esac
        ;;
    *) /usr/bin/stat "$@" ;;
    esac
}

# Allow one workspace or staging file created by our mktemp double.
# Check the sentinel before workspace removal to detect escaped writes.
simulate_rm() {
    [ "$#" -eq 3 ] && [ "$2" = -- ] || exit 97
    target=$3
    suffix=${target##*.}
    case "$suffix" in
    *[!a-zA-Z0-9]*) exit 97 ;;
    esac
    [ "${#suffix}" -eq 10 ] || exit 97

    case "$1" in
    -rf)
        [ "$target" = "$sandbox/tmp/stratum.$suffix" ] || exit 97
        [ "$(cat "$target/outside")" = sentinel ] || exit 97
        [ "$scenario" != cleanup_failure ] || exit 1
        ;;
    -f)
        case "$target" in
        "$sandbox/host/usr/local/bin/apt-fast.$suffix" | "$sandbox/host/etc/apt-fast.conf.$suffix") ;;
        *) exit 97 ;;
        esac
        ;;
    *) exit 97 ;;
    esac
    exec /usr/bin/rm "$@"
}

# Dispatch by the installed filename. Status 97 flags unexpected calls.
case "$name" in
mktemp) simulate_mktemp "$@" ;;
sudo) simulate_sudo "$@" ;;
apt-config) simulate_apt_config "$@" ;;
apt-cache) simulate_apt_cache "$@" ;;
apt-get) simulate_apt_get "$@" ;;
dpkg-query) simulate_dpkg_query "$@" ;;
systemd-detect-virt)
    if [ "$1" = --container ]; then
        [ "${container_guest:-no}" = yes ]
        exit
    fi
    [ "$1" = --vm ] || exit 97
    echo "${hypervisor:-none}"
    ;;
VBoxClient | VBoxControl) exit 97 ;;
aria2c) echo sha-256 ;;
whiptail | flock | tput | dpkg) exit 97 ;;
curl) simulate_curl "$@" ;;
stat) simulate_stat "$@" ;;
rm) simulate_rm "$@" ;;
tar) exec /usr/bin/tar "$@" ;;
*) exit 97 ;;
esac
