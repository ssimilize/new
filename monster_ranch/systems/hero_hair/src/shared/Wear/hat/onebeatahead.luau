--!native
--[[
	One Beat Ahead: a top hat of silver satin, and leaning over its shoulder its own shadow, flat, black, and a head taller. The shadow
	bows first; the hat bows half a second later and thinks it was its own idea. It has two small eyes, before and behind.
	For whoever beats The Top Hat, whose shadow says what he will do one beat ahead. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Film = require(Systems.HeroWear.Build.Film)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt

local SET = CFrame.new(0.06, 0.8, 0.06) * CFrame.Angles(rad(6), 0, 0) * CFrame.Angles(0, 0, rad(-7))
local CROWN, HIGH, BRIM = 0.93, 1.16, 1.46
-- The shadow stands behind the hat, to her left, and leans over it.
local SHADOW = CFrame.new(-0.42, 0.06, 1.02) * CFrame.Angles(rad(-8), rad(10), rad(13))
local JOY = { star = 1.8, gift = 1.8, cheer = 2.2, love = 1.6, laugh = 1.6 }

-- How far something has bowed (0 .. 1) so many seconds after it began: down, there for a moment, up.
local function bow(t: number): number
	return if t < 0
		then 0
		else Act.keys(t, { { 0, 0 }, { 0.24, 1 }, { 0.62, 1 }, { 0.92, -0.14 }, { 1.1, 0 } })
end
local function bows(late: number, much: number, loose: any?): (any, any) -> CFrame
	return function(s, own)
		local joy = JOY[s.event]
		local t = if joy and s.since < joy then s.since else s.time % 6.1 - 3.5
		-- (In pictures, twelve a second, as everything in Film City.)
		local k = Film.held(own, "bow" .. late, bow(t - late), s)
		local lag =
			Act.spring(own, "lag", math.clamp(s.jolt.X * 0.05 - s.turn * 0.04, -12, 12), 10, 0.2, s.dt)
		local place = CFrame.Angles(rad(-much * k), 0, rad(if loose then 0 else lag))
		return if loose then loose(s, own) * place else place
	end
end

return {
	id = "onebeatahead",
	slot = "hat",
	name = "One Beat Ahead",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local far, Cut = w.far, w.Cut
		local silver, dark, black, white, light = 0xC9C9D6, 0x8C8C9C, 0x1B1B24, 0xFAF8F0, 0xFFFFFF
		local act = Act.new(w, {
			-- Both turn about the front of the brim: a hat bows by its edge.
			{ "hat", SET * V(0, 0.05, -0.9), bows(0.5, 15, Act.loose({ much = 0.8 })) },
			{ "shadow", SET * SHADOW * V(0, 0.06, 0), bows(0, 34), "hat" },
		})
		local back = SET:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local r = sqrt(p.X * p.X + p.Z * p.Z)
			if p.Y < 0 then
				return if p.Y < -0.2 then -1 else 3 * p.Y - (0.88 - min(r, 0.88)) * 2
			end
			return max(r - 0.88, p.Y - HIGH + 0.06)
		end)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0), SET)
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.036, "satin"
			own.tones = { tint = Film.tone }
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The hat: drawn in at the waist, wide above, its brim rolled up at both sides ──
		local rows = {
			{ -0.03, CROWN - 0.09 },
			{ -0.05, 1.2 },
			{ -0.05, BRIM - 0.03 },
			{ 0.0, BRIM + 0.02 },
			{ 0.05, BRIM - 0.04 },
			{ 0.05, 1.2 },
			{ 0.08, CROWN + 0.02 },
			{ 0.36, CROWN - 0.05 },
			{ 0.7, CROWN - 0.02 },
			{ HIGH - 0.03, CROWN + 0.13 },
			{ HIGH + 0.02, CROWN + 0.09 },
			{ HIGH, CROWN - 0.02 },
			{ HIGH - 0.02, 0.02 },
		}
		local hat = w.Loft.make(rows, {
			sides = if far then 12 else 28,
			crisp = 60,
			bottom = false,
			top = false,
			colour = silver,
			lift = function(degrees, row)
				if row < 2 or row > 6 then
					return 0
				end
				local out = if row == 2 or row == 6 then 0.25 else 1
				return out * (0.17 * sin(rad(degrees)) ^ 2 - 0.05 * cos(rad(degrees)) ^ 2)
			end,
		})
		if not far then
			-- Satin: hard streaks of light down the crown, a dark one beside each.
			for _, one in { { 0.115, dark, 0.13 }, { 0, light, 0.075 } } do
				Cut.split(hat, function(x, y, z)
					local r = sqrt(x * x + z * z)
					if r > CROWN + 0.2 or y > HIGH - 0.01 or y < 0.1 then
						return -1
					end
					local best = -1
					for _, at in { -34, 58, 142, 214 } do
						local off = (math.deg(math.atan2(x, -z)) - at + 180) % 360 - 180
						best = max(
							best,
							one[3] * (0.75 + 0.35 * sin(y * 5 + at)) - abs(rad(off) * CROWN - one[1])
						)
					end
					return best
				end, one[2])
			end
		end
		-- The band is a strip of film: holes along both edges, empty pictures between them.
		Cut.split(hat, function(x, y, z)
			return if sqrt(x * x + z * z) > CROWN + 0.04 then -1 else 0.165 - abs(y - 0.255)
		end, black)
		if not far then
			Cut.split(hat, function(x, y, z)
				if sqrt(x * x + z * z) > CROWN + 0.04 then
					return -1
				end
				local turn = math.atan2(x, -z) / (2 * math.pi)
				local u = (turn * 14 % 1 - 0.5) * 5.6 / 14
				local h = (turn * 28 % 1 - 0.5) * 5.6 / 28
				local v = y - 0.255
				return max(
					min(0.155 - abs(u), 0.076 - abs(v)),
					min(0.052 - abs(h), 0.022 - abs(abs(v) - 0.118))
				)
			end, white)
		end
		put(hat, "hat", act.hat)

		-- ── Its shadow: cut out of nothing, with a thin edge of light ──
		local half = {
			{ 0.86, 0.06 },
			{ 1.36, 0.2 },
			{ 1.6, 0.34 },
			{ 1.68, 0.26 },
			{ 1.5, 0.06 },
			{ 1.0, -0.12 },
			{ 0.4, -0.18 },
		}
		local crown = { { 0.96, 1.62 }, { 0.84, 0.92 }, { 0.8, 0.4 } }
		local outline = {}
		for _, p in crown do
			table.insert(outline, { p[1], p[2] })
		end
		for _, p in half do
			table.insert(outline, { p[1], p[2] })
		end
		for i = #half, 1, -1 do
			table.insert(outline, { -half[i][1], half[i][2] })
		end
		for i = #crown, 1, -1 do
			table.insert(outline, { -crown[i][1], crown[i][2] })
		end
		local flat = Small.slab(w, outline, {
			thick = 0.09,
			rim = 0.055,
			side = white,
			border = white,
			face = black,
			middle = { 0, 0.42 },
		})
		-- Two eyes that look at the hat, from both sides.
		if not far then
			Cut.split(flat, function(x, y, z)
				if abs(z) < 0.03 then
					return -1
				end
				return 0.115 - sqrt((abs(x - 0.06) - 0.24) ^ 2 + ((y - 0.98) / 1.5) ^ 2)
			end, white)
			Cut.split(flat, function(x, y, z)
				if abs(z) < 0.03 then
					return -1
				end
				return 0.055 - sqrt((abs(x - 0.06) - 0.2) ^ 2 + ((y - 0.93) / 1.4) ^ 2)
			end, black)
		end
		put(
			Small.move(w, flat, SHADOW),
			"shadow",
			act.shadow,
			{ line = 0.024, tones = false, finish = "matt" }
		)
	end,
}
