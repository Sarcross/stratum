#!/bin/bash
# Record every argument, including repeat invocations, without losing newlines.
set -eu
printf '%s\0' "$@" >>"${sandbox:?}/arguments"
case ${outcome:?} in
dirty)
    stty -echo -icanon
    kill -TERM "$$"
    ;;
signal) kill -TERM "$$" ;;
error)
    printf '%s\n' 'fixture rendering error' >&2
    exit 255
    ;;
*) exit "$outcome" ;;
esac
