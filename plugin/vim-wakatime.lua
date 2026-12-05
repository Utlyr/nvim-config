-- wakatime插件，用于记录工作时间
vim.pack.add({
	{ src = "https://github.com/wakatime/vim-wakatime", name = "wakatime" },
})

require("wakatime").setup()
