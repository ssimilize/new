--!native
--[[
	Sleeve: a wide sleeve that hangs from the arm and is open at the hand: kimono, robe, witch, angel. Two walls, one sees the
	lining. It is made in the space of the right arm (-Y runs down the arm, +X away from the body, -Z to the front): put it
	with on = "arm", bind = "limb".

		Sleeve.make(w, {
			rows = { { t, out, inside, front, back } }     how far the cloth is from the arm, t studs down from the shoulder; the last
			                                               t at least as far as the hem hangs anywhere
			hem = { t, out, back }     the opening is a plane: it lies t studs down the arm, `out` less for every stud away from the
			                           body, `back` more for every stud to the back
			head = { -0.2, -0.08, 0.05 }   rows before `from`: a round top that covers the shoulder of the body
			from = 0.2, steps = 6      where it begins (inside of the cloth of the shoulder), rows of the outer wall
			inner = { 0.45, 0.8 }      rows of the lining before the hem, as shares of the way from `from` to there
			border = { colour, wide, line }   goes around the hem into the sleeve: so wide, then a line of ink
			sides = 36, thick = 0.035, colour, inside
		}) -> shape, sleeve
		sleeve.far(x, y, z)        studs to the hem, above 0 on the cloth: borders, dark linings
		sleeve.inside(x, z, a, c)  true on the lining, for the rules of a painting: a, c of the normal
]]
local Sleeve = {}

local sin, cos, rad, sqrt, clamp = math.sin, math.cos, math.rad, math.sqrt, math.clamp

function Sleeve.make(w: any, o: any): (any, any)
	local rows, hem = o.rows, o.hem
	local from, steps, thick = o.from or 0.2, o.steps or 6, o.thick or 0.035
	local inner = o.inner or { 0.45, 0.8 }
	-- How far the cloth is from the arm at one height, to that side and to the front or back.
	local function wall(t: number, s: number, c: number): (number, number)
		local i = 2
		while i < #rows and rows[i][1] < t do
			i += 1
		end
		local p, q = rows[i - 1], rows[i]
		local k = clamp((t - p[1]) / (q[1] - p[1]), 0, 1)
		local a, b = if s > 0 then 2 else 3, if c > 0 then 4 else 5
		return p[a] + (q[a] - p[a]) * k, p[b] + (q[b] - p[b]) * k
	end
	local list = {}
	local tints = {}
	for i, share in inner do
		list[i], tints[i] = { share, thick, 0 }, o.inside
	end
	if o.border then
		local size = sqrt(1 + hem[2] ^ 2 + hem[3] ^ 2)
		table.insert(list, { 1, thick, (o.border[2] + o.border[3]) * size })
		table.insert(tints, w.ink)
		table.insert(list, { 1, thick, o.border[2] * size })
		table.insert(tints, o.border[1])
	end
	table.insert(list, { 1, thick, 0.012 })
	local lining, flat = #list, {}
	tints[lining] = if o.border then o.border[1] else o.colour -- the rim
	for i = steps, 0, -1 do
		table.insert(list, { i / steps, 0, 0 })
	end
	for i = #(o.head or {}), 1, -1 do
		table.insert(list, { 0, 0, 0, o.head[i] })
	end
	for i = 1, #list do
		flat[i] = { -i, 1 }
	end
	local sides = o.sides or 36
	local shape = w.Loft.make(flat, {
		sides = sides,
		bottom = false,
		top = o.head ~= nil,
		crisp = 70,
		colour = function(row)
			return if row <= lining then tints[row] else o.colour
		end,
	})
	for i = 0, sides - 1 do
		local s, c = sin(rad(i * 360 / sides)), cos(rad(i * 360 / sides))
		-- Where the hem is there: the wall and the plane meet.
		local hang = hem[1]
		for _ = 1, 14 do
			local wide, deep = wall(hang, s, c)
			hang = (hang + hem[1] - hem[2] * wide * s - hem[3] * deep * c) / 2
		end
		for r, one in list do
			local n = (r - 1) * sides + i + 1
			local t = one[4] or from + (hang - from) * one[1] - one[3]
			local wide, deep = wall(t, s, c)
			shape.x[n], shape.z[n] = (wide - one[2]) * s, -(deep - one[2]) * c
			shape.y[n] = -t
		end
	end
	if o.head then
		-- The middle of the lid.
		for n = #list * sides + 1, #shape.x do
			shape.x[n], shape.y[n], shape.z[n] = 0, -o.head[1], 0
		end
	end
	shape:Touch()
	local size = sqrt(1 + hem[2] ^ 2 + hem[3] ^ 2)
	local sleeve = {}
	function sleeve.far(x: number, y: number, z: number): number
		return (hem[1] - hem[2] * x + hem[3] * z + y) / size
	end
	function sleeve.inside(x: number, z: number, a: number?, c: number?): boolean
		return a ~= nil and c ~= nil and a * x + c * z < 0
	end
	return shape, sleeve
end

-- Where the arms are while she stands: a field (0 on the sleeve, rows as for Loft in the space of the arm). The body is cut with
-- the arms 35 degrees out, she stands with them at 18 and a little forward: a line painted from the bind pose would lie too far out.
function Sleeve.hanging(w: any, rows: { { number } }): any
	return w.Field.pair(
		w.Field.put(
			w.Field.column(rows, 0.02),
			w.Figure.bind("rightshoulder") * CFrame.Angles(math.rad(8), 0, math.rad(-17))
		)
	)
end

-- The line round the hanging sleeve, painted on the body it leans on (two forms that touch show no ink of their own).
-- As thin as the ink: when she lifts the arm the whole of it shows, and a broad one looked like a black frame there.
function Sleeve.line(w: any, body: any, rows: { { number } }, half: number?)
	if w.far then
		return
	end
	local reach, wide = Sleeve.hanging(w, rows), half or 0.02
	w.Cut.split(body, function(x: number, y: number, z: number): number
		return wide - math.abs(reach(x, y, z) - 0.014)
	end, w.ink)
end

return Sleeve
