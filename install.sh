#!/usr/bin/env bash
# Check that this repo's dependencies exist, then link the configs into place.
# Nothing is installed: install what is missing with your own package manager.
# Works on macOS and Linux.
#
# Usage:
#   ./install.sh              check dependencies, then link the configs
#   ./install.sh --check-only check dependencies and stop
#   ./install.sh --links-only skip the check, just link the configs
#   ./install.sh --dry-run    print every action, change nothing
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
LINKS_ONLY=0
CHECK_ONLY=0

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        --links-only) LINKS_ONLY=1 ;;
        --check-only) CHECK_ONLY=1 ;;
        -h | --help)
            sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            printf 'unknown argument: %s\n' "$arg" >&2
            exit 2
            ;;
    esac
done

case "$(uname -s)" in
    Darwin) OS=macOS ;;
    Linux) OS=Linux ;;
    *) OS=unknown ;;
esac

log() { printf '==> %s\n' "$*"; }
warn() { printf '!!  %s\n' "$*" >&2; }
run() {
    if ((DRY_RUN)); then
        printf '    [dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

# binary (or alternatives, / separated) | what it is for | macOS hint | Linux hint
REQUIRED=(
    "nvim|the editor this repo configures|brew install neovim|neovim is packaged as neovim"
    "git|lazy.nvim clones every plugin with it|brew install git|packaged as git"
    "curl|nvim-treesitter downloads grammar tarballs|brew install curl|packaged as curl"
    "tar|nvim-treesitter extracts those tarballs|installed by default|packaged as tar"
    "node/nodejs|ts_ls, eslint and svelte servers are npm packages|brew install node|packaged as nodejs"
    "npm|mason installs those servers through npm|comes with node|packaged as npm"
    "tree-sitter|nvim-treesitter compiles parsers with it|brew install tree-sitter-cli (that formula installs this binary)|packaged as tree-sitter-cli, else cargo install tree-sitter-cli"
    "rg|<leader>ff and live grep run ripgrep|brew install ripgrep|packaged as ripgrep"
    "cc/gcc/clang|compiles parsers and npm native modules|xcode-select --install|packaged as build-essential or gcc"
)
OPTIONAL=(
    "fd/fdfind|faster listings in telescope-file-browser|brew install fd|packaged as fd-find or fd"
    "ghostty|only needed to use the Ghostty config here|brew install --cask ghostty|packaged as ghostty on some distros"
)

missing_required=0

report() {
    local kind="$1"
    shift
    local entry bin purpose mac linux found alt
    for entry in "$@"; do
        IFS='|' read -r bin purpose mac linux <<<"$entry"
        found=0
        IFS='/' read -ra alts <<<"$bin"
        for alt in "${alts[@]}"; do
            if command -v "$alt" >/dev/null 2>&1; then
                found=1
                break
            fi
        done
        if ((found)); then
            printf '  ok       %-16s %s\n' "${alts[0]}" "$purpose"
            continue
        fi
        printf '  MISSING  %-16s %s\n' "${alts[0]}" "$purpose"
        case "$OS" in
            macOS) printf '           install: %s\n' "$mac" ;;
            Linux) printf '           install: %s\n' "$linux" ;;
            *) printf '           install (macOS): %s\n           install (Linux): %s\n' "$mac" "$linux" ;;
        esac
        [[ "$kind" == required ]] && missing_required=$((missing_required + 1))
    done
}

if ((!LINKS_ONLY)); then
    log "checking dependencies on $OS"
    report required "${REQUIRED[@]}"
    report optional "${OPTIONAL[@]}"
    if ((missing_required > 0)); then
        printf '\n'
        warn "$missing_required required tool(s) missing - install them, then re-run this script"
        exit 1
    fi
    log "all required tools present"
fi

((CHECK_ONLY)) && exit 0

# Symlink, never copy, so edits land in the repo.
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

cat <<'EOF'

Next:
  1. nvim    - open it once. lazy.nvim installs the plugins, nvim-treesitter
               compiles the parsers, mason installs the LSP servers. Needs
               network; takes a few minutes on a fresh machine.
  2. ghostty - restart it so it reads the config.
  3. font    - icons in devicons and render-markdown need a Nerd Font, selected
               with `font-family` in .config/ghostty/config.ghostty.
EOF
