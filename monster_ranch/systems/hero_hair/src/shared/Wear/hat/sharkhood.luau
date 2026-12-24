--!native
-- A very soft shark, caught in the act: it has her head in its mouth and is pleased about it.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Cap = require(Build.Cap)
local Hood = require(Build.Hood)
local Painted = require(Build.Painted)
local Small = require(Build.Small)

-- A bite: it opens wide, snaps, chews once more. Degrees of its upper jaw, up is open.
local BITE = {
	{ 0, 0 },
	{ 0.2, 11 },
	{ 0.3, -15 },
	{ 0.42, -13 },
	{ 0.54, 5 },
	{ 0.64, -12 },
	{ 0.78, 2 },
	{ 0.88, -8 },
	{ 1.1, 0 },
}
local BURP = { { 1.7, 0 }, { 1.82, 14 }, { 2.05, 12 }, { 2.3, 0 } }

local function jaw(s: any, own: any): number
	local t = s.time
	local wide = 1.2 * math.sin(t * 1.7) + Act.keys(t % 8.6 - 5, BITE)
	local ate = Act.felt(s, "star", "ring", "gift", "love")
	if ate then
		wide = Act.keys(ate, BITE) * 1.15 + Act.keys(ate, BURP)
	end
	-- The dive blows its mouth open.
	local fast = math.clamp((s.speed - 24) / 14, 0, 1)
	wide += fast * (11 + 4 * math.sin(t * 31)) + s.lift * (15 + 2 * math.sin(t * 40))
	own.jaw = math.clamp(wide, -17, 19)
	return own.jaw
end

local ACTS = {
	{ "hat", Vector3.new(0, 0, 0.1), Act.loose({ much = 0.6 }) },
	{
		"jaw",
		Vector3.new(0, 0.02, 0.4),
		function(s, own)
			return CFrame.Angles(math.rad(jaw(s, own)), 0, 0)
		end,
		"hat",
	},
	{
		"chin",
		Vector3.new(0, -0.1, 0.4),
		function(_, own)
			return CFrame.Angles(math.rad(-0.5 * (own.jaw or 0)), 0, 0)
		end,
		"hat",
	},
	{
		-- It swims: the faster she goes, the faster.
		"tail",
		Vector3.new(0, -0.42, 1.36),
		function(s, own)
			own.swim = (own.swim or 0) + s.dt * (2.4 + 0.34 * s.speed)
			return CFrame.Angles(0, math.rad((16 + 8 * math.min(s.speed / 30, 1)) * math.sin(own.swim)), 0)
		end,
		"hat",
	},
	{
		"fin",
		Vector3.new(0, 1.62, 0.3),
		function(s, own)
			return CFrame.Angles(
				0,
				math.rad(5 * math.sin((own.swim or 0) + 1.2)),
				math.rad(math.clamp(s.turn * 0.12, -16, 16))
			)
		end,
		"hat",
	},
}
-- How much of a place belongs to the upper and to the lower jaw.
local function upper(_: number, b: number, c: number): number
	return Act.soft((b + 0.1) / 0.6) * Act.soft((0.5 - c) / 0.95)
end
local function lower(_: number, b: number, c: number): number
	return Act.soft((-0.2 - b) / 0.45) * Act.soft((0.4 - c) / 0.8)
end

