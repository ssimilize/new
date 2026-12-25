--!native
--[[
	The Other One: everybody knows where one sock went, and nobody knows where the other one is. It is here. It is worn over the ears, its foot
	falls over to her left, so that one sees from the front what it is; there is a hole in it that has been darned with the wrong wool, and the needle is still in it: one never knows.
	Won from Professor Darn, the second champion of Plush Hills (systems/folk Cast: darn), whose own head is such a sock.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Plush = require(Systems.HeroWear.Build.Plush)
local Sweep = require(Systems.HeroWings.Build.Sweep)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt

-- Counted from the middle of the head: the leg goes up over her crown, the heel is on top of it, the foot hangs beside her left ear.
local FOOT = {
	V(-0.2, 1.42, 0.16),
	V(-0.78, 1.68, 0.2),
	V(-1.4, 1.5, 0.24),
	V(-1.76, 0.98, 0.27),
	V(-1.88, 0.3, 0.28),
	-- (Down to her cheek: a short one was a beanie, and its toe melted into the cuff.)
	V(-1.82, -0.42, 0.28),
}
local NEEDLE = CFrame.new(0.52, 1.0, 0.16) * CFrame.Angles(rad(-8), rad(12), rad(-58))
local EYE = V(0, 0.92, 0)

return {
	id = "othersock",
	slot = "hat",
	name = "The Other One",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local far, mix, Cut, F = w.far, w.Colour.mix, w.Cut, w.Field
		local yellow, orange, rose = 0xFFE07A, 0xFF9A4C, 0xFF5C8E
		local rib, steel, glint = 0xF0B84A, 0xB9CADF, 0xFFFFFF
		local act = Act.new(w, { { "hat", V(0, 0.6, 0.06), Act.mass({ quick = 10, much = 0.35 }) } })
		local hang = Act.swing(w, {
			name = "toe",
			path = FOOT,
			bones = 4,
			stiff = 0.34,
			heavy = 0.6,
			damp = 0.4,
			wind = 0.7,
			from = 0.12,
		})
		Press(w, function(a, b, z)
			local r = sqrt(a * a + (z - 0.03) ^ 2)
			if b < 0.42 then
				return if b < 0.2 then -1 else 3 * (b - 0.42) - (1.1 - min(r, 1.1)) * 2
			end
			return max(r - 1.16 + 0.75 * max(0, b - 0.6) ^ 1.5, b - 1.3)
		end)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0))
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.036, "matt"
			own.tones = { tint = Plush.tone }
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end
		local function ribs(
			shape: any,
			back: (number, number, number) -> (number, number),
			many: number,
			colour: number
		)
			-- Knitted: lines that run along it, and across them the small steps of the stitches.
			Cut.split(shape, function(x, y, z)
				local a, r = back(x, y, z)
				local k = (a / (2 * math.pi) * many) % 1 - 0.5
				return 0.011 - abs(k) * 2 * math.pi / many * r
			end, colour)
		end

		-- ── The leg, over her head ──
		local leg = w.Skin.over(
			F.join(
				0.12,
				F.column({
					{ 0.3, 1.27, 1.26, 1.28, 0, 0.03 },
					{ 0.62, 1.25, 1.24, 1.27, 0, 0.04 },
					{ 0.95, 1.08, 1.05, 1.12, 0, 0.06 },
					{ 1.24, 0.78, 0.74, 0.84, 0.02, 0.12 },
				}, 0.16),
				F.egg(0.16, 1.38, 0.12, 0.6, 0.46, 0.58),
				F.egg(-0.36, 1.46, 0.16, 0.44, 0.36, 0.42)
			),
			{ -1.4, 0.2, -1.4, 1.4, 1.95, 1.45 },
			if far then 0.36 else 0.275,
			{ colour = yellow }
		)
		if not far then
			-- The heel: on top of her head, where no heel belongs.
			Cut.split(leg, function(x, y, z)
				return 0.6 - sqrt((x - 0.4) ^ 2 * 0.8 + (y - 1.68) ^ 2 + (z - 0.1) ^ 2 * 0.62)
			end, orange)
			Cut.split(leg, function(x, y, z)
				local d = 0.6 - sqrt((x - 0.4) ^ 2 * 0.8 + (y - 1.68) ^ 2 + (z - 0.1) ^ 2 * 0.62)
				return 0.012 - abs(d - 0.05)
			end, mix(orange, w.ink, 0.35))
			-- Two stripes below it, as good socks have them.
			Cut.split(leg, function(_, y)
				return max(0.045 - abs(y - 0.86), 0.045 - abs(y - 1.04))
			end, function(_, _, _, _, _, _, c)
				return if c == yellow then orange else c
			end)
			ribs(leg, function(x, y, z)
				return math.atan2(x, z - 0.05), sqrt(x * x + (z - 0.05) ^ 2) * (if y > 0.8 then 9 else 1)
			end, 34, rib)
		end
		put(leg, "leg", act.hat)

		-- ── Its cuff: rolled up round her brow, ribs that are really there ──
		local cuff = w.Loft.make({
			{ 0.22, 1.24 },
			{ 0.17, 1.33 },
			{ 0.22, 1.41 },
			{ 0.38, 1.43 },
			{ 0.52, 1.4 },
			{ 0.57, 1.31 },
			{ 0.55, 1.2 },
		}, {
			sides = if far then 12 else 30,
			crisp = 180,
			bottom = false,
			top = false,
			colour = orange,
			wave = function(degrees, row)
				return if far or row == 1 or row == 7 then 1 else 1 + 0.022 * cos(rad(degrees * 15))
			end,
			lift = function(degrees)
				return -0.09 * cos(rad(degrees * 2)) + 0.05 * cos(rad(degrees)) - 0.02
			end,
		})
		put(w.Shape.new():Add(cuff, CFrame.new(0, 0, 0.03)), "cuff", act.hat)

		-- ── The foot, stuffed with nothing but air, and the toe ──
		local wide = { 0.36, 0.4, 0.36, 0.33, 0.35, 0.3 }
		local foot = Sweep.make({
			path = FOOT,
			wide = wide,
			deep = { 0.32, 0.34, 0.31, 0.29, 0.29, 0.24 },
			sides = if far then 7 else 16,
			rings = if far then 5 else 13,
			ends = { 0.4, 1 },
			out = V(0, 0, -1),
			colour = yellow,
			wave = function(t, degrees)
				return 1 + 0.03 * sin(t * 17 + rad(degrees * 2))
			end,
		})
		if not far then
			Cut.split(foot, function(x, y)
				return if x > -1.1 then -1 else 0.04 - y
			end, orange)
			Cut.split(foot, function(x, y)
				return if x > -1.1 then -1 else 0.012 - abs(y - 0.05)
			end, mix(orange, w.ink, 0.35))
			-- The darn: the wrong wool, over and under, with ends that nobody has cut.
			local mid, up, side = V(-1.74, 0.72, -0.02), V(0.18, 0.62, -0.02).Unit, V(0.62, -0.18, 0).Unit
			Cut.split(foot, function(x, y, z)
				local d = V(x, y, z) - mid
				local p, q = d:Dot(side), d:Dot(up)
				if d.Magnitude > 0.42 then
					return -1
				end
				return 0.215 - sqrt(p * p + q * q * 0.8) + 0.018 * sin(math.atan2(p, q) * 6)
			end, mix(rose, 0xFFFFFF, 0.2))
			Cut.split(foot, function(x, y, z)
				local d = V(x, y, z) - mid
				local p, q = d:Dot(side), d:Dot(up)
				if d.Magnitude > 0.42 or sqrt(p * p + q * q * 0.8) > 0.235 then
					return -1
				end
				local a, b = p / 0.072, q / 0.072
				local over = (a // 1 + b // 1) % 2 == 0
				local k = if over then a % 1 else b % 1
				return 0.0085 - min(k, 1 - k) * 0.072
			end, mix(rose, w.ink, 0.3))
		end
		put(foot, "foot", hang)

		-- ── The needle, and the thread that is still in it ──
		local place = NEEDLE
		local pin = w.Loft.make({
			{ -0.86, 0.004 },
			{ -0.7, 0.03 },
			{ 0.5, 0.044 },
			{ 0.78, 0.075, 0.04, 0.04 },
			{ 0.95, 0.08, 0.04, 0.04 },
			{ 1.04, 0.04, 0.03, 0.03 },
			{ 1.06, 0.004 },
		}, { sides = if far then 4 else 7, crisp = 70, colour = steel })
		if not far then
			Cut.split(pin, function(x, y)
				return min(0.03 - abs(x), 0.1 - abs(y - EYE.Y))
			end, w.ink)
			Cut.split(pin, function(x, y, z)
				return if z > 0 or y > 0.68 then -1 else 0.011 - abs(x + 0.012)
			end, glint)
		end
		put(Small.move(w, pin, place), "needle", act.hat, { finish = "satin", tones = false, line = 0.03 })
		if not far then
			local from = place * EYE
			local path = {
				from + V(0.01, 0.03, -0.05),
				from + V(0.2, 0.06, 0.06),
				from + V(0.34, -0.24, 0.16),
				from + V(0.18, -0.62, 0.22),
				from + V(0.32, -1.0, 0.18),
				from + V(0.22, -1.34, 0.2),
			}
			local thread = Act.swing(w, {
				name = "thread",
				path = path,
				bones = 4,
				stiff = 0.12,
				heavy = 0.4,
				damp = 0.3,
				wind = 1.7,
			})
			put(
				Sweep.make({
					path = path,
					wide = { 0.03, 0.03, 0.03, 0.028, 0.02 },
					sides = 5,
					rings = 20,
					ends = { 0, 1 },
					colour = rose,
				}),
				"thread",
				thread,
				{ line = 0.02, tones = false, far = false }
			)
		end
	end,
}
