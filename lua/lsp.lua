-- Remove Global Default Key mapping
vim.keymap.del("n", "grn")
vim.keymap.del("n", "gra")
vim.keymap.del("n", "grr")
vim.keymap.del("n", "gri")
vim.keymap.del("n", "gO")

-- Create keymapping
-- LspAttach: After an LSP Client performs "initialize" and attaches to a buffer.
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function ()
        local keymap = vim.keymap
        local lsp = vim.lsp
	    local bufopts = { noremap = true, silent = true }

        keymap.set("n", "gr", lsp.buf.references, bufopts)
        keymap.set("n", "gd", lsp.buf.definition, bufopts)
        keymap.set("n", "<space>rn", lsp.buf.rename, bufopts)
        keymap.set("n", "K", lsp.buf.hover, bufopts)
        keymap.set("n", "<space>f", function()
            vim.lsp.buf.format({ async = true })
        end, bufopts)
    end
})

vim.lsp.enable({'clangd'})
vim.lsp.enable({'pylsp'})
vim.lsp.enable({'rust_analyzer'})
vim.lsp.enable({'lua_ls'})
vim.lsp.enable({'bashls'})

-- lsp错误提示
vim.diagnostic.config({
    virtual_text = false,
    signs = true,
    float = {
        source = true,
        severity_sort = true,
    }
})

local ns = vim.api.nvim_create_namespace("cursor-line-diagnostic")
local function show_cursor_line_diag()
    local bufnr = vim.api.nvim_get_current_buf()
    local lnum = vim.api.nvim_win_get_cursor(0)[1] - 1

    vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)

    local diags = vim.diagnostic.get(bufnr, {lnum = lnum})
    if #diags == 0 then
            vim.diagnostic.show(ns, bufnr, diags, {
                virtual_text = false
            })
        return
    end

    vim.diagnostic.show(ns, bufnr, diags, {
        virtual_text = true
    })
end

vim.api.nvim_create_autocmd({
    "CursorMoved",
    "CursorMovedI"
}, {
    pattern = "*",
    callback = function ()
        show_cursor_line_diag()
    end
})


