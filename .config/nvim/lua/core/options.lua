local opt = vim.opt

-- Indentation
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true

-- Files & undo
opt.wrap = false
opt.swapfile = false
opt.writebackup = false
opt.undodir = vim.fn.stdpath("cache") .. "/undo"
opt.undofile = true

-- Search
opt.ignorecase = true
opt.smartcase = true

-- UI & cursor
opt.cursorline = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.clipboard = ""
opt.termguicolors = true
opt.background = "dark"
opt.signcolumn = "yes"
opt.winborder = "rounded"
opt.relativenumber = true
opt.number = true
opt.visualbell = true
opt.guicursor = {
    "n:block-CursorNormal",
    "i:block-CursorInsert",
    "v:block-CursorVisual",
    "c:block-CursorCommand",
    "r:block-CursorReplace",
    "o:block-CursorOperator",
}

-- Editing & windows
opt.updatetime = 250
opt.timeoutlen = 500
opt.ttimeoutlen = 100
opt.mouse = ""
opt.wildmode = "longest:full,full"
opt.virtualedit = "block"
opt.splitbelow = true
opt.splitright = true
opt.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"

-- Disable default file explorers (oil.nvim handles directory buffers)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_nvim_dir_plugin = 1

-- Disable unused builtin runtime plugins and remote providers
vim.g.loaded_gzip = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_tutor_mode_plugin = 1
vim.g.loaded_2html_plugin = 1
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_node_provider = 0

-- Enable Neovim's native ui2 (non-blocking messages, cmdline highlighting, buffer pager)
require("vim._core.ui2").enable({})

