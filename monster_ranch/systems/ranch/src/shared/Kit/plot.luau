-- What a ranch is made of: lawn, paths, fence, gate and bell, the hill, the flower that catches a flyer, wind socks.
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local CREAM, WHITE, RED, PINK = 0xFFF3DC, 0xFFFDF5, 0xFF5A5F, 0xFF7FC0
local SKY, TEAL, WOOD, DARK = 0x5CC6FF, 0x25E0D0, 0xE0A45C, 0xB5703F

local function dress(make: any, shape: any, unit: number, line: number, more: any?): any
	local options = { unit = unit, line = line, strokes = 0, shine = false, shade = 0.28 }
	for key, value in more or {} do
		options[key] = value
	end
	return make.Craft.toon(shape, options)
end

-- One panel, 20 along x, as if children had sawn and painted it. `odd` = the plank with something special.
local function fence(make: any, seed: number, paint: any): (any, number)
	local Shape = make.Shape
	local panel = Shape.new()
	for _, y in { 1.5, 3.4 } do
		panel:Add(
			Shape.box(Vector3.new(20.4, 0.62, 0.45), { colour = CREAM }):Turn(0, 0, 0.8 * math.sin(seed + y)),
			0,
			y,
			-0.38
		)
	end
	for i = 0, 6 do
		local w = 1.02 + 0.13 * math.sin(i * 2.7 + seed)
		local h = 4.5 + 0.55 * math.sin(i * 1.9 + seed * 2)
		local plank = Shape.slab({
			{ -w, 0 },
			{ w, 0 },
			{ w * 1.04, h - 0.7 },
			{ w * 0.5, h },
			{ -w * 0.5, h + 0.06 },
			{ -w * 1.04, h - 0.65 },
		}, 0.5, { colour = paint[i] or WHITE })
		panel:Add(plank:Turn(0, 0, 2.6 * math.sin(i * 3.3 + seed)), -8.6 + i * 2.87, 0, 0)
	end
	return panel, 4.5
end

-- One flower: petals in a cup around a round heart, held at the foot of its stem. `tilt` = how far it nods to +z.
local function daisy(
	make: any,
	size: number,
	tall: number,
	tilt: number,
	tint: any,
	heart: any,
	open: number
): (any, any)
	local Shape = make.Shape
	local bloom = Shape.new()
	local count = 8
	for i = 1, count do
		-- A spoon: narrow at the heart, round at its end, its rim bent up.
		local petal = Shape.sheet(1, 1, {
			cells = { 2, 2 },
			colour = tint,
			at = function(u, v)
				local along = 0.16 + 0.84 * v
				local wide = 0.2 + 0.24 * math.sin(math.min(1, v * 1.15) * math.pi * 0.78)
				if v == 1 then
					wide *= 0.55
				end
				local across = (u - 0.5) * 2 * wide
				return across * size, (open * along * along + 0.35 * across * across) * size, along * size
			end,
		})
		petal:Paint(function(_, _, z)
			return Shape.Colour.mix(
				Shape.Colour.mix(tint, heart, 0.45),
				tint,
				math.clamp(z / size * 1.9 - 0.15, 0, 1)
			)
		end)
		-- Seen from below too.
		local under = petal:Clone():Flip():Paint(Shape.Colour.dark(tint, 0.12)):Move(0, -0.03, 0)
		petal:Add(under)
		bloom:Add(petal:Turn(0, i / count * 360 + 3 * math.sin(i * 5), 0), 0, 0.02 * (i % 2), 0)
	end
	bloom:Add(Shape.ball(Vector3.new(0.62, 0.4, 0.62) * size, 2):Paint(heart), 0, 0.08 * size, 0)
	bloom:Turn(tilt, 0, 0)
	local lean = math.sin(math.rad(tilt)) * 0.35
	local stem = Shape.tube(
		{ { 0, 0, -lean }, { 0, tall * 0.6, -lean * 0.9 }, { 0, tall, 0 } },
		0.075,
		{ sides = 4, smooth = 1, colour = 0x4E9E45 }
	)
	return stem, bloom:Move(0, tall, 0)
end

