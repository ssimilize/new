--!native
--[[
	All But One: six plates of clay, one over the other like the back of somebody who rolls, a thumb print or two in each. On the ledge at
	the lowest stand ten small pins. When she lands nine of them fall over; the tenth thinks about it for a while, and stays. In the air
	the plates open like a hand of cards and the pins stand on her back.
	For whoever beats Strike, who rolls where the most pins stand. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Clay = require(Systems.HeroWear.Build.Clay)
local Small = require(Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, clamp =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.clamp

local PLATES = 6
local STEP, ROUND = 0.315, 0.96 -- from plate to plate; how round her back is
-- How far each lies turned in the air: a hand of cards.
local CARDS = { 0, 11, -13, 17, -19, 0 }

local function hinge(i: number): Vector3
	return V(0, 2.9 - STEP * (i - 1), 0.58 + 0.065 * (i - 1))
end
local LEDGE = hinge(PLATES) + V(0, -0.38, 0.12)
-- Four, three, two, one; the one stands farthest away from her.
local PINS = {}
for row = 0, 3 do
	for k = 0, 3 - row do
		table.insert(PINS, V((k - (3 - row) / 2) * 0.235, 0.03, 0.14 + row * 0.155))
	end
end
local LAST = 3 -- the one that stays

local function soft(t: number): number
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- How far a pin has fallen (degrees), and how high it hops when it gets up again.
local function fallen(n: number, s: any): (number, number)
	local t = if s.event == "land" or s.event == "cheer" then s.since else 99
	if n == LAST then
		return if t > 3 then 0 else 21 * math.exp(-t * 0.95) * sin(t * 8.4) * soft(t * 5), 0
	end
	-- The foremost first, then the rows behind it.
	local start = 0.04 + 0.05 * (PINS[10].Z - PINS[n].Z) / 0.155 + 0.02 * (n % 3)
	local up = 2.3 + 0.09 * (n * 7 % 10)
	if t < start or t > up + 0.3 then
		return 0, 0
	end
	local down = min((t - start) / 0.2, 1) ^ 2
	local bounce = 15 * abs(sin((t - start) * 13)) * math.exp(-(t - start) * 6)
	local rise = clamp((t - up) / 0.24, 0, 1)
	return (90 * down - bounce * down) * (1 - rise), 0.16 * sin(math.pi * rise)
end

return {
	id = "allbutone",
	slot = "cape",
	name = "All But One",
	tier = 4,
	channels = {},
	make = function(w)
		local far, mix, Cut, Move = w.far, w.Colour.mix, w.Cut, w.Move
		local SHADES = { 0xF6B765, 0xEF9A52, 0xE57F47, 0xD9693F, 0xC75539, 0xAD4436 }
		local cream, red = 0xFFF3DA, 0xE8334F

		-- ── Bones: plate on plate, the ledge, the pins on it ──
		local points, from = {}, {}
		for i = 1, PLATES do
			points[i], from[i] = hinge(i), i - 1
		end
		local ledge = PLATES + 1
		points[ledge], from[ledge] = LEDGE, PLATES
		if not far then
			for n, p in PINS do
				points[ledge + n], from[ledge + n] = LEDGE + p, ledge
			end
		end
		table.insert(points, points[#points] + V(0, 0.1, 0))
		local chain = w:Chain({
			name = "plates",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = function(i, s)
				local own, dt, flat = s.own, s.dt, s.flat
				if i <= PLATES then
					local still = 1 - flat
					local back = clamp(-s.high.Z, 0, 1) * (if i < 4 then 13 else 7) * still
					local walk = clamp(s.speed / 12, 0, 1.4) * still
					local goal = back
						+ walk * (2.2 + 1.6 * abs(sin(s.time * 8.5 - i * 0.7)))
						+ clamp(abs(s.jolt.Y) * 0.05, 0, 9)
						+ 0.7 * sin(s.time * 1.2 - i * 0.6) * still
						+ flat * (if i == 1 then 3 else -1 + 2.2 * Move.beat(s.phase - i * 0.35))
					local up = Move.spring(own, "u" .. i, goal, 12 - i, 0.24, dt)
					local card = CARDS[i] - (CARDS[i - 1] or 0)
					local side = Move.spring(
						own,
						"s" .. i,
						card * flat + clamp(-s.turn * 0.03 + s.jolt.X * 0.015, -5, 5),
						10 - i * 0.7,
						0.24,
						dt
					)
					return CFrame.new(0, -0.05 * flat, 0) * CFrame.Angles(rad(-max(up, -4)), 0, rad(side))
				elseif i == ledge then
					-- In the air it is folded out, or the pins would lie on their noses.
					local out = Move.spring(own, "ledge", 82 * flat, 9, 0.4, dt)
					return CFrame.Angles(rad(out), 0, 0)
				end
				local n = i - ledge
				local turn, hop = fallen(n, s)
				local way = PINS[n].X * 260 + 34 * sin(n * 2.3) -- each falls its own way, all of them away from her
				local shake = clamp(abs(s.jolt.Y) * 0.02, 0, 3) * sin(s.time * 31 + n * 2)
				return CFrame.new(0, hop + 0.05 * turn / 90, 0)
					* CFrame.Angles(0, rad(way), 0)
					* CFrame.Angles(rad(turn + shake), 0, 0)
					* CFrame.Angles(0, rad(-way), 0)
			end,
		})
		local function put(shape: any, name: string, bone: number, place: CFrame, more: any?)
			local own = {
				name = name,
				bind = w.Hair.pin(chain, bone),
				home = "waist",
				far = true,
				line = 0.036,
				thin = false,
				finish = "matt",
				tones = { tint = Clay.tone },
			} :: any
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(Small.move(w, shape, place), own)
		end

		-- ── The plates ──
		for i = 1, PLATES do
			local a = 0.74 + 0.05 * i - 0.012 * max(i - 4, 0) ^ 2 * 3
			local h = 0.5
			local wob = 0.02 * sin(i * 2.3)
			local outline = {
				{ -a * 0.93, 0.02 },
				{ -a * 0.5, 0.1 },
				{ 0, 0.12 },
				{ a * 0.5, 0.1 },
				{ a * 0.93, 0.02 },
				{ a * 1.03, -0.16 },
				{ a * 0.86, -h * 0.72 + wob },
				{ a * 0.42, -h * 0.95 },
				{ 0, -h + wob },
				{ -a * 0.42, -h * 0.97 },
				{ -a * 0.86, -h * 0.74 - wob },
				{ -a * 1.03, -0.16 },
			}
			local colour = SHADES[i]
			local plate =
				Small.plate(w, outline, { thick = 0.15, rings = 2, middle = { 0, -0.18 }, colour = colour })
			if not far then
				local side = if i % 2 == 0 then 1 else -1
				local clay = Clay.new(w, {
					seed = i * 3,
					prints = {
						{
							at = V(side * a * 0.46, -0.3, -0.07),
							out = V(0, 0, -1),
							up = V(side * 0.5, 1, 0),
							size = 0.17,
							deep = 0.04,
						},
					},
				})
				clay:Paint(plate, colour, {
					streak = mix(cream, colour, 0.25),
					streaks = { { -side * a * 0.4, -0.3, -0.07, 0.22, 0.035, 14 * side } },
				})
				-- A light lies along the lower edge, where the clay is thickest.
				Cut.split(plate, function(x, y, z)
					if z > -0.02 then
						return -1
					end
					local low = -h * 0.8 + 0.2 * (x / a) ^ 2 * h
					return min(0.016 - abs(y - low), a * 0.34 - abs(x + side * a * 0.1))
				end, mix(colour, cream, 0.62))
			end
			-- Bent round her back.
			for n = 1, #plate.x do
				local r = ROUND - plate.z[n]
				local turn = plate.x[n] / ROUND
				plate.x[n], plate.z[n] = sin(turn) * r, ROUND - cos(turn) * r
			end
			plate:Touch()
			put(
				plate,
				"plate",
				i,
				CFrame.new(hinge(i)) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(rad(11), 0, 0)
			)
		end

		-- ── The ledge, and ten pins ──
		put(
			Small.plate(w, {
				{ -0.6, 0 },
				{ -0.58, 0.24 },
				{ -0.4, 0.52 },
				{ -0.14, 0.72 },
				{ 0.14, 0.72 },
				{ 0.4, 0.52 },
				{ 0.58, 0.24 },
				{ 0.6, 0 },
				{ 0, -0.1 },
			}, {
				thick = 0.12,
				rings = if far then 1 else 2,
				middle = { 0, 0.25 },
				colour = mix(SHADES[1], cream, 0.3),
			}),
			"ledge",
			ledge,
			CFrame.new(LEDGE) * CFrame.Angles(rad(90), 0, 0)
		)
		if not far then
			for n, p in PINS do
				local pin = w.Loft.make({
					{ 0, 0.042 },
					{ 0.115, 0.078 },
					{ 0.225, 0.034 },
					{ 0.3, 0.054 },
					{ 0.355, 0.012 },
				}, {
					sides = 6,
					crisp = 100,
					bottom = false,
					colour = if n == LAST then 0xFFD24A else cream,
				})
				Cut.split(pin, function(_, y)
					return 0.022 - abs(y - 0.215)
				end, red)
				put(pin, "pin", ledge + n, CFrame.new(LEDGE + p), { line = 0.022 })
			end
		else
			-- From afar they are one: three rows of cream.
			for row = 0, 2 do
				put(
					w.Loft.make(
						{ { 0, 0.3 - row * 0.09, 0.05, 0.05 }, { 0.3, 0.24 - row * 0.08, 0.03, 0.03 } },
						{
							sides = 4,
							colour = cream,
							bottom = false,
						}
					),
					"pins",
					ledge,
					CFrame.new(LEDGE + V(0, 0.03, 0.14 + row * 0.2)),
					{ line = false }
				)
			end
		end

		-- ── A roll of clay from collar bone to collar bone holds it, a ball at each end ──
		local path = {}
		local many = if far then 6 else 12
		for i = 0, many do
			local a = rad(-128 + 256 * i / many)
			path[i + 1] = V(sin(a) * 0.63, 2.93 - 0.1 * (1 - cos(a)) / 2, 0.05 + cos(a) * 0.5)
		end
		w:Put(
			Clay.roll(w, path, function(t)
				return 0.085 + 0.045 * max(0, abs(t - 0.5) * 2 - 0.86) / 0.14
			end, { colour = SHADES[1], sides = if far then 4 else 7, uneven = 0, ends = 0.7, seed = 3 }),
			{
				name = "roll",
				bind = "body",
				home = "waist",
				far = true,
				line = 0.034,
				thin = false,
				finish = "matt",
				tones = { tint = Clay.tone },
			}
		)
	end,
}
