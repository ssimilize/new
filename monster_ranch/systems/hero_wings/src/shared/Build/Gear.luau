--!native
--[[
	Gear: a brass gear wheel as a toy maker cuts it: a thick disc, square teeth around it a little lower than the disc, a dome in the
	middle, everything seen from both sides. Its paint is the same all around, so it may turn without its light turning with it.

		Gear.make(w, { teeth, at = Vector3, unit = 0.042, turn = degrees of its first tooth, thick = 0.09, low = 0.062, hub = 1,
		               sides, colours = Gear.brass(w, gold) }) -> shape     flat, looks along Z; teeth and light are painted as rules,
		                                     so put it with tones = false
		Gear.pitch(teeth, unit?) -> studs     two wheels mesh when their middles are as far apart as both pitches together
		Gear.mesh(a, turnA, way, b) -> turnB  degrees: how the wheel with b teeth stands beside one with a teeth that stands at
		                                     turnA; way = where b lies, seen from a. Speeds and directions follow by themselves,
		                                     also while one wheel is swung around the other
		Gear.brass(w, gold) -> { face, light, side, dark }
]]
local Gear = {}

local rad, sin, cos, sqrt, abs = math.rad, math.sin, math.cos, math.sqrt, math.abs
local UNIT = 0.042
Gear.UNIT = UNIT

function Gear.pitch(teeth: number, unit: number?): number
	return teeth * (unit or UNIT)
end

function Gear.mesh(a: number, turn: number, way: number, b: number): number
	-- A tooth of one stands in a gap of the other.
	return way + 180 + (180 - a * (turn - way)) / b
end

function Gear.brass(w: any, gold: number): any
	local mix = w.Colour.mix
	local r, g, b = w.Colour.split(gold)
	local function part(x: number, y: number, z: number): number
		return w.Colour.rgb(r * x, g * y, b * z)
	end
	return {
		face = gold,
		light = mix(gold, 0xFFFFFF, 0.42),
		side = part(0.87, 0.74, 0.62),
		dark = part(0.7, 0.5, 0.36),
	}
end

local function build(w: any, o: any, grow: number, plain: number?): any
	local teeth, unit = o.teeth, o.unit or UNIT
	local thick, low, hub = o.thick or 0.09, o.low or 0.062, o.hub or 1
	local at, c = o.at, o.colours
	local few = w.far
	local disc, tip = teeth * unit - unit * 2.3, teeth * unit + unit * 1.85
	local edge = 0.022
	local shape = w.Shape.new()
	local t, r = thick + grow, disc + grow
	local lying = CFrame.new(at) * CFrame.Angles(rad(90), 0, 0)
	local sides = o.sides or if few then 9 else 24
	local rows = if few
		then { { -t, r }, { t, r } }
		else { { -t, r - edge }, { -t + edge, r }, { t - edge, r }, { t, r - edge } }
	shape:Add(
		w.Loft.make(rows, {
			sides = sides,
			crisp = 40,
			colour = function(row, degrees)
				if plain then
					return plain
				elseif degrees == 0 then
					return c.face
				end
				return if few or row == 2 then c.side else c.light
			end,
		}),
		lying
	)
	if hub > 0 and not few and not plain then
		local h = 0.108 * hub
		for _, way in { 1, -1 } do
			local dome = { { t - 0.01, h }, { t + h * 0.55, h * 0.72 }, { t + h * 0.8, 0 } }
			if way < 0 then
				dome = { { -dome[3][1], 0 }, { -dome[2][1], dome[2][2] }, { -dome[1][1], h } }
			end
			shape:Add(
				w.Loft.make(dome, {
					sides = 8,
					bottom = false,
					top = false,
					crisp = 100,
					colour = function(row)
						return if (row == 1) == (way > 0) then c.face else c.light
					end,
				}),
				lying
			)
		end
	end
	local owner = shape:Part("box")
	local crease = cos(rad(40))
	local deep = low + grow * 0.5 -- (or the ink of one wheel cuts through the teeth of the next)
	for i = 0, teeth - 1 do
		local a = rad((o.turn or 0) + i * 360 / teeth)
		local ox, oy = cos(a), sin(a)
		local first = #shape.x
		for _, z in { deep, -deep } do
			for _, one in
				{
					{ disc * 0.94, unit * 1.48 + grow * 0.8 },
					{ tip + grow, unit * 1.12 + grow * 0.8 },
				}
			do
				for _, k in { -1, 1 } do
					shape:Vertex(
						at.X + ox * one[1] - oy * one[2] * k,
						at.Y + oy * one[1] + ox * one[2] * k,
						at.Z + z
					)
				end
			end
		end
		local function quad(p: number, q: number, s: number, u: number, colour: number)
			shape:Quad(first + p, first + q, first + s, first + u, plain or colour, crease, owner)
		end
		quad(1, 3, 4, 2, c.face)
		quad(5, 6, 8, 7, c.face)
		quad(3, 7, 8, 4, c.light)
		quad(1, 5, 7, 3, c.side)
		quad(2, 4, 8, 6, c.side)
	end
	shape:Touch()
	return shape, disc
end

function Gear.make(w: any, o: any): any
	local shape, disc = build(w, o, 0)
	local at, hub, low = o.at, o.hub or 1, o.low or 0.062
	local ink, c = w.ink, o.colours
	if w.far then
		-- (One dark ring says it from there.)
		if hub > 0 then
			w.Cut.split(shape, function(x, y, z)
				local far = sqrt((abs(x) - abs(at.X)) ^ 2 + (y - at.Y) ^ 2)
				return if abs(z - at.Z) < low + 0.008 then -0.1 else 0.055 * hub - abs(far - 0.17 * hub)
			end, c.dark)
		end
	else
		local function ring(from: number, to: number, face: boolean): any
			local middle, half = (from + to) / 2, (to - from) / 2
			return function(x, y, z)
				if (abs(z - at.Z) > low + 0.008) ~= face then
					return -0.1
				end
				return half - abs(sqrt((abs(x) - abs(at.X)) ^ 2 + (y - at.Y) ^ 2) - middle)
			end
		end
		-- Where a tooth goes under the disc.
		w.Cut.split(shape, ring(disc + 0.004, disc + 0.036, false), ink)
		if hub > 0 then
			w.Cut.split(shape, ring(0.11 * hub, 0.232 * hub, true), ink)
			w.Cut.split(shape, ring(0.11 * hub + 0.034, 0.232 * hub - 0.03, true), c.dark)
		end
	end
	shape._hull = function(line: number): any
		return (build(w, o, line, 0))
	end
	return shape
end

return Gear
