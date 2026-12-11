local marks_inst = nil

local function ensure_marks()
    if marks_inst then return marks_inst end
    vim.cmd.packadd("marks.nvim")
    marks_inst = require("marks")
    marks_inst.setup({
        default_mappings = false,
        signs = true,
    })
    return marks_inst
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
    group = vim.api.nvim_create_augroup("kifanga-marks-setup", { clear = true }),
    once = true,
    callback = function()
        vim.schedule(ensure_marks)
    end,
})

vim.keymap.set("n", "<leader>m", function() ensure_marks().toggle() end, { desc = "Marks: Toggle on current line" })
vim.keymap.set("n", "<leader>vx", function() ensure_marks().delete_buf() end, { desc = "Marks: Delete all marks in buffer" })
vim.keymap.set("n", "<leader>vX", "<cmd>delmarks A-Z<CR>", { desc = "Marks: Delete all global marks" })

