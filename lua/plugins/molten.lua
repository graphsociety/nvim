return {
    "benlubas/molten-nvim",
    version = "^1.0.0",
    lazy = false,
    build = ":UpdateRemotePlugins",
    dependencies = {
        "3rd/image.nvim",
    },
    init = function()
        -- External image viewer for Herdr / X11
        vim.g.molten_image_provider = "image.nvim"
        vim.g.molten_auto_image_popup = false

        -- Inline results
        vim.g.molten_virt_text_output = true
        vim.g.molten_virt_lines_off_by_1 = true
        vim.g.molten_wrap_output = true

        -- Output window
        vim.g.molten_auto_open_output = false
        vim.g.molten_output_win_max_height = 20
        vim.g.molten_output_win_border = "rounded"
        vim.g.molten_output_win_cover_gutter = false

        -- Execution
        vim.g.molten_output_show_exec_time = true
    end,

    keys = {
        {
            "<leader>jj",
            function()
                local row = vim.api.nvim_win_get_cursor(0)[1]
                local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)

                local first = 1
                local last = #lines

                local function is_marker(line)
                    return line:match("^%s*#%s*%%%%") ~= nil
                end

                -- Find the beginning of the current cell
                for i = row, 1, -1 do
                    if is_marker(lines[i]) then
                        first = i + 1
                        break
                    end
                end

                -- Find the end of the current cell
                for i = row + 1, #lines do
                    if is_marker(lines[i]) then
                        last = i - 1
                        break
                    end
                end

                -- Trim leading blank lines
                while first <= last and lines[first]:match("^%s*$") do
                    first = first + 1
                end

                -- Trim trailing blank lines
                while last >= first and lines[last]:match("^%s*$") do
                    last = last - 1
                end

                if first > last then
                    vim.notify("Empty cell", vim.log.levels.WARN)
                    return
                end

                vim.fn.MoltenEvaluateRange(first, last)
            end,
            ft = "python",
            desc = "Evaluate Python Cell",
        },
        {
            "<leader>ji",
            "<cmd>MoltenInit<cr>",
            desc = "Initialize Jupyter Kernel",
        },
        {
            "<leader>jl",
            "<cmd>MoltenEvaluateLine<cr>",
            desc = "Evaluate Line",
        },
        {
            "<leader>je",
            "<cmd>MoltenEvaluateOperator<cr>",
            desc = "Evaluate Motion",
        },
        {
            "<leader>jr",
            ":<C-u>MoltenEvaluateVisual<cr>gv",
            mode = "v",
            silent = true,
            desc = "Evaluate Selection",
        },
        {
            "<leader>jr",
            "<cmd>MoltenReevaluateCell<cr>",
            desc = "Reevaluate Cell",
        },
        {
            "<leader>jd",
            "<cmd>MoltenDelete<cr>",
            desc = "Delete Cell",
        },
        {
            "<leader>jo",
            "<cmd>MoltenShowOutput<cr>",
            desc = "Show Output",
        },
        {
            "<leader>jh",
            "<cmd>MoltenHideOutput<cr>",
            desc = "Hide Output",
        },
        {
            "<leader>jp",
            "<cmd>MoltenImagePopup<cr>",
            desc = "Open Plot",
        },
        {
            "<leader>jc",
            "<cmd>MoltenInterrupt<cr>",
            desc = "Interrupt Kernel",
        },
        {
            "<leader>jR",
            "<cmd>MoltenRestart<cr>",
            desc = "Restart Kernel",
        },
        {
            "<leader>js",
            "<cmd>MoltenInfo<cr>",
            desc = "Kernel Status",
        },
        {
            "]j",
            "<cmd>MoltenNext<cr>",
            desc = "Next Cell",
        },
        {
            "[j",
            "<cmd>MoltenPrev<cr>",
            desc = "Previous Cell",
        },
    },
}
