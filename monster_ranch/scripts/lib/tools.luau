--!strict
--[[
	Tools: finds the pinned tools and what the PC offers, for the Lune scripts here.

		Tools.lune()    the Lune that rokit.toml pins, or plain "lune" when rokit has not installed it
		Tools.cores()   processor count
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local Tools = {}

-- The program itself, not rokit's shim: the shim starts a second process, which would live on when a
-- hanging test is killed.
function Tools.lune(): string
	local home = process.env.USERPROFILE or process.env.HOME
	local version = string.match(fs.readFile("rokit.toml"), 'lune%-org/lune@([%w%.%-]+)"')
	if home and version then
		local folder = string.gsub(home, "\\", "/")
			.. "/.rokit/tool-storage/lune-org/lune/"
			.. version
			.. "/lune"
		for _, path in { folder .. ".exe", folder } do
			if fs.isFile(path) then
				return path
			end
		end
	end
	return "lune"
end

function Tools.cores(): number
	local count = tonumber(process.env.NUMBER_OF_PROCESSORS)
	if not count then
		local ok, result = pcall(process.exec, "getconf", { "_NPROCESSORS_ONLN" })
		count = if ok and result.ok then tonumber((string.gsub(result.stdout, "%s", ""))) else nil
	end
	return count or 4
end

return Tools
