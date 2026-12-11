# nvim-config

![Neovim](https://img.shields.io/badge/Neovim-0.12%2B-57A143?logo=neovim&logoColor=white)
![Lua](https://img.shields.io/badge/Lua-5.1-2C2D72?logo=lua&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Linux%20%7C%20macOS-lightgrey)

一套基于 Neovim 内置插件管理器 `vim.pack` 的个人配置：插件少而精，开箱即用的 LSP、补全、文件树、Git 标记，另外有几个自己写的小功能（光标居中滚动、只显示当前行的诊断信息）。

配置全部用 Lua 编写，注释以中文为主，方便自己维护，也方便你抄。

## 特性

- **原生插件管理** —— 使用 Neovim 0.12 起内置的 `vim.pack`，不依赖 lazy.nvim 等第三方管理器，插件版本由 `nvim-pack-lock.json` 锁定。
- **开箱即用的 LSP** —— 使用 Neovim 0.11+ 的 `vim.lsp.enable()` / `vim.lsp.config()`，按文件类型自动挂载：C/C++、Python、Rust、Lua、Bash。
- **补全** —— [blink.cmp](https://github.com/saghen/blink.cmp)，LSP / 路径 / 代码片段 / 缓冲区四种来源，带文档浮窗和函数签名。
- **光标居中滚动** —— `lua/tools/autoscroll.lua` 让光标始终停在窗口中部，在文件首尾自动退化为贴边，不会出现半屏 `~` 的空白（`wrap` 长行、折叠也能正确计算）。
- **克制的诊断显示** —— 关闭全局 `virtual_text`，只把**光标所在行**的诊断以虚拟文本显示出来，界面更干净。
- **AI 翻译** —— 选中文本后一键中英互译（[llm.nvim](https://github.com/Kurama622/llm.nvim) + DeepSeek）。
- **Markdown 渲染** —— [markview.nvim](https://github.com/OXY2DEV/markview.nvim) 在缓冲区里直接渲染标题、表格、代码块。
- **细节** —— tokyonight 主题、gitsigns 行内 Git 标记、smear-cursor 光标拖尾、yank 高亮、相对行号。

## 目录结构

```
~/.config/nvim
├── init.lua                 # 入口：leader、自动命令、自定义命令
├── lua/
│   ├── options.lua          # 编辑器选项
│   ├── keymaps.lua          # 通用快捷键
│   ├── lsp.lua              # LSP 按键、诊断显示、启用语言服务器
│   └── tools/
│       └── autoscroll.lua   # 光标居中滚动
├── plugin/                  # 插件配置（Neovim 启动时自动加载）
│   ├── blink.cmp.lua
│   ├── gitsigns.nvim.lua
│   ├── llm.nvim.lua
│   ├── markview.nvim.lua
│   ├── mason-nvim.lua
│   ├── nvim-tree.lua
│   ├── smear-cursor.lua
│   ├── tokyonight.lua
│   └── vim-wakatime.lua
├── lsp/                     # 各语言服务器配置（vim.lsp.config）
│   ├── bashls.lua
│   ├── clangd.lua
│   ├── lua_ls.lua
│   ├── pylsp.lua
│   └── rust_analyzer.lua
├── nvim-pack-lock.json      # vim.pack 插件版本锁
└── .luarc.json              # 让 lua-language-server 认识 vim 全局
```

## 依赖

| 依赖 | 说明 |
| --- | --- |
| **Neovim ≥ 0.12** | 需要 `vim.pack`；配置在 0.13 上开发 |
| **git** | `vim.pack` 从 GitHub 拉取插件 |
| **Nerd Font** | 图标显示，推荐 [JetBrainsMono Nerd Font](https://www.nerdfonts.com/) |
| **LSP 服务器** | 通过 Mason 安装（见下文），按需装自己用的语言即可 |
| **LLM_KEY** | 可选，使用 AI 翻译时需要 |
| **~/.wakatime.cfg** | 可选，使用 WakaTime 统计时需要 |

## 安装

```bash
# 1. 备份旧配置（可选）
mv ~/.config/nvim ~/.config/nvim.bak

# 2. 克隆
git clone https://github.com/Utlyr/nvim-config.git ~/.config/nvim

# 3. 直接启动，首次会把插件下载到 stdpath("data")/site/pack/core/opt
nvim
```

首次启动时 `vim.pack.add()` 会发现插件不在本地，提示确认后自动 clone 安装。之后可以随时：

```vim
" 检查并更新插件（vim.pack 自带的界面）
:lua vim.pack.update()

" 查看已安装插件
:lua vim.pack.get()
```

### 安装语言服务器

配置里启用了 clangd、pylsp、rust-analyzer、lua-language-server、bashls。用 Mason 安装：

```vim
:Mason
```

或者在 Mason 界面里搜索安装，也可以直接：

```vim
:MasonInstall clangd pylsp rust-analyzer lua-language-server bash-language-server
```

Mason 会把可执行文件装到 `~/.local/share/nvim/mason/bin`，并自动加入 Neovim 的 `$PATH`。

### 可选配置

**AI 翻译**（`plugin/llm.nvim.lua`）：

```bash
export LLM_KEY=<你的 API Key>   # 写进 ~/.bashrc 或 ~/.zshrc
```

配置文件里默认指向 DeepSeek 的 OpenAI 兼容接口，如需换模型或服务商，直接改 `url` / `model` / `api_type` 即可。目前 `model` 写的是 `deepseek-flash`，如果接口报模型不存在，改成 `deepseek-chat` 或者你自己账号可用的模型名。不需要 AI 功能的话，删掉 `plugin/llm.nvim.lua` 即可。

**WakaTime**（`plugin/vim-wakatime.lua`）：首次使用会提示写入 `~/.wakatime.cfg`，不需要就删掉 `plugin/vim-wakatime.lua`。

**Markdown 渲染**（`plugin/markview.nvim.lua`）：依赖 Treesitter 的 `markdown`、`markdown_inline`、`html` parser。本配置没有内置 treesitter 的安装逻辑，parser 需要自己准备（可以装 `nvim-treesitter/parsers` 的预编译文件，或用 nvim-treesitter 的 `:TSInstall` 自己管理）。

## 快捷键

`<leader>` 是空格。

### 通用

| 快捷键 | 模式 | 作用 |
| --- | --- | --- |
| `<A-h>` `<A-j>` `<A-k>` `<A-l>` | n / i / t | 在窗口之间移动 |
| `<Esc>` | t | 退出终端模式 |
| `<C-s>` | x | 选中文本 → LLM 英译汉 |
| `<C-a>` | x | 选中文本 → LLM 汉译英 |

### 文件树（nvim-tree）

| 快捷键 | 作用 |
| --- | --- |
| `<C-e>` | 打开 / 关闭文件树 |
| `<C-f>` | 在文件树中定位当前文件 |
| `<CR>` | 打开文件 / 目录 |
| `R` | 重命名 |

### LSP（仅在 LSP 挂载的缓冲区生效）

| 快捷键 | 作用 |
| --- | --- |
| `gd` | 跳转定义 |
| `gr` | 查找引用 |
| `K` | 显示悬浮文档 |
| `<leader>rn` | 重命名符号 |
| `<leader>f` | 格式化当前缓冲区 |

C/C++（clangd）额外提供：

| 命令 | 作用 |
| --- | --- |
| `:LspClangdSwitchSourceHeader` | 在源文件 / 头文件之间切换 |
| `:LspClangdShowSymbolInfo` | 显示当前符号信息 |

Rust（rust-analyzer）额外提供：

| 命令 | 作用 |
| --- | --- |
| `:LspCargoReload` | 重新加载 Cargo workspace |

### 补全（blink.cmp）

| 快捷键 | 作用 |
| --- | --- |
| `<Enter>` | 接受选中项 |
| `<Tab>` / `<S-Tab>` | 下一个 / 上一个候选 |
| `<C-Space>` | 打开菜单，或在菜单已开时打开文档 |
| `<C-b>` / `<C-f>` | 文档窗口向上 / 向下滚动 |
| `<C-k>` | 切换函数签名帮助 |
| `<C-e>` | 关闭菜单 |

> 补全菜单打开时，`<C-e>` / `<C-f>` 由 blink 处理；菜单关闭后它们才是文件树的「开关」和「定位当前文件」。

### 自定义功能

| 命令 | 作用 |
| --- | --- |
| `:AutoscrollToggle` | 开关光标居中滚动 |
| `:GitBlameLine` | 在命令行打印当前行的 `git blame` |

## 插件列表

| 插件 | 作用 |
| --- | --- |
| [tokyonight.nvim](https://github.com/folke/tokyonight.nvim) | 配色主题 |
| [nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua) + [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | 文件树与文件图标 |
| [blink.cmp](https://github.com/saghen/blink.cmp) | 补全引擎 |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | 行内 Git 增删改标记 |
| [mason.nvim](https://github.com/mason-org/mason.nvim) | LSP 服务器 / 工具安装器 |
| [markview.nvim](https://github.com/OXY2DEV/markview.nvim) | Markdown 缓冲区渲染 |
| [llm.nvim](https://github.com/Kurama622/llm.nvim) | AI 翻译与对话（依赖 plenary.nvim、nui.nvim） |
| [smear-cursor.nvim](https://github.com/sphamba/smear-cursor.nvim) | 光标拖尾动画 |
| [vim-wakatime](https://github.com/wakatime/vim-wakatime) | 编码时长统计 |

`nvim-pack-lock.json` 里还锁着一些当前没有启用或换掉的插件（如 `fzf-lua`、`mini.nvim`、`monokai`、`quicker.nvim`、`nvim-treesitter`），属于历史遗留，删掉对应条目不会影响使用。

## 一些实现细节

### 光标居中滚动

`lua/tools/autoscroll.lua` 让光标尽量停在窗口正中。和常见的 `zz` 方案相比，它处理了几个边界：

- 用 `nvim_win_text_height` 按**屏幕行**计算，`wrap` 长行、折叠、virtual lines 都算得准；
- 顶部和底部自动钳制：光标靠近文件头尾时不会出现下半屏空白；
- 跳过浮动窗口、终端、quickfix、help 等缓冲区，diff 视图也不参与；
- 监听 `CursorMoved` / `CursorMovedI`，并在窗口尺寸变化后重新居中。

文件开头有详细注释说明旧实现的问题，想了解思路可以直接看源码。

### 只显示当前行的诊断

`lua/lsp.lua` 关闭了全局的 `virtual_text`，改用 `CursorMoved` 事件 + 私有 namespace，把光标所在行的诊断以虚拟文本显示。这样既不会满屏红字，又能在出错的地方立刻看到原因；符号列（signcolumn）和悬浮窗（`K`）仍然保留完整信息。

### 为什么用 vim.pack

Neovim 0.12 内置的 `vim.pack` 只做最基础的事：按 lockfile 拉取、加载插件。没有懒加载 DSL，也没有花哨的配置合并，插件在 `plugin/` 目录里用普通 Lua 配置，读起来就是普通的 Neovim 配置，调试时不需要理解额外的抽象。
