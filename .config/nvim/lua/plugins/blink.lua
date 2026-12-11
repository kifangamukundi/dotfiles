vim.api.nvim_create_autocmd({ "InsertEnter", "CmdlineEnter" }, {
    group = vim.api.nvim_create_augroup("kifanga-blink-setup", { clear = true }),
    once = true,
    callback = function()
        vim.cmd.packadd("blink.cmp")
        vim.cmd.packadd("friendly-snippets")
        vim.cmd.packadd("lazydev.nvim")

        local ok, blink = pcall(require, "blink.cmp")
        if not ok then return end

        blink.setup({
            keymap = {
                preset = "none",
                ["<C-y>"] = { "select_and_accept" },
                ["<C-k>"] = { "select_prev" },
                ["<C-j>"] = { "select_next" },
                ["<C-c>"] = { "cancel" },
            },
            appearance = { nerd_font_variant = "mono" },
            completion = {
                accept = { auto_brackets = { enabled = true } },
                documentation = { auto_show = true },
            },
            sources = {
                default = { "lsp", "path", "snippets", "buffer" },
                per_filetype = {
                    lua = { inherit_defaults = true, "lazydev" },
                },
                providers = {
                    lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
                },
            },
            fuzzy = { implementation = "prefer_rust_with_warning" },
            signature = { enabled = true },
            cmdline = {
                keymap = { preset = "inherit", ["<C-y>"] = { "select_accept_and_enter" } },
                completion = { menu = { auto_show = true } },
            },
        })
    end,
})


