-- For glance.py: what stands and lies around the eyes of a views file.  lune run systems/land/tools/glance/glance -- views.txt out.json reach
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local Loader = require("../../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local args = {}
for _, a in process.args do
	if a ~= "--" then
		table.insert(args, a)
	end
end
local REACH = tonumber(args[3]) or 420
local get = Loader.get
local Lands = get("Content.Lands")
local Ground, Things, Drawn, Palette =
	get("Systems.Land.Ground"),
	get("Systems.Land.Things"),
	get("Systems.Land.Drawn"),
	get("Systems.Land.Palette")
local Recipes = get("Packages.Craft.Recipes")
local Hem, Sampler = get("Systems.Land.Hem"), get("Systems.Land.Sampler")
local function hex(c)
	return math.round(c.R * 255) * 65536 + math.round(c.G * 255) * 256 + math.round(c.B * 255)
end
local round = math.round
local views, used = {}, {}
for line in string.gmatch(fs.readFile(args[1]), "[^\r\n]+") do
	local w = string.split(line, " ")
	if #w >= 7 then
		local n = {}
		for i = 2, 8 do
			n[i - 1] = tonumber(w[i]) or 60
		end
		for _, i in { 3, 6 } do -- +2 = so much over the ground there
			if string.sub(w[i + 1], 1, 1) == "+" then
				n[i] += Ground.Height(n[i - 2], n[i - 1])
			end
		end
		local v = {
			name = w[1],
			eye = { n[1], n[3], n[2] },
			to = { n[4], n[6], n[5] },
			fov = n[7],
			things = {},
			ground = {},
		}
		local ex, ez = n[1], n[2]
		local ax, az = n[4] - ex, n[5] - ez
		local long = math.sqrt(ax * ax + az * az)
		ax, az = ax / long, az / long
		local half = math.rad(n[7]) * 0.95 + 0.12
		local function seen(x, z, r)
			local dx, dz = x - ex, z - ez
			local d = math.sqrt(dx * dx + dz * dz)
			return d < r + 20 or math.acos(math.clamp((dx * ax + dz * az) / d, -1, 1)) < half + math.atan(
				r / d
			),
				d
		end
		local function take(row)
			local f = 1
			local at = Things.place(row, f)
			local size = math.max((row.on or row).wide, (row.on or row).tall)
			local ok, d = seen(at.X, at.Z, size)
			if ok and (d < REACH and size / d > 0.012 or size / d > 0.06) then
				used[row.recipe] = true
				local a = { at:GetComponents() }
				for i, k in a do
					a[i] = round(k * 10000) / 10000
				end
				table.insert(v.things, { row.recipe, a, row.scale * f, row.colour and hex(row.colour) or -1 })
			end
		end
		for _, land in Lands.List do
			if
				Lands.open(land.id)
				and math.abs(ex - land.x) < 650 + REACH
				and math.abs(ez - land.z) < 650 + REACH
			then
				for _, row in Things.of(land.id) do
					take(row)
				end
			end
		end
		for _, row in Things.seams() do
			take(row)
		end
		for _, row in Things.presents() do
			take(row)
		end
		-- the ground: fine near, coarse far
		local function grid(x0, z0, cells, step, skip)
			local g = { x = x0, z = z0, n = cells, step = step, h = {}, c = {} }
			for i = 0, cells do
				for j = 0, cells do
					local x, z = x0 + i * step, z0 + j * step
					local h, road = Ground.Fine(x, z)
					table.insert(g.h, round(h * 100) / 100)
					local slope = math.max(
						math.abs((Ground.Fine(x + 4, z)) - h),
						math.abs((Ground.Fine(x, z + 4)) - h)
					) / 4
					table.insert(g.c, hex(Palette.Slots[Ground.Look(x, z, h, slope, road)][3]))
				end
			end
			g.skip = skip
			table.insert(v.ground, g)
		end
		local N = 60
		local s = 4
		local cx, cz = math.floor((ex + ax * 90) / 16) * 16 + 2, math.floor((ez + az * 90) / 16) * 16 + 2
		grid(cx - N * s / 2 * 1.2, cz - N * s / 2 * 1.2, 72, s)
		grid(cx - 16 * 44, cz - 16 * 44, 88, 16, { cx - 136, cz - 136, 272 })
		-- the drawn ground
		v.tiles = {}
		local S = Drawn.SIZE
		for tx = math.floor((ex - 180) / S), math.floor((ex + 180) / S) do
			for tz = math.floor((ez - 180) / S), math.floor((ez + 180) / S) do
				if seen((tx + 0.5) * S, (tz + 0.5) * S, S * 0.75) then
					local tile = Drawn.tile(tx, tz)
					if tile then
						local t = { x = (tx + 0.5) * S + 2, z = (tz + 0.5) * S + 2, p = {}, c = {}, f = {} }
						for i, p in tile.places do
							for _, k in { p.X, p.Y, p.Z } do
								table.insert(t.p, round(k * 100) / 100)
							end
							t.c[i] = hex(tile.paints[i])
						end
						for _, f in tile.faces do
							for k = 1, 3 do
								table.insert(t.f, f[k])
							end
						end
						table.insert(v.tiles, t)
					end
				end
			end
		end
		-- the pictures on the fold: with "sewn" as the fourth word a third of them are done
		local land = Hem.land()
		if land and (Hem.near(land, n[1], n[3])) < 700 then
			local blocks = Hem.blank()
			if args[4] == "sewn" then
				local colours = {}
				for i = 1, 600 do
					colours[i] = (i // 7 * 5 + i // 3) % #Hem.THREADS + 1
				end
				Hem.sew(blocks, 0, colours)
			end
			for block, text in blocks do
				local it, middle = Sampler.mesh(land, block, text, true)
				local t = { x = middle.X, z = middle.Z, p = {}, c = {}, f = {} }
				for i, p in it.places do
					for _, k in { p.X, p.Y + middle.Y, p.Z } do
						table.insert(t.p, round(k * 100) / 100)
					end
					t.c[i] = hex(it.paints[i])
				end
				for _, f in it.faces do
					for k = 1, 3 do
						table.insert(t.f, f[k])
					end
				end
				table.insert(v.tiles, t)
			end
		end
		table.insert(views, v)
	end
end
local kit = {}
for _, entry in Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems) do
	local full = entry.name
	if used[full] then
		local ok, made = pcall(Recipes.compute, entry)
		if not ok then
			print("BAD", full, made)
		end
		if ok then
			local pieces = {}
			for _, one in made.pieces do
				local s = one.shape
				local x, y, z, c = {}, {}, {}, {}
				for i = 1, #s.x do
					x[i], y[i], z[i] =
						round(s.x[i] * 100) / 100, round(s.y[i] * 100) / 100, round(s.z[i] * 100) / 100
				end
				for i, k in s.c do
					c[i] = if type(k) == "number" then k else 0
				end
				table.insert(pieces, {
					x = x,
					y = y,
					z = z,
					f = s.f,
					c = c,
					glow = one.light or one.material == "Neon" or nil,
					clear = one.transparency,
				})
			end
			kit[full] = pieces
		end
	end
end
fs.writeFile(args[2], serde.encode("json", { views = views, kit = kit }))
