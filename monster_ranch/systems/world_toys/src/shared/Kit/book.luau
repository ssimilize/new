--[[
	The picture book, and what stands up in it. A half of the book lies flat like an open book on a table: its spine along z at x = 0,
	100 wide to its own side, 130 long, the page looks up (+y). Everything that pops up is cut out of card: it stands on y = 0, front
	+z, white where it was cut, and is painted on both sides.
]]
local Wood = require(script.Parent.Parent.Wood)

local PAGE, EDGE = 0xFFF6E0, 0xFFFFFF

-- A cut-out: a white card and, on its front and back, a smaller picture.
local function card(Shape: any, outline: { any }, thick: number?): any
	return Shape.slab(outline, thick or 1.2, { colour = EDGE }):Calm(0.8)
end
local function both(out: any, picture: any, thick: number?)
	local z = (thick or 1.2) / 2 + 0.12
	out:Add(picture:Clone():Move(0, 0, z))
	-- Seen from behind it is the same picture: mirrored, not turned.
	out:Add(picture:Mirror("z"):Move(0, 0, -z))
end
local function half(side: number)
	return function(make)
		local Shape = make.Shape
		local cover = Shape.box(Vector3.new(104, 3, 138), { round = 1.2, colour = Wood.RED })
			:Move(side * 52, -7.4, 0)
		-- The pages swell towards the spine.
		local pages = Shape.new()
		local cells = 8
		local before
		for i = 0, cells do
			local t = i / cells
			local x = side * (0.5 + 97 * t)
			local y = 3.4 * math.sin(math.min(1, t * 1.5) * math.pi) * (1 - t * 0.6) - 3.2 * (1 - t) ^ 6
			local row = {
				pages:Vertex(x, y, -65),
				pages:Vertex(x, y, 65),
				pages:Vertex(x, -6, 65),
				pages:Vertex(x, -6, -65),
			}
			if before then
				for k = 1, 4 do
					local n = k % 4 + 1
					local colour = Shape.Colour.of(if k == 1 then PAGE else 0xE9D3A6)
					if side > 0 then
						pages:Quad(before[k], before[n], row[n], row[k], colour, 0.7, 0)
					else
						pages:Quad(before[k], row[k], row[n], before[n], colour, 0.7, 0)
					end
				end
			else
				before = row
			end
			before = row
		end
		-- The open end.
		local last = before :: any
		if side > 0 then
			pages:Quad(last[1], last[2], last[3], last[4], 0xE9D3A6, 0.7, 0)
		else
			pages:Quad(last[4], last[3], last[2], last[1], 0xE9D3A6, 0.7, 0)
		end
		Wood.lit(cover, { deep = 0.5 })
		Wood.lit(pages, { deep = 0.35 })
		local more = Shape.new()
		local function on(thing: any, x: number, z: number, turn: number?)
			more:Add(thing:Turn(-90, 0, 0):Turn(0, turn or 0, 0):Move(side * x, 3.6, z))
		end
		if side < 0 then
			-- A story in lines nobody can read yet, and a star in a corner.
			for i = 0, 5 do
				on(
					Wood.flat(Shape, Shape.Outline.rect(if i == 5 then 30 else 62, 3, 1.4, 1), 0xB9A98C),
					if i == 5 then 66 else 50,
					-34 + i * 11
				)
			end
			on(Wood.flat(Shape, Shape.Outline.star(5, 8, 4, 1), Wood.YELLOW), 82, 48, 12)
			on(Wood.flat(Shape, Shape.Outline.heart(9, 14), Wood.PINK), 18, -50, -10)
		else
			-- The sea goes on on the page itself.
			on(
				Wood.flat(
					Shape,
					Wood.round({ { -44, -56 }, { 44, -56 }, { 44, 56 }, { -44, 56 } }, 14, 4),
					0x46B8DC
				),
				48,
				0
			)
			for i = 0, 3 do
				local z = -36 + i * 24
				local line = {}
				for k = 0, 8 do
					line[k + 1] = { -30 + k * 7.5, math.sin(k * math.pi / 2) * 2.2 }
				end
				more:Add(Wood.line(Shape, line, 2, 0xBDEBF4):Turn(-90, 0, 0):Move(side * 48, 3.9, z))
			end
		end
		-- A ribbon to find the page again.
		if side > 0 then
			more:Add(Shape.tube({ { 3, 2.4, 40 }, { 4, 3, 66 }, { 6, -6, 76 }, { 5, -22, 78 } }, 2.2, {
				sides = 4,
				smooth = 2,
				flat = 0.2,
				colour = Wood.TEAL,
			}):Calm(0.7))
		end
		return Wood.with(make, cover:Add(pages), more)
	end
