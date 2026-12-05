return {
    "quarto-dev/quarto-nvim",

    ft = { "quarto", "markdown" },

    dependencies = {
        "jmbuhr/otter.nvim",
        "nvim-treesitter/nvim-treesitter",
        "benlubas/molten-nvim",
        "jpalardy/vim-slime",
    },

    opts = {
        debug = false,

        lspFeatures = {
            enabled = true,
            chunks = "all",

            languages = {
                "python",
                "r",
                "julia",
                "bash",
                "lua",
                "html",
                "rust",
            },

            diagnostics = {
                enabled = true,
                triggers = { "BufWritePost" },
            },

            completion = {
                enabled = true,
            },
        },

        codeRunner = {
            enabled = true,
            default_method = "molten",

            ft_runners = {
                python = "molten",
                r = "molten",
                julia = "molten",
                bash = "slime",
            },

            never_run = { "yaml" },
        },
    },

    keys = {
        {
            "<leader>qc",
            function()
                require("quarto.runner").run_cell()
            end,
            desc = "Run Code Cell",
        },
        {
            "<leader>qa",
            function()
                require("quarto.runner").run_above()
            end,
            desc = "Run Cells Above",
        },
        {
            "<leader>qA",
            function()
                require("quarto.runner").run_all()
            end,
            desc = "Run All Cells",
        },
        {
            "<leader>ql",
            function()
                require("quarto.runner").run_line()
            end,
            desc = "Run Line",
        },
        {
            "<leader>qr",
            function()
                require("quarto.runner").run_range()
            end,
            mode = "x",
            desc = "Run Selection",
        },
        {
            "<leader>qp",
            "<cmd>QuartoPreview<cr>",
            desc = "Preview Document",
        },
        {
            "<leader>qs",
            "<cmd>QuartoClosePreview<cr>",
            desc = "Stop Preview",
        },
    },
}
