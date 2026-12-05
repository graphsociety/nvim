return {
    "folke/trouble.nvim",
    cmd = "Trouble",

    opts = {
        auto_close = true,
        auto_open = false,
        auto_preview = true,
        auto_refresh = true,
        focus = false,
        follow = true,
        indent_guides = true,
        warn_no_results = true,
        open_no_results = false,

        win = {
            type = "split",
            position = "bottom",
            size = 10,
        },

        modes = {
            diagnostics = {
                auto_open = false,
            },

            symbols = {
                focus = false,
                win = {
                    position = "right",
                    size = 30,
                },
            },

            lsp = {
                focus = false,
                win = {
                    position = "bottom",
                    size = 12,
                },
            },
        },
    },

    keys = {
        {
            "<leader>xx",
            "<cmd>Trouble diagnostics toggle<cr>",
            desc = "Workspace Diagnostics",
        },
        {
            "<leader>xX",
            "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
            desc = "Buffer Diagnostics",
        },
        {
            "<leader>cs",
            "<cmd>Trouble symbols toggle<cr>",
            desc = "Document Symbols",
        },
        {
            "<leader>cl",
            "<cmd>Trouble lsp toggle<cr>",
            desc = "LSP References and Definitions",
        },
        {
            "<leader>xL",
            "<cmd>Trouble loclist toggle<cr>",
            desc = "Location List",
        },
        {
            "<leader>xQ",
            "<cmd>Trouble qflist toggle<cr>",
            desc = "Quickfix List",
        },
        {
            "[q",
            function()
                require("trouble").prev({ jump = true })
            end,
            desc = "Previous Trouble Item",
        },
        {
            "]q",
            function()
                require("trouble").next({ jump = true })
            end,
            desc = "Next Trouble Item",
        },
    },
}
