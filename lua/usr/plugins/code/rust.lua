-- rust.lua
-- rustaceanvim: rust-analyzer client, runnables/debuggables, neotest adapter.
-- rust-analyzer itself comes from rustup (`rustup component add rust-analyzer`),
-- not Mason, so mason-lspconfig never starts a second client.

------------------------------------------------------------
-- Plugins
------------------------------------------------------------

vim.pack.add({
    { src = "https://github.com/mrcjkb/rustaceanvim", version = vim.version.range("^9") },
})

------------------------------------------------------------
-- Config
------------------------------------------------------------

local executor = require("usr.plugins.build.cargo").executor

vim.g.rustaceanvim = {
    tools = {
        -- Binaries/examples run as overseer tasks. Tests go to neotest
        -- automatically because the rustaceanvim adapter is registered in
        -- tests.lua; whole-crate test suites (--all-targets) use overseer.
        executor = executor,
        crate_test_executor = executor,
    },
    server = {
        default_settings = {
            ["rust-analyzer"] = {
                -- Flycheck on save: compiler errors + clippy lints, workspace-wide
                check = { command = "clippy" },
            },
        },
    },
    -- dap: codelldb is auto-detected from PATH (Nix) or Mason (installed via dap.lua)
}
