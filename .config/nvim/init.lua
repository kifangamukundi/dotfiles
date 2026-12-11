if vim.loader then
    vim.loader.enable()
end

-- 1. Core essentials
require("core.options")
require("core.keymaps")
require("core.autocmd")

-- 2. Package lifecycle hooks (must be registered before vim.pack.add)
vim.api.nvim_create_autocmd("PackChanged", {
    group = vim.api.nvim_create_augroup("kifanga-pack-hooks", { clear = true }),
    callback = function(ev)
        local name, kind = ev.data.spec.name, ev.data.kind
        if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
            vim.cmd.packadd("nvim-treesitter")
            vim.cmd("TSUpdate")
        elseif name == "markdown-preview.nvim" and (kind == "install" or kind == "update") then
            vim.cmd.packadd("markdown-preview.nvim")
            vim.fn["mkdp#util#install"]()
        end
    end,
})

-- 3. Single batched vim.pack registration: only frame-1 essentials load eagerly;
-- all other plugins stay registered/updatable and packadd on demand.
vim.pack.add({
    { src = "https://github.com/rose-pine/neovim", name = "rose-pine", data = { eager = true } },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", name = "nvim-treesitter", data = { eager = true } },

    { src = "https://github.com/nvim-treesitter/nvim-treesitter-context", name = "nvim-treesitter-context" },
    { src = "https://github.com/neovim/nvim-lspconfig", name = "nvim-lspconfig" },
    { src = "https://github.com/mason-org/mason.nvim", name = "mason.nvim" },
    { src = "https://github.com/mason-org/mason-lspconfig.nvim", name = "mason-lspconfig.nvim" },
    { src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim", name = "mason-tool-installer.nvim" },
    { src = "https://github.com/folke/lazydev.nvim", name = "lazydev.nvim" },
    { src = "https://github.com/saghen/blink.cmp", name = "blink.cmp", version = vim.version.range("1.*") },
    { src = "https://github.com/rafamadriz/friendly-snippets", name = "friendly-snippets" },
    { src = "https://github.com/ibhagwan/fzf-lua", name = "fzf-lua" },
    { src = "https://github.com/stevearc/oil.nvim", name = "oil.nvim" },
    { src = "https://github.com/nvim-lua/plenary.nvim", name = "plenary.nvim" },
    { src = "https://github.com/ThePrimeagen/harpoon", name = "harpoon", version = "harpoon2" },
    { src = "https://github.com/tpope/vim-fugitive", name = "vim-fugitive" },
    { src = "https://github.com/lewis6991/gitsigns.nvim", name = "gitsigns.nvim" },
    { src = "https://github.com/JoosepAlviste/nvim-ts-context-commentstring", name = "nvim-ts-context-commentstring" },
    { src = "https://github.com/rmagatti/auto-session", name = "auto-session" },
    { src = "https://github.com/chentoast/marks.nvim", name = "marks.nvim" },
    { src = "https://github.com/plasticboy/vim-markdown", name = "vim-markdown" },
    { src = "https://github.com/iamcco/markdown-preview.nvim", name = "markdown-preview.nvim" },
    { src = "https://github.com/preservim/vim-pencil", name = "vim-pencil" },
    { src = "https://github.com/folke/which-key.nvim", name = "which-key.nvim" },
}, {
    load = function(plug)
        if plug.spec.data and plug.spec.data.eager then
            vim.cmd.packadd({ vim.fn.escape(plug.spec.name, " "), bang = true })
        end
    end,
})

-- 4. Plugin modules (only colorscheme runs eagerly; the rest wire lightweight hooks/keymaps)
require("plugins.colorscheme")
require("plugins.treesitter")
require("plugins.dev")
require("plugins.blink")
require("plugins.lsp")
require("plugins.undo-tree")
require("plugins.fzf")
require("plugins.oil")
require("plugins.harpoon")
require("plugins.fugitive")
require("plugins.gitsigns")
require("plugins.comment")
require("plugins.auto-session")
require("plugins.mark")
require("plugins.markdown")
require("plugins.which-key")