-- A clump: blades that bend, `tints` flowers among them, a bud. The outline is thin: these stand close to the eye.
local function clump(seed: number, tints: { any }, heart: any): any
	return function(make)
		local Shape = make.Shape
		local green, blooms = Shape.new(), Shape.new()
		for i = 0, 8 do
			local a, r = i * 2.4 + seed, 0.5 + 0.62 * math.sqrt(i)
			local tall = 1.15 + 0.5 * math.sin(i * 1.9 + seed * 2)
			local bend = 0.45 + 0.3 * math.sin(i * 3.1)
			local tone = ({ 0x5DB84F, 0x79CC5A, 0x479F4B })[i % 3 + 1]
			local blade = Shape.sheet(1, 1, {
				cells = { 2, 2 },
				colour = tone,
				at = function(u, v)
					local wide = 0.24 * (1 - v) ^ 0.7 + 0.01
					return (u - 0.5) * 2 * wide,
						tall * v * (1 - 0.18 * v * bend),
						bend * v * v + (if u == 0.5 then -0.09 * (1 - v) else 0)
				end,
			})
			blade:Paint(function(_, y)
				return Shape.Colour.mix(
					Shape.Colour.dark(tone, 0.22),
					Shape.Colour.light(tone, 0.18),
					math.clamp(y / tall, 0, 1)
				)
			end)
			blade:Add(blade:Clone():Flip():Move(0, 0, -0.03))
			green:Add(blade:Turn(0, 90 - math.deg(a), 0), math.cos(a) * r, 0, math.sin(a) * r)
		end
		for i, tint in tints do
			local a, r = i * 2.1 + seed * 1.3, 0.5 + 0.42 * i
			local size = 0.78 + 0.2 * math.sin(i * 2.7 + seed)
			local tall = 1.15 + 0.32 * math.sin(i * 4.1 + seed * 3)
			local stem, bloom = daisy(
				make,
				size,
				tall,
				34 + 14 * math.sin(i * 1.7 + seed),
				tint,
				heart,
				0.34 + 0.16 * (i % 3)
			)
			local place = CFrame.new(math.cos(a) * r, 0, math.sin(a) * r * 0.8)
				* CFrame.Angles(0, 0.7 * math.sin(i * 2.9 + seed), 0)
			green:Add(stem, place)
			blooms:Add(bloom, place)
		end
		green:Add(Shape.ball(Vector3.new(0.34, 0.5, 0.34), 2):Paint(tints[1]), -1.1, 0.95, 0.9)
		green:Add(Shape.tube({ { -1, 0, 0.8 }, { -1.1, 0.8, 0.9 } }, 0.06, { sides = 3, colour = 0x4E9E45 }))
		green:Add(blooms)
		return { make.Craft.piece(green:Calm(0.55), "SmoothPlastic") }
	end
end

-- A stepping stone somebody rounded by walking on it: a cushion with moss at its foot. Painted, not inked: there are many.
local function stone(
	into: any,
	owner: number,
	Colour: any,
	place: { number },
	size: number,
	colour: number,
	index: number
)
	local r, sides = size / 2, 14
	local moss, deep = 0x7CC25C, 0x3F8F4F
	local rows = {}
	-- radius, height, how far moss lifts it on its side
	for k, row in { { 0, 0.68, 0 }, { 0.9, 0.52, 0 }, { 1.01, 0.2, 0.2 }, { 1.05, -0.1, 0 } } do
		rows[k] = {}
		for i = 1, if k == 1 then 1 else sides do
			local a = i / sides * 2 * math.pi
			local wave = 1 + 0.07 * math.sin(a * 2 + index) + 0.035 * math.sin(a * 3 + index * 2)
			local lift = row[3] * math.max(0, math.cos(a - index * 2.4))
			rows[k][i] = into:Vertex(
				place[1] + math.cos(a) * r * row[1] * wave,
				row[2] + lift,
				place[2] + math.sin(a) * r * row[1] * wave
			)
		end
	end
	local light, low = Colour.light(colour, 0.35), Colour.dark(colour, 0.16, 0.6)
	local tones = { { light, colour }, { colour, low }, { moss, deep } }
	for k, tone in tones do
		for i = 1, sides do
			local n = i % sides + 1
			local from = #into.f
			if k == 1 then
				into:Triangle(rows[1][1], rows[2][n], rows[2][i], colour, -1, owner)
			else
				into:Quad(
					rows[k][i],
					rows[k][n],
					rows[k + 1][n],
					rows[k + 1][i],
					colour,
					if k == 3 then 0.6 else -1,
					owner
				)
			end
			for c = from + 1, #into.f do
				local v = into.f[c]
				into.c[c] = if k == 1 and v == rows[1][1]
						or k > 1 and (v == rows[k][i] or v == rows[k][n])
					then tone[1]
					else tone[2]
			end
		end
	end
