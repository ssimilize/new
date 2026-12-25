--!native
--[[
	One Is Out: the cap of a ticket collector at the fair, a cushion of foil on a red band, and round the band four colored bulbs, as fat as
	eggs. One of them is always dark; then it comes on, and the next one goes out. On top lies the punch, and it has been tried out on the peak.
	For whoever beats Blinkers, whose next lamp is the one that just went out. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Foil = require(Systems.HeroWear.Build.Foil)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt

local SET = CFrame.new(0.03, 0.72, 0.1) * CFrame.Angles(rad(7), 0, rad(-6))
local BAND = 1.12
-- The bulbs: { turn, colour }. Two one sees from ahead, two from behind.
local BULBS = { { 42, 0xFF3F5C }, { 140, 0xFFC928 }, { 220, 0x2FC4FF }, { 318, 0x6BDB3F } }
local BEAT = 1.15
local JOY = { star = 1.6, gift = 1.6, cheer = 2.4, love = 1.6, laugh = 1.6 }

local function socket(i: number): CFrame
	local a = rad(BULBS[i][1])
	return CFrame.new(sin(a) * (BAND + 0.13), 0.2, -cos(a) * (BAND + 0.13)) * CFrame.Angles(0, -a, 0)
end

-- A bulb is lit on one half and dark on the other: when it goes out it turns round in its socket.
local function bulb(i: number): (any, any) -> CFrame
	return function(s, own)
		local out = math.floor(s.time / BEAT) % 4 + 1 == i
		local joy = JOY[s.event]
		if joy and s.since < joy then
			out = math.floor(s.since * 7) % 4 + 1 == i
		end
		local turn = Act.spring(own, "out", if out then 180 else 0, 30, 0.55, s.dt)
		local frame = (SET * socket(i)).Rotation
		return frame * CFrame.Angles(rad(turn), 0, 0) * frame:Inverse()
	end
end

return {
	id = "oneisout",
	slot = "hat",
	name = "One Is Out",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local far, mix, Cut = w.far, w.Colour.mix, w.Cut
		local foil, red, gold, dark, steel, white = 0x8A5CFF, 0xE8334F, 0xFFC928, 0x3C3560, 0xD7DEEE, 0xFFFFFF
		local list: { any } = { { "hat", SET.Position, Act.loose({ much = 0.8 }) } }
		for i = 1, 4 do
			list[i + 1] = { "bulb" .. i, SET * socket(i).Position, bulb(i), "hat" }
		end
		list[6] = {
			"punch",
			SET * V(0.1, 0.86, 0.1),
			function(s, own)
				-- It lies loose in the hollow of the cushion.
				local z =
					Act.spring(own, "z", math.clamp(s.jolt.X * 0.07 - s.turn * 0.08, -16, 16), 8, 0.14, s.dt)
				local y = Act.spring(own, "y", math.clamp(-s.jolt.Y * 0.0022, -0.02, 0.24), 12, 0.16, s.dt)
				return CFrame.new(0, max(y, -0.02), 0) * CFrame.Angles(0, rad(z * 1.6), rad(z * 0.4))
			end,
			"hat",
		}
		local act = Act.new(w, list)
		local back = SET:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local r = sqrt(p.X * p.X + p.Z * p.Z)
			if p.Y < 0 then
				return if p.Y < -0.2 then -1 else 3 * p.Y - (1.0 - min(r, 1.0)) * 2
			end
			return max(r - 1.03, p.Y - 0.66)
		end)
		local function put(shape: any, name: string, at: CFrame?, bind: any, more: any?)
			local place = SET * (at or CFrame.identity)
			local own = Small.at(w, place.Position, place.Rotation)
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.034, "satin"
			own.tones = false
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The cushion: eight chambers, blown up so far that the welds disappear in it ──
		local top = w.Loft.make({
			{ 0.3, 1.06 },
			{ 0.38, 1.28 },
			{ 0.52, 1.5 },
			{ 0.66, 1.52 },
			{ 0.78, 1.36 },
			{ 0.84, 1.0 },
			{ 0.8, 0.5 },
			{ 0.74, 0.02 },
		}, {
			sides = if far then 12 else 32,
			crisp = 180,
			bottom = false,
			top = false,
			colour = foil,
			wave = function(degrees, row)
				if far or row == 1 then
					return 1
				end
				return 1 - 0.09 * abs(cos(rad(degrees * 4))) ^ 7 * (if row > 6 then 0.5 else 1)
			end,
		})
		if not far then
			Foil.mirror(w, top, foil, {
				calm = 0.2,
				reach = 0.1,
				step = 0.13,
				seam = 0.02,
				weld = function(x: number, y: number, z: number): (number, number)
					local r = sqrt(x * x + z * z)
					local a = (math.deg(math.atan2(x, -z)) / 45 + 0.5) % 1 - 0.5
					return abs(rad(a * 45) * r), r + y
				end,
			})
		end
		put(top, "cushion", nil, act.hat)

		-- ── The band, and gold cord above and below ──
		local band = w.Loft.make({
			{ -0.06, BAND - 0.12 },
			{ -0.08, BAND },
			{ -0.02, BAND + 0.05 },
			{ 0.05, BAND + 0.01 },
			{ 0.35, BAND + 0.01 },
			{ 0.42, BAND + 0.05 },
			{ 0.47, BAND - 0.02 },
		}, {
			sides = if far then 12 else 24,
			crisp = 60,
			bottom = false,
			top = false,
			colour = function(row)
				return if row == 4 then red else gold
			end,
		})
		put(band, "band", nil, act.hat, { finish = "matt" })

		-- ── The peak: somebody has tried out the punch on it, a star, a heart, a ring ──
		local peak = w.Loft.make({
			{ 0.0, BAND - 0.06 },
			{ -0.1, BAND + 0.42 },
			{ -0.07, BAND + 0.48 },
			{ -0.02, BAND + 0.44 },
			{ 0.08, BAND - 0.04 },
		}, {
			sides = if far then 6 else 16,
			crisp = 60,
			bottom = false,
			top = false,
			colour = dark,
			from = -62,
			to = 62,
			wave = function(degrees, row)
				-- Wide before, nothing at the temples.
				local k = max(0, cos(rad(degrees) * 1.45)) ^ 0.7
				return if row == 1 or row == 5 then 1 else (BAND + (0.42 * k)) / (BAND + 0.42)
			end,
			lift = function(degrees, row)
				return if row == 1 or row == 5 then 0 else -0.12 * sin(rad(degrees)) ^ 2
			end,
		})
		if not far then
			Cut.split(peak, function(x, _, z)
				local best = -1
				local u, v = x - 0.02, z + 1.36
				local a, r = math.atan2(u, -v), sqrt(u * u + v * v)
				best = max(best, 0.062 + 0.05 * abs((a / (2 * math.pi) * 5) % 1 - 0.5) * 2 - r)
				u, v = abs(x - 0.36), -(z + 1.27)
				best = max(
					best,
					0.052 - sqrt((u - 0.038) ^ 2 + (v - 0.025) ^ 2),
					min(0.076 - u + min(v, 0), 0.03 - v)
				)
				u, v = x + 0.33, z + 1.29
				return max(best, 0.068 - sqrt(u * u + v * v))
			end, gold)
		end
		put(peak, "peak", nil, act.hat)

		-- ── The bulbs in their sockets ──
		for i, one in BULBS do
			local at = socket(i)
			put(
				Small.move(
					w,
					w.Loft.make({
						{ -0.1, 0.2 },
						{ 0.02, 0.235 },
						{ 0.08, 0.2 },
					}, {
						sides = if far then 3 else 10,
						bottom = false,
						top = false,
						crisp = 50,
						colour = gold,
					}),
					CFrame.Angles(rad(-90), 0, 0)
				),
				"socket",
				at,
				act.hat,
				{ far = false, line = 0.024 }
			)
			local ball = Small.ball(w, 0.225, one[2], { sides = 10, rows = 7 })
			if not far then
				-- Lit: white hot in the middle. Its other half is out, with one dull light on it.
				Cut.split(ball, function(x, y, z)
					return if z > 0 then -1 else 0.105 - sqrt(x * x + (y + 0.02) ^ 2)
				end, mix(one[2], white, 0.8))
				Cut.split(ball, function(_, _, z)
					return z - 0.03
				end, mix(one[2], dark, 0.78))
				Cut.split(ball, function(x, y, z)
					return if z < 0 then -1 else 0.035 - sqrt((x - 0.05) ^ 2 + (y + 0.09) ^ 2)
				end, mix(dark, white, 0.5))
			end
			put(ball, "bulb", at * CFrame.new(0, 0, -0.06), act["bulb" .. i], { line = 0.028 })
		end

		if far then
			return
		end
		-- ── The punch on top: two jaws, two handles ──
		for side = 1, -1, -2 do
			local half = Small.plate(
				w,
				Small.smooth({
					{ 0, 0.1 },
					{ 0.07, 0.34 },
					{ 0.13, 0.4 },
					{ 0.17, 0.3 },
					{ 0.12, 0.04 },
					{ 0.2, -0.24 },
					{ 0.25, -0.6 },
					{ 0.17, -0.63 },
					{ 0.09, -0.26 },
					{ -0.04, -0.06 },
				}, if far then 1 else 2),
				{ thick = 0.13, rings = 2, middle = { 0.09, -0.08 }, colour = steel }
			)
			Cut.split(half, function(_, y)
				return -0.3 - y
			end, red)
			put(
				Small.move(
					w,
					half,
					CFrame.Angles(0, if side > 0 then 0 else math.pi, 0) * CFrame.new(0, 0, -0.03)
				),
				"punch",
				CFrame.new(0.1, 0.93, 0.05) * CFrame.Angles(0, rad(52), 0) * CFrame.Angles(rad(-90), 0, 0),
				act.punch,
				{ line = 0.026 }
			)
		end
	end,
}