end

-- Waves in a row, 120 wide, 20 high: a strip that repeats.
local function waves(colour: number, crest: number)
	return function(make)
		local Shape = make.Shape
		local top = {}
		for i = 0, 30 do
			local t = i / 30
			-- Each wave leans over like a hook.
			local u = t * 5 % 1
			top[i + 1] =
				{ -58 + 116 * t, 12 + 5.5 * math.sin(u * math.pi) ^ 1.4 + 2.5 * math.sin(u * math.pi * 2) }
		end
		local function strip(low: number, down: number): { any }
			local list = { { -58, low }, { 58, low } }
			for i = #top, 1, -1 do
				table.insert(list, { top[i][1], top[i][2] - down })
			end
			return list
		end
		local out = card(Shape, strip(-6, -1.6), 1.2)
		both(out, Wood.fill(Shape, strip(-6, 0.4), colour))
		-- Foam.
		for i = 0, 4 do
			local x = -46.4 + i * 23.2
			both(out, Wood.disc(Shape, 3.4, 3.4, crest, 12):Move(x + 5, 9, 0.1))
			both(out, Wood.disc(Shape, 2.2, 2.2, crest, 10):Move(x + 0.6, 6, 0.1))
		end
		return Wood.with(make, out)
	end
end

-- A whale in the middle of a jump, bent like a bridge: 120 long, her belly at y = 0 leaves room for a flyer below. Head at +x.
local function whale(make)
	local Shape = make.Shape
	local upper, lower = {}, {}
	for i = 0, 12 do
		local t = i / 12
		local a = math.rad(168 - 152 * t)
		-- Thin at the tail, a big round head.
		local fat = 3
			+ 15
				* math.sin(math.min(1, t * 1.12) * math.pi * 0.5) ^ 1.3
				* (if t > 0.8 then math.cos((t - 0.8) / 0.2 * math.pi * 0.34) else 1)
		local x, y = math.cos(a) * 50, math.sin(a) * 46 - 28
		local nx, ny = math.cos(a), math.sin(a)
		table.insert(upper, { x + nx * fat, y + ny * fat })
		table.insert(lower, 1, { x - nx * fat * 0.8, y - ny * fat * 0.8 })
	end
	local outline = {}
	for _, p in upper do
		table.insert(outline, p)
	end
	for _, p in lower do
		table.insert(outline, p)
	end
	local round = Wood.round(outline, 1.2, 1)
	local out = card(Shape, Wood.offset(round, 1.8), 1.6)
	both(out, Wood.fill(Shape, round, 0x3A8EE0), 1.6)
	-- Belly.
	local belly = {}
	for i = 3, 12 do
		local p, q = upper[i + 1], lower[13 - i]
		table.insert(belly, { q[1] + (p[1] - q[1]) * 0.34, q[2] + (p[2] - q[2]) * 0.34 })
	end
	for i = 12, 3, -1 do
		local p, q = upper[i + 1], lower[13 - i]
		table.insert(belly, { q[1] + (p[1] - q[1]) * 0.04, q[2] + (p[2] - q[2]) * 0.04 })
	end
	both(out, Wood.fill(Shape, belly, 0xEAF7FF):Move(0, 0, 0.12), 1.6)
	-- The fluke.
	local fluke = Wood.round(
		{ { 0, -3 }, { 3, 3 }, { 15, 12 }, { 4, 13 }, { 0, 8 }, { -4, 13 }, { -15, 12 }, { -3, 3 } },
		3,
		2
	)
	local at = upper[1]
	local tail = card(Shape, Wood.offset(fluke, 1.5), 1.6)
	both(tail, Wood.fill(Shape, fluke, 0x3A8EE0), 1.6)
	out:Add(tail:Turn(0, 0, 14):Move(at[1] - 1, at[2] - 1, 0.3))
	-- Eye, cheek, smile, and the fountain.
	local eye = Wood.disc(Shape, 7, 8.4, Wood.INK, 20)
	eye:Add(Wood.disc(Shape, 2.8, 3.2, 0xFFFFFF, 12), 1, 1.8, 0.1)
	both(out, eye:Move(39, 1.5, 0.24), 1.6)
	both(out, Wood.disc(Shape, 7, 4, 0xFF9AAE, 14):Move(31, -5, 0.24), 1.6)
	both(
		out,
		Wood.line(Shape, { { 38, -9 }, { 43, -11.5 }, { 50, -8.5 } }, 1.4, Wood.INK):Move(0, 0, 0.3),
		1.6
	)
	local drops = Wood.round({
		{ -2, 0 },
		{ 2, 0 },
		{ 3, 12 },
		{ 13, 17 },
		{ 10, 22 },
		{ 0, 17 },
		{ -10, 22 },
		{ -13, 17 },
		{ -3, 12 },
	}, 4, 2)
	local water = card(Shape, Wood.offset(drops, 1.4), 1.2)
	both(water, Wood.fill(Shape, drops, 0xA8E8F8))
	out:Add(water:Turn(0, 0, -22):Move(25, 31, 0))
	return Wood.with(make, out)
