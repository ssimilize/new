--!native
--[[
	No Hurry: a thick cord with four beads of fired clay, small, middling, big and biggest, and on them a snail with a suitcase, on its way
	from the first to the last. It takes a minute. At the last one it looks round, finds that it has left something behind, and goes back.
	It has not arrived anywhere yet.
	For whoever beats Madam Been-There: one step at a time. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Small = require(Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, clamp, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.clamp, math.sqrt

-- The beads hang before her chest, from her right to her left: { x, radius, colour }.
local BEADS = {
	{ -0.36, 0.115, 0x57B8AE },
	{ -0.15, 0.15, 0xF4B044 },
	{ 0.13, 0.185, 0xE86F4B },
	{ 0.47, 0.23, 0x8C6BD8 },
}
local WAY = 28 -- seconds from one end to the other

local function cord(x: number): Vector3
	-- (Before the chest: lowest in the middle, and always so far ahead that a coat has room behind it.)
	return V(x, 2.66 + 0.42 * x * x, -0.62 + 0.42 * x * x)
end
-- As high as the snail stands over the cord when it is at x: over hill and dale.
local function ground(x: number): number
	local high = 0.05
	for _, b in BEADS do
		local d = x - b[1]
		if abs(d) < b[2] then
			high = max(high, sqrt(b[2] * b[2] - d * d))
		end
	end
	return high
end

return {
	id = "nohurry",
	slot = "neck",
	name = "No Hurry",
	tier = 3,
	channels = {},
	make = function(w)
		local far, mix, Cut, Move = w.far, w.Colour.mix, w.Cut, w.Move
		local rope, cream, shell, brown, leather = 0xC98B52, 0xFFF0D2, 0xF0855C, 0x6B3A2A, 0x9A5B34
		local START = cord(BEADS[1][1]) + V(0, 0.115, 0)
		local hang = V(0, 2.98, -0.3)
		local chain = w:Chain({
			name = "beads",
			kind = "own",
			above = "waist",
			points = { hang, START, START + V(0, 0.1, 0) },
			from = { 0, 1 },
			move = function(i, s)
				local own, dt = s.own, s.dt
				if i == 1 then
					local out = Move.spring(
						own,
						"out",
						clamp(-s.jolt.Z * 0.07 - s.jolt.Y * 0.03, 0, 26)
							+ clamp(s.high.Z, 0, 1) * 24
							+ 10 * s.flat,
						8,
						0.14,
						dt
					)
					local side =
						Move.spring(own, "side", clamp(s.turn * 0.05 - s.jolt.X * 0.06, -13, 13), 7, 0.12, dt)
					return CFrame.Angles(rad(out), 0, rad(side))
				end
				-- There and back again; it stops at both ends to think. (It draws itself together and stretches: a step has two halves.)
				local t = s.time / WAY % 2
				local back = t > 1
				local share = clamp(((if back then 2 - t else t) - 0.06) / 0.88, 0, 1)
				local steps = share * 40
				local crawl = (math.floor(steps) + (steps % 1) ^ 2) / 40
				local x = BEADS[1][1] + (BEADS[4][1] - BEADS[1][1]) * crawl
				local a, b = ground(x - 0.05), ground(x + 0.05)
				local up = cord(x) + V(0, (a + b) / 2, 0)
				local face = Move.spring(own, "face", if back then 180 else 0, 5, 0.7, dt)
				return CFrame.new(up - START)
					* CFrame.Angles(0, 0, math.atan2(b - a, 0.1) * 0.7)
					* CFrame.Angles(0, rad(face), 0)
			end,
		})
		local beads, snail = w.Hair.pin(chain, 1), w.Hair.pin(chain, 2)
		local function put(shape: any, name: string, bind: any, place: CFrame?, more: any?)
			local own = {
				name = name,
				bind = bind,
				home = "waist",
				far = true,
				line = 0.03,
				thin = false,
				finish = "matt",
				tones = { tint = Clay.tone },
			} :: any
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(if place then Small.move(w, shape, place) else shape, own)
		end

		-- ── The cord: round her neck it lies still, before her it hangs with the beads ──
		local ring = {}
		local many = if far then 6 else 12
		for i = 0, many do
			local a = rad(-118 + 236 * i / many)
			ring[i + 1] = V(sin(a) * 0.62, 2.93 - 0.02 * cos(a), 0.03 + cos(a) * 0.48)
		end
		local first, last = ring[1], ring[#ring]
		local front = {}
		for i = 0, if far then 4 else 8 do
			local x = -0.62 + 1.24 * i / (if far then 4 else 8)
			front[i + 1] = cord(x)
		end
		table.insert(front, 1, first)
		table.insert(front, last)
		put(
			Clay.roll(w, ring, 0.05, { colour = rope, sides = if far then 3 else 6, uneven = 0 }),
			"cord",
			"body"
		)
		put(
			Clay.roll(w, front, 0.05, { colour = rope, sides = if far then 3 else 6, uneven = 0 }),
			"cord",
			w.Bind.mix(w.Bind.body(w._fields), beads, function(_, y)
				return clamp((2.94 - y) / 0.12, 0, 1)
			end)
		)

		-- ── The four beads: each pressed by a thumb while it was wet, and glazed in one colour ──
		for i, b in BEADS do
			local r = b[2]
			local bead = Small.ball(
				w,
				r,
				b[3],
				{ sides = if i > 2 then 12 else 9, rows = if i > 2 then 7 else 6, flat = 0.94 }
			)
			if not far then
				local clay = Clay.new(w, {
					seed = i,
					prints = {
						{
							at = V(0.3 * r, 0.1 * r, -0.95 * r),
							out = V(0.3, 0.1, -1),
							up = V(0.3, 1, 0),
							size = r * 0.55,
							deep = 0.03,
						},
					},
				})
				clay:Paint(bead, b[3], {
					streak = mix(b[3], cream, 0.6),
					streaks = { { -0.5 * r, 0.3 * r, -0.8 * r, r * 0.8, 0.026, 20 } },
				})
				-- The hole the cord goes through is ringed with bare clay.
				Cut.split(bead, function(x)
					return abs(x) - r * 0.9
				end, brown)
			end
			put(
				bead,
				"bead",
				beads,
				CFrame.new(cord(b[1])) * CFrame.Angles(rad(-8), rad(b[1] * -40), rad(5 * (-1) ^ i))
			)
		end

		-- ── The snail: it looks to her left, which is where it wants to go ──
		local k = 1.25
		local function at(x: number, y: number, z: number?): CFrame
			return CFrame.new(START + V(x * k, y * k, z or 0))
		end
		local body = w.Loft.make({
			{ -0.17 * k, 0.012 },
			{ -0.1 * k, 0.036 * k },
			{ 0.05 * k, 0.046 * k },
			{ 0.12 * k, 0.04 * k },
			{ 0.16 * k, 0.02 * k },
		}, { sides = if far then 4 else 7, crisp = 100, colour = cream })
		put(body, "snail", snail, at(0, 0.03) * CFrame.Angles(0, 0, rad(-90)), { line = 0.024 })
		local house = Small.ball(w, 0.105 * k, shell, { sides = 10, rows = 6, front = 0.7 })
		if not far then
			Cut.split(house, function(x, y)
				local d, a = sqrt(x * x + y * y), math.atan2(x, y) / (2 * math.pi)
				local ring_ = (d / (0.05 * k) + a) % 1 - 0.5
				return 0.012 - abs(ring_) * 0.05 * k
			end, brown)
		end
		put(house, "house", snail, at(-0.025, 0.135), { line = 0.026 })
		if not far then
			put(
				w.Loft.make(
					{ { 0, 0.036 * k }, { 0.09 * k, 0.03 * k }, { 0.14 * k, 0.045 * k }, { 0.18 * k, 0.012 } },
					{
						sides = 7,
						crisp = 100,
						colour = cream,
					}
				),
				"head",
				snail,
				at(0.115, 0.03) * CFrame.Angles(0, 0, rad(-14)),
				{ line = 0.022 }
			)
			for side = -1, 1, 2 do
				put(
					Clay.roll(w, {
						START + V(0.16 * k, 0.17 * k, 0.02 * side),
						START + V(0.2 * k, 0.26 * k, 0.045 * side),
					}, 0.012, { colour = cream, sides = 3, uneven = 0 }),
					"horn",
					snail,
					nil,
					{ line = 0.014 }
				)
				put(
					Small.bead(w, 0.028, brown, { sides = 5, rows = 3 }),
					"eye",
					snail,
					at(0.205, 0.275, 0.048 * side),
					{ line = false }
				)
			end
			-- The suitcase lies on its house, tied down with a string.
			local case = Small.slab(
				w,
				{ { -0.075, -0.05 }, { 0.075, -0.05 }, { 0.075, 0.05 }, { -0.075, 0.05 } },
				{
					thick = 0.075,
					rim = 0.24,
					side = leather,
					border = mix(leather, cream, 0.3),
					face = leather,
				}
			)
			put(case, "case", snail, at(-0.03, 0.29) * CFrame.Angles(0, 0, rad(7)), { line = 0.02 })
			put(
				Clay.roll(w, {
					START + V(-0.06 * k, 0.33 * k, 0),
					START + V(-0.03 * k, 0.37 * k, 0),
					START + V(0.0 * k, 0.34 * k, 0),
				}, 0.011, { colour = brown, sides = 3, uneven = 0 }),
				"handle",
				snail,
				nil,
				{ line = false }
			)
		end
	end,
}
