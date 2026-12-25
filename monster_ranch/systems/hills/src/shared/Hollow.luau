--[[
	Hollow: the cave under a Hill, as numbers. It lies right below the bed, DEEP studs down, so x and z stay what they are: the server, the
	land and the story still know where everybody is. Its own frame: +z is the way out, the floor at 0.

		Hollow.frame(row) -> CFrame                    its middle, on its floor
		Hollow.door(row) -> x, z, turn                 the door outside; turn = the way one walks out
		Hollow.outside(row) -> x, z                    before the door, for who comes out
		Hollow.inside(row) -> x, y, z, turn            before the way out, for who comes in
		Hollow.leaves(row, x, z) -> boolean            stands in the way out
		Hollow.things(row) -> { { x, z, r, high, throw } }      soft things that throw one up, in the frame of the cave
		Hollow.shy(row) -> { { x, z } }                where the shy ones sit, in the frame of the cave
		Hollow.world(row) -> world                     for Mount:World: floor, walls, ceiling
		Hollow.DENS[key]                               the ones that are finished: a floor and a shaft of their own (shared/Den)
]]

local Airs = require(script.Parent.Airs)
local Bloom = require(script.Parent.Bloom)
local Covers = require(script.Parent.Covers)
local Deep = require(script.Parent.Deep)
local Den = require(script.Parent.Den)
local Eggs = require(script.Parent.Eggs)
local Lamps = require(script.Parent.Lamps)
local Sketch = require(script.Parent.Sketch)
local Wash = require(script.Parent.Wash)

type Any = any

local Hollow = {}
local DENS: { [string]: Any } = {
	g_toon_1 = Den,
	g_toon_2 = Bloom,
	g_toon_3 = Sketch,
	g_plush_1 = Wash,
	g_plush_2 = Covers,
	g_plush_3 = Eggs,
	g_jelly_2 = Airs,
	g_jelly_3 = Lamps,
	g_jelly_1 = Deep,
} -- a floor of its own; WELL = a shaft down, EAR = one up, ROOF = a flat ceiling

local DEEP = 120 -- below the terrain, which goes 32 under its lowest point near by
local WIDE = 54 -- where the wall is for feet
local HIGH = 44
local EXIT = 9 -- half the way out

function Hollow.door(row: Any): (number, number, number)
	local dx, dz = row.door[1] - row.x, row.door[2] - row.z
	return row.door[1], row.door[2], math.atan2(dx, dz)
end

function Hollow.outside(row: Any): (number, number)
	local x, z, turn = Hollow.door(row)
	return x + math.sin(turn) * 22, z + math.cos(turn) * 22
end

function Hollow.frame(row: Any): CFrame
	local _, _, turn = Hollow.door(row)
	return CFrame.new(row.x, (row.y or 0) - DEEP, row.z) * CFrame.Angles(0, turn, 0)
end

-- The room under the ground, for Land:Roof.
function Hollow.roof(row: Any): { x: number, z: number, r: number, low: number, high: number }
	local floor = Hollow.frame(row).Position.Y
	local den = DENS[row.key]
	return {
		x = row.x,
		z = row.z,
		r = WIDE + 8,
		low = floor - (if den and den.WELL then den.WELL.deep + 6 else 0),
		high = floor + (if den and den.EAR then den.EAR.high else HIGH) + 6,
	}
end

function Hollow.into(row: Any, x: number, z: number): (number, number)
	local _, _, turn = Hollow.door(row)
	local dx, dz = x - row.x, z - row.z
	local c, s = math.cos(turn), math.sin(turn)
	return dx * c - dz * s, dx * s + dz * c
end

function Hollow.inside(row: Any): (number, number, number, number)
	local _, _, turn = Hollow.door(row)
	local den = DENS[row.key]
	local p = Hollow.frame(row) * Vector3.new(0, if den then den.height(0, WIDE - 18) else 0, WIDE - 18)
	return p.X, p.Y, p.Z, turn -- a body looks along -z: into the cave
end

function Hollow.leaves(row: Any, x: number, z: number): boolean
	local u, v = Hollow.into(row, x, z)
	return math.abs(u) < EXIT and v > WIDE - 7
end

function Hollow.things(row: Any): { Any }
	local den = DENS[row.key]
	if den then
		return den.Throws
	end
	return {
		{ x = -24, z = 14, r = 10, high = 5, throw = 58, turn = 30 },
		{ x = 22, z = 20, r = 10, high = 5, throw = 58, turn = -50 },
		{ x = -30, z = -16, r = 9, high = 5, throw = 66, turn = 100 },
		{ x = 31, z = -10, r = 9, high = 5, throw = 66, turn = 200 },
		{ x = 4, z = -2, r = 11, high = 6, throw = 74, turn = 10 },
	}
