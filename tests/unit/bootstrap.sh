#!/bin/sh
# Run from the repository root. No live package commands, downloads or sudo.
set -eu
umask 077
export SSL_CERT_DIR=invalid SSL_CERT_FILE=invalid CURL_CA_BUNDLE=invalid
unset TAR_OPTIONS GZIP CDPATH BASH_ENV ENV
[ "$(id -u)" -ne 0 ] || exit 1
sandbox=$(mktemp -d /tmp/test-stratum.XXXXXXXXXX)
trap 'rm -rf -- "$sandbox"' EXIT
export sandbox

# Build the simulated host and expose only the tools needed by the test copy.
# Every command that could reach the network or change packages is a double.
prepare_sandbox() {
    mkdir -p "$sandbox/bin" "$sandbox/build" "$sandbox/tmp" \
        "$sandbox/host/usr/local/bin" "$sandbox/host/var/cache" \
        "$sandbox/host/etc/ssl/certs"
    echo fixture >"$sandbox/host/etc/ssl/certs/ca-certificates.crt"
    echo 'ID=ubuntu
VERSION_CODENAME=noble' >"$sandbox/host/etc/os-release"
    for tool in test id sha256sum grep sed sort uniq cmp mv cut tr env \
        ln chmod mkdir sleep stty cat bash gzip find tee; do
        ln -s "/usr/bin/$tool" "$sandbox/bin/$tool"
    done
    for tool in mktemp sudo apt-get apt-cache apt-config dpkg dpkg-query \
        aria2c whiptail curl flock tput stat rm tar systemd-detect-virt VBoxClient VBoxControl; do
        cp tests/fixtures/bootstrap-command.sh "$sandbox/bin/$tool"
        chmod 700 "$sandbox/bin/$tool"
    done
}

# Redirect system paths and shorten the refresh interval in a disposable
# script. Change into the sandbox for all subsequent tests and verify the
# substitutions before running the copy.
prepare_test_copy() {
    digest=$(printf 'fixture\n' | sha256sum)
    # These variables must remain literal until the copy runs.
    # shellcheck disable=SC2016
    sed -e "s|^PATH=.*|PATH=$sandbox/bin|" \
        -e "s|^readonly FAST_DIGEST=.*|readonly FAST_DIGEST=${digest%% *}|" \
        -e 's/^readonly REFRESH_INTERVAL=.*/readonly REFRESH_INTERVAL=0.1/' \
        -e "s|/tmp/stratum|$sandbox/tmp/stratum|g" \
        -e "s|/usr/local/|$sandbox/host/usr/local/|g" \
        -e "s|/usr/bin/apt-fast|$sandbox/host/usr/bin/apt-fast|g" \
        -e "s|/usr/sbin/|$sandbox/host/usr/sbin/|g" \
        -e "s|/sys/class/dmi/id/product_name|$sandbox/host/product_name|g" \
        -e "s| /opt| $sandbox/host/opt|g" \
        -e "s|/var/cache/|$sandbox/host/var/cache/|g" \
        -e "s| /etc/| $sandbox/host/etc/|g" \
        -e "s|=/etc/|=$sandbox/host/etc/|g" \
        -e 's/while \[ -n "\$path" \]/while [ "$path" != "$sandbox\/host" ]/' \
        -e 's/\[ -t 0 \] \&\& \[ -t 1 \]/[ "$scenario" != terminal ]/' \
        -e 's/user_id=$(id -u)/user_id=$(id -u); if [ "$scenario" = root ]; then user_id=0; fi/' \
        -e '/^    helper=\$!/a\
    echo "$helper" >"$sandbox/helper.pid"' \
        -e '/^    framework=\$!/a\
    echo "$$" >"$sandbox/bootstrap.pid"' \
        -e '/^    exit "\$child_status"/i\
    echo "$child_status" >"$sandbox/framework.status"' \
        bootstrap.sh >"$sandbox/bootstrap.sh"
    cd "$sandbox"
    verify_test_copy bootstrap.sh
}

