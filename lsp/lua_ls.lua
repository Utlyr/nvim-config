-- ~/.config/nvim/lua/plugins/lsp/lua_ls.lua

return {
  cmd = { 'lua-language-server' },
  filetypes = { 'lua' },
  root_markers = { '.luarc.json', '.git' },  -- 仅保留最常用的标记
  -- 不设置 on_attach，因为映射由全局 LspAttach 统一处理
  -- 不设置 on_init，因为库路径交由 .luarc.json 管理
  -- 不设置 capabilities，使用默认值即可
  -- 不设置 settings，全部交给 .luarc.json 读取
}
