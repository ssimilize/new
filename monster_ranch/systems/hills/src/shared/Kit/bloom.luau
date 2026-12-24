--[[
	Posy's Hollow, to the end (shared/Bloom has its numbers): inside her a flower has closed round a garden, and a vine climbs up through her ear.
	What belongs to the room is made in the frame of the cave: +z is the way out, the floor at 0. The flowers are 8 to 10 high, on y = 0, front +z;
	shut they are asleep, "_open" they glow (their Neon piece).
]]
local Bloom = require(script.Parent.Parent.Bloom)
local Hollow = require(script.Parent.Parent.Hollow)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local toon = Skin.toon
local INK = 0x2A1838
local WALL, TOP = Hollow.WIDE + 5, Hollow.HIGH + 5
local EAR = Bloom.EAR
local TAU = 2 * math.pi
local GREEN, DEEP, PALE = 0x6CC04A, 0x2F8F5B, 0xC9EC8E

local big, line, disc, tidy, lamp = Skin.big, Skin.line, Skin.disc, Skin.tidy, Skin.lamp

-- ─── The room: a flower that has closed ──────────────────────

local PETALS = 9
-- A place on petal k: u from edge to edge (-1 to 1), t from the floor (0) to the mouth where the ear begins (1).
local function on(k: number, u: number, t: number, inner: number?): (number, number, number)
	local rise = math.rad(-6 + 96 * t)
	local around = k / PETALS * TAU + 0.55 * t * t + u * 0.47
	local mouth = EAR.r + 0.4
	local far = mouth + (WALL - mouth) * math.max(0, math.cos(rise)) ^ 0.82
	-- Each lies with one edge over its neighbour, and that edge curls in.
	far -= (if u > 0 then 1.5 * u + 2.2 * u ^ 6 else 0.2) * (1 - 0.6 * t) + (inner or 0)
	-- A crease down its middle.
	far += 1.1 * math.exp(-(u * 5) ^ 2) * (1 - t)
	local lean = t * t
	return EAR.x * lean + math.cos(around) * far, TOP * math.sin(rise), EAR.z * lean + math.sin(around) * far
end

local function petals(from: number, till: number): Any
	return big(function(make)
		local Shape = make.Shape
		local mix = Shape.Colour.mix
		local out = Shape.new()
		local ACROSS, LONG = 11, 20
		for k = from, till do
			local rows = {}
			for i = 0, LONG do
				rows[i] = {}
				for n = 0, ACROSS do
					rows[i][n] = out:Vertex(on(k, n / ACROSS * 2 - 1, i / LONG))
				end
			end
			for i = 0, LONG - 1 do
				for n = 0, ACROSS - 1 do
					-- Deep rose at the foot, light where it falls in from above; the edge that lies on top is lighter, and beside it the other one lies in shade.
					local t, u = (i + 0.5) / LONG, (n + 0.5) / ACROSS * 2 - 1
					local tone = if t < 0.62
						then mix(0xB4306F, 0xE8588F, t / 0.62)
						else mix(0xE8588F, 0xFFB98F, (t - 0.62) / 0.38)
					if k % 3 == 1 then
						tone = mix(tone, 0xFFB26B, 0.3)
					end
					tone = if u > 0.78
						then mix(tone, 0xFFF3E2, 0.55)
						elseif u < -0.55 then mix(tone, 0xA63A76, 0.45 * (-u - 0.55) / 0.45)
						else tone
					tone = mix(tone, 0xFFF3E2, 0.22 * math.exp(-(u * 7) ^ 2))
					out:Quad(rows[i][n + 1], rows[i + 1][n + 1], rows[i + 1][n], rows[i][n], tone, -1, 0)
				end
			end
		end
		out:Add(Shape.ball(2, 1):Paint(0xFF9DBB), 0, 4, -WALL * 1.01)
		return { make.Craft.piece(tidy(out):Calm(0.35), "SmoothPlastic", { tile = "plush" }) }
	end)
end