# Check substitutions in $1 before allowing the test runner to use it.
verify_test_copy() {
    # Match complete assignments so an appended search path cannot pass.
    grep -Fxq "PATH=$sandbox/bin" "$1" || return 1
    grep -Fxq "readonly FAST_DIGEST=${digest%% *}" "$1" || return 1
    grep -Fxq "readonly REFRESH_INTERVAL=0.1" "$1" || return 1
    grep -Fxq "readonly FAST_CONFIG=$sandbox/host/etc/apt-fast.conf" "$1" || return 1
    grep -Fxq "readonly FAST_BINARY=$sandbox/host/usr/local/bin/apt-fast" "$1" || return 1
    grep -Fxq "readonly FAST_CACHE=$sandbox/host/var/cache/apt-fast-stratum" "$1" || return 1
    while IFS= read -r fragment; do
        grep -Fq -- "$fragment" "$1" || {
            echo "Missing sandbox substitution: $fragment" >&2
            return 1
        }
    done <<CHECKS
$sandbox/tmp/stratum.XXXXXXXXXX
$sandbox/host/etc/os-release
$sandbox/host/etc/ssl/certs/ca-certificates.crt
$sandbox/host/etc/apt/sources.list
$sandbox/host/usr/local/etc/apt-fast.conf
$sandbox/host/usr/bin/apt-fast
$sandbox/host/usr/sbin/apt-fast
$sandbox/host/usr/local/sbin/apt-fast
$sandbox/host/product_name
$sandbox/host/opt/VBoxGuestAdditions-
while [ "\$path" != "\$sandbox/host" ]
[ "\$scenario" != terminal ]
if [ "\$scenario" = root ]; then user_id=0; fi
echo "\$helper" >"\$sandbox/helper.pid"
CHECKS
    # The two quoted APT policy strings describe output from the dispatcher.
    sed -e "s|$sandbox/host/|HOST/|g" -e "s|$sandbox/tmp/|TMP/|g" \
        -e "s|list='/etc/apt/sources[.]list'|POLICY|" \
        -e "s|parts='/etc/apt/sources[.]list[.]d/'|POLICY|" "$1" >remaining || return 1
    if grep -En "(^|[^[:alnum:]_])/(etc/|opt([[:space:]/\"']|$)|usr/|sys/|var/cache/|tmp/stratum)" remaining >&2; then
        return 1
    else
        [ "$?" -eq 1 ]
    fi
}

