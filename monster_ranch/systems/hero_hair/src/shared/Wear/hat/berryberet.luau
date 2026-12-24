--!native
-- A ripe strawberry, worn as a painter would wear it: pulled down over one ear.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Cap = require(Build.Cap)
local Painted = require(Build.Painted)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

local ACTS = {
	{ "hat", V(0, 0.4, 0.1), Act.loose({ much = 0.5 }) },
	{
		-- Ripe and soft: what stands above the band wobbles after her.
		"puff",
		V(0.1, 0.8, 0.12),
		function(s, own)
			local x =
				Act.spring(own, "x", math.clamp(s.jolt.X * 0.06 - s.turn * 0.05, -15, 15), 10, 0.14, s.dt)
			local z =
				Act.spring(own, "z", math.clamp(s.jolt.Z * 0.06 + s.air.Z * 0.22, -15, 15), 10, 0.14, s.dt)
			local y = Act.spring(own, "y", math.clamp(s.jolt.Y * 0.0016, -0.16, 0.16), 14, 0.16, s.dt)
			local bounce = s.lift * 0.09 * math.abs(math.sin(s.time * 9))
			return CFrame.new(0, y + bounce, 0)
				* CFrame.Angles(math.rad(z + 1.2 * math.sin(s.time * 1.7)), 0, math.rad(x))
		end,
		"hat",
	},
}
local function above(_: number, b: number): number
	return Act.soft((b - 0.62) / 0.75)
end

return {
	id = "berryberet",
	slot = "hat",
	name = "Strawberry Beret",
	tier = 2,
	channels = {},
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local mix = w.Colour.mix
		local red, deep, light = 0xF23B50, 0xB81E4C, 0xFF9AA0
		local seed, green, moss = 0xFFE07A, 0x6CC04A, 0x3A8A48
		-- Puffed, and heavier on her right.
		local hood = w.Field.egg(0, 0.4, 0.1, 1.46, 1.1, 1.44) -- what holds it: the band lies on this
		local form = w.Field.join(
			0.42,
			hood,
			w.Field.put(
				w.Field.egg(0, 0, 0, 1.92, 0.8, 1.82),
				CFrame.new(0.2, 1.2, 0.16) * CFrame.Angles(0, 0, math.rad(-12))
			)
		)
		local function line(turn: number): number
			local a = math.rad(turn)
			return 0.44 + 0.2 * math.cos(a) - 0.12 * math.sin(a)
		end
		Cap.press(w, form, line, 0.3, 0.08)
		-- Seeds in rows, every second row between those of the first; seen from the top of the berry.
		local pole = V(0.36, 1.99, 0.12)
		local axis = V(0.2, 0.97, 0.06).Unit
		local side = axis:Cross(V(0, 0, -1)).Unit
		local ahead = side:Cross(axis).Unit
		local middle = pole - axis * 0.95
		local function seeds(a: number, b: number, c: number): number
			local p = V(a, b, c) - middle
			local y = p:Dot(axis)
			local x, z = p:Dot(side), p:Dot(ahead)
			local flat = math.sqrt(x * x + z * z)
			local e = math.deg(math.atan2(y * 1.7, flat)) -- 90 at the leaves
			if e > 66 or e < -24 then
				return -1
			end
			local row = math.floor((e + 24) / 18)
			local high = (e + 24) % 18 - 9
			local many = math.max(5, math.floor(16 * math.cos(math.rad(math.max(row * 18 - 15, 0))) + 0.5))
			local t = (math.deg(math.atan2(x, z)) / 360 * many + (row % 2) * 0.5) % 1 - 0.5
			local u, v = t * 2 * math.pi * flat / many, high / 57 * 1.5
			-- A drop: pointed above, round below.
			return 0.058 - math.sqrt((u * (1.45 + 9 * math.max(v, 0))) ^ 2 + (v * 0.62) ^ 2)
		end
		Cap.shell(w, {
			bind = act.with("puff", above),
			form = form,
			line = line,
			colour = red,
			rows = 13,
			step = 10,
			shapes = {
				{
					field = function(a, b, c)
						return (0.5 * (a - 0.3) - 0.66 * (b - 1) + 0.3 * c - 0.76) * 0.8
					end,
					colour = deep,
				},
				{
					-- Two lights, as on something wet.
					field = function(a, b, c)
						local x, y = a + 0.62, b - 1.42 - 0.3 * (a + 0.62)
						local one = 0.21 - math.sqrt(x * x * 0.26 + y * y * 3.4)
						local x2, y2 = a + 1.2, b - 1.1
						return if c > 0.1 then -1 else math.max(one, 0.075 - math.sqrt(x2 * x2 + y2 * y2))
					end,
					colour = light,
				},
				{
					field = function(a, b, c)
						return seeds(a, b - 0.022, c) + 0.012
					end,
					colour = deep,
				},
				{ field = seeds, colour = seed },
			},
		})
		Cap.roll(w, {
			form = hood,
			line = line,
			high = 0.13,
			lift = 0.085,
			up = 0.05,
			colour = mix(red, 0xD02848, 0.5),
			shade = deep,
		})
		-- Leaves around the stem: each is bent down at its tip.
		local place = CFrame.fromMatrix(pole, side, axis, side:Cross(axis))
		local leaves = w.Shape.new()
		local outline = Small.smooth({
			{ 0, -0.06, true },
			{ 0.17, 0.2 },
			{ 0.16, 0.46 },
			{ 0, 0.82, true },
			{ -0.16, 0.46 },
			{ -0.17, 0.2 },
		}, 2)
		for i = 0, 4 do
			local leaf =
				Small.plate(w, outline, { rings = 2, thick = 0.09, middle = { 0, 0.32 }, colour = green })
			w.Cut.split(leaf, function(x, y)
				return 0.016 - math.abs(x) - math.max(y - 0.62, 0) - math.max(0.04 - y, 0)
			end, moss)
			w.Cut.split(leaf, function(x, y, _, _, _, nz)
				return if nz > 0.4 then 1 else x - 0.018 + 0 * y
			end, mix(green, moss, 0.5))
			-- Its tip goes down with the berry.
			local bent = w.Shape.new():Add(leaf, CFrame.identity)
			bent.rules = leaf.rules -- (they ask across and up, and only the depth is bent)
			for k = 1, #bent.x do
				local y = math.max(bent.y[k], 0)
				bent.z[k] += 0.42 * y * y - 0.05
			end
			bent:Touch()
			leaves:Add(bent, CFrame.Angles(0, math.rad(72 * i + 20), 0) * CFrame.Angles(math.rad(-90), 0, 0))
		end
		local own = Small.at(w, V(0, 0, 0), place)
		own.name, own.finish, own.tones, own.line, own.far = "leaves", "matt", false, 0.026, true
		own.bind = act.puff
		w:Put(leaves, own)
		local stem = Small.at(w, V(0, 0, 0), place)
		stem.name, stem.finish, stem.tones, stem.line, stem.far = "stem", "matt", false, 0.024, false
		stem.bind = act.puff
		w:Put((Tube.make(w, {
			path = { V(0, -0.02, 0), V(0, 0.2, 0), V(-0.08, 0.38, 0), V(-0.26, 0.46, 0) },
			wide = { 0.1, 0.065, 0.06, 0.075 },
			sides = 7,
			rings = 7,
			blunt = true,
			colour = mix(green, moss, 0.35),
		})), stem)
	end,
}
