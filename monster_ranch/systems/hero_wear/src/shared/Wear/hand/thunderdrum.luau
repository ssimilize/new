--!native
--[[
	Count to Three: a drum on a stick, as small children have them: she turns it between her hands, and two balls on cords beat it by
	themselves. In this one is the thunder, and the balls are lightning; so one sees them first and hears it later.
	For thirty thanks from others for a weather she has made (content/Wardrobe, kind "sky").
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Held = require(Systems.Hero.Held)
local Small = require(Systems.HeroHair.Build.Small)
local Build = script.Parent.Parent.Parent.Build
local Weather = require(Build.Weather)
local V = Vector3.new
local rad, sin, cos, abs, sqrt, max, min, clamp =
	math.rad, math.sin, math.cos, math.abs, math.sqrt, math.max, math.min, math.clamp

local MID, R, DEEP = 0.95, 0.42, 0.17 -- the drum: how high, how wide, half as deep
local CORD = 0.4
local ASK = { use = true, star = true, cheer = true, gift = true, laugh = true }

return {
	id = "thunderdrum",
	slot = "hand",
	name = "Count to Three",
	tier = 4,
	channels = {},
	make = function(w)
		local far, Move = w.far, w.Move
		local storm, dark, light = 0x5A5798, 0x34326B, 0x8E8CD2
		local yellow, gold, skin = 0xFFE14D, 0xF2B62C, 0xFFF4D8
		local held
		held = Held.new(w, {
			lean = 8,
			low = 24,
			high = 50,
			bones = {
				-- 2 the drum turns on its stick, 3 and 4 the cords with the balls, 5 what flashes
				{ at = V(0, MID, 0) },
				{ at = V(R + 0.02, MID, 0), from = 2 },
				{ at = V(-R - 0.02, MID, 0), from = 2 },
				{ at = V(0, MID + 0.02, 0), from = 2 },
			},
			move = function(i, s)
				local own, dt, t = s.own, s.dt, s.time
				-- Twice a second to and fro while she plays; a little by itself when she runs.
				local play = if ASK[s.event] and s.since < 1.9 then 1 else 0
				own["m" .. i] =
					Move.spring(own, "k" .. i, max(play, 0.16 * min(1, (s.speed or 0) / 14)), 8, 0.7, dt)
				local much = own["m" .. i]
				local turn = 84 * much * sin(t * 15) + 5 * sin(t * 0.9)
				if i == 1 then
					return Move.turn(0, turn, 0)
				elseif i == 4 then
					-- In the drum, until the ball strikes: then before its skin for an eighth of a second.
					local beat = abs(sin(t * 15 - 1.35))
					return CFrame.new(0, 0, if much > 0.5 and beat > 0.8 then -DEEP - 0.09 else 0)
				end
				local side = if i == 2 then 1 else -1
				-- Behind the drum by a quarter of a turn, flung out by it, and stopped by its skin.
				local late = 104 * much * sin(t * 15 - 1.35)
				local out = 78 * much
				local swing = Move.spring(own, "s" .. i, clamp(s.jolt.X * 0.08, -16, 16), 7, 0.16, dt)
				return CFrame.Angles(0, rad(clamp(late, -88, 88)), 0)
					* Move.turn(0, 0, side * out + swing + 3 * sin(t * 1.7 + i))
			end,
		})
		local function own(name: string, more: any?): any
			local put =
				{ name = name, line = 0.032, thin = false, far = true, finish = "matt", tones = false } :: any
			for key, v in more or {} do
				put[key] = v
			end
			return put
		end

		-- ── The stick ──
		held:Put(
			w.Loft.make({
				{ -0.86, 0.02 },
				{ -0.83, 0.085 },
				{ -0.72, 0.095 },
				{ -0.66, 0.05 },
				{ MID - R + 0.06, 0.05 },
			}, {
				sides = if far then 5 else 9,
				crisp = 60,
				bottom = false,
				top = false,
				colour = function(row, degrees)
					return if row <= 3 then gold elseif (degrees // 40) % 2 == 0 then dark else storm
				end,
			}),
			own("stick")
		)
		-- And its end above the drum.
		held:Put(
			w.Shape
				.new()
				:Add(Small.bead(w, 0.075, gold, { sides = 7, rows = 4 }), CFrame.new(0, MID + R + 0.05, 0)),
			own("knob"),
			2
		)

		-- ── The drum: a cloud for its frame ──
		local ring = {}
		local many = if far then 8 else 28
		for i = 0, many - 1 do
			local a = rad(360 * i / many)
			local r = R + (if far then 0.03 else 0.075 * abs(sin(a * 3.5 + 0.3)))
			ring[i + 1] = { sin(a) * r, cos(a) * r }
		end
		local drum = Small.slab(w, ring, {
			thick = DEEP * 2,
			rim = 0.2,
			side = storm,
			border = light,
			face = skin,
		})
		if not far then
			-- The skin: a bolt on it, and around it studs.
			local bolt = {
				{ 0.05, 0.25 },
				{ -0.12, -0.03 },
				{ -0.01, -0.03 },
				{ -0.07, -0.25 },
				{ 0.13, 0.055 },
				{ 0.02, 0.055 },
				{ 0.11, 0.25 },
			}
			local field = w.Cut.poly and w.Cut.poly(bolt)
			if field then
				w.Cut.split(drum, function(x, y, z)
					return if abs(z) < DEEP - 0.01 then -1 else field(if z < 0 then x else -x, y) + 0.014
				end, w.ink)
				w.Cut.split(drum, function(x, y, z)
					return if abs(z) < DEEP - 0.01 then -1 else field(if z < 0 then x else -x, y)
				end, yellow)
			end
			w.Cut.split(drum, function(x, y, z)
				if abs(z) < DEEP - 0.01 then
					return -1
				end
				local a, r = math.atan2(x, y), sqrt(x * x + y * y)
				local k = (a / rad(30) + 0.5) % 1 - 0.5
				return 0.014 - sqrt((k * rad(30) * r) ^ 2 + (r - R * 0.75) ^ 2)
			end, storm)
			w.Cut.split(drum, function(x, y, z)
				-- Its frame has the shade of every bump.
				return if abs(z) > DEEP - 0.02
					then -1
					else 0.05 - abs(z + 0.09) + 0.02 * sin(math.atan2(x, y) * 7)
			end, dark)
		end
		held:Put(w.Shape.new():Add(drum, CFrame.new(0, MID, 0)), own("drum"), 2)

		-- ── Two balls of lightning on their cords ──
		for i, side in { 1, -1 } do
			local x = side * (R + 0.06)
			held:Put(
				w.Shape.new():Add(
					w.Loft.make(
						{ { -CORD, 0.016 }, { 0.01, 0.016 } },
						{ sides = if far then 3 else 4, colour = gold }
					),
					CFrame.new(x, MID, 0)
				),
				own("cord", { line = 0.014 }),
				i + 2
			)
			Weather.put(w, "thunder", 0.17, function(shape, finish, line)
				held:Put(
					w.Shape
						.new()
						:Add(shape, CFrame.new(x, MID - CORD - 0.13, 0) * CFrame.Angles(0, 0, rad(-8 * side))),
					own("bolt", { finish = finish, line = line }),
					i + 2
				)
			end)
		end

		-- ── What one sees before one hears it ──
		if not far then
			held:Put(
				w.Shape.new():Add(
					Weather.flat(w, Weather.star(8, 0.36, 0.5, 11), 0xA8F1FF, 0xFFFFFF, 0.04),
					CFrame.new(0, MID, 0)
				),
				own("flash", { finish = "glow", line = false }),
				5
			)
		end
	end,
}
