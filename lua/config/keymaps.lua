-- VSCodium-style word navigation
--   <C-Right>: jump to the end of the next word (cursor lands after it in insert mode)
--   <C-Left>:  jump to the start of the previous word

-- Insert mode: the cursor sits *between* characters, so "end of word" means
-- just after the word's last character, like VSCodium's cursorWordEndRight.
local function insert_word_end_right()
    local lnum, col = unpack(vim.api.nvim_win_get_cursor(0))

    -- Step back one character so `e` also stops at the end of the word
    -- the cursor is currently inside (instead of skipping to the next one).
    if col > 0 then
        vim.api.nvim_win_set_cursor(0, { lnum, col - 1 })
    elseif lnum > 1 then
        local prev = vim.api.nvim_buf_get_lines(0, lnum - 2, lnum - 1, true)[1]
        vim.api.nvim_win_set_cursor(0, { lnum - 1, math.max(#prev - 1, 0) })
    end

    vim.cmd("normal! e")

    -- Move past the last character of the word (multibyte-safe).
    local l, c = unpack(vim.api.nvim_win_get_cursor(0))
    local line = vim.api.nvim_get_current_line()
    local char = vim.fn.matchstr(line, [[\%]] .. (c + 1) .. [[c.]])
    vim.api.nvim_win_set_cursor(0, { l, c + #char })
end

vim.keymap.set("i", "<C-Right>", insert_word_end_right, { desc = "Jump to end of next word" })
vim.keymap.set("i", "<C-Left>", "<Cmd>normal! b<CR>", { desc = "Jump to start of previous word" })
vim.keymap.set({ "n", "x", "o" }, "<C-Right>", "e", { desc = "Jump to end of next word" })
vim.keymap.set({ "n", "x", "o" }, "<C-Left>", "b", { desc = "Jump to start of previous word" })

-- VSCodium-style multi-cursor from insert mode (<C-S-Up>/<C-S-Down>).
-- Normal-mode bindings come from vim-visual-multi (see plugins/visual_multi.lua).
-- Leave insert mode without the usual one-column shift, then add the cursor.
local function add_cursor_from_insert(plug)
    return function()
        local pos = vim.api.nvim_win_get_cursor(0)
        vim.cmd.stopinsert()
        vim.schedule(function()
            vim.api.nvim_win_set_cursor(0, pos)
            vim.api.nvim_feedkeys(vim.keycode(plug), "m", false)
        end)
    end
end

vim.keymap.set("i", "<C-S-Down>", add_cursor_from_insert("<Plug>(VM-Add-Cursor-Down)"), { desc = "Add cursor below" })
vim.keymap.set("i", "<C-S-Up>", add_cursor_from_insert("<Plug>(VM-Add-Cursor-Up)"), { desc = "Add cursor above" })
