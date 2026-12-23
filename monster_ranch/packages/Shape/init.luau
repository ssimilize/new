--!native
--!optimize 2
--[[
	Shape: things made of triangles, as plain numbers. Pure: the same in Lune, on the server and on a client.
	How to use it, with examples: core/client/World/README.md.

	A shape is a list of vertices and triangles. A builder makes one, methods change it and return it, and
	Finish turns it into what an EditableMesh is filled with. Normals never have to be set: they follow from the
	form at the end, smooth over soft edges and hard over sharp ones (Soft says from which angle on).

	Builders (Build.luau)
	  ball(size, detail, square)      box(size, options)       lathe(profile, options)
	  tube(points, radius, options)   slab(outline, thick, options)
	  sheet(width, depth, options)    puff(balls, options)     bunch(balls, options)
	  isle(radius, depth, options)
	Methods that move (Form.luau)
	  Move Turn Scale Bend Twist Taper Warp Inflate Lumps Dents Flat Mirror
	Methods on the surface (Surface.luau)
	  Fine Split Trace Raise Hull Scatter Spots Strip Front Top
	Methods that colour (Paint.luau)
	  Paint Shade Dark
	Here
	  Add Clone Soft Calm Minor Plain Bounds Stats Problems Finish

	Shape.Colour and Shape.Outline are the two helpers. Shape.Rest is for Craft.Bake only. Colours are numbers, 0xRRGGBB, or Color3.
]]

local Colour = require(script.Colour)
local Outline = require(script.Outline)

local Shape = {}
Shape.__index = Shape
Shape.Colour = Colour
Shape.Outline = Outline

type Any = any

--[[
	What is inside:
	  x y z      vertices                     f  three vertices per triangle, counter-clockwise from outside
	  c          a colour per corner          k  per triangle, cosine of the angle from which an edge is hard
	  g          per triangle, how much its light is evened out (toon, fluff), 0 to 1
	  o          per triangle, the plain part it belongs to (0 = left out of the
	             plain version, -1 = ink, inside out on purpose, -2 = left out too, and no picture lies on it)
	  u v w      per vertex a given normal, or nil when none is given
	  parts      { kind, r = { nine numbers, the axes of the part } }
]]
function Shape.new(): Any
	return setmetatable({
		x = {},
		y = {},
		z = {},
		f = {},
		c = {},
		k = {},
		g = {},
		o = {},
		parts = {},
	}, Shape)
end

Shape.WHITE = 0xFFFFFF
-- Called between the steps of a long computation. Whoever bakes puts a function here that lets a frame pass.
function Shape.Rest() end
Shape.SOFT = math.cos(math.rad(50))

-- A plain part of this kind (ball, box, rod); its size is measured from the triangles that name it.
function Shape.Part(self: Any, kind: string, r: { number }?): number
	table.insert(self.parts, { kind = kind, r = r or { 1, 0, 0, 0, 1, 0, 0, 0, 1 } })
	return #self.parts
end

function Shape.Vertex(self: Any, x: number, y: number, z: number): number
	local index = #self.x + 1
	self.x[index], self.y[index], self.z[index] = x, y, z
	if self.u then
		self.u[index], self.v[index], self.w[index] = 0, 0, 0
	end
	return index
end

function Shape.Triangle(
	self: Any,
	a: number,
	b: number,
	c: number,
	colour: number,
	crease: number,
	owner: number
)
	local f, n = self.f, #self.f
	f[n + 1], f[n + 2], f[n + 3] = a, b, c
	local tint = self.c
	tint[n + 1], tint[n + 2], tint[n + 3] = colour, colour, colour
	local t = n // 3 + 1
	self.k[t], self.g[t], self.o[t] = crease, 0, owner
end

