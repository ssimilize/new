--!native
--[[
	Marble: cloth of stone: its pale blue shade, thin blue creases, and cracks that were mended with gold. All of it is painted.
	Places are given as one sees them on the sheet: { view, { { across, up }, ... } }, view -1 = from the front (what is to the
	right of the picture is her left), 1 = from behind.

		Marble.tone(w, stone) -> tint, vein      tint for `tones` (Lay.tone for what is not the stone); the colour of its creases
		Marble.strokes({ { view, places, { half widths }, hard? }, ... }) -> field        above 0 on them; hard: its corners stay
		Marble.crease(w, shape, vein, { { view, places }, ... })     creases, thick in the middle, points at both ends
		Marble.shade({ { view, places, half width }, ... }) -> field               soft bands of shade beside them, for `drawn`
		Marble.crack(w, shape, gold, { { view, places }, ... })      a crack with its corners, gold with a deeper rim (as others see
		                                                             it broader and without the rim)
]]
local Lay = require(script.Parent.Lay)
local Lock = require(game:GetService("ReplicatedStorage").Packages.Wear).Lock
local Cut = require(game:GetService("ReplicatedStorage").Packages.Wear).Cut
local V = Vector3.new

local Marble = {}

function Marble.tone(w: any, stone: number): ((number) -> number, number)
	local c, mix = w.colours, w.Colour.mix
	local tip = c.tip or c.second
	-- Only white stone has a blue shade; on any other colour it is that of all cloth.
	local pale = w.Colour.bright(stone) > 0.88
	local shade = if pale then mix(stone, tip, 0.45) else Lay.tone(stone)
	local function tint(colour: number): number
		return if colour == stone
			then shade
			elseif colour == c.skin then w.Cut.skin(colour)
			else Lay.tone(colour)
	end
	if pale then
		return tint, w.Colour.rich(mix(tip, w.ink, 0.28), 0.6)
	end
	return tint, mix(shade, if w.Colour.bright(stone) < 0.25 then tip else w.ink, 0.45)
end

function Marble.strokes(list: { any }): any
	local sets = { [1] = {}, [-1] = {} }
	for _, one in list do
		local points = {}
		for i, p in one[2] do
			points[i] = V(p[1] * one[1], p[2], 0)
		end
		if #points > 2 and not one[4] then
			points = Lock.soft(points, 4)
		end
		local wide = {}
		for i = 1, #points do
			wide[i] = Lock.pick(one[3], (i - 1) / (#points - 1))
		end
		table.insert(sets[one[1]], { points, wide, true })
	end
	local before, behind = Cut.strokes(sets[-1]), Cut.strokes(sets[1])
	return function(x: number, y: number, z: number): number
		return if z < 0 then before(x, y, 0) else behind(x, y, 0)
	end
end

local function all(list: { any }, wide: { number }): { any }
	local out = {}
	for i, one in list do
		out[i] = { one[1], one[2], one[3] or wide }
	end
	return out
end

-- The inside of a skirt looks the other way: nothing is drawn there.
local function outside(field: any): any
	return function(x, y, z, a, _, k)
		return if a and k and a * x + k * z < -0.3 * math.sqrt(x * x + z * z) then -0.3 else field(x, y, z)
	end
end

function Marble.crease(w: any, shape: any, vein: number, list: { any })
	w.Cut.split(shape, outside(Marble.strokes(all(list, { 0.002, 0.011, 0.012, 0.002 }))), vein)
end

function Marble.shade(list: { any }): any
	local rows = {}
	for i, one in list do
		rows[i] = { one[1], one[2], { 0, one[3], one[3], 0 } }
	end
	return outside(Marble.strokes(rows))
end

function Marble.crack(w: any, shape: any, gold: number, list: { any })
	for turn = if w.far then 2 else 1, 2 do
		local rows = {}
		for i, one in list do
			local more = if turn == 1 or w.far then 0.013 else 0
			local wide = {}
			for n = 1, #one[2] do
				-- Uneven, as gold runs into a gap: thick where it turns.
				wide[n] = more + (if n == #one[2] then 0.004 elseif n % 2 == 0 then 0.019 else 0.012)
			end
			rows[i] = { one[1], one[2], wide, true }
		end
		w.Cut.split(
			shape,
			outside(Marble.strokes(rows)),
			if turn == 1 then w.Colour.mix(gold, 0x7A3E00, 0.45) else gold
		)
	end
end

return Marble
