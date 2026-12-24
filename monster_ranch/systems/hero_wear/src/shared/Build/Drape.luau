--!native
--[[
	Drape: a cape or a wide collar that lies over both arms. Its sides go up with the arms like the cloth of a bat, its middle in
	front and behind stays with the trunk. It is given as the sheet shows it, arms down; here it becomes the form of the bind
	pose, where they stand out.

		local drape = Drape.new(w, { most = 0.88, turn = 22 })     share of the arm at her sides; degrees between sheet and bind pose
		drape.sheet(x, y, z) -> x, y, z      a place of the bind pose as the sheet has it: every rule of a painting asks this first
		drape.bind                           for w:Put
		drape.make({
			rows = { { y, wide, front, back } }     from above to below, on the sheet
			half = fn(y) -> studs                   open in front: its edge so far from the middle (nil: closed all around)
			top = fn(c) -> y, hem = fn(c) -> y      c: 0 = front edge (or front), 1 = behind
			cells = 20 or { 0, 0.05, .. 1 }         columns of one half
			steps = { 0, 0.3, 1 }, inner = { 0.4 }  rows of the outer wall; of the inner one, before its edge
			thick, colour, inside
		}) -> shape, form
			form.at(x, y, z) -> c, side, y      of a place of the bind pose: where it lies around, and its height on the sheet
			form.far(x, y, z) -> studs          to the front edge or the hem, whichever is nearer, above 0 on the cloth
			form.inside(x, z, a, c)             true on the inner wall
]]
local Drape = {}

local abs, sin, cos, rad, deg, atan2, clamp =
	math.abs, math.sin, math.cos, math.rad, math.deg, math.atan2, math.clamp

