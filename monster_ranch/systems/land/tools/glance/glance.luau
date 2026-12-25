-- For glance.py: what stands and lies around the eyes of a views file.  lune run systems/land/tools/glance/glance -- views.txt out.json reach
local fs = require("@lune/fs")
local process = require("@lune/process")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local Loader = require("../../../../scripts/runtime/Loader")
local FixedCFrame = require("../../../../scripts/runtime/FixedCFrame")
local Vector3, CFrame = (require("@lune/roblox") :: any).Vector3, FixedCFrame :: any
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local args = {}
for _, a in process.args do
	if a ~= "--" then
		table.insert(args, a)
	end
end
local REACH = tonumber(args[3]) or 420
local get = Loader.get
local Ripple = get("Systems.Land.Ripple")
local Lands = get("Content.Lands")
local Ground, Things, Drawn, Palette =
	get("Systems.Land.Ground"),
	get("Systems.Land.Things"),
	get("Systems.Land.Drawn"),
	get("Systems.Land.Palette")
local Snow = get("Systems.Land.Snow")
local Recipes = get("Packages.Craft.Recipes")
local Hem, Sampler = get("Systems.Land.Hem"), get("Systems.Land.Sampler")
local function hex(c)
	return math.round(c.R * 255) * 65536 + math.round(c.G * 255) * 256 + math.round(c.B * 255)
end
local round = math.round
-- What a module of the client sets down: the real source, a kit that only writes it down, and a purse that is never empty.
local up = {}
local fake = {
	Prefs = {
		Quality = function()
			return 3
		end,
	},
	World = {
		Kit = {
			Put = function(_, name, at, options)
				local thing = { name = name, at = at, scale = options.scale }
				function thing:PivotTo(to)
					self.at = to
				end
				function thing:GetPivot()
					return self.at
				end
				up[thing] = true
				return thing
			end,
			Drop = function(_, thing)
				up[thing] = nil
			end,
			Expect = function()
				return true
			end,
		},
	},
}
local function client(name)
	local env = {
		game = Loader.game,
		require = Loader.require,
		script = { Parent = {} },
		Vector3 = Vector3,
		CFrame = CFrame,
		Instance = {
			new = function()
				return {}
			end,
		},
	}
	local source = fs.readFile("systems/land/src/client/" .. name .. ".luau")
	source = string.gsub(source, "require%(script%.Parent%.Roof%)", "{ floor = function() return false end }")
	source = string.gsub(source, "require%(script%.Parent%.Mesh%)", "{}")
	source = string.gsub(
		source,
		'require%(game:GetService%("Players"%)[^\n]+Cover%)',
		"{ Work = function() return function() return true end end }"
	)
	return luau.load(luau.compile(source), { debugName = name, environment = env })()
end
-- The grass around the eye, out of her way.
local function meadow(eye, her)
	table.clear(up)
	local grass = client("Grass").new(fake)
	for _ = 1, 240 do
		grass:Step(eye, 1 / 30, her)
	end
	if her then -- what lies around the feet of a kitten
		local litter = client("Litter").new(fake)
		for _ = 1, 3 do
			litter:Step(Vector3.new(her.X, Ground.Floor(her.X, her.Z), her.Z), 0, 2)
		end
	end
	return up
end
-- The heaps of a snowfall around the eye; she has come from behind it and stands where one looks (her).
local function heaps(eye, her, fallen, tall)
	table.clear(up)
	local snow = client("Snow").new(fake)
	local r = math.max(1, tall * 0.34)
	local ax, az = her.X - eye.X, her.Z - eye.Z
	for i = 0, 90 do
		local k = math.min(1, i / 60) * 1.5 - 0.5
		local bow = math.sin(k * 3) * tall
		local x, z = eye.X + ax * k - az * bow * 0.06, eye.Z + az * k + ax * bow * 0.06
		snow._deep, snow._busy = fallen, true
		snow._puffs = math.huge
		snow:Step(eye, { { x = x, z = z, r = r } }, fallen, 1 / 30)
	end
	return up
