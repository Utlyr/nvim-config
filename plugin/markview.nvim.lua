-- markdown 渲染
vim.pack.add({
    "https://github.com/OXY2DEV/markview.nvim",
})

require("markview").setup({
    preview = {
        enable = true,
    },
})
