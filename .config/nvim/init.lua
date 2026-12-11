if vim.loader then
    vim.loader.enable()
end

-- 1. Core essentials
require('core.options')
require('core.keymaps')
require('core.autocmd')

-- 2. Package lifecycle hooks (must be registered before the first vim.pack.add)
vim.api.nvim_create_autocmd('PackChanged', {
    group = vim.api.nvim_create_augroup('kifanga-pack-hooks', { clear = true }),
    callback = function(ev)
        local name, kind = ev.data.spec.name, ev.data.kind
        if name == 'nvim-treesitter' and (kind == 'install' or kind == 'update') then
            if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
            vim.cmd('TSUpdate')
        elseif name == 'markdown-preview.nvim' and (kind == 'install' or kind == 'update') then
            if not ev.data.active then vim.cmd.packadd('markdown-preview.nvim') end
            vim.fn['mkdp#util#install']()
        end
    end,
})

-- 3. Plugins (ordered so shared deps, lazydev, and blink capabilities register before LSP)
require('plugins.colorscheme')
require('plugins.init')
require('plugins.treesitter')
require('plugins.dev')
require('plugins.blink')
require('plugins.lsp')
require('plugins.format-lint')
require('plugins.undo-tree')
require('plugins.fzf')
require('plugins.oil')
require('plugins.harpoon')
require('plugins.fugitive')
require('plugins.gitsigns')
require('plugins.comment')
require('plugins.auto-session')
require('plugins.mark')
require('plugins.markdown')
require('plugins.which-key')
