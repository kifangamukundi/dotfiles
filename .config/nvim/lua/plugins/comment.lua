vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
    group = vim.api.nvim_create_augroup("kifanga-comment-hook", { clear = true }),
    once = true,
    callback = function()
        local loaded = false
        local get_option = vim.filetype.get_option

        ---@diagnostic disable-next-line: duplicate-set-field
        vim.filetype.get_option = function(filetype, option)
            if option == "commentstring" then
                if not loaded then
                    loaded = true
                    vim.cmd.packadd("nvim-ts-context-commentstring")
                    require("ts_context_commentstring").setup({ enable_autocmd = false })
                end
                return require("ts_context_commentstring.internal").calculate_commentstring()
                    or get_option(filetype, option)
            end
            return get_option(filetype, option)
        end
    end,
})
