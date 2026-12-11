local fugitive_loaded = false
local fugitive_stubs = { "Git", "G", "Gvdiffsplit", "Gdiffsplit", "Gread", "Gwrite", "GBrowse" }

local function ensure_fugitive()
    if fugitive_loaded then return end
    fugitive_loaded = true
    for _, cmd in ipairs(fugitive_stubs) do
        pcall(vim.api.nvim_del_user_command, cmd)
    end
    vim.cmd.packadd("vim-fugitive")
end

for _, cmd in ipairs(fugitive_stubs) do
    vim.api.nvim_create_user_command(cmd, function(opts)
        ensure_fugitive()
        local bang = opts.bang and "!" or ""
        local range = opts.range > 0 and (opts.line1 .. "," .. opts.line2) or ""
        vim.cmd(range .. cmd .. bang .. (opts.args ~= "" and (" " .. opts.args) or ""))
    end, { nargs = "*", bang = true, range = true, desc = "Lazy-load vim-fugitive" })
end

vim.keymap.set("n", "<leader>g", function()
    ensure_fugitive()
    vim.cmd("0Git")
end, { desc = "Git status" })

vim.keymap.set("n", "<leader>vd", function()
    ensure_fugitive()
    local rev = vim.fn.input("Diff against revision (e.g., HEAD~1 or !~1): ")
    if rev ~= "" then
        vim.cmd("Gvdiffsplit " .. rev)
    end
end, { desc = "Git diff against revision" })

vim.keymap.set("n", "<leader>vl", function()
    ensure_fugitive()
    vim.cmd("0Git log --oneline --graph --decorate --parents")
end, { desc = "Git log" })

vim.keymap.set("n", "<leader>vo", "<cmd>diffget //2<CR>", { desc = "Keep ours OR (2X on fugitive)" })
vim.keymap.set("n", "<leader>vt", "<cmd>diffget //3<CR>", { desc = "Keep Theirs OR (3X on fugitive)" })

local fugitive_augroup = vim.api.nvim_create_augroup("Fugitive", { clear = true })
vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
    group = fugitive_augroup,
    pattern = "fugitive://*",
    callback = function()
        ensure_fugitive()
        vim.opt_local.bufhidden = "delete"
        vim.keymap.set("n", "<leader>p", ":Git push<CR>", { buffer = true, desc = "Git push" })
        vim.keymap.set("n", "<leader>u", function()
            local branch = vim.fn.systemlist("git rev-parse --abbrev-ref HEAD")[1]
            if branch == "main" then
                vim.cmd(":Git pull --ff-only")
            else
                vim.cmd(":Git pull --rebase origin main")
            end
        end, { buffer = true, desc = "Smart Git pull" })
    end,
})
