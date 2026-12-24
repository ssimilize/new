--[[
	Weigh: what the drawings of a piece cost.
		lune run systems/hero_fx/tools/weigh aura/surge [far] [film | flight | far]
]]
local process = require("@lune/process")
local root = string.gsub(process.cwd, "[\\/]+$", "")
root = string.gsub(root, "\\", "/")
local world = require("./stub")(root)
local path, who, as = process.args[1], process.args[2] or "own", process.args[3]
local Preview = world.get("Systems.HeroFx.Preview")
local Versions = world.get("Systems.HeroFx.Versions")
local Hero = world.hero()
local piece = Hero.Make.piece(path)
local hero = Preview.hero(world.scene, { set = piece.set or "surge", own = who == "own" })
local effect = hero:Effect(Versions.of(piece, as))
local waited = 0
while not effect.state do
	waited += 1
	assert(waited < 600, path .. " never starts: it throws in its start, or its file is half written")
	world.scene:Step(1 / 30)
	hero:Step(1 / 30)
end
local all = 0
local rows = {}
for _, part in effect.kit._folder:GetDescendants() do
	if part._group then
		local n = #part._group.face / 3
		all += n
		local size = part._first
		table.insert(
			rows,
			{ n, string.format("%6d  %-10s %.1f x %.1f x %.1f", n, part.Name, size.X, size.Y, size.Z) }
		)
	end
end
table.sort(rows, function(a, b)
	return a[1] > b[1]
end)
for i = 1, math.min(#rows, 40) do
	print(rows[i][2])
end
print(all, "triangles in", #rows, "drawings, also those that are not shown at the same time")
process.exit(0)
