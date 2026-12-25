--!native
--[[
	Her Best Side: a golden frame on her back, and nobody in it. The canvas has come off its nails and hangs down from the frame as a cape,
	evening sky, hills and a lake in thick paint. Now and then a kitten of one single line of paint comes up in the empty frame, looks to
	both sides, smiles, and is gone.
	For whoever beats the Lady in the Frame, who smiles and then hides. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Cape = require(Build.Cape)
local Paint = require(Systems.HeroWear.Build.Paint)
local Small = require(Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt

-- The frame: half its width and height outside, how broad its bars are; it looks away from her and hangs a little askew.
local WIDE, HIGH, BAR = 0.93, 0.79, 0.25
local PLACE = CFrame.new(0, 2.3, 0.86) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(rad(-5), 0, rad(-4))
local NAIL = PLACE * V(0, HIGH, 0)
local HOME = PLACE * V(0, -HIGH + 0.2, 0.17) -- where the kitten sits: behind the lower bar, above the cape

local PEEK = 7.4 -- seconds from one look to the next

-- { t, how far up 0 .. 1 }
local function look(s: any): (number, number)
	local t = if s.event == "love"
			or s.event == "laugh"
			or s.event == "cheer"
		then min(s.since, 3.2)
		else s.time % PEEK
	local function soft(x: number): number
		x = math.clamp(x, 0, 1)
		return x * x * (3 - 2 * x)
	end
	-- First only the ears; then all of the face; gone in a blink.
	local up = 0.34 * soft(t / 0.35) + 0.66 * soft((t - 0.95) / 0.3) - soft((t - 2.95) / 0.16)
	return up, t
end

return {
	id = "bestside",
	slot = "cape",
	name = "Her Best Side",
	tier = 4,
	channels = {},
	make = function(w)
		local far, mix, Cut = w.far, w.Colour.mix, w.Cut
		local gold, shine, dark = 0xF5B93A, 0xFFEDA6, 0xB9742A
		local linen, night, dusk, sun, hill, lake = 0xEFE0C2, 0x5B56C9, 0xFF8E8A, 0xFFD25E, 0x2F9C86, 0x5CC3EE
		local ink, white = 0x3C2F8F, 0xFFFDF4

		-- ── The canvas: what is left of the picture, from the lower bar down ──
		Cape.put(w, {
			long = 1.42,
			top = 1.72,
			wide = 1.02,
			deep = 1.12,
			round = 62,
			neck = { 0.86, 0.86, 57 },
			folds = 2,
			fold = 0.05,
			strands = 4,
			bones = 3,
			cells = { 12, if far then 2 else 4 },
			steps = 1,
			edge = {
				{ -1, 0.86 },
				{ -0.84, 1.02 },
				{ -0.6, 0.9 },
				{ -0.42, 0.97 },
				{ -0.24, 0.8 },
				{ -0.02, 1.05 },
				{ 0.2, 0.93 },
				{ 0.34, 1.0 },
				{ 0.56, 0.84 },
				{ 0.8, 1.06 },
				{ 1, 0.9 },
			},
			outer = night,
			inner = linen,
			line = 0.034,
			thick = 0.045,
			shade = false,
			fly = { lift = 12, curl = 9, spread = 12, ripple = 7 },
			paint = {
				-- (Each layer of paint ends in the traces of the brush.)
				{
					function(u, v)
						return v - 0.26 - 0.035 * sin(u * 9) - 0.02 * sin(u * 31)
					end,
					dusk,
					"outer",
					true,
				},
				{
					function(u, v)
						return 0.15 - sqrt(((u - 0.34) * 0.62) ^ 2 + (v - 0.4) ^ 2)
					end,
					sun,
					"outer",
					true,
				},
				{
					function(u, v)
						return v - 0.56 + 0.1 * cos((u + 0.5) * 2.6) + 0.014 * sin(u * 37)
					end,
					hill,
					"outer",
					true,
				},
				{
					function(u, v)
						return v - 0.78 - 0.04 * sin(u * 5 + 1) - 0.014 * sin(u * 29)
					end,
					lake,
					"outer",
					true,
				},
				{
					-- Three strokes of white: the sun on the water, a cloud in two dabs.
					function(u, v)
						local best = -1
						for _, one in
							{
								{ 0.34, 0.87, 0.2 },
								{ 0.26, 0.94, 0.12 },
								{ -0.5, 0.17, 0.26 },
								{ -0.36, 0.1, 0.16 },
							}
						do
							best = max(best, 0.02 - max(abs(v - one[2]), (abs(u - one[1]) - one[3]) * 0.4))
						end
						return best
					end,
					white,
					"outer",
				},
				{
					-- Two hills, one before the other.
					function(u, v)
						local top = 0.7 - 0.1 * cos((u - 0.52) * 3.4)
						return if v > 0.78 + 0.04 * sin(u * 5 + 1) then -1 else min(v - top, u + 0.1)
					end,
					mix(hill, night, 0.45),
					"outer",
				},
			},
		})

		-- ── Two bones: the frame hangs on a nail, the kitten lives in the frame ──
		local Move = w.Move
		local chain = w:Chain({
			name = "frame",
			kind = "own",
			above = "waist",
			points = { NAIL, HOME, HOME + V(0, 0.1, 0) },
			from = { 0, 1 },
			move = function(i, s)
				if i == 1 then
					local x = Move.spring(
						s.own,
						"x",
						math.clamp(s.jolt.X * 0.05 - s.turn * 0.05, -8, 8),
						9,
						0.14,
						s.dt
					)
					local z = Move.spring(s.own, "z", math.clamp(abs(s.jolt.Y) * 0.03, 0, 7), 10, 0.2, s.dt)
					return CFrame.Angles(rad(z), 0, rad(x + 1.2 * sin(s.time * 1.1)))
				end
				local up, t = look(s)
				-- It looks to one side, then to the other, then at whoever stands behind her.
				local lean = 9 * sin(math.clamp((t - 1.25) / 1.1, 0, 1) * 2 * math.pi)
				return CFrame.new(-0.05 * sin(rad(lean * 6)), 0.62 * up - 0.02, 0)
					* CFrame.Angles(0, 0, rad(-lean))
			end,
		})
		local frame, kitten = w.Hair.pin(chain, 1), w.Hair.pin(chain, 2)
		local function put(shape: any, name: string, bind: any, place: CFrame, more: any?)
			local own = {
				name = name,
				bind = bind,
				home = "waist",
				far = true,
				line = 0.034,
				thin = false,
				finish = "satin",
				tones = { tint = Paint.tone },
			} :: any
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(Small.move(w, shape, place), own)
		end

		-- ── The frame: four bars, joined in the corners, raised along the middle ──
		local function bar(long: number): any
			local half = long / 2
			local shape = Small.plate(w, {
				{ -half, BAR / 2 },
				{ half, BAR / 2 },
				{ half - BAR, -BAR / 2 },
				{ -half + BAR, -BAR / 2 },
			}, {
				front = function(q)
					return -0.05 - 0.085 * sqrt(max(1 - q * q, 0))
				end,
				back = function()
					return 0.06
				end,
				rings = 2,
				middle = { 0, 0 },
				colour = gold,
			})
			if not far then
				Cut.split(shape, function(_, y, z)
					return if z > 0 then -1 else -BAR / 2 + 0.055 - y
				end, dark)
				Cut.split(shape, function(x, y, z)
					-- The light on the ridge, broken twice.
					return if z > 0 or abs(abs(x) - half * 0.42) < 0.035
						then -1
						else 0.02 - max(abs(y - 0.045), (abs(x) - half + BAR * 0.8) * 0.5)
				end, shine)
			end
			return shape
		end
		for i, one in { { WIDE, HIGH, 0 }, { WIDE, HIGH, 180 }, { HIGH, WIDE, 90 }, { HIGH, WIDE, -90 } } do
			put(
				bar(one[1] * 2),
				if i < 3 then "bar" else "post",
				frame,
				PLACE * CFrame.Angles(0, 0, rad(one[3])) * CFrame.new(0, one[2] - BAR / 2, 0)
			)
		end
		-- A shell on every corner, as old frames have it: three round lobes.
		local lobes = {}
		local many = if far then 4 else 12
		for i = 0, many - 1 do
			local a = 2 * math.pi * i / many
			local r = 0.165 + 0.03 * cos(a * 4)
			lobes[i + 1] = { sin(a) * r, cos(a) * r }
		end
		for x = -1, 1, 2 do
			for y = -1, 1, 2 do
				local shell = Small.plate(w, lobes, {
					front = function(q)
						return -0.13 - 0.07 * sqrt(max(1 - q * q, 0))
					end,
					back = function()
						return -0.03
					end,
					rings = 2,
					middle = { 0, 0 },
					colour = gold,
				})
				if not far then
					Cut.split(shell, function(a, b, z)
						return if z > -0.1 then -1 else 0.05 - sqrt(a * a + b * b)
					end, shine)
				end
				put(
					shell,
					"corner",
					frame,
					PLACE * CFrame.new(x * (WIDE - 0.1), y * (HIGH - 0.1), 0),
					{ line = 0.028 }
				)
			end
		end

		-- ── What stayed on the nails: two torn corners of the sky ──
		if not far then
			for side = -1, 1, 2 do
				local much = if side < 0 then 1 else 0.72
				local rag = Small.plate(w, {
					{ 0, 0 },
					{ 0.46 * much, 0 },
					{ 0.33 * much, -0.1 },
					{ 0.24 * much, -0.09 },
					{ 0.17 * much, -0.24 },
					{ 0.07 * much, -0.22 },
					{ 0, -0.42 * much },
				}, { thick = 0.03, rings = 1, middle = { 0.12, -0.1 }, colour = night })
				Cut.split(rag, function(_, _, z)
					return z - 0.004
				end, linen)
				put(
					rag,
					"rag",
					frame,
					PLACE
						* CFrame.new(side * (WIDE - BAR - 0.01), HIGH - BAR + 0.01, 0.02)
						* CFrame.Angles(0, if side > 0 then math.pi else 0, 0),
					{ line = 0.022, finish = "matt" }
				)
			end
		end

		-- ── The kitten: paint has no depth, so it is as flat as a stroke ──
		local face = Small.smooth({
			{ 0, 0.13 },
			{ 0.12, 0.15 },
			{ 0.25, 0.32, true },
			{ 0.31, 0.06 },
			{ 0.27, -0.16 },
			{ 0, -0.25 },
			{ -0.27, -0.16 },
			{ -0.31, 0.06 },
			{ -0.25, 0.32, true },
			{ -0.12, 0.15 },
		}, if far then 1 else 2)
		local head = Small.plate(
			w,
			face,
			{ thick = 0.05, rings = if far then 1 else 2, middle = { 0, -0.02 }, colour = white }
		)
		-- One line of the brush, thick where it began.
		Cut.split(head, function(x, y, z)
			if z > 0 then
				return -1
			end
			local best = -1
			for side = -1, 1, 2 do
				local d = sqrt((x - side * 0.135) ^ 2 * 0.8 + (y - 0.0) ^ 2)
				-- Shut eyes that laugh: arches.
				best = max(best, if y < -0.012 then -1 else 0.02 - abs(d - 0.056))
			end
			local k = abs(x) - 0.05
			best = max(best, if y > -0.075 then -1 else 0.018 - abs(sqrt(k * k + (y + 0.075) ^ 2) - 0.05))
			return best
		end, ink)
		if not far then
			Cut.split(head, function(x, y, z)
				return if z > 0 then -1 else 0.034 - sqrt((abs(x) - 0.215) ^ 2 * 0.7 + (y + 0.075) ^ 2)
			end, dusk)
			Cut.split(head, function(x, y, z)
				return if z > 0 then -1 else 0.022 - sqrt(x * x * 0.7 + (y + 0.045) ^ 2)
			end, ink)
		end
		local ground = PLACE.Rotation + HOME
		local cat = { line = 0.044, finish = "matt" }
		local black = w.ink
		w.ink = ink -- its outline is of the same paint
		put(head, "kitten", kitten, ground * CFrame.new(0, -0.12, 0), cat)
		-- Below the head only two lines go on: a neck is all one needs to come up from nowhere.
		put(
			Small.plate(w, { { -0.15, 0 }, { 0.15, 0 }, { 0.17, -0.44 }, { -0.17, -0.44 } }, {
				thick = 0.04,
				rings = 1,
				middle = { 0, -0.2 },
				colour = white,
			}),
			"neck",
			kitten,
			ground * CFrame.new(0, -0.3, 0.03),
			cat
		)
		w.ink = black
	end,
}
