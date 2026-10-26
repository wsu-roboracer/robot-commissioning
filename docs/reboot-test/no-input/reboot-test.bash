#!/usr/bin/env bash

# This script   ->   /usr/local/bin/reboot-test
# Reboot state file: /var/lib/reboot-test/reboot-check.step

set -euo pipefail

REBOOT_STATE_DIR="${STATE_DIRECTORY:-/var/lib/reboot-test}"
REBOOT_STATE_FILE="$REBOOT_STATE_DIR/reboot-check.step"

# Observability functions
log() {
    printf '%s\n' "$(date -Is)" "$*" >&2
}

canonical_state_file() {
    readlink -f -- "$REBOOT_STATE_FILE" 2> /dev/null || printf '%s\n' "$REBOOT_STATE_FILE"
}

# State functions
get_state() {
    local s

    if [[ ! -e "$REBOOT_STATE_FILE" ]]; then
        set_state START
        printf 'START\n'
        return 0
    fi

    s="$(< "$REBOOT_STATE_FILE")"
    s=${s//[$'\t\r\n ']/}

    printf '%s\n' "${s:-START}"
}

set_state() {
    local tmp
    # mktemp here accounts for unbound variable error
    tmp="$(mktemp -- "$REBOOT_STATE_DIR/.reboot-check.step.tmp.XXXXXX")" || {
        log "set_state: mktemp failed in $REBOOT_STATE_DIR"
        exit 1
    }

    printf '%s\n' "$1" > "$tmp"
    sync "$tmp"
    mv -f -- "$tmp" "$REBOOT_STATE_FILE"

    local ino
    ino=$(stat -c %i -- "$REBOOT_STATE_FILE")
    log "set_state '$1' -> $REBOOT_STATE_FILE (inode $ino)"
}

main() {
    mkdir -p "$REBOOT_STATE_DIR"

    local state="$(get_state)"
    echo "$(date -Is) running with state=$state (state_file: $REBOOT_STATE_FILE)"

    case "$state" in
        START)
            if ! systemctl is-active --quiet reboot-check.service 2>&1; then
                if ! systemctl daemon-reload 2>&1; then
                    log "systemctl deamon-reload failed" >&2
                    exit 1
                fi
                if ! systemctl enable reboot-check.service 2>&1; then
                    log "systemctl enable reboot-check.service failed" >&2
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
                log "disabling reboot-check.service"
                systemctl disable reboot-check.service
            fi

            log "ERROR: unknown state, $state, in state file, $REBOOT_STATE_FILE" >&2
            exit 1
            ;;
    esac
}

main
