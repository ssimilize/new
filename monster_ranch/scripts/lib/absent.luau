--[[
	Which scripts of a place built straight out of the working tree (`yard check`) are not in the place for players (scripts/closed), for census:
		local absent, built = require("./lib/absent")(place)
		    absent(fullName) -> boolean
		    built   true: nothing is missing from the answer, this place was built by tools/playable.py and they are gone already
	When the files here cannot be read, nothing counts as absent: the number is then too high, never too low.
]]

local process = require("@lune/process")

local ROOTS = {
	{ "^ReplicatedStorage%.", "" },
	{ "^StarterPlayer%.StarterPlayerScripts%.", "~" },
	{ "^ServerScriptService%.", "!" },
}

return function(place: any): ((string) -> boolean, boolean)
	local shared = place:FindFirstChild("ReplicatedStorage")
	local content = shared and shared:FindFirstChild("Content")
	local release: any = content and content:FindFirstChild("Release")
	local gone: any = {}
	local built = not (release and string.find(release.Source, "\nlocal Late = true\n", 1, true))
	if not built then
		local ok, found = pcall(function()
			local Loader = require("../runtime/Loader")
			local root = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
			if Loader.root ~= root then -- one tree is read once, also when census asks both of these
				Loader.init(root)
			end
			return (require("./closed")(Loader, { late = false }))
		end)
		gone = if ok then found else {}
	end
	return function(name: string): boolean
		for _, root in ROOTS do
			local key, count = string.gsub(name, root[1], root[2])
			if count > 0 then
				return gone[key] ~= nil
			end
		end
		return false
	end,
		built
end
