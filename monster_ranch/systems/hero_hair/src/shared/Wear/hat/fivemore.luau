--!native
--[[
	Five More Minutes: a sleeping mask, pushed up on the forehead, and behind it five fat curlers, wound in wool. She is up; the mask is
	not. It has drawn itself two shut eyes, and now and then it yawns, and while it yawns the curlers swell.
	For whoever beats Dolly Curl, who yawns before she gets bigger. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Plush = require(Systems.HeroWear.Build.Plush)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt

local JOY = { star = 1.6, gift = 1.6, cheer = 1.8, love = 1.4, laugh = 1.4 }
-- The mask lies on the brow, tipped back with it.
local MASK = CFrame.new(0, 0.93, -0.98) * CFrame.Angles(rad(38), 0, 0)
local JAW = V(0, -0.2, -0.1) -- where its mouth is hinged

-- The curlers: { middle, turned about up, tilted, half as long, as thick, colour }
local ROLLS = {
	{ V(0, 1.36, -0.3), 0, 0, 0.62, 0.32, 1 },
	{ V(0.03, 1.42, 0.38), 0, 3, 0.68, 0.36, 2 },
	{ V(-0.02, 1.02, 0.98), 0, -3, 0.62, 0.34, 3 },
	{ V(1.04, 1.02, 0.14), 90, 0, 0.5, 0.3, 3 },
	{ V(-1.04, 1.02, 0.14), 90, 0, 0.5, 0.3, 2 },
}

-- How wide the yawn is, 0 .. 1.
local function yawn(s: any): number
	local joy = JOY[s.event]
	local t = if joy and s.since < joy then s.since else s.time % 7.7 - 4.6
	return if t < 0 then 0 else Act.keys(t, { { 0, 0 }, { 0.7, 1 }, { 1.25, 1 }, { 1.6, 0 } })
end

local function roll(i: number): (any, any) -> CFrame
	local out = (ROLLS[i][1] - V(0, 0.3, 0)).Unit
	return function(s, own)
		local much = yawn(s)
		local x =
			Act.spring(own, "x", math.clamp(s.jolt.Y * -0.0014, -0.05, 0.1) + 0.13 * much, 13, 0.2, s.dt)
		local r = Act.spring(own, "r", math.clamp(s.jolt.Z * 0.08 + s.air.Z * 0.6, -16, 20), 11, 0.16, s.dt)
		local way = CFrame.Angles(0, rad(ROLLS[i][2]), 0)
		return CFrame.new(out * x)
			* way
			* CFrame.Angles(rad(r), 0, rad(3 * much * sin(s.time * 21 + i * 2)))
			* way:Inverse()
	end
end

return {
	id = "fivemore",
	slot = "hat",
	name = "Five More Minutes",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local far, mix, Cut = w.far, w.Colour.mix, w.Cut
		local satin, seam, lash, mouth, tongue = 0x8E7BEA, 0xFFE3A6, 0x33265E, 0x5A1F4A, 0xFF8FA0
		local WOOL = { 0xFFC2D6, 0xFFE9B4, 0xB9E9E2 }
		local HOLE = mix(lash, satin, 0.2)
		local list: { any } = {
			{ "hat", V(0, 0.8, 0), Act.loose({ much = 0.5 }) },
			{
				"jaw",
				MASK * JAW,
				function(s)
					local turn = MASK.Rotation
					return turn * CFrame.Angles(rad(-74 * yawn(s)), 0, 0) * turn:Inverse()
				end,
				"hat",
			},
		}
		for i, one in ROLLS do
			list[i + 2] = { "roll" .. i, one[1], roll(i), "hat" }
		end
		local act = Act.new(w, list)
		Press(w, function(a, b, z)
			-- Under the rolls lies the hair that is wound on them.
			local r = sqrt(a * a + z * z)
			return if b < 0.72 then -1 else max(r - 1.1 + max(0, b - 0.7) * 0.8, b - 1.25)
		end)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0))
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.034, "matt"
			own.tones = { tint = Plush.tone }
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The curlers: wool wound round and round, at both ends one sees the holes of the tube ──
		for i, one in ROLLS do
			local long, r = one[4], one[5]
			local rows = {}
			rows[1] = { -long - 0.03, r * 0.52 }
			rows[2] = { -long, r * 0.7 }
			local many = if far then 2 else 6
			for k = 0, many do
				local t = -1 + 2 * k / many
				rows[#rows + 1] = { t * (long - 0.07), r * (1.06 - 0.16 * t * t) }
			end
			rows[#rows + 1] = { long, r * 0.7 }
			rows[#rows + 1] = { long + 0.03, r * 0.52 }
			local colour = WOOL[one[6]]
			local shape = w.Loft.make(rows, { sides = if far then 6 else 11, crisp = 50, colour = colour })
			Cut.split(shape, function(x, y, z)
				return if abs(y) < long - 0.03 then -1 else r * 0.62 - sqrt(x * x + z * z)
			end, satin)
			if not far then
				Cut.split(shape, function(x, y, z)
					return if abs(y) < long - 0.03 then -1 else r * 0.36 - sqrt(x * x + z * z)
				end, HOLE)
				-- Every turn of the wool lies a little askew over the one before.
				Cut.split(shape, function(x, y, z)
					local d = sqrt(x * x + z * z)
					if abs(y) > long - 0.06 or d < r * 0.7 then
						return -1
					end
					local k = ((y + 0.05 * sin(math.atan2(x, z) + i)) / 0.17 + 0.5) % 1 - 0.5
					return 0.017 + 0.012 * sin(math.atan2(x, z) * 2 + i) - abs(k) * 0.17
				end, mix(Plush.tone(colour), lash, 0.12))
			end
			local place = CFrame.new(one[1])
				* CFrame.Angles(0, rad(one[2]), rad(one[3]))
				* CFrame.Angles(0, 0, rad(90))
			put(Small.move(w, shape, place), "curler", act["roll" .. i])
		end

		-- ── The mask: a cushion with a light seam; behind it the ribbon goes round her head ──
		local outline = Small.smooth({
			{ 0, 0.27 },
			{ 0.42, 0.33 },
			{ 0.8, 0.22 },
			{ 0.88, -0.04 },
			{ 0.68, -0.28 },
			{ 0.3, -0.3 },
			{ 0, -0.23 },
			{ -0.3, -0.3 },
			{ -0.68, -0.28 },
			{ -0.88, -0.04 },
			{ -0.8, 0.22 },
			{ -0.42, 0.33 },
		}, if far then 1 else 3)
		-- (Bent around her brow.)
		local function bent(x: number): number
			return 0.34 * x * x
		end
		local mask = Small.plate(w, outline, { thick = 0.26, rings = 4, middle = { 0, 0 }, colour = satin })
		if not far then
			Cut.split(mask, function(x, y, z)
				if z > 0.02 then
					return -1
				end
				-- Two shut eyes, a bow each, with three lashes.
				local u, v = abs(x) - 0.45, y - 0.05
				local d = sqrt(u * u + (v - 0.1) ^ 2)
				local best = if v < 0.06 then 0.021 - abs(d - 0.19) else -1
				for _, one in { -34, 0, 34 } do
					local s, c = sin(rad(one)), cos(rad(one))
					local along, off = u * s - (v - 0.1) * c, u * c + (v - 0.1) * s
					best = max(best, min(0.016 - abs(off), 0.29 - along, along - 0.18))
				end
				return best
			end, lash)
			Cut.split(mask, function(x, y, z)
				return if z > 0.02 then -1 else 0.115 - sqrt((x / 0.95) ^ 2 + ((y + 0.1) / 0.85) ^ 2)
			end, mouth)
			Cut.split(mask, function(x, y, z)
				return if z > 0.02
					then -1
					else min(0.07 - sqrt(x * x + (y + 0.17) ^ 2), 0.1 - sqrt(x * x + (y + 0.1) ^ 2))
			end, tongue)
		end
		for i = 1, #mask.x do
			mask.z[i] += bent(mask.x[i])
		end
		mask:Touch()
		put(Small.move(w, mask, MASK), "mask", act.hat, { finish = "satin" })
		if not far then
			-- Its lower lip: shut, it covers the mouth.
			local lip = Small.plate(
				w,
				Small.smooth({
					{ 0, 0.21 },
					{ 0.13, 0.17 },
					{ 0.17, 0.06 },
					{ 0.11, -0.03 },
					{ 0, -0.05 },
					{ -0.11, -0.03 },
					{ -0.17, 0.06 },
					{ -0.13, 0.17 },
				}, 2),
				{ thick = 0.07, rings = 2, colour = mix(satin, 0xFFFFFF, 0.16) }
			)
			Cut.split(lip, function(x, y, z)
				return if z > 0
					then -1
					else 0.014 - abs(sqrt(x * x + (y - 0.13) ^ 2) - 0.08) - max(0, y - 0.1)
			end, lash)
			put(
				Small.move(w, lip, MASK * CFrame.new(JAW + V(0, 0.02, -0.045))),
				"lip",
				act.jaw,
				{ line = 0.018 }
			)
		end
		local ribbon = {}
		local many = if far then 9 else 18
		for k = 0, many do
			local a = rad(48 + 264 * k / many)
			ribbon[k + 1] = { a, 0.86 - 0.34 * max(0, -cos(a)) }
		end
		local strap = w.Shape.new()
		local owner = strap:Part("rod")
		local before: { number }? = nil
		for _, p in ribbon do
			local r = 1.17 + 0.02 * cos(p[1])
			local x, z = sin(p[1]) * r, -cos(p[1]) * r + 0.03
			local now_ = { strap:Vertex(x, p[2] + 0.075, z), strap:Vertex(x, p[2] - 0.075, z) }
			if before then
				strap:Quad(before[1], now_[1], now_[2], before[2], seam, -1, owner)
				strap:Quad(before[1], before[2], now_[2], now_[1], seam, -1, owner)
			end
			before = now_
		end
		strap:Touch()
		put(strap, "strap", act.hat, { line = 0.024 })
	end,
}
