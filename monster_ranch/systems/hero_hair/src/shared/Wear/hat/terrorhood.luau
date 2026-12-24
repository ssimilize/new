--!native
-- A pyjama hood that is the head of a monster: felt teeth around the face, two sleepy eyes on top, soft plates down the back.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Hood = require(Build.Hood)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)

-- The monster is as tired as she is: every quarter of a minute a yawn that shuts its eyes.
local function yawn(s: any): number
	return if s.speed > 8 or s.lift > 0.2
		then 0
		else Act.keys(
			s.time % 15 - 8,
			{ { 0, 0 }, { 1, 1 }, { 2.3, 1.06 }, { 2.9, -0.12 }, { 3.1, 0.08 }, { 3.3, 0 } }
		)
end
local function fast(s: any): number
	return math.clamp((s.speed - 16) / 16, 0, 1)
end
local function startled(s: any): number
	local got = Act.felt(s, "star", "bump", "gift", "launch", "fright", "pet", "cross")
	return if got then Act.keys(got, { { 0, 0 }, { 0.07, 1 }, { 1.6, 0.8 }, { 2.2, 0 } }) else 0
end
local function eye(side: number): (any, any) -> CFrame
	return function(s, own)
		local open = 3 * math.sin(s.time * 0.7) - 17 * math.clamp(yawn(s), 0, 1)
		open += (19 - open) * math.max(fast(s), s.lift, startled(s))
		-- One lid is slower than the other.
		own[side] = (own[side] or open)
			+ (open - (own[side] or open)) * (1 - math.exp(-s.dt * (if side > 0 then 26 else 11)))
		return CFrame.Angles(math.rad(own[side]), 0, 0)
	end
end
-- The plates down its back: they breathe one after the other, stand up when it is startled, clatter in the wind.
local function plate(i: number): (any, any) -> CFrame
	return function(s)
		local wind = fast(s)
		return CFrame.Angles(
			math.rad(
				3 * math.sin(s.time * 1.5 - i * 0.9)
					- 13 * startled(s)
					+ wind * (14 + 6 * math.sin(s.time * 26 - i * 1.7))
					+ s.lift * 9 * math.sin(s.time * 8 - i * 1.2)
			),
			0,
			0
		)
	end
end

local ACTS = {
	{ "hat", V(0, 0, 0.1), Act.loose({ much = 0.5 }) },
	{
		"jaw",
		V(0, 0, 0.5),
		function(s)
			return CFrame.Angles(
				math.rad(10 * yawn(s) + fast(s) * (4 + 2.5 * math.sin(s.time * 27)) + 7 * s.lift),
				0,
				0
			)
		end,
		"hat",
	},
	{
		"chin",
		V(0, -0.1, 0.5),
		function(s)
			return CFrame.Angles(math.rad(-7 * yawn(s) - 3 * fast(s) - 4 * s.lift), 0, 0)
		end,
		"hat",
	},
	{ "right", V(0.74, 1.4, -0.56), eye(1), "jaw" },
	{ "left", V(-0.74, 1.4, -0.56), eye(-1), "jaw" },
	{ "plate1", V(0, 1.42, 0.5), plate(1), "hat" },
	{ "plate2", V(0, 0.8, 1.2), plate(2), "hat" },
	{ "plate3", V(0, -0.2, 1.4), plate(3), "hat" },
}
local function upper(_: number, b: number, c: number): number
	return Act.soft((b + 0.1) / 0.6) * Act.soft((0.55 - c) / 1)
end
local function lower(_: number, b: number, c: number): number
	return Act.soft((-0.2 - b) / 0.45) * Act.soft((0.45 - c) / 0.85)
end