end

-- Pressed into a stone, flat: a paw, or the crack of somebody heavy.
local function print(Shape: any, r: number, index: number, colour: any): any
	local out = Shape.new()
	if index % 3 == 0 then
		out:Add(Ink.disc(Shape, r * 0.62, r * 0.5, colour, 8), 0, -r * 0.16, 0)
		for k = -1.5, 1.5 do
			out:Add(
				Ink.disc(Shape, r * 0.23, r * 0.28, colour, 6),
				k * r * 0.25,
				r * (0.34 - 0.07 * k * k),
				0
			)
		end
	else
		-- A crack: wide in the middle, a point at both ends.
		local line = {
			{ -0.7, 0.3, 0 },
			{ -0.25, 0.05, 0.05 },
			{ 0, 0.2, 0.06 },
			{ 0.32, -0.1, 0.045 },
			{ 0.6, -0.05, 0 },
		}
		for i, at in line do
			out:Vertex(at[1] * r, (at[2] + at[3]) * r, 0)
			out:Vertex(at[1] * r, (at[2] - at[3]) * r, 0)
			if i == 2 then
				out:Triangle(1, 4, 3, colour, -1, 0)
			elseif i == #line then
				out:Triangle(i * 2 - 3, i * 2 - 2, i * 2, colour, -1, 0)
			elseif i > 1 then
				out:Quad(i * 2 - 3, i * 2 - 2, i * 2, i * 2 - 1, colour, -1, 0)
			end
		end
	end
	return out:Turn(-90, index * 97, 0):Minor()
end

