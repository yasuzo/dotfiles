#!/usr/bin/env bash
# Check that a component's dependencies exist, then link its config into place.
# Nothing is installed: install what is missing with your own package manager.
# Works on macOS and Linux.
#
# Usage:
#   ./install.sh [component...]  check + link these components (default: all)
#   ./install.sh --list          show components
#   ./install.sh --check-only    check only, link nothing
#   ./install.sh --links-only    link without checking
#   ./install.sh --dry-run       print every action, change nothing
#
# Example: on a server over SSH you want nvim only:
#   ./install.sh nvim
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
COMPONENTS_ALL=(nvim ghostty)
SELECTED=()
DRY_RUN=0
LINKS_ONLY=0
CHECK_ONLY=0
SHOW_LIST=0

usage() { sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'; }
log() { printf '==> %s\n' "$*"; }
warn() { printf '!!  %s\n' "$*" >&2; }
run() {
    if ((DRY_RUN)); then
        printf '    [dry-run] %s\n' "$*"
    else
        "$@"
    fi
}
in_array() {
    local needle="$1" item
    shift
    for item in "$@"; do
        [[ "$item" == "$needle" ]] && return 0
    done
    return 1
}

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        --links-only) LINKS_ONLY=1 ;;
        --check-only) CHECK_ONLY=1 ;;
        --list) SHOW_LIST=1 ;;
        -h | --help)
            usage
            exit 0
            ;;
        -*)
            printf 'unknown option: %s\n' "$arg" >&2
            exit 2
            ;;
        *)
            if in_array "$arg" "${COMPONENTS_ALL[@]}"; then
                SELECTED+=("$arg")
            else
                printf 'unknown component: %s (try --list)\n' "$arg" >&2
                exit 2
            fi
            ;;
    esac
done

if ((SHOW_LIST)); then
    cat <<'EOF'
components:
  nvim      Neovim config  -> ~/.config/nvim
  ghostty   Ghostty config -> ~/.config/ghostty   (skip this on a headless server)

usage: ./install.sh [component...]     default: all of them
EOF
    exit 0
fi

((DRY_RUN)) && log "dry run: nothing will be installed or linked"

if ((${#SELECTED[@]} == 0)); then
    SELECTED=("${COMPONENTS_ALL[@]}")
fi

case "$(uname -s)" in
    Darwin) OS=macOS ;;
    Linux) OS=Linux ;;
    *) OS=unknown ;;
esac

# Per component, two lists of: binary (alternatives / separated) | purpose | macOS hint | Linux hint
set_deps() {
    DEP_REQUIRED=()
    DEP_OPTIONAL=()
    case "$1" in
        nvim)
            DEP_REQUIRED=(
                "nvim|the editor this config is for|brew install neovim|packaged as neovim"
                "git|lazy.nvim clones every plugin with it|brew install git|packaged as git"
                "curl|nvim-treesitter downloads grammar tarballs|brew install curl|packaged as curl"
                "tar|nvim-treesitter extracts those tarballs|installed by default|packaged as tar"
                "node/nodejs|ts_ls, eslint and svelte servers are npm packages|brew install node|packaged as nodejs"
                "npm|mason installs those servers through npm|comes with node|packaged as npm"
                "tree-sitter|nvim-treesitter compiles parsers with it|brew install tree-sitter-cli (that formula installs this binary)|packaged as tree-sitter-cli, else cargo install tree-sitter-cli"
                "rg|<leader>ff and live grep run ripgrep|brew install ripgrep|packaged as ripgrep"
                "cc/gcc/clang|compiles parsers and npm native modules|xcode-select --install|packaged as build-essential or gcc"
            )
            DEP_OPTIONAL=(
                "fd/fdfind|faster listings in telescope-file-browser|brew install fd|packaged as fd-find or fd"
            )
            ;;
        ghostty)
            DEP_REQUIRED=(
                "ghostty|the terminal this config is for|brew install --cask ghostty|packaged as ghostty on some distros"
            )
            ;;
    esac
}

# Per component: one "source|target" line per config to link
links_for() {
    case "$1" in
        nvim) printf '%s|%s\n' "$REPO_DIR/.config/nvim" "$HOME/.config/nvim" ;;
        ghostty) printf '%s|%s\n' "$REPO_DIR/.config/ghostty" "$HOME/.config/ghostty" ;;
    esac
}

next_steps() {
    case "$1" in
        nvim)
            cat <<'EOF'
  nvim    - open it once. lazy.nvim installs the plugins, nvim-treesitter
            compiles the parsers, mason installs the LSP servers. Needs
            network; takes a few minutes on a fresh machine.
EOF
            ;;
        ghostty)
            cat <<'EOF'
  ghostty - restart it so it reads the config. Icons in devicons and
            render-markdown need a Nerd Font, selected with `font-family` in
            .config/ghostty/config.ghostty.
EOF
            ;;
    esac
}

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
        if [[ "$kind" == required ]]; then
            missing_required=$((missing_required + 1))
        fi
    done
    return 0
}

if ((!LINKS_ONLY)); then
    for component in "${SELECTED[@]}"; do
        log "checking $component on $OS"
        set_deps "$component"
        report required "${DEP_REQUIRED[@]}"
        report optional "${DEP_OPTIONAL[@]+"${DEP_OPTIONAL[@]}"}"
    done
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

for component in "${SELECTED[@]}"; do
    while IFS='|' read -r src dst; do
        link "$src" "$dst"
    done < <(links_for "$component")
done

printf '\nNext:\n'
for component in "${SELECTED[@]}"; do
    next_steps "$component"
done
