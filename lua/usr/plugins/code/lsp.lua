-- lsp.lua
-- LSP configuration

------------------------------------------------------------
-- Servers
------------------------------------------------------------

-- [1]: Mason package. lsp: lspconfig server name, for language servers.
-- bin: executable to look for on PATH when the server's cmd is a function.
-- With NVIM_NO_MASON set (Nix), the tools come from PATH and Mason is skipped.
local tools = {
    -- C / C++ / CMake
    { "clangd", lsp = "clangd" },
    { "clang-format" },
    { "neocmakelsp", lsp = "neocmake" },
    { "gersemi" },

    -- Python
    { "pyright", lsp = "pyright" },
    { "ty", lsp = "ty" },
    { "ruff", lsp = "ruff" },
    { "black" },
    { "isort" },
    { "mypy" },
    { "flake8" },

    -- JavaScript / TypeScript
    { "vtsls", lsp = "vtsls" },
    { "eslint-lsp", lsp = "eslint", bin = "vscode-eslint-language-server" },
    { "oxlint", lsp = "oxlint", bin = "oxlint" },
    { "prettierd" },

    -- Web
    { "css-lsp", lsp = "cssls", bin = "vscode-css-language-server" },
    { "html-lsp", lsp = "html", bin = "vscode-html-language-server" },
    { "json-lsp", lsp = "jsonls", bin = "vscode-json-language-server" },
    { "emmet-language-server", lsp = "emmet_language_server" },
    { "tailwindcss-language-server", lsp = "tailwindcss", bin = "tailwindcss-language-server" },

    -- Shell / data
    { "shellcheck" },
    { "shfmt" },
    { "bash-language-server", lsp = "bashls" },
    { "jq" },

    -- Others : )
    { "lua_ls", lsp = "lua_ls" },
    { "gopls", lsp = "gopls" },

}

local use_mason = vim.env.NVIM_NO_MASON == nil

------------------------------------------------------------
-- Plugins
------------------------------------------------------------

vim.pack.add({
    { src = "https://github.com/neovim/nvim-lspconfig" },
    { src = "https://github.com/williamboman/mason.nvim" },
    { src = "https://github.com/williamboman/mason-lspconfig.nvim" },
    { src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim" },
    { src = "https://github.com/b0o/SchemaStore.nvim" },
})

------------------------------------------------------------
-- Mason, or servers from PATH
------------------------------------------------------------
-- The Mason plugins are added either way so nvim-pack-lock.json stays the
-- same on every machine; they're only set up when used.

if use_mason then
    require('mason').setup()

    require('mason-lspconfig').setup()

    require('mason-tool-installer').setup({
        ensure_installed = vim.tbl_map(function(tool) return tool[1] end, tools)
    })
else
    local enabled = {}
    for _, tool in ipairs(tools) do
        if tool.lsp then
            local bin = tool.bin
            if not bin then
                local config = vim.lsp.config[tool.lsp]
                local cmd = config and config.cmd
                bin = type(cmd) == "table" and cmd[1] or nil
            end
            if not bin or vim.fn.executable(bin) == 1 then
                table.insert(enabled, tool.lsp)
            end
        end
    end
    vim.lsp.enable(enabled)
end

------------------------------------------------------------
-- Overrides
------------------------------------------------------------
-- vim.lsp.config() is the top precedence tier and can't be clobbered by defaults

vim.lsp.config("clangd", {
    cmd = {
        "clangd",
        "--background-index",
        "--clang-tidy",
        "--completion-style=detailed",
    },
})

-- Turn off lsp-based highlighting for string literals in order to allow treesitter
-- query to find and highlight SQL.
vim.api.nvim_set_hl(0, "@lsp.type.string.python", {})
