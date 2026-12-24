--[[
	Every part of the clothes of a look with its triangles, and whether a piece is too heavy: lune run systems/hero_wear/tools/count surge
	It also names two mistakes that no spec sees and every picture shows: a closed shape that is turned inside out (its ink
	covers it, it looks black), and a place (`at`) without the joint it belongs to (`on`): the kit passes over it, and the
	part lies at her feet. And shoes that reach past the middle.
]]
local process = require("@lune/process")
local fs = require("@lune/fs")
local Loader = require("../../../scripts/runtime/Loader")
local roblox = require("@lune/roblox")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local name = process.args[1] or "surge"
-- (Pieces without a set are counted by their own names: ... count weathercrown raincape)
local PALETTES = Loader.get("Systems.HeroWings.Palettes")
local look = table.clone(PALETTES[name] or PALETTES.stillwet)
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
				if place and (Loader.get(place).set == name or table.find(process.args, id)) then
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
local wrong: { [string]: boolean } = {}
local function turned(shape: any): boolean
	-- A closed surface has as much of itself looking one way as the other; then the sign of what it holds is certain. One
	-- with an open end tells it as well, when it holds much.
	local x, y, z, f = shape.x, shape.y, shape.z, shape.f
	local sx, sy, sz, area, whole = 0, 0, 0, 0, 0
	local mx, my, mz, many = 0, 0, 0, math.max(1, #x)
	for i = 1, #x do
		mx, my, mz = mx + x[i] / many, my + y[i] / many, mz + z[i] / many
	end
	for i = 1, #f, 3 do
		local a, b, c = f[i], f[i + 1], f[i + 2]
		local ux, uy, uz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
		local vx, vy, vz = x[c] - x[a], y[c] - y[a], z[c] - z[a]
		local nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
		sx, sy, sz = sx + nx, sy + ny, sz + nz
		area += math.sqrt(nx * nx + ny * ny + nz * nz)
		whole += (x[a] - mx) * nx + (y[a] - my) * ny + (z[a] - mz) * nz
	end
	local even = math.sqrt(sx * sx + sy * sy + sz * sz) < area * 0.03
	return whole < (if even then -0.0004 else -0.045) * area ^ 1.5
end
local Worker = getmetatable(Wear.new(look.colours) :: any).__index
local put = Worker.Put
Worker.Put = function(self: any, shape: any, options: any): any
	local o = options or {}
	local name = tostring(self.piece) .. " " .. tostring(o.name)
	if o.at and not o.on then
		wrong[name .. ": `at` without `on`"] = true
	end
	if o.finish ~= "clear" and o.finish ~= "glass" and turned(shape) then
		wrong[name .. ": inside out"] = true
	end
	if o.on == "leg" and not o.side and type(o.bind) == "function" then
		-- (Foot.bind tells the leg by x: what lies past the middle goes with the other foot and is drawn out into a black band.)
		local at = self.Figure.bind("righthip") * (o.at or CFrame.identity)
		local least, line = 9, if type(o.line) == "number" then o.line elseif o.line == false then 0 else 0.03
		for i = 1, #shape.x do
			least = math.min(least, (at * Vector3.new(shape.x[i], shape.y[i], shape.z[i])).X)
		end
		if least - line < 0.002 then
			wrong[string.format(
				"%s: %.3f past the middle, that part goes with the other leg",
				name,
				line - least
			)] =
				true
		end
	end
	return put(self, shape, options)
end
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
	-- A joint that does not exist (hips): the specs do not see it, and in the game she cannot be shown at all.
	for _, chain in hero.chains do
		if not chain.above then
			wrong[tostring(chain.name) .. " hangs on " .. tostring(chain.joint) .. ", there is no such joint"] =
				true
		end
	end
	for _, why in hero.failed or {} do
		print("  FAILED " .. why)
	end
	if not far then
		-- Its cloth is painted later, and a colour that is missing shows only then.
		for name, sheet in hero.sheets or {} do
			local good, why = pcall(function()
				sheet:Paint(function(value: number)
					return value // 65536 / 255, value // 256 % 256 / 255, value % 256 / 255
				end, function() end)
			end)
			if not good then
				print("  FAILED sheet " .. name .. ": " .. tostring(why))
			end
		end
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
for why in wrong do
	print("  WRONG " .. why)
end
