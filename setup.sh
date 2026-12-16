#!/usr/bin/env bash
# Run from the trusted release root provided by bootstrap.

# Report an initialization failure without reproducing untrusted content.
fail() {
    printf 'setup: %s\n' "$1" >&2
    exit 1
}

# Bash read skips NULs. Compare the original bytes including the optional LF.
read_version() {
    local LC_ALL=C ending=$'\n'
    [[ -f ./VERSION && -r ./VERSION && ! -L ./VERSION ]] || return 1
    IFS= read -r version <./VERSION || ending=''
    [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || return 1
    printf '%s%s' "$version" "$ending" | cmp -s - ./VERSION
}

# Check the kernel parent field immediately before acting on a PID.
# $1 is the candidate process and $2 its expected parent.
is_child() {
    local key value
    while read -r key value; do
        # A zombie is already finished. Leave reaping to wait.
        [[ $key == State: && $value == Z* ]] && return 1
        if [[ $key == PPid: ]]; then
            [[ $value == "$2" ]]
            return
        fi
    done 2>/dev/null <"/proc/$1/status"
    return 1
}

# Bash defers traps while ui_message waits for Whiptail. Forward TERM to
# the worker's direct child and let the worker reap it. A short-lived child
# during command lookup may precede the dialog, so track changes until exit.
stop_dialog() {
    local children="/proc/$worker/task/$worker/children" pid previous='' ticks=0
    # Cancel startup even before a dialog PID exists. During presentation
    # Bash defers the worker's TERM trap until its foreground child returns.
    is_child "$worker" "$BASHPID" || return 0
    kill -TERM "$worker" 2>/dev/null || :
    while is_child "$worker" "$BASHPID"; do
        pid=''
        IFS=' ' read -r pid 2>/dev/null <"$children" || :
        if [[ $pid =~ ^[0-9]+$ && $pid != "$previous" ]] && is_child "$pid" "$worker"; then
            kill -TERM "$pid" 2>/dev/null || :
            previous=$pid
            ticks=0
        elif [[ -n $previous && $pid == "$previous" ]]; then
            # A dialog that ignores TERM must not hold the workspace forever.
            ((ticks += 1))
            if ((ticks == 200)) && is_child "$pid" "$worker"; then
                kill -KILL "$pid" 2>/dev/null || :
            fi
        fi
        sleep 0.01
    done
}

# Latch the first signal ($1 is its exit status), including during launch.
interrupt() {
    trap '' HUP INT TERM
    interrupted=$1
    if [[ -n $worker ]]; then
        stop_dialog
    elif [[ $launching == no ]]; then
        exit "$interrupted"
    fi
}

# Run only in the supervising shell after the worker has been reaped.
# An EXIT trap preserves the primary status even if the terminal disappeared.
restore_terminal() {
    if (($1 != 0)); then
        stty "$terminal_state" || printf 'setup: Could not restore terminal settings.\n' >&2
    fi
}

interrupted=''
worker=
launching=no
trap 'interrupt 129' HUP
trap 'interrupt 130' INT
trap 'interrupt 143' TERM

(($# == 0)) || fail 'Expected no arguments.'
((EUID != 0 && UID != 0)) || fail 'Run as a standard user.'
read_version || fail 'Missing, unreadable or invalid VERSION.'
printf 'Stratum %s\n' "$version" >&2 || exit 1

[[ -d ./lib && ! -L ./lib && -f ./lib/ui.sh && ! -L ./lib/ui.sh && -r ./lib/ui.sh ]] ||
    fail 'Missing or unreadable lib/ui.sh.'
unset -f ui_message
source ./lib/ui.sh || fail 'Could not load lib/ui.sh.'
declare -F ui_message >/dev/null || fail 'lib/ui.sh did not define ui_message.'
[[ -r /proc/self/task/$BASHPID/children ]] || fail 'Cannot supervise the welcome dialog.'

# Leave redirected stream diagnostics to the UI library. Save the exact
# caller settings before Whiptail can change them, including non-defaults.
if [[ -t 0 && -t 1 ]]; then
    if ! terminal_state=$(stty -g) || [[ -z $terminal_state ]]; then
        fail 'Could not save terminal settings.'
    fi
    trap 'restore_terminal "$?"' EXIT
fi

# Read permission to display from the coprocess pipe. Descriptors 3 and 4
# preserve the caller's streams until the supervisor registers this worker.
welcome_worker() {
    local permission
    # Keep the worker available to reap Whiptail on a group signal.
    trap 'exit 1' HUP TERM
    IFS= read -r permission && [[ $permission == start ]] || exit 1
    exec 0<&3 1>&4 3<&- 4>&- || exit 1
    if ui_message 'Stratum' "Welcome to Stratum $version"; then
        exit 0
    fi
    exit 1
}

launching=yes
{
    coproc welcome_worker
} 3<&0 4>&1
worker=$!
launching=no
# A signal can close the reader even while we are sending permission.
# Keep the supervisor alive to reap the worker and preserve the signal status.
trap '' PIPE
if [[ -n $interrupted ]] || ! printf 'start\n' >&"${COPROC[1]}"; then
    stop_dialog
fi
result=0
wait "$worker" || result=$?
worker=''
if [[ -n $interrupted ]]; then
    # A trapped signal can interrupt wait. Reap any remaining child.
    wait
    exit "$interrupted"
fi
((result == 0)) || fail 'Welcome dialog was not acknowledged.'
