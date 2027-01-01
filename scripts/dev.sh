#!/bin/sh
set -eu

root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$root"

sh scripts/tailwind.sh --watch &
tailwind_pid=$!

cleanup() {
    kill "$tailwind_pid" 2>/dev/null || true
    wait "$tailwind_pid" 2>/dev/null || true
}

trap cleanup 0
trap 'exit 130' INT
trap 'exit 143' TERM

go run .
