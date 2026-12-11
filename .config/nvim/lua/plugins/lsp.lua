-- Prepend Mason bin dir directly to PATH so LSP binaries work without loading Mason at startup
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if not (vim.env.PATH or ""):find(mason_bin, 1, true) then
    vim.env.PATH = mason_bin .. ":" .. (vim.env.PATH or "")
end

local servers = {
    "bashls",
    "biome",
    "clangd",
    "cssls",
    "gopls",
    "html",
    "jsonls",
    "lua_ls",
    "marksman",
    "pyright",
    "rust_analyzer",
    "stylua",
    "svelte",
    "tailwindcss",
    "ts_ls",
}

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

-- Native Auto-format on Save (with gopls organizeImports, dedicated formatter preference, and 500ms cap)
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
                return client.name ~= "ts_ls"
            end,
        })
    end,
})

-- Lazy native LSP setup: loads lspconfig defs + blink capabilities only when a buffer is opened
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile", "FileType" }, {
    group = vim.api.nvim_create_augroup("kifanga-lsp-enable", { clear = true }),
    once = true,
    callback = function()
        vim.cmd.packadd("nvim-lspconfig")
        vim.cmd.packadd("blink.cmp")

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

        vim.lsp.config("tailwindcss", {
            filetypes = {
                "html",
                "css",
                "scss",
                "javascript",
                "javascriptreact",
                "typescript",
                "typescriptreact",
                "svelte",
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
    end,
})

-- Lazy Mason loader: 0ms at startup; only loaded when explicitly managing packages
local mason_loaded = false
local mason_stubs = { "Mason", "MasonUpdate", "MasonLog", "LspInstall", "MasonSync" }

local function load_mason(sync_tools)
    if not mason_loaded then
        mason_loaded = true
        for _, cmd in ipairs(mason_stubs) do
            pcall(vim.api.nvim_del_user_command, cmd)
        end
        vim.cmd.packadd("mason.nvim")
        vim.cmd.packadd("mason-lspconfig.nvim")
        vim.cmd.packadd("mason-tool-installer.nvim")
        require("mason").setup({})
        require("mason-lspconfig").setup({
            ensure_installed = servers,
            automatic_enable = false,
        })
    end
    if sync_tools then
        require("mason-tool-installer").setup({
            ensure_installed = { "biome", "stylua" },
        })
        vim.cmd("MasonToolsInstall")
    end
end

for _, cmd in ipairs(mason_stubs) do
    vim.api.nvim_create_user_command(cmd, function(opts)
        if cmd == "MasonSync" then
            load_mason(true)
            return
        end
        load_mason(false)
        vim.cmd(cmd .. (opts.args ~= "" and (" " .. opts.args) or ""))
    end, { nargs = "*", desc = "Lazy-load Mason and run :" .. cmd })
end



