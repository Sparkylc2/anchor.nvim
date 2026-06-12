local state = require("anchor.state")
local ui = require("anchor.ui")

local M = {}

---@class AnchorOpts
---@field keys? { add?: string, menu?: string, nav_prefix?: string }
---@field max_slots? integer

local defaults = {
	keys = {
		add = "<leader>a",
		menu = "<C-e>",
		nav_prefix = "<leader>",
	},
	max_slots = 9,
}

---@param opts? AnchorOpts
function M.setup(opts)
	opts = vim.tbl_deep_extend("force", defaults, opts or {})
	state.load()

	-- buffer-local keymaps — only active in oil buffers
	vim.api.nvim_create_autocmd("FileType", {
		pattern = "oil",
		group = vim.api.nvim_create_augroup("Anchor", { clear = true }),
		callback = function(ev)
			local bufnr = ev.buf

			vim.keymap.set("n", opts.keys.add, function()
				M.add()
			end, { buffer = bufnr, desc = "Anchor: mark directory" })

			for i = 1, opts.max_slots do
				vim.keymap.set("n", opts.keys.nav_prefix .. i, function()
					M.nav(i)
				end, { buffer = bufnr, desc = "Anchor: nav to slot " .. i })
			end

			vim.keymap.set("n", opts.keys.menu, function()
				M.toggle_menu()
			end, { buffer = bufnr, desc = "Anchor: toggle menu" })
		end,
	})
end

function M.add()
	local ok, oil = pcall(require, "oil")
	if not ok then
		return
	end

	local dir = oil.get_current_dir()
	if not dir then
		vim.notify("anchor: not in an oil buffer", vim.log.levels.WARN)
		return
	end

	local list = state.get_list()

	for _, d in ipairs(list) do
		if d == dir then
			vim.notify("anchor: already marked", vim.log.levels.INFO)
			return
		end
	end

	table.insert(list, dir)
	state.save()
	vim.notify("anchor: [" .. #list .. "] " .. dir, vim.log.levels.INFO)
end

---@param slot integer
function M.nav(slot)
	local ok, oil = pcall(require, "oil")
	if not ok then
		return
	end

	local list = state.get_list()
	local dir = list[slot]

	if not dir then
		vim.notify("anchor: slot " .. slot .. " is empty", vim.log.levels.WARN)
		return
	end

	if vim.fn.isdirectory(dir) == 0 then
		vim.notify("anchor: " .. dir .. " no longer exists", vim.log.levels.ERROR)
		return
	end

	oil.open(dir)
end

function M.toggle_menu()
	ui.toggle(state)
end

return M