# Create a release with a controllable child process for status, signal
# and cleanup tests. The child deliberately changes state only in the sandbox.
build_release() {
    cat >build/setup.sh <<'CHILD'
#!/bin/sh
[ -f VERSION ] && [ "$#" -eq 0 ] || exit 91
echo launched >>"$sandbox/events"
case "$scenario" in
    substitute)
        parent=${PWD%/*}
        mv "$parent" "$sandbox/original"
        ln -s "$sandbox/other" "$parent" ;;
    child_failure) exit 42 ;;
    child_cancel) exit 1 ;;
    child_signal)
        trap 'exit 23' TERM
        kill -TERM "$PPID"
        sleep 0.2
        ;;
    late_loss)
        : >"$sandbox/expire"
        sleep 0.4
        exit 47
        ;;
esac
exit 0
CHILD
    chmod 700 build/setup.sh
    echo 0.1.0 >build/VERSION
    tar -czf valid -C build setup.sh VERSION
    cp valid release
}

# Run scenario $1, expect status $2 and pass any remaining arguments to
# the script. Check launch count, workspace cleanup and helper termination.
run_case() {
    scenario=$1
    expected=$2
    shift 2
    export scenario
    : >events
    rm -f expire helper.pid
    status=0
    timeout 10 "$runner" ./bootstrap.sh "$@" >out 2>err || status=$?
    if [ "$status" != "$expected" ]; then
        cat err events >&2
        echo "$scenario expected $expected, got $status" >&2
        exit 1
    fi
    case "$scenario" in
    substitute | success | multi_source | repeat | child_* | late_loss | cleanup_failure) [ "$(grep -c '^launched$' events)" = 1 ] ;;
    *) if grep -q '^launched$' events; then exit 1; fi ;;
    esac
    case "$scenario" in
    malformed | reject_* | missing_entry)
        if grep -q '^tar -x' events; then exit 1; fi
        ;;
    esac
    if [ "$scenario" != cleanup_failure ] && [ "$scenario" != substitute ]; then
        [ -z "$(ls -A tmp)" ]
    fi
    if [ -f helper.pid ] && kill -0 "$(cat helper.pid)" 2>/dev/null; then
        echo "Refresh helper survived $scenario" >&2
        exit 1
    fi
    echo "ok $scenario"
}

# Run the verified bootstrap copy with a real M4 archive in a pseudo-terminal.
# $1 selects the dialog outcome and $2 is the expected status at both layers.
run_framework() {
    rm -f ready stopped bootstrap.pid framework.status helper.pid expire
    : >arguments
    tar -czf release -C framework setup.sh VERSION lib/ui.sh
    status=0
    env -i PATH=/usr/bin:/bin TERM=xterm SHELL=/bin/sh sandbox="$sandbox" \
        scenario=framework outcome="$1" timeout 12 script -qec 'exec /bin/sh ./bootstrap.sh' /dev/null \
        </dev/null >terminal 2>&1 &
    session=$!
    if [ "$1" = block ]; then
        ticks=0
        while [ ! -s ready ] && [ "$ticks" -lt 500 ]; do
            sleep 0.01
            ticks=$((ticks + 1))
        done
        if [ -s ready ]; then kill -TERM "$(cat bootstrap.pid)"; fi
    fi
    wait "$session" || status=$?
    if [ "$status" != "$2" ] || [ "$(cat framework.status)" != "$2" ]; then
        cat terminal >&2
        echo "M4 $1 expected $2, got $status" >&2
        exit 1
    fi
    if [ "$1" = invalid ]; then
        grep -q 'invalid VERSION' terminal
        [ ! -s arguments ]
    else
        grep -Fq "Stratum $(cat framework/VERSION)" terminal
        [ -s arguments ]
    fi
    if [ "$1" = block ]; then [ -s stopped ]; fi
    [ -z "$(ls -A tmp)" ]
    [ -s helper.pid ]
    if kill -0 "$(cat helper.pid)" 2>/dev/null; then exit 1; fi
    echo "ok framework $1"
}

prepare_sandbox
mkdir -p "$sandbox/framework/lib"
cp setup.sh VERSION "$sandbox/framework"
cp lib/ui.sh "$sandbox/framework/lib"
cp tests/fixtures/ui-whiptail.sh "$sandbox/dialog"
prepare_test_copy
# A missed terminal rewrite must stop the copy before the execution step.
sed '/!= terminal/s/!= terminal/!= missing/' bootstrap.sh >incomplete
if verify_test_copy incomplete 2>guard_error; then
    exit 1
fi
grep -q 'Missing sandbox substitution: .*terminal' guard_error
sed '/^PATH=/s/$/:ignored/' bootstrap.sh >incomplete
if verify_test_copy incomplete; then exit 1; fi

# Keep the redirected guest glob intact while introducing a host predicate.
for quoted_opt in '"/opt"' "'/opt'"; do
    cp bootstrap.sh incomplete
    printf '[ -e %s ]\n' "$quoted_opt" >>incomplete
    if verify_test_copy incomplete 2>guard_error; then exit 1; fi
    grep -Fq "[ -e $quoted_opt ]" guard_error
done
build_release

# Reject an extra operand or a traversal path even if the command includes
# the sandbox prefix. Both test targets remain inside the disposable tree.
echo keep >marker
status=0
scenario=guard bin/rm -f -- "$sandbox/host/etc/apt-fast.conf.1234567890" "$sandbox/marker" || status=$?
[ "$status" = 97 ] && [ -f marker ] || exit 1
status=0
scenario=guard bin/rm -f -- "$sandbox/tmp/../marker" || status=$?
[ "$status" = 97 ] && [ -f marker ] || exit 1

# Preflight and authorization failures must stop before installation.
runner=/bin/dash
run_case arguments 1 unexpected
[ ! -s events ]
run_case root 1
run_case terminal 1
sed -i s/ubuntu/fedora/ host/etc/os-release
run_case unsupported 1
sed -i s/fedora/ubuntu/ host/etc/os-release
mv bin/tee disabled-tee
run_case missing_startup 1
grep -Fq 'bootstrap (preflight): Missing startup tool: tee' err
[ ! -s events ]
mv disabled-tee bin/tee
run_case denied 1
run_case expired 1

# Reuse the same simulated host to exercise recovery after partial installs.
run_case insecure 1
run_case other_paths 1
run_case missing_origin 1
run_case wrong_candidate 1
run_case later_source 1
grep -Fq 'Cannot verify curl' err
if grep -q '^sudo -n env ' events; then exit 1; fi
repository=Other run_case wrong_origin 1
run_case update_failure 1

# Unsafe or ambiguous simulations must stop before the first package change.
for preview in upgrade removal unknown_summary mixed_summary; do
    run_case "$preview" 1
    grep -q 'APT' err
    [ ! -e curl ]
done
run_case tampered 1
[ -f curl ]
[ ! -e host/etc/apt-fast.conf ]
mv bin/tput disabled-tput
run_case missing_capability 1
grep -Fq 'bootstrap (dependencies): Unavailable: tput' err
mv disabled-tput bin/tput
run_case install_failure 1
# The comma-separated summary passed policy checks before the simulated failure.
grep -q '^sudo -n env ' events
# A fresh two-batch installation must share one verified policy snapshot.
rm curl
run_case multi_source 0
[ "$(grep -c '^apt-get --error-on=any update$' events)" = 1 ]
[ "$(grep -c '^apt-cache policy$' events)" = 1 ]
[ "$(grep -c '^sudo -n env ' events)" = 2 ]
cp host/etc/apt-fast.conf saved
runner=/bin/sh
mkdir host/usr/local/etc
chmod 600 host/usr/local/etc
run_case inaccessible 1
chmod 700 host/usr/local/etc
run_case repeat 0
if grep -q 'virtualbox-guest-' events; then exit 1; fi
[ -s helper.pid ]
cmp saved host/etc/apt-fast.conf
if grep -q '^apt-get ' events; then exit 1; fi
echo 'echo unexpected' >>host/etc/apt-fast.conf
run_case conflict 1
cp saved host/etc/apt-fast.conf
chmod 755 host/var/cache/apt-fast-stratum
run_case public_cache 1
grep -Fq 'Check APT-Fast installation and protected configuration' err
chmod 700 host/var/cache/apt-fast-stratum
echo leftover >host/var/cache/apt-fast-stratum/downloads/package
run_case leftover 1
[ -f host/var/cache/apt-fast-stratum/downloads/package ]
rm host/var/cache/apt-fast-stratum/downloads/package
chmod 777 host/etc/apt-fast.conf
run_case writable 1
chmod 644 host/etc/apt-fast.conf

# Guest packages must be ready before release retrieval, even on a 404.
export hypervisor=oracle
echo VirtualBox >host/product_name
container_guest=yes run_case repeat 0
if grep -q 'virtualbox-guest-' events; then exit 1; fi
rm host/product_name
sed -i s/ubuntu/debian/ host/etc/os-release
run_case repeat 0
if grep -q 'virtualbox-guest-' events; then exit 1; fi
sed -i s/debian/ubuntu/ host/etc/os-release
mkdir -p host/opt/VBoxGuestAdditions-existing
chmod 000 host/opt
run_case repeat 0
grep -q 'Cannot inspect' err
chmod 700 host/opt
run_case repeat 0
grep -q 'Keeping that installation' err
rmdir host/opt/VBoxGuestAdditions-existing
rm whiptail
run_case guest_failure 1
[ ! -e virtualbox-guest-utils ]
if grep -q 'releases/latest' events; then exit 1; fi
run_case guest_http 1
grep -q '404 for stratum.tar.gz' err
grep -q 'install whiptail virtualbox-guest-utils virtualbox-guest-x11$' events
mv bin/VBoxClient disabled-client
run_case missing_client 1
grep -q 'VBoxClient or VBoxControl is unavailable' err
mv disabled-client bin/VBoxClient
[ -f virtualbox-guest-utils ] && [ -f virtualbox-guest-x11 ] || exit 1
run_case repeat 0
if grep -q '^sudo -n env ' events; then exit 1; fi
export hypervisor=kvm
echo VirtualBox >host/product_name
rm virtualbox-guest-x11
run_case repeat 0
grep -q 'install virtualbox-guest-x11$' events
rm host/product_name
unset hypervisor

# Transport failures, interruption and framework exit-status propagation.
for failure in tls http redirect partial refresh_loss; do run_case "$failure" 1; done
run_case interrupted 143
run_case hangup 129
run_case interrupt 130
run_case child_failure 42
run_case child_cancel 1
run_case child_signal 23
run_case late_loss 47
grep -q 'Authorization refresh failed' err

# Replace the guard with the controlled dialog only for the M4 cases.
mv bin/whiptail guard
cp dialog bin/whiptail
chmod 700 bin/whiptail
run_framework 0 0
run_framework 255 1
run_framework block 143
echo invalid >framework/VERSION
run_framework invalid 1
mv guard bin/whiptail

# Rebuild the archive for each unsafe layout. Fail if extraction was attempted.
echo corrupt >release
run_case malformed 1
# Different spellings of the same file or root must not bypass uniqueness.
tar -czf release -C build setup.sh VERSION ./VERSION
run_case reject_normalized_duplicate 1
tar -czf release -C build --no-recursion . ./ setup.sh VERSION
run_case reject_duplicate_root 1

# A shared parent may be implied by files or named explicitly once.
mkdir build/lib
echo first >build/lib/a
echo second >build/lib/b
tar -czf release -C build setup.sh VERSION lib/a lib/b
run_case success 0
tar -czf release -C build --no-recursion . setup.sh VERSION lib lib/a lib/b
run_case success 0

ln -s VERSION build/link
ln build/VERSION build/hardlink
mkfifo build/pipe
for entry in link hardlink pipe setup.sh; do
    tar -czf release -C build setup.sh VERSION "$entry"
    run_case "reject_$entry" 1
done
for name in ../outside /absolute 'a/../../outside' 'bad name' 'VERSION/child'; do
    echo bad >build/extra
    tar -czf release -C build --transform="s|extra|$name|" setup.sh VERSION extra
    run_case "reject_$name" 1
done
long_name=$(printf '%0130d' 0)
tar --format=pax -czf release -C build --transform="s|extra|$long_name/../../outside|" setup.sh VERSION extra
run_case reject_pax 1
tar --format=gnu -czf release -C build --transform="s|extra|$long_name|" setup.sh VERSION extra
run_case success 0
tar -czf release -C build VERSION
run_case missing_entry 1
chmod 600 build/setup.sh
tar -czf release -C build setup.sh VERSION
run_case nonexecutable 1

# Cleanup must preserve unrelated files and the original child status.
cp valid release
mkdir other
echo safe >other/marker
run_case substitute 0
grep -q 'Workspace identity changed' err
[ "$(cat other/marker)" = safe ]
[ -L "$(find tmp -type l -print -quit)" ]
run_case cleanup_failure 0
grep -q 'Could not remove' err
