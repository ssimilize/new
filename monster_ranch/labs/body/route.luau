-- The ways of labs/play/scenes (ride, road, giant, toys) without Studio: does the thumb get there, how long does it take, what is in the way?
-- lune run labs/body/route [ride|road|giant|toys]
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Things, Ground = Loader.get("Systems.Land.Things"), Loader.get("Systems.Land.Ground")
local Solids, Motion = Loader.get("Systems.Mount.Solids"), Loader.get("Systems.Mount.Motion")
local solids = Solids.new()
for index, row in Things.of("toon") do
	local shape = Solids.Shape(row.recipe)
	if shape and math.abs(row.pitch or 0) < 0.35 and math.abs(row.roll or 0) < 0.35 then
		local place = Things.place(row, 1)
		local _, yaw = place:ToOrientation()
		local scale = row.scale or 1
		solids:Set(
			row.key or "toon" .. index,
			row.recipe,
			place.X,
			place.Y + shape.foot * scale,
			place.Z,
			yaw,
			scale,
			row
		)
	end
end
local world = { ground = Ground.Height }
for _, name in { "Floor", "Push", "Roof" } do
	world[string.lower(name)] = function(...)
		return solids[name](solids, ...)
	end
end
local me = Motion.new(-445, Ground.Height(-445, 330), 330, 0, 0)
local t = 0
-- to x, z; near; seconds at most; size; jumps at these seconds
local function to(
	name: string,
	x: number,
	z: number,
	near: number,
	most: number,
	size: number?,
	hops: { number }?
)
	if size then
		Motion.resize(me, size)
	end
	local s, bumps, i = 0, {}, 1
	while s < most do
		local dx, dz = x - me.x, z - me.z
		local far = math.sqrt(dx * dx + dz * dz)
		if far < near then
			break
		end
		local press = hops and hops[i] and s >= hops[i]
		if press then
			i += 1
		end
		for _, what in
			Motion.step(me, {
				x = dx / far,
				z = dz / far,
				press = press,
				hold = hops and i > 1 and s < (hops[i - 1] or 0) + 0.3,
			}, 1 / 60, world)
		do
			if what[1] == "bump" then
				bumps[what[2].recipe] = (bumps[what[2].recipe] or 0) + 1
			end
		end
		s += 1 / 60
	end
	t += s
	local text = ""
	for recipe, n in bumps do
		text ..= " " .. recipe .. " x" .. n
	end
	print(
		string.format(
			"%-10s %4.1f s  at %4.0f %4.0f %4.0f  %s%s  (%.1f s so far)",
			name,
			s,
			me.x,
			me.y,
			me.z,
			if s >= most then "NOT THERE" else "there",
			if text ~= "" then " bumped" .. text else "",
			t
		)
	)
end
local function from(x: number, z: number, size: number)
	me, t = Motion.new(x, Ground.Height(x, z), z, 0, size), 0
end
local Rules, Config = Loader.get("Content.Big"), Loader.get("Systems.Mount.Config")
-- A finger on the thing nearest to that place: this size. Whoever stands on it is thrown, as Mount does it (thingSized).
local sizes: { [any]: number } = {}
local function slide(recipe: string, x: number, z: number, size: number)
	local thing, near = nil :: any, 30
	solids:Near(x, z, 30, function(one)
		local far = math.sqrt((one.x - x) ^ 2 + (one.z - z) ^ 2)
		if one.recipe == recipe and far < near then
			thing, near = one, far
		end
	end)
	local row = thing.tag
	local was = sizes[row] or row.natural
	sizes[row] = size
	local on = me.on and me.on.id == thing.id
	solids:Set(
		thing.id,
		recipe,
		thing.x,
		thing.y,
		thing.z,
		thing.yaw or 0,
		(row.scale or 1) * Rules.SIZES[size + 1].studs / Rules.SIZES[row.natural + 1].studs,
		row
	)
	if on then
		Motion.fling(me, Config.FLING * (if size < was then was - size else (size - was) * 0.8))
	end
	print(
		string.format(
			"%s is %d now, %.0f high%s",
			recipe,
			size,
			solids:Get(thing.id).tall,
			if on then ", and throws her" else ""
		)
	)
end
-- so many seconds with the thumb there; says where she was highest and where she is
local function go(name: string, seconds: number, x: number, z: number, press: boolean?)
	local top, bumps = me.y, ""
	for i = 1, seconds * 60 do
		local dx, dz = x - me.x, z - me.z
		local far = math.max(math.sqrt(dx * dx + dz * dz), 1e-3)
		local much = math.min(far / 2, 1)
		for _, what in
			Motion.step(
				me,
				{
					x = dx / far * much,
					z = dz / far * much,
					press = press and i == 1,
					hold = press and i < 20,
				},
				1 / 60,
				world
			)
		do
			if what[1] == "bump" or what[1] == "land" or what[1] == "bounce" then
				local thing = what[1] == "bump" and what[2] or what[3]
				if type(thing) == "table" and thing.recipe and not string.find(bumps, thing.recipe) then
					bumps ..= " " .. what[1] .. " " .. thing.recipe
				end
			end
		end
		top = math.max(top, me.y)
	end
	t += seconds
	print(
		string.format(
			"%-10s %.1f s  at %.0f %.0f %.0f, highest %.0f, on %s%s",
			name,
			seconds,
			me.x,
			me.y,
			me.z,
			top,
			me.on and me.on.recipe or (if me.air then "air" else "ground"),
			bumps
		)
	)
end
local WAYS: { [string]: () -> () } = {
	ride = function()
		from(-445, 330, 0)
		to("kitten", -445, 245, 6, 6, 0, { 1.2, 2.6 })
		to("horse", -442, 150, 10, 7, 1, { 1.2 })
		to("curve", -385, 105, 10, 7, nil, { 0.9 })
		to("curve", -425, 20, 10, 7)
		to("house", -445, -20, 10, 5, 2)
		to("hill", -250, 60, 20, 6, 3)
		to("back", -398, -18, 7, 8)
	end,
	road = function() -- shot 3
		from(14, -470, 0)
		to("kitten", 14, -455, 3, 3)
		to("horse", 15, -400, 9, 5, 1)
		to("curve", -120, -375, 12, 6)
		to("curve", -250, -350, 12, 6, nil, { 0.8 })
	end,
	toys = function() -- shot 6
		from(-316, -276, 0)
		slide("toon/decor_bouncer", -326, -263, 0)
		go("near", 0.6, -323, -267)
		go("up", 0.8, -326, -263, true)
		go("stand", 0.4, -326, -263)
		slide("toon/decor_bouncer", -326, -263, 2)
		go("fly", 1, -340, -238)
		go("fly", 1, -352, -214)
		go("fly", 1, -360, -200)
		go("fly", 1, -360, -200)
	end,
	giant = function() -- shot 10
		from(-150, -420, 3)
		to("village", -290, -330, 20, 9)
		to("through", -375, -310, 20, 9)
		to("road", -440, -100, 25, 12)
		to("gate", -600, 0, 25, 12)
	end,
}
WAYS[process.args[1] or "ride"]()
