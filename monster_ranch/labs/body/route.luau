-- The ways of labs/play/scenes (ride, road, giant) without Studio: does the thumb get there, how long does it take, what is in the way?
-- lune run labs/body/route [ride|road|giant]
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
	giant = function() -- shot 10
		from(-150, -420, 3)
		to("village", -290, -330, 20, 9)
		to("through", -375, -310, 20, 9)
		to("road", -440, -100, 25, 12)
		to("gate", -600, 0, 25, 12)
	end,
}
WAYS[process.args[1] or "ride"]()
