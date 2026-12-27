#!/usr/bin/env bash
# Bootstrap a fresh macOS machine from this repo:
#   packages from the Brewfile, then ~/.config/nvim and ~/.config/ghostty linked
#   at the copies in here.
#
# Usage:
#   ./install.sh              full run
#   ./install.sh --dry-run    print every action, change nothing
#   ./install.sh --links-only skip packages, just relink the configs
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
LINKS_ONLY=0

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        --links-only) LINKS_ONLY=1 ;;
        -h | --help)
            sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            printf 'unknown argument: %s\n' "$arg" >&2
            exit 2
            ;;
    esac
done

log() { printf '==> %s\n' "$*"; }
run() {
    if ((DRY_RUN)); then
        printf '    [dry-run] %s\n' "$*"
    else
        "$@"
    fi
}
die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

[[ "$(uname -s)" == "Darwin" ]] || die "this bootstrap is macOS-only"
((DRY_RUN)) && log "dry run: nothing will be installed or linked"

if ((!LINKS_ONLY)); then
    # 1. Homebrew
    if ! command -v brew >/dev/null 2>&1; then
        log "installing Homebrew"
        run /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    else
        log "Homebrew present"
    fi
    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi

    # 2. Command line tools: cc for parser builds, also provides git
    if ! xcode-select -p >/dev/null 2>&1; then
        log "installing Xcode command line tools"
        run xcode-select --install || true
        die "finish the Xcode CLT install (it opens a dialog), then re-run this script"
    fi
    log "Xcode command line tools present"

    # 3. Packages
    log "installing packages from Brewfile"
    run brew bundle --file="$REPO_DIR/Brewfile"
fi

# 4. Configs. Symlink, never copy, so edits land in the repo.
link() {
    local src="$1" dst="$2"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        log "already linked: $dst"
        return
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
        log "backing up existing $dst -> $dst.bak-$STAMP"
        run mv "$dst" "$dst.bak-$STAMP"
    fi
    run mkdir -p "$(dirname "$dst")"
    run ln -s "$src" "$dst"
    log "linked $dst -> $src"
}

link "$REPO_DIR/.config/nvim" "$HOME/.config/nvim"
link "$REPO_DIR/.config/ghostty" "$HOME/.config/ghostty"

# 5. What is left to do by hand
cat <<'EOF'

Next:
  1. nvim    - open it once. lazy.nvim installs the plugins, nvim-treesitter
               compiles the parsers, mason installs the LSP servers. Needs
               network; takes a few minutes on a fresh machine.
  2. ghostty - restart it so it reads the config.
  3. font    - add `font-family = JetBrainsMono Nerd Font` to
               .config/ghostty/config.ghostty, otherwise devicons and
               render-markdown icons render as empty boxes.
EOF
