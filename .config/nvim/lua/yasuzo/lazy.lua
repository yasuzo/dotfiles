-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    local out = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
    if vim.v.shell_error ~= 0 then
        error("Failed to clone lazy.nvim:\n" .. out)
    end
end
vim.opt.rtp:prepend(lazypath)

-- Configure plugins
require("lazy").setup({
    "lukas-reineke/indent-blankline.nvim",

    {
        'nvim-telescope/telescope.nvim',
        tag = 'v0.2.1',
        dependencies = { 'nvim-lua/plenary.nvim' }
    },

    "smartpde/telescope-recent-files",

    {
        'nvim-treesitter/nvim-treesitter',
        lazy = false,
        build = ':TSUpdate',
    },

    'mbbill/undotree',

    {
        "MeanderingProgrammer/render-markdown.nvim",
        dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
        ---@module 'render-markdown'
        ---@type render.md.UserConfig
        opts = {},
    },

    {
        "folke/trouble.nvim",
        opts = {},
        cmd = "Trouble",
    },

    -- LSP Support
    {
        'neovim/nvim-lspconfig',
        dependencies = {
            {
                'williamboman/mason.nvim',
                build = function()
                    pcall(vim.cmd, 'MasonUpdate')
                end,
            },
            'williamboman/mason-lspconfig.nvim',
        },
    },

    -- Autocompletion
    {
        'hrsh7th/nvim-cmp',
        dependencies = {
            'hrsh7th/cmp-nvim-lsp',
            'hrsh7th/cmp-buffer',
            'hrsh7th/cmp-path',
            'L3MON4D3/LuaSnip',
            'saadparwaiz1/cmp_luasnip',
        },
    },

    'Mofiqul/dracula.nvim',

    {
        "nvim-telescope/telescope-file-browser.nvim",
        dependencies = { "nvim-telescope/telescope.nvim", "nvim-lua/plenary.nvim" }
    },

    {
        "okuuva/auto-save.nvim",
        config = function()
            require("auto-save").setup {
                trigger_events = {
                    immediate_save = { "BufLeave", "FocusLost", "QuitPre", "VimSuspend" },
                    -- TextChangedI restarts the debounce timer on every edit, so the
                    -- save only lands debounce_delay after the last keystroke, while
                    -- still in insert mode. CursorHold fired on any idle pause.
                    defer_save = { "InsertLeave", "TextChangedI", "TextChanged" },
                    cancel_deferred_save = { "InsertEnter" }
                },
                debounce_delay = 3000
            }
        end,
    },

    'm4xshen/autoclose.nvim',
    'mfussenegger/nvim-dap',
})
