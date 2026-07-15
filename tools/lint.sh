#!/bin/sh
# Lint shell scripts (shfmt --diff + shellcheck) and validate the TOML.
# Contributor/maintainer tool — every binary below must be on PATH.
set -e

cd "$(dirname "$0")/.."

missing=
for tool in shfmt shellcheck; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        missing="$missing $tool"
    fi
done

if [ -n "$missing" ]; then
    echo "missing required tool(s):$missing" >&2
    echo "install via your package manager (brew/apt/cargo/etc.)" >&2
    exit 1
fi

shfmt -d -i 4 -ci -bn -s install.sh tools/format.sh tools/lint.sh
shellcheck install.sh tools/format.sh tools/lint.sh

# taplo is optional — a TOML syntax error here means helix silently falls back
# to its default theme, which is easy to miss.
if command -v taplo >/dev/null 2>&1; then
    taplo check config.toml themes/damin.toml
else
    echo "taplo not found — skipping TOML check" >&2
fi

# Catches a malformed config.toml and any unknown key, which helix reports but
# does not exit non-zero for.
if command -v hx >/dev/null 2>&1; then
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    mkdir -p "$tmp/helix/themes"
    cp config.toml "$tmp/helix/config.toml"
    cp themes/damin.toml "$tmp/helix/themes/"
    if XDG_CONFIG_HOME="$tmp" hx --health 2>&1 | grep -iE 'malformed|unknown field'; then
        echo "helix rejected the config" >&2
        exit 1
    fi
    echo "hx --health: config.toml ok"
else
    echo "hx not found — skipping helix config check" >&2
fi
