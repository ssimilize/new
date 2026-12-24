--[[
	Twenty finished ranches side by side, 300 pieces on each: how many pieces and parts stand on one phone at the same time.

		lune run systems/home/tools/full             half toys (as large as a horse by nature), half things of the lands, all lights in houses
		lune run systems/home/tools/full -- 1        only toys: the most that costs no light
]]
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))

local Decor = Loader.get("Content.Decor")
local Lands = Loader.get("Content.Lands")
local Rig = Loader.get("Systems.Decor.Rig")

local SHOW = { 70, 170, 620, 4000 } -- World/Yard
local PIECES, HOMES, LIGHTS = 300, 20, 56
local share = tonumber(process.args[#process.args]) or 0.5

local toys, most, all = {}, 0, 0
for _, row in Decor.List do
	local n = #Rig.Names(row.id)
	table.insert(toys, n)
	most, all = math.max(most, n), all + n
end
print(string.format("%d toys, %.1f parts each, %d at most", #toys, all / #toys, most))

math.randomseed(7)
local function between(a: number, b: number): number
	return a + (b - a) * math.random()
end
local homes = {}
for index = 1, HOMES do
	local site, pieces, lights = Lands.SITES[index], {}, LIGHTS
	for n = 1, PIECES do
		local toy = n <= PIECES * share
		local size = if toy then 1 else 0
		if not toy and lights >= 3 then
			size, lights = 2, lights - 3
		end
		pieces[n] = {
			x = site.x + between(-48, 48),
			z = site.z + between(-48, 48),
			size = size,
			parts = if toy then toys[math.random(1, #toys)] else 1,
		}
	end
	homes[index] = pieces
end
local function count(name: string, x: number, z: number)
	local shown, parts, by = 0, 0, { 0, 0, 0, 0 }
	for _, pieces in homes do
		for _, one in pieces do
			if math.sqrt((one.x - x) ^ 2 + (one.z - z) ^ 2) < SHOW[one.size + 1] then
				shown, parts = shown + 1, parts + one.parts
				by[one.size + 1] += 1
			end
		end
	end
	print(
		string.format(
			"%-28s %4d pieces %5d parts   kitten %d, horse %d, house %d",
			name,
			shown,
			parts,
			by[1],
			by[2],
			by[3]
		)
	)
end
local at = Lands.SITES[3]
count("at home, between two", at.x, at.z)
count("on the road before it", at.x, at.z + 90)
count("a corner, two rows meet", 480, -480)
count("the middle of the land", 0, 0)
