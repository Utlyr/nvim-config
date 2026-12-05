-- 光标居中滚动：让光标尽量停在窗口中部，
-- 并在文件顶端/底端自动退化为贴边，不会出现下半屏全是 ~ 的空白。
--
-- 旧实现直接 vim.fn.winrestview({ topline = row - height / 2 })：
--   · 底部：topline 会越过「最后一行贴底」的位置，下半屏变空行；
--   · 顶部：topline < 1 时直接 return，前半屏根本不居中，跨过边界时画面突变；
--   · 用缓冲区行号近似屏幕行，'wrap' 长行和折叠都会算偏；
--   · 只监听 CursorMoved（有 typeahead 时不触发），而且 winsaveview/winrestview
--     是「当前窗口」作用域，多窗口时容易写到错误的窗口上。
-- 现在统一用 nvim_win_text_height 做屏幕行换算，并对上下两端做钳制。

local api = vim.api

local M = {}

-- 光标在窗口中的目标位置比例：0.5 = 正中
M.center_ratio = 0.5
-- 光标偏离中心不超过多少屏行就不再滚动（0 = 始终精确居中）
M.tolerance = 0

-- 这些缓冲区类型不需要居中滚动
local SKIP_BUFTYPES = {
	terminal = true,
	quickfix = true,
	prompt = true,
	nofile = true,
	help = true,
}

local enabled = vim.g.autoscroll_disable ~= 1
-- 施加视图时的重入保护：winrestview 有可能引出新的 CursorMoved
local applying = false

local function win_ok(win)
	if not api.nvim_win_is_valid(win) then
		return false
	end

	-- 浮动窗口（补全、hover 等）不参与
	if api.nvim_win_get_config(win).relative ~= "" then
		return false
	end

	-- diff 的两个窗口需要对齐，居中会互相拉扯
	if vim.wo[win].diff then
		return false
	end

	-- 终端、quickfix、prompt、dashboard 之类不参与
	local buftype = vim.bo[api.nvim_win_get_buf(win)].buftype
	if SKIP_BUFTYPES[buftype] then
		return false
	end

	return true
end

-- 在指定窗口里执行函数，只在需要时才切换窗口
local function in_win(win, fn)
	if api.nvim_get_current_win() == win then
		return fn()
	end
	return api.nvim_win_call(win, fn)
end

-- first..last（1-based，闭区间）占用的屏幕行数，最多统计到 cap 行
local function rows_between(win, first, last, cap)
	if last < first then
		return 0
	end
	return api.nvim_win_text_height(win, {
		start_row = first - 1,
		end_row = last - 1,
		max_height = cap,
	}).all
end

-- topline..文件末尾 占用的屏幕行数，最多统计到 cap 行
local function rows_to_end(win, topline, cap)
	return api.nvim_win_text_height(win, {
		start_row = topline - 1,
		max_height = cap,
	}).all
end

-- 求 topline，使「光标上方的屏幕行数」尽量等于 want（不越过 want）
-- 二分 + max_height 会让每次探测的工作量都被 want 限制住；
-- 'wrap' 长行、折叠、virtual lines 都交给 nvim_win_text_height 算。
local function resolve_topline(win, cursor_line, want)
	local lo, hi, best = 1, cursor_line, cursor_line
	while lo <= hi do
		local mid = math.floor((lo + hi) / 2)
		if rows_between(win, mid, cursor_line - 1, want + 1) <= want then
			best = mid
			hi = mid - 1
		else
			lo = mid + 1
		end
	end

	-- 长折行时无法正好落在中心，取更接近中心的那一侧
	if best < cursor_line then
		local above = rows_between(win, best, cursor_line - 1, want + 1)
		if above < want then
			local below = rows_between(win, best + 1, cursor_line - 1, want + 1)
			if below > want and (below - want) < (want - above) then
				best = best + 1
			end
		end
	end

	return best
end

-- 底部钳制：保证「最后一行仍然贴底」，否则窗口下方会是一整片 ~ 空白
local function clamp_bottom(win, topline, height)
	if rows_to_end(win, topline, height) >= height then
		return topline
	end

	-- 整个文件都填不满窗口，那就回到顶部
	if rows_to_end(win, 1, height) < height then
		return 1
	end

	local lo, hi, best = 1, topline - 1, 1
	while lo <= hi do
		local mid = math.floor((lo + hi) / 2)
		if rows_to_end(win, mid, height) >= height then
			best = mid
			lo = mid + 1
		else
			hi = mid - 1
		end
	end
	return best
end

-- 把 win 的视图调整到「光标居中」，返回是否改动过
function M.center(win)
	win = win or api.nvim_get_current_win()
	if not win_ok(win) then
		return false
	end

	local height = api.nvim_win_get_height(win)
	if height < 3 then
		return false
	end

	local state = in_win(win, function()
		return {
			topline = vim.fn.winsaveview().topline,
			winline = vim.fn.winline(),
		}
	end)

	local cursor_line = api.nvim_win_get_cursor(win)[1]
	local ratio = math.min(math.max(M.center_ratio, 0), 1)
	-- 光标上方应有的屏幕行数
	local want = math.floor((height - 1) * ratio)
	local target_winline = want + 1

	-- 已经在中心附近（例如只做了左右移动）就不用重画
	if state.winline > 0 and math.abs(state.winline - target_winline) <= M.tolerance then
		return false
	end

	local topline = clamp_bottom(win, resolve_topline(win, cursor_line, want), height)
	if topline == state.topline then
		return false
	end

	applying = true
	local ok, err = pcall(in_win, win, function()
		vim.fn.winrestview({
			topline = topline,
			skipcol = 0,
		})
		-- 极端情况（光标所在行比窗口还高）下兜底，保证光标可见
		if vim.fn.winline() == 0 then
			vim.cmd("normal! zz")
		end
	end)
	applying = false

	if not ok then
		error(err)
	end
	return true
end

function M.enable()
	enabled = true
end

function M.disable()
	enabled = false
end

function M.toggle()
	enabled = not enabled
	if enabled then
		pcall(M.center, api.nvim_get_current_win())
	end
	vim.notify("autoscroll: " .. (enabled and "on" or "off"))
end

local group = api.nvim_create_augroup("UserAutoscroll", { clear = true })

api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
	group = group,
	desc = "光标居中滚动（在文件首尾自动钳制）",
	callback = function()
		if not enabled or applying then
			return
		end
		local ok, err = pcall(M.center, api.nvim_get_current_win())
		if not ok then
			-- 出错就停用，避免每次移动都刷一遍错误
			enabled = false
			vim.notify("autoscroll 已停用: " .. tostring(err), vim.log.levels.WARN)
		end
	end,
})

api.nvim_create_autocmd({ "VimResized", "WinResized" }, {
	group = group,
	desc = "窗口尺寸变化后重新居中",
	callback = function()
		if not enabled or applying then
			return
		end
		pcall(M.center, api.nvim_get_current_win())
	end,
})

api.nvim_create_user_command("AutoscrollToggle", M.toggle, {
	force = true,
	desc = "开关光标居中滚动",
})

return M
