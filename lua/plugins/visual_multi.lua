return {
    "mg979/vim-visual-multi",
    branch = "master",
    lazy = false,

    init = function()
        vim.g.VM_theme = "iceblue"
        vim.g.VM_show_warnings = 1
        vim.g.VM_silent_exit = 1
    end,
}
