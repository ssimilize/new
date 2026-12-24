--!native
--[[
	Skirt: cloth that hangs around the hips and is open below: tunics, skirts, coat tails. Two walls, so that one sees its inside.

		Skirt.make(w, { rows = { { y, wide, front, back } } from above to below, sides, folds = { many, deep },
		                lift = fn(degrees, i) or hem = Hem, colour, inside, thick, from, to }) -> Shape, Field
			inner = { .., n }: the rows the inner wall has too; it may begin low, nobody sees it farther up. What lies between two
			of them follows her legs less than the outer wall, and comes through it
			hem: the edge as places read off the sheet; the cloth keeps the width of rows at every height
			front: fn(y) -> half: open in front, its edges so far from the middle at each height (`from` = about their angle)
			folds: so many waves, as deep as that share of the radius at the hem, none at the top. lift: for row i of rows
			the Field is the outer wall as a full body: for what lies on it
		Skirt.bind(w, top, hem) -> bind      hangs from the hips and goes with both legs, softly: in front each pulls half. For
		                                     long skirts. Short tails that lie close on trousers take bind = "body", as the
		                                     trousers do, or these come through when she crouches
		Skirt.close(w) -> bind               for those: as "body", but her arms never pull at it. Tails that stand out more than 0.65
		                                     at her sides come near her hands, and with "body" they went up with them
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
		if if o.inner then table.find(o.inner, i) else i == 1 or i == n or i % 3 == 0 then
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
	-- With a hem of its own: how far the cloth stands out where it really hangs, against its row.
	local lift = if o.hem then o.hem.lift(o.rows) else o.lift
	local function reach(degrees: number, y: number): number
		local i = 2
		while i < n and o.rows[i][1] > y do
			i += 1
		end
		local p, q = o.rows[i - 1], o.rows[i]
		local t = math.clamp((p[1] - y) / (p[1] - q[1]), 0, 1)
		local s, c = math.sin(math.rad(degrees)), math.cos(math.rad(degrees))
		local k = if c > 0 then 3 else 4
		local wide, far = p[2] + (q[2] - p[2]) * t, p[k] + (q[k] - p[k]) * t
		return 1 / math.sqrt((s / wide) ^ 2 + (c / far) ^ 2)
	end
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
			if o.hem then
				local y = o.rows[which(row)][1]
				out *= reach(degrees, y + lift(degrees, which(row))) / reach(degrees, y)
			end
			return out
		end,
		lift = if lift
			then function(degrees, row)
				return lift(degrees, which(row))
			end
			else nil,
		colour = function(row)
			return if row < m then inside else o.colour
		end,
	})
	if o.front then
		-- Its edges come to where they shall be, the cloth between them and her sides goes along.
		for i = 1, #shape.x do
			local x, y, z = shape.x[i], shape.y[i], shape.z[i]
			if z >= 0 then
				continue
			end
			local old = math.deg(math.atan2(math.abs(x), -z))
			local k = 2
			while k < n and o.rows[k][1] > y do
				k += 1
			end
			local first = math.deg(math.atan(math.tan(math.rad(o.from)) * o.rows[k][2] / o.rows[k][3]))
			local now = math.deg(math.asin(math.min(o.front(y) / o.rows[k][3], 0.95)))
			local new = now + (old - first) * (90 - now) / (90 - first)
			local r = math.sqrt(x * x + z * z) * reach(new, y) / reach(old, y)
			shape.x[i] = math.sign(x) * r * math.sin(math.rad(new))
			shape.z[i] = -r * math.cos(math.rad(new))
		end
		shape:Touch()
	end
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

local function none(): any
	return function()
		return 9
	end
end
function Skirt.close(w: Any): Any
	local fields = table.clone(w._fields)
	fields.arm = none
	-- Behind and in front it goes over softly from one leg to the other: a hem that does not tear.
	return w.Bind.mix(w.Bind.body(fields, -1), w.Bind.body(fields, 1), function(x)
		return soft(-0.32, 0.32, x)
	end)
end

function Skirt.inside(x: number, z: number, a: number?, c: number?): boolean
	return a ~= nil and c ~= nil and a * x + c * z < -0.3 * math.sqrt(x * x + z * z)
end

return Skirt
