--[[
	Which scripts of a built place a player does not get at joining (packages/Shelf), for weigh and census:
		local shelved, built = require("./lib/shelved")(place)
		    shelved(fullName) -> boolean
		    built   true: this place was built with its shelves (core/server/ShelfIndex is in it); false: the answer is what scripts/shelves
		            would take out of the files as they are now, and this very place still sends everything
]]

local luau = require("@lune/luau")
local process = require("@lune/process")

return function(place: any): ((string) -> boolean, boolean)
	local index: any, built = nil, false
	local server = place:FindFirstChild("ServerScriptService")
	local core = server and server:FindFirstChild("Core")
	local list: any = core and core:FindFirstChild("ShelfIndex")
	if list then
		index, built = luau.load(list.Source)(), true
	else
		local ok, found = pcall(function()
			local Loader = require("../runtime/Loader")
			local root = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
			if Loader.root ~= root then -- one tree is read once, also when census asks both of these
				Loader.init(root)
			end
			return (require("./shelves")(Loader))
		end)
		index = if ok then found else {}
	end
	return function(name: string): boolean
		local key, count = string.gsub(name, "^ReplicatedStorage%.", "")
		if count == 0 then
			key, count = string.gsub(name, "^StarterPlayer%.StarterPlayerScripts%.", "~")
		end
		while count > 0 and key do
			if index[key] then
				return true
			end
			key = string.match(key, "^(.*)%.[^.]*$") :: string
		end
		return false
	end,
		built
end
