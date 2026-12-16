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
    for value in '' ' ' '1' '1.2' '1.2.3.4' 'v1.2.3' '1.2.3 ' '1.2.3\r\n' '$(/usr/bin/touch ../executed)'; do
        printf '%b' "$value" >VERSION
        reject VERSION
        [[ $(<"$sandbox/errors") == 'setup: Missing or invalid VERSION.' ]] || fail 'unsafe diagnostic'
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
    mv "$sandbox/bin/stty" "$sandbox/saved-stty"
    reject 'Could not save terminal settings'
    mv "$sandbox/saved-stty" "$sandbox/bin/stty"
    welcome 12.30.4 0 'Stratum 12.30.4'
    printf "1.2.3\nextra\n" >VERSION
    welcome 1.2.3 0 Stratum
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
for tool in bash stty; do ln -s "/usr/bin/$tool" "$sandbox/bin/$tool"; done
cp setup.sh "$sandbox/setup"
cp VERSION "$sandbox/version"
cp setup.sh VERSION "$sandbox/root"
cp lib/ui.sh "$sandbox/root/lib"
cp tests/fixtures/ui-whiptail.sh "$sandbox/fixture"
env -i TERM=xterm SHELL=/bin/bash PATH=/usr/bin:/bin sandbox="$sandbox" \
    timeout 25 script -qec '/bin/bash tests/unit/setup.sh --child' /dev/null </dev/null
[[ -f $sandbox/complete ]] || fail 'child ended early'
printf '%s\n' 'Setup tests passed.'
