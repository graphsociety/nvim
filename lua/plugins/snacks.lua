return {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,

    ---@type snacks.Config
    opts = {
        bigfile = { enabled = true },
        quickfile = { enabled = true },
        input = { enabled = true },
        scope = { enabled = true },
        words = { enabled = true },

        -- Herdr already handles these
        dashboard = { enabled = false },
        explorer = { enabled = false },
        terminal = { enabled = false },

        -- Avoid unnecessary animations
        scroll = { enabled = false },

        -- Editor UI
        statuscolumn = { enabled = false },

        notifier = {
            enabled = true,
            timeout = 3000,
        },

        -- Avoid visual conflicts with Markview
        indent = {
            enabled = true,
            animate = { enabled = false },

            filter = function(buf)
                local ft = vim.bo[buf].filetype

                return vim.g.snacks_indent ~= false
                and vim.b[buf].snacks_indent ~= false
                and vim.bo[buf].buftype == ""
                and ft ~= "markdown"
                and ft ~= "quarto"
                and ft ~= "rmd"
                and ft ~= "typst"
            end,
        },

        -- Compact picker for narrow Herdr panes
        picker = {
            enabled = true,

            layout = {
                preset = function()
                    return vim.o.columns >= 120
                    and "default"
                    or "vertical"
                end,
            },

            actions = {
                trouble_open = function(...)
                    return require("trouble.sources.snacks").actions.trouble_open(...)
                end,
            },

            win = {
                input = {
                    keys = {
                        ["<c-t>"] = {
                            "trouble_open",
                            mode = { "n", "i" },
                        },
                    },
                },
            },
        },
    },

    keys = {
        -- Files and buffers
        { "<leader><space>", function() Snacks.picker.smart() end, desc = "Smart Find Files" },
        { "<leader>,", function() Snacks.picker.buffers() end, desc = "Buffers" },
        { "<leader>ff", function() Snacks.picker.files() end, desc = "Find Files" },
        { "<leader>fg", function() Snacks.picker.git_files() end, desc = "Git Files" },
        { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent Files" },
        { "<leader>fp", function() Snacks.picker.projects() end, desc = "Projects" },
        {
            "<leader>fc",
            function()
                Snacks.picker.files({
                    cwd = vim.fn.stdpath("config"),
                })
            end,
            desc = "Neovim Config Files",
        },

        -- Search
        { "<leader>/", function() Snacks.picker.grep() end, desc = "Live Grep" },
        { "<leader>sg", function() Snacks.picker.grep() end, desc = "Live Grep" },
        { "<leader>sb", function() Snacks.picker.lines() end, desc = "Buffer Lines" },
        { "<leader>sB", function() Snacks.picker.grep_buffers() end, desc = "Grep Buffers" },
        {
            "<leader>sw",
            function() Snacks.picker.grep_word() end,
            mode = { "n", "x" },
            desc = "Search Word or Selection",
        },

        -- Git
        { "<leader>gb", function() Snacks.picker.git_branches() end, desc = "Git Branches" },
        { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Git Log" },
        { "<leader>gL", function() Snacks.picker.git_log_line() end, desc = "Git Line History" },
        { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git Status" },
        { "<leader>gS", function() Snacks.picker.git_stash() end, desc = "Git Stash" },
        { "<leader>gd", function() Snacks.picker.git_diff() end, desc = "Git Diff" },
        { "<leader>gf", function() Snacks.picker.git_log_file() end, desc = "Git File History" },
        { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
        {
            "<leader>gB",
            function() Snacks.gitbrowse() end,
            mode = { "n", "x" },
            desc = "Open Git Repository",
        },

        -- GitHub
        { "<leader>gi", function() Snacks.picker.gh_issue() end, desc = "GitHub Issues" },
        { "<leader>gp", function() Snacks.picker.gh_pr() end, desc = "GitHub Pull Requests" },

        -- Neovim internals
        { "<leader>:", function() Snacks.picker.command_history() end, desc = "Command History" },
        { "<leader>sC", function() Snacks.picker.commands() end, desc = "Commands" },
        { "<leader>sh", function() Snacks.picker.help() end, desc = "Help" },
        { "<leader>sH", function() Snacks.picker.highlights() end, desc = "Highlight Groups" },
        { "<leader>sk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
        { "<leader>sa", function() Snacks.picker.autocmds() end, desc = "Autocommands" },
        { "<leader>sp", function() Snacks.picker.lazy() end, desc = "Plugin Specs" },
        { "<leader>su", function() Snacks.picker.undo() end, desc = "Undo History" },
        { "<leader>sR", function() Snacks.picker.resume() end, desc = "Resume Picker" },
        { "<leader>sj", function() Snacks.picker.jumps() end, desc = "Jumps" },
        { "<leader>sm", function() Snacks.picker.marks() end, desc = "Marks" },
        { "<leader>sq", function() Snacks.picker.qflist() end, desc = "Quickfix" },
        { "<leader>sM", function() Snacks.picker.man() end, desc = "Man Pages" },
        { '<leader>s"', function() Snacks.picker.registers() end, desc = "Registers" },

        -- Diagnostics
        { "<leader>sd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
        { "<leader>sD", function() Snacks.picker.diagnostics_buffer() end, desc = "Buffer Diagnostics" },

        -- LSP
        { "gd", function() Snacks.picker.lsp_definitions() end, desc = "Goto Definition" },
        { "gD", function() Snacks.picker.lsp_declarations() end, desc = "Goto Declaration" },
        { "grr", function() Snacks.picker.lsp_references() end, desc = "References" },
        { "gri", function() Snacks.picker.lsp_implementations() end, desc = "Implementations" },
        { "gy", function() Snacks.picker.lsp_type_definitions() end, desc = "Type Definition" },
        { "gai", function() Snacks.picker.lsp_incoming_calls() end, desc = "Incoming Calls" },
        { "gao", function() Snacks.picker.lsp_outgoing_calls() end, desc = "Outgoing Calls" },
        { "<leader>ss", function() Snacks.picker.lsp_symbols() end, desc = "Document Symbols" },
        { "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, desc = "Workspace Symbols" },

        -- Editor utilities
        { "<leader>n", function() Snacks.notifier.show_history() end, desc = "Notifications" },
        { "<leader>un", function() Snacks.notifier.hide() end, desc = "Dismiss Notifications" },
        { "<leader>bd", function() Snacks.bufdelete() end, desc = "Delete Buffer" },
        { "<leader>cR", function() Snacks.rename.rename_file() end, desc = "Rename File" },
        { "<leader>.", function() Snacks.scratch() end, desc = "Scratch Buffer" },
        { "<leader>S", function() Snacks.scratch.select() end, desc = "Select Scratch Buffer" },
        { "<leader>z", function() Snacks.zen() end, desc = "Zen Mode" },
        { "<leader>Z", function() Snacks.zen.zoom() end, desc = "Zoom" },
        { "<leader>uC", function() Snacks.picker.colorschemes() end, desc = "Colorschemes" },
    },

    init = function()
        vim.api.nvim_create_autocmd("User", {
            pattern = "VeryLazy",
            callback = function()
                -- Debugging utilities
                _G.dd = function(...)
                    Snacks.debug.inspect(...)
                end

                _G.bt = function()
                    Snacks.debug.backtrace()
                end

                -- UI toggles
                Snacks.toggle.option("spell", {
                    name = "Spelling",
                }):map("<leader>us")

                Snacks.toggle.option("wrap", {
                    name = "Wrap",
                }):map("<leader>uw")

                Snacks.toggle.option("relativenumber", {
                    name = "Relative Numbers",
                }):map("<leader>uL")

                Snacks.toggle.option("conceallevel", {
                    off = 0,
                    on = 2,
                }):map("<leader>uc")

                Snacks.toggle.diagnostics():map("<leader>ud")
                Snacks.toggle.line_number():map("<leader>ul")
                Snacks.toggle.treesitter():map("<leader>uT")
                Snacks.toggle.inlay_hints():map("<leader>uh")
                Snacks.toggle.indent():map("<leader>ug")
                Snacks.toggle.dim():map("<leader>uD")
            end,
        })
    end,
}

