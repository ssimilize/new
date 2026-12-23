-- Hats and the ball of Lantern Nights: warm light, everybody a little sleepy. Four units = a head.
local Bits = require(script.Parent.Parent.Parent.Decor.Bits)

local GOLD, INK, WHITE = Bits.GOLD, Bits.INK, Bits.WHITE
local NIGHT, PLUM, PAPER, WARM, CREAM, CORAL = 0x2B3A8C, 0x7B55C7, 0xFF9A3C, 0xFFD66B, 0xFFF1CF, 0xFF6F61
local RED, DEEP, LILAC = 0xF0484F, 0x5D3FA3, 0x9A78DC
local on, V, SIDES, HAT = Bits.on, Vector3.new, { -1, 1 }, 0.25
local cos, sin = math.cos, math.sin
local Shape, Craft, Colour, light -- set by make: the same for all
local face -- what is drawn on the hat, without ink

local function disc(...)
	return Bits.disc(Shape, ...)
end
local function arc(...)
	return Bits.arc(Shape, ...)
end

-- "0 3, 0.5 3.4" -> { { 0, 3 }, { 0.5, 3.4 } }; mirrored in x with side = -1.
local function P(text, side)
	local out = {}
	if type(text) == "table" then
		return text
	end
	for point in string.gmatch(text, "[^,]+") do
		local at = {}
		for number in string.gmatch(point, "%S+") do
			table.insert(at, tonumber(number))
		end
		at[1] *= side or 1
		table.insert(out, at)
	end
	return out
end

local function pot(path, colour, sides)
	return Bits.open(Shape, P(path), colour, sides or 20, 1, { soft = 180 })
end
local function limb(path, radius, colour, side, sides, smooth, closed)
	return Shape.tube(P(path, side), radius, {
		sides = sides or 6,
		smooth = smooth or 2,
		closed = closed,
		cap = "round",
		colour = colour,
		soft = 180,
	})
end
local function ball(size, colour, detail)
	return Shape.ball(size, detail or 2):Soft(180):Paint(colour)
end
local function skin(balls, centre, detail, colour)
	return Shape.puff(balls, { detail = detail, blend = 0.12, centre = centre, colour = colour, soft = 180 })
end

-- Discs on discs: width, height, colour, x, y.
local function nest(list)
	local out = Shape.new()
	for i, d in list do
		out:Add(disc(d[1], d[2], d[3], if d[1] > 1.02 then 18 else 12), d[4] or 0, d[5] or 0, i * 0.025)
	end
	return out
end
-- Lays a drawing on a body; back: on its far side.
local function lay(body, thing, x, y, back, into)
	local turn = if back then 180 else 0
	into = into or face
	on(body, thing, x, y, into:Turn(0, turn, 0), 0.06)
	into:Turn(0, turn, 0)
end
-- Flat spots: "x y width height, ..."; how: 2 = also mirrored, 3 = on the far side.
local function spots(body, colour, text, how, into)
	for _, at in P(text) do
		for side = if how == 2 then -1 else 1, 1, 2 do
			lay(body, disc(at[3], at[4], colour, 12), at[1] * side, at[2], how == 3, into)
		end
	end
end

-- Two tones without ink: what sits on an inked body.
local function cel(shape, shade)
	shape:Paint(function(x, y, z, nx, ny, nz, colour)
		return if light(x, y, z, nx, ny, nz) > 0.07 then colour else Colour.dark(colour, shade or 0.2)
	end)
	return shape:Calm(0.7):Minor()
end
local function add(thing, x, y, z)
	face:Add(cel(thing), x, y, z)
end

-- Paper with a candle in it. Its PLUM trim does not shine.
local function paper(shape, y, high)
	local mix = Colour.mix
	return shape
		:Paint(function(_, py, _, _, _, nz, tone)
			local hot = 1.12 - ((py - y) / high) ^ 2 * 1.3 - (1 - math.abs(nz)) * 0.55
			return if tone == PLUM
				then tone
				elseif hot > 0.5 then mix(tone, 0xFFF6B0, math.min(1, hot * 2 - 1) * 0.75)
				else mix(mix(tone, 0xD8325A, 0.42), tone, math.max(0, hot * 2))
		end)
		:Calm(0.95)
