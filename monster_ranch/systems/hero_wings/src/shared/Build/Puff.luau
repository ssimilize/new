--!native
--!optimize 2
--[[
	Puff: a flat outline blown up like a cushion: stars, hearts, moons, clouds, buttons, leaves. Closed, the same from both sides.

		Puff.make({
			line    { { x, y } }: counter-clockwise, see packages/Shape/Outline
			deep    0.2: how thick it is in the middle        rim   0.25: the share of it that its edge has (0 = sharp)
			steps   { 0.72, 0.36 }: rings on the way in        middle { x, y }: seen from there every edge must be free
			colour  a number or fn(x, y, share) -> number, share 1 at the edge, 0 in the middle
			crisp   60
		}) -> shape      looks to Z; Puff.at(shape, CFrame) puts it in its place, with what is painted on it
]]
local Shape = require(game:GetService("ReplicatedStorage").Packages.Shape)

type Any = any

local Puff = {}

function Puff.make(o: Any): Any
	Shape.Rest()
	local line, deep, rim = o.line, o.deep or 0.2, o.rim or 0.25
	local steps = o.steps or { 0.72, 0.36 }
	local many = #line
	local middle = o.middle or { 0, 0 }
	local colour = o.colour or 0xFFFFFF
	local paint = type(colour) == "function"
	local shape = Shape.new()
	local owner = shape:Part("ball")
	local crease = math.cos(math.rad(o.crisp or 60))
	local seen: { number } = {}
	local function place(n: number, share: number): (number, number)
		return middle[1] + (line[n][1] - middle[1]) * share, middle[2] + (line[n][2] - middle[2]) * share
	end
	local function vertex(n: number, share: number, side: number): number
		local x, y = place(n, share)
		local high = deep / 2 * (rim + (1 - rim) * math.sqrt(math.max(0, 1 - share * share)))
		local index = shape:Vertex(x, y, side * high)
		seen[index] = if paint then colour(x, y, share) else colour
		return index
	end
	local function triangle(a: number, b: number, c: number)
		shape:Triangle(a, b, c, 0xFFFFFF, crease, owner)
		local n = #shape.c
		shape.c[n - 2], shape.c[n - 1], shape.c[n] = seen[a], seen[b], seen[c]
	end
	local edge = {}
	for side = 1, -1, -2 do
		local rows = {}
		for r, share in { 1, table.unpack(steps) } do
			rows[r] = {}
			for n = 1, many do
				rows[r][n] = vertex(n, share, side)
			end
		end
		edge[side] = rows[1]
		for r = 1, #rows - 1 do
			for n = 1, many do
				local k = n % many + 1
				local a, b, c, d = rows[r][n], rows[r][k], rows[r + 1][k], rows[r + 1][n]
				if side > 0 then
					triangle(a, b, c)
					triangle(a, c, d)
				else
					triangle(a, c, b)
					triangle(a, d, c)
				end
			end
		end
		local last = rows[#rows]
		local heart = shape:Vertex(middle[1], middle[2], side * deep / 2)
		seen[heart] = if paint then colour(middle[1], middle[2], 0) else colour
		for n = 1, many do
			local k = n % many + 1
			if side > 0 then
				triangle(last[n], last[k], heart)
			else
				triangle(last[n], heart, last[k])
			end
		end
	end
	if rim > 0 then
		for n = 1, many do
			local k = n % many + 1
			local a, b, c, d = edge[1][n], edge[1][k], edge[-1][k], edge[-1][n]
			triangle(a, c, b)
			triangle(a, d, c)
		end
	end
	shape:Touch()
	return shape
end

-- What was painted on it (Cut writes rules down, asked for every pixel) goes with it: a rule is asked where the point was before.
function Puff.at(shape: Any, place: CFrame): Any
	local new = Shape.new():Add(shape, place)
	local rules = shape.rules
	if rules then
		local back = place:Inverse()
		local function asked(what: any): any
			if type(what) ~= "function" then
				return what
			end
			return function(
				x: number,
				y: number,
				z: number,
				a: number?,
				b: number?,
				c: number?,
				...: any
			): any
				local at = back * Vector3.new(x, y, z)
				local way = back:VectorToWorldSpace(Vector3.new(a or 0, b or 0, c or 0))
				return what(at.X, at.Y, at.Z, way.X, way.Y, way.Z, ...)
			end
		end
		local list = {}
		for n, rule in rules do
			local one = table.clone(rule)
			one.field, one.only = asked(rule.field), asked(rule.only)
			one.inside, one.outside = asked(rule.inside), asked(rule.outside)
			list[n] = one
		end
		new.rules = list
	end
	return new
end

return Puff