return {
	-- Three different clumps, about 6 across, nothing higher than 2.2. Their front (+z) is where somebody walks by.
	["toon/daisies"] = clump(1, { WHITE, WHITE, WHITE, WHITE }, 0xFFC93C),
	["toon/daisies_pink"] = clump(2, { 0xFFB3D4, WHITE, 0xFF8FBE }, 0xFFD95A),
	["toon/daisies_blue"] = clump(3, { 0x9CB8FF, 0xC3B2FF, WHITE, 0x9CB8FF, 0xC3B2FF }, 0xFFE07A),

	-- All paths of a ranch in one piece, in the frame of the plot.
	["toon/paths"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local all, prints = Shape.new(), Shape.new()
			local owner = all:Part("box")
			local index = 0
			for _, path in require(script.Parent.Parent.Stones) do
				for _, at in path do
					index += 1
					local size = 4.2 + 0.7 * math.sin(index * 2.3)
					local colour = ({ 0xF4E6C8, 0xF0C9B4, 0xE8DCC4, 0xF7DDA6, 0xDCD6D2 })[index % 5 + 1]
					stone(all, owner, Shape.Colour, at, size, colour, index)
					if index % 3 ~= 1 then
						prints:Add(
							print(Shape, size / 2, index, Shape.Colour.dark(colour, 0.24, 0.8)),
							at[1],
							0.69,
							at[2]
						)
					end
				end
			end
			return { make.Craft.piece(all:Add(prints):Calm(0.35), "SmoothPlastic") }
		end,
	},

	["toon/fence"] = function(make)
		local panel = fence(make, 1, { [2] = PINK, [5] = SKY })
		return dress(make, panel, 6, 0.17)
	end,

	-- Somebody looks through a knothole; nobody knows who.
	["toon/fence_peep"] = function(make)
		local Shape = make.Shape
		local panel = fence(make, 4, { [3] = TEAL, [6] = 0xFFD23F })
		local face = Shape.new()
		face:Add(Ink.disc(Shape, 1.5, 1.25, 0x3A2B4F, 10), -8.6 + 4 * 2.87, 2.5, 0.32)
		face:Add(Ink.eye(Shape, 0.52, { points = 7, look = { 0.7, 0.1 } }), -8.6 + 4 * 2.87 - 0.3, 2.5, 0.38)
		face:Add(Ink.eye(Shape, 0.52, { points = 7, look = { 0.7, 0.1 } }), -8.6 + 4 * 2.87 + 0.3, 2.5, 0.38)
		local heart = Shape.slab(Shape.Outline.heart(0.9, 6), 0.1, { colour = RED })
		face:Add(heart:Turn(0, 0, 14):Minor(), -8.6 + 2.87, 2.7, 0.3)
		local pieces = dress(make, panel, 6, 0.17)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- Hangs from the origin; 3.4 tall.
	["toon/bell"] = function(make)
		local Shape = make.Shape
		local bell = Shape.lathe({
			{ 0, -0.4 },
			{ 0.7, -0.5 },
			{ 1, -1.3 },
			{ 1.15, -2.2 },
			{ 1.75, -2.9 },
			{ 1.7, -3.1 },
			{ 0, -2.9 },
		}, { sides = 10, smooth = 1, colour = 0xFFD23F })
		bell:Add(Shape.ball(0.95, 2):Paint(DARK), 0, -3.3, 0)
		bell:Add(Shape.tube({ { 0, 0.1, 0 }, { 0, -0.6, 0 } }, 0.2, { sides = 4, colour = DARK }))
		bell:Split(function(_, y)
			return 0.2 - math.abs(y + 2.2)
		end, RED)
		return dress(make, bell, 3, 0.13, { shine = true })
	end,

	-- Where Big Mama sleeps: 36 across, 6 high, its top flat enough for her.
	["toon/hill"] = function(make)
		local Shape = make.Shape
		local hill = Shape.lathe({
			{ 0, 6 },
			{ 9, 5.8 },
			{ 13.4, 4.6 },
			{ 16.4, 2 },
			{ 18, -0.3 },
		}, {
			sides = 18,
			colour = 0x7BDD55,
			wave = function(a)
				return 1 + 0.035 * math.sin(a * 5) + 0.02 * math.sin(a * 3 + 1)
			end,
		})
		hill:Split(function(x, y, z)
			local a = math.atan2(z, x)
			return y - 4.4 + 0.8 * math.sin(a * 7) + 0.3 * math.sin(a * 11 + 1)
		end, 0xA6F07A)
		for i = 0, 9 do
			local a = i / 10 * 2 * math.pi + 0.3 * math.sin(i * 2)
			local r = 15.2 + 0.8 * math.sin(i * 5)
			local y = 2.9
			local petal = Shape.slab(
				Shape.Outline.star(5, 0.95, 0.6),
				0.25,
				{ colour = ({ WHITE, PINK, 0xFFD23F })[i % 3 + 1] }
			)
			petal:Add(Ink.disc(Shape, 0.7, 0.7, if i % 3 == 2 then RED else 0xFFD23F, 6), 0, 0, 0.15)
			hill:Add(petal:Turn(-42, 90 - math.deg(a), 0):Minor(), math.cos(a) * r, y, math.sin(a) * r)
		end
		return dress(make, hill, 18, 0.3)
	end,

	-- The middle of the flower that catches a flyer: 7 across, it smiles at the sky, its chin towards +z.
	["toon/pad"] = function(make)
		local Shape = make.Shape
		local pad = Shape.lathe({
			{ 0, 0.9 },
			{ 2.6, 0.85 },
			{ 3.3, 0.55 },
			{ 3.5, 0 },
		}, { sides = 16, colour = 0xFFD23F })
		pad:Split(function(x, _, z)
			return math.sqrt(x * x + z * z) - 2.75
		end, 0xFFB52E)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.disc(Shape, 0.62, 1.05, Ink.INK, 10), side * 0.95, 0.55, 0)
			face:Add(Ink.disc(Shape, 0.24, 0.32, 0xFFFFFF, 6), side * 0.95 + 0.1, 0.8, 0.03)
			face:Add(Ink.disc(Shape, 0.8, 0.5, 0xFF9A5A, 8):Minor(), side * 1.75, -0.35, 0)
		end
		face:Add(Ink.mouth(Shape, 1.5, 0.95, { points = 6 }), 0, -0.2, 0)
		local pieces = dress(make, pad, 5, 0.16)
		pieces[1].shape:Add(face:Turn(-90, 0, 0), 0, 0.93, 0.1)
		return pieces
	end,

	-- One of its nine petals: held at the origin, reaches 4.4 to +z, lies flat.
	["toon/petal"] = function(make)
		local Shape = make.Shape
		local petal = Shape.slab({
			{ -0.7, 0 },
			{ 0.7, 0 },
			{ 1.65, 2 },
			{ 1.5, 3.7 },
			{ 0.6, 4.4 },
			{ 0, 4.1 },
			{ -0.6, 4.4 },
			{ -1.5, 3.7 },
			{ -1.65, 2 },
		}, 0.34, { colour = 0xFFFFFF })
		petal:Split(function(x, y)
			return 0.42 - math.abs(x) - math.max(0, y - 2.6) * 0.5
		end, 0xE3D0DC)
		return dress(make, petal:Turn(90, 0, 0):Move(0, 0.35, 0), 4, 0.14)
	end,

	-- The post of a wind sock, 9 high, with an arm to +x; the sock hangs from (1.6, 8.6, 0).
	["toon/sock_pole"] = function(make)
		local Shape = make.Shape
		local pole = Shape.tube(
			{ { 0, 0, 0 }, { 0.15, 4.5, 0 }, { 0, 9, 0 } },
			0.36,
			{ sides = 6, smooth = 1, colour = WOOD }
		)
		pole:Add(Shape.tube({ { 0, 8.6, 0 }, { 1.7, 8.75, 0 } }, 0.24, { sides = 5, colour = WOOD }))
		pole:Add(Shape.ball(1.3, 2):Paint(0xFFD23F), 0, 9.3, 0)
		pole:Add(Shape.ball(Vector3.new(2.4, 0.9, 2.4), 1):Paint(0x86EC58), 0, 0.1, 0)
		return dress(make, pole, 5, 0.14)
	end,

	-- A sock, as it comes from the foot of a giant: held at its opening, hangs 5.4 down. Whiter than it will be: tint it.
	["toon/sock"] = function(make)
		local Shape = make.Shape
		-- From afar it has to be a sock and not a sausage: a wide cuff, a ring, a heel and toes of their own colour. White
		-- takes the colour of the part, the rest is a darker tone of it. Every colour is a tube of its own, a little wider
		-- than the leg, as thick wool is: so the borders are clean at any distance.
		local WHITE, DARK = 0xFFFFFF, 0xD8B6C2
		local function knit(points: any, from: number, to: number, colour: number): any
			return Shape.tube(points, function(t)
				return from + (to - from) * t
			end, { sides = 7, smooth = 0, cap = "flat", colour = colour })
		end
		local sock = Shape.tube({
			{ 0, -0.6, 0 },
			{ 0, -2.8, 0 },
			{ 0, -4.2, 0.35 },
			{ 0, -4.95, 1.7 },
			{ 0, -5, 3.6 },
		}, 0.92, { sides = 7, smooth = 1, colour = WHITE })
		sock:Add(knit({ { 0, 0.15, 0 }, { 0, -1.05, 0 } }, 1.3, 1.24, WHITE))
		sock:Add(knit({ { 0, -1.75, 0 }, { 0, -2.75, 0 } }, 1.02, 1.02, DARK))
		sock:Add(Shape.ball(Vector3.new(2.12, 2.1, 2.3), 2):Paint(DARK), 0, -4.35, 0.2)
		sock:Add(Shape.ball(Vector3.new(2.02, 2.02, 2.3), 2):Paint(DARK), 0, -4.98, 3.75)
		return dress(make, sock, 4, 0.14, { shade = 0.12 })
	end,
}
