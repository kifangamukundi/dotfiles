-- Non-bundled parsers (c, diff, lua, markdown, markdown_inline, query, vim, vimdoc ship with Neovim)
local ensure_installed = {
    "bash",
    "css",
    "gitignore",
    "go",
    "html",
    "javascript",
    "json",
    "svelte",
    "tsx",
    "typescript",
    "yaml",
}

local function install_missing_parsers()
    local parser_dir = vim.fn.stdpath("data") .. "/site/parser"
    local missing = {}
    for _, lang in ipairs(ensure_installed) do
        if not vim.uv.fs_stat(parser_dir .. "/" .. lang .. ".so") then
            missing[#missing + 1] = lang
        end
    end
    if #missing > 0 then
        local ok_ts, ts = pcall(require, "nvim-treesitter")
        if ok_ts and type(ts.install) == "function" then
            ts.install(missing)
        end
    end
end

-- Only load nvim-treesitter.install on startup when a parser is actually missing on disk
install_missing_parsers()
vim.api.nvim_create_user_command("TSInstallMissing", install_missing_parsers, {
    desc = "Install missing configured treesitter parsers",
})

-- Enable native treesitter highlighting and nvim-treesitter indentation when a parser exists
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("kifanga-treesitter-start", { clear = true }),
    callback = function(args)
        local ft = vim.bo[args.buf].filetype
        if ft == "" then return end

        local lang = vim.treesitter.language.get_lang(ft) or ft
        if not vim.treesitter.language.add(lang) then return end

        pcall(vim.treesitter.start, args.buf, lang)
        if vim.treesitter.query.get(lang, "indents") then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})

-- Keep <C-n>/<C-p> visual incremental selection wired to native vim.treesitter.select()
-- Native an/in/]n/[n/]N/[N, al/il, and dgc remain available as well
vim.keymap.set("x", "<C-n>", function()
    vim.treesitter.select("parent", vim.v.count1)
end, { desc = "Treesitter: expand selection to parent node" })

vim.keymap.set("x", "<C-p>", function()
    vim.treesitter.select("child", vim.v.count1)
end, { desc = "Treesitter: shrink selection to child node" })

-- Lazy-load sticky context header right after first buffer renders
vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
    group = vim.api.nvim_create_augroup("kifanga-ts-context", { clear = true }),
    once = true,
    callback = function()
        vim.schedule(function()
            vim.cmd.packadd("nvim-treesitter-context")
            require("treesitter-context").setup({
                enable = true,
                max_lines = 1,
                min_window_height = 0,
                line_numbers = true,
                multiline_threshold = 20,
                trim_scope = "outer",
                mode = "cursor",
                separator = nil,
                zindex = 20,
            })
        end)
    end,
})
