-- keymaps.lua
-- Contains core/snacks keybindings
local keymap = vim.keymap.set
local defopts = { noremap = true, silent = true }

-- Leader key
keymap("n", "<Space>", "", defopts)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Helper for diag gotos
local diagnostic_goto = function(next, severity)
    return function()
        vim.diagnostic.jump({
            count = (next and 1 or -1) * vim.v.count1,
            severity = severity and vim.diagnostic.severity[severity] or nil,
            float = true,
        })
    end
end

-- Helper for build/run binds; required lazily so plugins needn't be loaded yet
local build_action = function(action)
    return function() require("usr.plugins.build.dispatch").action(action)() end
end

--- bindings ---
--- DECLARE THEM.
local bindings = {

    -- files
    { "<leader><space>",    function() Snacks.picker.smart() end,                                   desc = "Smart Find Files" },
    { "<leader>fe",         function() Snacks.explorer() end,                                       desc = "File Explorer" },
    { "<leader>ff",         function() Snacks.picker.files() end,                                   desc = "Find Files" },
    { "<leader>fg",         function() Snacks.picker.git_files() end,                               desc = "Find Git Files" },
    { "<leader>fp",         function() Snacks.picker.projects() end,                                desc = "Projects" },
    { "<leader>fr",         function() Snacks.picker.recent() end,                                  desc = "Recent" },
    { "<leader>fc",         function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Find Config File" },
    { "<leader>fn",         "<cmd>enew<cr>",                                                        desc = "New File" },

    -- tabs
    { "<leader><tab><tab>", "<cmd>tabnew<cr>",                                                      desc = "New Tab" },
    { "<leader><tab>]",     "<cmd>tabnext<cr>",                                                     desc = "Next Tab" },
    { "<leader><tab>[",     "<cmd>tabprevious<cr>",                                                 desc = "Previous Tab" },
    { "<leader><tab>f",     "<cmd>tabfirst<cr>",                                                    desc = "First Tab" },
    { "<leader><tab>l",     "<cmd>tablast<cr>",                                                     desc = "Last Tab" },
    { "<leader><tab>d",     "<cmd>tabclose<cr>",                                                    desc = "Close Tab" },
    { "<leader><tab>o",     "<cmd>tabonly<cr>",                                                     desc = "Close Other Tabs" },

    -- Windows
    { "<leader>w-",         "<C-W>s",                                                               desc = "Split Window Below",       remap = true },
    { "<leader>w|",         "<C-W>v",                                                               desc = "Split Window Right",       remap = true },
    { "<leader>wd",         "<C-W>c",                                                               desc = "Delete Window",            remap = true },
    { "<leader>wz",         function() Snacks.zen() end,                                            desc = "Toggle Zen Mode" },
    { "<leader>wZ",         function() Snacks.zen.zoom() end,                                       desc = "Toggle Zoom" },
    { "<leader>wss",        function() Snacks.scratch() end,                                        desc = "Toggle Scratch Buffer" },
    { "<leader>wsn",        function() Snacks.scratch.open() end,                                   desc = "New Scratch Buffer" },
    { "<leader>wsl",        function() Snacks.scratch.select() end,                                 desc = "Select Scratch Buffer" },
    { "<leader>wtt",        function() Snacks.terminal() end,                                       desc = "Toggle Terminal" },
    { "<C-h>",              "<C-w>h",                                                               desc = "Go to Left Window",        remap = true },
    { "<C-j>",              "<C-w>j",                                                               desc = "Go to Lower Window",       remap = true },
    { "<C-k>",              "<C-w>k",                                                               desc = "Go to Upper Window",       remap = true },
    { "<C-l>",              "<C-w>l",                                                               desc = "Go to Right Window",       remap = true },
    { "<C-A-k>",            "<cmd>resize +2<cr>",                                                   desc = "Increase Window Height" },
    { "<C-A-j>",            "<cmd>resize -2<cr>",                                                   desc = "Decrease Window Height" },
    { "<C-A-h>",            "<cmd>vertical resize -2<cr>",                                          desc = "Decrease Window Width" },
    { "<C-A-l>",            "<cmd>vertical resize +2<cr>",                                          desc = "Increase Window Width" },
    { "<c-/>",              function() Snacks.terminal() end,                                       desc = "Toggle Terminal" },
    { "<c-_>",              function() Snacks.terminal() end,                                       desc = "which_key_ignore" },

    -- Buffers
    { "<leader>bb",         function() Snacks.picker.buffers() end,                                 desc = "Browse Buffers" },
    { "<leader>bd",         function() Snacks.bufdelete() end,                                      desc = "Delete Buffer" },
    { "<leader>bo",         function() Snacks.bufdelete.other() end,                                desc = "Delete Other Buffers" },
    { "<leader>bD",         "<cmd>:bd<cr>",                                                         desc = "Delete Buffer and Window" },
    { "[b",                 "<cmd>bprevious<cr>",                                                   desc = "Prev Buffer" },
    { "]b",                 "<cmd>bnext<cr>",                                                       desc = "Next Buffer" },
    { "<S-h>",              "<cmd>bprevious<cr>",                                                   desc = "Prev Buffer" },
    { "<S-l>",              "<cmd>bnext<cr>",                                                       desc = "Next Buffer" },

    -- search/show
    { "<leader>sg",         function() Snacks.picker.grep({ args = { "-P" } }) end,                 desc = "Grep" },
    { "<leader>sw",         function() Snacks.picker.grep_word() end,                               desc = "Visual selection or word", mode = { "n", "x" } },
    { "<leader>sB",         function() Snacks.picker.grep_buffers() end,                            desc = "Grep Open Buffers" },
    { "<leader>sb",         function() Snacks.picker.lines() end,                                   desc = "Buffer Lines" },
    { "<leader>sd",         function() Snacks.picker.diagnostics() end,                             desc = "Diagnostics" },
    { "<leader>sD",         function() Snacks.picker.diagnostics_buffer() end,                      desc = "Buffer Diagnostics" },
    { '<leader>s"',         function() Snacks.picker.registers() end,                               desc = "Registers" },
    { "<leader>sm",         function() Snacks.picker.marks() end,                                   desc = "Marks" },
    { "<leader>sj",         function() Snacks.picker.jumps() end,                                   desc = "Jumps" },
    { "<leader>sa",         function() Snacks.picker.autocmds() end,                                desc = "Autocmds" },
    { "<leader>sC",         function() Snacks.picker.commands() end,                                desc = "Commands" },
    { "<leader>si",         function() Snacks.picker.icons() end,                                   desc = "Icons" },
    { "<leader>sl",         function() Snacks.picker.loclist() end,                                 desc = "Location List" },
    { "<leader>sq",         function() Snacks.picker.qflist() end,                                  desc = "Quickfix List" },
    { "<leader>sM",         function() Snacks.picker.man() end,                                     desc = "Man Pages" },
    { "<leader>sh",         function() Snacks.picker.help() end,                                    desc = "Help Pages" },
    { "<leader>sR",         function() Snacks.picker.resume() end,                                  desc = "Resume" },
    { "<leader>sp",         function() Snacks.picker.lazy() end,                                    desc = "Search for Plugin Spec" },
    { "<leader>sk",         function() Snacks.picker.keymaps() end,                                 desc = "Keymaps" },
    { "<leader>sH",         function() Snacks.picker.highlights() end,                              desc = "Highlights" },

    -- diags / code
    { "<leader>ca",         vim.lsp.buf.code_action,                                                desc = "Code Actions" },
    {
        "<leader>cf",
        function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
        desc = "Format Buffer",
        mode = { "n", "x" }
    },
    { "<leader>co",         function() require("usr.plugins.code.actions").organize_imports() end,  desc = "Organize Imports" },
    { "<leader>cF",         function() require("usr.plugins.code.actions").fix_all() end,           desc = "Lint Fix All" },
    { "<leader>cr",         vim.lsp.buf.rename,                                                     desc = "Rename Symbol" },
    { "<leader>cR",         function() Snacks.rename.rename_file() end,                             desc = "Rename File" },
    { "<leader>cd",         vim.diagnostic.open_float,                                              desc = "Line Diagnostics" },
    {
        "<leader>cD",
        function()
            vim.diagnostic.open_float(nil, { border = "rounded" })
            vim.diagnostic.open_float()
        end,
        desc = "Diagnostics {focused)"
    },
    { "<leader>cl", vim.diagnostic.setloclist,                                                                              desc = "Add Diag to List" },
    { "<leader>ck", vim.lsp.buf.signature_help,                                                                             desc = "Signature Help" }, -- TODO: Insert mode bind for this
    { "<leader>cK", vim.lsp.buf.hover,                                                                                      desc = "Hover" },
    { "]d",         diagnostic_goto(true),                                                                                  desc = "Next Diagnostic" },
    { "[d",         diagnostic_goto(false),                                                                                 desc = "Prev Diagnostic" },
    { "]e",         diagnostic_goto(true, "ERROR"),                                                                         desc = "Next Error" },
    { "[e",         diagnostic_goto(false, "ERROR"),                                                                        desc = "Prev Error" },
    { "]w",         diagnostic_goto(true, "WARN"),                                                                          desc = "Next Warning" },
    { "[w",         diagnostic_goto(false, "WARN"),                                                                         desc = "Prev Warning" },
    { "[q",         vim.cmd.cprev,                                                                                          desc = "Previous Quickfix" },
    { "]q",         vim.cmd.cnext,                                                                                          desc = "Next Quickfix" },

    -- git
    { "<leader>gb", function() Snacks.picker.git_branches() end,                                                            desc = "Git Branches" },
    { "<leader>gl", function() Snacks.picker.git_log() end,                                                                 desc = "Git Log" },
    { "<leader>gL", function() Snacks.picker.git_log_line() end,                                                            desc = "Git Log Line" },
    { "<leader>gs", function() Snacks.picker.git_status() end,                                                              desc = "Git Status" },
    { "<leader>gS", function() Snacks.picker.git_stash() end,                                                               desc = "Git Stash" },
    { "<leader>gd", function() Snacks.picker.git_diff() end,                                                                desc = "Git Diff (Hunks)" },
    { "<leader>gf", function() Snacks.picker.git_log_file() end,                                                            desc = "Git Log File" },
    { "<leader>gB", function() Snacks.gitbrowse() end,                                                                      desc = "Git Browse (open)",          mode = { "n", "x" } },
    { "<leader>gY", function() Snacks.gitbrowse({ open = function(url) vim.fn.setreg("+", url) end, notify = false, }) end, desc = "Git Browse (open)",          mode = { "n", "x" } },
    -- gh
    { "<leader>gi", function() Snacks.picker.gh_issue() end,                                                                desc = "GitHub Issues (open)" },
    { "<leader>gI", function() Snacks.picker.gh_issue({ state = "all" }) end,                                               desc = "GitHub Issues (all)" },
    { "<leader>gp", function() Snacks.picker.gh_pr() end,                                                                   desc = "GitHub Pull Requests (open)" },
    { "<leader>gP", function() Snacks.picker.gh_pr({ state = "all" }) end,                                                  desc = "GitHub Pull Requests (all)" },

    -- gitsigns
    {
        "]h",
        function()
            if vim.wo.diff then
                vim.cmd.normal({ "]c", bang = true })
            else
                require("gitsigns").nav_hunk("next")
            end
        end,
        desc = "Next Hunk"
    },
    {
        "[h",
        function()
            if vim.wo.diff then
                vim.cmd.normal({ "[c", bang = true })
            else
                require("gitsigns").nav_hunk("prev")
            end
        end,
        desc = "Prev Hunk"
    },
    { "]H",          function() require("gitsigns").nav_hunk("last") end,            desc = "Last Hunk" },
    { "[H",          function() require("gitsigns").nav_hunk("first") end,           desc = "First Hunk" },
    { "<leader>ghs", function() require("gitsigns").stage_hunk() end,                desc = "Stage Hunk" },
    { "<leader>ghr", function() require("gitsigns").reset_hunk() end,                desc = "Reset Hunk" },
    { "<leader>ghs", function() require("gitsigns").stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, desc = "Stage Selection", mode = "x" },
    { "<leader>ghr", function() require("gitsigns").reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, desc = "Reset Selection", mode = "x" },
    { "<leader>ghl", function() local l = vim.fn.line("."); require("gitsigns").stage_hunk({ l, l }) end, desc = "Stage Line" },
    { "<leader>ghL", function() local l = vim.fn.line("."); require("gitsigns").reset_hunk({ l, l }) end, desc = "Reset Line" },
    { "<leader>ghS", function() require("gitsigns").stage_buffer() end,              desc = "Stage Buffer" },
    { "<leader>ghR", function() require("gitsigns").reset_buffer() end,              desc = "Reset Buffer" },
    { "<leader>ghp", function() require("gitsigns").preview_hunk_inline() end,       desc = "Preview Hunk Inline" },
    { "<leader>ghb", function() require("gitsigns").blame_line({ full = true }) end, desc = "Blame Line" },
    { "<leader>ghB", function() require("gitsigns").blame() end,                     desc = "Blame Buffer" },
    { "<leader>ghd", function() require("gitsigns").diffthis() end,                  desc = "Diff This" },
    { "<leader>ghD", function() require("gitsigns").diffthis("~") end,               desc = "Diff This ~" },
    { "ih",          ":<C-U>Gitsigns select_hunk<CR>",                               desc = "GitSigns Select Hunk",     mode = { "o", "x" } },

    -- history
    { '<leader>h/',  function() Snacks.picker.search_history() end,                  desc = "Search History" },
    { "<leader>hu",  function() Snacks.picker.undo() end,                            desc = "Undo History" },
    { "<leader>h:",  function() Snacks.picker.command_history() end,                 desc = "Command History" },
    { "<leader>hn",  function() Snacks.picker.notifications() end,                   desc = "Notification History" },
    { "<leader>un",  function() Snacks.notifier.show_history() end,                  desc = "Notification History" },
    { "<leader>uN",  function() Snacks.notifier.hide() end,                          desc = "Dismiss All Notifications" },

    -- LSP
    { "gd",          function() Snacks.picker.lsp_definitions() end,                 desc = "Goto Definition" },
    { "gD",          function() Snacks.picker.lsp_declarations() end,                desc = "Goto Declaration" },
    { "gr",          function() Snacks.picker.lsp_references() end,                  desc = "References" ,              nowait = true},
    { "gI",          function() Snacks.picker.lsp_implementations() end,             desc = "Goto Implementation" },
    { "gt",          function() Snacks.picker.lsp_type_definitions() end,            desc = "Goto T[y]pe Definition" },
    { "gai",         function() Snacks.picker.lsp_incoming_calls() end,              desc = "C[a]lls Incoming" },
    { "gao",         function() Snacks.picker.lsp_outgoing_calls() end,              desc = "C[a]lls Outgoing" },
    { "<leader>ss",  function() Snacks.picker.lsp_symbols() end,                     desc = "LSP Symbols" },
    { "<leader>sS",  function() Snacks.picker.lsp_workspace_symbols() end,           desc = "LSP Workspace Symbols" },

    -- Debug
    {
        "<leader>dt",
        function()
            require("dap").toggle_breakpoint()
        end,
        desc = "Toggle Breakpoint",
    },
    {
        "<leader>dc",
        function()
            require("dap").continue()
        end,
        desc = "Continue",
    },
    {
        "<leader>di",
        function()
            require("dap").step_into()
        end,
        desc = "Step Into",
    },
    {
        "<leader>do",
        function()
            require("dap").step_over()
        end,
        desc = "Step Over",
    },
    {
        "<leader>du",
        function()
            require("dap").step_out()
        end,
        desc = "Step Out",
    },
    {
        "<leader>ds",
        function()
            local widgets = require("dap.ui.widgets")
            widgets.sidebar(widgets.scopes)
        end,
        desc = "DAP Scopes",
    },
    {
        "<leader>df",
        function()
            local widgets = require("dap.ui.widgets")
            widgets.sidebar(widgets.frames)
        end,
        desc = "DAP Frames",
    },
    {
        "<leader>de",
        function()
            local widgets = require("dap.ui.widgets")
            widgets.sidebar(widgets.expression)
        end,
        desc = "DAP Expressions",
    },
    {
        "<leader>dT",
        function()
            local widgets = require("dap.ui.widgets")
            widgets.sidebar(widgets.threads)
        end,
        desc = "DAP Threads",
    },
    {
        "<leader>dh",
        function() require("dap.ui.widgets").hover(nil, { border = "rounded" }) end,
        desc = "DAP Hover",
    },
    {
        "<leader>dr",
        function() require("dap").repl.toggle(nil, "tab split") end,
        desc = "DAP REPL",
    },
    -- Trad debug keybinds
    { "<F4>",  "<CMD>DapTerminate<CR>",                       desc = "DAP Terminate" },
    { "<F5>",  "<CMD>DapContinue<CR>",                        desc = "DAP Continue" },
    { "<F6>",  function() require("dap").run_to_cursor() end, desc = "Run to Cursor" },
    { "<F9>",  "<CMD>DapToggleBreakpoint<CR>",                desc = "Toggle Breakpoint" },
    { "<F10>", "<CMD>DapStepOver<CR>",                        desc = "Step Over" },
    { "<F11>", "<CMD>DapStepInto<CR>",                        desc = "Step Into" },
    { "<F12>", "<CMD>DapStepOut<CR>",                         desc = "Step Out" },
    { "<F17>", function() require("dap").run_last() end,      desc = "Run Last" },
    {
        "<F8>",
        function()
            vim.ui.input(
                { prompt = "Breakpoint condition: " },
                function(input) require("dap").set_breakpoint(input) end
            )
        end,
        desc = "Conditional Breakpoint",
    },

    -- list (Trouble)
    { "<leader>ld", "<cmd>Trouble diagnostics toggle<cr>",                            desc = "Diagnostics (Trouble)" },
    { "<leader>lD", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",               desc = "Buffer Diagnostics (Trouble)" },
    { "<leader>ls", "<cmd>Trouble symbols toggle<cr>",                                desc = "Symbols (Trouble)" },
    { "<leader>ll", "<cmd>Trouble lsp toggle<cr>",                                    desc = "LSP references/definitions/... (Trouble)" },
    { "<leader>lL", "<cmd>Trouble loclist toggle<cr>",                                desc = "Location List (Trouble)" },
    { "<leader>lq", "<cmd>Trouble qflist toggle<cr>",                                 desc = "Quickfix List (Trouble)" },
    { "<leader>lt", "<cmd>Trouble todo toggle<cr>",                                   desc = "Todo (Trouble)" },
    { "<leader>lT", "<cmd>Trouble todo toggle filter = {tag = {TODO,FIX,FIXME}}<cr>", desc = "Todo/Fix/Fixme (Trouble)" },
    {
        "[q",
        function()
            if require("trouble").is_open() then
                require("trouble").prev({ skip_groups = true, jump = true })
            else
                local ok, err = pcall(vim.cmd.cprev)
                if not ok then
                    vim.notify(err, vim.log.levels.ERROR)
                end
            end
        end,
        desc = "Previous Trouble/Quickfix Item",
    },
    {
        "]q",
        function()
            if require("trouble").is_open() then
                require("trouble").next({ skip_groups = true, jump = true })
            else
                local ok, err = pcall(vim.cmd.cnext)
                if not ok then
                    vim.notify(err, vim.log.levels.ERROR)
                end
            end
        end,
        desc = "Next Trouble/Quickfix Item",
    },

    -- Comments
    { "gco",        "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>",                    desc = "Add Comment Below" },
    { "gcO",        "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>",                    desc = "Add Comment Above" },
    { "]t",         function() require("todo-comments").jump_next() end,           desc = "Next Todo Comment" },
    { "[t",         function() require("todo-comments").jump_prev() end,           desc = "Previous Todo Comment" },

    -- Tests
    { "<leader>tn", function() require("neotest").run.run() end,                   desc = "Run nearest test" },
    { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run all tests in file" },
    { "<leader>ts", function() require("neotest").summary.toggle() end,            desc = "Toggle test summary" },
    { "<leader>to", function() require("neotest").output_panel.toggle() end,       desc = "Toggle test output" },
    { "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, desc = "Debug nearest test" },

    -- Run / build: dispatched to cmake-tools or cargo by the nearest
    -- CMakeLists.txt / Cargo.toml (see usr/plugins/build/dispatch.lua)
    { "<leader>rb", build_action("build"),                desc = "Build" },
    { "<leader>rB", build_action("clean_build"),          desc = "Clean + Build" },
    { "<leader>rf", build_action("build_file"),           desc = "Build Current File" },
    { "<leader>rr", build_action("run"),                  desc = "Run" },
    { "<leader>rd", build_action("debug"),                desc = "Debug" },
    { "<leader>rg", build_action("generate"),             desc = "Generate (CMake)" },
    { "<leader>rc", build_action("clean"),                desc = "Clean" },
    { "<leader>rt", build_action("select_build_target"),  desc = "Select Build Target" },
    { "<leader>rT", build_action("select_launch_target"), desc = "Select Launch Target" },
    { "<leader>ry", build_action("select_build_type"),    desc = "Select Build Type" },
    { "<leader>ra", build_action("launch_args"),          desc = "Launch Args" },
    { "<leader>rs", build_action("stop"),                 desc = "Stop Build/Run" },
    { "<leader>ro", "<cmd>OverseerToggle<cr>",          desc = "Overseer Task List" },
    { "<leader>rO", "<cmd>OverseerRun<cr>",             desc = "Overseer Run Task" },

    -- Utils
    { "<leader>uK", "<cmd>norm! K<cr>",                                            desc = "Keywordprg" },
    { "<leader>ur", "<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>",        desc = "Redraw / Clear hlsearch / Diff Update" },
    { "<leader>uC", function() Snacks.picker.colorschemes() end,                   desc = "Colorschemes" },

    -- Other
    { "]]",         function() Snacks.words.jump(vim.v.count1) end,                desc = "Next Reference",                       mode = { "n", "t" } },
    { "[[",         function() Snacks.words.jump(-vim.v.count1) end,               desc = "Prev Reference",                       mode = { "n", "t" } },
}

--- MAP THEM. ---
for _, map in ipairs(bindings) do
    keymap(
        map.mode or "n",
        map[1],
        map[2],
        { desc = map.desc, nowait = map.nowait, remap = map.remap }
    )
end


--- UTILS ---
-- Snacks toggle options
Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
Snacks.toggle.diagnostics():map("<leader>ud")
Snacks.toggle.line_number():map("<leader>ul")
Snacks.toggle
    .option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2, name = "Conceal Level" })
    :map("<leader>uc")
Snacks.toggle
    .option("showtabline", { off = 0, on = vim.o.showtabline > 0 and vim.o.showtabline or 2, name = "Tabline" })
    :map("<leader>uA")
Snacks.toggle.treesitter():map("<leader>uT")
Snacks.toggle.option("background", { off = "light", on = "dark", name = "Dark Background" }):map("<leader>ub")
Snacks.toggle.dim():map("<leader>uD")
Snacks.toggle.animate():map("<leader>ua")
Snacks.toggle.indent():map("<leader>ug")
Snacks.toggle.scroll():map("<leader>uS")
Snacks.toggle.new({
    id = "autoformat",
    name = "Format on Save (global)",
    get = function() return vim.g.autoformat ~= false end,
    set = function(state) vim.g.autoformat = state end,
}):map("<leader>uf")
Snacks.toggle.new({
    id = "autoformat_buffer",
    name = "Format on Save (buffer)",
    get = function()
        local b = vim.b.autoformat
        if b == nil then return vim.g.autoformat ~= false end
        return b
    end,
    set = function(state) vim.b.autoformat = state end,
}):map("<leader>uF")
Snacks.toggle.profiler():map("<leader>dpp")
Snacks.toggle.profiler_highlights():map("<leader>dph")

if vim.lsp.inlay_hint then
    Snacks.toggle.inlay_hints():map("<leader>uh")
end

-- Add undo break-points at punctuation
for _, char in ipairs({ ",", ".", "!", "?", ";", ":" }) do
    keymap("i", char, char .. "<C-g>u")
end

-- highlights under cursor
keymap("n", "<leader>ui", vim.show_pos, { desc = "Inspect Pos" })
keymap("n", "<leader>uI", function()
    vim.treesitter.inspect_tree()
    vim.api.nvim_input("I")
end, { desc = "Inspect Tree" })

-- save file
keymap({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })

--- LINES ---
-- better up/down
keymap({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
keymap({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
keymap({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })
keymap({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

-- Shift Lines
keymap("n", "<leader>mj", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Shift lines Down" })
keymap("n", "<leader>mk", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Shift lines Up" })
keymap("v", "<leader>mj", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Shift lines Down" })
keymap("v", "<leader>mk", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Shift lines Up" })

keymap("i", "<A-Down>", "<esc><cmd>m .+1<cr>==gi", { desc = "Shift lines Down" })
keymap("i", "<A-Up>", "<esc><cmd>m .-2<cr>==gi", { desc = "Shift lines Up" })

-- Centre view on jumps
keymap("n", "n", "nzz", defopts)
keymap("n", "N", "Nzz", defopts)
keymap("n", "*", "*zz", defopts)
keymap("n", "#", "#zz", defopts)
keymap("n", "g*", "g*zz", defopts)
keymap("n", "g#", "g#zz", defopts)

-- Stay in indent mode
keymap("v", "<", "<gv", defopts)
keymap("v", ">", ">gv", defopts)

-- Keep register contents on paste replace
keymap("x", "p", [["_dP]])


------------------------- Weird shit under here

-- What?
keymap("n", "<C-i>", "<C-i>", defopts)

-- Do I need this? It overwrites my view centring binds
-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
keymap("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next Search Result" })
keymap("x", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
keymap("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
keymap("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev Search Result" })
keymap("x", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
keymap("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })

-- Easy normal mode in terminal (test this) do I use it?
vim.api.nvim_set_keymap("t", "<C-;>", "<C-\\><C-n>", defopts)
