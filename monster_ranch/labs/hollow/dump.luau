--[[
	Recipes as plain triangles for view.py: lune run labs/hollow/dump Hills bolster/ build/hollow.json
	No engine, no slot: two seconds.
]]
local fs, process, serde = require("@lune/fs"), require("@lune/process"), require("@lune/serde")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Recipes = Loader.get("Packages.Craft.Recipes")
local one = Loader.game:GetService("ReplicatedStorage").Systems[process.args[1]]
local list = Recipes.collect({
	GetChildren = function()
		return { one }
	end,
})
local out = {}
for _, entry in list do
	local wanted = false
	for name in string.gmatch(process.args[2], "[^,]+") do
		wanted = wanted or string.find(entry.name, name, 1, true) == 1
	end
	if wanted then
		local result, pieces = Recipes.compute(entry), {}
		for i, piece in result.pieces do
			local s = piece.shape
			local corners = s:Corners()
			local p, n = {}, {}
			for i_, v in s.f do
				local m = corners.id[i_]
				local at = #p
				p[at + 1], p[at + 2], p[at + 3] = s.x[v], s.y[v], s.z[v]
				n[at + 1], n[at + 2], n[at + 3] = corners.x[m], corners.y[m], corners.z[m]
			end
			pieces[i] =
				{ material = piece.material, clear = piece.transparency or 0, p = p, n = n, c = s.c, g = s.g }
		end
		out[entry.name] = pieces
	end
end
-- What lies where, if the room says so (systems/hills/src/shared/Den.luau).
local den = one:FindFirstChild(process.args[4] or "Den")
if den then
	local Den = Loader.get("Systems." .. process.args[1] .. "." .. den.Name)
	local hooks = {}
	for n, at in Den.HOOKS or {} do
		hooks[n] = { at.X, at.Y, at.Z, math.deg(math.atan2(-at.LookVector.X, -at.LookVector.Z)) }
	end
	out[".den"] = {
		Lost = Den.Lost,
		Crumbs = Den.Crumbs,
		Hung = Den.Hung,
		HOME = Den.HOME,
		WELL = Den.WELL,
		THROWS = Den.Throws,
		decks = Den.decks,
		Small = Den.Small,
		GLASS = Den.GLASS,
		shelves = Den.shelves,
		vents = Den.vents,
		DUCKS = Den.DUCKS,
		PEGS = Den.PEGS,
		CORNERS = Den.CORNERS,
		LOST = Den.LOST,
		List = Den.List,
		PADS = Den.PADS,
		GUESTS = Den.GUESTS,
		GATE = Den.GATE,
		HOOKS = hooks,
		LAMBS = Den.LAMBS,
		wide = Den.WELL and Den.wide(-Den.WELL.deep) or nil,
	}
	local floor = {}
	for x = -56, 56, 2 do
		for z = -56, 56, 2 do
			floor[x .. " " .. z] = Den.height(x, z)
		end
	end
	out[".floor"] = floor
end
fs.writeFile(process.args[3], serde.encode("json", out))
