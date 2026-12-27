# Packages this dotfiles repo needs on a fresh macOS machine.
# Apply with: brew bundle --file=Brewfile   (install.sh does this for you)

# Terminal
cask "ghostty"

# Editor
brew "neovim"

# Neovim runtime requirements. lazy.nvim, nvim-treesitter and mason all shell
# out to these during their first run, so they must exist before nvim starts.
brew "git"             # lazy.nvim clones every plugin with it
brew "curl"            # nvim-treesitter downloads grammar tarballs
brew "ripgrep"         # telescope: find_files and live grep
brew "node"            # ts_ls / eslint / svelte servers are npm packages
brew "tree-sitter-cli" # nvim-treesitter compiles parsers with `tree-sitter build`

# Optional: faster listings in telescope-file-browser, which falls back to
# plenary.scandir without it.
brew "fd"

# Icons in devicons / render-markdown need a patched font. Installing it does
# nothing on its own: set `font-family = JetBrainsMono Nerd Font` in
# .config/ghostty/config.ghostty to use it.
cask "font-jetbrains-mono-nerd-font"
