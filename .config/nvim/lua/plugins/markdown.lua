local md_loaded = false

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("kifanga-markdown-setup", { clear = true }),
    pattern = "markdown",
    callback = function(args)
        if not md_loaded then
            md_loaded = true
            vim.g.vim_markdown_folding_disabled = 1
            vim.g.vim_markdown_conceal = 0
            vim.g.vim_markdown_strikethrough = 1
            vim.g.mkdp_filetypes = { "markdown" }
            vim.cmd.packadd("vim-markdown")
            vim.cmd.packadd("vim-pencil")
            vim.cmd.packadd("markdown-preview.nvim")
        end

        vim.keymap.set("n", "<leader>vp", "<Cmd>MarkdownPreviewToggle<CR>", {
            desc = "Toggle Markdown Preview",
            buffer = args.buf,
        })
        vim.cmd("PencilSoft")
    end,
})
