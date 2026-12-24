-- The way of labs/play/scenes/ride.luau without Studio: does the thumb get there, how long does it take, what is in the way?
-- lune run labs/body/route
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
to("kitten", -445, 245, 6, 6, 0, { 1.2, 2.6 })
to("horse", -442, 150, 10, 7, 1, { 1.2 })
to("curve", -385, 105, 10, 7, nil, { 0.9 })
to("curve", -425, 20, 10, 7)
to("house", -445, -20, 10, 5, 2)
to("hill", -250, 60, 20, 6, 3)
to("back", -398, -18, 7, 8)
