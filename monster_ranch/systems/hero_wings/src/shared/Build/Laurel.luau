--!native
--[[
	Laurel: thick pointed leaves with a ridge down their middle, read off a sheet by their two edges.

		Laurel.leaf(w, {
			frame   CFrame: the plane the leaf lies in: x and y as the edges say, +z towards whoever looks at it
			lit, dark = { { x, y } }     its two edges from the foot to the tip: the side in the light, the side in the shade
			deep    0.09: how thick it is along the ridge      bow   0: how far its middle stands out of the plane
			colours { base, shade, light = nil, rib = nil }
			along   the shares of its length where it has corners (a small leaf needs few)
			half    true: the shade is the whole dark half, up to the ridge; else a band along that edge
			back    true: painted for its mirror image as well (the rules ask |x|); default true
		}) -> shape         its paint lies where the leaf lies; put it with tones = false. Its ink (`_hull`) is made in the plane:
		                    even along both edges, a point at the tip
]]
local Leaf = require(script.Parent.Leaf)
local V = Vector3.new

type Any = any

local Laurel = {}

local US = { 0, 0.12, 0.28, 0.46, 0.64, 0.82, 1 }
local FEW = { 0, 0.3, 0.68, 1 }

local function edge(list: { { number } }): (number) -> Vector3
	local points = {}
	for i, p in list do
		points[i] = V(p[1], p[2], 0)
	end
	return Leaf.edge(points, 5)
end

function Laurel.leaf(w: Any, o: Any): Any
	local lit, dark = edge(o.lit), edge(o.dark)
	local frame: CFrame, deep, bow = o.frame, o.deep or 0.09, o.bow or 0
	local cells = { if w.far then FEW else o.along or US, { 0, 0.5, 1 } }
	local function high(u: number, v: number): Vector3
		return V(0, 0, bow * math.sin(math.pi * u) * (0.6 + 1.6 * v * (1 - v)))
	end
	local function thick(u: number, v: number): number
		return 0.024 + (deep - 0.024) * (1 - math.abs(2 * v - 1)) * math.min(1, 5 * (1 - u), 0.35 + 4 * u)
	end
	local colours = o.colours
	local shape = Leaf.make({
		at = function(u, v)
			return frame * (lit(u):Lerp(dark(u), v) + high(u, v))
		end,
		cells = cells,
		thick = thick,
		colour = colours[1],
	})
	-- The ink goes around it in the plane.
	local tip, foot = lit(1), lit(0):Lerp(dark(0), 0.5)
	local ahead, behind =
		(tip - lit(0.8):Lerp(dark(0.8), 0.5)).Unit, (foot - lit(0.25):Lerp(dark(0.25), 0.5)).Unit
	local function away(one: any, u: number, inside: Vector3): Vector3
		local d = one(math.min(u + 0.02, 1)) - one(math.max(u - 0.02, 0))
		local out = V(-d.Y, d.X, 0).Unit
		return if out:Dot(one(u) - inside) < 0 then -out else out
	end
	shape._hull = function(line: number): any
		return Leaf.make({
			at = function(u, v)
				if u > 0.999 then
					return frame * (tip + ahead * line * 2 + high(u, v))
				end
				local a, b = lit(u), dark(u)
				local p, q = a, b
				if u > 0.001 then
					p, q = a + away(lit, u, b) * line, b + away(dark, u, a) * line
				else
					p, q = a + behind * line, b + behind * line
				end
				return frame * (p:Lerp(q, v) + high(u, v))
			end,
			cells = cells,
			thick = function(u, v)
				return thick(u, v) + 2 * line
			end,
		})
	end

	-- ── The paint ──
	local back = frame:Inverse()
	-- What lies between two shares of the way from the lit edge to the dark one, each a function of u.
	local function zone(from: (number) -> number, to: (number) -> number): any
		local round = {}
		for i = 0, 14 do
			local u = i / 14
			local p = lit(u):Lerp(dark(u), from(u))
			table.insert(round, { p.X, p.Y })
		end
		for i = 14, 0, -1 do
			local u = i / 14
			local p = lit(u):Lerp(dark(u), to(u))
			table.insert(round, { p.X, p.Y })
		end
		local inside = w.Cut.poly(round)
		return function(x: number, y: number, z: number): number
			local p = back * V(if o.back == false then x else math.abs(x), y, z)
			return inside(p.X, p.Y)
		end
	end
	local function belly(u: number): number
		return math.sin(math.pi * math.clamp(u, 0, 1)) ^ 0.6
	end
	w.Cut.split(
		shape,
		if o.half
			then zone(function(u)
				return 0.5 + 0.06 * math.sin(math.pi * 2 * u)
			end, function()
				return 1.5
			end)
			else zone(function(u)
				return 1 - 0.3 * belly(u * 0.94 + 0.03)
			end, function()
				return 1.5
			end),
		colours[2]
	)
	if w.far then
		return shape
	end
	if colours[3] then
		w.Cut.split(
			shape,
			zone(function(u)
				return 0.03 + 0.05 * u
			end, function(u)
				return 0.05 + 0.05 * u + 0.17 * belly(u * 0.92)
			end),
			colours[3]
		)
	end
	if colours[4] then
		w.Cut.split(
			shape,
			zone(function(u)
				return 0.5 - 0.035 * math.max(0, 0.78 - u)
			end, function(u)
				return 0.5 + 0.035 * math.max(0, 0.78 - u)
			end),
			colours[4]
		)
	end
	return shape
end

-- The colours of the leaves of this set from those of the hero: gold for the upper row, a green gold for the lower one.
function Laurel.colours(w: Any): (Any, Any)
	local c, mix = w.colours, w.Shape.Colour.mix
	local gold = c.metal
	local red, middle, blue = w.Shape.Colour.split(gold)
	local green = mix(gold, 0x5E8A00, 0.42)
	local lower = { green, mix(green, 0x3C4600, 0.55), mix(green, 0xFFF6A0, 0.3) }
	if middle < 0.5 * red or blue > 0.7 * middle then
		-- Only gold turns into olive; pink or silver would turn to mud. There the lower leaves have the colour of the berry.
		local other = mix(c.accent or gold, w.ink, 0.2)
		lower = { other, mix(other, w.ink, 0.38), mix(other, 0xFFFFFF, 0.3) }
	end
	return {
		gold,
		mix(gold, 0xB05A00, 0.5),
		mix(gold, 0xFFF6B0, 0.62),
		mix(gold, 0xB05A00, 0.3),
	},
		lower
end

return Laurel
