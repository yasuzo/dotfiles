# dotfiles

Neovim and Ghostty config for macOS and Linux. Everything lives in `.config/`,
and `install.sh` symlinks it into place rather than copying, so edits land
straight in the repo.

## Install

Pick the components you want — `nvim`, `ghostty`, or both (the default):

```sh
git clone https://github.com/yasuzo/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh            # both
./install.sh nvim       # just Neovim, e.g. on a server you SSH into
./install.sh --list     # what the components are
```

`install.sh` checks that the selected component's dependencies exist, then
links its config. **It never installs anything** — missing tools are reported
with the install command for your platform, and the script exits 1 without
touching your config until they are there. Existing configs are moved to
`<path>.bak-<timestamp>`, never overwritten.

Flags: `--check-only` (report and stop), `--links-only` (skip the check, just
relink), `--dry-run` (print every action, change nothing).

Then open `nvim` once: lazy.nvim installs the plugins, nvim-treesitter compiles
the parsers, and mason installs the language servers. It needs network and takes
a few minutes on a fresh machine.

## Dependencies

`nvim` — required, the first launch cannot finish without them:

| binary | why |
| --- | --- |
| `nvim` | the editor being configured |
| `git` | lazy.nvim clones every plugin |
| `curl`, `tar` | nvim-treesitter downloads and extracts grammars |
| `node`, `npm` | mason installs ts_ls, eslint and svelte through npm |
| `tree-sitter` | nvim-treesitter compiles parsers with it (brew formula: `tree-sitter-cli`) |
| `rg` | `<leader>ff` and live grep |
| `cc`/`gcc`/`clang` | parser compilation and npm native modules |

`nvim` — optional, missing means a degraded feature, not a broken setup:

| binary | why |
| --- | --- |
| `fd` | faster listings in telescope-file-browser (falls back to scandir) |

`ghostty` — required when you select it:

| binary | why |
| --- | --- |
| `ghostty` | the terminal this config is for; nothing else in the repo needs it |

## Layout

```
install.sh                          dependency check + symlinks, per component
.config/nvim/init.lua               requires lua/yasuzo
.config/nvim/lua/yasuzo/lazy.lua    plugin specs (lazy.nvim) + its bootstrap
.config/nvim/lua/yasuzo/set.lua     options, undodir, LSP log cap
.config/nvim/lua/yasuzo/remap.lua   keymaps
.config/nvim/after/plugin/*.lua     per-plugin setup, sourced at startup
.config/nvim/lazy-lock.json         pinned plugin commits — commit changes
.config/ghostty/config.ghostty      Ghostty reads this file by name
```

## What installs itself on first launch

- **Plugins** — lazy.nvim, pinned by `lazy-lock.json`. Restore exact versions
  with `:Lazy restore`, see what is behind with `:Lazy check`.
- **Treesitter parsers** — compiled by nvim-treesitter from the list in
  `after/plugin/treesitter.lua`.
- **LSP servers and shellcheck** — mason, from `ensure_installed` in
  `after/plugin/lsp.lua` plus the tool block beside it. `:Mason` shows them.

## Manual, once per machine

- **Nerd Font** — devicons and render-markdown draw icons from a patched font.
  Install one (`font-jetbrains-mono-nerd-font` on macOS) and select it with
  `font-family = JetBrainsMono Nerd Font` in `.config/ghostty/config.ghostty`.
- **latex in markdown** — render-markdown turns latex into unicode only if
  `utftex` and `latex2text` exist. Optional; `:checkhealth render-markdown`
  reports whether they are there.