return {
	id = "terrorhood",
	slot = "hat",
	name = "Sleepy Monster Hood",
	set = "tinyterror",
	tier = 3,
	channels = { "main", "second", "accent" },
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local c, head = w.colours, w.M.head
		-- A big round head with cheeks and a soft snout over her brow; widest beside her eyes, drawn in at the neck.
		local form = w.Field.join(
			0.34,
			w.Field.egg(0, 0.34, 0.12, 1.5, 1.18, 1.42),
			w.Field.egg(0, -0.17, 0.16, 1.72, 1.02, 1.42),
			w.Field.egg(0, 0.82, -0.62, 0.96, 0.44, 0.66)
		)
		Press(w, function(a, b, z)
			if z < -0.55 then
				-- The fringe makes room for the teeth.
				if b > 0.56 then
					return math.sqrt(a * a + b * b + z * z) - 1.13
				end
				-- Beside the cheeks it lies under the cloth.
				local off = math.deg(math.atan2(math.sqrt(a * a + (b + 0.08) ^ 2), 0.1 - z))
				return if off > 52 then form(a, b, z) + 0.16 else -1
			end
			return form(a, b, z) + 0.16
		end)
		local dusk = w.Colour.mix(c.main, 0x1C8A78, 0.42)
		local shape, rim = Hood.make(w, {
			form = form,
			from = { 0, -0.08, 0.1 },
			open = function(way)
				-- The upper jaw hangs over the brow, the cheeks stand far apart, the lower one holds the chin.
				local k = math.cos(math.rad(way))
				return if k > 0 then 69 - 31 * k ^ 1.4 else 69 - 15 * k * k
			end,
			columns = 28,
			rows = 8,
			lining = 0.34,
			thick = 0.14,
			colour = c.main,
			inner = w.Colour.mix(c.main, 0x14504E, 0.62),
		})
		w.Cut.split(shape, function(x, y, z, nx, ny)
			-- Folds of plush: shade below, and a dent where the cheek is sewn to the neck.
			local a, b = math.abs(x - head.X), y - head.Y
			local low = (-0.85 * ny - 0.22 * nx - 0.44) * 0.5
			local dent = 0.022
				- math.abs(a - 1.2 - 0.3 * math.sin((b + 1.1) * 2.1))
				- math.max(b + 0.34, 0)
				- math.max(-0.96 - b, 0)
			return math.max(low, if z > 0.2 then dent else -1)
		end, dusk)
		local bind: any = "neck"
		if not w.far then
			bind = w.Bind.mix(act.with("jaw", upper), act.chin, function(x, y, z)
				return lower(x - head.X, y - head.Y, z - head.Z)
			end)
		end
		w:Put(shape, {
			name = "hood",
			bind = bind,
			home = "neck",
			finish = "matt",
			line = 0.032,
			far = true,
		})
		-- Teeth of felt: little cushions, their points to the middle.
		local outline = Small.smooth({
			{ -0.12, 0.17 },
			{ -0.215, 0.05 },
			{ -0.185, -0.09 },
			{ -0.085, -0.225 },
			{ 0, -0.265 },
			{ 0.085, -0.225 },
			{ 0.185, -0.09 },
			{ 0.215, 0.05 },
			{ 0.12, 0.17 },
		}, 1)
		local tooth = Small.plate(w, outline, {
			rings = 2,
			middle = { 0, 0 },
			colour = c.second,
			back = false,
			front = function(s)
				return -0.19 * (1 - s ^ 2.2) ^ 0.5
			end,
		})
		local cream = w.Colour.mix(c.second, 0xC89A7A, 0.42)
		local WAYS = { -78, -52, -26, 0, 26, 52, 78, 106, 134, 158, 181, 204, 228, 256 }
		for i, way in WAYS do
			local at = rim(way, -0.05)
			local a = math.rad(way)
			local size = 1 + 0.1 * math.sin(i * 2.7)
			local own = w.Shape.new():Place(tooth, size, w.Shape.components(CFrame.identity))
			-- Shade on the side that looks down, wherever that is after the turn.
			w.Cut.split(own, function(x, y)
				return -(y * math.cos(a) - x * math.sin(a)) - 0.4 * (x * math.cos(a) + y * math.sin(a)) - 0.1
			end, cream)
			local place = Small.at(
				w,
				at - head - V(math.sin(a), math.cos(a), 0) * 0.13,
				CFrame.Angles(0, 0, -a) * CFrame.Angles(math.rad(-14), 0, 0)
			)
			place.name, place.finish, place.tones, place.line = "teeth", "matt", false, 0.024
			place.bind = if way < 90 then act.jaw else act.chin
			w:Put(own, place)
		end
		-- The eyes: big soft balls, half asleep.
		local eye = Small.ball(w, 0.43, c.second, { sides = 13, rows = 8, front = 0.96 })
		w.Cut.split(eye, function(x, y, z)
			return if z > 0 then -0.2 else 0.215 - math.sqrt((x + 0.03) ^ 2 * 0.72 + (y - 0.02) ^ 2)
		end, 0x1C1626)
		-- The lid hangs over the upper half, lower outside; all behind is fur too.
		local function lid(x: number, y: number): number
			return y - 0.05 - 0.05 * math.cos(x * 4)
		end
		w.Cut.split(eye, function(x, y, z)
			return math.max(lid(x, y), z - 0.2)
		end, c.main)
		w.Cut.split(eye, function(x, y, z)
			return if z > 0.2 then -0.2 else 0.021 - math.abs(lid(x, y) + 0.01)
		end, w.Colour.mix(c.main, 0x10303A, 0.8))
		for s = -1, 1, 2 do
			local place = Small.at(
				w,
				V(0.74 * s, 1.4, -0.56),
				CFrame.Angles(math.rad(-4), math.rad(-9 * s), math.rad(-7 * s))
			)
			place.name, place.finish, place.line, place.far = "eye", "matt", 0.03, true
			place.bind = if s > 0 then act.right else act.left
			w:Put(eye, place)
		end
		-- Soft plates from the crown down the back: eggs of felt, a little pointed, each touching the next.
		local rows, many = {}, if w.far then 3 else 5
		for i = 0, many do
			local a = math.pi * (0.32 + 0.68 * i / many) -- what lies in the hood is left out
			local up = -math.cos(a)
			local r = math.max(0.5 * math.sin(a) * (1 - 0.2 * up), 0.004)
			rows[i + 1] = { 0.62 * up, r, r }
		end
		local one = w.Shape.new():Add(
			w.Loft.make(rows, {
				sides = if w.far then 7 else 10,
				colour = c.accent,
				crisp = 80,
				bottom = false,
				top = false,
			}),
			CFrame.identity
		)
		w.Cut.split(one, function(x, y)
			return -0.16 - x * 0.8 - y * 0.3
		end, w.Colour.mix(c.accent, 0xE0601C, 0.7))
		for i, plate in { { 72, 1 }, { 33, 1.02 }, { -5, 0.94 }, { -40, 0.72 } } do
			local e = math.rad(plate[1])
			local way = V(0, math.sin(e), math.cos(e))
			local r = 2
			for _ = 1, 40 do
				r -= form(0, way.Y * r, 0.1 + way.Z * r) * 0.8
			end
			-- It stands in the middle plane: its broad side looks to the side.
			local at = V(0, way.Y * (r + 0.14), 0.1 + way.Z * (r + 0.14))
			local place = Small.at(w, at, CFrame.fromMatrix(Vector3.zero, V(0, -way.Z, way.Y), way))
			place.name, place.finish, place.line, place.far = "plate", "matt", 0.03, i < 4
			place.bind = act["plate" .. math.min(i, 3)]
			w:Put(w.Shape.new():Place(one, plate[2], w.Shape.components(CFrame.identity)), place)
		end
	end,
}
