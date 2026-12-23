--!native
--!optimize 2
--[[
	Leaf: a thin curved sheet: paper, cloth, the skin of a wing, a petal, a feather. Closed, the same from both sides.

		Leaf.make({
			at      fn(u, v) -> Vector3: the middle of the sheet, u and v from 0 to 1
			cells   { 6, 4 }: pieces along u and v; or two lists of shares { { 0, 0.2, 1 }, { 0, 0.5, 1 } }
			thick   0.03 studs, or fn(u, v) -> studs (a pillow); it may be 0 at an edge
			colour  a number or fn(u, v, front) -> number; front: on the side its normal looks to (du x dv)
			crisp   35: edges sharper than so many degrees are hard
		}) -> shape      places where several u, v meet in one point (the root of a petal) are fine

		Leaf.between(a, b, bulge?) -> at      between two edges, each a list of Vector3 or a function of u: v = 0 is a, 1 is b;
		                              bulge = fn(u, v) -> Vector3 is added (a sail in the wind)
		Leaf.edge(points, steps?) -> fn(share) -> Vector3       a soft line through the points, by its length
]]
local Packages = game:GetService("ReplicatedStorage").Packages
local Shape = require(Packages.Shape)
local Lock = require(Packages.Wear).Lock

type Any = any

local Leaf = {}

function Leaf.edge(points: { Vector3 }, steps: number?): (number) -> Vector3
	local path = if #points > 2 then Lock.soft(points, steps or 8) else points
	local sum = { 0 }
	for i = 2, #path do
		sum[i] = sum[i - 1] + (path[i] - path[i - 1]).Magnitude
	end
	local long = sum[#path]
	return function(share)
		local goal = math.clamp(share, 0, 1) * long
		local i = 1
		while i < #path - 1 and sum[i + 1] < goal do
			i += 1
		end
		return path[i]:Lerp(path[i + 1], (goal - sum[i]) / math.max(sum[i + 1] - sum[i], 1e-6))
	end
end

function Leaf.between(a: Any, b: Any, bulge: Any?): (number, number) -> Vector3
	local one = if type(a) == "function" then a else Leaf.edge(a)
	local two = if type(b) == "function" then b else Leaf.edge(b)
	return function(u, v)
		local p = one(u):Lerp(two(u), v)
		return if bulge then p + bulge(u, v) else p
	end
end

local function shares(cells: any): { number }
	if type(cells) == "table" then
		return cells
	end
	local out = {}
	for i = 0, cells do
		out[i + 1] = i / cells
	end
	return out
end

function Leaf.make(o: Any): Any
	Shape.Rest()
	local cells = o.cells or { 6, 4 }
	local us, vs = shares(cells[1]), shares(cells[2])
	local at, thick, colour = o.at, o.thick or 0.03, o.colour or 0xFFFFFF
	local shape = Shape.new()
	local owner = shape:Part("ball")
	local crease = math.cos(math.rad(o.crisp or 35))
	local flat = if type(colour) == "function" then 0xFFFFFF else colour
	local e = 0.01
	local where, seen = {}, {}
	-- One corner on each side; those that lie on each other are one.
	local function corner(u: number, v: number, front: boolean): number
		local p: Vector3 = at(u, v)
		local du = at(math.min(u + e, 1), v) - at(math.max(u - e, 0), v)
		local dv = at(u, math.min(v + e, 1)) - at(u, math.max(v - e, 0))
		if du.Magnitude < 1e-6 or dv.Magnitude < 1e-6 then
			-- The root of a petal: the direction a little further in.
			local a, b = math.clamp(u, 0.06, 0.94), math.clamp(v, 0.06, 0.94)
			du, dv = at(a + e, b) - at(a - e, b), at(a, b + e) - at(a, b - e)
		end
		local out = du:Cross(dv)
		out = if out.Magnitude > 1e-9 then out.Unit else Vector3.zAxis
		local half = (if type(thick) == "function" then thick(u, v) else thick) / 2
		local q = p + out * (if front then half else -half)
		local key = string.format("%.4f %.4f %.4f", q.X, q.Y, q.Z)
		local index = where[key]
		if not index then
			index = shape:Vertex(q.X, q.Y, q.Z)
			where[key] = index
		end
		return index
	end
	local grid: any = { {}, {} }
	for side = 1, 2 do
		for i, u in us do
			grid[side][i] = {}
			for j, v in vs do
				grid[side][i][j] = corner(u, v, side == 1)
			end
		end
	end
	local function triangle(a: number, b: number, c: number, places: { number }, front: boolean)
		if a == b or b == c or c == a then
			return
		end
		shape:Triangle(a, b, c, flat, crease, owner)
		table.insert(seen, { places, front })
	end
	local function quad(a: number, b: number, c: number, d: number, places: { number }, front: boolean)
		local p = places
		triangle(a, b, c, { p[1], p[2], p[3], p[4], p[5], p[6] }, front)
		triangle(a, c, d, { p[1], p[2], p[5], p[6], p[7], p[8] }, front)
	end
	local nu, nv = #us, #vs
	for i = 1, nu - 1 do
		for j = 1, nv - 1 do
			local a, b, c, d = us[i], us[i + 1], vs[j], vs[j + 1]
			local f, g = grid[1], grid[2]
			quad(f[i][j], f[i + 1][j], f[i + 1][j + 1], f[i][j + 1], { a, c, b, c, b, d, a, d }, true)
			quad(g[i][j], g[i][j + 1], g[i + 1][j + 1], g[i + 1][j], { a, c, a, d, b, d, b, c }, false)
		end
	end
	-- The rim between both sides.
	local function rim(i: number, j: number, k: number, l: number)
		local f, g = grid[1], grid[2]
		quad(
			f[k][l],
			f[i][j],
			g[i][j],
			g[k][l],
			{ us[k], vs[l], us[i], vs[j], us[i], vs[j], us[k], vs[l] },
			true
		)
	end
	for i = 1, nu - 1 do
		rim(i, 1, i + 1, 1)
		rim(i + 1, nv, i, nv)
	end
	for j = 1, nv - 1 do
		rim(1, j + 1, 1, j)
		rim(nu, j, nu, j + 1)
	end
	if type(colour) == "function" then
		for n, one in seen do
			local places, front = one[1], one[2]
			for m = 1, 3 do
				shape.c[n * 3 - 3 + m] = colour(places[m * 2 - 1], places[m * 2], front)
			end
		end
	end
	shape:Touch()
	return shape
end

return Leaf
