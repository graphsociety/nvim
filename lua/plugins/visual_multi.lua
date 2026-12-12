return {
    "mg979/vim-visual-multi",
    branch = "master",
    lazy = false,

    init = function()
        vim.g.VM_theme = "iceblue"
        vim.g.VM_show_warnings = 1
        vim.g.VM_silent_exit = 1

        -- VSCodium-style keys (see also config/keymaps.lua)
        vim.g.VM_maps = {
            -- Ctrl+Shift+Up/Down adds a cursor above/below
            ["Add Cursor Down"] = "<C-S-Down>",
            ["Add Cursor Up"] = "<C-S-Up>",

            -- Inside VM insert mode: Ctrl+Right/Left = word end right / word start left
            ["I Arrow e"] = "<C-Right>",
            ["I Arrow b"] = "<C-Left>",
            ["I Arrow w"] = "",
            ["I Arrow ge"] = "",
            ["I Arrow E"] = "",
            ["I Arrow gE"] = "",
        }
    end,
}
