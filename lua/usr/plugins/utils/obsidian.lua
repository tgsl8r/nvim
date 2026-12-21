-- obsidian-nvim/obsidian.nvim (the maintained community fork)
-- Option names have moved between releases: if anything errors, check
-- :checkhealth obsidian and :Obsidian help against your installed version.
-- Matches the kb vault conventions: see ~/kb/docs/obsidian-nvim.md
vim.pack.add({
    {
        src = "https://github.com/obsidian-nvim/obsidian.nvim",
        version = vim.version.range("*"), -- latest release; remove to track main
    },
})

-- Daily notes are named daily-log-YYYY-MM-DD.md. In a daily note's template,
-- {{date}} is that note's date, not today's, so :Obsidian yesterday and
-- :Obsidian tomorrow get the right title. This matches the Obsidian app.
local function daily_note_date(ctx)
    local id = ctx.partial_note and ctx.partial_note.id
    return id and tostring(id):match("^daily%-log%-(%d%d%d%d%-%d%d%-%d%d)$")
end

require("obsidian").setup({
    legacy_commands = false,
    workspaces = { { name = "kb", path = "~/kb" } },

    -- New notes go in notes/, with a kebab-case filename from the title
    notes_subdir = "notes",
    new_notes_location = "notes_subdir",
    note_id_func = require("obsidian.builtin").title_id,
    note = { template = "note.md" },

    -- [label](relative/path.md), never [[wikilinks]]. auto_update rewrites
    -- inbound links when a note is renamed through the LSP rename.
    link = { style = "markdown", format = "relative", auto_update = true },

    -- Keep the vault's keys, drop `id`, leave out empty tag and alias lists,
    -- and write keys in the order USAGE.md lists them.
    frontmatter = {
        enabled = true,
        func = function(note)
            local out = vim.deepcopy(note.metadata or {})
            out.id = nil
            if note.tags and #note.tags > 0 then out.tags = note.tags end
            if note.aliases and #note.aliases > 0 then out.aliases = note.aliases end
            return out
        end,
        sort = { "title", "created", "type", "status", "tags", "aliases", "source", "snapshot" },
    },

    -- Same folder and date format as Obsidian's core Templates plugin
    templates = {
        folder = "_templates",
        date_format = "YYYY-MM-DD",
        time_format = "HH:mm",
        substitutions = {
            date = function(ctx, suffix)
                local daily = not suffix and daily_note_date(ctx)
                return daily or require("obsidian.date").format(os.time(), suffix or "YYYY-MM-DD")
            end,
        },
    },

    -- Daily logs: notes/daily-log-YYYY-MM-DD.md from _templates/daily.md.
    -- A `%` in date_format makes it a strftime format, which allows the prefix.
    -- No default tags: the template sets them
    daily_notes = {
        folder = "notes",
        date_format = "daily-log-%Y-%m-%d",
        template = "daily.md",
        default_tags = {},
    },

    -- Pasted images: attachments/<note>-<timestamp>.png. notes/ must be flat
    attachments = {
        folder = "attachments",
        img_name_func = function()
            return vim.fn.expand("%:t:r") .. "-" .. os.date("%Y%m%d%H%M%S")
        end,
        img_text_func = function(path)
            return ("![](../attachments/%s)"):format(vim.fs.basename(tostring(path)))
        end,
    },

    file = { ignore_filters = { "templates/", "snapshots/" } },
})
