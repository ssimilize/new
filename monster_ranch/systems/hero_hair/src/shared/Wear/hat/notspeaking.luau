--!native
--[[
	Not Speaking to Blue: the head of a bear cub, painted in one go in wet umber. Then somebody left one blue stroke on its left ear, and
	since then it is offended: the nose looks to the other side, the eyes are shut, and the ear is folded away. Every few seconds it peeks at
	the blue once more, and turns away even farther.
	For whoever beats Umber Cub, who sulks after every loss. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Paint = require(Systems.HeroWear.Build.Paint)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt

local NOSE = V(0.02, 0.98, -1.12) -- where the muzzle grows out of the brow
local EAR = V(0.86, 1.46, 0.12)
local JOY = { star = 1.8, gift = 1.8, cheer = 2, love = 1.8, laugh = 1.4 }

-- -1: it looks away. 0 .. 1: it peeks at the blue ear.
local function mood(s: any): number
	local joy = JOY[s.event]
	if joy and s.since < joy then
		return Act.keys(s.since, { { 0, -1 }, { 0.2, 0.9 }, { joy - 0.3, 0.9 }, { joy, -1 } })
	end
	return Act.keys(
		s.time % 7.9 - 4.6,
		{ { 0, -1 }, { 0.5, 0.5 }, { 1.15, 0.5 }, { 1.3, -1.35 }, { 1.9, -1.35 }, { 2.5, -1 } }
	)
end

local function nose(s: any, own: any): CFrame
	local m = Act.spring(own, "m", mood(s), 15, 0.3, s.dt)
	local up = Act.spring(own, "up", math.clamp(-s.jolt.Y * 0.05, -7, 9), 13, 0.2, s.dt)
	-- Offended: high and to her right.
	return CFrame.Angles(rad(up + max(-m, 0) * 9), rad(m * 21), 0)
end

local function ear(side: number): (any, any) -> CFrame
	return function(s, own)
		local lag =
			Act.spring(own, "lag", math.clamp(s.jolt.Y * 0.08 + s.air.Y * 0.4, -18, 14), 14, 0.16, s.dt)
		local back =
			Act.spring(own, "back", math.clamp(s.air.Z * 1.1 + s.jolt.Z * 0.06, -12, 34), 13, 0.16, s.dt)
		local fold = 0
		if side < 0 then
			-- The one with the stroke lies down, as far from the paint as an ear can get.
			fold = Act.spring(own, "fold", 52 - 26 * max(mood(s), 0) + 1.2 * sin(s.time * 31), 12, 0.28, s.dt)
		end
		return CFrame.Angles(rad(back), 0, rad(-(fold + lag) * side))
	end
end

return {
	id = "notspeaking",
	slot = "hat",
	name = "Not Speaking to Blue",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local far, mix, Cut = w.far, w.Colour.mix, w.Cut
		local umber, light, deep, sand, dark, blue =
			0x9A5F38, 0xBF7F4A, 0x75422B, 0xF0CB94, 0x3A2030, 0x2E6BFF
		local act = Act.new(w, {
			{ "hat", V(0, 0.5, 0.06), Act.loose({ much = 0.7 }) },
			{ "nose", NOSE, nose, "hat" },
			{ "right", EAR, ear(1), "hat" },
			{ "left", EAR * V(-1, 1, 1), ear(-1), "hat" },
		})
		Press(w, function(a, b, z)
			local r = sqrt(a * a + (z - 0.05) ^ 2)
			if b < 0.42 then
				return if b < 0.2 then -1 else 3 * (b - 0.42) - (1.1 - min(r, 1.1)) * 2
			end
			return max(r - 1.2 + 0.7 * max(0, b - 0.7) ^ 1.4, b - 1.4)
		end)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0))
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.036, "matt"
			own.tones = { tint = Paint.tone }
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end
		local function strokes(shape: any, uv: any, seed: number, base: number)
			if far then
				return
			end
			-- One colour, but never the same twice: every stroke took a little more or less with it.
			Paint.on(
				w,
				shape,
				Paint.cloth(w, {
					uv = uv,
					seed = seed,
					wide = 0.17,
					long = 0.42,
					turn = 0.2,
					colour = function(u: number, v: number): number
						local k = math.noise(u * 2.3 + seed, v * 1.6, 0.7)
						return if k > 0.16
							then mix(base, light, 0.75)
							elseif k < -0.2 then mix(base, deep, 0.6)
							else base
					end,
				})
			)
		end

		-- ── The head: a round cap, its edge is where the brush was lifted ──
		local head = w.Loft.make({
			{ 0.26, 1.22 },
			{ 0.2, 1.33 },
			{ 0.28, 1.42 },
			{ 0.5, 1.46 },
			{ 0.82, 1.43 },
			{ 1.12, 1.3 },
			{ 1.36, 1.06 },
			{ 1.54, 0.7 },
			{ 1.62, 0.32 },
			{ 1.64, 0.02 },
		}, {
			sides = if far then 12 else 28,
			crisp = 180,
			bottom = false,
			top = false,
			colour = umber,
			lift = function(degrees, row)
				local k = if row <= 4 then 1 else 0
				-- (Up over the brow, down over her ears and at the back.)
				return k
					* (
						0.12 * cos(rad(degrees))
						- 0.09 * cos(rad(degrees * 2))
						+ (if far then 0 else 0.035 * sin(rad(degrees * 9)) * (if row <= 3 then 1 else 0.3))
					)
			end,
		})
		strokes(head, function(x: number, y: number, z: number): (number, number)
			return math.atan2(x, -z) * 1.35, y + 0.35 * sqrt(x * x + z * z)
		end, 3, umber)
		if not far then
			-- Eyes shut, brows down: two bows and two bars, and both look the other way.
			Cut.split(head, function(x, y, z)
				if z > 0 or y < 0.6 then
					return -1
				end
				local a = math.atan2(x, -z) * 1.42 - 0.07
				local u, v = abs(a) - 0.5, y - 1.0
				local lid = if v < 0.03 then 0.026 - abs(sqrt(u * u + (v - 0.04) ^ 2) - 0.13) else -1
				local p, q = u * 0.92 - (v - 0.23) * 0.39, (v - 0.23) * 0.92 + u * -0.39
				return max(lid, min(0.045 - abs(q), 0.19 - abs(p)))
			end, dark)
		end
		put(w.Shape.new():Add(head, CFrame.new(0, 0, 0.05)), "head", act.hat)

		-- ── The muzzle: light sand, a wet nose, the corners of its mouth far below ──
		local muzzle = Small.ball(w, 0.4, sand, { sides = 14, rows = 8, flat = 0.76, front = 0.95 })
		Cut.split(muzzle, function(x, y, z)
			return if z > 0 then -1 else 0.15 - sqrt((x * 0.82) ^ 2 + ((y - 0.13) * 1.25) ^ 2)
		end, dark)
		if not far then
			Cut.split(muzzle, function(x, y, z)
				if z > 0 then
					return -1
				end
				local bow = 0.02 - abs(sqrt(x * x + (y + 0.21) ^ 2) - 0.14)
				return max(if y > -0.19 then bow else -1, min(0.014 - abs(x), 0.06 - abs(y + 0.03)))
			end, dark)
			Cut.split(muzzle, function(x, y, z)
				return if z > 0 then -1 else 0.036 - sqrt((x + 0.05) ^ 2 + ((y - 0.19) * 1.5) ^ 2)
			end, 0xFFFFFF)
		end
		put(
			Small.move(w, muzzle, CFrame.new(NOSE + V(0, -0.02, -0.27)) * CFrame.Angles(rad(12), 0, 0)),
			"muzzle",
			act.nose
		)

		-- ── The ears; over the left one goes the stroke ──
		for side = 1, -1, -2 do
			local outline = Small.smooth({
				{ -0.24, -0.06 },
				{ -0.4, 0.2 },
				{ -0.32, 0.46 },
				{ 0, 0.62 },
				{ 0.32, 0.46 },
				{ 0.4, 0.2 },
				{ 0.24, -0.06 },
			}, if far then 1 else 3)
			local one =
				Small.plate(w, outline, { thick = 0.26, rings = 4, middle = { 0, 0.26 }, colour = umber })
			strokes(one, function(x: number, y: number): (number, number)
				return x, y
			end, 8 + side, umber)
			Cut.split(one, function(x, y, z)
				return if z > 0 then -1 else 0.21 - sqrt(x * x + (y - 0.24) ^ 2)
			end, sand)
			if side < 0 then
				-- Broad, with loose bristles at its end, before and behind.
				Cut.split(one, function(x, y)
					local u, v = x * 0.8 + (y - 0.3) * 0.6, (y - 0.3) * 0.8 - x * 0.6
					local ragged = if far then 0 else 0.07 * sin(v * 62) * math.clamp(u * 3, 0, 1)
					return min(0.13 - abs(v) + 0.012 * sin(u * 14), 0.42 + ragged - u, u + 0.46)
				end, blue)
				if not far then
					Cut.split(one, function(x, y)
						local u, v = x * 0.8 + (y - 0.3) * 0.6, (y - 0.3) * 0.8 - x * 0.6
						return min(0.016 - abs(v - 0.055), 0.2 - abs(u + 0.05))
					end, mix(blue, 0xFFFFFF, 0.6))
				end
			end
			local at = V(EAR.X * side, EAR.Y, EAR.Z)
			put(
				Small.move(
					w,
					one,
					CFrame.new(at + V(0, -0.1, 0)) * CFrame.Angles(0, rad(-16 * side), rad(-26 * side))
				),
				"ear",
				act[if side > 0 then "right" else "left"]
			)
		end
	end,
}
