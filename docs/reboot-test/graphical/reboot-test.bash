#!/usr/bin/env bash

# This script:       ~/src/reboot-test.bash
# Reboot state file: ~/src/.reboot-state/reboot-check.step

set -euo pipefail

REBOOT_STATE_DIR="$HOME/src/.reboot-state"
REBOOT_STATE_FILE="$REBOOT_STATE_DIR/reboot-check.step"

# State functions
get_state() {
    local s
    s="$(< "$REBOOT_STATE_FILE")"
    s=${s//[$'\t\r\n ']/}
    printf '%s\n' "${s:-START}" # empty -> START
}

set_state() {
    local tmp="$REBOOT_STATE_FILE.tmp.$$"
    printf '%s\n' "$1" > "$tmp"
    sync "$tmp"
    mv -f "$tmp" "$REBOOT_STATE_FILE"
}

main() {
    local state="$(get_state)"
    echo "$(date -Is) running with state=$state"

    case "$state" in
        START)
            if ! systemctl is-active --quiet reboot-check.service; then
                if ! systemctl daemon-reload; then
                    echo "systemctl --user daemon-reload failed" >&2
                    echo "exiting script" >&2
                    exit 1
                fi
                if ! systemctl enable reboot-check.service; then
                    echo "systemctl --user enable reboot-check.service failed" >&2
                    echo "exiting script" >&2
                    exit 1
                fi
            fi

            set_state POST_REBOOT
            echo -e "\"Rebooting in 10 seconds\""
            sleep 10
            systemctl reboot -i
            ;;
        POST_REBOOT)
            set_state DONE
            systemctl disable reboot-check.service
            ;;
        DONE)
            echo "Reboot test successful. Congradulations!"
            ;;
        *)
            if systemctl is-enabled --quiet reboot-check.service 2>&1; then
                systemctl disable reboot-check.service
                echo "disabling reboot-check.service" >&2
            fi
            echo "ERROR: unknown state, '$state', in state file" >&2
            exit 1
            ;;
    esac

}

main
