return {
    "OXY2DEV/markview.nvim",
    lazy = false,

    dependencies = {
        "nvim-treesitter/nvim-treesitter",
    },

    opts = {
        preview = {
            enable = true,

            filetypes = {
                "markdown",
                "quarto",
                "rmd",
                "typst",
            },

            modes = { "n", "no", "c", "i" },
            hybrid_modes = { "n", "i" },

            linewise_hybrid_mode = true,
            icon_provider = "internal",
            max_buf_lines = 5000,
        },
    },

    keys = {
        {
            "<leader>mv",
            "<cmd>Markview toggle<cr>",
            desc = "Toggle Markdown preview",
        },
        {
            "<leader>mh",
            "<cmd>Markview hybridToggle<cr>",
            desc = "Toggle Markdown hybrid mode",
        },
    },
}
