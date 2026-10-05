#!/usr/bin/env bash
set -euo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/lib/env.sh"

# TODO: Add install scripts in sequence
./scripts/ros.bash
# ./scripts/driver-stack.bash