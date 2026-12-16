#!/usr/bin/env bash
# Run from the trusted release root provided by bootstrap.

# Report an initialization failure without reproducing untrusted content.
fail() {
    printf 'setup: %s\n' "$1" >&2
    exit 1
}

# Restore the caller's terminal if a failed dialog left it in raw mode.
# shellcheck disable=SC2329
restore_terminal() {
    if (($? != 0)); then
        stty "$terminal_state" || printf 'setup: Could not restore terminal settings.\n' >&2
    fi
}

trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

(($# == 0)) || fail 'Expected no arguments.'
((EUID != 0 && UID != 0)) || fail 'Run as a standard user.'

[[ -f ./VERSION && -r ./VERSION && ! -L ./VERSION ]] || fail 'Missing or unreadable VERSION.'
# read also sets version when the final line has no newline.
IFS= read -r version <./VERSION || [[ -n $version ]] || fail 'Missing or invalid VERSION.'
[[ $version =~ ^[0123456789]+\.[0123456789]+\.[0123456789]+$ ]] || fail 'Missing or invalid VERSION.'
printf 'Stratum %s\n' "$version" >&2 || exit 1

[[ -d ./lib && ! -L ./lib && -f ./lib/ui.sh && ! -L ./lib/ui.sh && -r ./lib/ui.sh ]] ||
    fail 'Missing or unreadable lib/ui.sh.'
unset -f ui_message
source ./lib/ui.sh || fail 'Could not load lib/ui.sh.'
declare -F ui_message >/dev/null || fail 'lib/ui.sh did not define ui_message.'

if [[ -t 0 && -t 1 ]]; then
    terminal_state=$(stty -g) || fail 'Could not save terminal settings.'
    trap restore_terminal EXIT
fi

if ! ui_message 'Stratum' "Welcome to Stratum $version"; then
    fail 'Welcome dialog was not acknowledged.'
fi
