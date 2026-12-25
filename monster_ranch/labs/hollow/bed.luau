--[[
	A sleeping Hill as stills, in poses another system wants of it (Hills:Moods), without a slot:

		lune run labs/hollow/bed g_toon_1 build/bed.json      then  python labs/hollow/bed.py build/bed.json build/shots/bed.jpg

	The true Bed on a kit that only writes down where everything stands.
]]
local fs, process, serde = require("@lune/fs"), require("@lune/process"), require("@lune/serde")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Recipes = Loader.get("Packages.Craft.Recipes")
local row = Loader.get("Systems.Hills.Config").ByKey[process.args[1]]
local Bed = Loader.require(Loader.game:GetService("StarterPlayer").StarterPlayerScripts.Systems.Hills.Bed)

local all: { any } = {}
local bed = Bed.new({
	World = {
		Kit = {
			Put = function(_, name, at, how)
				local one = { name = name, at = at, scale = how and how.scale or 1 }
				function one.PivotTo(_, to)
					one.at = to
				end
				table.insert(all, one)
				return one
			end,
			Drop = function(_, one)
				table.remove(all, table.find(all, one))
			end,
		},
	},
}, row)
bed:Show(true)

local names, out = {}, { [".poses"] = {} }
for _, name in bed:Names() do
	names[name] = true
end
for _, entry in
	Recipes.collect({
		GetChildren = function()
			local Systems = Loader.game:GetService("ReplicatedStorage").Systems
			return { Systems.Hills, Systems.Land }
		end,
	})
do
	if names[entry.name] then
		local pieces = {}
		for i, piece in Recipes.compute(entry).pieces do
			local s = piece.shape
			local corners, p, n = s:Corners(), {}, {}
			for k, v in s.f do
				local m, at = corners.id[k], #p
				p[at + 1], p[at + 2], p[at + 3] = s.x[v], s.y[v], s.z[v]
				n[at + 1], n[at + 2], n[at + 3] = corners.x[m], corners.y[m], corners.z[m]
			end
			pieces[i] = {
				material = piece.material,
				clear = piece.transparency or 0,
				p = p,
				n = n,
				c = s.c,
				g = s.g,
			}
		end
		out[entry.name] = pieces
	end
end
for name, pose in
	{
		rest = {},
		nod20 = { nod = 20 },
		up20 = { nod = -20 },
		paw30 = { paw1 = 30, face = "peek" },
		look = { look = 25, nod = -8, face = "peek" },
	}
do
	local how: any = table.clone(pose)
	how.now, how.face = 0, how.face or "asleep"
	bed:Pose(how)
	local list = {}
	for _, one in all do
		if out[one.name] then
			local at = bed.root:ToObjectSpace(one.at)
			table.insert(list, { name = one.name, at = { at:GetComponents() }, scale = one.scale })
		end
	end
	table.insert(out[".poses"], { name = name, list = list })
end
table.sort(out[".poses"], function(a, b)
	return a.name < b.name
end)
fs.writeFile(process.args[2], serde.encode("json", out))
