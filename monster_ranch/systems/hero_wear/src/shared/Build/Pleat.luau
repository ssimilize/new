--!native
--[[
	Pleat: a skirt of real pleats: broad flat faces with a narrow fold between two of them, so its edge runs in a zigzag. The
	lines and the shade of the folds are painted (they cost nothing and are crisp); the form only gives the edge.

		local skirt, over, fold = Pleat.make(w, { many = 14, deep = 0.05, up = 0.02, ... as Skirt.make, without sides and folds })
			many     faces around; one looks straight to the front, one straight back when it is even
			deep     how far a fold goes in at the hem, as a share of the radius; nothing at the waist
			up       so many studs the hem of a fold hangs higher
		fold.at(x, y, z) -> studs, number     to the middle of the nearest fold, above 0 on her right of it; the number of the face
		fold.paint(w, shape, { shade, line, wide, on })      a strip in `shade` (colour -> colour) between two lines, which
		                         become one at the waist;     on(x, y, z, a, b, c) = false: not there (the inside)
]]
local Skirt = require(script.Parent.Skirt)

type Any = any
local Pleat = {}

local abs, atan2, floor, sqrt, clamp = math.abs, math.atan2, math.floor, math.sqrt, math.clamp
local TURN = 2 * math.pi

function Pleat.make(w: Any, o: Any): (Any, Any, Any)
	local many = o.many
	local per = if w.far then 2 else 6
	local sides = many * per
	local rows = o.rows
	local n = #rows
	local top, low = rows[1][1], rows[n][1]
	-- The inner wall comes first (Skirt.make): the same rows as there.
	local which = {}
	for i = 1, n do
		if if o.inner then table.find(o.inner, i) else i == 1 or i == n or i % 3 == 0 then
			table.insert(which, i)
		end
	end
	for i = n, 1, -1 do
		table.insert(which, i)
	end
	local options = table.clone(o)
	options.sides = sides
	local shape, over = Skirt.make(w, options)
	local deep, up = o.deep or 0.05, o.up or 0.02
	for index = 1, #shape.x do
		local side, row = (index - 1) % sides, which[(index - 1) // sides + 1]
		if side % per == per // 2 then
			local share = ((top - rows[row][1]) / (top - low)) ^ 0.8
			shape.x[index] *= 1 - deep * share
			shape.z[index] *= 1 - deep * share
			if row == n then
				shape.y[index] += up
			end
		end
	end
	shape:Touch()

	local last = rows[n]
	local wide, front, back = last[2], last[3], last[4]
	local fold = {}
	function fold.at(x: number, _: number, z: number): (number, number)
		local far = if z < 0 then front else back
		-- The angle the rings are laid out by, not the one a compass shows.
		local turn = atan2(x / wide, -z / far) / TURN * many
		local face = floor(turn + 0.5)
		local off = turn - face -- -0.5 .. 0.5, 0 in the middle of a face
		off = if off > 0 then off - 0.5 else off + 0.5
		-- Studs a pleat measures here, along the cloth.
		local s, c = x / wide, z / far
		local r = sqrt(s * s + c * c)
		local step = TURN / many * r * sqrt((c / r * wide) ^ 2 + (s / r * far) ^ 2)
		return off * step, face
	end
	function fold.paint(_: Any, one: Any, p: Any)
		local shade, line, strip, on = p.shade, p.line or 0.024, p.wide or 0.05, p.on
		local function open(y: number): number
			return strip / 2 * clamp((top - 0.06 - y) / (top - low - 0.06), 0, 1) ^ 0.8
		end
		if not w.far then
			w.Cut.split(one, function(x, y, z, a, b, c)
				if on and not on(x, y, z, a, b, c) then
					return -0.2
				end
				return open(y) + line / 2 - abs((fold.at(x, y, z)))
			end, function(_, _, _, _, _, _, colour)
				return shade(colour)
			end)
		end
		w.Cut.split(one, function(x, y, z, a, b, c)
			if on and not on(x, y, z, a, b, c) then
				return -0.2
			end
			return line / 2 - abs(abs((fold.at(x, y, z))) - open(y) - line / 4)
		end, w.ink)
	end
	return shape, over, fold
end

return Pleat
