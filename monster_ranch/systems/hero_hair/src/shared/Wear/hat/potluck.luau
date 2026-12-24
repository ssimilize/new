--!native
--[[
	Pot Luck: a flower pot worn upside down as a helmet. Its rim has lost a chip, two thumbs have left their mark, and out of the hole
	on top grows a tuft of pressed strings with one daisy. When she is happy the daisy opens wide; at rest it follows whatever moves.
	Page: design/hero/lands/clay.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Press = require(Build.Press)
local Small = require(Build.Small)
local Clay = require(Systems.HeroWear.Build.Clay)
local V = Vector3.new
local rad, sin, cos, min, max, sqrt = math.rad, math.sin, math.cos, math.min, math.max, math.sqrt

local SET = CFrame.new(0.02, 0.5, 0.05) * CFrame.Angles(rad(8), 0, 0) * CFrame.Angles(0, 0, rad(-6))
local HIGH = 1.06
local HOLE = V(0, HIGH - 0.02, 0)
local STEM = { HOLE, V(0.05, HIGH + 0.24, 0.0), V(0.17, HIGH + 0.46, -0.05), V(0.33, HIGH + 0.55, -0.12) }
local HAPPY = { cheer = 1.6, star = 1.2, love = 1.8, laugh = 1.4, gift = 1.6, ring = 0.9 }

local ACTS = {
	{ "hat", V(0.02, 0.5, 0.05), Act.loose({ much = 0.55 }) },
	{
		"daisy",
		SET * HOLE,
		function(s, own)
			-- On twos: it looks a little about, bends to what happens, never glides.
			local t = Clay.twos(s)
			local bend =
				Act.spring(own, "bend", math.clamp(s.jolt.X * 0.06 - s.turn * 0.06, -22, 22), 10, 0.2, s.dt)
			local nod =
				Act.spring(own, "nod", math.clamp(s.jolt.Z * 0.06 + s.air.Z * 0.5, -20, 34), 10, 0.2, s.dt)
			local joy = HAPPY[s.event]
			local jump = if joy and s.since < joy then sin(s.since / joy * math.pi) else 0
			return CFrame.new(0, 0.12 * jump, 0)
				* CFrame.Angles(rad(nod + 4 * sin(t * 1.3)), rad(30 * sin(t * 0.7) + 360 * jump), rad(bend))
		end,
		"hat",
	},
}

return {
	id = "potluck",
	slot = "hat",
	name = "Pot Luck",
	set = "byhand",
	tier = 3,
	channels = { "main", "accent", "metal", "hair", "tip" },
	make = function(w)
		local act = Act.new(w, ACTS)
		local c, mix, Field = w.colours, w.Colour.mix, w.Field
		local far = w.far
		local back = SET:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local r = sqrt(p.X * p.X + p.Z * p.Z)
			if p.Y < 0 then
				return if p.Y < -0.24 then -1 else -p.Y * -3 - (1.15 - min(r, 1.15)) * 2
			end
			return max(r - (1.12 - 0.34 * min(p.Y / HIGH, 1)), p.Y - HIGH)
		end)
		local place = Small.at(w, V(0, 0, 0), SET)
		local home = w.M.head
		local function put(shape: any, name: string, o: any)
			local own = table.clone(place)
			own.name, own.far, own.bind = name, true, act.hat
			for k, v in o do
				own[k] = v
			end
			w:Put(shape, own)
		end

		-- ── The pot: a wall that narrows upwards, a broad rim, a chip gone from it at her left temple ──
		local wall = Field.column({
			{ -0.2, 1.24, 1.24, 1.24 },
			{ 0.2, 1.21, 1.21, 1.21 },
			{ 0.7, 1.01, 1.01, 1.01 },
			{ HIGH, 0.84, 0.84, 0.84 },
		}, 0.08)
		local rim = Field.column({
			{ -0.02, 1.32, 1.32, 1.32 },
			{ 0.1, 1.355, 1.355, 1.355 },
			{ 0.24, 1.335, 1.335, 1.335 },
		}, 0.06)
		local chip = Field.egg(-0.86, -0.05, -0.94, 0.27, 0.23, 0.36)
		local clay = Clay.new(w, {
			seed = 14,
			lumps = 0.028,
			prints = {
				{
					at = V(0.4, 0.58, -0.94),
					out = V(0.42, 0.28, -1),
					up = V(0.25, 1, 0),
					size = 0.27,
					deep = 0.085,
				},
				{
					at = V(-0.3, 0.62, 0.95),
					out = V(-0.3, 0.28, 1),
					up = V(-0.3, 1, 0),
					size = 0.27,
					deep = 0.085,
				},
			},
		})
		local shaped = clay:Form(function(x: number, y: number, z: number): number
			return Field.smin(wall(x, y, z), rim(x, y, z), 0.025)
		end)
		local function form(x: number, y: number, z: number): number
			-- Hollow below, or one would see a lid from there.
			local hollow = max(sqrt(x * x + z * z) - 1.17, y - 0.14)
			return max(shaped(x, y, z), -hollow, -chip(x, y, z), -y)
		end
		local pot = w.Skin.over(
			form,
			{ -1.5, -0.05, -1.5, 1.5, HIGH + 0.1, 1.5 },
			if far then 0.33 else 0.196,
			{ colour = c.main, rim = 1.25 }
		)
		clay:Paint(pot, c.main, {
			streak = c.metal,
			streaks = {
				{ -0.55, 0.62, -0.75, 0.3, 0.05, 16 },
				{ 0.52, 0.5, 0.8, 0.28, 0.045, -24 },
			},
		})
		if not far then
			-- Where it broke it is lighter, and rough.
			w.Cut.split(pot, function(x, y, z)
				return 0.035 + 0.012 * sin(x * 40 + y * 31) - chip(x, y, z)
			end, mix(c.main, c.metal, 0.55))
			w.Cut.split(pot, function(x, y, z)
				return min(-(sqrt(x * x + z * z) - 1.13), 0.16 - y)
			end, mix(c.main, w.ink, 0.6))
		end
		put(pot, "pot", {
			line = 0.036,
			tones = {
				tint = Clay.tone,
				drawn = function(x: number, y: number, z: number): number
					local p = back * V(x - home.X, y - home.Y, z - home.Z)
					local under = min(0.05, p.Y - 0.25, 0.32 - p.Y) -- the shade the rim gets from itself
					return max(-p.X - 0.72 + 0.35 * p.Z, under * 0.6)
				end,
			},
		})
		-- Pearls of white clay pressed onto the rim, unevenly.
		if not far then
			for i, turn in { -16, 19, 56, 97, 139, 178, 219, 262 } do
				local a = rad(turn)
				local r = 0.07 + 0.014 * sin(i * 2.3)
				local own = Small.at(
					w,
					SET * V(sin(a) * 1.345, 0.12 + 0.02 * sin(i * 1.7), -cos(a) * 1.345),
					SET.Rotation * CFrame.Angles(0, -a, 0) * CFrame.Angles(rad(-90), 0, 0)
				)
				own.name, own.bind, own.line, own.thin, own.far = "pearl", act.hat, 0.022, false, true
				own.tones = { tint = Clay.tone }
				w:Put(
					w.Loft.make({ { -0.01, r }, { 0.03, r * 0.9 }, { 0.052, r * 0.35 } }, {
						sides = 5,
						crisp = 180,
						colour = if i % 3 == 0 then c.accent else c.metal,
						bottom = false,
					}),
					own
				)
			end
		end

		-- ── What grows out of it ──
		local green = c.hair
		local strings = {}
		for i = 1, if far then 3 else 6 do
			local a = i * 2.4
			local out = V(sin(a), 0, cos(a))
			local long = 0.2 + 0.07 * sin(i * 1.9)
			strings[i] =
				{ HOLE, HOLE + out * 0.1 + V(0, 0.16, 0), HOLE + out * (0.17 + long * 0.4) + V(0, long, 0) }
		end
		for i, path in strings do
			put(
				Clay.roll(
					w,
					path,
					0.048,
					{ colour = if i % 3 == 0 then c.tip else green, sides = 5, ends = 0.95 }
				),
				"string",
				{ bind = act.daisy, line = 0.024, tones = { tint = Clay.tone }, thin = false }
			)
		end
		put(
			Clay.roll(w, STEM, 0.044, { colour = green, sides = 5, ends = 0.9 }),
			"stem",
			{ bind = act.daisy, line = 0.024, tones = { tint = Clay.tone }, thin = false }
		)
		local face = SET * CFrame.new(STEM[4]) * CFrame.Angles(rad(12), rad(-12), rad(-8))
		local flower = Small.at(w, face.Position, face.Rotation)
		flower.bind, flower.far, flower.thin, flower.line = act.daisy, true, false, 0.024
		flower.tones = { tint = Clay.tone }
		-- Petals: five drops, each pressed once with a small finger; they look ahead.
		local bloom = w.Shape.new()
		for i = 0, 4 do
			local petal = w.Loft.make({
				{ 0.03, 0.03, 0.025, 0.02 },
				{ 0.12, 0.085, 0.04, 0.035 },
				{ 0.21, 0.095, 0.045, 0.04 },
				{ 0.28, 0.05, 0.03, 0.03 },
			}, { sides = if far then 4 else 6, crisp = 180, colour = c.metal })
			bloom:Add(petal, CFrame.Angles(0, 0, rad(i * 72 + 8)) * CFrame.Angles(rad(-14), 0, 0))
		end
		flower.name = "petal"
		w:Put(bloom, flower)
		local heart = table.clone(flower)
		heart.name = "heart"
		w:Put(
			Small.disc(
				w,
				{ { 0.03, 0.05 }, { -0.03, 0.095 }, { -0.075, 0.07 }, { -0.085, 0.02 } },
				c.accent,
				if far then 5 else 9
			),
			heart
		)
	end,
}