end
-- The dog of Toon Meadows as he sleeps, or as somebody leans on him from there, or as he stands (what lies on his back does not go with him).
local function hound(lean, stands)
	table.clear(up)
	local Dog = get("Systems.Land.Dog")
	Dog.Leant = nil
	Dog.set(5)
	local it = client("Hound").new(fake)
	Dog.Leant = lean and { at = 0, x = tonumber(lean[1]), z = tonumber(lean[2]) }
	Dog.Force = if stands then 300 else nil
	Dog.set(5)
	it:Step(5, 5, Vector3.new(0, 5000, 0))
	Dog.Leant, Dog.Force = nil, nil
	Dog.set(5)
	return up
end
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
			her = if table.find(w, "her") then { n[4], n[6], n[5] } else nil,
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
			if row.lost then
				return -- the dog lies on it
			end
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
		local function set(things)
			for thing in things do
				used[thing.name] = true
				local a = { thing.at:GetComponents() }
				for i, k in a do
					a[i] = round(k * 10000) / 10000
				end
				table.insert(v.things, { thing.name, a, thing.scale or 1, -1 })
			end
		end
		if v.her or table.find(w, "grass") then -- "her": what one looks at is a kitten, and the grass makes way
			local her = v.her and Vector3.new(n[4], n[6], n[5])
			set(meadow(Vector3.new(n[1], n[3], n[2]), her))
		end
		if ex * ex + ez * ez < 1500 * 1500 then
			local lean = string.match(line, "lean(%S+)") -- lean-1,0 = from the west
			set(hound(lean and string.split(lean, ","), table.find(w, "stands") ~= nil))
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
		local reach = if args[5] == "near" then { 230, 0, 0 } else { 150, 380, 900 } -- as the client lays them at middle quality
		local function lay(tile: any, x: number, z: number)
			local t = { x = x, z = z, p = {}, c = {}, f = {} }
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
		if v.eye[2] < 26 then -- as client/Ripples lays them, both turns at once
			local rx, rz = Ripple.under(ex, ez)
			lay(Ripple.sheet(1), rx, rz)
			lay(Ripple.sheet(2), rx, rz)
		end
		Drawn.around(ex, ez, reach[1], reach[2], reach[3], function(grain, tx, tz, _, open)
			local size = S * grain
			if open or not seen((tx + 0.5) * size, (tz + 0.5) * size, size * 0.75) then
				return
			end
			local both = Drawn.tile(tx, tz, nil, grain)
			local all = {}
			if both then
				if #both.faces > 0 then
					table.insert(all, both)
				end
				if both.sewn then
					table.insert(all, both.sewn)
				end
				for _, one in both.foam or {} do
					table.insert(all, one)
				end
			end
			for _, tile in all do
				lay(tile, (tx + 0.5) * size + 2, (tz + 0.5) * size + 2)
			end
		end)
		-- "snow0.7": so much of it has fallen (shared/Snow), as client/Snow lays it
		local fallen = tonumber(string.match(line, "snow(%S+)"))
		if fallen then
			local size = Snow.SIZE
			local tall = tonumber(string.match(line, "tall(%S+)")) or 8
			set(heaps(Vector3.new(n[1], n[3], n[2]), Vector3.new(n[4], n[6], n[5]), fallen, tall))
			for tx = math.floor((ex - 620) / size), math.floor((ex + 620) / size) do
				for tz = math.floor((ez - 620) / size), math.floor((ez + 620) / size) do
					local x, z = (tx + 0.5) * size, (tz + 0.5) * size
					local near = math.max(math.abs(x - ex), math.abs(z - ez)) < 190 + size / 2
					local tile = seen(x, z, size * 0.75)
						and Snow.tile(tx, tz, if near then 4 else 8, function() end)
					if tile then
						for i, p in tile.places do
							tile.places[i] = p - Vector3.new(0, Snow.RISE * (1 - fallen), 0)
						end
						lay(tile, x, z)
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
