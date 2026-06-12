local M = {}

---@type integer|nil
local bufnr = nil
---@type integer|nil
local winnr = nil

---@param st table -- state module
local function save_from_buffer(st)
	if not bufnr or not vim.api.nvim_buf_is_valid(bufnr) then
		return
	end

	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
	local list = {}
	for _, line in ipairs(lines) do
		local trimmed = vim.trim(line)
		if trimmed ~= "" then
			table.insert(list, trimmed)
		end
	end
	st.set_list(list)
end

---@param st table
local function close(st)
	if not bufnr or not vim.api.nvim_buf_is_valid(bufnr) then
		bufnr = nil
		winnr = nil
		return
	end

	save_from_buffer(st)
	vim.api.nvim_buf_delete(bufnr, { force = true })
	bufnr = nil
	winnr = nil
end

---@param st table
function M.toggle(st)
	-- close if already open
	if winnr and vim.api.nvim_win_is_valid(winnr) then
		close(st)
		return
	end

	local list = st.get_list()

	-- create scratch buffer
	bufnr = vim.api.nvim_create_buf(false, true)
	vim.bo[bufnr].buftype = "acwrite"
	vim.bo[bufnr].filetype = "anchor"
	pcall(vim.api.nvim_buf_set_name, bufnr, "anchor://menu")

	-- populate with current directories
	local lines = {}
	for _, dir in ipairs(list) do
		table.insert(lines, dir)
	end
	if #lines == 0 then
		lines = { "" }
	end
	vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
	vim.bo[bufnr].modified = false

	-- float geometry
	local width = math.min(math.floor(vim.o.columns * 0.6), 80)
	local height = math.max(#lines, 3)
	height = math.min(height, 12)

	winnr = vim.api.nvim_open_win(bufnr, true, {
		relative = "editor",
		width = width,
		height = height,
		row = math.floor((vim.o.lines - height) / 2),
		col = math.floor((vim.o.columns - width) / 2),
		style = "minimal",
		border = "rounded",
		title = " anchor ",
		title_pos = "center",
	})

	-- close keymaps
	local function close_menu()
		close(st)
	end

	vim.keymap.set("n", "q", close_menu, { buffer = bufnr, desc = "Anchor: close" })
	vim.keymap.set("n", "<Esc>", close_menu, { buffer = bufnr, desc = "Anchor: close" })

	-- enter navigates to directory under cursor and closes
	vim.keymap.set("n", "<CR>", function()
		local row = vim.api.nvim_win_get_cursor(winnr)[1]
		close(st)

		local ok, oil = pcall(require, "oil")
		if not ok then
			return
		end

		local target = list[row]
		if target and vim.fn.isdirectory(target) == 1 then
			oil.open(target)
		end
	end, { buffer = bufnr, desc = "Anchor: open directory" })

	-- :w saves without closing
	vim.api.nvim_create_autocmd("BufWriteCmd", {
		buffer = bufnr,
		callback = function()
			save_from_buffer(st)
			vim.bo[bufnr].modified = false
			vim.notify("anchor: saved", vim.log.levels.INFO)
		end,
	})

	-- auto-save on window leave
	vim.api.nvim_create_autocmd("WinLeave", {
		buffer = bufnr,
		once = true,
		callback = function()
			vim.schedule(function()
				close(st)
			end)
		end,
	})
end

return M
