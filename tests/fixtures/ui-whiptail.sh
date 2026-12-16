#!/bin/bash
# Record every argument, including repeat invocations, without losing newlines.
set -eu
printf '%s\0' "$@" >>"${sandbox:?}/arguments"
# M4 cases deliberately leave a private pseudo-terminal in raw input modes.
# The shared UI suite also uses signal and has no terminal recovery wrapper.
case ${outcome:?} in
ignore | block | dirty)
    stty -echo -icanon
    ;;
esac
case $outcome in
ignore)
    # A single process that refuses TERM. A natural timeout fails the test.
    trap '' TERM
    printf '%s %s\n' "$$" "$PPID" >"$sandbox/ready"
    if read -r -t 10 <>"$sandbox/pipe"; then exit 98; fi
    : >"$sandbox/expired"
    exit 98
    ;;
block)
    # Publish readiness after installing a handler. Simulate a late OK so
    # the framework must give its own signal precedence over this result.
    trap 'printf "%s\n" stopped >"$sandbox/stopped"; sleep 0.15; exit 0' TERM
    printf '%s %s\n' "$$" "$PPID" >"$sandbox/ready"
    for ((tick = 0; tick < 200; tick++)); do
        sleep 0.02
    done
    exit 98
    ;;
dirty | signal) kill -TERM "$$" ;;
error)
    printf '%s\n' 'fixture rendering error' >&2
    exit 255
    ;;
*) exit "$outcome" ;;
esac