end

-- A flat drawing from an outline around the middle.
local function flat(outline, colour)
	local out = Shape.new()
	local middle, count = out:Vertex(0, 0, 0), #outline
	for _, p in outline do
		out:Vertex(p[1], p[2], 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, colour, -1, 0)
	end
	return out:Calm(0.95):Minor()
end
local function heart(size, colour)
	return flat(Shape.Outline.heart(size, 18), colour)
end
local function star(size, colour, thick, round)
	local rings = if size > 3 then 2 else 1
	return Shape.slab(
		Shape.Outline.star(5, size / 2, size * 0.26, round),
		thick,
		{ puff = size * 0.14, rings = rings, colour = colour, soft = 180 }
	)
end

-- Paints by triangles: fn(middle x, y, z, first vertex) -> colour or nil.
local function tint(shape, fn)
	local f, x, y, z = shape.f, shape.x, shape.y, shape.z
	for t = 1, #f, 3 do
		local a, b, c = f[t], f[t + 1], f[t + 2]
		local tone = fn((x[a] + x[b] + x[c]) / 3, (y[a] + y[b] + y[c]) / 3, (z[a] + z[b] + z[c]) / 3, a)
		if tone then
			shape.c[t], shape.c[t + 1], shape.c[t + 2] = tone, tone, tone
		end
	end
	return shape
end

-- Ink and two tones, then the face. lit: paper, inked too. ghost: only its ink.
local function toon(shape, lit, ghost, size)
	local plain = shape:Clone()
	shape:Split(light, nil, function(_, _, _, _, _, _, colour)
		local r, _, b = Colour.split(colour)
		local amount = 0.34 * (1.2 - 0.55 * Colour.bright(colour))
		return Colour.dark(colour, amount, math.clamp((r - b) / 170, 0, 0.9))
	end)
	shape:Calm(0.8)
	if lit then
		shape:Add(lit)
	end
	plain:Add(lit or ghost or Shape.new())
	shape:Hull(0.13, INK, { of = Bits.trim(plain), uneven = 0.3, below = 0.45 })
	return { Craft.piece(shape:Add(face):Scale(size or HAT), "SmoothPlastic") }
end

-- Closed eyes, `size` between their outer edges; down = asleep, else squeezed shut.
local function shut(size, thick, down)
	local out = Shape.new()
	for _, side in SIDES do
		out:Add(arc(size * 0.4, size * (if down then -0.17 else 0.17), thick), side * size * 0.3, 0, 0)
	end
	return out
end

