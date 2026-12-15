#!/usr/bin/env bash
# Run from the repository root as an ordinary user.
set -euo pipefail
umask 077
((EUID != 0)) || exit 1

# Report the failed expectation even when the child runs under script.
fail() {
    printf 'UI test failed: %s\n' "$1" >&2
    exit 1
}

# Snapshot caller state, including the targets of the three standard streams.
snapshot() {
    printf '%s\n' "$PWD" "$PATH" "$title" "$message" "${TERM-}" "$SHELLOPTS" "$BASHOPTS" "$ui_whiptail"
    trap -p USR1
    /usr/bin/readlink /proc/$$/fd/{0,1,2}
}

# Compare state in the calling shell. Keep snapshot output off the terminal
# without redirecting the parent shell's descriptors. Capture flags outside
# command substitution because Bash can clear errexit in the subshell.
check_state() {
    [[ "$-:$(snapshot)" == "$initial" ]] || fail 'caller state changed'
}

# Check an unsuccessful preflight. $1 names the expected diagnostic,
# remaining arguments go to the function. No dialog may have started.
reject() {
    local reason=$1 status=0
    shift
    ui_message "$@" 2>"$sandbox/errors" || status=$?
    [[ $status == 1 && ! -e $sandbox/arguments ]] || fail "$reason preflight"
    local diagnostic
    diagnostic=$(<"$sandbox/errors")
    [[ $diagnostic == *"$reason"* && $diagnostic != *secret* ]] || fail "$reason diagnostic ($diagnostic)"
}

# Check one invocation, its exact argument record and the normalized result.
# $1 selects the fixture outcome and $2 is the expected function status.
dialog() {
    local status=0
    export outcome=$1
    : >"$sandbox/arguments"
    ui_message "$title" "$message" 2>"$sandbox/errors" || status=$?
    [[ $status == "$2" ]] || fail "status for $1"
    /usr/bin/cmp "$sandbox/expected" "$sandbox/arguments" || fail 'argument boundaries or call count'
    case $1 in
    error) [[ $(<"$sandbox/errors") == 'fixture rendering error' ]] || fail 'lost diagnostic' ;;
    signal) : ;;
    *) [[ ! -s $sandbox/errors ]] || fail "unexpected diagnostic for $1" ;;
    esac
    check_state
}

# Use a real pseudo-terminal with an empty command search path until the
# fixture is ready. Neither missing nor broken commands can reach host tools.
run_cases() {
    export PATH="$sandbox/bin"
    local title='--help' message
    message=$'--yesno "quoted" * $(/usr/bin/touch unexpected)\nsecond line\n'
    trap ':' USR1
    # A readonly name in the caller must not prevent a checked call returning.
    readonly ui_whiptail=reserved
    local initial
    initial="$-:$(snapshot)"
    for pass in 1 2; do
        # The clean child receives absolute paths from the parent.
        # shellcheck source=/dev/null
        source "${library:?}" </dev/null >"$sandbox/out" 2>"$sandbox/errors"
        [[ ! -s $sandbox/out && ! -s $sandbox/errors ]] || fail "source $pass"
        check_state
    done

    reject whiptail secret secret
    local tool="$PATH/whiptail"
    printf '#!/missing/interpreter\n' >"$tool"
    reject whiptail secret secret
    /usr/bin/chmod 700 "$tool"
    reject "$tool" secret secret
    /usr/bin/cp "${fixture:?}" "$tool"

    reject nonempty
    reject nonempty secret
    reject nonempty secret secret extra
    reject nonempty '' secret
    reject nonempty secret ''
    reject terminal secret secret </dev/null
    reject terminal secret secret >"$sandbox/out"
    unset TERM
    reject TERM secret secret
    TERM='' reject TERM secret secret
    TERM=dumb reject TERM secret secret
    export TERM=xterm
    check_state

    printf '%s\0' "--title=$title" --msgbox -- "$message" 0 0 >"$sandbox/expected"
    dialog 0 0
    dialog 1 1
    dialog 255 1
    dialog error 1
    dialog signal 1
    title='New "title" *'
    message='Another message'
    initial="$-:$(snapshot)"
    printf '%s\0' "--title=$title" --msgbox -- "$message" 0 0 >"$sandbox/expected"
    dialog 0 0
    [[ ! -e unexpected ]] || fail 'message executed'
    : >"$sandbox/complete"
}

if [[ ${1-} == --child ]]; then
    cd "$sandbox"
    run_cases
    exit 0
fi

sandbox=$(mktemp -d /tmp/stratum-ui.XXXXXXXX)
trap 'rm -rf -- "$sandbox"' EXIT
mkdir "$sandbox/bin"
# The fixed child command keeps test data out of the shell command string.
env -i TERM=xterm SHELL=/bin/bash PATH=/usr/bin:/bin sandbox="$sandbox" \
    library="$PWD/lib/ui.sh" fixture="$PWD/tests/fixtures/ui-whiptail.sh" \
    script -qec '/bin/bash tests/unit/ui.sh --child' /dev/null </dev/null
[[ -f $sandbox/complete ]] || fail 'child ended early'
printf '%s\n' 'UI tests passed.'