end

function Hollow.shy(row: Any): { Any }
	local den = DENS[row.key]
	return if den then den.Shy else { { x = -18, z = -32 }, { x = 20, z = -31 } }
end

function Hollow.world(row: Any): Any
	local base = Hollow.frame(row).Position.Y
	local _, _, turn = Hollow.door(row)
	local c, s = math.cos(turn), math.sin(turn)
	local things, den = Hollow.things(row), DENS[row.key]
	local function floor(x: number, z: number): (number, Any)
		local u, v = Hollow.into(row, x, z)
		if den and den.over(u, v) then
			return base + den.bottom(u, v), nil
		end
		for _, t in things do
			local d = ((u - t.x) ^ 2 + (v - t.z) ^ 2) / (t.r * t.r)
			if d < 1 then
				local y = t.high * (1 - d) ^ 0.5
				return base + (if den then math.max(y, den.height(u, v)) else y), t
			end
		end
		return base + (if den then den.height(u, v) else 0), nil
	end
	return {
		inside = true, -- dry: without this Motion lets her float at the height of the sea, 120 studs above
		ground = function(x: number, z: number): number
			return (floor(x, z))
		end,
		floor = function(x: number, z: number, top: number): (number?, Any)
			if den and den.decks and not den.down then -- leaves over one another: the highest one that is under her feet
				local u, v = Hollow.into(row, x, z)
				for i = #den.decks, 1, -1 do
					local deck = den.decks[i]
					if base + deck.y <= top + 1 and (u - deck.x) ^ 2 + (v - deck.z) ^ 2 < deck.r * deck.r then
						return base + deck.y, deck
					end
				end
			end
			local y, thing = floor(x, z)
			if thing and y <= top + 1 then
				return y, thing
			end
			return nil, nil
		end,
		push = function(x: number, z: number, r: number, low: number): (number, number, Any, number)
			local u, v = Hollow.into(row, x, z)
			if den and den.EAR and low > base + den.EAR.low then -- up in the ear
				local a, b = u - den.EAR.x, v - den.EAR.z
				local out = math.sqrt(a * a + b * b)
				local wide = math.max(2, den.wide(low - base) - r)
				if out <= wide then
					return x, z, nil, 0
				end
				u, v = den.EAR.x + a / out * wide, den.EAR.z + b / out * wide
				return row.x + u * c + v * s, row.z - u * s + v * c, "wall", out - wide
			elseif den and den.WELL and low < base - 0.3 then -- in the shaft: its blankets are the wall
				local a, b = u - den.WELL.x, v - den.WELL.z
				local out = math.sqrt(a * a + b * b)
				local wide = math.max(2, den.wide(low - base) - r)
				if out <= wide then
					return x, z, nil, 0
				end
				u, v = den.WELL.x + a / out * wide, den.WELL.z + b / out * wide
				return row.x + u * c + v * s, row.z - u * s + v * c, "wall", out - wide
			end
			if den and den.push then -- something large that stands in it
				local a, b, deep = den.push(u, v, r)
				if deep > 0 and low < base + den.TALL then
					return row.x + a * c + b * s, row.z - a * s + b * c, "wall", deep
				end
			end
			local far = math.sqrt(u * u + v * v)
			-- The way out is a gap in the wall, a few steps deep.
			local most = if v > 0 and math.abs(u) < EXIT then WIDE + 4 else WIDE - math.min(r, 12)
			if far <= most then
				return x, z, nil, 0
			end
			u, v = u / far * most, v / far * most
			return row.x + u * c + v * s, row.z - u * s + v * c, "wall", far - most
		end,
		roof = function(x: number, z: number): (number?, Any)
			local u, v = Hollow.into(row, x, z)
			if den and den.EAR and (u - den.EAR.x) ^ 2 + (v - den.EAR.z) ^ 2 < den.EAR.r ^ 2 then
				return base + den.EAR.high, "roof"
			end
			if den and den.ROOF then
				return base + den.ROOF, "roof"
			end
			return base + HIGH * math.sqrt(math.max(0, 1 - (u * u + v * v) / 3600)), "roof"
		end,
	}
end

Hollow.DENS = DENS
Hollow.DEEP, Hollow.WIDE, Hollow.HIGH, Hollow.EXIT = DEEP, WIDE, HIGH, EXIT

return Hollow
