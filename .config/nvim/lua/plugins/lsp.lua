-- Prepend Mason bin dir to PATH so LSP binaries resolve immediately before Mason loads
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if not (vim.env.PATH or ""):find(mason_bin, 1, true) then
    vim.env.PATH = mason_bin .. ":" .. (vim.env.PATH or "")
end

-- Core stack: Neovim config (Lua), Go, and Next.js + Biome (native Go TypeScript 7 LSP)
local servers = {
    "lua_ls",
    "stylua",
    "gopls",
    "tsc",
    "biome",
}

-- Centralized LSP attach
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("kifanga-lsp-attach", { clear = true }),
    callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if not client then return end

        -- Don't attach LSP to huge files (>1MB)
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

-- Native auto-format on save (stylua for Lua, gopls organizeImports+format for Go, biome for JS/TS/JSON/CSS)
vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup("kifanga-lsp-format", { clear = true }),
    callback = function(args)
        local clients = vim.lsp.get_clients({ bufnr = args.buf })
        if #clients == 0 then return end

        local has_stylua, has_biome, has_formatter = false, false, false
        for _, client in ipairs(clients) do
            if client.name == "stylua" then has_stylua = true end
            if client.name == "biome" then has_biome = true end
            if client:supports_method(vim.lsp.protocol.Methods.textDocument_formatting) then
                has_formatter = true
            end
            if client.name == "gopls" and client:supports_method(vim.lsp.protocol.Methods.textDocument_codeAction) then
                local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
                params.context = { only = { "source.organizeImports" }, diagnostics = {} }
                local resp = client:request_sync(vim.lsp.protocol.Methods.textDocument_codeAction, params, 500, args.buf)
                for _, action in ipairs((resp and resp.result) or {}) do
                    if action.edit then
                        vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
                    end
                end
            end
        end

        if not has_formatter then return end

        vim.lsp.buf.format({
            bufnr = args.buf,
            async = false,
            timeout_ms = 500,
            filter = function(client)
                if has_stylua then return client.name == "stylua" end
                if has_biome then return client.name == "biome" end
                return true
            end,
        })
    end,
})

-- Enable native LSP configs when the first buffer opens (0ms on empty startup)
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile", "FileType" }, {
    group = vim.api.nvim_create_augroup("kifanga-lsp-enable", { clear = true }),
    once = true,
    callback = function(ev)
        vim.cmd.packadd("nvim-lspconfig")
        vim.cmd.packadd("blink.cmp")

        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    completion = { callSnippet = "Replace" },
                    diagnostics = { disable = { "missing-fields" } },
                },
            },
        })

        vim.lsp.enable(servers)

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

        -- If triggered on a scratch buffer via :set ft=..., dispatch FileType once so LSP attaches
        if ev.event == "FileType" and vim.bo[ev.buf].filetype ~= "" then
            vim.api.nvim_exec_autocmds("FileType", { buffer = ev.buf })
        end
    end,
})

-- Load real Mason cleanly after frame 1 (0ms before UI renders, full native :Mason completion)
vim.api.nvim_create_autocmd("VimEnter", {
    group = vim.api.nvim_create_augroup("kifanga-mason", { clear = true }),
    once = true,
    callback = function()
        vim.schedule(function()
            vim.cmd.packadd("mason.nvim")
            require("mason").setup({})
        end)
    end,
})