return {
	id = "sharkhood",
	slot = "hat",
	name = "Shark Hood",
	tier = 3,
	channels = { "main" },
	live = require(Live.Bite),
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		w:Spot("jaw", "neck", w.M.head + Vector3.new(0, 0.1, -1.5))
		local mix = w.Colour.mix
		local head = w.M.head
		local cut = w.Cut.split
		local blue = mix(w.colours.main, 0x74B0E4, 0.45)
		local deep, pale = mix(blue, 0x2E3E8C, 0.42), 0xF6F4FF
		local dusk = 0xC9C4EC
		local gum, ink = 0xF0708A, 0x26223E
		local form = w.Field.join(
			0.4,
			w.Field.egg(0, 0.42, 0.16, 1.56, 1.42, 1.5),
			w.Field.egg(0, -0.16, 0.16, 1.5, 0.94, 1.34),
			-- The snout.
			w.Field.egg(0, 1.12, -0.86, 1.06, 0.52, 1.02)
		)
		local function open(way: number): number
			local k = math.cos(math.rad(way))
			return if k > 0 then 58 - 17 * k ^ 1.4 else 58 - 2 * k * k
		end
		local from = { 0, -0.02, 0.1 }
		Hood.press(w, { form = form, from = from, open = open, room = 1.18 })
		local shape, rim = Hood.make(w, {
			form = form,
			from = from,
			open = open,
			columns = 34,
			rows = 10,
			lining = 0.3,
			thick = 0.16,
			colour = blue,
			inner = mix(gum, 0x7A1E4C, 0.45),
		})
		local function place(x: number, y: number, z: number): (number, number, number)
			return x - head.X, y - head.Y, z - head.Z
		end
		-- Shade on the back, before the belly goes over it.
		cut(shape, function(x, y, z)
			local a, b, c = place(x, y, z)
			return (0.62 * a - 0.5 * (b - 0.4) + 0.3 * c - 0.98) * 0.8
		end, deep)
		-- Cream from the lips down, its border in one long wave to the neck.
		local function belly(x: number, y: number, z: number): number
			local a, b, c = place(x, y, z)
			local border = 0.98 - 0.62 * math.clamp((c + 1.5) / 1.6, 0, 1) - 0.3 * math.clamp(c / 1.5, 0, 1)
			border += 0.05 * math.sin(c * 4.4)
			return (border - b) * 0.8 + 0 * a
		end
		cut(shape, belly, pale)
		cut(shape, function(x, y, z)
			local a, b, c = place(x, y, z)
			return math.min(belly(x, y, z), (0.42 * a - 0.72 * b + 0.3 * c - 0.78) * 0.8)
		end, dusk)
		cut(shape, function(x, y, z)
			return math.min(0.016 - math.abs(belly(x, y, z)), 1)
		end, mix(blue, ink, 0.55))
		-- The gum: a soft border all around the mouth.
		cut(shape, function(x, y, z)
			local a, b, c = place(x, y, z)
			local dx, dy, dz = a, b + 0.02, c - 0.1
			local off = math.deg(math.acos(math.clamp(-dz / math.sqrt(dx * dx + dy * dy + dz * dz), -1, 1)))
			return (open(math.deg(math.atan2(dx, dy))) + 4.2 - off) * 0.026
		end, gum)
		-- Gills.
		cut(shape, function(x, y, z)
			local a, b, c = place(x, y, z)
			if math.abs(a) < 0.8 then
				return -1
			end
			local best = -1
			for i = 0, 2 do
				local v = (b - 0.62 + i * 0.05) / 0.3
				best = math.max(
					best,
					math.min(0.024 - math.abs(c - 0.36 - i * 0.24 - 0.1 * v * v), (1 - math.abs(v)) * 0.3)
				)
			end
			return best
		end, mix(deep, ink, 0.35))
		-- Light on the snout; two nostrils.
		cut(shape, function(x, y, z)
			local a, b, c = place(x, y, z)
			return if c > -0.4 or b < 1.2
				then -1
				else 0.17 - math.sqrt((a + 0.3) ^ 2 * 0.4 + (c + 1.42) ^ 2 * 2.4)
		end, mix(blue, 0xFFFFFF, 0.6))
		cut(shape, function(x, y, z)
			local a, b, c = place(x, y, z)
			return if c > -1 then -1 else 0.036 - math.sqrt((math.abs(a) - 0.17) ^ 2 + (b - 1.24) ^ 2 * 0.5)
		end, ink)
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
			tones = false,
			line = 0.034,
			far = true,
		})
		local function put(
			name: string,
			one: any,
			offset: Vector3,
			turn: CFrame?,
			ink_: any,
			far: boolean,
			bone: any
		)
			local p = Small.at(w, offset, turn)
			p.bind = bone
			p.name, p.finish, p.tones, p.line, p.far = name, "matt", false, ink_, far
			w:Put(one, p)
		end
		-- Felt teeth, large in the middle.
		local function tooth(size: number): any
			local t = Small.plate(
				w,
				Small.smooth({
					{ -0.13 * size, 0.1 * size },
					{ 0.13 * size, 0.1 * size },
					{ 0.06 * size, -0.12 * size },
					{ 0, -0.24 * size },
					{ -0.06 * size, -0.12 * size },
				}, if w.far then 1 else 2),
				{ rings = 2, thick = 0.1 * size, middle = { 0, 0 }, colour = 0xFFFDF4 }
			)
			cut(t, function(x, y)
				return x - 0.05 * size + 0.1 * y
			end, dusk)
			return t
		end
		for _, one in { { 0, 1.15 }, { 25, 1.1 }, { 48, 0.95 }, { 70, 0.8 }, { 150, 0.78 }, { 172, 0.8 } } do
			for hand = 1, -1, -2 do
				if one[1] == 0 and hand < 0 then
					continue
				end
				local way = one[1] * hand
				local p, out = rim(way, 0.02)
				-- They point to the middle of the mouth, a little to the front.
				local middle = head + V(0, -0.1, p.Z - head.Z - 0.05)
				local down = (middle - p).Unit
				local look = V(out.X * 0.5, 0, -1).Unit
				look = (look - down * look:Dot(down)).Unit
				local up = -down
				local turn = CFrame.fromMatrix(Vector3.zero, look:Cross(up).Unit, up, -look)
				put(
					"tooth",
					tooth(one[2]),
					p - head + down * 0.06 * one[2],
					turn,
					0.02,
					one[1] < 60,
					if one[1] < 90 then act.jaw else act.chin
				)
			end
		end
		-- Two button eyes, set wide.
		for hand = 1, -1, -2 do
			local way = V(0.86 * hand, 1.36, -0.92)
			local mid = V(0, 0.9, -0.5)
			local out = (way - mid).Unit
			local p = mid + out * Cap.out(form, out, mid)
			local eye = Small.bead(w, 0.2, ink, { sides = 12, rows = 8, flat = 1.12 })
			cut(eye, function(x, y, z)
				return if z > 0
					then -1
					else math.max(
						0.068 - math.sqrt((x + 0.06) ^ 2 + (y - 0.085) ^ 2),
						0.032 - math.sqrt((x - 0.07) ^ 2 + (y + 0.08) ^ 2)
					)
			end, 0xFFFFFF)
			local look = V(out.X, out.Y * 0.35, out.Z - 0.35).Unit
			put("eye", eye, p - out * 0.1, CFrame.lookAt(Vector3.zero, look), 0.026, true, act.jaw)
		end
		-- Fins: one on top, one small tail at the neck.
		local fin = Small.plate(
			w,
			Small.smooth({
				{ -0.62, -0.2, true },
				{ -0.42, 0.24 },
				{ -0.02, 0.66 },
				{ 0.42, 0.84, true },
				{ 0.36, 0.42 },
				{ 0.42, -0.2, true },
			}, 3),
			{ rings = 3, thick = 0.3, middle = { 0, 0.1 }, colour = blue }
		)
		cut(fin, function(x, y)
			return x - 0.2 + 0.34 * (y - 0.1) ^ 2 - 0.22 * y
		end, deep)
		-- Its x runs to the back.
		local side = CFrame.Angles(0, math.rad(-90), 0)
		put("fin", fin, V(0, 1.78, 0.18), side * CFrame.Angles(0, 0, math.rad(-12)), 0.032, true, act.fin)
		local tail = Small.plate(
			w,
			Small.smooth({
				{ -0.3, 0.02, true },
				{ 0.06, 0.18 },
				{ 0.44, 0.62, true },
				{ 0.36, 0.1 },
				{ 0.42, -0.4, true },
				{ 0.06, -0.14 },
			}, 3),
			{ rings = 2, thick = 0.24, middle = { 0.1, 0.02 }, colour = blue }
		)
		cut(tail, function(x, y)
			return -0.02 - y + 0 * x
		end, deep)
		put("tail", tail, V(0, -0.42, 1.62), side * CFrame.Angles(0, 0, math.rad(-20)), 0.03, true, act.tail)
	end,
}
