--!native
--[[
	Held by a Peg: the straw hat of Madame Honk, and the only peg in the world that has a name. It has held sails, a circus tent and once a
	cloud; now it holds a hat. When she is glad it opens and shuts twice, like the beak of a goose: honk, honk.
	Won from Madame Honk, the first champion of Toon Meadows (systems/folk Cast: honk), who wears the same one.
]]
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt, clamp, atan2 =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt, math.clamp, math.atan2

local SET = CFrame.new(0.05, 0.8, 0.12) * CFrame.Angles(rad(9), 0, 0) * CFrame.Angles(0, 0, rad(-8))
local CROWN, HIGH, BRIM = 1.0, 0.5, 1.66
-- The peg bites into the edge of the crown, at her right and a little behind; it leans outwards.
local PEG = CFrame.new(0.6, HIGH + 0.02, 0.18) * CFrame.Angles(0, rad(24), 0) * CFrame.Angles(0, 0, rad(-13))
local PIVOT = 0.36 -- so high above its mouth sits the spring
local HAPPY = { star = 1, cheer = 1.2, gift = 1, laugh = 1, love = 1, use = 1, ring = 0.8 }

local ACTS = {
	{ "hat", SET.Position, Act.loose({ much = 1.15 }) },
}
for i, side in { 1, -1 } do
	ACTS[i + 1] = {
		if side == 1 then "right" else "left",
		SET * PEG * V(0, PIVOT, 0),
		function(s, own)
			-- Twice open and shut; a hard landing makes it gape once.
			local since = Act.felt(s, "star", "cheer", "gift", "laugh", "love", "use", "ring")
			local joy = if since and since < (HAPPY[s.event] or 1) then abs(sin(since * math.pi * 2)) else 0
			local gape = clamp(abs(s.jolt.Y) * 0.05, 0, 5)
			local open =
				Act.spring(own, "open" .. i, 17 * joy + gape + 0.7 * sin(s.time * 1.7), 26, 0.3, s.dt)
			local turn = (SET * PEG).Rotation
			return turn * CFrame.Angles(0, 0, rad(side * max(open, -0.5))) * turn:Inverse()
		end,
		"hat",
	}
end

