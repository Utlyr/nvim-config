-- 文件树
-- vim.pack.add({ src = "https://github.com/nvim-tree/nvim-web-devicons", name = "nvim-web-devicons" })
-- vim.pack.add({ src = "https://github.com/nvim-tree/nvim-tree.lua", name = "nvim-tree" })
vim.pack.add({
    { src = "https://github.com/nvim-tree/nvim-web-devicons", name = "nvim-web-devicons" },
    { src = "https://github.com/nvim-tree/nvim-tree.lua", name = "nvim-tree" },
})


-- 禁用内置的 netrw，避免冲突（必须放在 require 之前）
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- enable 24-bit color
vim.opt.termguicolors = true

-- 直接配置 nvim-tree
require("nvim-tree").setup({
  -- 界面布局
  view = {
    width = 30,
    side = "left",          -- 左侧显示
    number = false,         -- 不显示行号
    relativenumber = false,
  },
  -- 文件过滤
  filters = {
    dotfiles = false,       -- 显示以 . 开头的隐藏文件
    git_ignored = true,     -- 隐藏 .gitignore 忽略的文件
    custom = { ".DS_Store", "__pycache__", "node_modules" },
  },
  -- Git 集成
  git = {
    enable = true,
    timeout = 400,
  },
  -- 文件操作
  actions = {
    open_file = {
      quit_on_open = false, -- 打开文件后不自动关闭文件树
    },
  },
  -- 渲染选项
  renderer = {
    group_empty = true,     -- 空目录显示为占位符
    highlight_git = true,   -- Git 状态高亮
    icons = {
      show = {
        git = true,
        file = true,
        folder = true,
        folder_arrow = true,
      },
      glyphs = {
        bookmark = " ",
        folder = {
          arrow_closed = "⏵",
          arrow_open = "⏷",
        },
        git = {
          unstaged = "✗",
          staged = "✓",
          unmerged = "⌥",
          renamed = "➜",
          untracked = "★",
          deleted = "⊖",
          ignored = "◌",
        },
      },
    },
  },
  -- 文件系统监听（自动刷新）
  filesystem_watchers = {
    enable = true,
    debounce_delay = 50,
    ignore_dirs = { "/.ccls-cache", "/build", "/target" },
  },
  -- 可选：自定义文件树内的快捷键
  on_attach = function(bufnr)
     local api = require("nvim-tree.api")
     local opts = { buffer = bufnr, noremap = true, silent = true }
     vim.keymap.set('n', '<CR>', api.node.open.edit, opts)   -- 按 o 打开文件
     vim.keymap.set('n', 'R', api.fs.rename, opts)        -- 按 R 重命名
 end,
})

-- ========================================
-- 4. 设置全局快捷键（可选）
-- ========================================
vim.keymap.set("n", "<C-e>", ":NvimTreeToggle<CR>", { desc = "Toggle file explorer" })
vim.keymap.set("n", "<C-f>", ":NvimTreeFindFile<CR>", { desc = "Find current file in tree" })

-- ========================================
-- 5. 可选：启动时自动打开文件树（如果你想要）
-- ========================================
-- vim.cmd("NvimTreeOpen")
