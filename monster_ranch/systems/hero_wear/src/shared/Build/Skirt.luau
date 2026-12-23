--!native
--[[
	Skirt: cloth that hangs around the hips and is open below: tunics, skirts, coat tails. Two walls, so that one sees its inside.

		Skirt.make(w, { rows = { { y, wide, front, back } } from above to below, sides, folds = { many, deep },
		                lift = fn(degrees, i), colour, inside, thick, from, to }) -> Shape, Field
			folds: so many waves, as deep as that share of the radius at the hem, none at the top. lift: for row i of rows
			the Field is the outer wall as a full body: for what lies on it
		Skirt.bind(w, top, hem) -> bind      hangs from the hips and goes with both legs, softly: in front each pulls half
		Skirt.inside(x, z, a, c)             true on the inner wall: for the rules of a painting
]]
type Any = any

local Skirt = {}

function Skirt.make(w: Any, o: Any): (Any, Any)
	local rows, thick = {}, o.thick or 0.035
	local n = #o.rows
	-- A loft runs from below to above: down the inside is up the outside. The inside needs fewer rows.
	local inner = {}
	for i = 1, n do
		if i == 1 or i == n or i % 3 == 0 then
			local r = o.rows[i]
			table.insert(inner, i)
			table.insert(
				rows,
				{ r[1] + (if i == n then 0.012 else 0), r[2] - thick, r[3] - thick, r[4] - thick }
			)
		end
	end
	local m = #inner
	for i = n, 1, -1 do
		local r = o.rows[i]
		table.insert(rows, { r[1], r[2], r[3], r[4] })
	end
	local function which(row: number): number
		return if row <= m then inner[row] else n - (row - m - 1)
	end
	local many, deep = 0, 0
	if o.folds then
		many, deep = o.folds[1], o.folds[2]
	end
	local inside = o.inside or w.Cut.shade(o.colour, 1.5)
	local shape = w.Loft.make(rows, {
		sides = o.sides or 40,
		from = o.from,
		to = o.to,
		bottom = false,
		top = false,
		crisp = 70,
		wave = function(degrees, row)
			local out = 1 + deep * ((which(row) - 1) / (n - 1)) ^ 1.3 * math.cos(math.rad(degrees * many))
			-- Open in front: there the two walls meet.
			if row <= m and o.from and (degrees <= o.from + 0.01 or degrees >= o.to - 0.01) then
				local r = o.rows[which(row)]
				out *= r[3] / (r[3] - thick)
			end
			return out
		end,
		lift = if o.lift
			then function(degrees, row)
				return o.lift(degrees, which(row))
			end
			else nil,
		colour = function(row)
			return if row < m then inside else o.colour
		end,
	})
	local column = {}
	for i = n, 1, -1 do
		local r = o.rows[i]
		table.insert(column, { r[1], r[2], r[3], r[4] })
	end
	return shape, w.Field.column(column, 0.02)
end

local function soft(a: number, b: number, t: number): number
	t = math.clamp((t - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

function Skirt.bind(w: Any, top: number, hem: number, most: number?): Any
	local index = w.Figure.INDEX
	local root, waist, right, left = index.root, index.waist, index.righthip, index.lefthip
	return function(x: number, y: number, _: number, out: { number }): number
		local chest = soft(1.88, 2.36, y)
		local legs = (1 - soft(hem, top, y)) * (most or 0.9)
		local side = soft(-0.4, 0.4, x)
		out[1], out[2] = root, (1 - legs) * (1 - chest)
		out[3], out[4] = waist, (1 - legs) * chest
		out[5], out[6] = right, legs * side
		out[7], out[8] = left, legs * (1 - side)
		return 4
	end
end

function Skirt.inside(x: number, z: number, a: number?, c: number?): boolean
	return a ~= nil and c ~= nil and a * x + c * z < -0.3 * math.sqrt(x * x + z * z)
end

return Skirt