-- The veins of the petals, and a rolled hem along each edge that lies on top.
local function veins(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for k = 0, PETALS - 1 do
		local hem = {}
		for i = 0, 11 do
			hem[i + 1] = { on(k, 1, i / 11 * 0.98, 0.25) }
		end
		out:Add(Shape.tube(hem, function(t)
			return 0.75 - 0.35 * t
		end, { sides = 5, smooth = 1, colour = 0xFFE3DA, soft = 180 }))
		for _, side in { -1, 1 } do
			for n = 0, 2 do
				local points = {}
				for i = 0, 4 do
					local t = i / 4
					points[i + 1] = { on(k, side * 0.5 * t ^ 0.8, 0.16 + n * 0.17 + 0.2 * t, 0.2) }
				end
				out:Add(Shape.tube(points, function(t)
					return 0.34 * (1 - 0.75 * t)
				end, { sides = 3, smooth = 1, colour = 0xD9487F }))
			end
		end
	end
	return { make.Craft.piece(out:Calm(0.3), "SmoothPlastic") }
end

-- Up through her ear: rose velvet in folds, dusk farther up, and night where it ends.
local function ear(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ROUND, STEPS = 24, 30
	local rows = {}
	local low = TOP * 0.97
	for i = 0, STEPS do
		local y = low + (EAR.high + 4 - low) * i / STEPS
		local fold = 0.55 * math.sin(i * math.pi / 2)
		local close = if i > STEPS - 4 then math.cos((i - STEPS + 4) / 4 * math.pi / 2) else 1
		rows[i] = {}
		for n = 0, ROUND - 1 do
			local a = n / ROUND * TAU + i * 0.05
			local far = (Bloom.wide(y) + 0.9 + fold + 0.3 * math.sin(a * 4 + i * 0.4)) * close
			rows[i][n] = out:Vertex(EAR.x + math.cos(a) * far, y, EAR.z + math.sin(a) * far)
		end
	end
	for i = 0, STEPS - 2 do
		for n = 0, ROUND - 1 do
			local m = (n + 1) % ROUND
			local t = i / STEPS
			local tone = if t < 0.45
				then mix(0xF0628F, 0x9A4FB5, t / 0.45)
				else mix(0x9A4FB5, 0x2B2F7E, (t - 0.45) / 0.55)
			if i % 4 == 1 then
				tone = mix(tone, 0xFFE3DA, 0.3 * (1 - t))
			end
			out:Quad(rows[i][n], rows[i + 1][n], rows[i + 1][m], rows[i][m], tone, 0.3, 0)
		end
	end
	if out:Volume() > 0 then
		out:Flip()
	end
	out:Add(Shape.ball(6, 1):Paint(0x2B2F7E), EAR.x, EAR.high + 6, EAR.z)
	-- Stars, up where it is night.
	local stars = Shape.new()
	for i = 1, 34 do
		local a, y = i * 2.4, 72 + 40 * ((i * 0.37) % 1)
		local far = Bloom.wide(y) - 0.4
		stars:Add(
			Shape.slab(
				Shape.Outline.star(5, 0.75 + 0.35 * (i % 3), 0.34),
				0.2,
				{ colour = ({ 0xFFF1B8, 0xFFD1E8, 0xCFE6FF })[i % 3 + 1] }
			):Turn(0, 90 - math.deg(a) + 180, 0),
			EAR.x + math.cos(a) * far,
			y,
			EAR.z + math.sin(a) * far
		)
	end
	return {
		make.Craft.piece(tidy(out):Calm(0.35), "SmoothPlastic", { tile = "plush" }),
		make.Craft.piece(stars, "Neon"),
	}
end

-- She is a hare: at the tip of her ear hangs a moon, with one asleep on it.
local function moon(make: Any): Any
	local Shape = make.Shape
	local disc_ = Shape.ball(Vector3.new(12, 12, 3), 5):Paint(0xFFF2C4):Soft(180)
	local more = Shape.new()
	local hare = Shape.puff(
		{ { -0.6, -1.3, 0, 2 }, { 1.7, -0.7, 0, 1.35 }, { -2.5, -1.7, 0, 0.7 } },
		{ detail = 4, blend = 0.6, colour = 0xE3A6D8 }
	):Scale(1, 1, 0.35)
	more:Add(hare, 0, 0, 1.5)
	for _, side in { 0, 1 } do
		more:Add(Shape.tube({
			{ 1.6, 0.2, 1.6 },
			{ 0.6 - side * 0.5, 1.7 - side * 0.5, 1.7 },
			{ -1.1 - side * 0.4, 1.9 - side, 1.6 },
		}, 0.42, { sides = 6, smooth = 3, colour = 0xE3A6D8 }))
	end
	more:Add(line(Shape, { { 1.9, -0.7, 2.1 }, { 2.25, -0.95, 2.1 }, { 2.6, -0.7, 2 } }, 0.1, INK))
	return { make.Craft.piece(more, "SmoothPlastic"), make.Craft.piece(disc_, "Neon") }
end

-- ─── The garden ────────────────────────────────────────

local function moss(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local RINGS, ROUND = 26, 66
	local rows = {}
	for i = 1, RINGS do
		rows[i] = {}
		for n = 0, ROUND - 1 do
			local a = n / ROUND * TAU
			local far = WALL * 1.02 * (i / RINGS) ^ 0.85
			local x, z = math.cos(a) * far, math.sin(a) * far
			rows[i][n] = out:Vertex(x, Bloom.height(x, z), z)
		end
	end
	local function tone(x: number, z: number): number
		local light = 0.5 + 0.5 * Skin.soft(x, z, 17, 3)
		local green = mix(0x237A52, GREEN, math.clamp(light + 0.25, 0, 1))
		green = if Skin.soft(x, z, 9, 8) > 0.55 then mix(green, PALE, 0.35) else green
		-- Brighter where the light comes down, dark along the petals.
		local lit = math.clamp(1 - math.sqrt((x - EAR.x) ^ 2 + (z - EAR.z) ^ 2) / 34, 0, 1)
		green = mix(green, 0xD8F27A, 0.45 * lit)
		green = mix(green, 0x17604A, 0.6 * math.clamp((math.sqrt(x * x + z * z) - 34) / 22, 0, 1))
		for _, p in Bloom.Lost do -- dark earth round whatever sleeps
			local d = math.sqrt((x - p[2]) ^ 2 + (z - p[3]) ^ 2)
			if d < 4.6 then
				green = mix(0x6B3A28, 0x8E5636, d / 4.6)
			end
		end
		for _, p in Bloom.Throws do -- and shade under the hats
			if (x - p.x) ^ 2 + (z - p.z) ^ 2 < (p.r + 1) ^ 2 then
				green = mix(green, 0x0F4438, 0.7)
			end
		end
		return green
	end
	local middle = out:Vertex(0, Bloom.height(0, 0), 0)
	for n = 0, ROUND - 1 do
		local m = (n + 1) % ROUND
		out:Triangle(middle, rows[1][m], rows[1][n], tone(0, 0), -1, 0)
		for i = 1, RINGS - 1 do
			out:Quad(rows[i][n], rows[i][m], rows[i + 1][m], rows[i + 1][n], GREEN, -1, 0)
		end
	end
	if select(2, out:Top(5, 30)) == nil then
		out:Flip()
	end
	out:Paint(function(x, _, z)
		return tone(x, z)
	end)
	-- From the door over the bridge to the vine petals have been trodden into it; along the brook there is sand. Both with an edge.
	out:Split(function(x, _, z)
		return math.min(4.6 + 0.5 * math.sin(z * 1.1) - math.abs(x - 2.2 * math.sin(z * 0.16)), z + 6)
	end, 0xD98FA0)
	out:Split(function(x, _, z)
		return math.min(3.9 + 0.5 * math.sin(z * 1.1) - math.abs(x - 2.2 * math.sin(z * 0.16)), z + 5.2)
	end, 0xFFD3C2)
	out:Split(function(x, _, z)
		return 3.7 + 0.4 * math.sin(x * 0.7) - Bloom.brook(x, z)
	end, 0xF3DDA6)
	out:Split(function(x, _, z)
		return 2.6 - Bloom.brook(x, z)
	end, 0x3E9FCF)
	out:Add(Shape.ball(2, 1):Paint(GREEN), 0, -2, 40)
	return { make.Craft.piece(tidy(out):Calm(0.25), "SmoothPlastic", { tile = "plush" }) }
end

-- The brook: a ribbon that shines a little, with rings and small white teeth where it runs over stones.
local function brook(make: Any): Any
	local Shape = make.Shape
	local P = Bloom.BROOK
	local spine = Shape.Outline and {}
	for i = 1, #P - 1 do
		for k = 0, 7 do
			local t = k / 8
			local a, b, c, d = P[math.max(1, i - 1)], P[i], P[i + 1], P[math.min(#P, i + 2)]
			local function mid(e: number): number
				return 0.5
					* (
						2 * b[e]
						+ (c[e] - a[e]) * t
						+ (2 * a[e] - 5 * b[e] + 4 * c[e] - d[e]) * t * t
						+ (3 * b[e] - a[e] - 3 * c[e] + d[e]) * t ^ 3
					)
			end
			table.insert(spine, { mid(1), mid(2) })
		end
	end
	local water, more = Shape.new(), Shape.new()
	local before
	for i, p in spine do
		local q = spine[math.min(#spine, i + 1)]
		local o = spine[math.max(1, i - 1)]
		local dx, dz = q[1] - o[1], q[2] - o[2]
		local long = math.sqrt(dx * dx + dz * dz)
		local wide = 2.7 + 0.35 * math.sin(i * 0.9)
		local now = {}
		for n = 0, 4 do
			local s = (n / 4 * 2 - 1) * wide
			now[n + 1] =
				water:Vertex(p[1] - dz / long * s, 0.85 + 0.12 * math.sin(i * 1.3 + n), p[2] + dx / long * s)
		end
		if before then
			for n = 1, 4 do
				local tone = if n == 1 or n == 4
					then 0xBDF0FF
					elseif (i + n) % 5 == 0 then 0x9BE4FF
					else 0x55BDEB
				water:Quad(before[n], before[n + 1], now[n + 1], now[n], tone, -1, 0)
			end
		end
		before = now
		if i % 6 == 3 then -- stones on its banks
			local side = if i % 12 == 3 then 1 else -1
			local x, z = p[1] - dz / long * 3.5 * side, p[2] + dx / long * 3.5 * side
			more:Add(
				Shape.ball(Vector3.new(2.4 + i % 4 * 0.4, 1.6, 2), 2)
					:Paint(if i % 4 == 1 then 0xE7D8F2 else 0xC9B6DE)
					:Soft(70)
					:Turn(0, i * 40, 0),
				x,
				Bloom.height(x, z) + 0.2,
				z
			)
		end
	end
	if select(2, water:Top(P[4][1], P[4][2])) == nil then
		water:Flip()
	end
	local pieces = toon(make, more, 10, 0.16)
	table.insert(
		pieces,
		make.Craft.piece(tidy(water):Calm(0.2), "SmoothPlastic", { transparency = 0.12, tile = false })
	)
	return pieces
end

-- A leaf laid over the brook, with a rail of stalks.
local function bridge(make: Any): Any
	local Shape = make.Shape
	local B = Bloom.BRIDGE
	local body = Shape.sheet(B.half * 2 + 1.2, B.long * 2 + 2.6, {
		cells = { 4, 10 },
		thick = 0.5,
		height = function()
			return 0
		end,
	}):Paint(0x9BD85A)
	body:Warp(function(x, y, z)
		local share = math.clamp(math.abs(z) / (B.long + 1.3), 0, 1)
		local taper = math.sqrt(math.max(0.12, 1 - share ^ 5))
		return x * taper,
			y + 1.75 + 1.75 * (1 - math.min(1, math.abs(z) / B.long) ^ 2) + 0.05 * math.abs(x),
			z
	end)
	body:Split(function(x)
		return 0.35 - math.abs(x)
	end, 0xE2F7B0)
	local more = Shape.new()
	for i = -3, 3 do
		for _, side in { -1, 1 } do
			local z = i * 2
			local y = 1.95 + 1.75 * (1 - (z / B.long) ^ 2)
			more:Add(line(Shape, { { 0, y + 0.02, z }, { side * 3.8, y + 0.2, z + 1.7 } }, 0.13, 0xE2F7B0, 3))
		end
	end
	for _, side in { -1, 1 } do
		local rail = {}
		for i = 0, 6 do
			local z = (i / 6 * 2 - 1) * (B.long - 0.3)
			local y = 1.9 + 1.75 * (1 - (z / B.long) ^ 2)
			rail[i + 1] = { side * 4.5, y + 2.6, z }
			if i % 2 == 0 then
				body:Add(line(Shape, { { side * 4.3, y, z }, { side * 4.5, y + 2.6, z } }, 0.3, DEEP, 5))
				body:Add(Shape.ball(1, 1):Paint(0xFFB4C6):Soft(180), side * 4.5, y + 3, z)
			end
		end
		body:Add(Shape.tube(rail, 0.24, { sides = 5, smooth = 2, colour = 0x4FAE57 }))
	end
	return toon(make, body:Move(B.x, 0, B.z), 14, 0.2, more:Move(B.x, 0, B.z))
end

-- ─── The vine, up through her ear ─────────────────────────────

local function vine(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	-- Two stalks, twisted round each other.
	for strand = 0, 1 do
		local points = {}
		for i = 0, 30 do
			local y = -1 + i / 30 * (Bloom.decks[#Bloom.decks].y + 0.5)
			local a = y * 0.17 + strand * math.pi
			local far = 1.25 + 2.2 * math.exp(-(y + 1) * 0.35)
			points[i + 1] = { EAR.x + math.cos(a) * far, y, EAR.z + math.sin(a) * far }
		end
		out:Add(Shape.tube(points, function(t)
			return 1.75 - 0.8 * t
		end, { sides = 5, smooth = 1, colour = if strand == 0 then 0x4FAE57 else 0x7CCB55, soft = 180 }))
	end
	for i, deck in Bloom.decks do
		if not deck.top then -- the stalk of each leaf
			local x, z = deck.x - EAR.x, deck.z - EAR.z
			out:Add(line(Shape, {
				{ EAR.x + x * 0.1, deck.y - 4, EAR.z + z * 0.1 },
				{ EAR.x + x * 0.3, deck.y - 2.2, EAR.z + z * 0.3 },
				{ EAR.x + x * 0.55, deck.y - 0.5, EAR.z + z * 0.55 },
			}, 0.55, 0x4FAE57, 6))
			-- and a tendril that has found nothing to hold yet
			local a = math.atan2(z, x) + 2.2
			local curl = {}
			for n = 0, 9 do
				local s = n / 9
				local far, w = 2 + 4.2 * s, a + 0.5 * s
				local r = 1.1 * s * (1 - 0.4 * s)
				curl[n + 1] = {
					EAR.x + math.cos(w) * far,
					deck.y + 3 + 2.5 * s + math.sin(s * 11) * r,
					EAR.z + math.sin(w) * far + math.cos(s * 11) * r,
				}
			end
			out:Add(Shape.tube(curl, function(t)
				return 0.3 - 0.17 * t
			end, { sides = 4, smooth = 1, colour = PALE }))
		end
		if i % 2 == 0 then
			out:Add(Shape.ball(1.5, 2):Paint(0xFF9DBB):Soft(180), EAR.x + 1.9, deck.y + 6, EAR.z + 1.2)
		end
	end
	return toon(make, out, 34, 0.24)
end

-- One leaf, 11 across, a little hollow; its stalk comes from -z. Its top is 0 where one lands.
local function leaf(make: Any): Any
	local Shape = make.Shape
	local outline = Shape.Outline.smooth({
		{ 0, -4.4 },
		{ 3.4, -5.6 },
		{ 5.9, -2.6 },
		{ 4.9, 2 },
		{ 0, 6.6 },
		{ -4.9, 2 },
		{ -5.9, -2.6 },
		{ -3.4, -5.6 },
	}, 3)
	local out = Shape.slab(outline, 0.35, { puff = 0.35, rings = 4, colour = 0x7CCB55 })
		:Turn(-90, 0, 0)
		:Scale(1, 1, -1)
		:Outward()
	out:Warp(function(x, y, z)
		return x, y + 0.035 * (x * x + z * z * 0.7) - 0.4, z
	end)
	local more = Shape.new()
	local function vein(points: any)
		local list = {}
		for i, p in points do
			list[i] = { p[1], (select(1, out:Top(p[1], p[2])) or 0) + 0.03, p[2] }
		end
		more:Add(line(Shape, list, 0.16, 0xDDF5A8, 3))
	end
	vein({ { 0, -4.2 }, { 0, -1 }, { 0, 2 }, { 0, 5.4 } })
	for i = 0, 2 do
		for _, side in { -1, 1 } do
			local z = -3 + i * 2.4
			vein({ { 0, z }, { side * 1.9, z + 0.6 }, { side * (4.2 - i * 0.8), z + 1.9 } })
		end
	end
	return toon(make, out, 12, 0.18, more)
end

-- The daisy at the top: one sits on it like on a table, 18 across. Its top is 0.
local function crown(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0.5 }, { 2.4, 0.35 }, { 3.6, -0.3 }, { 3.2, -1.4 }, { 0, -2 } },
		{ sides = 18, smooth = 2, colour = 0xFFC83D, soft = 180 }
	)
	for i = 0, 10 do
		local a = i / 11 * TAU
		local one = Shape.ball(Vector3.new(3.9, 0.9, 6.2), 2):Paint(0xFFFFFF):Soft(180)
		one:Paint(function(_, _, z)
			return Shape.Colour.mix(0xFFB4D0, 0xFFFFFF, math.clamp((z + 3) / 4, 0, 1))
		end)
		out:Add(one:Turn(-9, 0, 0):Move(0, -0.5 - i % 2 * 0.25, 6):Turn(0, math.deg(a), 0))
	end
	local more = Shape.new()
	for i = 1, 14 do
		local a, far = i * 2.4, 0.75 * math.sqrt(i)
		local x, z = math.cos(a) * far, math.sin(a) * far
		more:Add(Shape.ball(0.6, 1):Paint(0xE8952B), x, (select(1, out:Top(x, z)) or 0.3) + 0.05, z)
	end
	return toon(make, out, 18, 0.2, more)
end

-- A bluebell with a light for a clapper; it hangs from y = 0.
local function bell(make: Any): Any
	local Shape = make.Shape
	local body = Shape.lathe({
		{ 0, -0.6 },
		{ 1.4, -0.9 },
		{ 1.9, -2.4 },
		{ 2, -3.8 },
		{ 3.1, -5 },
	}, {
		sides = 24,
		smooth = 3,
		open = true,
		colour = 0x7B8CFF,
		soft = 180,
		wave = function(a: number, share: number)
			return 1 + 0.16 * share ^ 3 * math.cos(a * 6)
		end,
	})
	body:Paint(function(_, y)
		return Shape.Colour.mix(0xC2B4FF, 0x5D6BE8, math.clamp((y + 5) / 4, 0, 1))
	end)
	local inside = body:Clone():Flip():Paint(0xE7DDFF)
	body:Add(inside:Scale(0.97, 1, 0.97))
	body:Add(line(Shape, { { 0, 0.4, 0 }, { 0, -0.8, 0 } }, 0.4, 0x4FAE57, 7))
	local glow = Shape.ball(1.5, 3):Paint(0xFFE38A):Soft(180):Move(0, -4.9, 0)
	glow:Add(line(Shape, { { 0, -1.5, 0 }, { 0, -4.5, 0 } }, 0.14, 0xFFE38A, 4))
	return { make.Craft.piece(tidy(body):Calm(0.2), "SmoothPlastic"), make.Craft.piece(glow, "Neon") }
end

-- ─── The ones that sleep ───────────────────────────────────

local function stalk(Shape: Any, high: number): Any
	local out = Shape.tube(
		{ { 0, 0, 0 }, { 0.5, high * 0.35, 0 }, { -0.2, high * 0.7, 0.1 }, { 0, high, 0 } },
		0.55,
		{ sides = 7, smooth = 3, colour = 0x4FAE57 }
	)
	for _, side in { -1, 1 } do
		local one =
			Shape.slab(Shape.Outline.leaf(5.4, 2.1, 12), 0.25, { puff = 0.22, rings = 1, colour = 0x6CC04A })
				:Soft(180)
		one:Warp(function(x, y, z)
			return x, y, z + 0.05 * (y + 2.7) ^ 2
		end)
		out:Add(one:Turn(0, 0, side * -34), side * 1.7, 2.3, 0)
	end
	return out
end

-- Closed eyes, and a mouth; awake: two eyes that shine and a laugh.
local function face(Shape: Any, body: Any, more: Any, y: number, wide: number, awake: boolean, front: number?)
	for _, side in { -1, 1 } do
		local x = side * wide
		local z = (front or body:Front(x, y) or 1.5) + 0.06
		if awake then
			more:Add(Shape.ball(Vector3.new(0.62, 0.8, 0.26), 2):Paint(INK):Soft(180), x, y, z)
			more:Add(
				Shape.ball(Vector3.new(0.24, 0.26, 0.12), 1):Paint(0xFFFFFF),
				x - 0.1,
				y + 0.17,
				z + 0.13
			)
		else
			more:Add(
				line(
					Shape,
					{ { x - 0.32, y + 0.08, z }, { x, y - 0.12, z + 0.06 }, { x + 0.32, y + 0.08, z } },
					0.09,
					INK,
					4
				)
			)
		end
		more:Add(
			disc(Shape, 0.62, 0.4, 0xFF7FA6, 10),
			side * (wide + 0.55),
			y - 0.48,
			(front or body:Front(side * (wide + 0.55), y - 0.48) or 1.4) + 0.07
		)
	end
	local z = (front or body:Front(0, y - 0.45) or 1.6) + 0.07
	if awake then
		more:Add(disc(Shape, 0.62, 0.6, 0x8E2348, 12), 0, y - 0.62, z)
	else
		more:Add(Shape.ball(Vector3.new(0.24, 0.24, 0.14), 1):Paint(INK), 0, y - 0.5, z)
	end
end

local function tulip(open: boolean): any
	return function(make: Any)
		local Shape = make.Shape
		local body, more = stalk(Shape, 5.6), Shape.new()
		local cup = Shape.lathe(
			if open
				then {
					{ 0, 5.2 },
					{ 1.7, 5.5 },
					{ 2.7, 7 },
					{ 2.9, 8.4 },
					{ 2.4, 8.5 },
					{ 1.4, 7.6 },
					{ 0, 7.4 },
				}
				else { { 0, 5.2 }, { 1.7, 5.5 }, { 2.4, 7 }, { 1.9, 8.8 }, { 0.8, 10 }, { 0, 10.2 } },
			{
				sides = 18,
				smooth = 1,
				colour = 0xFF5F7E,
				soft = 180,
				wave = function(a: number, share: number)
					return 1
						+ (if open then 0.05 else 0.045)
							* math.abs(math.sin(a * 1.5))
							* math.sin(share * math.pi)
				end,
			}
		)
		cup:Paint(function(_, y)
			return Shape.Colour.mix(0xFFB45E, 0xFF5F7E, math.clamp((y - 5.4) / 2, 0, 1))
		end)
		body:Add(cup)
		if open then
			for i = 0, 5 do -- the tips have folded out
				local a = i / 6 * TAU + TAU / 12
				body:Add(
					Shape.ball(Vector3.new(2.6, 2.6, 0.7), 2)
						:Paint(0xFF7C95)
						:Soft(180)
						:Turn(28, 0, 0)
						:Move(0, 9, 2.9)
						:Turn(0, math.deg(a), 0)
				)
			end
		end
		face(Shape, body, more, 6.9, 0.85, open)
		if not open then
			return toon(make, body, 9, 0.15, more)
		end
		local glow = Shape.ball(Vector3.new(3.4, 2.6, 3.4), 2):Paint(0xFFE38A):Soft(180):Move(0, 8.6, 0)
		return lamp(make, body, glow, 9, more)
	end
end

local function daisy(open: boolean): any
	return function(make: Any)
		local Shape = make.Shape
		local body, more = stalk(Shape, 6.4), Shape.new()
		local head = Shape.new()
		for i = 0, 6 do
			local a = i / 7 * TAU
			local one = Shape.ball(Vector3.new(2.9, 3.6, 0.7), 2)
				:Paint(if i % 2 == 0 then 0xFFFFFF else 0xFFE1EE)
				:Soft(180)
			one = if open
				then one:Move(0, 2.7, 0):Turn(-8, 0, 0)
				else one:Move(0, 1.7, 0):Turn(66, 0, 0):Move(0, 1.1, 0.2) -- folded over its face like hands
			if open or i % 3 ~= 2 then
				head:Add(one:Turn(0, 0, math.deg(a)))
			end
		end
		head:Add(Shape.ball(Vector3.new(3.2, 3.2, 1.8), 2):Paint(0xFFC83D):Soft(180), 0, 0, 0.1)
		body:Add(head:Turn(-14, 0, 0):Move(0, 7.6, 0.4))
		if open then
			local mark = Shape.new()
			face(Shape, head, mark, 0.2, 0.62, true, 1.05)
			more:Add(mark:Turn(-14, 0, 0):Move(0, 7.6, 0.4))
			local glow = Shape.new()
			for i = 0, 9 do
				local a = i / 10 * TAU
				glow:Add(Shape.ball(0.55, 1):Paint(0xFFF09A), math.cos(a) * 1.75, math.sin(a) * 1.75, 0.75)
			end
			return lamp(make, body, glow:Turn(-14, 0, 0):Move(0, 7.6, 0.4), 9, more)
		end
		return toon(make, body, 9, 0.15, more)
	end
end

local function poppy(open: boolean): any
	return function(make: Any)
		local Shape = make.Shape
		local body, more = stalk(Shape, 6), Shape.new()
		if open then
			for i = 0, 4 do
				local a = i / 5 * TAU
				local one = Shape.ball(Vector3.new(4.2, 3.6, 0.8), 2):Paint(0xB47BFF):Soft(180)
				one:Paint(function(_, y)
					return Shape.Colour.mix(0x7A45D6, 0xD3AEFF, math.clamp((y + 1.8) / 2.6, 0, 1))
				end)
				body:Add(one:Turn(48, 0, 0):Move(0, 7.6, 2.1):Turn(0, math.deg(a), 0))
			end
			body:Add(Shape.ball(Vector3.new(2.5, 2.1, 2.5), 2):Paint(0xD8F29A):Soft(180), 0, 7.3, 0)
			local glow = Shape.new()
			for i = 0, 6 do
				local a = i / 7 * TAU
				glow:Add(line(Shape, {
					{ math.cos(a) * 1, 7.4, math.sin(a) },
					{ math.cos(a) * 1.7, 8.7, math.sin(a) * 1.7 },
				}, 0.12, 0xFFE38A, 4))
				glow:Add(Shape.ball(0.62, 1):Paint(0xFFE38A), math.cos(a) * 1.75, 8.9, math.sin(a) * 1.75)
			end
			return lamp(make, body, glow, 9, more)
		end
		-- Nodding, in a green nightcap that has split.
		local head = Shape.ball(Vector3.new(3.3, 4.2, 3.3), 4):Paint(0xB47BFF):Soft(180)
		head:Split(function(x, y, z)
			return y - 0.55 - 0.7 * math.abs(math.sin(math.atan2(z, x) * 2.5))
		end, 0x6CC04A)
		face(Shape, head, more, -0.35, 0.7, false)
		body:Add(head:Turn(14, 0, 0):Move(0, 7.6, 0.6))
		return toon(make, body, 9, 0.15, more:Turn(14, 0, 0):Move(0, 7.6, 0.6))
	end
end

-- ─── What stands about ───────────────────────────────────

local function toadstool(coat: number): any
	return function(make: Any)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0 }, { 2.7, 0 }, { 2.1, 1.4 }, { 2, 3 }, { 0, 3.2 } },
			{ sides = 12, smooth = 1, colour = 0xFFF1DC, soft = 180 }
		)
		local cap = Shape.lathe(
			{ { 0, 6.4 }, { 3.2, 6 }, { 6, 4.7 }, { 7.1, 3.2 }, { 6.4, 2.6 }, { 2.6, 3 }, { 0, 3 } },
			{ sides = 18, smooth = 1, colour = coat, soft = 180 }
		)
		cap:Split(function(x, y, z)
			return 2.95 - y + 0.02 * math.sqrt(x * x + z * z)
		end, 0xFFE3C9)
		out:Add(cap)
		local more = Shape.new()
		for i = 0, 7 do
			local a, far = i * 2.4, 0.3 + 2.1 * math.sqrt(i)
			local x, z = math.cos(a) * far, math.sin(a) * far
			local y = select(1, out:Top(x, z))
			more:Add(
				Shape.ball(Vector3.new(2.7 - i * 0.16, 0.8, 2.7 - i * 0.16), if i < 4 then 2 else 1)
					:Paint(0xFFF7EA)
					:Soft(180),
				x,
				(y or 5) - 0.02,
				z
			)
		end
		return toon(make, out, 12, 0.18, more)
	end
end

local function acorn(make: Any): Any
	local Shape = make.Shape
	local body = Shape.lathe(
		{ { 0, -0.3 }, { 2, 0 }, { 3.9, 1.8 }, { 4.1, 4.2 }, { 3.7, 5.6 }, { 0, 5.8 } },
		{ sides = 20, smooth = 2, colour = 0xD99A4E, soft = 180 }
	)
	local cap = Shape.lathe(
		{ { 0, 9 }, { 1.6, 8.7 }, { 4, 7.2 }, { 4.9, 5.6 }, { 4.5, 5 }, { 0, 5 } },
		{ sides = 22, smooth = 2, colour = 0x9A5B34, soft = 180 }
	)
	cap:Paint(function(x, y, z)
		local a = math.atan2(z, x)
		return if math.sin(a * 8 + y * 2.4) * math.sin(a * 8 - y * 2.4) > 0 then 0x9A5B34 else 0xB9773F
	end)
	body:Add(cap)
	body:Add(line(Shape, { { 0, 8.6, 0 }, { 0.3, 10, 0 }, { 1.3, 10.8, 0 } }, 0.5, 0x7A4630, 7))
	body:Add(
		Shape.slab(Shape.Outline.leaf(4, 2, 12), 0.25, { puff = 0.2, rings = 1, colour = GREEN })
			:Soft(180)
			:Turn(20, 0, -70),
		3,
		10.9,
		0.3
	)
	local more = Shape.new()
	local z = (body:Front(0, 2.2) or 4) + 0.05
	more:Add(disc(Shape, 3, 4, 0x7A4630, 18), 0, 2.3, z)
	more:Add(Shape.ball(0.4, 1):Paint(0xFFC83D), 0.9, 2.1, z + 0.15)
	more:Add(Shape.ball(Vector3.new(4.4, 0.6, 2.4), 2):Paint(0xFF9DBB):Soft(180), 0, 0.25, z + 1.3)
	local glow = disc(Shape, 1.2, 1.2, 0xFFE38A, 14):Move(0, 3, z + 0.06)
	for _, side in { -1, 1 } do
		local x = side * 2.2
		glow:Add(
			disc(Shape, 1.1, 1.3, 0xFFE38A, 14):Turn(0, side * 32, 0),
			x,
			3.7,
			(body:Front(x, 3.7) or 3.4) + 0.1
		)
	end
	return lamp(make, body, glow, 10, more)
end

-- Dib the bee: far too round for those wings. 3.4 long, its middle at 0, front +z.
local function bee(glad: boolean): any
	return function(make: Any)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(3.2, 3, 3.5), 4):Paint(0xFFC83D):Soft(180)
		for _, low in { -1.35, -0.3 } do
			body:Split(function(_, _, z)
				return 0.27 - math.abs(z - low)
			end, 0x5B3A2A)
		end
		local more = Shape.new()
		more:Add(Shape.ball(Vector3.new(2.7, 1.2, 1.5), 2):Paint(0xFFF7E0):Soft(180), 0, 1, 0.6) -- its scarf of pollen
		body:Add(
			Shape.lathe({ { 0, 0.9 }, { 0.45, 0 }, { 0, -0.1 } }, { sides = 8, colour = 0x5B3A2A })
				:Turn(-90, 0, 0),
			0,
			0,
			-1.65
		)
		for _, side in { -1, 1 } do
			body:Add(
				line(
					Shape,
					{ { side * 0.4, 1.2, 0.9 }, { side * 0.7, 2.3, 1.2 }, { side * 1.1, 2.6, 1.7 } },
					0.13,
					0x5B3A2A,
					5
				)
			)
			body:Add(Shape.ball(0.5, 1):Paint(0xFF9DBB):Soft(180), side * 1.1, 2.6, 1.75)
			more:Add(
				Shape.ball(Vector3.new(0.5, 0.75, 0.5), 1):Paint(0x5B3A2A):Soft(180),
				side * 0.65,
				-1.5,
				0.3
			)
			local x, y = side * 0.62, 0.12
			local z = (body:Front(x, y) or 1.6) + 0.03
			if glad then
				more:Add(
					line(
						Shape,
						{ { x - 0.27, y - 0.08, z }, { x, y + 0.2, z + 0.04 }, { x + 0.27, y - 0.08, z } },
						0.09,
						INK,
						4
					)
				)
			else
				more:Add(Shape.ball(Vector3.new(0.56, 0.72, 0.26), 2):Paint(INK):Soft(180), x, y, z)
				more:Add(
					Shape.ball(Vector3.new(0.22, 0.24, 0.1), 1):Paint(0xFFFFFF),
					x - 0.08,
					y + 0.16,
					z + 0.12
				)
			end
			more:Add(
				disc(Shape, 0.5, 0.3, 0xFF7FA6, 10),
				side * 1.02,
				-0.35,
				(body:Front(side * 1.02, -0.35) or 1.3) + 0.05
			)
		end
		more:Add(
			line(Shape, { { -0.2, -0.32, 1.76 }, { 0, -0.46, 1.78 }, { 0.2, -0.32, 1.76 } }, 0.07, INK, 4)
		)
		-- A bucket of light, on a thread.
		body:Add(line(Shape, { { 0, -1.4, 0.4 }, { 0, -2.3, 0.4 } }, 0.07, 0x5B3A2A, 4))
		body:Add(
			Shape.lathe(
				{ { 0, -2.3 }, { 0.75, -2.3 }, { 0.6, -3.3 }, { 0, -3.3 } },
				{ sides = 9, smooth = 1, colour = 0x7B8CFF }
			),
			0,
			0,
			0.4
		)
		return lamp(
			make,
			body,
			Shape.ball(Vector3.new(1.25, 0.6, 1.25), 1):Paint(0xFFE38A):Soft(180):Move(0, -2.3, 0.4),
			5,
			more
		)
	end
end

-- Its left wing, from the shoulder at 0 towards +x.
local function wing(make: Any): Any
	local Shape = make.Shape
	local out = Shape.slab(Shape.Outline.drop(2.6, 18), 0.1, { puff = 0.1, rings = 1, colour = 0xE6F7FF })
		:Soft(180)
	out:Turn(0, 0, 90):Turn(-90, 0, 0)
	local low = out:Bounds()
	out:Move(-(if typeof(low) == "Vector3" then low.X else -1.3), 0, 0)
	return { make.Craft.piece(out, "SmoothPlastic", { transparency = 0.25, tile = false }) }
end

-- A round soft head, eyes on stalks, and her house lies behind her. Front +z, 5 high.
local function snail(make: Any): Any
	local Shape = make.Shape
	local SKIN = 0xFFD9A8
	local body = Shape.tube(
		{ { 0, 0.4, -4 }, { 0, 0.6, -1.5 }, { 0, 0.7, 1.4 }, { 0, 1.5, 2.7 } },
		function(t)
			return 0.25 + 0.75 * math.min(1, t * 2)
		end,
		{ sides = 9, smooth = 2, colour = SKIN, soft = 180 }
	)
	local head = Shape.ball(Vector3.new(2.9, 2.5, 2.5), 3):Paint(SKIN):Soft(180):Move(0, 2.3, 3.2)
	local plain = head:Clone()
	body:Add(head)
	-- The house: round, rolled up on both sides.
	local house = Shape.ball(Vector3.new(3, 4.2, 4.2), 3):Paint(0xFF8FA8):Soft(180)
	house:Split(function(x)
		return 0.35 - math.abs(x)
	end, 0xFFF1DC)
	body:Add(house:Turn(-14, 0, 0), 0, 2.7, -1.3)
	local more = Shape.new()
	for _, side in { -1, 1 } do
		local curl = {}
		for i = 0, 9 do
			local a, far = i / 9 * 8.4, 1.5 * (1 - i / 11)
			curl[i + 1] = { side * (1.2 + 0.42 * i / 9), 2.7 + math.sin(a) * far, -1.3 + math.cos(a) * far }
		end
		more:Add(Shape.tube(curl, 0.16, { sides = 3, smooth = 1, colour = 0xC94F78 }))
		body:Add(line(Shape, { { side * 0.6, 3.2, 3.2 }, { side * 0.85, 4.6, 3.5 } }, 0.17, SKIN, 5))
		more:Add(Shape.ball(0.95, 2):Paint(0xFFFFFF):Soft(180), side * 0.88, 4.9, 3.55)
		more:Add(Shape.ball(0.56, 1):Paint(INK), side * 0.86, 4.92, 3.86)
		more:Add(
			disc(Shape, 0.6, 0.38, 0xFF7FA6, 8),
			side * 0.95,
			2.1,
			(plain:Front(side * 0.95, 2.1) or 4) + 0.06
		)
	end
	local z = (plain:Front(0, 2) or 4.4) + 0.06
	more:Add(
		line(Shape, { { -0.36, 2.15, z - 0.04 }, { 0, 1.92, z }, { 0.36, 2.15, z - 0.04 } }, 0.08, INK, 4)
	)
	return toon(make, body, 6, 0.13, more)
end

local function pea(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(2.6, 4):Paint(0x9BD85A):Soft(180):Move(0, 1.2, 0)
	local more = Shape.new()
	face(Shape, out, more, 1.4, 0.45, false)
	return toon(make, out, 5, 0.13, more)
end

local function pod(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for i = -2, 2 do
		out:Add(
			Shape.ball(2.4 - 0.25 * math.abs(i), 2):Paint(0xB6E86B):Soft(180),
			i * 1.9,
			1.4 + 0.12 * i * i,
			0
		)
	end
	for _, side in { -1, 1 } do
		local half =
			Shape.slab(Shape.Outline.leaf(13, 3.4, 18), 0.4, { puff = 0.3, rings = 1, colour = 0x4FAE57 })
				:Soft(180)
		half:Turn(0, 0, 90):Warp(function(x, y, z)
			return x, y + 0.03 * x * x, z
		end)
		out:Add(half:Turn(side * 32, 0, 0), 0, 1.1, side * 1)
	end
	return toon(make, out, 9, 0.15)
end

local function can(make: Any): Any
	local Shape = make.Shape
	local COAT = 0xF28A4B
	local out = Shape.lathe(
		{ { 0, 0 }, { 2.3, 0 }, { 2.4, 0.4 }, { 1.9, 3.8 }, { 1.5, 3.8 }, { 1.4, 3.2 }, { 0, 3.1 } },
		{ sides = 18, smooth = 1, colour = COAT, soft = 60 }
	)
	out:Split(function(_, y)
		return 0.3 - math.abs(y - 2.6)
	end, 0xFFF1D6)
	out:Add(
		Shape.tube(
			{ { 1.8, 1, 0 }, { 3.6, 2.2, 0 }, { 4.6, 4.2, 0 } },
			0.42,
			{ sides = 7, smooth = 3, colour = COAT }
		)
	)
	out:Add(
		Shape.lathe(
			{ { 0, 0.5 }, { 1.2, 0.4 }, { 0.5, -0.5 }, { 0, -0.5 } },
			{ sides = 12, colour = 0xFFF1D6 }
		)
			:Turn(0, 0, -30),
		4.8,
		4.6,
		0
	)
	out:Add(
		Shape.tube(
			{ { -1.8, 3.2, 0 }, { -3.8, 3.6, 0 }, { -3.7, 1.4, 0 }, { -2.2, 0.8, 0 } },
			0.32,
			{ sides = 6, smooth = 3, colour = 0xFFF1D6 }
		)
	)
	return toon(make, out, 7, 0.14)
end

-- What grows where nobody walks: curled fern, clover, three small bells.
local function ferns(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for i = -1, 1 do
		local high, side = 7.6 - 2 * math.abs(i), if i == 0 then 1 else i
		local root, top = i * 0.4, i * 1.9
		local curl = {}
		for n = 0, 5 do
			local s = n / 5
			curl[n + 1] = { root + (top - root) * s * s, high * s, i * 0.5 }
		end
		for n = 1, 13 do -- and rolls itself up
			local a = n / 13 * 8.2
			local far = 1.5 * (1 - n / 17)
			curl[n + 6] = { top + side * (1.5 - math.cos(a) * far), high + math.sin(a) * far, i * 0.5 }
		end
		out:Add(Shape.tube(curl, function(t)
			return 0.62 - 0.36 * t
		end, { sides = 5, smooth = 1, colour = if i == 0 then 0x3FA45F else 0x7CCB55, soft = 180 }))
	end
	for i = 0, 5 do
		local a = i * 2.1
		local x, z = math.cos(a) * 3.4, 1.4 + math.sin(a) * 1.3
		for k = 0, 2 do
			local b = k / 3 * TAU + i
			out:Add(
				Shape.ball(Vector3.new(1.2, 0.45, 1.2), 1)
					:Paint(if i % 2 == 0 then 0x9BD85A else 0x57B765)
					:Soft(180),
				x + math.cos(b) * 0.6,
				0.9 + i % 3 * 0.3,
				z + math.sin(b) * 0.6
			)
		end
	end
	return toon(make, out, 9, 0.15)
end

-- What lies where one walks, each many times: grass, clover, stones, petals that have come down.
local function tuft(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for i = 0, 5 do
		local a, high = i / 6 * TAU, 1.5 + i % 3 * 0.45
		local x, z = math.cos(a), math.sin(a)
		out:Add(
			Shape.tube(
				{ { x * 0.2, -0.1, z * 0.2 }, { x * 0.4, high * 0.6, z * 0.4 }, { x * 0.95, high, z * 0.95 } },
				function(t)
					return 0.24 * (1 - 0.85 * t)
				end,
				{ sides = 3, smooth = 1, colour = if i % 2 == 0 then 0x3FA45F else 0x86D24F, soft = 180 }
			)
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

local function clover(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for i, p in { { 0, 0, 1 }, { 1.5, 0.7, 0.75 }, { -0.9, 1.5, 0.85 } } do
		out:Add(line(Shape, { { p[1] * 0.6, -0.1, p[2] * 0.6 }, { p[1], 0.9 * p[3], p[2] } }, 0.08, DEEP, 3))
		for k = 0, 2 do
			local a = k / 3 * TAU + i
			out:Add(
				Shape.ball(Vector3.new(0.95, 0.24, 0.95) * p[3], 1)
					:Paint(if i == 2 then 0x9BD85A else 0x57B765)
					:Soft(180),
				p[1] + math.cos(a) * 0.5 * p[3],
				0.95 * p[3],
				p[2] + math.sin(a) * 0.5 * p[3]
			)
		end
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

local function pebbles(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for i, p in { { 0, 0, 1.3 }, { 1.3, 0.5, 0.8 }, { 0.2, 1.2, 0.6 } } do
		out:Add(
			Shape.ball(Vector3.new(p[3] * 1.2, p[3] * 0.75, p[3]), 2)
				:Paint(({ 0xE7D8F2, 0xC9B6DE, 0xFFE3D0 })[i])
				:Soft(180),
			p[1],
			p[3] * 0.16,
			p[2]
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

local function fallen(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for i, p in { { 0, 0 }, { 1.6, 0.9 }, { -0.8, 1.5 } } do
		out:Add(
			Shape.ball(Vector3.new(1.3, 0.2, 0.85), 1)
				:Paint(({ 0xFF9DBB, 0xFFC7D6, 0xF0628F })[i])
				:Soft(180)
				:Turn(0, i * 70, 8),
			p[1],
			0.12,
			p[2]
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

-- The light that falls down along the vine: from 0 downwards, 62 long.
local function ray(make: Any): Any
	local out = make.Shape.lathe(
		{ { 8.5, 0 }, { 13, -40 }, { 17, -62 } },
		{ sides = 20, open = true, colour = 0xFFF1C4, soft = 180 }
	)
	return { make.Craft.piece(out:Outward(), "Neon", { transparency = 0.93, tile = false }) }
end

-- What comes up where a kitten has stepped, 2 high.
local function sprout(kind: number): any
	return function(make: Any)
		local Shape = make.Shape
		local out = line(Shape, { { 0, 0, 0 }, { 0.1, 0.8, 0 }, { 0, 1.5, 0 } }, 0.13, 0x4FAE57, 4)
		local COAT = ({ 0xFF8FB0, 0xFFFFFF, 0x9C8CFF })[kind]
		for i = 0, 4 do
			local a = i / 5 * TAU
			out:Add(
				Shape.ball(Vector3.new(0.75, 0.3, 0.75), 1):Paint(COAT):Soft(180),
				math.cos(a) * 0.48,
				1.6,
				math.sin(a) * 0.48
			)
		end
		out:Add(Shape.ball(0.5, 1):Paint(0xFFC83D), 0, 1.72, 0)
		out:Add(Shape.ball(Vector3.new(1, 0.16, 0.45), 1):Paint(0x7CCB55):Turn(0, 30, 18), 0.45, 0.4, 0)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end
end

-- A seed on its parachute; many of them are always on the way.
local function seed(make: Any): Any
	local Shape = make.Shape
	local out = line(Shape, { { 0, -1, 0 }, { 0, 0.4, 0 } }, 0.07, 0xE8C48A, 3)
	out:Add(Shape.ball(Vector3.new(0.32, 0.6, 0.32), 1):Paint(0xB9773F), 0, -1.1, 0)
	for i = 0, 6 do
		local a = i / 7 * TAU
		out:Add(
			line(
				Shape,
				{ { 0, 0.4, 0 }, { math.cos(a) * 0.95, 1.15, math.sin(a) * 0.95 } },
				0.05,
				0xFFFFFF,
				3
			)
		)
		out:Add(Shape.ball(0.26, 1):Paint(0xFFFFFF), math.cos(a), 1.2, math.sin(a))
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

return {
	["bloom/petals1"] = petals(0, 4),
	["bloom/petals2"] = petals(5, 8),
	["bloom/veins"] = big(veins),
	["bloom/ear"] = big(ear),
	["bloom/moon"] = moon,
	["bloom/moss"] = big(moss),
	["bloom/brook"] = big(brook),
	["bloom/bridge"] = big(bridge),
	["bloom/vine"] = big(vine),
	["bloom/leaf"] = leaf,
	["bloom/crown"] = big(crown),
	["bloom/bell"] = bell,
	["bloom/tulip"] = tulip(false),
	["bloom/tulip_open"] = tulip(true),
	["bloom/daisy"] = daisy(false),
	["bloom/daisy_open"] = daisy(true),
	["bloom/poppy"] = poppy(false),
	["bloom/poppy_open"] = poppy(true),
	["bloom/toadstool1"] = toadstool(0xF0586E),
	["bloom/toadstool2"] = toadstool(0x5AA9E6),
	["bloom/acorn"] = big(acorn),
	["bloom/bee"] = bee(false),
	["bloom/bee_glad"] = bee(true),
	["bloom/wing"] = wing,
	["bloom/snail"] = snail,
	["bloom/pea"] = pea,
	["bloom/pod"] = pod,
	["bloom/can"] = can,
	["bloom/ferns"] = ferns,
	["bloom/tuft"] = tuft,
	["bloom/clover"] = clover,
	["bloom/pebbles"] = pebbles,
	["bloom/fallen"] = fallen,
	["bloom/ray"] = ray,
	["bloom/sprout1"] = sprout(1),
	["bloom/sprout2"] = sprout(2),
	["bloom/sprout3"] = sprout(3),
	["bloom/seed"] = seed,
}
