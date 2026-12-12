-- Use system clipboard
vim.opt.clipboard = "unnamedplus"

-- Line numbers
vim.opt.number = true
vim.opt.relativenumber = false
vim.opt.numberwidth = 3

-- Minimize horizontal gutter space
vim.opt.signcolumn = "number"
vim.opt.foldcolumn = "0"

-- Scrolling
vim.opt.sidescrolloff = 0
vim.opt.scrolloff = 4

-- Indentation
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.smartindent = true
vim.opt.autoindent = true
vim.opt.shiftround = true

vim.api.nvim_create_autocmd("FileType", {
    pattern = {
        "yaml", "json", "jsonc",
        "html", "css", "scss",
        "javascript", "typescript",
        "javascriptreact", "typescriptreact",
    },
    callback = function()
        vim.opt_local.tabstop = 2
        vim.opt_local.softtabstop = 2
        vim.opt_local.shiftwidth = 2
    end,
})

-- Languages that conventionally use literal tabs
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "go", "make" },
    callback = function()
        vim.opt_local.expandtab = false
        vim.opt_local.tabstop = 4
        vim.opt_local.shiftwidth = 4
        vim.opt_local.softtabstop = 0
    end,
})

-- Insert mode
vim.keymap.set("i", "<S-Tab>", "<C-d>")

-- Visual mode: preserve selection while indenting
vim.keymap.set("v", "<Tab>", ">gv")
vim.keymap.set("v", "<S-Tab>", "<gv")

-- 
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Enable true-color support
vim.opt.termguicolors = true

-- Automatically reload agent-modified files
vim.opt.autoread = true
vim.api.nvim_create_autocmd({
    "FocusGained",
    "BufEnter",
    "CursorHold",
    "CursorHoldI",
}, {
    callback = function()
        if vim.fn.getcmdwintype() == ""
            and vim.fn.mode() ~= "c" then
            vim.cmd("checktime")
        end
    end,
})
vim.opt.updatetime = 500

-- For the interactive scientific computing environment backed by Jupyter kernels
-- ~/.local/share/nvim/venv/bin/pip install cairosvg pnglatex plotly kaleido jupytext ipython jupyterlab nbconvert
local venv = vim.fn.expand("~/.local/share/nvim/venv")

vim.g.python3_host_prog = venv .. "/bin/python"
vim.env.PATH = venv .. "/bin:" .. vim.env.PATH

-- VSCodium-style keybindings
require("config.keymaps")

-- Clickable / draggable scrollbar on the right edge of file windows
require("config.scrollbar").setup()

-- https://lazy.folke.io/
require("config.lazy")

