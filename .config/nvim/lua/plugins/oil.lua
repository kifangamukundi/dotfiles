local oil_loaded = false

local function ensure_oil()
    if oil_loaded then return require("oil") end
    oil_loaded = true
    vim.cmd.packadd("oil.nvim")
    local oil = require("oil")
    oil.setup({
        use_default_keymaps = false,
        default_file_explorer = true,
        columns = {},
        keymaps = {
            ["<CR>"] = "actions.select",
            ["."] = "actions.toggle_hidden",
            ["-"] = "actions.parent",
            ["q"] = "actions.close",
            ["<Esc>"] = "actions.close",
        },
        view_options = { show_hidden = true },
    })
    return oil
end

-- Workaround for Neovim 0.12/0.13+ filetype matching overriding oil buffers to 'directory'
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("kifanga-oil-ft", { clear = true }),
    pattern = "directory",
    callback = function()
        if vim.api.nvim_buf_get_name(0):match("^oil://") then
            vim.bo.filetype = "oil"
        end
    end,
})

-- Load eagerly only if launched with a directory argument (e.g. `nvim .`)
local argv = vim.fn.argv()
for _, arg in ipairs(argv) do
    if vim.fn.isdirectory(arg) == 1 then
        ensure_oil()
        break
    end
end

-- Also intercept directory buffers opened later in the session
vim.api.nvim_create_autocmd("BufEnter", {
    group = vim.api.nvim_create_augroup("kifanga-oil-dir", { clear = true }),
    callback = function(args)
        if oil_loaded then return true end
        local name = vim.api.nvim_buf_get_name(args.buf)
        if name ~= "" and (name:match("^oil://") or vim.fn.isdirectory(name) == 1) then
            local oil = ensure_oil()
            if vim.fn.isdirectory(name) == 1 then
                vim.schedule(function() oil.open(name) end)
            end
            return true
        end
    end,
})

-- KEYMAPS
vim.keymap.set("n", "<leader>e", function() ensure_oil().open() end, { desc = "Open Oil in current directory" })
vim.keymap.set("n", "<leader>E", function() ensure_oil().open(".") end, { desc = "Open Oil in cwd" })