local Kit = {
	-- Its light switch is a star on a chain.
	["lantern/hat_lamp"] = function()
		local line =
			"2.42 -1, 2.72 -0.8, 2.6 -0.52, 2.3 -0.35, 2.06 0.7, 1.8 1.9, 1.58 2.75, 1.72 2.95, 1.4 3.2"
		local shade = pot(line, PAPER, 24)
		tint(shade, function(_, y)
			return (y < -0.4 or y > 2.75) and PLUM
		end)
		local brass = pot("1.5 3.1, 0.9 3.42, 0.36 3.6, 0.32 3.95, 0 4.1", GOLD, 12)
		brass:Add(limb("0 3.7 0, 0.7 4.55 0.1, 1.9 4.65 0.4, 2.7 3.9 0.6", 0.16, GOLD, 1, 5))
		for i = 0, 5 do
			add(ball(0.32, GOLD, 1), 2.7 + 0.04 * sin(i * 2), 3.6 - i * 0.33, 0.62)
		end
		add(star(1.5, WARM, 0.4, 0.8):Turn(0, 20, -8), 2.75, 1.35, 0.66)
		-- A fringe of small paper points.
		local fringe = pot("2.5 -1.2, 2.78 -0.72", WARM, 40)
		for i = 1, 40, 2 do
			fringe.y[i], fringe.y[i + 40] = -0.72, -0.8
		end
		face:Add(fringe:Calm(0.95):Minor())
		lay(shade, shut(2.5, 0.22), 0, 1.45)
		local yawn = nest({ { 1.35, 1.7, INK }, { 1.12, 1.46, 0x8E1F3C }, { 0.8, 0.7, 0xFF8FA4, 0, -0.34 } })
		lay(shade, yawn, 0, 0.3)
		spots(shade, 0xFF6A50, "1.25 0.6 0.66 0.42", 2)
		spots(shade, 0xBFE8FF, "1.42 1.3 0.26 0.4")
		for i, at in P("-1.05 2.3 0.5, 0.75 2.45 0.4, 0.9 1.7 0.7, -0.6 0.9 0.9, 0.7 0.3 0.6") do
			local shine = flat(Shape.Outline.star(5, at[3] / 2, at[3] / 4), 0xFFF9C4)
			lay(shade, shine:Turn(0, 0, i * 25), at[1], at[2], i > 2)
		end
		return toon(brass, paper(shade, 0.7, 2.6))
	end,

	-- Landed head first. It still sees itself.
	["lantern/hat_star"] = function()
		local body = star(6, WARM, 0.7, 0.9)
		body:Turn(0, 0, 174):Move(0, 2, 0)
		local eyes = Shape.new()
		for _, side in SIDES do
			local eye = nest({ { 1.28, 1.36, INK }, { 1.08, 1.16, WHITE } })
			local swirl = {}
			for i = 0, 13 do
				local a, far = i * 0.85 * side, 0.036 * i
				swirl[i + 1] = { cos(a) * far, sin(a) * far, 0.07 }
			end
			eye:Add(Shape.tube(swirl, 0.075, { sides = 3, smooth = 0, colour = PLUM, soft = 180 }):Calm(0.95))
			eyes:Add(eye:Minor(), side * 0.72, 0, 0)
			-- Legs in the air, in boots.
			local leg = "0.42 0.45 0, 0.6 0.85 0, 0.75 1.25 0, 1.45 1.2 0.1"
			local boot = limb(leg, { 0.42, 0.44, 0.48, 0.42 }, CORAL, side, 8, 1)
			tint(boot, function(_, _, _, n)
				return n <= 8 and CREAM
			end)
			body:Add(boot, side * 1.12, 3.45, 0)
		end
		spots(body, 0xFF9E6A, "1.45 1.85 0.7 0.42", 2)
		lay(body, eyes:Turn(0, 0, -6), 0.02, 1.5)
		lay(body, Bits.mouth(Shape, 1.15, 0.8):Turn(0, 0, 174), 0.1, 2.5)
		local strip = Shape.box(V(1.35, 0.5, 0.1), { round = 0.04, colour = 0xFFE3C2 })
		strip:Add(Shape.box(V(0.44, 0.44, 0.14), { colour = 0xF0AC7C }))
		on(body, cel(strip):Turn(0, 0, 58), -1.95, 1.62, face, 0.05, true)
		-- The dust it threw up.
		local dust = {}
		Bits.around(7, function(a, i)
			dust[i] = { cos(a) * 1.3, 0.12 * sin(i * 2.2), sin(a) * 1.3, 0.72 + 0.14 * sin(i * 1.9) }
		end, 0.35)
		body:Add(skin(dust, { 0, 0, 0 }, 4, 0xE4DCF5):Scale(1, 0.72, 1), 0, -0.15, 0)
		return toon(body)
	end,

	-- Three press their noses flat. The fourth is at a good place in its book.
	["lantern/hat_jar"] = function()
		local wall = "1.35 -0.75, 1.85 -0.55, 1.98 -0.1, 1.98 2.4, 1.8 2.85, 1.45 3.1"
		local lid = pot("1.5 2.95, 1.78 2.98, 1.8 3.5, 1.55 3.72, 0 4", GOLD, 18)
		-- The night in the jar: a wall that is only seen from inside.
		local night = pot(wall, NIGHT, 18):Flip()
		night:Paint(function(_, y)
			return Colour.mix(0x8C5BC0, 0x1C2468, math.clamp((y + 0.4) / 2.6, 0, 1))
		end)
		night:Calm(0.95)
		night.o = table.create(#night.o, -1)
		face:Add(night):Add(pot("1.95 -0.45, 1.3 0.1, 0 0.35", 0x9A68CC, 16):Calm(0.9):Minor())
		for i, at in P("-0.9 2.15 -26 0, 0.93 1.95 24 0, -0.82 0.72 -22 0, 0.82 0.55 20 -0.2") do
			local bug = pot("0 -0.56, 0.6 -0.42, 0.79 -0.05, 0.62 0.36, 0 0.56", 0xFFE04D, 14)
			tint(bug, function(_, y)
				return y < -0.1 and 0xFFB03A
			end):Turn(90, 0, 0)
			for _, side in SIDES do
				local wing = ball(V(0.42, 0.85, 0.12), 0xDDF3FF, 1):Turn(0, 0, side * -32)
				bug:Add(wing, side * 0.55, 0.78, -0.15)
				if i == 4 then
					local page = Shape.box(V(0.62, 0.74, 0.1), { colour = CORAL })
					page:Add(Shape.box(V(0.56, 0.62, 0.1), { colour = WHITE }), 0, 0.1, -0.08)
					bug:Add(page:Turn(28, side * 26, 0), side * 0.29, -0.5, 0.72)
				end
			end
			cel(bug, 0.12)
			local more = { bead = true, cheeks = false, look = { -at[1], at[4] * 5 } }
			more.mood = ({ "smile", "wow", "tongue", "cat" })[i]
			bug:Add(Bits.face(Shape, 1.12, more), 0, 0.02 - at[4], 0.58)
			face:Add(bug:Turn(0, at[3], i % 2 * 14 - 7), at[1], at[2], 0.88)
		end
		for i, at in P("-0.75 0.6, 0.1 1.25, 0.85 0.5, 1.1 -0.4") do
			local y = lid:Top(at[1], at[2])
			face:Add(disc(0.34, 0.34, INK, 10):Turn(-82, 0, 0), at[1], y + 0.05, at[2])
			if i == 2 then
				local feeler = limb("0 -0.2 0, 0 0.5 0, 0.3 0.75 0", 0.06, 0xFFE04D, 1, 4)
				add(feeler, at[1], y, at[2])
			end
		end
		local glass = pot(wall, 0xCFEFFF, 18)
		spots(glass, WHITE, "-1.62 1.3 0.2 2, -1.4 2.6 0.2 0.3")
		local pieces = toon(lid, nil, glass)
		glass = Craft.piece(glass:Scale(HAT), "SmoothPlastic", { transparency = 0.84, tile = false })
		table.insert(pieces, glass)
		return pieces
	end,

	-- Asleep, as anybody can see. Its mug knows better.
	["lantern/hat_owl"] = function()
		local owl = skin(P("0 1 0 1.98, 0 2.75 0 1.64"), { 0, 1.8, 0 }, 4, PLUM)
		for i, at in P("0 0.45 1.25, 0.74 2.75 0.92") do
			owl:Split(function(x, y, z)
				local far = (math.abs(x) - at[1]) ^ 2 + (y - at[2]) ^ 2
				return if z < 0 then -1 else at[3] - math.sqrt(far)
			end, if i == 1 then CREAM else 0xDCC8FF)
		end
		for _, side in SIDES do
			owl:Add(limb("0.75 3.8 0.1, 1.15 4.35 0, 1.6 4.85 0", { 0.6, 0.42, 0.05 }, PLUM, side, 6, 1))
			local wing = "1.75 1.85 0.1, 1.95 1.35 0.6, 1.75 0.85 1.35, 0.85 0.75 2.1"
			owl:Add(limb(wing, { 0.45, 0.52, 0.48, 0.34 }, DEEP, side, 6, 1))
			add(ball(V(0.85, 0.42, 0.95), PAPER, 1), side * 0.62, -0.72, 1.5)
		end
		lay(owl, arc(1.15, -0.46, 0.2), -0.74, 2.9)
		local peep = nest({ { 1.24, 0.6, INK }, { 1.04, 0.42, WHITE }, { 0.46, 0.41, 0xE8862A, -0.08 } })
		peep:Add(nest({ { 0.22, 0.37, INK }, { 0.13, 0.13, WHITE, -0.1, 0.09 } }), -0.08, 0, 0.08)
		lay(owl, peep, 0.74, 2.7)
		add(ball(V(0.62, 0.78, 0.7), GOLD), 0, 2.25, 1.66)
		-- Behind: feathers, and a tail that hangs over the edge.
		local down =
			"0 1 0.34 0.26, 0.4 1.55 0.34 0.26, 0.8 2.1 0.3 0.24, 0 2.1 0.3 0.24, -0.4 1.55 0.34 0.26"
		spots(owl, LILAC, down, 3)
		for i = -1, 1 do
			local tail = limb("0 0.5 0.1, 0 -0.35 -0.45", { 0.34, 0.3 }, LILAC, 1, 5, 1)
			add(tail:Turn(0, 0, i * 12), i * 0.52, -0.1, -1.6)
		end
		local mug = pot("0.62 0, 0.7 0.25, 0.68 1.2, 0.56 1.2, 0 1", CORAL, 14)
		mug:Add(limb("0.6 0.95 0, 1.15 0.85 0, 1.12 0.3 0, 0.6 0.25 0", 0.13, CORAL, 1, 5))
		owl:Add(mug, 0, 0.35, 2.1)
		add(ball(V(0.5, 0.4, 0.5), WHITE, 1), -0.15, 1.5, 2.15)
		add(ball(V(0.46, 0.4, 0.46), 0xFFC4D6, 1), 0.24, 1.48, 2)
		lay(owl, heart(0.74, CREAM), 0, 0.93)
		return toon(owl)
	end,

	-- Dreams of being full.
	["lantern/hat_moon"] = function()
		local points = {}
		for i = 0, 11 do
			local a = math.rad(110 + i / 11 * 230)
			points[i + 1] = { 0.45 + cos(a) * 1.75, 2.1 + sin(a) * 1.75, 0 }
		end
		local moon = limb(points, function(t)
			return 0.12 + 1.15 * sin(math.pi * (0.1 + 0.9 * t)) ^ 0.75
		end, WARM, 1, 13, 1)
		local tail = "-1.15 2.75 0, -0.55 3.75 0, 0.5 4.35 0.1, 1.7 4.2 0.35, 2.4 3.4 0.6, 2.5 2.6 0.75"
		local cap = limb(tail, { 1.12, 1, 0.78, 0.52, 0.34, 0.2 }, NIGHT, 1, 10)
		tint(cap, function(_, _, _, n)
			return (n - 1) // 10 % 3 == 2 and CORAL
		end)
		moon:Add(cap)
		local band = limb(Bits.ring(12, 1.12, true), 0.32, CREAM, 1, 4, 0, true)
		moon:Add(band:Turn(0, 0, -30), -1.2, 2.72, 0)
		add(star(1.35, WARM, 0.35, 0.8):Turn(0, 0, 14), 2.52, 2.05, 0.8)
		spots(moon, 0xE8B548, "-1.85 1.75 0.36 0.3, 1.2 0.95 0.4 0.34, 0.75 0.35 0.26 0.22")
		local dream = shut(1.6, 0.17, true)
		spots(moon, 0xFF9068, "-1.55 0.62 0.52 0.34, -0.05 1 0.5 0.34")
		dream:Add(disc(0.4, 0.5, INK, 14), 0.02, -0.66, 0)
		dream:Add(disc(0.17, 0.62, 0xBDEBFF, 10):Turn(0, 0, 12), 0.2, -0.98, 0.04)
		lay(moon, dream:Turn(0, 0, 14), -0.85, 1.2)
		add(star(0.66, 0x9FE3FF, 0.2), -0.3, 0, 1.3)
		return toon(moon)
	end,

	-- It has loved every lamp so far, but this one is the one.
	["lantern/hat_moth"] = function()
		local fur = P("0 3.2 0.3 1.22, 0 1.7 -0.5 1.25")
		Bits.around(8, function(a)
			table.insert(fur, { cos(a) * 1.05, 2.25, 0.05 + sin(a) * 0.95, 0.5 })
		end, 0.4)
		local moth = skin(fur, { 0, 2.4, 0 }, 4, CREAM)
		local wing = "0.3 1.7, 0.9 3.3, 2 4.4, 2.75 4.1, 2.65 3, 2.1 2.25, 2.4 1.5, 2.1 0.6, 1.2 0.5"
		for _, side in SIDES do
			local line = Shape.Outline.smooth(P(wing, side), 2)
			local w = Shape.slab(line, 0.22, { colour = PLUM })
			for _, back in SIDES do
				for _, at in P("2.05 3.5 1 1.15, 1.75 1.3 0.72 0.8") do
					local spot = nest({ { at[3], at[4], WARM }, { at[3] * 0.55, at[4] * 0.55, CORAL } })
					w:Add(spot:Turn(0, 90 - 90 * back, 0), at[1] * side, at[2], 0.15 * back)
				end
			end
			moth:Add(w:Turn(0, -side * 16, 0), 0, 0, -0.75)
			local feeler = "0.4 4.1 0.3, 0.75 4.85 0.4, 1.5 5.1 0.6"
			moth:Add(limb(feeler, { 0.12, 0.24, 0.1 }, PAPER, side, 6, 1))
			for i = 0, 2 do
				local leg = "0.9 0.1 0, 1.6 -0.05 0.9, 1.3 -0.22 1.7, 0.86 -0.2 2.1"
				add(limb(leg, 0.15, DEEP, side, 4, 0), 0, 2 - i * 0.66, 0)
			end
			local love = heart(1.12, INK):Add(heart(0.9, 0xFF4668), 0, 0, 0.04)
			love:Add(disc(0.2, 0.2, WHITE, 8), -0.18, 0.18, 0.08)
			lay(moth, love, side * 0.56, 3.42)
		end
		spots(moth, 0xFF9FA8, "0.98 2.98 0.46 0.3", 2)
		lay(moth, arc(0.5, -0.24, 0.14), 0, 3)
		local line = "0.8 -0.55, 0.98 -0.45, 0.98 -0.25, 1.22 0.05, 1.36 0.75, 1.22 1.5, 0.92 1.8, 0.92 2"
		local lamp = pot(line, PAPER, 16)
		tint(lamp, function(_, y)
			return (y < -0.2 or y > 1.78) and PLUM
		end)
		lamp:Move(0, 0, 0.8)
		local shy = { iris = 0xC2601A, mood = "wow", look = { 0, 1 }, cheeks = 0xFF6A60, lid = false }
		lay(lamp, Bits.face(Shape, 1.2, shy), 0, 0.85)
		return toon(moth, paper(lamp, 0.8, 1.6))
	end,

	-- The calm face has not looked at itself yet. The bite has.
	["lantern/hat_cake"] = function()
		local bx, by, br = 1.45, 1.4, 1.2
		local function bitten(x, y, more)
			return (x - bx) ^ 2 + (y - by) ^ 2 < (br + more) ^ 2
		end
		local outline = {}
		for i = 0, 53 do
			local a = i / 54 * 2 * math.pi
			local r, c, s = 2.25 + 0.08 * cos(9 * a), cos(a), sin(a)
			if bitten(c * r, s * r, 0) then
				-- On the line to the middle, back to where the teeth went in.
				local along = c * bx + s * by
				local deep = math.sqrt(br * br - bx * bx - by * by + along * along)
				r = along - deep + 0.08 * cos((a - 0.77) * 12)
			end
			outline[i + 1] = { c * r, s * r }
		end
		local more = { puff = 0.28, rings = 2, centre = { 0, 0 }, colour = 0xF0A545 }
		local cake = Shape.slab(outline, 1.3, more)
		-- It runs deeper in front than behind, so that one can look into it.
		cake:Warp(function(x, y, z)
			local deep = (1.72 + 0.12 * cos(math.atan2(y, x) * 14)) / math.sqrt(x * x + y * y)
			local grow = if z < 0 and bitten(x, y, 0.3) then math.max(1, deep) else 1
			return x * grow, y * grow, z
		end)
		tint(cake, function(x, y, z)
			return bitten(x, y, 0.3) and math.abs(z) < 0.5 and 0xFFE9A8
		end)
		local rope = {}
		for i = 0, 20 do
			local a = math.rad(82 + 286 * i / 20)
			rope[i + 1] = { cos(a) * 1.86, sin(a) * 1.86, 0.86 }
		end
		add(limb(rope, 0.1, 0xD07C30, 1, 4, 0))
		face:Add(face:Clone():Turn(0, 180, 0):Mirror("x"))
		local calm = shut(2.3, 0.22, true)
		calm:Add(arc(0.85, -0.34, 0.18), 0, -0.55, 0)
		face:Add(calm, -0.3, -0.32, 0.96)
		spots(cake, 0xFF8052, "-1.35 -0.8 0.62 0.4, 0.75 -0.8 0.62 0.4")
		local look = disc(0.34, 0.42, INK, 14):Move(0, -0.3, 0)
		for _, side in SIDES do
			look:Add(Bits.eye(Shape, 0.6, { bead = true }), side * 0.38, 0.2, 0)
		end
		face:Add(look:Turn(-27, 32, -16), 1.02, 0.98, 0.3)
		for _, part in { cake, face } do
			part:Turn(-6, -16, 0):Move(0, 1.9, 0)
		end
		return toon(cake)
	end,

	-- Paper from the horns to the chin; its tongue is the ribbon of a present.
	["lantern/hat_dragon"] = function()
		local balls =
			"0 1.35 0 1.95, 0 0.9 1.35 1.15, 0.5 1.15 2 0.62, -0.5 1.15 2 0.62, 0.85 2.35 0.75 0.85, -0.85 2.35 0.75 0.85"
		local head = skin(P(balls), { 0, 1, 0.5 }, 4, CORAL):Flat(-0.55)
		-- The mane: one strip of paper, folded to and fro.
		local count = 22
		local mane = Shape.sheet(1, 1, {
			cells = { count, 1 },
			thick = 0.12,
			at = function(u, v)
				local fold = math.floor(u * count + 0.5) % 2
				local a, r = math.rad(-24 + 228 * u), 1.5 + v * (1.35 + 0.25 * fold)
				return cos(a) * r, 1.45 + sin(a) * r, -0.35 + (fold - 0.5) * 0.55 * (0.3 + v) - v * 0.3
			end,
		})
		tint(mane:Outward():Soft(20), function(x, y)
			local a = (math.deg(math.atan2(y - 1.45, x)) + 114) % 360 - 90
			return if a / 228 * count // 2 % 2 == 0 then PAPER else WARM
		end)
		head:Add(mane)
		for _, side in SIDES do
			local horn = "0.7 2.9 0, 1 3.7 -0.1, 0.85 4.3 -0.1, 1.35 4.95 0"
			head:Add(limb(horn, { 0.36, 0.3, 0.22, 0.08 }, CREAM, side, 6, 1))
			head:Add(limb("0.95 3.8 -0.1, 1.5 3.95 0, 1.8 4.3 0", { 0.2, 0.16, 0.07 }, CREAM, side, 4, 1))
			local eye = Bits.eye(Shape, 1.15, { iris = PLUM, look = { -side * 0.3, -0.1 }, lash = side })
			on(head, eye, side * 0.86, 2.38, face, 0.1, true)
			local beard = "0.95 0.95 2.1, 1.7 1.2 2.4, 2.3 0.9 2.3, 2.45 0.4 2.1, 2.1 0.25 2.1"
			add(limb(beard, 0.11, GOLD, side, 4, 1))
			add(limb("0.62 0.4 2.1, 0.62 -0.3 2.2", { 0.22, 0.05 }, WHITE, side))
			local brow = "0.35 3.35 1.35, 1 3.6 1.2, 1.7 3.3 0.75"
			add(limb(brow, { 0.1, 0.26, 0.08 }, GOLD, side, 6, 1))
		end
		spots(head, 0x8E1F3C, "0.42 1.35 0.26 0.32", 2)
		spots(head, 0xFFA08A, "1.2 1.05 0.62 0.42", 2)
		spots(head, PAPER, "0 0.6 0.9 0.4, 0 1.25 0.75 0.34, 0 1.8 0.6 0.28, 0 2.3 0.42 0.2", 3)
		local ribbon = Shape.sheet(1, 1, {
			cells = { 2, 8 },
			thick = 0.09,
			at = function(u, v)
				local notch = if v > 0.99 and u == 0.5 then 0.3 else 0
				local out = 2.2 + 0.75 * sin(v * 2) + 0.1 * sin(v * 9)
				return (u - 0.5) * 0.74, 0.55 - 1.55 * v ^ 1.6 + notch, out
			end,
		})
		add(ribbon:Outward():Paint(0xFF4668))
		return toon(head)
	end,

	-- "Get down." "Get down!" "What a view."
	["lantern/hat_tower"] = function()
		local lit = Shape.new()
		for i, at in P("-0.05 -0.75 1.98 1.95 3, 0.16 1.35 1.52 1.65 -7, -0.1 3.1 1.12 1.4 5") do
			local w, h = at[3], at[4]
			local list = { { w * 0.66, 0 }, { w * 0.6, 0.18 } }
			for k = 0, 5 do
				local a = k / 5 * math.pi
				table.insert(list, { w * (0.56 + 0.44 * sin(a) ^ 0.75), 0.2 + (h - 0.2) * (1 - cos(a)) / 2 })
			end
			table.insert(list, { w * 0.6, h + 0.2 })
			table.insert(list, { 0, h + 0.22 })
			local base = ({ CORAL, PAPER, WARM })[i]
			local lamp, small = pot(list, base, 16), Shape.new()
			local mood = { mood = "grump", look = { 0, 1 }, iris = 0x8E1F3C, lid = false }
			if i == 3 then
				mood = { mood = "laugh", cheeks = 0xFF9068 }
			end
			lay(lamp, Bits.face(Shape, w * 0.93, mood), 0, h * 0.5, false, small)
			tint(lamp, function(_, y, _, n)
				local rib = (n - 1) // 16 % 2 == 0
				return if y < 0.2 or y > h then PLUM else rib and Colour.dark(base, 0.1, 1)
			end)
			lit:Add(paper(lamp, h * 0.5, h * 0.75):Turn(0, 0, at[5]), at[1], at[2], 0)
			face:Add(small:Turn(0, 0, at[5]), at[1], at[2], 0)
		end
		local top = limb(Bits.ring(12, 0.36), 0.12, GOLD, 1, 5, 0, true):Move(-0.2, 5, 0)
		return toon(top, lit)
	end,

	-- A good moon. Sit. Stay up there.
	["lantern/toy_ball"] = function()
		local line =
			"0 -1.87, 0.6 -1.77, 1.16 -1.47, 1.6 -0.97, 1.83 -0.36, 1.83 0.36, 1.6 0.97, 1.16 1.47, 0.6 1.77, 0 1.87"
		local moon = pot(line, 0xFFE28A, 24)
		moon:Turn(90, 0, 0)
		add(limb(Bits.ring(20, 1.78, true), 0.19, RED, 1, 6, 0, true):Turn(8, 0, 6), 0, -0.6, 0)
		local leash =
			"1.6 -0.5 -0.85, 1.2 0.2 -1.5, 0.3 0.9 -1.68, -0.6 0.85 -1.65, -0.8 0 -1.75, 0.2 0.7 -1.8"
		add(limb(leash, 0.14, RED, 1, 5))
		local mood = { mood = "tongue", look = { 0, 0.8 }, iris = 0x5B6FE0, cheeks = 0xFFA070 }
		lay(moon, Bits.face(Shape, 2.2, mood), 0, 0.5)
		spots(moon, 0xEFC45C, "-1.15 1.25 0.5 0.44, -0.75 1.5 0.26 0.22, 1.3 1.05 0.34 0.3")
		spots(moon, 0xEFC45C, "-0.9 0.4 0.55 0.5, 1.2 0.8 0.4 0.36, 0.3 -1.3 0.5 0.4", 3)
		local tag = nest({ { 0.72, 0.72, INK }, { 0.58, 0.58, GOLD } })
		tag:Add(flat(Shape.Outline.star(5, 0.21, 0.1), WHITE), 0, 0, 0.08)
		on(moon, tag, 0.06, -1.08, face, 0.24, true)
		-- Its farthest point lies one stud from the middle.
		return toon(moon, nil, nil, 0.454277)
	end,
}

for name, fn: any in Kit do
	local function make(m)
		Shape, Craft, Colour = m.Shape, m.Craft, m.Shape.Colour
		local L = Shape.LIGHT
		function light(_, _, _, nx, ny, nz)
			return nx * L[1] + ny * L[2] + nz * L[3] - 0.03
		end
		face = Shape.new()
		return fn()
	end
	local big = string.find("owl moth dragon tower", string.sub(name, 13))
	Kit[name] = if big then { landmark = true, make = make } else make :: any
end
return Kit
