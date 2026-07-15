#!/bin/sh
# Format shell scripts (shfmt) and TOML (taplo, if present).
set -e

cd "$(dirname "$0")/.."

if ! command -v shfmt >/dev/null 2>&1; then
    echo "missing required tool: shfmt" >&2
    exit 1
fi

shfmt -w -i 4 -ci -bn -s install.sh tools/format.sh tools/lint.sh

if command -v taplo >/dev/null 2>&1; then
    taplo fmt config.toml themes/damin.toml
else
    echo "taplo not found — skipping TOML format" >&2
fi