-- Two triangles, along the shorter diagonal: rounder edges.
function Shape.Quad(
	self: Any,
	a: number,
	b: number,
	c: number,
	d: number,
	colour: number,
	crease: number,
	owner: number
)
	local x, y, z = self.x, self.y, self.z
	local ac = (x[a] - x[c]) ^ 2 + (y[a] - y[c]) ^ 2 + (z[a] - z[c]) ^ 2
	local bd = (x[b] - x[d]) ^ 2 + (y[b] - y[d]) ^ 2 + (z[b] - z[d]) ^ 2
	if ac <= bd * 1.0001 then
		self:Triangle(a, b, c, colour, crease, owner)
		self:Triangle(a, c, d, colour, crease, owner)
	else
		self:Triangle(a, b, d, colour, crease, owner)
		self:Triangle(b, c, d, colour, crease, owner)
	end
end

-- Forgets what was computed from the old form.
function Shape.Touch(self: Any): Any
	self._corners = nil
	self._smooth = nil
	self._fit = nil
	return self
end

function Shape.Clone(self: Any): Any
	local copy: Any = Shape.new()
	for _, key in { "x", "y", "z", "f", "c", "k", "g", "o", "u", "v", "w" } do
		copy[key] = self[key] and table.clone(self[key])
	end
	for index, part in self.parts do
		copy.parts[index] = table.clone(part)
	end
	return copy
end

-- Turns every triangle inside out.
function Shape.Flip(self: Any): Any
	local f, c = self.f, self.c
	for i = 1, #f, 3 do
		f[i + 1], f[i + 2] = f[i + 2], f[i + 1]
		c[i + 1], c[i + 2] = c[i + 2], c[i + 1]
	end
	return self:Touch()
end

function Shape.Volume(self: Any): number
	local x, y, z, f = self.x, self.y, self.z, self.f
	local sum = 0
	for i = 1, #f, 3 do
		local a, b, c = f[i], f[i + 1], f[i + 2]
		sum += x[a] * (y[b] * z[c] - z[b] * y[c]) + y[a] * (z[b] * x[c] - x[b] * z[c]) + z[a] * (x[b] * y[c] - y[b] * x[c])
	end
	return sum / 6
end

-- For a closed form: makes its outside the side that is drawn.
function Shape.Outward(self: Any): Any
	return if self:Volume() < 0 then self:Flip() else self
end

-- place: nil, a CFrame, a Vector3, or x, y, z. Gives twelve numbers: position, then the matrix row by row.
function Shape.components(place: Any, y: number?, z: number?): ...number
	if place == nil then
		return 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1
	elseif type(place) == "number" then
		return place, y or 0, z or 0, 1, 0, 0, 0, 1, 0, 0, 0, 1
	elseif typeof(place) == "Vector3" then
		return place.X, place.Y, place.Z, 1, 0, 0, 0, 1, 0, 0, 0, 1
	end
	return place:GetComponents()
end

--[[
	Add(other, CFrame or x, y, z): puts a copy of another shape into this one. They stay two bodies that may
	reach into each other.
]]
function Shape.Add(self: Any, other: Any, place: Any, py: number?, pz: number?): Any
	return self:Place(other, 1, Shape.components(place, py, pz))
end

