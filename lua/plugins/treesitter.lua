return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",

    config = function()
        require("nvim-treesitter").install({
            -- Documentation
            "markdown",
            "markdown_inline",
            "latex",
            "typst",
            "html",
            "latex",

            -- Configuration and data
            "yaml",
            "json",
            "jsonc",
            "toml",
            "xml",

            -- Programming languages
            "bash",
            "python",
            "rust",
            "lua",
            "javascript",
            "typescript",
            "tsx",
            "css",
            "scss",
            "go",
            "c",
            "cpp",
            "sql",
            "r",
            "julia",

            -- Tooling
            "vim",
            "vimdoc",
            "regex",
            "diff",
            "dockerfile",
            "gitcommit",
            "gitignore",
            "query",
        })

        vim.api.nvim_create_autocmd("FileType", {
            callback = function(args)
                pcall(vim.treesitter.start, args.buf)
            end,
        })
    end,
}

