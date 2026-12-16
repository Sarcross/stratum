#!/usr/bin/env bash
# Exercise the real entry point in a private release with a simulated dialog.
set -euo pipefail
umask 077
((EUID != 0)) || exit 1

# Identify a failed assertion and preserve the last diagnostic.
fail() {
    printf 'setup test failed: %s\n' "$1" >&2
    /usr/bin/cat "$sandbox/errors" >&2
    exit 1
}

# Run with a restricted PATH. $1 is the expected status, $2 the diagnostic,
# remaining arguments are passed to setup. Record calls outside the release.
check() {
    local expected=$1 diagnostic=$2 status=0
    shift 2
    : >"$sandbox/arguments"
    PATH="$sandbox/bin" ./setup.sh "$@" 2>"$sandbox/errors" || status=$?
    [[ $status == "$expected" && $(<"$sandbox/errors") == *"$diagnostic"* ]] || fail "$diagnostic ($status)"
}

# No Whiptail call is allowed for these failures.
reject() {
    check 1 "$@"
    [[ ! -s $sandbox/arguments ]] || fail 'unexpected dialog'
}

# Compare exactly one complete invocation, including a version read at run time.
welcome() {
    local version=$1
    shift
    check "$@"
    printf '%s\0' --title=Stratum --msgbox -- "Welcome to Stratum $version" 0 0 >"$sandbox/expected"
    cmp "$sandbox/arguments" "$sandbox/expected" || fail "welcome $version"
    [[ $(head -1 "$sandbox/errors") == "Stratum $version" ]] || fail 'version diagnostic'
}

# Send $1 solely to the framework while its worker is waiting. $2 is the
# expected exit code. Optional $3 selects a TERM-resistant fixture.
# Reset INT ignored by non-interactive asynchronous Bash.
interrupt() {
    local framework dialog worker before status=0
    before=$(stty -g)
    rm -f "$sandbox/ready" "$sandbox/stopped"
    PATH="$sandbox/bin" outcome=${3-block} /usr/bin/env --default-signal=INT ./setup.sh <&0 2>"$sandbox/errors" &
    framework=$!
    for ((tick = 0; tick < 300; tick++)); do
        [[ -s $sandbox/ready ]] && break
        sleep 0.01
    done
    [[ -s $sandbox/ready ]] || fail 'dialog timeout'
    read -r dialog worker <"$sandbox/ready"
    kill -s "$1" "$framework"
    # A later TERM during the delayed acknowledgement cannot replace HUP.
    if [[ $1 == HUP ]]; then
        for ((tick = 0; tick < 100; tick++)); do
            [[ -s $sandbox/stopped ]] && break
            sleep 0.005
        done
        kill -TERM "$framework"
    fi
    wait "$framework" || status=$?
    [[ $status == "$2" ]] || fail "$1 returned $status"
    if [[ ${3-} == ignore ]]; then
        [[ ! -e $sandbox/expired ]] || fail 'TERM-resistant dialog timed out'
    else
        [[ -s $sandbox/stopped ]] || fail 'missing TERM handler marker'
    fi
    [[ $(stty -g) == "$before" ]] || fail "terminal after $1 ${3-block}"
    if kill -0 "$dialog" 2>/dev/null || kill -0 "$worker" 2>/dev/null; then
        fail 'surviving dialog or worker'
    fi
}

# Supply an inherited function that must never stand in for the library.
ui_message() {
    : >"$sandbox/inherited"
}

