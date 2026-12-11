-- Load and configure Bamboo
local bamboo_status, bamboo = pcall(require, "bamboo")
if not bamboo_status then
    print("Couldn't load bamboo")
    return
end

bamboo.setup({
    -- Main options --
    style = 'vulgaris',                                       -- Choose between 'vulgaris' (regular), 'multiplex' (greener), and 'light'
    toggle_style_key = nil,                                   -- Keybind to toggle theme style. Leave it nil to disable it, or set it to a string, e.g. "<leader>ts"
    toggle_style_list = { 'vulgaris', 'multiplex', 'light' }, -- List of styles to toggle between
    transparent = false,                                      -- Show/hide background
    dim_inactive = true,                                      -- Dim inactive windows/buffers
    term_colors = true,                                       -- Change terminal color as per the selected theme style
    ending_tildes = false,                                    -- Show the end-of-buffer tildes. By default they are hidden
    cmp_itemkind_reverse = false,                             -- reverse item kind highlights in cmp menu

    -- Change code style ---
    -- Options are anything that can be passed to the `vim.api.nvim_set_hl` table
    -- You can also configure styles with a string, e.g. keywords = 'italic,bold'
    code_style = {
        comments = { italic = false },
        conditionals = { italic = false },
        keywords = {},
        functions = {},
        namespaces = { italic = false },
        parameters = { italic = false },
        strings = {},
        variables = {},
    },
    -- Custom Highlights --
    colors = {},     -- Override default colors
    highlights = {}, -- Override highlight groups

    -- Plugins Config --
    diagnostics = {
        darker = false,    -- darker colors for diagnostic
        undercurl = true,  -- use undercurl instead of underline for diagnostics
        background = true, -- use background color for virtual text
    },
})

-- Shared light/dark mode with the terminal (dotfiles: ~/.local/bin/theme).
-- Without that script or its state file this is a no-op.
local theme_cmd = vim.fn.expand("~/.local/bin/theme")
local mode_file = io.open((vim.env.XDG_STATE_HOME or vim.fn.expand("~/.local/state")) .. "/theme/mode")
if mode_file then
    vim.o.background = mode_file:read("*l") == "light" and "light" or "dark"
    mode_file:close()
end

-- Set bamboo as default
bamboo.load()

-- When 'background' changes here (e.g. <leader>ub), switch foot and other neovims too.
vim.api.nvim_create_autocmd("OptionSet", {
    pattern = "background",
    callback = function()
        if vim.v.vim_did_enter == 1 and vim.fn.executable(theme_cmd) == 1 then
            vim.system({ theme_cmd, vim.o.background })
        end
    end,
})

-- Or set default colourscheme with vim --
-- local colorscheme = "gruvbox-flat"
-- local colorscheme_status, _ = pcall(vim.cmd.colorscheme, colorscheme)
-- if not colorscheme_status then
-- 	print("Colorscheme " .. colorscheme .. " not found!")
-- 	return
-- end
