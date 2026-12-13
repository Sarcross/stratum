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
# in the private PATH. Treat the env invocation as the Whiptail install.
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
        [ "$scenario" != install_failure ]
        : >"$sandbox/whiptail"
        exit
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
        if [ "$scenario" = missing_origin ]; then echo '500 https://other.invalid noble/main amd64 Packages'; fi
    else
        echo 'Candidate: 1.0
1.0 500'
        if [ "$scenario" = wrong_candidate ]; then
            echo '500 https://other.invalid noble/main amd64 Packages'
        else
            echo '500 https://example.invalid noble/main amd64 Packages'
        fi
    fi
}

# Simulate index refresh, transaction preview and native installation.
# The preview receives the first requested package as its fifth argument.
simulate_apt_get() {
    case "$1" in
    -s)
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
                echo '  Upgrading: 0, Installing: 1, Removing: 0, Not Upgrading: 5'
            else
                echo '0 upgraded, 1 newly installed, 0 to remove and 5 not upgraded.'
            fi
            ;;
        esac
        echo "Inst $5 (1.0 Ubuntu:noble [amd64])"
        ;;
    --error-on=any) [ "$scenario" != update_failure ] ;;
    *) : >"$sandbox/curl" ;;
    esac
}

# Simulate file ownership and package status, including held Bash and the
# two packages that can transition from missing to installed during a test.
simulate_dpkg_query() {
    [ "$1" != -S ] || exit 1
    case "$3" in curl | whiptail) [ -e "$sandbox/$3" ] || exit 1 ;; esac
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
        http)
            echo 404
            exit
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
aria2c) echo sha-256 ;;
whiptail | flock | tput | dpkg) exit 97 ;;
curl) simulate_curl "$@" ;;
stat) simulate_stat "$@" ;;
rm) simulate_rm "$@" ;;
tar) exec /usr/bin/tar "$@" ;;
*) exit 97 ;;
esac
