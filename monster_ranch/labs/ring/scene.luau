--[[
	scripts/scene for this lab: the same runner, with the lab's own system in the tree and the one line of the core that
	the lab changes (Patch.luau). labs/ring/film.py starts it.
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
local serde = require("@lune/serde")

local init = Loader.init
Loader.init = function(root: string)
	init(root)
	Loader.mount("labs/ring/systems")
	for _, change in serde.decode("json", fs.readFile("labs/ring/patch.json")) do
		local path = root .. "/" .. change.file
		local source = Loader.files[path]
		local from, to = string.find(source, change.from, 1, true)
		assert(from and to, change.file .. " has changed: look at labs/ring/patch.json")
		Loader.setSource(path, string.sub(source, 1, from - 1) .. change.to .. string.sub(source, to + 1))
	end
end
assert(process.args)
require("../../scripts/scene")
