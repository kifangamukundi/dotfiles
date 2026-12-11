vim.pack.add({
    { src = "https://github.com/mason-org/mason.nvim", name = "mason.nvim" },
    { src = "https://github.com/mason-org/mason-lspconfig.nvim", name = "mason-lspconfig.nvim" },
    { src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim", name = "mason-tool-installer.nvim" },
    { src = "https://github.com/neovim/nvim-lspconfig", name = "nvim-lspconfig" },
})

-- Centralized LSP Attach logic
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("kifanga-lsp-attach", { clear = true }),
    callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if not client then return end

        -- Safety check: don't attach LSP to huge files (>1MB) to prevent hanging
        local file_name = vim.api.nvim_buf_get_name(event.buf)
        local stats = file_name ~= "" and vim.uv.fs_stat(file_name) or nil
        if stats and stats.size > 1048576 then
            vim.notify("File too large, disabling LSP for " .. file_name, vim.log.levels.WARN)
            vim.lsp.buf_detach_client(event.buf, client.id)
            return
        end

        local function supports(method) return client:supports_method(method) end

        -- Custom keymaps (Neovim already provides grn, gri, grt, gra, grr, K, and i_<C-s>)
        vim.keymap.set("n", "grD", vim.lsp.buf.declaration, { buffer = event.buf, desc = "LSP: Go to Declaration" })
        vim.keymap.set({ "n", "v" }, "gd", vim.lsp.buf.definition, { buffer = event.buf, desc = "LSP: Go to Definition" })
        vim.keymap.set("n", "<C-s>", vim.lsp.buf.signature_help, { buffer = event.buf, desc = "LSP: Signature Help" })

        if supports(vim.lsp.protocol.Methods.textDocument_documentHighlight) then
            local highlight_augroup = vim.api.nvim_create_augroup("kifanga-lsp-highlight-" .. event.buf, { clear = true })
            vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
                buffer = event.buf,
                group = highlight_augroup,
                callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
                buffer = event.buf,
                group = highlight_augroup,
                callback = vim.lsp.buf.clear_references,
            })
            vim.api.nvim_create_autocmd("LspDetach", {
                group = vim.api.nvim_create_augroup("kifanga-lsp-detach-" .. event.buf, { clear = true }),
                callback = function(event2)
                    if event2.buf == event.buf then
                        vim.lsp.buf.clear_references()
                        vim.api.nvim_clear_autocmds({ group = highlight_augroup, buffer = event.buf })
                    end
                end,
            })
        end

        if supports(vim.lsp.protocol.Methods.textDocument_inlayHint) then
            vim.keymap.set("n", "<leader>vH", function()
                vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
            end, { buffer = event.buf, desc = "LSP: toggle Inlay hints" })
        end
    end,
})

-- Centralized Auto-format on Save
vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup("kifanga-lsp-format", { clear = true }),
    callback = function(args)
        -- Prefer null-ls for formatting if it's available for the current buffer
        local clients = vim.lsp.get_clients({ bufnr = args.buf })
        local has_null_ls = false
        for _, client in ipairs(clients) do
            if client.name == "null-ls" then
                has_null_ls = true
                break
            end
        end

        vim.lsp.buf.format({
            bufnr = args.buf,
            async = false,
            filter = function(client)
                if has_null_ls then
                    return client.name == "null-ls"
                end
                return client.name ~= "ts_ls" -- Always skip ts_ls formatting as it can be slow and redundant
            end,
        })
    end,
})

-- Native vim.lsp.config overrides (merged with nvim-lspconfig defaults + blink.cmp capabilities)
vim.lsp.config("ts_ls", {
    settings = {
        typescript = {
            tsserver = {
                maxTsServerMemory = 4096,
            },
        },
    },
})

vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            completion = { callSnippet = "Replace" },
            diagnostics = { disable = { "missing-fields" } },
        },
    },
})

local ensure_installed = {
    "gopls",
    "rust_analyzer",
    "clangd",
    "pyright",
    "biome",
    "ts_ls",
    "lua_ls",
    "html",
    "cssls",
    "tailwindcss",
    "svelte",
    "marksman",
    "jsonls",
    "bashls",
}

require("mason").setup({})
require("mason-lspconfig").setup({
    ensure_installed = ensure_installed,
    automatic_enable = true,
})

vim.defer_fn(function()
    require("mason-tool-installer").setup({
        ensure_installed = { "biome", "stylua", "goimports" },
    })
end, 100)

-- DIAGNOSTICS CONFIG (Lightweight)
vim.diagnostic.config({
    severity_sort = true,
    float = { border = "rounded", source = "if_many" },
    underline = { severity = { min = vim.diagnostic.severity.WARN } },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "E ", [vim.diagnostic.severity.WARN] = "W ",
            [vim.diagnostic.severity.INFO] = "I ", [vim.diagnostic.severity.HINT] = "H ",
        },
    },
    virtual_text = { source = "if_many", spacing = 4, prefix = "●" },
})



