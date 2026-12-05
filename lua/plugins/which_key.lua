return {
    "folke/which-key.nvim",
    event = "VeryLazy",

    opts = {
        preset = "modern",
        delay = 200,

        spec = {
            { "<leader>f", group = "Files" },
            { "<leader>g", group = "Git" },
            { "<leader>s", group = "Search" },
            { "<leader>c", group = "Code" },
            { "<leader>u", group = "UI / Toggles" },
            { "<leader>x", group = "Diagnostics / Trouble" },
            { "<leader>b", group = "Buffers" },
            { "<leader>m", group = "Markdown" },
            { "<leader>j", group = "Jupyter / Molten" },
            { "<leader>q", group = "Quarto" },
            { "<leader>o", group = "Otter / Embedded LSP" },
            { "<leader>r", group = "REPL / Slime" },
        },
    },

    keys = {
        {
            "<leader>?",
            function()
                require("which-key").show({ global = false })
            end,
            desc = "Buffer Local Keymaps",
        },
    },
}