function Drape.new(w: any, o: any): any
	local Figure, soft = w.Figure, w.Bind.soft
	local index, M = Figure.INDEX, Figure.M
	local SX, SY = M.shoulder.X, M.shoulder.Y
	local most = o.most or 0.88
	local kc, ks = cos(rad(-(o.turn or 22))), sin(rad(-(o.turn or 22)))
	-- How much of the arm a place of the bind pose has.
	local function share(x: number, y: number, z: number): number
		local a = deg(atan2(abs(x), -z))
		return most * soft(14, 62, a) * (1 - soft(108, 168, a)) * (1 - soft(2.55, 3.02, y))
	end
	local drape = {}
	function drape.sheet(x: number, y: number, z: number): (number, number, number)
		local s, u = share(x, y, z), if x < 0 then -1 else 1
		local k, n = 1 - s + s * kc, s * ks
		local p, q = x * u - SX, y - SY
		return u * (SX + p * k - q * n), SY + p * n + q * k, z
	end
	local function back(x: number, y: number, z: number): (number, number)
		local u = if x < 0 then -1 else 1
		local p, q = x * u - SX, y - SY
		local a, b = p, q
		for _ = 1, 14 do
			local s = share(math.max(SX + a, 0), SY + b, z)
			local k, n = 1 - s + s * kc, s * ks
			local d = k * k + n * n
			a, b = (a + (p * k + q * n) / d) / 2, (b + (q * k - p * n) / d) / 2
		end
		return u * math.max(SX + a, 0), SY + b
	end
	local armX, armY = sin(rad(Figure.SPREAD)), -cos(rad(Figure.SPREAD))
	function drape.bind(x: number, y: number, z: number, out: { number }): number
		local s = share(x, y, z)
		local chest = soft(1.88, 2.36, y)
		-- Low behind it gives way to her legs, as the skirt below it does.
		local legs = 0.5 * (1 - soft(1.15, 1.95, y)) * soft(0, 0.5, z) * (1 - s)
		local rest = 1 - s - legs
		local right = soft(-0.4, 0.4, x)
		local bend = s * 0.45 * soft(M.upper - 0.1, M.upper + 0.35, (abs(x) - SX) * armX + (y - SY) * armY)
		local side = if x < 0 then "left" else "right"
		out[1], out[2] = index.root, rest * (1 - chest)
		out[3], out[4] = index.waist, rest * chest
		out[5], out[6] = index[side .. "shoulder"], s - bend
		out[7], out[8] = index[side .. "elbow"], bend
		out[9], out[10] = index.righthip, legs * right
		out[11], out[12] = index.lefthip, legs * (1 - right)
		return 6
	end
	function drape.make(f: any): (any, any)
		local rows, half = f.rows, f.half
		local function size(y: number): (number, number, number)
			local i = 2
			while i < #rows and rows[i][1] > y do
				i += 1
			end
			local p, q = rows[i - 1], rows[i]
			local t = (p[1] - y) / (p[1] - q[1])
			t = clamp(t, 0, 1.3)
			return p[2] + (q[2] - p[2]) * t, p[3] + (q[3] - p[3]) * t, p[4] + (q[4] - p[4]) * t
		end
		local function first(y: number, wide: number): number
			return if half then deg(math.asin(clamp(half(y) / wide, 0, 0.95))) else 0
		end
		local cells = f.cells or 20
		if type(cells) == "number" then
			local many = cells
			cells = {}
			for i = 0, many do
				cells[i + 1] = i / many
			end
		end
		local n = #cells
		-- The columns, from the front along her right side, around, and back to the front.
		local columns = {}
		for i = 1, n do
			table.insert(columns, { cells[i], 1 })
		end
		for i = n - 1, if half then 1 else 2, -1 do
			table.insert(columns, { cells[i], -1 })
		end
		local list, flat = {}, {}
		for _, one in f.inner or { 0.45 } do
			table.insert(list, { one, true })
		end
		table.insert(list, { 1, true })
		local lining = #list
		for i = #f.steps, 1, -1 do
			table.insert(list, { f.steps[i], false })
		end
		for i = 1, #list do
			flat[i] = { i, 1 }
		end
		local thick = f.thick or 0.03
		local shape = w.Loft.make(flat, {
			sides = if half then #columns - 1 else #columns,
			from = if half then 1 else nil,
			to = if half then 359 else nil,
			bottom = false,
			top = false,
			crisp = 70,
			colour = function(row)
				return if row < lining then f.inside else f.colour
			end,
		})
		for r, one in list do
			for i, column in columns do
				local c = column[1]
				local y = f.top(c) + (f.hem(c) - f.top(c)) * one[1]
				local wide, front, behind = size(y)
				local edge = first(y, wide)
				local a = rad(edge + (180 - edge) * c)
				-- In front, where it is open, both walls meet.
				local less = if one[2] and not (half and i == 1 or half and i == #columns) then thick else 0
				local x = column[2] * (wide - less) * sin(a)
				local z = -((if a < math.pi / 2 then front else behind) - less) * cos(a)
				local k = (r - 1) * #columns + i
				local p, q = back(x, y + (if one[2] and one[1] == 1 then 0.012 else 0), z)
				shape.x[k], shape.y[k], shape.z[k] = p, q, z
			end
		end
		shape:Touch()
		local form = {}
		function form.at(x: number, y: number, z: number): (number, number, number)
			local p, q, r = drape.sheet(x, y, z)
			local wide, front, behind = size(q)
			local a = deg(atan2(abs(p) / wide, -r / (if r < 0 then front else behind)))
			local edge = first(q, wide)
			return (a - edge) / (180 - edge), p, q
		end
		function form.far(x: number, y: number, z: number): number
			local c, p, q = form.at(x, y, z)
			local low = q - f.hem(clamp(c, 0, 1))
			if not half or z > 0 then
				return low
			end
			-- The two edges meet in a round corner.
			local side = (abs(p) - half(q)) * 0.94
			low *= 0.8 + 0.2 * clamp(c * 5, 0, 1)
			local h = math.max(0.16 - abs(low - side), 0) / 0.16
			return math.min(low, side) - h * h * 0.04
		end
		function form.inside(x: number, z: number, a: number?, c: number?): boolean
			return a ~= nil and c ~= nil and a * x + c * z < 0
		end
		return shape, form
	end
	return drape
end

return Drape
