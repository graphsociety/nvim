-- Mouse-driven scrollbar on the right edge of file windows.
--
--   * Shown only when the buffer's content doesn't fit in the window.
--   * Click anywhere on the track: the thumb centers on that point.
--   * Click and drag the thumb: the view follows the mouse.
--
-- Each bar is a 1-column floating window drawn over the window's last text
-- column. Its rows are highlighted ScrollbarTrack / ScrollbarThumb, which
-- link to PmenuSbar / PmenuThumb unless a colorscheme defines them.

local M = {}

local api = vim.api

-- target window id -> { win = bar window, buf = bar buffer }
local bars = {}
-- bar window id -> target window id (for mouse hit-testing)
local bar_targets = {}
-- active drag: { target = winid, offset = row within the thumb }
local drag = nil

local ns = api.nvim_create_namespace("config_scrollbar")

local allowed_buftypes = { [""] = true, help = true, acwrite = true }

local function set_highlights()
    api.nvim_set_hl(0, "ScrollbarTrack", { link = "PmenuSbar", default = true })
    api.nvim_set_hl(0, "ScrollbarThumb", { link = "PmenuThumb", default = true })
end

local function wants_bar(win)
    if api.nvim_win_get_config(win).relative ~= "" then
        return false -- floating windows (pickers, popups, our own bars)
    end
    local buf = api.nvim_win_get_buf(win)
    if vim.w[win].scrollbar_disabled or vim.b[buf].scrollbar_disabled then
        return false
    end
    return allowed_buftypes[vim.bo[buf].buftype] == true
end

-- Smallest topline that still shows the end of the buffer at the bottom of
-- the window, taking wrapped lines and closed folds into account.
local function max_topline(win, height)
    return api.nvim_win_call(win, function()
        local lnum = api.nvim_buf_line_count(0)
        local top = lnum
        local rows = 0
        while lnum >= 1 do
            local fold_start = vim.fn.foldclosed(lnum)
            local first, h
            if fold_start ~= -1 then
                first, h = fold_start, 1
            else
                first = lnum
                h = api.nvim_win_text_height(win, { start_row = lnum - 1, end_row = lnum - 1 }).all
            end
            if rows + h > height then
                break
            end
            rows = rows + h
            top = first
            lnum = first - 1
        end
        return top
    end)
end

-- Geometry of the scrollbar for a target window, or nil if no bar is needed.
local function geometry(win)
    local info = vim.fn.getwininfo(win)[1]
    local height = info.height
    if height < 1 or info.width < 2 then
        return nil
    end
    local topline = info.topline
    local max_top = max_topline(win, height)
    if max_top <= 1 and topline <= 1 then
        return nil -- everything fits
    end
    max_top = math.max(max_top, topline, 2)

    -- Thumb size is the visible share of the scrollable range.
    local thumb = math.floor(height * height / (max_top - 1 + height) + 0.5)
    thumb = math.min(math.max(thumb, 1), height)

    local travel = height - thumb
    local thumb_top = math.floor((topline - 1) / (max_top - 1) * travel + 0.5)

    return {
        row = info.winrow - 1 + (info.winbar or 0), -- 0-based screen row of text area
        col = info.wincol - 1 + info.width - 1, -- 0-based screen col of last column
        height = height,
        thumb = thumb,
        thumb_top = thumb_top,
        travel = travel,
        max_top = max_top,
    }
end

local function close_bar(target)
    local bar = bars[target]
    if not bar then
        return
    end
    bars[target] = nil
    bar_targets[bar.win] = nil
    if api.nvim_win_is_valid(bar.win) then
        pcall(api.nvim_win_close, bar.win, true)
    end
    if api.nvim_buf_is_valid(bar.buf) then
        pcall(api.nvim_buf_delete, bar.buf, { force = true })
    end
end

local function draw(target, g)
    local bar = bars[target]
    local float_config = {
        relative = "editor",
        row = g.row,
        col = g.col,
        width = 1,
        height = g.height,
        focusable = false,
        mouse = true,
        zindex = 10, -- below completion menus and other popups
        style = "minimal",
    }

    if bar and not (api.nvim_win_is_valid(bar.win) and api.nvim_buf_is_valid(bar.buf)) then
        close_bar(target)
        bar = nil
    end

    if not bar then
        local buf = api.nvim_create_buf(false, true)
        vim.bo[buf].bufhidden = "wipe"
        float_config.noautocmd = true
        local win = api.nvim_open_win(buf, false, float_config)
        vim.wo[win].winhighlight = "Normal:ScrollbarTrack,NormalNC:ScrollbarTrack"
        vim.wo[win].winblend = 0
        bar = { win = win, buf = buf }
        bars[target] = bar
        bar_targets[win] = target
    else
        api.nvim_win_set_config(bar.win, float_config)
    end

    local lines = {}
    for i = 1, g.height do
        lines[i] = " "
    end
    api.nvim_buf_set_lines(bar.buf, 0, -1, false, lines)
    api.nvim_buf_clear_namespace(bar.buf, ns, 0, -1)
    for row = g.thumb_top, g.thumb_top + g.thumb - 1 do
        api.nvim_buf_set_extmark(bar.buf, ns, row, 0, { line_hl_group = "ScrollbarThumb" })
    end
