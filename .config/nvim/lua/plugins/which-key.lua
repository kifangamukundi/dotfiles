vim.opt.timeout = true

vim.api.nvim_create_autocmd("VimEnter", {
    group = vim.api.nvim_create_augroup("kifanga-which-key", { clear = true }),
    once = true,
    callback = function()
        vim.defer_fn(function()
            vim.cmd.packadd("which-key.nvim")
            require("which-key").setup({
                preset = "helix",
                icons = { mappings = false },
            })
        end, 150)
    end,
})

