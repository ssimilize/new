--[[
	Whale Bay without its sea (client/Bay). Origin = the middle of the bed, y 0 = what one stands on.

	  jelly/bay_bed      the floor of a sea made of sugar: 284 across, ripples, stars that were left behind, two puddles
	  jelly/bay_hole     what the sea has run into: a plug hole with a silver ring, 24 across, opening 16
	  jelly/bay_water    a round of sea, 40 across, waves on it: a puddle, a pool, or the whole bay (x7)
	  jelly/bay_foam     the ring of foam around it
]]
local replicated = game:GetService("ReplicatedStorage")
local Goo = require(replicated.Systems.WorldJelly.Goo)

local sin, cos, pi = math.sin, math.cos, math.pi
local SAND, WET, PALE = 0xFFE3B8, 0xF2BE96, 0xFFF3DC

-- A flat round with a soft edge, face up.
local function round(Shape: any, wide: number, colour: number, wave: number, points: number?): any
	local line, count = {}, points or 40
	for i = 0, count - 1 do
		local a = i / count * 2 * pi
		local r = wide / 2 * (1 + wave * sin(a * 7) + wave * 0.6 * sin(a * 4 + 1))
		table.insert(line, { cos(a) * r, sin(a) * r })
	end
	return Shape.slab(line, 0.3, { colour = colour }):Turn(-90, 0, 0):Calm(0.9)
end

-- A wave the last tide has drawn: a long flat tube that bends.
local function ripple(Shape: any, r: number, from: number, long: number): any
	local points = {}
	for i = 0, 8 do
		local a = from + long * i / 8
		local out = r + 1.6 * sin(i * 1.9 + r)
		table.insert(points, { cos(a) * out, 0, sin(a) * out })
	end
	return Shape.tube(points, function(t)
		return 0.25 + 1.5 * sin(t * pi)
	end, { sides = 4, smooth = 1, colour = PALE, soft = 180 }):Scale(1, 0.45, 1)
end

local function star(Shape: any, wide: number, colour: number): any
	local line = {}
	for i = 0, 9 do
		local a, r = i / 10 * 2 * pi, if i % 2 == 0 then wide / 2 else wide / 4.4
		table.insert(line, { cos(a) * r, sin(a) * r })
	end
	return Shape.slab(line, wide * 0.16, { puff = wide * 0.08, rings = 1, colour = colour }):Turn(-90, 0, 0)
end

return {
	["jelly/bay_bed"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local bed = round(Shape, 284, WET, 0.012, 56)
			bed:Add(round(Shape, 250, SAND, 0.03, 48), 4, 0.3, 3)
			for i = 0, 25 do
				local r = 34 + (i * 37) % 84
				bed:Add(ripple(Shape, r, i * 2.4, 26 / r + 0.16 * (i % 3)), 0, 0.6, 0)
			end
			local tones = { Goo.PINK, Goo.GOLD, Goo.TEAL, Goo.GRAPE, Goo.RED }
			for i = 1, 11 do
				local a, r = i * 2.399, 40 + (i * 53) % 70
				bed:Add(
					star(Shape, 7 + (i % 3) * 2.4, tones[i % 5 + 1]):Turn(0, i * 40, 0),
					cos(a) * r,
					0.9,
					sin(a) * r
				)
			end
			local water = round(Shape, 34, 0x7FE8F2, 0.05, 20)
			water:Add(round(Shape, 24, 0x7FE8F2, 0.07, 18), 118, 0, 26)
			return {
				make.Craft.piece(bed, "SmoothPlastic"),
				make.Craft.piece(water:Move(-62, 0.7, -38), "SmoothPlastic", { shine = 0.3 }),
			}
		end,
	},
	["jelly/bay_hole"] = function(make)
		local Shape = make.Shape
		local dark = round(Shape, 19, 0x2A1238, 0, 24)
		dark:Add(round(Shape, 11, 0x12061C, 0, 18), 0.6, 0.3, 0.4)
		local ring = {}
		for i = 0, 19 do
			local a = i / 20 * 2 * pi
			table.insert(ring, { cos(a) * 10, 0.7, sin(a) * 10 })
		end
		local out = Shape.tube(ring, 1.9, { closed = true, sides = 6, smooth = 1, colour = 0xE8F2FF })
			:Scale(1, 0.7, 1)
		for i = 0, 2 do -- a bar one can slip between
			out:Add(
				Shape.box(Vector3.new(18, 0.8, 1.1), { round = 0.3, colour = 0xC9D6EE }):Turn(0, i * 60, 0),
				0,
				0.5,
				0
			)
		end
		-- A chain that has lost its plug.
		for i = 1, 5 do
			local a = 0.5 + i * 0.12
			out:Add(
				Shape.ball(1.7, 1):Paint(0xFFD35A),
				cos(a) * (11 + i * 1.5),
				0.8 + 0.2 * (i % 2),
				sin(a) * (11 + i * 1.5)
			)
		end
		return {
			make.Craft.piece(dark, "SmoothPlastic"),
			make.Craft.piece(out, "SmoothPlastic", { shine = 0.15 }),
		}
	end,
	["jelly/bay_water"] = function(make)
		local Shape = make.Shape
		local sea = round(Shape, 40, 0x2FDDE0, 0.006, 44)
		for i = 0, 11 do
			local r = 5 + (i * 37) % 12
			local wave = ripple(Shape, r, i * 2.4, 7 / r):Paint(0xD9FFFB):Scale(1, 0.3, 1)
			sea:Add(wave, 0, 0.2, 0)
		end
		return { make.Craft.piece(sea, "SmoothPlastic", { shine = 0.25 }) }
	end,
	["jelly/bay_foam"] = function(make)
		local Shape = make.Shape
		local foam = Shape.new()
		for i = 0, 21 do
			local a = i / 22 * 2 * pi
			foam:Add(
				Shape.ball(Vector3.new(6 + 2 * sin(i * 2.7), 4 + 1.6 * sin(i * 1.7), 6), 1)
					:Paint(0xFFFFFF)
					:Soft(180),
				cos(a) * 18,
				0.6,
				sin(a) * 18
			)
		end
		return { make.Craft.piece(foam, "SmoothPlastic") }
	end,
}