function Shape.Place(
	self: Any,
	other: Any,
	s: number,
	px: number,
	py: number,
	pz: number,
	a: number,
	b: number,
	c: number,
	d: number,
	e: number,
	f: number,
	g: number,
	h: number,
	i: number
): Any
	local x, y, z = self.x, self.y, self.z
	local ox, oy, oz = other.x, other.y, other.z
	local base, count = #x, #ox
	for n = 1, count do
		local vx, vy, vz = ox[n] * s, oy[n] * s, oz[n] * s
		x[base + n] = px + a * vx + b * vy + c * vz
		y[base + n] = py + d * vx + e * vy + f * vz
		z[base + n] = pz + g * vx + h * vy + i * vz
	end
	if other.u and not self.u then
		self.u, self.v, self.w = table.create(base, 0), table.create(base, 0), table.create(base, 0)
	end
	if self.u then
		local u, v, w, ou, ov, ow = self.u, self.v, self.w, other.u, other.v, other.w
		for n = 1, count do
			local vx, vy, vz = 0, 0, 0
			if ou then
				vx, vy, vz = ou[n], ov[n], ow[n]
			end
			u[base + n] = a * vx + b * vy + c * vz
			v[base + n] = d * vx + e * vy + f * vz
			w[base + n] = g * vx + h * vy + i * vz
		end
	end
	local faces, tint, of, oc = self.f, self.c, other.f, other.c
	local start = #faces
	for n = 1, #of do
		faces[start + n] = of[n] + base
		tint[start + n] = oc[n]
	end
	local first = #self.parts
	local k, flat, owner, ok, og, oo = self.k, self.g, self.o, other.k, other.g, other.o
	local t = #k
	for n = 1, #ok do
		k[t + n], flat[t + n] = ok[n], og[n]
		owner[t + n] = if oo[n] > 0 then oo[n] + first else oo[n]
	end
	for _, part in other.parts do
		local r = part.r
		local turned = {}
		for column = 1, 3 do
			local vx, vy, vz = r[column], r[column + 3], r[column + 6]
			turned[column] = a * vx + b * vy + c * vz
			turned[column + 3] = d * vx + e * vy + f * vz
			turned[column + 6] = g * vx + h * vy + i * vz
		end
		table.insert(self.parts, { kind = part.kind, r = turned, mass = part.mass })
	end
	return self:Touch()
end

-- From which angle on an edge is hard: 0 = every facet shows, 180 = never.
function Shape.Soft(self: Any, degrees: number): Any
	local limit = math.cos(math.rad(math.clamp(degrees, 0, 180)))
	limit = if degrees <= 0 then 0.99999 else limit
	local k = self.k
	for t = 1, #k do
		k[t] = limit
	end
	return self:Touch()
end

-- Evens out the light of the engine on this shape, so that what is painted on it is what you see (0 to 1).
function Shape.Calm(self: Any, amount: number): Any
	local g = self.g
	for t = 1, #g do
		g[t] = amount
	end
	return self
end

-- Leaves everything in this shape out of the plain version: small things that only decorate.
function Shape.Minor(self: Any): Any
	local o = self.o
	for t = 1, #o do
		o[t] = math.min(o[t], 0)
	end
	self.parts = {}
	return self:Touch()
end

-- Minor, and the picture of the craft does not lie on it: eyes, threads, buttons, gloss. In the same piece as the rest.
function Shape.Bare(self: Any): Any
	self:Minor()
	local o = self.o
	for t = 1, #o do
		o[t] = if o[t] == -1 then -1 else -2
	end
	return self
end

-- Says that this shape is one plain part: "ball", "box" or "rod" (a cylinder standing up).
function Shape.Plain(self: Any, kind: string): Any
	self:Minor()
	local part = self:Part(kind)
	local o = self.o
	for t = 1, #o do
		o[t] = if o[t] < 0 then o[t] else part
	end
	return self
end

-- lowest x, y, z, highest x, y, z
function Shape.Bounds(self: Any): (number, number, number, number, number, number)
	local ax, ay, az = math.huge, math.huge, math.huge
	local bx, by, bz = -math.huge, -math.huge, -math.huge
	local x, y, z = self.x, self.y, self.z
	for n = 1, #x do
		local vx, vy, vz = x[n], y[n], z[n]
		if vx < ax then
			ax = vx
		end
		if vx > bx then
			bx = vx
		end
		if vy < ay then
			ay = vy
		end
		if vy > by then
			by = vy
		end
		if vz < az then
			az = vz
		end
		if vz > bz then
			bz = vz
		end
	end
	if ax == math.huge then
		return 0, 0, 0, 0, 0, 0
	end
	return ax, ay, az, bx, by, bz
end

function Shape.Stats(self: Any): { triangles: number, vertices: number, parts: number }
	return { triangles = #self.f // 3, vertices = #self.x, parts = #self.parts }
end

require(script.Normals)(Shape)
require(script.Build)(Shape)
require(script.Form)(Shape)
require(script.Surface)(Shape)
require(script.Paint)(Shape)
require(script.Finish)(Shape)

return Shape
