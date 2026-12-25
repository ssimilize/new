--!native
--[[
	Just Missed: a helmet kneaded of red clay with the horns of a ram, and at its back a target of three rolls. Three darts are in it, all
	beside the target. Every few seconds one of them pulls itself out, takes aim with great care, flies, and the target has just moved over.
	For whoever beats Bullseye, who aims at where you were. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Clay = require(Systems.HeroWear.Build.Clay)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, max, min, sqrt = math.rad, math.sin, math.cos, math.max, math.min, math.sqrt

local AXIS = V(0, 0.62, 0.05) -- target and dart go round the head on this height
local ASIDE = 29 -- degrees from the middle of her back to where the target stands
local TURN = 6.6 -- seconds from one miss to the next
local HITS = 5.4 -- when in these the dart arrives

local function when(s: any): (number, number)
	local t = s.time / TURN
	return (t % 1) * TURN, if math.floor(t) % 2 == 0 then 1 else -1
end

local function target(s: any, own: any): CFrame
	local t, side = when(s)
	-- Over at the last moment, with a small hop.
	local go = Act.soft((t - HITS + 0.13) / 0.17)
	local hop = 0.16 * sin(math.pi * math.clamp((t - HITS + 0.13) / 0.24, 0, 1))
	local shy = if t > 4.3 and t < HITS - 0.13 then 1.2 * sin(s.time * 41) else 0
	local lag = Act.spring(own, "lag", math.clamp(s.jolt.X * 0.04 - s.turn * 0.03, -7, 7), 12, 0.2, s.dt)
	return CFrame.Angles(0, rad(side * ASIDE * (1 - 2 * go) + shy), 0)
		* CFrame.new(0, hop, 0)
		* CFrame.Angles(0, 0, rad(lag))
end

local function dart(s: any): CFrame
	local t, side = when(s)
	-- Out with a jerk, back, over to the other side, a moment of aiming, in.
	local out = Act.keys(
		t,
		{ { 3.7, 0 }, { 3.85, 0.3 }, { 4.5, 0.85 }, { 5.2, 0.95 }, { HITS - 0.08, 1.05 }, { HITS, 0 } }
	)
	local over = Act.keys(t, { { 3.95, -1 }, { 4.7, 1 } })
	local since = if t >= HITS then t - HITS else t + TURN - HITS
	local shake = if out == 0 then 15 * math.exp(-since * 5) * sin(since * 44) else 0
	local aim = if t > 4.6 and t < HITS then 0.03 * sin(s.time * 9) else 0
	return CFrame.Angles(0, rad(side * ASIDE * over), 0)
		* CFrame.new(0, aim, out)
		* CFrame.new(0, 0, 1.3)
		* CFrame.Angles(rad(shake), 0, 0)
		* CFrame.new(0, 0, -1.3)
end

local HORN = {
	V(0.62, 1.12, 0.02),
	V(1.0, 1.52, 0.04),
	V(1.46, 1.58, 0.16),
	V(1.78, 1.24, 0.32),
	V(1.72, 0.82, 0.44),
	V(1.44, 0.72, 0.42),
	V(1.36, 0.94, 0.32),
}

return {
	id = "justmissed",
	slot = "hat",
	name = "Just Missed",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local far, mix = w.far, w.Colour.mix
		local brick, cream, red, blue, yellow, green =
			0xD9693A, 0xFFF0D2, 0xE8334F, 0x3F7FE0, 0xFFC93C, 0x86C740
		local act = Act.new(w, {
			{ "hat", V(0, 0.6, 0.06), Act.loose({ much = 0.7 }) },
			{ "target", AXIS, target, "hat" },
			{ "dart", AXIS, dart, "hat" },
		})
		Press(w, function(a, b, z)
			local r = sqrt(a * a + (z - 0.03) ^ 2)
			if b < 0.36 then
				return if b < 0.14 then -1 else 3 * (b - 0.36) - (1.1 - min(r, 1.1)) * 2
			end
			return max(r - 1.16 + 0.8 * max(0, b - 0.6) ^ 1.5, b - 1.3)
		end)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0))
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.036, "matt"
			own.tones = { tint = Clay.tone }
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The helmet: nothing about it is even ──
		local rows = {
			{ 0.2, 1.2 },
			{ 0.14, 1.3 },
			{ 0.22, 1.39 },
			{ 0.36, 1.38 },
			{ 0.44, 1.29 },
			{ 0.7, 1.27 },
			{ 1.0, 1.14 },
			{ 1.24, 0.9 },
			{ 1.4, 0.52 },
			{ 1.45, 0.02 },
		}
		local dome = w.Loft.make(rows, {
			sides = if far then 12 else 24,
			crisp = 180,
			bottom = false,
			top = false,
			colour = brick,
			wave = function(degrees, row)
				return if far
					then 1
					else 1 + 0.03 * math.noise(
						sin(rad(degrees)) * 1.7 + row,
						cos(rad(degrees)) * 1.7,
						row * 0.6
					)
			end,
			lift = function(degrees, row)
				return if row > 5 then 0 else -0.06 * cos(rad(degrees * 2)) + 0.05 * cos(rad(degrees))
			end,
		})
		local clay = Clay.new(w, {
			seed = 5,
			prints = {
				{
					at = V(0.42, 0.9, -1.1),
					out = V(0.36, 0.3, -1),
					up = V(0.2, 1, 0),
					size = 0.26,
					deep = 0.05,
				},
				{
					at = V(-0.62, 1.12, -0.6),
					out = V(-0.5, 0.8, -0.5),
					up = V(0, 1, -1),
					size = 0.22,
					deep = 0.05,
				},
			},
		})
		clay:Paint(dome, brick, {
			streak = cream,
			streaks = {
				{ -0.5, 0.72, -1.1, 0.3, 0.045, 18 },
				{ 0.2, 1.06, 1.0, 0.3, 0.045, -20 },
				{ -0.7, 0.64, 1.0, 0.24, 0.04, 12 },
			},
		})
		put(w.Shape.new():Add(dome, CFrame.new(0, 0, 0.03)), "dome", act.hat)

		-- ── The horns: a roll, thinner and thinner, bent round once ──
		for side = 1, -1, -2 do
			local path = {}
			for i, p in w.Lock.soft(HORN, if far then 1 else 3) do
				path[i] = V(p.X * side, p.Y, p.Z)
			end
			local horn = Clay.roll(w, path, function(t: number): number
				-- (Pinched every few turns of the fingers.)
				return (0.27 - 0.2 * t) * (if far then 1 else 1 + 0.09 * sin(t * 44))
			end, { colour = cream, sides = if far then 4 else 9, uneven = 0, ends = 0.5, seed = 4 })
			put(horn, "horn", act.hat)
		end

		-- ── The target: two rings and a red ball, pressed flat ──
		local spot = CFrame.new(AXIS + V(0, 0, 1.36)) * CFrame.Angles(rad(-11), 0, 0)
		for i, one in { { 0.42, 0.115, red }, { 0.235, 0.1, cream } } do
			local ring = {}
			local many = if far then 6 else 12
			for k = 1, many do
				local a = 2 * math.pi * k / many
				ring[k] = V(sin(a) * one[1], cos(a) * one[1], 0)
			end
			put(
				Small.move(
					w,
					Clay.roll(w, ring, one[2], {
						closed = true,
						colour = one[3],
						uneven = if far then 0 else 0.07,
						sides = if far then 4 else 7,
						seed = 6 + i,
					}),
					spot
				),
				"target",
				act.target,
				{ line = 0.03 }
			)
		end
		put(
			Small.move(w, Small.bead(w, 0.15, red, { sides = 8, rows = 5 }), spot),
			"middle",
			act.target,
			{ line = 0.03 }
		)

		-- ── The darts: a nail of clay with three fins; they look to -Z ──
		local function throw(place: CFrame, colour: number, bind: any)
			local body = w.Loft.make({
				{ -0.42, 0.02 },
				{ -0.1, 0.045 },
				{ 0.02, 0.105 },
				{ 0.3, 0.09 },
				{ 0.46, 0.05 },
				{ 0.72, 0.045 },
			}, { sides = if far then 4 else 8, crisp = 60, bottom = false, colour = cream })
			w.Cut.split(body, function(_, y)
				return min(y - 0.02, 0.46 - y)
			end, colour)
			local lie = place * CFrame.Angles(rad(90), 0, 0) -- its Y goes to +Z: away from the head
			put(Small.move(w, body, lie), "dart", bind, { line = 0.026 })
			for k = 0, 2 do
				local fin = Small.plate(
					w,
					{ { 0, 0.4 }, { 0.2, 0.62 }, { 0.22, 0.84 }, { 0, 0.72 } },
					{ rings = 1, thick = 0.06, middle = { 0.1, 0.64 }, colour = colour }
				)
				put(
					Small.move(w, fin, lie * CFrame.Angles(0, rad(120 * k + 30), 0)),
					"fin",
					bind,
					{ line = 0.022 }
				)
			end
		end
		throw(CFrame.new(AXIS + V(0, 0, 1.42)) * CFrame.Angles(rad(-9), 0, 0), blue, act.dart)
		if not far then
			-- One went into her horn, one over everything.
			throw(CFrame.new(-1.46, 1.66, 0.2) * CFrame.Angles(rad(-46), rad(-18), 0), yellow, act.hat)
			throw(
				CFrame.new(0.3, 1.42, 0.3) * CFrame.Angles(rad(-58), rad(24), 0),
				mix(green, cream, 0.1),
				act.hat
			)
		end
	end,
}
