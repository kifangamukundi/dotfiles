vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("kifanga-lazydev-setup", { clear = true }),
    pattern = "lua",
    once = true,
    callback = function()
        vim.cmd.packadd("lazydev.nvim")
        require("lazydev").setup({
            library = {
                { path = "${3rd}/luv/library", words = { "vim%.uv" } },
            },
        })
    end,
})
