--!native
--[[
	Ear: ears of animals: a hollow leaf that stands on the head, fur inside, soft at the root. Her right one is made, the left
	one is its mirror image. They have a bone and shiver when she lands.

		Ear.put(w, {
			at = { a, b, c }         where its root is, from the middle of the head
			high = 0.95, wide = 0.62
			lean = 12                degrees outwards           back = 8     degrees back        look = 20   it is turned outwards
			outline = { { x, y, corner? } }      its form in shares: x -1..1 of half the width (1 = outwards), y 0..1 of the height
			deep = 0.12              how hollow, studs           thick = 0.16   how thick at the root
			colour, inner            the fur and its inside      inset = 0.72   how large the inside is
			core = { colour, inset } a second colour inside of that
			tip = { colour, from, teeth }        an end of another colour with a jagged edge
			tuft = 3                 pointed hairs at the inner edge
			stiff
			spot = "ear"             the tips are places for an effect, by this name (w:Spot)
		})
		Ear.FOX | CAT | BEAR | BUNNY         outlines
]]

local Small = require(script.Parent.Small)

local Ear = {}

Ear.FOX = {
	{ -0.72, 0 },
	{ -0.98, 0.26 },
	{ -0.66, 0.62 },
	{ 0.1, 1, true },
	{ 0.66, 0.66 },
	{ 0.94, 0.34 },
	{ 1.14, 0.27, true },
	{ 0.98, 0.2 },
	{ 1.12, 0.12, true },
	{ 0.84, 0 },
	{ 0.1, -0.12 },
}
Ear.CAT = {
	{ -0.9, 0 },
	{ -0.78, 0.4 },
	{ -0.32, 0.82 },
	{ 0.06, 1, true },
	{ 0.5, 0.78 },
	{ 0.96, 0.36 },
	{ 1, 0 },
	{ 0, -0.14 },
}
Ear.BEAR = {
	{ -0.7, 0.05 },
	{ -1, 0.45 },
	{ -0.72, 0.86 },
	{ 0, 1.03 },
	{ 0.72, 0.86 },
	{ 1, 0.45 },
	{ 0.7, 0.05 },
	{ 0, -0.12 },
}
Ear.BUNNY = {
	{ -0.55, 0 },
	{ -0.92, 0.35 },
	{ -0.86, 0.7 },
	{ -0.36, 0.95 },
	{ 0.1, 1 },
	{ 0.6, 0.9 },
	{ 0.96, 0.62 },
	{ 0.86, 0.3 },
	{ 0.5, 0 },
	{ 0, -0.06 },
}

function Ear.put(w: any, o: any)
	local high, wide = o.high or 0.95, (o.wide or 0.62) / 2
	local points = {}
	for i, p in o.outline or Ear.FOX do
		points[i] = { p[1] * wide, p[2] * high, p[3] }
	end
	local line = Small.smooth(points, if w.far then 2 else 3)
	local deep, thick = o.deep or 0.12, o.thick or 0.16
	local middle = { 0, high * 0.36 }
	local shape = Small.plate(w, line, {
		middle = middle,
		rings = o.rings or 4,
		colour = o.colour,
		-- Hollow in front, round behind.
		front = function(s)
			return -0.035 * math.sin(math.pi * math.min(1, (1 - s) * 3.2))
				+ deep * math.clamp((0.86 - s) / 0.86, 0, 1) ^ 0.7
		end,
		back = function(s)
			return (deep + thick) * (1 - s ^ 2.2) ^ 0.6
		end,
	})
	local function fill(inset: number, inner: any)
		local own = {}
		for i, p in line do
			own[i] = { middle[1] + (p[1] - middle[1]) * inset, middle[2] + (p[2] - middle[2]) * inset }
		end
		-- How far inside the smaller outline a place lies.
		local count = #own
		local function inside(x: number, y: number): number
			local best, odd = math.huge, false
			for i = 1, count do
				local a, b = own[i], own[i % count + 1]
				local ex, ey = b[1] - a[1], b[2] - a[2]
				local t =
					math.clamp(((x - a[1]) * ex + (y - a[2]) * ey) / math.max(ex * ex + ey * ey, 1e-9), 0, 1)
				best = math.min(best, (x - a[1] - ex * t) ^ 2 + (y - a[2] - ey * t) ^ 2)
				if (a[2] > y) ~= (b[2] > y) and x < (b[1] - a[1]) * (y - a[2]) / (b[2] - a[2]) + a[1] then
					odd = not odd
				end
			end
			return if odd then math.sqrt(best) else -math.sqrt(best)
		end
		local tuft = o.tuft or 3
		w.Cut.split(shape, function(x, y, _, _, _, nz)
			if nz > 0.15 then
				return -0.2
			end
			-- Fur grows over the inner and lower edge in points.
			local fur = 0.16 * high * math.abs(((x / wide * 0.5 + 0.5) * tuft + y / high * 0.8) % 1 - 0.5) * 2
			return math.min(inside(x, y), (y - high * 0.02 - fur - 0.12 * (x / wide)) * 0.8)
		end, inner)
	end
	if o.inner then
		fill(o.inset or 0.72, o.inner)
	end
	if o.core then
		fill(o.core[2], o.core[1])
	end
	if o.tip then
		local colour, from, teeth = o.tip[1], o.tip[2], o.tip[3] or 0.16
		w.Cut.split(shape, function(x, y)
			local t = x / wide * 1.35 + 0.3
			local saw = math.abs((t % 1) * 2 - 1)
			return (y - high * (from + teeth * (0.55 - saw))) * 0.7
		end, function(_, _, _, _, _, _, before)
			local _, _, light = w.Cut.toHsl(before)
			local _, _, base = w.Cut.toHsl(o.colour)
			return if light < base - 0.04 then w.Colour.mix(colour, 0x6A1030, 0.22) else colour
		end)
	end
	local a, b, c = o.at[1], o.at[2], o.at[3]
	local turn = CFrame.Angles(0, -math.rad(o.look or 18), 0)
		* CFrame.Angles(math.rad(o.back or 6), 0, 0)
		* CFrame.Angles(0, 0, -math.rad(o.lean or 12))
	local put = Small.at(w, Vector3.new(a, b, c), turn)
	local bones: any = { pair = true }
	for side = -1, 1, 2 do
		local foot = w.M.head + Vector3.new(a * side, b, c)
		local way = turn:VectorToWorldSpace(Vector3.new(0, high * 0.92, 0)) * Vector3.new(side, 1, 1)
		bones[side] = w:Chain({
			name = "ear",
			above = "neck",
			points = { foot + way * 0.12, foot + way * 0.55, foot + way },
			stiff = o.stiff or 0.86,
			damp = 0.28,
			heavy = 0.1,
			wind = 0.35,
			kind = "tail",
		})
	end
	if o.spot then
		for side = 1, -1, -2 do
			local foot = w.M.head + Vector3.new(a * side, b, c)
			w:Spot(
				o.spot,
				bones[side],
				foot + turn:VectorToWorldSpace(Vector3.new(0, high * 0.97, 0)) * Vector3.new(side, 1, 1)
			)
		end
	end
	put.bind = bones
	put.pair, put.name, put.finish = true, "ear", o.finish or "matt"
	put.line, put.tones, put.far = o.line or 0.03, o.tones, true
	w:Put(shape, put)
end

return Ear
