# shellcheck shell=bash

# Display a single OK dialog on the caller's terminal. Pass a single-line
# title ($1) and plain text ($2). Check the return in a conditional even
# under errexit. Only acknowledgement returns 0. All other results return 1.
ui_message() {
    if [[ $# != 2 || -z $1 || -z $2 ]]; then
        printf '%s\n' 'ui_message requires a nonempty title and message.' >&2
        return 1
    fi
    if [[ ! -t 0 || ! -t 1 ]]; then
        printf '%s\n' 'ui_message requires terminal input and output.' >&2
        return 1
    fi
    if [[ -z ${TERM-} || $TERM == dumb ]]; then
        printf '%s\n' 'ui_message requires a usable TERM setting.' >&2
        return 1
    fi

    # Function arguments are private even if the caller has readonly variables.
    # Keep the resolved executable in $3 for both validation and invocation.
    set -- "$1" "$2" "$(type -P whiptail)"
    if [[ ! -f $3 || ! -x $3 ]]; then
        printf '%s\n' 'ui_message requires an executable whiptail on PATH.' >&2
        return 1
    fi

    # Bind the title and end option parsing before the message. Zero
    # dimensions request automatic sizing. Escape and errors can both be 255.
    if "$3" --title="$1" --msgbox -- "$2" 0 0; then
        return 0
    fi
    return 1
}
