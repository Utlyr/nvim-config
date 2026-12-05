-- llm翻译
vim.pack.add({
    { src = "https://github.com/nvim-lua/plenary.nvim" },
    { src = "https://github.com/MunifTanjim/nui.nvim" },
    { src = "https://github.com/Kurama622/llm.nvim" },
})

require("llm").setup({
    url = "https://api.deepseek.com/chat/completions",
    model = "deepseek-flash",
    api_type = "openai",
})
