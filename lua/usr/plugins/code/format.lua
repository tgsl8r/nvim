-- format.lua
-- Formatter configuration

------------------------------------------------------------
-- Plugins
------------------------------------------------------------

vim.pack.add({
    { src = "https://github.com/stevearc/conform.nvim" },
})

------------------------------------------------------------
-- Config
------------------------------------------------------------

-- biome -> project-local prettier -> mason prettierd.
-- biome and prettier resolve via node_modules/.bin, so they are simply
-- unavailable outside projects that depend on them and stop_after_first
-- falls through to the next one.
local web = { "biome", "prettier", "prettierd", stop_after_first = true }

require("conform").setup({
    formatters_by_ft = {
        javascript = web,
        javascriptreact = web,
        typescript = web,
        typescriptreact = web,
        css = web,
        scss = web,
        less = web,
        html = web,
        json = web,
        jsonc = web,
        yaml = web,
        graphql = web,
        markdown = web,
        python = { "ruff_format" },
        c = { "clang-format" },
        cpp = { "clang-format" },
        cmake = { "gersemi" },
        rust = { "rustfmt" },
        sh = { "shfmt" },
        bash = { "shfmt" },
    },
    formatters = {
        rustfmt = { prepend_args = { "+nightly" } },
    },
    default_format_opts = { lsp_format = "fallback" },
    format_on_save = function(bufnr)
        local enabled = vim.b[bufnr].autoformat
        if enabled == nil then
            enabled = vim.g.autoformat
        end
        if enabled == false then
            return
        end
        return { timeout_ms = 1000 }
    end,
})
