-- dispatch.lua
-- Routes the <leader>r build/run binds to whichever build system owns the
-- current buffer: the nearest Cargo.toml or CMakeLists.txt wins.

local M = {}

local cmd = function(c) return function() vim.cmd(c) end end

local backends = {
    cmake = {
        build = cmd("CMakeBuild"),
        clean_build = cmd("CMakeBuild!"),
        build_file = cmd("CMakeBuildCurrentFile"),
        run = cmd("CMakeRun"),
        debug = cmd("CMakeDebug"),
        generate = cmd("CMakeGenerate"),
        clean = cmd("CMakeClean"),
        select_build_target = cmd("CMakeSelectBuildTarget"),
        select_launch_target = cmd("CMakeSelectLaunchTarget"),
        select_build_type = cmd("CMakeSelectBuildType"),
        launch_args = cmd("CMakeLaunchArgs"),
        stop = cmd("CMakeStopExecutor"),
    },
    cargo = require("usr.plugins.build.cargo").actions,
}

---@return string|nil backend name, string|nil project root
local function detect()
    -- For unnamed/special buffers vim.fs.root searches from the cwd
    local cargo = vim.fs.root(0, "Cargo.toml")
    local cmake = vim.fs.root(0, "CMakeLists.txt")
    if cargo and cmake then
        -- The marker closest to the buffer owns it
        if #cargo >= #cmake then
            return "cargo", cargo
        end
        return "cmake", cmake
    end
    if cargo then
        return "cargo", cargo
    end
    if cmake then
        return "cmake", cmake
    end
end

---@param action string
---@return fun()
function M.action(action)
    return function()
        local name, root = detect()
        if not name then
            vim.notify("No Cargo.toml or CMakeLists.txt found", vim.log.levels.WARN)
            return
        end
        local fn = backends[name][action]
        if not fn then
            vim.notify(("'%s' isn't available for %s"):format((action:gsub("_", " ")), name), vim.log.levels.WARN)
            return
        end
        fn(root)
    end
end

return M
