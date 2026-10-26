#!/usr/bin/env bash
set -euo pipefail

# ~/src/reboot-check.bash

REBOOT_STATE_DIR="$HOME/src/manual/.reboot-state"
REBOOT_STATE_FILE="$REBOOT_STATE_DIR/reboot-check.step"

# State functions
get_state() {
    local s
    s="$(< "$REBOOT_STATE_FILE")"
    s=${s//[$'\t\r\n ']/}
    printf '%s\n' "${s:-START}" # empty -> START
}

set_state() {
    mkdir -p "$REBOOT_STATE_DIR"
    local tmp="$REBOOT_STATE_FILE.tmp.$$"
    printf '%s\n' "$1" > "$tmp"
    sync "$tmp"
    mv -f "$tmp" "$REBOOT_STATE_FILE"
}

main() {
    if [[ "${1:-}" == "--reset" ]]; then
        echo "Resetting process..."
        set_state START
    fi

    local state="$(get_state)"
    echo "$(date -Is) running with state=$state"

    case "$state" in
        START)
            set_state POST_REBOOT
            echo -e "\"Rebooting in 10 seconds\""
            sleep 10
            sudo reboot
            ;;
        POST_REBOOT)
            set_state AWAITING_INPUT
            echo -e "Run \"./reboot-test.bash --resume\" to resume process"
            echo -e "Else run \"./reboot-test.bash --reset\" to reset process to START state"
            ;;
        AWAITING_INPUT)
            if [[ "${1:-}" == "--resume" ]]; then
                echo "User Input Test"
                echo -e "---------------\n"

                read -p "Enter anything: " user_input
                echo "The user entered $user_input"
                set_state DONE
            fi
            ;;
        DONE)
            echo "Reboot test successful. Congradulations!"
            ;;
        *)
            echo "ERROR: unknown state, '$state', in state file" >&2
            exit 1
            ;;
    esac

}

main "$@"