return {
	id = "onepeg",
	slot = "hat",
	name = "Held by a Peg",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local far, mix, Cut = w.far, w.Colour.mix, w.Cut
		local straw, dry, sun = 0xF6D98F, 0xD9AC58, 0xFFEFC0
		local band, dark = 0xFF5D8F, 0xD23A72
		local wood, grain, light = 0xE0A25E, 0xB87838, 0xF3C78C
		local back = SET:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local r = sqrt(p.X * p.X + p.Z * p.Z)
			if p.Y < 0 then
				return if p.Y < -0.2 then -1 else 3 * p.Y - (0.95 - min(r, 0.95)) * 2
			end
			return max(r - 0.95 + 0.08 * p.Y, p.Y - HIGH + 0.06)
		end)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0), SET)
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.034, "matt"
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The hat: a flat crown, a broad brim that has been out in the sun too often ──
		local rows = {
			{ -0.03, CROWN - 0.07 },
			{ -0.045, 1.3 },
			{ -0.05, BRIM - 0.03 },
			{ 0.0, BRIM + 0.02 },
			{ 0.045, BRIM - 0.03 },
			{ 0.05, 1.32 },
			{ 0.07, CROWN + 0.05 },
			{ 0.13, CROWN },
			{ HIGH - 0.09, CROWN - 0.045 },
			{ HIGH, CROWN - 0.12 },
			{ HIGH + 0.03, CROWN - 0.3 },
			{ HIGH + 0.035, 0.02 },
		}
		local hat = w.Loft.make(rows, {
			sides = if far then 12 else 30,
			crisp = 60,
			bottom = false,
			top = false,
			colour = straw,
			lift = function(degrees, row)
				if row < 2 or row > 6 then
					return 0
				end
				-- It hangs a little in front and behind and turns up at the sides; one place is bent for good.
				local out = if row == 2 or row == 6 then 0.4 else 1
				local a = rad(degrees)
				local bent = max(0, cos(a - rad(205))) ^ 8
				return out * (-0.07 * cos(a * 2) + 0.03 * sin(a * 3 + 1) + 0.13 * bent)
			end,
			wave = function(degrees, row)
				return if row >= 3 and row <= 5 then 1 + 0.012 * sin(rad(degrees * 7)) else 1
			end,
		})
		Cut.split(hat, function(x, y, z)
			local r = sqrt(x * x + z * z)
			return if r > CROWN + 0.04 then -1 else 0.115 - abs(y - 0.215)
		end, band)
		if not far then
			-- Plaited in rounds: the rounds are lines, and between two of them lie the straws, askew, each round the other way.
			Cut.split(hat, function(x, y, z)
				local r = sqrt(x * x + z * z)
				local on = r > CROWN + 0.05
				local go = if on then r elseif y > HIGH - 0.02 then r else y + 0.02
				if not on and y < HIGH - 0.02 and y < 0.36 then
					return -1
				end
				local k = (go / 0.118) % 1
				return 0.0075 - abs(k - 0.5) * 0.118
			end, dry)
			Cut.split(hat, function(x, y, z)
				local r = sqrt(x * x + z * z)
				local on = r > CROWN + 0.05
				if (not on and y < HIGH - 0.02) or r < 0.3 then
					return -1
				end
				local ring = (r / 0.118 + 0.5) // 1
				local many = math.floor(r * 27)
				local a = atan2(x, z) / (2 * math.pi) * many
					+ (r / 0.118 % 1) * (if ring % 2 == 0 then 0.9 else -0.9)
				local miss = sin(ring * 4.1 + (a // 1) * 2.7)
				return if miss < 0.25 then -1 else (0.05 - abs(a % 1 - 0.5)) / many * 2 * math.pi * r
			end, mix(straw, dry, 0.6))
			-- Where the sun has bleached it.
			Cut.split(hat, function(x, y, z)
				local r = sqrt(x * x + z * z)
				return if r < 1.12 or y < 0 then -1 else 0.05 - abs(r - 1.42 + 0.03 * sin(atan2(x, z) * 5))
			end, function(_, _, _, _, _, _, colour)
				return if colour == straw then sun else colour
			end)
			Cut.split(hat, function(x, y, z)
				local r = sqrt(x * x + z * z)
				return if r > CROWN + 0.04 then -1 else 0.018 - abs(y - 0.125)
			end, dark)
		end
		put(hat, "straw", act.hat, {
			tones = {
				drawn = function(x: number, y: number, z: number): number
					-- The brim lies in the shade below and right behind the crown.
					local p = back * V(x - w.M.head.X, y - w.M.head.Y, z - w.M.head.Z)
					local r = sqrt(p.X * p.X + p.Z * p.Z)
					local wall = if p.Y > 0.08
							and p.Y < HIGH
							and r < CROWN + 0.03
						then -p.X * 0.7 - 0.38 - 0.2 * p.Z
						else -1
					local cast = if p.Y > 0 and r > CROWN + 0.03 then min(CROWN + 0.2 - r, -p.X + 0.1) else -1
					return max(-p.Y - 0.015, wall, cast)
				end,
			},
		})

		-- ── The band has a flat bow at her left ──
		if not far then
			for i, one in { { 25, 0.3, 0.13 }, { -28, 0.26, 0.12 }, { 158, 0.27, 0.12 }, { 205, 0.24, 0.11 } } do
				local long, wide = one[2], one[3]
				local loop = w.Loft.make({
					{ 0.0, 0.035, 0.03, 0.03 },
					{ long * 0.45, wide * 0.8, 0.045, 0.03 },
					{ long * 0.85, wide, 0.045, 0.03 },
					{ long, wide * (if i % 2 == 0 then 0.75 else 0.9), 0.03, 0.02 },
				}, { sides = 8, crisp = 60, colour = if i % 2 == 0 then mix(band, dark, 0.35) else band })
				put(
					w.Shape.new():Add(
						loop,
						CFrame.Angles(0, rad(90), 0)
							* CFrame.new(0, 0.215, -CROWN - 0.05)
							* CFrame.Angles(0, 0, rad(one[1] - 90))
					),
					"bow",
					act.hat,
					{ line = 0.026 }
				)
			end
			put(
				w.Shape.new():Add(
					Small.bead(w, 0.075, dark, { sides = 7, rows = 4 }),
					CFrame.Angles(0, rad(90), 0) * CFrame.new(0, 0.215, -CROWN - 0.07)
				),
				"knot",
				act.hat,
				{ line = 0.026 }
			)
		end

		-- ── The peg: two legs of wood, each with the notch it bites with, and the spring between them ──
		for _, side in { 1, -1 } do
			-- Outline of one leg as one sees it from the front: { away from the other leg, up }.
			local line = {
				{ 0.015, -0.13 },
				{ 0.11, -0.13 },
				{ 0.165, -0.03 },
				{ 0.175, 0.34 },
				{ 0.215, 0.62 },
				{ 0.225, 1.12 },
				{ 0.19, 1.2 },
				{ 0.12, 1.2 },
				{ 0.085, 1.12 },
				{ 0.03, 0.44 },
				{ 0.02, 0.2 },
				{ 0.055, 0.12 },
				{ 0.05, 0.03 },
				{ 0.015, -0.02 },
			}
			if far then
				line = {
					{ 0.0, -0.13 },
					{ 0.13, -0.13 },
					{ 0.23, 0.6 },
					{ 0.22, 1.2 },
					{ 0.09, 1.2 },
					{ 0.0, 0.3 },
				}
			end
			local flat = {}
			for i, p in line do
				local q = if side == 1 then p else line[#line + 1 - i]
				flat[i] = { q[1] * side, q[2] - 0.5 }
			end
			local leg =
				Small.slab(w, flat, { thick = 0.25, rim = 0.14, side = grain, border = light, face = wood })
			if not far then
				Cut.split(leg, function(x, y, z)
					-- The grain runs up, round one eye.
					if abs(z) < 0.11 then
						return -1
					end
					local eye = 0.05 * math.exp(-((y - 0.22 * side) / 0.12) ^ 2)
					local u = (x * side - 0.13 - (y + 0.1) * 0.08) + eye * (if x * side > 0.13 then -1 else 1)
					return 0.0065 - abs((u / 0.045) % 1 - 0.5) * 0.045
				end, mix(wood, grain, 0.6))
			end
			put(
				Small.move(w, leg, PEG * CFrame.new(0, 0.5, 0)),
				"peg",
				if side == 1 then act.right else act.left,
				{ line = 0.034 }
			)
		end
		local steel, glint = 0x9DB4CC, 0xE6F0FA
		local spring = w.Shape.new()
		for i = -1, 1 do
			spring:Add(
				Small.ring(
					w,
					0.085,
					0.032,
					if i == 0 then glint else steel,
					{ sides = if far then 6 else 10, around = 5 }
				),
				CFrame.new(0, 0, i * 0.066) * CFrame.Angles(rad(90), 0, 0)
			)
		end
		for _, side in { 1, -1 } do
			-- Its two ends reach over the legs.
			spring:Add(
				w.Loft.make({ { 0, 0.022 }, { 0.2, 0.022 } }, { sides = 5, colour = steel }),
				CFrame.new(0, 0, side * 0.145)
					* CFrame.Angles(0, 0, rad(-90 * side))
					* CFrame.Angles(0, 0, rad(-14 * side))
			)
		end
		put(
			w.Shape.new():Add(spring, PEG * CFrame.new(0, PIVOT, 0)),
			"spring",
			act.hat,
			{ line = 0.024, finish = "satin" }
		)
	end,
}
