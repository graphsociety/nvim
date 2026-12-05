return {
    "jpalardy/vim-slime",
    lazy = false,

    init = function()
        vim.g.slime_target = "neovim"
        vim.g.slime_python_ipython = 1
        vim.g.slime_no_mappings = 1
        vim.g.slime_bracketed_paste = 1

        vim.g.slime_cell_delimiter = "# %%"
    end,

    keys = {
        {
            "<leader>rl",
            "<Plug>SlimeLineSend",
            mode = "n",
            desc = "Send Line to REPL",
        },
        {
            "<leader>rr",
            "<Plug>SlimeRegionSend",
            mode = "x",
            desc = "Send Selection to REPL",
        },
        {
            "<leader>rc",
            "<Plug>SlimeConfig",
            desc = "Configure REPL Target",
        },
        {
            "<leader>rb",
            "<cmd>SlimeSendCell<cr>",
            desc = "Send Code Cell to REPL",
        },
        {
            "<leader>rp",
            "<cmd>botright 12split | terminal ipython<cr>",
            desc = "Open IPython REPL",
        },
        {
            "<leader>rs",
            "<cmd>botright 12split | terminal bash<cr>",
            desc = "Open Bash REPL",
        },
    },
}
