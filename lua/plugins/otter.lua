return {
    "jmbuhr/otter.nvim",

    dependencies = {
        "nvim-treesitter/nvim-treesitter",
    },

    opts = {},

    keys = {
        {
            "<leader>oa",
            function()
                require("otter").activate()
            end,
            desc = "Activate Embedded LSP",
        },
        {
            "<leader>od",
            function()
                require("otter").deactivate()
            end,
            desc = "Deactivate Embedded LSP",
        },
    },
}
