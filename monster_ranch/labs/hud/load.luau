-- Loads files of the kit by themselves, as native code, without the rest of the game: a tenth of a second.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local KIT = "systems/hud/src/client/Kit/"
local made = {}
local function node(name: string): any
	return setmetatable({ Name = name }, {
		__index = function(_, key)
			return if key == "Parent" then node("Kit") else node(key)
		end,
	})
end
local function load(name: string): any
	if made[name] == nil then
		-- The globals it needs come in as locals: with an environment of its own code is not native.
		local source = "local script, Color3, require = ...\n" .. fs.readFile(KIT .. name .. ".luau")
		made[name] = luau.load(luau.compile(source, { optimizationLevel = 2 }), {
			debugName = name,
			codegenEnabled = true,
		})(node(name), roblox.Color3, function(what)
			return load(what.Name)
		end)
	end
	return made[name]
end
return load
