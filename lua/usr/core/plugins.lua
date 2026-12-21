-- plugins.lua
-- Install and import the config of plugins

vim.pack.add({
    -- deps
    { src = "https://github.com/nvim-lua/plenary.nvim.git" },
    { src = "https://github.com/nvim-neotest/nvim-nio" },
    { src = "https://github.com/antoinemadec/FixCursorHold.nvim" },
    { src = "https://github.com/nvim-tree/nvim-web-devicons" },
    -- UI
    { src = "https://github.com/folke/snacks.nvim" },
    { src = "https://github.com/folke/which-key.nvim" },
    { src = "https://github.com/folke/trouble.nvim" },
    { src = "https://github.com/folke/todo-comments.nvim" },
    { src = "https://github.com/akinsho/bufferline.nvim" },
    { src = "https://github.com/brenoprata10/nvim-highlight-colors" },
    -- Colourschemes
    { src = "https://github.com/ribru17/bamboo.nvim" },
    -- Treesitter
    { src = "https://github.com/nvim-treesitter/nvim-treesitter.git", version = "main" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects.git", version = "main" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter-context.git" },
    { src = "https://github.com/windwp/nvim-ts-autotag" },
    -- Code
    { src = "https://github.com/lewis6991/gitsigns.nvim.git" },
    -- Editing
    { src = "https://github.com/nvim-mini/mini.ai" },
    { src = "https://github.com/nvim-mini/mini.surround" },
    { src = "https://github.com/brianhuster/live-preview.nvim" },
    -- Utils
    { src = "https://github.com/stevearc/overseer.nvim" },
    { src = "https://github.com/Civitasv/cmake-tools.nvim" },

})

-- Utils
require("usr.plugins.utils")
-- Language tools
require("usr.plugins.code")
-- Build systems
require("usr.plugins.build")
