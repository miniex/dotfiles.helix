#!/bin/sh
# Bootstrap installer for miniex/dotfiles.helix.
# Run: sh -c "$(curl -fsSL https://raw.githubusercontent.com/miniex/dotfiles.helix/main/install.sh)"
# Or:  sh install.sh   (in-place from a clone)
set -eu

REPO_URL="https://github.com/miniex/dotfiles.helix.git"
HELIX_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/helix"

if [ -t 1 ]; then
    RESET=$(printf '\033[0m')
    BOLD=$(printf '\033[1m')
    DIM=$(printf '\033[2m')
    SKY=$(printf '\033[38;2;152;171;204m')
    PINK=$(printf '\033[38;2;232;144;176m')
    SKY2=$(printf '\033[38;2;181;197;222m')
    PINK2=$(printf '\033[38;2;245;178;200m')
    YELLOW=$(printf '\033[33m')
    RED=$(printf '\033[31m')
else
    RESET=''
    BOLD=''
    DIM=''
    SKY=''
    PINK=''
    SKY2=''
    PINK2=''
    YELLOW=''
    RED=''
fi

banner() {
    printf '\n'
    printf '   %s%s╭──────────────────────────────────────────────╮%s\n' "$SKY" "$BOLD" "$RESET"
    printf '   %s%s│  %sminiex/dotfiles.helix%s%s%s                       %s%s│%s\n' \
        "$SKY" "$BOLD" "$PINK" "$RESET" "$SKY" "$BOLD" "$SKY" "$BOLD" "$RESET"
    printf '   %s%s│  %shelix configuration installer%s%s%s               %s%s│%s\n' \
        "$SKY2" "$BOLD" "$PINK2" "$RESET" "$SKY2" "$BOLD" "$SKY2" "$BOLD" "$RESET"
    printf '   %s%s╰──────────────────────────────────────────────╯%s\n' "$PINK" "$BOLD" "$RESET"
    printf '\n'
}

step() { printf '\n%s%s▸ %s%s\n' "$BOLD" "$SKY" "$1" "$RESET"; }
info() { printf '  %sℹ%s  %s\n' "$SKY" "$RESET" "$1"; }
ok() { printf '  %s✓%s  %s\n' "$PINK" "$RESET" "$1"; }
warn() { printf '  %s⚠%s  %s\n' "$YELLOW" "$RESET" "$1"; }
err() { printf '  %s✗%s  %s\n' "$RED" "$RESET" "$1" >&2; }

# /dev/tty so prompts survive `curl | sh`.
read_answer() {
    answer=''
    if { read -r answer </dev/tty; } 2>/dev/null; then
        return 0
    fi
    if read -r answer 2>/dev/null; then
        return 0
    fi
    answer=''
    return 0
}

prompt_yes() {
    printf '  %s?%s  %s %s[y/N]%s ' "$PINK" "$RESET" "$1" "$DIM" "$RESET"
    read_answer
    case "$answer" in
        [yY] | [yY][eE][sS]) return 0 ;;
        *) return 1 ;;
    esac
}

backup_path() { printf '%s.backup.%s' "$1" "$(date +%Y%m%d-%H%M%S)"; }

banner

step "Pre-flight checks"
if ! command -v git >/dev/null 2>&1; then
    err "git not found — install it first"
    exit 1
fi
ok "git"

if command -v hx >/dev/null 2>&1; then
    helix_version=$(hx --version 2>/dev/null | awk '{print $2}' || printf '')
    ok "helix ${helix_version:-installed}"
else
    warn "helix not installed — install hx before launching"
fi

# In-place run from inside a clone → skip clone/backup.
# Only trust IN_PLACE when $0 is a real file (rules out `sh -c` / `curl | sh`,
# where $0 is just `sh` and dirname resolves to CWD).
IN_PLACE=0
if [ -f "$0" ]; then
    SCRIPT_DIR=$(cd "$(dirname "$0")" 2>/dev/null && pwd || printf '')
    if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/config.toml" ] && [ -f "$SCRIPT_DIR/themes/damin.toml" ]; then
        IN_PLACE=1
        HELIX_CONFIG="$SCRIPT_DIR"
        info "running in-place inside $HELIX_CONFIG"
    fi
