# dotfiles

Neovim and Ghostty config. Everything lives in `.config/`, and the installer
symlinks it into place rather than copying, so edits land straight in the repo.

## Install on a fresh macOS machine

```sh
git clone https://github.com/yasuzo/dotfiles.git ~/Documents/projects/yasuzo.dotfiles
cd ~/Documents/projects/yasuzo.dotfiles
./install.sh
```

`install.sh` installs Homebrew and the Xcode command line tools if they are
missing, applies the `Brewfile`, and links `~/.config/nvim` and
`~/.config/ghostty` at the copies here. Existing configs are moved aside to
`<path>.bak-<timestamp>`, never overwritten. `--dry-run` prints every action
without doing anything, `--links-only` skips the packages and just relinks.

Then open `nvim` once: lazy.nvim installs the plugins, nvim-treesitter compiles
the parsers, and mason installs the language servers. It needs network and takes
a few minutes on a fresh machine. Nothing else is required from you after that.

## Layout

```
install.sh                          bootstrap: packages + symlinks
Brewfile                            every system dependency, with reasons
.config/nvim/init.lua               requires lua/yasuzo
.config/nvim/lua/yasuzo/lazy.lua    plugin specs (lazy.nvim) + its bootstrap
.config/nvim/lua/yasuzo/set.lua     options, undodir, LSP log cap
.config/nvim/lua/yasuzo/remap.lua   keymaps
.config/nvim/after/plugin/*.lua     per-plugin setup, sourced at startup
.config/nvim/lazy-lock.json         pinned plugin commits — commit changes
.config/ghostty/config.ghostty      Ghostty reads this file by name
```

## What installs itself after the bootstrap

- **Plugins** — lazy.nvim, pinned by `lazy-lock.json`. Restore exact versions
  with `:Lazy restore`, see what is behind with `:Lazy check`.
- **Treesitter parsers** — compiled by nvim-treesitter from the list in
  `after/plugin/treesitter.lua`. `tree-sitter-cli` is required for this.
- **LSP servers and shellcheck** — mason, from `ensure_installed` in
  `after/plugin/lsp.lua` plus the tool block beside it. `:Mason` shows them.

## Manual, once per machine

- **Nerd Font** — devicons and render-markdown draw their icons from a patched
  font. The Brewfile installs one; select it with
  `font-family = JetBrainsMono Nerd Font` in `.config/ghostty/config.ghostty`.
- **latex in markdown** — render-markdown can turn latex into unicode if
  `utftex` (brew `libtexprintf`) and `latex2text` (pipx `pylatexenc`) exist.
  Optional; `:checkhealth render-markdown` reports whether they are there.
