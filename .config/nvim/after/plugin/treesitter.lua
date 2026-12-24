-- Add treesitter parser directory to runtimepath. Must be prepended: nvim ships
-- its own queries for c/lua/vim/vimdoc/query/markdown, and appending would let
-- those shadow the ones nvim-treesitter installs here.
vim.opt.runtimepath:prepend(vim.fn.stdpath("data") .. "/site")

-- Setup treesitter (optional, using defaults)
require('nvim-treesitter').setup {
}

-- Install parsers
require('nvim-treesitter').install({
    "typescript", "go", "python",
    "toml", "yaml", "json", "c",
    "lua", "vim", "vimdoc",
    "query", "terraform", "svelte",
    "markdown", "markdown_inline",
    "html", "latex",
})

-- Enable highlighting for common filetypes
vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'typescript', 'javascript', 'go', 'python', 'toml', 'yaml', 'json', 'c', 'lua', 'vim', 'terraform', 'svelte', 'markdown' },
    callback = function()
        vim.treesitter.start()
    end,
})
