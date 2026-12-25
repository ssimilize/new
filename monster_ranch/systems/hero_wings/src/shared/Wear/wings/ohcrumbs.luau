--!native
--[[
	Oh, Crumbs: the full moon on her back, bright and round, and somebody has dropped it: it is in four pieces, golden where they broke, for
	inside it is a biscuit. And somebody has had a bite. The moon has only just noticed; it looks at the place and does not know what to say.
	At rest the pieces fit together, with a gap that breathes; when she lands they jump apart and find their way back. In the air they are two
	pairs of wings. The crumbs do not fall down, they fall up. Page: design/hero/lands/moon.md.
	(It was half night once, and flat: from behind that was a rucksack.)
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Lunar = require(Systems.HeroWear.Build.Lunar)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, abs, sqrt, clamp, max = math.rad, math.sin, math.abs, math.sqrt, math.clamp, math.max

local R = 1.24
-- Its middle; it leans back a little, so that her hair has room.
local SET = CFrame.new(0, 2.36, 0.94) * CFrame.Angles(rad(9), 0, rad(-7))
local THICK, HIGH = 0.16, 0.44 -- its flat side, and how far it bulges

-- Where it broke: across, for every height. Down the middle, and once more through each half.
local function crack(y: number): number
	return 0.075 * sin(y * 5.2 + 0.7) + 0.045 * sin(y * 11 + 2)
end
local function split(y: number, side: number): number
	return 0.66 + 0.1 * sin(y * 4.1 + side) + 0.05 * sin(y * 9.7 + side * 2)
end
-- The bite: at the lower right, where no hair hangs before it; three teeth.
local BITE = { { 1.2, -0.12, 0.27 }, { 1.08, -0.54, 0.3 }, { 0.78, -0.94, 0.25 } }
local function dome(x: number, y: number): number
	return HIGH * sqrt(max(1 - (x * x + y * y) / (R * R * 1.02), 0))
end
local function eaten(x: number, y: number): boolean
	for _, one in BITE do
		if (x - one[1]) ^ 2 + (y - one[2]) ^ 2 < one[3] * one[3] then
			return true
		end
	end
	return false
end

-- One piece as an outline in the plane of the moon: the inner or the outer part of one half.
local function outline(side: number, outer: boolean, coarse: boolean): any
	local out = {}
	local function rim(y: number): number
		return sqrt(max(R * R - y * y, 0))
	end
	local steps = if coarse then 5 else 13
	local round = if coarse then 5 elseif side > 0 then 24 else 13
	local gap = 0.014
	-- Up along its inner edge, down along its outer one.
	local high
	if outer then
		-- Where the crack meets the rim.
		high = 1.24
		for _ = 1, 12 do
			high = rim(split(high, side)) * 0.5 + high * 0.5
		end
	else
		high = R - 0.02
	end
	for i = 0, steps do
		local y = -high * math.cos(math.pi * i / steps)
		local x = if outer then split(y, side) + gap else crack(y) * side + gap
		table.insert(out, { math.min(x, rim(y) - 0.005) * side, y, true })
	end
	for i = 1, (if outer then round else steps) - 1 do
		local y
		if outer then
			-- (Even steps along the round.)
			local a = math.asin(clamp(high / R, -1, 1)) * (1 - 2 * i / round)
			y = R * sin(a)
			table.insert(out, { rim(y) * side, y, true })
		else
			y = high * math.cos(math.pi * i / steps)
			table.insert(out, { math.min(split(y, side) - gap, rim(y)) * side, y, true })
		end
	end
	-- The bite is taken along the way from the middle of the piece.
	local mx, my = 0, 0
	for _, p in out do
		mx, my = mx + p[1] / #out, my + p[2] / #out
	end
	if side > 0 then
		for _, p in out do
			for _ = 1, 40 do
				if not eaten(p[1], p[2]) then
					break
				end
				p[1], p[2] = p[1] + (mx - p[1]) * 0.03, p[2] + (my - p[2]) * 0.03
			end
		end
	end
	return out, mx, my
end

-- One piece of it: flat towards her, round behind, and as thick at a break as the moon is there.
local function chunk(w: any, line: any, mx: number, my: number, face: number, crust: number): any
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	local n = #line
	local shares = if w.far then { 1, 0.55 } else { 1, 0.93, 0.7, 0.4 }
	for _, p in line do
		shape:Vertex(p[1], p[2], -THICK / 2)
	end
	for _, share in shares do
		for _, p in line do
			local x, y = mx + (p[1] - mx) * share, my + (p[2] - my) * share
			shape:Vertex(x, y, THICK / 2 + dome(x, y))
		end
	end
	local front, back = shape:Vertex(mx, my, -THICK / 2), shape:Vertex(mx, my, THICK / 2 + dome(mx, my))
	for i = 1, n do
		local j = i % n + 1
		shape:Quad(i, i + n, j + n, j, crust, -1, owner)
		shape:Triangle(i, j, front, face, -1, owner)
		for ring = 1, #shares - 1 do
			local a, b = ring * n, (ring + 1) * n
			shape:Quad(i + a, i + b, j + b, j + a, face, -1, owner)
		end
		local last = #shares * n
		shape:Triangle(i + last, back, j + last, face, -1, owner)
	end
	shape:Touch()
	return shape:Outward() or shape
end

-- What it looks like when somebody finds a bite in himself. nil: nothing of its face is here.
local EYES = { { -0.28, 0.2 }, { 0.34, 0.2 } }
local function face(w: any, k: any, x: number, y: number): number?
	for i, e in EYES do
		local u, v = x - e[1], y - e[2]
		local d = sqrt((u / 0.135) ^ 2 + (v / 0.175) ^ 2)
		if d < 1.2 then
			if d > 1 then
				return w.ink
			end
			-- Both look down to the right, there it is gone.
			local a, b = u - 0.05, v + 0.065
			if (a + 0.028) ^ 2 + (b - 0.034) ^ 2 < 0.0008 then
				return 0xFFFFFF
			end
			return if a * a + b * b < 0.0068 then w.ink else 0xFFFFFF
		end
		-- The brows go up in the middle.
		local out = if i == 1 then -u else u
		if abs(out) < 0.12 and abs(v - 0.27 + 0.34 * out) < 0.022 then
			return w.ink
		end
		if ((out - 0.2) / 0.1) ^ 2 + ((v + 0.2) / 0.06) ^ 2 < 1 then
			return w.Colour.mix(k.crust, 0xFF8FA3, 0.75)
		end
	end
	if x > 0.08 and x < 0.42 and abs(y + 0.12 - 0.028 * sin((x - 0.08) * 37)) < 0.018 then
		return w.ink
	end
	-- Around it there is room: no crater is a third eye.
	return if ((x - 0.06) / 0.62) ^ 2 + ((y - 0.14) / 0.46) ^ 2 < 1 then k.day else nil
end

return {
	id = "ohcrumbs",
	slot = "wings",
	name = "Oh, Crumbs",
	set = "fallsup",
	tier = 5,
	channels = { "main", "second", "accent", "glow" },
	make = function(w)
		local Move, far = w.Move, w.far
		local k = Lunar.colours(w)
		local function at(x: number, y: number, z: number?): Vector3
			return SET * V(x, y, z or 0)
		end
		-- 1 the whole; her right side: 2 inner, 3 outer piece; her left: 4, 5; 6 and 7 the crumbs.
		local chain = w:Chain({
			name = "moon",
			kind = "own",
			above = "waist",
			points = {
				at(0, 0),
				at(0.06, 0),
				at(0.68, 0),
				at(-0.06, 0),
				at(-0.68, 0),
				at(0, 0.5),
				at(0, -0.5),
				at(0, 1),
			},
			from = { 0, 1, 2, 1, 4, 1, 1, 1 },
			move = function(i, s)
				local own, dt, flat, t = s.own, s.dt, s.flat, s.time
				local dive = clamp((s.sweep - 26) / 16, 0, 1) * flat
				local much = s.beat / 24 * flat * (1 - dive)
				if i == 1 then
					local tilt = Move.spring(own, "tilt", clamp(-s.jolt.Z * 0.03, -5, 8), 8, 0.3, dt)
					local roll =
						Move.spring(own, "roll", clamp(s.jolt.X * 0.05 - s.turn * 0.03, -9, 9), 7, 0.25, dt)
					local up = Move.spring(own, "up", clamp(-s.jolt.Y * 0.003, -0.08, 0.2), 5, 0.24, dt)
					return CFrame.new(0, up + 0.025 * sin(t * 0.9), 0.08 * flat) * Move.turn(tilt, 0, roll)
				elseif i == 8 then
					return CFrame.identity
				elseif i >= 6 then
					-- The crumbs take their time, and in the air they whirl.
					local d = if i == 6 then 1 else -1
					local up = Move.spring(own, "c" .. i, clamp(-s.jolt.Y * 0.006, -0.12, 0.42), 4, 0.2, dt)
					own["r" .. i] = (own["r" .. i] or 0)
						+ (8 + 60 * flat + 160 * s.lift) * d * math.min(dt, 0.1)
					return CFrame.new(0, up + 0.13 * sin(t * 0.9 + i), 0.14 * flat + 0.03 * sin(t * 0.8 + i))
						* Move.turn(0, 0, own["r" .. i])
				end
				local side = if i <= 3 then 1 else -1
				local outer = i == 3 or i == 5
				-- She lies in the air: up and down is along her back (+Z).
				local stroke = Move.beat(s.phase - (if outer then 0.8 else 0)) * max(much, 0.18 * flat)
				-- When she lands they come apart, one after the other.
				local apart = Move.spring(
					own,
					"a" .. i,
					clamp(abs(s.jolt.Y) * 0.0035, 0, 0.3),
					if outer then 5 else 7,
					0.3,
					dt
				)
				local breath = 0.014 * (1 + sin(t * 1.4 + (if outer then 1.2 else 0)))
				local open = Move.spring(
					own,
					"o" .. i,
					(1 - 0.55 * dive) * flat + 0.22 * s.open * (1 - flat),
					8,
					0.45,
					dt
				)
				local x = (if outer then 0.32 else 0.34) * open + breath + apart * 0.6 + 0.2 * s.lift
				local y = Move.spring(
					own,
					"y" .. i,
					(if outer then 30 else 24) * stroke + dive * 34 - (if outer then 6 * flat else 0),
					13,
					0.3,
					dt
				)
				local z = (if outer then 5 else 7) * open
					- 16 * dive
					+ apart * 18 * (if outer then 1 else -0.5)
				return CFrame.new(x * side, 0.05 * open + apart * 0.2, 0) * Move.turn(0, -y * side, z * side)
			end,
		})
		local bones = {}
		for i = 1, 7 do
			bones[i] = w.Hair.pin(chain, i)
		end
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = {
				name = name,
				bind = bind,
				line = 0.036,
				thin = false,
				far = true,
				finish = "matt",
				tones = false,
			}
			for key, v in more or {} do
				(own :: any)[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The four pieces ──
		for index, side in { 1, -1 } do
			for part = 0, 1 do
				local line, mx, my = outline(side, part == 1, far)
				if side < 0 then
					-- (Round the same way as on the other side.)
					local back = {}
					for i = #line, 1, -1 do
						table.insert(back, line[i])
					end
					line = back
				end
				local piece = chunk(w, line, mx, my, k.day, k.crust)
				if not far then
					Lunar.on(w, piece, {
						side = 1,
						size = 0.6,
						seed = 51,
						-- (Its own lamp: hers stands before her, and the whole back of it would lie in the shade.)
						at = CFrame.Angles(0, math.pi, 0),
						first = function(x, y, z, _, _, nz, old)
							if old == k.crust then
								return Lunar.crust(w, x, y, z)
							elseif nz < 0 then
								return k.shade
							end
							-- Golden along every break.
							local near = math.min(abs(x - crack(y)), abs(abs(x) - split(y, side)))
							for _, one in BITE do
								near = math.min(near, sqrt((x - one[1]) ^ 2 + (y - one[2]) ^ 2) - one[3])
							end
							if near < 0.05 + 0.012 * sin(y * 31 + x * 17) then
								return Lunar.crust(w, x, y, z)
							end
							return face(w, k, x, y)
						end,
					})
				end
				put(Small.move(w, piece, SET), "piece", bones[(index - 1) * 2 + 2 + part])
			end
		end

		-- ── The crumbs: out of the bite and up beside it, the smaller the higher, as smoke goes ──
		if not far then
			for i, one in
				{
					-- across, up, back, how large, bone, bare
					{ 1.3, -0.3, 0.26, 0.17, 6, true },
					{ 1.52, 0.08, 0.2, 0.14, 7 },
					{ 1.4, 0.46, 0.24, 0.115, 6, true },
					{ 1.62, 0.82, 0.16, 0.1, 7, true },
					{ 1.46, 1.2, 0.12, 0.078, 6 },
					{ 1.6, 1.52, 0.08, 0.056, 7, true },
					{ -1.3, 0.62, 0.12, 0.09, 7, true },
					{ -1.36, 0.96, 0.06, 0.06, 6 },
				}
			do
				put(
					Small.move(
						w,
						Lunar.crumb(w, one[4], { seed = i * 1.7, bare = one[6] }),
						SET * CFrame.new(one[1], one[2], one[3]) * CFrame.Angles(i, i * 1.7, 0)
					),
					"crumb",
					bones[one[5]],
					{ line = 0.022 }
				)
			end
		end
	end,
}