fi

# Returns 0 if $HELIX_CONFIG is a clone of $REPO_URL.
is_same_repo() {
    [ -d "$HELIX_CONFIG/.git" ] || return 1
    existing=$(git -C "$HELIX_CONFIG" remote get-url origin 2>/dev/null || printf '')
    [ -n "$existing" ] || return 1
    # Tolerate trailing .git / https-vs-ssh by stripping noise.
    normalize() { printf '%s' "$1" | sed -e 's#\.git$##' -e 's#^git@github.com:#https://github.com/#'; }
    [ "$(normalize "$existing")" = "$(normalize "$REPO_URL")" ]
}

if [ "$IN_PLACE" -eq 0 ]; then
    if [ -e "$HELIX_CONFIG" ] && is_same_repo; then
        step "Update existing clone"
        info "$HELIX_CONFIG already tracks $REPO_URL — pulling latest"
        if git -C "$HELIX_CONFIG" pull --ff-only; then
            ok "updated $HELIX_CONFIG"
        else
            warn "git pull failed — falling back to backup + fresh clone"
            bk=$(backup_path "$HELIX_CONFIG")
            mv "$HELIX_CONFIG" "$bk"
            ok "moved conflicting clone to $bk"
            git clone --depth 1 "$REPO_URL" "$HELIX_CONFIG"
            ok "cloned to $HELIX_CONFIG"
        fi
    else
        step "Backup existing"
        if [ -e "$HELIX_CONFIG" ]; then
            bk=$(backup_path "$HELIX_CONFIG")
            # Non-interactive (no /dev/tty): back up silently instead of aborting.
            if [ ! -r /dev/tty ]; then
                mv "$HELIX_CONFIG" "$bk"
                ok "non-interactive — moved existing config to $bk"
            elif prompt_yes "Move $HELIX_CONFIG → $bk?"; then
                mv "$HELIX_CONFIG" "$bk"
                ok "config moved to $bk"
            else
                err "aborted — config already exists at $HELIX_CONFIG"
                exit 1
            fi
        else
            info "no existing $HELIX_CONFIG"
        fi

        step "Clone repository"
        git clone --depth 1 "$REPO_URL" "$HELIX_CONFIG"
        ok "cloned to $HELIX_CONFIG"
    fi
fi

step "Verify"
if [ ! -f "$HELIX_CONFIG/themes/damin.toml" ]; then
    err "missing $HELIX_CONFIG/themes/damin.toml — repo layout looks wrong"
    exit 1
fi
ok "themes/damin.toml in place"

# --health parses config.toml and reports a malformed file; catch typos here
# rather than on first launch, where the error scrolls past in the statusline.
if command -v hx >/dev/null 2>&1; then
    if XDG_CONFIG_HOME="$(dirname "$HELIX_CONFIG")" hx --health 2>&1 | grep -qi 'malformed'; then
        warn "helix reports config.toml malformed — run: hx --health"
    else
        ok "config.toml parses"
    fi
fi

step "Done"
ok "miniex/dotfiles.helix installed at $HELIX_CONFIG"
printf '\n  %sNext:%s\n' "$BOLD" "$RESET"
printf '    %s•%s launch %s%shx%s — the theme is already set to %s%sdamin%s\n' \
    "$PINK" "$RESET" "$SKY" "$BOLD" "$RESET" "$PINK" "$BOLD" "$RESET"
printf '    %s•%s the background is transparent — set your terminal bg to %s%s#1e1e1e%s\n' \
    "$PINK" "$RESET" "$SKY" "$BOLD" "$RESET"
printf '    %s•%s pair with %s%sminiex/dotfiles.tmux%s + %s%sdotfiles.kitty%s for the matched palette\n' \
    "$PINK" "$RESET" "$SKY" "$BOLD" "$RESET" "$SKY" "$BOLD" "$RESET"
printf '    %s•%s rerun %s%ssh %s/install.sh%s to pull the latest\n\n' \
    "$PINK" "$RESET" "$SKY" "$BOLD" "$HELIX_CONFIG" "$RESET"
