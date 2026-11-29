-- cargo.lua
-- Cargo backend for the <leader>r dispatcher, and the overseer executor that
-- rustaceanvim runs its runnables through.

local M = {}

-- Copied from overseer's cargo template (it isn't exported there)
M.EFM = [[%Eerror: %\%%(aborting %\|could not compile%\)%\@!%m,]]
    .. [[%Eerror[E%n]: %m,]]
    .. [[%Inote: %m,]]
    .. [[%Wwarning: %\%%(%.%# warning%\)%\@!%m,]]
    .. [[%C %#--> %f:%l:%c,]]
    .. [[%E  left:%m,%C right:%m %f:%l:%c,%Z,]]
    .. [[%.%#panicked at \'%m\'\, %f:%l:%c]]

-- Session state shared by the dispatcher and the executor
local state = {
    release = false,
    package = nil, -- nil = whole workspace
}

local function notify(msg, level)
    vim.notify(msg, level or vim.log.levels.INFO, { title = "cargo" })
end

---@param root string directory containing the nearest Cargo.toml
---@return table|nil metadata from `cargo metadata`
local function metadata(root)
    local out = vim.system(
        { "cargo", "metadata", "--no-deps", "--format-version", "1" },
        { cwd = root, text = true }
    ):wait()
    if out.code ~= 0 then
        notify("cargo metadata failed:\n" .. (out.stderr or ""), vim.log.levels.ERROR)
        return nil
    end
    return vim.json.decode(out.stdout)
end

---@param root string
---@return string workspace root (falls back to root)
local function workspace_root(root)
    local md = metadata(root)
    return md and md.workspace_root or root
end

---@param subcmd string
---@return string[] args with the session's profile/package flags applied
local function cargo_args(subcmd)
    local args = { subcmd }
    if state.release and subcmd == "build" then
        table.insert(args, "--release")
    end
    if state.package then
        vim.list_extend(args, { "-p", state.package })
    end
    return args
end

-- Build-type tasks: no pty (cargo then skips colour/progress bars, and long
-- lines aren't hard-wrapped before the errorformat sees them). Quickfix only;
-- rust-analyzer's flycheck already provides inline diagnostics.
---@param name string stable task name, so `unique` replaces the previous run
---@param cmd string|string[]
---@param cwd string
local function start_build_task(name, cmd, cwd)
    require("overseer").new_task({
        name = name,
        cmd = cmd,
        cwd = cwd,
        components = { "build" },
        default_component_params = { errorformat = M.EFM },
        strategy = { "jobstart", use_terminal = false },
    }):start()
end

------------------------------------------------------------
-- rustaceanvim executor
------------------------------------------------------------

-- Runs in a terminal buffer (the overseer default) so programs that read
-- stdin or need a TTY behave, and opens the output docked at the bottom.
---@type rustaceanvim.Executor
M.executor = {
    execute_command = function(cmd, args, cwd, opts)
        args = vim.deepcopy(args)
        if state.release and args[1] == "run" and not vim.tbl_contains(args, "--release") then
            table.insert(args, 2, "--release")
        end
        require("overseer").new_task({
            name = "cargo " .. args[1],
            cmd = cmd,
            args = args,
            cwd = cwd,
            env = opts and opts.env,
            components = {
                "build",
                { "open_output", on_start = "always", direction = "dock" },
            },
            default_component_params = { errorformat = M.EFM },
        }):start()
    end,
}

------------------------------------------------------------
-- Dispatcher actions
------------------------------------------------------------

-- rustaceanvim's :RustLsp only works in a buffer rust-analyzer is attached to
local function rustlsp(...)
    if #vim.lsp.get_clients({ bufnr = 0, name = "rust-analyzer" }) == 0 then
        notify("Open a Rust file first (rust-analyzer isn't attached here)", vim.log.levels.WARN)
        return
    end
    vim.cmd.RustLsp({ args = { ... } })
end

local function rustlsp_bang(...)
    if #vim.lsp.get_clients({ bufnr = 0, name = "rust-analyzer" }) == 0 then
        notify("Open a Rust file first (rust-analyzer isn't attached here)", vim.log.levels.WARN)
        return
    end
    vim.cmd.RustLsp({ args = { ... }, bang = true })
end

---@type table<string, fun(root: string)>
M.actions = {
    build = function(root)
        start_build_task("cargo build", vim.list_extend({ "cargo" }, cargo_args("build")), workspace_root(root))
    end,

    clean_build = function(root)
        local clean = table.concat(vim.list_extend({ "cargo" }, cargo_args("clean")), " ")
        local build = table.concat(vim.list_extend({ "cargo" }, cargo_args("build")), " ")
        start_build_task("cargo build", clean .. " && " .. build, workspace_root(root))
    end,

    clean = function(root)
        start_build_task("cargo clean", vim.list_extend({ "cargo" }, cargo_args("clean")), workspace_root(root))
    end,

    -- Re-run the last runnable; falls back to the picker the first time
    run = function() rustlsp_bang("runnables") end,
    select_launch_target = function() rustlsp("runnables") end,
    debug = function() rustlsp_bang("debuggables") end,

    launch_args = function()
        vim.ui.input({ prompt = "Arguments: " }, function(input)
            if input then
                rustlsp("runnables", unpack(vim.split(input, "%s+", { trimempty = true })))
            end
        end)
    end,

    select_build_target = function(root)
        local md = metadata(root)
        if not md then
            return
        end
        local choices = { "(whole workspace)" }
        for _, pkg in ipairs(md.packages) do
            table.insert(choices, pkg.name)
        end
        vim.ui.select(choices, { prompt = "Cargo package" }, function(choice, idx)
            if not choice then
                return
            end
            state.package = idx > 1 and choice or nil
            notify("Building: " .. choice)
        end)
    end,

    select_build_type = function()
        state.release = not state.release
        notify("Profile: " .. (state.release and "release" or "dev"))
    end,

    stop = function()
        local stopped = 0
        for _, task in ipairs(require("overseer").list_tasks()) do
            if task.name:match("^cargo") and task:is_running() then
                task:stop()
                stopped = stopped + 1
            end
        end
        if stopped == 0 then
            notify("No cargo task running")
        end
    end,
}

return M
