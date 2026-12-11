vim.pack.add({
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", name = "nvim-treesitter" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter-context", name = "nvim-treesitter-context" },
})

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

local ok_ts, ts = pcall(require, "nvim-treesitter")
if ok_ts and type(ts.install) == "function" then
    ts.install(ensure_installed)
end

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
