local loaded = false

local function ensure_auto_session()
    if loaded then return end
    loaded = true
    vim.cmd.packadd("auto-session")
    local ok, auto_session = pcall(require, "auto-session")
    if ok then
        auto_session.setup({
            auto_restore = false,
        })
    end
end

vim.api.nvim_create_autocmd("VimEnter", {
    group = vim.api.nvim_create_augroup("kifanga-auto-session", { clear = true }),
    once = true,
    callback = function()
        vim.schedule(ensure_auto_session)
    end,
})

vim.keymap.set("n", "<leader>r", function()
    ensure_auto_session()
    vim.cmd("SessionRestore")
end, { desc = "Restore session for cwd" })

vim.keymap.set("n", "<leader>s", function()
    ensure_auto_session()
    vim.cmd("SessionSave")
end, { desc = "Save session for auto session root dir" })