end

-- A little ship with a mouse for a captain: 44 wide, 50 high.
local function ship(make)
	local Shape = make.Shape
	local hull = Wood.round({ { -20, 14 }, { -14, 0 }, { 13, 0 }, { 22, 15 }, { 8, 12 }, { -8, 12 } }, 4, 2)
	local out = card(Shape, Wood.offset(hull, 1.4))
	both(out, Wood.fill(Shape, hull, Wood.RED))
	both(
		out,
		Wood.fill(Shape, { { -15.6, 5 }, { 15.6, 5 }, { 17, 8 }, { -16.8, 8 } }, Wood.YELLOW):Move(0, 0, 0.12)
	)
	out:Add(card(Shape, { { -1.2, 10 }, { 1.2, 10 }, { 1, 50 }, { -1, 50 } }))
	for _, sail in
		{
			{ { { 2, 16 }, { 19, 18 }, { 2, 46 } }, 0xFFE9C0 },
			{ { { -2, 16 }, { -15, 18 }, { -2, 40 } }, 0x8FD8EA },
			{ { { 0, 47 }, { 11, 50 }, { 0, 54 } }, Wood.RED },
		}
	do
		local line = Wood.round(sail[1], 2.4, 2)
		local cloth = card(Shape, Wood.offset(line, 1.2))
		both(cloth, Wood.fill(Shape, line, sail[2]))
		out:Add(cloth)
	end
	both(out, Wood.fill(Shape, Shape.Outline.star(5, 5, 2.4, 0.6), Wood.YELLOW):Move(8, 25, 0.12))
	return Wood.with(make, out)
end

-- A sun that has just got up. 44 across, its middle at 0.
local function sun(make)
	local Shape = make.Shape
	local rays = {}
	for i = 0, 23 do
		local a = i / 24 * 2 * math.pi
		local r = if i % 2 == 0 then 21 else 15.5
		rays[i + 1] = { math.cos(a) * r, math.sin(a) * r }
	end
	rays = Wood.round(rays, 2.4, 1)
	local out = card(Shape, Wood.offset(rays, 1.4))
	both(out, Wood.fill(Shape, rays, Wood.ORANGE))
	both(out, Wood.disc(Shape, 26, 26, Wood.YELLOW, 30):Move(0, 0, 0.12))
	for side = -1, 1, 2 do
		both(
			out,
			Wood.line(Shape, { { -3, -0.8 }, { -1.5, 1.2 }, { 1.5, 1.2 }, { 3, -0.8 } }, 1.1, Wood.INK)
				:Move(side * 5.4, 2, 0.3)
		)
		both(out, Wood.disc(Shape, 4, 2.6, 0xFF9A6A, 12):Move(side * 8.6, -2.6, 0.24))
	end
	both(out, Wood.bowl(Shape, 7, 4.4, Wood.MOUTH, 14):Move(0, -2, 0.24))
	return Wood.with(make, out)
end

return {
	["toys/book_left"] = { landmark = true, make = half(-1) },
	["toys/book_right"] = { landmark = true, make = half(1) },
	["toys/pop_wave"] = waves(0x2A9FD0, 0xD8F6FC),
	["toys/pop_wave2"] = waves(0x25ADA0, 0xD8FCEE),
	["toys/pop_whale"] = { landmark = true, make = whale },
	["toys/pop_ship"] = ship,
	["toys/pop_sun"] = sun,
}
