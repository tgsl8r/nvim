-- dap.lua
-- DAP configuration

------------------------------------------------------------
-- Adapters
------------------------------------------------------------

local adapters = {
    "codelldb",
    "bash",
    "haskell",
    "python",
    "js",
}

------------------------------------------------------------
-- Plugins
------------------------------------------------------------

vim.pack.add({
    { src = "https://github.com/mfussenegger/nvim-dap" },
    { src = "https://github.com/jay-babu/mason-nvim-dap.nvim" },
})

------------------------------------------------------------
-- Configure and setup
------------------------------------------------------------

local dap = require("dap")

if not vim.env.NVIM_NO_MASON then
    require('mason-nvim-dap').setup({
        automatic_installation = true,
        ensure_installed = adapters,
        handlers = {
            function(config)
                -- Default adapter config
                require('mason-nvim-dap').default_setup(config)
            end,
            -- Custom config
            -- python = function(config)
            --     config.adapters = {
            --      type = "executable",
            --      command = "/usr/bin/python3",
            --      args = {
            --       "-m",
            --       "debugpy.adapter",
            --      },
            --     }
            --     require('mason-nvim-dap').default_setup(config)
            -- end,
        },
    })
else
    -- Adapters come from PATH (Nix), defined as mason-nvim-dap would.
    -- bash and haskell have no Nix-provided adapter.
    if vim.fn.executable("codelldb") == 1 then
        dap.adapters.codelldb = {
            type = "server",
            port = "${port}",
            executable = { command = "codelldb", args = { "--port", "${port}" } },
        }
        local program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
        end
        local codelldb = {
            {
                name = "LLDB: Launch",
                type = "codelldb",
                request = "launch",
                program = program,
                cwd = "${workspaceFolder}",
                stopOnEntry = false,
                args = {},
                console = "integratedTerminal",
            },
            {
                name = "LLDB: Launch (args)",
                type = "codelldb",
                request = "launch",
                program = program,
                cwd = "${workspaceFolder}",
                stopOnEntry = false,
                args = function()
                    return vim.split(vim.fn.input("Args: "), " +", { trimempty = true })
                end,
                console = "integratedTerminal",
            },
        }
        for _, ft in ipairs({ "c", "cpp", "rust", "swift", "zig" }) do
            dap.configurations[ft] = vim.list_extend(dap.configurations[ft] or {}, codelldb)
        end
    end

    if vim.fn.executable("debugpy-adapter") == 1 then
        dap.adapters.python = { type = "executable", command = "debugpy-adapter" }
        local venv = os.getenv("VIRTUAL_ENV") or os.getenv("CONDA_PREFIX")
        dap.configurations.python = vim.list_extend(dap.configurations.python or {}, {
            {
                type = "python",
                request = "launch",
                name = "Python: Launch file",
                program = "${file}",
                pythonPath = venv and venv .. "/bin/python" or nil,
                console = "integratedTerminal",
            },
        })
    end
end

------------------------------------------------------------
-- JavaScript / TypeScript (vscode-js-debug)
------------------------------------------------------------
-- mason-nvim-dap knows how to *install* js-debug-adapter but ships no adapter
-- or configuration mapping for it, so define them here.

for _, kind in ipairs({ "node", "chrome", "msedge" }) do
    local pwa = "pwa-" .. kind

    dap.adapters[pwa] = {
        type = "server",
        host = "localhost",
        port = "${port}",
        executable = {
            command = "js-debug-adapter", -- on PATH from mason or Nix
            args = { "${port}" },
        },
    }

    -- Accept the unprefixed types used by .vscode/launch.json
    dap.adapters[kind] = function(cb, config)
        config.type = pwa
        cb(dap.adapters[pwa])
    end
end

local js_filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" }

local vscode = require("dap.ext.vscode")
vscode.type_to_filetypes["node"] = js_filetypes
vscode.type_to_filetypes["pwa-node"] = js_filetypes

local js_skip = { "<node_internals>/**", "node_modules/**" }
local js_sourcemaps = { "${workspaceFolder}/**", "!**/node_modules/**" }

for _, ft in ipairs(js_filetypes) do
    -- TS can't be run by node directly; prefer tsx, fall back to ts-node
    local runtime = nil
    if ft:find("typescript") then
        runtime = vim.fn.executable("tsx") == 1 and "tsx" or "ts-node"
    end

    dap.configurations[ft] = {
        {
            type = "pwa-node",
            request = "launch",
            name = "Launch File (node)",
            program = "${file}",
            cwd = "${workspaceFolder}",
            runtimeExecutable = runtime,
            sourceMaps = true,
            skipFiles = js_skip,
            resolveSourceMapLocations = js_sourcemaps,
        },
        {
            type = "pwa-node",
            request = "attach",
            name = "Attach to Process (node)",
            processId = function() return require("dap.utils").pick_process() end,
            cwd = "${workspaceFolder}",
            sourceMaps = true,
            skipFiles = js_skip,
            resolveSourceMapLocations = js_sourcemaps,
        },
        {
            type = "pwa-chrome",
            request = "launch",
            name = "Launch Chrome (vite dev server)",
            url = function()
                return vim.fn.input("URL: ", "http://localhost:5173")
            end,
            webRoot = "${workspaceFolder}",
            sourceMaps = true,
            skipFiles = js_skip,
            resolveSourceMapLocations = js_sourcemaps,
        },
    }
end
