local M = {}

---@type table<string, string[]>
local data = {}

---@return string
local function data_path()
	return vim.fn.stdpath("data") .. "/anchor.json"
end

---@return string
local function project_key()
	return vim.fn.getcwd()
end

function M.load()
	local f = io.open(data_path(), "r")
	if not f then
		return
	end

	local content = f:read("*a")
	f:close()

	local ok, decoded = pcall(vim.json.decode, content)
	if ok and type(decoded) == "table" then
		data = decoded
	end
end

function M.save()
	local f = io.open(data_path(), "w")
	if not f then
		return
	end

	f:write(vim.json.encode(data))
	f:close()
end

---@return string[]
function M.get_list()
	local key = project_key()
	if not data[key] then
		data[key] = {}
	end
	return data[key]
end

---@param list string[]
function M.set_list(list)
	data[project_key()] = list
	M.save()
end

return M