end

function M.refresh()
    local wanted = {}
    for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
        if wants_bar(win) then
            local ok, g = pcall(geometry, win)
            if ok and g then
                wanted[win] = true
                draw(win, g)
            end
        end
    end
    for target in pairs(bars) do
        if not wanted[target] then
            close_bar(target)
        end
    end
end

local refresh_pending = false
local function schedule_refresh()
    if refresh_pending then
        return
    end
    refresh_pending = true
    vim.schedule(function()
        refresh_pending = false
        M.refresh()
    end)
end

-- Scroll the target so the thumb's top sits at bar row `thumb_top`.
local function scroll_to(target, thumb_top)
    local g = geometry(target)
    if not g then
        return
    end
    thumb_top = math.min(math.max(thumb_top, 0), g.travel)
    local topline = 1
    if g.travel > 0 then
        topline = 1 + math.floor(thumb_top / g.travel * (g.max_top - 1) + 0.5)
    end

    api.nvim_win_call(target, function()
        -- Keep the cursor on screen, or Vim would scroll back to it.
        local so = math.min(vim.wo.scrolloff, math.floor((g.height - 1) / 2))
        local view = vim.fn.winsaveview()
        local bottom = topline + g.height - 1
        local lnum = math.min(math.max(view.lnum, topline + so), math.max(bottom - so, topline))
        lnum = math.min(lnum, api.nvim_buf_line_count(0))
        vim.fn.winrestview({ topline = topline, lnum = lnum, col = view.col, curswant = view.curswant })
    end)
    M.refresh()
end

-- Row of the mouse within the target window's text area (0-based).
local function mouse_row(target, pos)
    local g = geometry(target)
    return g and (pos.screenrow - 1 - g.row) or 0, g
end

function M.press()
    local pos = vim.fn.getmousepos()
    local target = bar_targets[pos.winid]
    if not target or not api.nvim_win_is_valid(target) then
        return
    end
    local row, g = mouse_row(target, pos)
    if not g then
        return
    end
    if row >= g.thumb_top and row < g.thumb_top + g.thumb then
        -- Grabbed the thumb: keep the grab point under the mouse.
        drag = { target = target, offset = row - g.thumb_top }
    else
        -- Clicked the track: center the thumb there, then allow dragging on.
        local offset = math.floor(g.thumb / 2)
        drag = { target = target, offset = offset }
        scroll_to(target, row - offset)
    end
end

function M.move()
    if not drag or not api.nvim_win_is_valid(drag.target) then
        drag = nil
        return
    end
    local row = mouse_row(drag.target, vim.fn.getmousepos())
    scroll_to(drag.target, row - drag.offset)
end

function M.release()
    drag = nil
end

local function on_bar()
    return bar_targets[vim.fn.getmousepos().winid] ~= nil
end

function M.setup()
    set_highlights()

    local group = api.nvim_create_augroup("config_scrollbar", { clear = true })
    api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_highlights })
    api.nvim_create_autocmd({
        "WinScrolled",
        "WinResized",
        "VimResized",
        "WinEnter",
        "WinClosed",
        "BufWinEnter",
        "TabEnter",
        "TextChanged",
        "TextChangedI",
        "OptionSet",
    }, { group = group, callback = schedule_refresh })
    api.nvim_create_autocmd("TabLeave", {
        group = group,
        callback = function()
            -- Bars are editor-relative floats in the tab they were made in.
            for target in pairs(bars) do
                close_bar(target)
            end
        end,
    })

    -- Intercept mouse events that land on a bar; pass all others through.
    local modes = { "n", "x", "s", "i" }
    local opts = { expr = true, silent = true }
    local function map(lhs, handler, is_ours)
        vim.keymap.set(modes, lhs, function()
            if is_ours() then
                return "<Cmd>lua require('config.scrollbar')." .. handler .. "()<CR>"
            end
            return lhs
        end, vim.tbl_extend("force", opts, { desc = "Scrollbar-aware " .. lhs }))
    end
    local function dragging()
        return drag ~= nil
    end
    -- Rapid repeat clicks arrive as <2-…>/<3-…>/<4-…> variants, drags included.
    for _, prefix in ipairs({ "", "2-", "3-", "4-" }) do
        map("<" .. prefix .. "LeftMouse>", "press", on_bar)
        map("<" .. prefix .. "LeftDrag>", "move", dragging)
        map("<" .. prefix .. "LeftRelease>", "release", dragging)
    end

    schedule_refresh()
end

return M