# Exercise initialization, presentation and recovery in one pseudo-terminal.
run_cases() {
    cd "$sandbox/root"
    export outcome=0
    export -f ui_message
    local original value
    original=$(<VERSION)
    cp lib/ui.sh "$sandbox/library"
    # Expand only when the test library is sourced.
    # shellcheck disable=SC2016
    printf '%s\n' ': >"$sandbox/sourced"' >lib/ui.sh
    reject arguments extra
    sed 's/EUID != 0/0 != 0/' "$sandbox/setup" >setup.sh
    grep -q '0 != 0' setup.sh
    reject 'standard user'
    cp "$sandbox/setup" setup.sh
    rm VERSION
    reject VERSION
    ln -s "$sandbox/version" VERSION
    reject VERSION
    rm VERSION
    cp "$sandbox/version" VERSION
    chmod 000 VERSION
    reject VERSION
    chmod 600 VERSION
    # Include literal shell syntax as untrusted file contents.
    # shellcheck disable=SC2016
    for value in '' ' ' '1' '1.2' '1.2.3.4' 'v1.2.3' '1.2.3 ' '1.2.3\r\n' '1.2.3\n\n' '1.2.3\n4' '1.2.\0003' '1.2.3\n\000' '$(/usr/bin/touch ../executed)'; do
        printf '%b' "$value" >VERSION
        reject VERSION
        [[ $(<"$sandbox/errors") == 'setup: Missing, unreadable or invalid VERSION.' ]] || fail 'unsafe diagnostic'
    done
    [[ ! -e $sandbox/sourced && ! -e $sandbox/executed ]] || fail 'unsafe initialization'
    printf 12.30.4 >VERSION
    reject ui_message
    printf '%s\n' 'ui_message() { exit 42; }' 'return 1' >lib/ui.sh
    reject lib/ui.sh
    chmod 000 lib/ui.sh
    reject lib/ui.sh
    rm -f lib/ui.sh
    reject lib/ui.sh
    ln -s "$sandbox/library" lib/ui.sh
    reject lib/ui.sh
    rm -f lib/ui.sh
    cp "$sandbox/library" lib/ui.sh
    reject whiptail
    cp "$sandbox/fixture" "$sandbox/bin/whiptail"
    chmod 700 "$sandbox/bin/whiptail"
    # Simulate a signal between setting the launch flag and forking.
    # shellcheck disable=SC2016
    sed '/^launching=yes$/a kill -TERM "$$"' "$sandbox/setup" >setup.sh
    check 143 Stratum
    [[ ! -s $sandbox/arguments ]] || fail 'dialog after launch interruption'
    # Interrupt the parent after the worker installs its deferred trap.
    # Use builtins for the pause so there is no dialog PID to terminate yet.
    # shellcheck disable=SC2016
    sed '/^    trap .* HUP TERM$/a\
    kill -TERM "$$"\
    for ((i = 0; i < 50000; i++)); do :; done' "$sandbox/setup" >setup.sh
    check 143 Stratum
    [[ ! -s $sandbox/arguments ]] || fail 'dialog after post-fork interruption'
    # Hold the worker until TERM is latched, then keep the parent between
    # fork and PID registration long enough to expose an ungated launch.
    # shellcheck disable=SC2016
    sed '/^    trap .* HUP TERM$/a\
    while [[ ! -s $sandbox/latched ]]; do ((SECONDS < 3)) || exit 98; done\
    : >"$sandbox/worker-ready"
/^worker=\$!$/i\
kill -TERM "$$"\
[[ $interrupted == 143 && -z $worker ]] || exit 97\
printf "%s\\n" "$!" >"$sandbox/latched"\
while [[ ! -e $sandbox/worker-ready ]]; do ((SECONDS < 3)) || exit 99; sleep 0.01; done\
sleep 0.2' "$sandbox/setup" >setup.sh
    check 143 Stratum
    [[ -s $sandbox/latched && -e $sandbox/worker-ready ]] || fail 'missing pre-registration interrupt'
    [[ ! -s $sandbox/arguments ]] || fail 'dialog before worker registration'
    if kill -0 "$(<"$sandbox/latched")" 2>/dev/null; then fail 'unreaped launch worker'; fi
    cp "$sandbox/setup" setup.sh
    mv "$sandbox/bin/stty" "$sandbox/saved-stty"
    reject 'Could not save terminal settings'
    mv "$sandbox/saved-stty" "$sandbox/bin/stty"
    welcome 12.30.4 0 'Stratum 12.30.4'
    cp "$sandbox/version" VERSION
    TERM=dumb reject TERM
    reject terminal </dev/null
    reject terminal >"$sandbox/out"
    # Preserve a non-default erase character as well as echo and canonical mode.
    local before initial
    initial=$(stty -g)
    stty erase '^A' echo icanon
    before=$(stty -g)
    for outcome in 1 255 error signal dirty; do
        welcome "$original" 1 'not acknowledged'
        [[ $(stty -g) == "$before" ]] || fail "terminal after $outcome"
        if [[ $outcome == error ]]; then grep -q 'fixture rendering error' "$sandbox/errors"; fi
    done
    outcome=0
    welcome "$original" 0 Stratum
    interrupt TERM 143
    interrupt INT 130
    interrupt HUP 129
    mkfifo "$sandbox/pipe"
    interrupt TERM 143 ignore
    stty "$initial"
    welcome "$original" 0 Stratum
    welcome "$original" 0 Stratum
    cmp "$sandbox/setup" setup.sh
    cmp "$sandbox/library" lib/ui.sh
    cmp "$sandbox/version" VERSION
    [[ ! -e $sandbox/inherited ]] || fail 'used inherited function'
    : >"$sandbox/complete"
}

if [[ ${1-} == --child ]]; then
    run_cases
    exit 0
fi

sandbox=$(mktemp -d /tmp/stratum-setup.XXXXXXXX)
trap 'rm -rf -- "$sandbox"' EXIT
mkdir -p "$sandbox/bin" "$sandbox/root/lib"
for tool in bash cmp sleep stty; do ln -s "/usr/bin/$tool" "$sandbox/bin/$tool"; done
cp setup.sh "$sandbox/setup"
cp VERSION "$sandbox/version"
cp setup.sh VERSION "$sandbox/root"
cp lib/ui.sh "$sandbox/root/lib"
cp tests/fixtures/ui-whiptail.sh "$sandbox/fixture"
env -i TERM=xterm SHELL=/bin/bash PATH=/usr/bin:/bin sandbox="$sandbox" \
    timeout 25 script -qec '/bin/bash tests/unit/setup.sh --child' /dev/null </dev/null
[[ -f $sandbox/complete ]] || fail 'child ended early'
printf '%s\n' 'Setup tests passed.'
