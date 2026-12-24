--[[ Every part of the clothes of a look with its triangles, and whether a piece is too heavy: lune run systems/hero_wear/tools/count surge ]]
local process = require("@lune/process")
local fs = require("@lune/fs")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local name = process.args[1] or "surge"
local look = table.clone(Loader.get("Systems.HeroWings.Palettes")[name])
look.pieces = {}
-- Clothes, and what the other houses made for the same set: hair, hat, wings, the thing in her hand.
local home: { [string]: string } = {}
for _, folder in fs.readDir("systems") do
	local root = "systems/" .. folder .. "/src/shared/Wear"
	if string.sub(folder, 1, 4) == "hero" and fs.isDir(root) then
		local system = string.gsub("_" .. folder, "_(%l)", string.upper)
		for _, slot in fs.readDir(root) do
			if table.find({ "aura", "awakening", "entrance", "trail", "steps" }, slot) then
				continue -- effects are not sewn
			end
			for _, file in if fs.isDir(root .. "/" .. slot) then fs.readDir(root .. "/" .. slot) else {} do
				local id = string.match(file, "^(%w+)%.luau$")
				local place = id and "Systems." .. system .. ".Wear." .. slot .. "." .. id
				if place and Loader.get(place).set == name then
					home[slot .. "/" .. id :: string] = place
					table.insert(look.pieces, slot .. "/" .. id)
				end
			end
		end
	end
end
-- What the specs allow (systems/hero/tests/Pieces.luau): cloth and ink, near; from afar three tenths of it.
local MOST = {
	top = 5500,
	bottom = 4500,
	shoes = 3500,
	gloves = 1800,
	neck = 2400,
	hat = 4000,
	hair = 10000,
	wings = 7000,
	hand = 3400,
}
local function of(path: string): any
	return Loader.get(home[path])
end
for _, far in { false, true } do
	local start = os.clock()
	local hero = Wear.dress(look, of, far)
	print(
		string.format(
			"%s: %d triangles, %.2f s",
			if far then "far" else "near",
			hero.triangles,
			os.clock() - start
		)
	)
	for _, why in hero.failed or {} do
		print("  FAILED " .. why)
	end
	local sums, order, whole = {}, {}, {}
	for _, one in hero.pieces do
		local key = tostring(one.piece) .. " " .. one.name
		if not sums[key] then
			sums[key] = { 0, 0 }
			table.insert(order, key)
		end
		sums[key][1] += one.triangles
		sums[key][2] += one.ink
		if one.piece then
			whole[one.piece] = (whole[one.piece] or 0) + one.triangles + one.ink
		end
	end
	for _, key in order do
		print(string.format("  %-34s %5d + %5d ink", key, sums[key][1], sums[key][2]))
	end
	for _, path in look.pieces do
		local slot, id = string.match(path, "^(%w+)/(%w+)$")
		local most = (MOST[slot] or 2400) * (if far then 0.3 else 1)
		local sum = whole[id] or whole[path] or 0
		print(string.format("  %-34s %5d of %d%s", path, sum, most, if sum > most then "   TOO MANY" else ""))
	end
end
