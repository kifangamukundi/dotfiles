local harpoon_inst = nil

local function get_harpoon()
    if harpoon_inst then return harpoon_inst end
    vim.cmd.packadd("plenary.nvim")
    vim.cmd.packadd("harpoon")
    harpoon_inst = require("harpoon")
    harpoon_inst:setup({
        settings = {
            save_on_toggle = true,
            sync_on_ui_close = true,
        },
    })
    return harpoon_inst
end

local toggle_opts = {
    border = "rounded",
    title_pos = "center",
    ui_width_ratio = 0.60,
}

vim.keymap.set("n", "<leader>a", function()
    get_harpoon():list():add()
end, { desc = "Harpoon: Add file" })

vim.keymap.set("n", "<C-e>", function()
    local harpoon = get_harpoon()
    harpoon.ui:toggle_quick_menu(harpoon:list(), toggle_opts)
end, { desc = "Harpoon: Open menu Control" })

for i = 1, 4 do
    vim.keymap.set("n", "<leader>" .. i, function()
        get_harpoon():list():select(i)
    end, { desc = "Harpoon: Select file " .. i })
end

