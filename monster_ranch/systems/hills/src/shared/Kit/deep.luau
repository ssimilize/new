--[[
	Burble's Hollow, to the end (shared/Deep has its numbers): the sea inside her, dry; its surface is the ceiling, and under a window in the sand it
	goes on for a hundred studs. What belongs to the room is made in the frame of the cave: +z is the way out, the floor at 0. Everything else stands
	on y = 0, front +z. Jelly has no ink: light, gloss, and the darker foot of Goo.
]]
local Deep = require(script.Parent.Parent.Deep)
local Skin = require(script.Parent.Parent.Skin)
local Goo = require(game:GetService("ReplicatedStorage").Systems.WorldJelly.Goo)

type Any = any

local big, line, disc, tidy = Skin.big, Skin.line, Skin.disc, Skin.tidy
local INK = 0x2A1838
local TAU = 2 * math.pi
local GLASS, ROOF, WALL = Deep.GLASS, Deep.ROOF, Deep.WALL + 1.6
local SEA, PALE, CORAL, PEARL = 0x4CCBE0, 0xA6EEF2, 0xFF7A3D, 0xFFE9DC

-- ─── The room ─────────────────────────────────────────

local function walls(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ROUND, STEPS = 72, 16
	local rows = {}
	for i = 0, STEPS do
		local t = i / STEPS
		rows[i] = {}
		for n = 0, ROUND - 1 do
			local a = n / ROUND * TAU
			-- A bowl that leans in a little on top, with soft bays.
			local far = WALL - 7 * t ^ 3 + 0.8 * math.sin(a * 6 + 1) * math.sin(t * math.pi)
			rows[i][n] = out:Vertex(math.cos(a) * far, -2 + (ROOF + 4) * t, math.sin(a) * far)
		end
	end
	for i = 0, STEPS - 1 do
		local t = (i + 0.5) / STEPS
		local tone = if t < 0.2
			then mix(0xFFC98A, 0x4FD0DA, t / 0.2)
			else mix(0x14A6D0, 0x7DF0EA, (t - 0.2) / 0.8)
		for n = 0, ROUND - 1 do
			local m = (n + 1) % ROUND
			out:Quad(rows[i][m], rows[i + 1][m], rows[i + 1][n], rows[i][n], tone, -1, 0)
		end
	end
	-- Far away in it: two ranges of reef, the nearer one darker, and what grows on them.
	local function range(low: number, high: number, wave: number, shift: number, colour: number)
		out:Split(function(x, y, z)
			local a = math.atan2(z, x)
			return low
				+ high * math.sin(a * wave + shift)
				+ high * 0.6 * math.sin(a * (wave * 2 + 1) + shift * 3)
				+ high * 0.5 * math.abs(math.sin(a * (wave * 4 + 1)))
				- y
		end, colour)
	end
	range(18, 3.2, 4, 1, 0x2BB4D6)
	range(10.5, 2.4, 6, 2.6, 0x1C97C6)
	out:Split(function(_, y)
		return 3.4 - y
	end, 0xFFE3B0)
	out:Add(Shape.ball(2, 1):Paint(0xFFE3B0), 0, -3, 40)
	return { make.Craft.piece(tidy(out):Calm(0.35), "SmoothPlastic", { tile = "plush" }) }
end

local function sand(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ROUND, RINGS = 72, 26
	local rows = {}
	for i = 0, RINGS do
		rows[i] = {}
		for n = 0, ROUND - 1 do
			-- Between the window and the wall.
			local a, t = n / ROUND * TAU, i / RINGS
			local x0, z0 = GLASS.x + math.cos(a) * GLASS.r, GLASS.z + math.sin(a) * GLASS.r
			local x1, z1 = math.cos(a) * (WALL + 0.6), math.sin(a) * (WALL + 0.6)
			local x, z = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t
			rows[i][n] = out:Vertex(x, Deep.height(x, z), z)
		end
	end
	for i = 0, RINGS - 1 do
		for n = 0, ROUND - 1 do
			local m = (n + 1) % ROUND
			out:Quad(rows[i][n], rows[i][m], rows[i + 1][m], rows[i + 1][n], 0xFFE3B0, -1, 0)
		end
	end
	if select(2, out:Top(5, 30)) == nil then
		out:Flip()
	end
	out:Paint(function(x, _, z)
		-- Light that has come through waves: a net, slightly brighter; in the troughs the sand is rose.
		local net = math.min(
			math.abs(math.sin(x * 0.21 + 1.3 * math.sin(z * 0.17))),
			math.abs(math.sin(z * 0.23 + 1.4 * math.sin(x * 0.15 + 1)))
		)
		local tone = mix(0xFFD080, 0xFF9F85, 0.5 + 0.5 * Skin.soft(x, z, 19, 4))
		tone = if net < 0.16 then mix(tone, 0xFFFBE0, 0.75) else tone
		local far = math.sqrt((x - GLASS.x) ^ 2 + (z - GLASS.z) ^ 2) - GLASS.r
		if far < 5 then
			tone = mix(0x7FE3DC, tone, math.clamp(far / 5, 0, 1))
		end
		return tone
	end)
	out:Add(Shape.ball(2, 1):Paint(0xFFE3B0), 0, -3, 40)
	return { make.Craft.piece(tidy(out):Calm(0.25), "SmoothPlastic", { tile = "plush" }) }
end

-- A porthole as large as a house: brass, with rivets, and the glass in it.
local function rim(make: Any): Any
	local Shape = make.Shape
	local ring = {}
	for i = 0, 35 do
		local a = i / 36 * TAU
		ring[i + 1] = { math.cos(a) * (GLASS.r + 0.6), GLASS.y + 0.1, math.sin(a) * (GLASS.r + 0.6) }
	end
	local out =
		Shape.tube(ring, 1.25, { closed = true, sides = 8, smooth = 1, colour = 0xF2B640, soft = 180 })
	for i = 0, 11 do
		local a = (i + 0.5) / 12 * TAU
		out:Add(
			Shape.ball(Vector3.new(1.3, 0.9, 1.3), 2):Paint(0xFFE08A):Soft(180),
			math.cos(a) * (GLASS.r + 0.6),
			GLASS.y + 1.35,
			math.sin(a) * (GLASS.r + 0.6)
		)
	end
	local pane = Shape.lathe(
		{ { 0, GLASS.y }, { GLASS.r, GLASS.y } },
		{ sides = 36, smooth = 1, open = true, colour = 0xC9F7FF, soft = 180 }
	)
	if select(2, pane:Top(3, 3)) == nil then
		pane:Flip()
	end
	-- Two long shines across it.
	for i, wide in { 1.7, 0.7 } do
		local shine = Shape.box(Vector3.new(wide, 0.04, 15 - i * 2), { colour = 0xFFFFFF }):Turn(0, 38, 0)
		pane:Add(shine, -4.6 - i * 1.6, GLASS.y + 0.06, -2.4 + i * 1.2)
	end
	return {
		make.Craft.piece(out:Move(GLASS.x, 0, GLASS.z), "SmoothPlastic", { reflectance = 0.12 }),
		make.Craft.piece(
			pane:Move(GLASS.x, 0, GLASS.z),
			"SmoothPlastic",
			{ transparency = 0.8, tile = false }
		),
	}
end

-- How wide the deep is at a height below 0.
local function wide(y: number): number
	local t = math.clamp(-y / GLASS.deep, 0, 1)
	return GLASS.r + 0.5 + 17 * math.sin(math.min(1, t * 1.5) * math.pi / 2)
end

local function shaft(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ROUND, STEPS = 40, 30
	local rows = {}
	for i = 0, STEPS do
		local y = -GLASS.deep * i / STEPS
		rows[i] = {}
		for n = 0, ROUND - 1 do
			local a = n / ROUND * TAU
			local rough = 1.6 * math.sin(a * 5 + i * 0.35) + 1.1 * math.sin(a * 9 - i * 0.6)
			-- Ledges, one over the other.
			local far = wide(y) + (rough - 1.8 * math.max(0, math.sin(i * 1.05 + a))) * math.min(1, i / 4)
			rows[i][n] = out:Vertex(GLASS.x + math.cos(a) * far, y, GLASS.z + math.sin(a) * far)
		end
	end
	for i = 0, STEPS - 1 do
		local t = i / STEPS
		for n = 0, ROUND - 1 do
			local m = (n + 1) % ROUND
			local tone = if t < 0.4
				then mix(0x4FD8E0, 0x1F86CC, t / 0.4)
				else mix(0x1F86CC, 0x3A3A9E, (t - 0.4) / 0.6)
			if math.sin(i * 1.05 + n / ROUND * TAU) > 0.55 then
				tone = mix(tone, 0x9BF3EE, 0.28) -- the top of a ledge catches the light
			end
			out:Quad(rows[i][n], rows[i][m], rows[i + 1][m], rows[i + 1][n], tone, 0.3, 0)
		end
	end
	local low = {}
	local middle = out:Vertex(GLASS.x, -GLASS.deep - 1, GLASS.z)
	for n = 0, ROUND - 1 do
		low[n] = rows[STEPS][n]
	end
	for n = 0, ROUND - 1 do
		out:Triangle(middle, low[n], low[(n + 1) % ROUND], 0x5A5AC0, -1, 0)
	end
	-- Inside it one looks at its inside: every face towards the axis.
	local a, b, c = out.f[1], out.f[2], out.f[3]
	local ux, uy, uz = out.x[b] - out.x[a], out.y[b] - out.y[a], out.z[b] - out.z[a]
	local vx, vy, vz = out.x[c] - out.x[a], out.y[c] - out.y[a], out.z[c] - out.z[a]
	local nx, nz = uy * vz - uz * vy, ux * vy - uy * vx
	if nx * (GLASS.x - out.x[a]) + nz * (GLASS.z - out.z[a]) < 0 then
		out:Flip()
	end
	out:Add(Shape.ball(2, 1):Paint(0x3A3A9E), GLASS.x, -GLASS.deep - 3, GLASS.z)
	return { make.Craft.piece(tidy(out):Calm(0.3), "SmoothPlastic", { tile = "plush" }) }
end

-- What shines down there: corals on the ledges, sea stars, a chain of small lamps to the bottom.
local function glow(make: Any): Any
	local Shape = make.Shape
	local stems, lights = Shape.new(), Shape.new()
	local TINT = { 0xFF9CC2, 0xFFE07A, 0x9BFFE4, 0xC9A0FF, 0xFFB26B }
	for i = 1, 26 do
		local y, a = -7 - i * 4, i * 2.4
		local far = wide(y) - 1.6
		local x, z = GLASS.x + math.cos(a) * far, GLASS.z + math.sin(a) * far
		local tint = TINT[i % 5 + 1]
		if i % 3 == 0 then
			lights:Add(
				Shape.slab(
					Shape.Outline.star(5, 2.2, 1.05, 0.5),
					0.7,
					{ puff = 0.4, rings = 1, colour = tint }
				)
					:Turn(-38, 0, 0)
					:Turn(0, math.deg(math.atan2(-math.cos(a), -math.sin(a))), 0),
				x,
				y,
				z
			)
		else
			for k = -1, 1 do
				local dx, dz =
					-math.cos(a) * (2.4 + math.abs(k)) - math.sin(a) * k * 2,
					-math.sin(a) * (2.4 + math.abs(k)) + math.cos(a) * k * 2
				local up = 3.4 - math.abs(k)
				stems:Add(line(Shape, {
					{ x, y, z },
					{ x + dx * 0.7, y + up * 0.4, z + dz * 0.7 },
					{ x + dx, y + up, z + dz },
				}, 0.55, CORAL, 5))
				lights:Add(
					Shape.ball(1.9 - math.abs(k) * 0.4, 1):Paint(tint):Soft(180),
					x + dx,
					y + up + 0.5,
					z + dz
				)
			end
		end
	end
	return { make.Craft.piece(stems, "SmoothPlastic"), make.Craft.piece(lights, "Neon") }
end

-- A toy ship somebody has sunk in the bath, asleep on her side; in her windows is light. 22 long, along x.
local function ship(make: Any): Any
	local Shape = make.Shape
	local hull = Shape.ball(Vector3.new(22, 11, 9), 4, 2.4):Paint(0xE8506E):Soft(180)
	hull:Split(function(_, y)
		return y - 1.2
	end, 0xFFF6EC)
	hull:Split(function(_, y)
		return 0.7 - math.abs(y - 1.4)
	end, 0xFFC83D)
	hull:Add(Shape.box(Vector3.new(8, 4.4, 5.6), { round = 1, steps = 2, colour = 0xFFF6EC }), -1.6, 7, 0)
	for i = 0, 1 do
		hull:Add(
			Shape.lathe(
				{ { 0, 5 }, { 1.4, 5 }, { 1.3, 0 }, { 0, 0 } },
				{ sides = 12, smooth = 1, colour = if i == 0 then 0xFFC83D else 0x55BDEB }
			),
			-3.2 + i * 3.4,
			8.6,
			0
		)
	end
	hull:Add(line(Shape, { { 7, 3, 0 }, { 7.4, 14, 0 } }, 0.35, 0xB9773F, 6))
	hull:Add(Shape.slab({ { 0, 0 }, { 5, 1.8 }, { 0, 3.6 } }, 0.3, { colour = 0xFF9CC2 }), 7.4, 10, 0)
	local lights = Shape.new()
	for _, side in { -1, 1 } do
		for i = -2, 2 do
			local x = i * 3.2
			local z = (hull:Front(x, -1) or 4) + 0.05
			lights:Add(
				disc(Shape, 1.7, 1.7, 0xFFE38A, 10):Move(x, -1, z):Turn(0, if side == 1 then 0 else 180, 0)
			)
		end
	end
	return {
		make.Craft.piece(hull, "SmoothPlastic", { reflectance = 0.04 }),
		make.Craft.piece(lights, "Neon"),
	}
end

-- ─── The one at the bottom ────────────────────────────────

-- A whale asleep on its back edge: seen from above, 40 long along x, one eye looks up. Its middle at 0, up +y.
local function whale(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local body = Shape.puff({
		{ 8, 0, 0, 13 },
		{ -2, 0, 0, 12 },
		{ -12, 1, 0, 7.5 },
		{ -19, 2.5, 0, 4 },
	}, { detail = 7, blend = 0.6, colour = 0x6F7BE8 }):Soft(180)
	body:Paint(function(_, y)
		return mix(0x5560D0, 0x8FA2FF, math.clamp((y + 6) / 18, 0, 1))
	end)
	body:Split(function(_, _, z)
		return z - 5
	end, 0xFFF1E2) -- its belly, to the side
	for i = -2, 2 do
		body:Split(function(x, _, z)
			return if z < 5 then -9 else 0.28 - math.abs(x - 6 - i * 2.6)
		end, 0xE3C9DD)
	end
	-- Its tail, a heart; two fins, one laid over its nose.
	for _, side in { -1, 1 } do
		body:Add(
			Shape.ball(Vector3.new(8, 2.6, 13), 3):Paint(0x5560D0):Soft(180):Turn(0, side * 34, 0),
			-25,
			3.6,
			side * 5
		)
	end
	body:Add(Shape.ball(Vector3.new(6, 2.2, 12), 3):Paint(0x5560D0):Soft(180):Turn(20, 28, 0), 5, 8, 11)
	body:Add(Shape.ball(Vector3.new(6, 2.2, 11), 3):Paint(0x5560D0):Soft(180):Turn(-20, -28, 0), 4, 6, -12)
	-- Freckles, and barnacles like buttons.
	for i = 0, 9 do
		local x, z = -8 + i * 2.1, -7 + 2.4 * math.sin(i * 2.1)
		local y = select(1, body:Top(x, z))
		if y then
			body:Add(
				Shape.ball(Vector3.new(1.5, 0.5, 1.5) * (0.7 + i % 3 * 0.3), 2):Paint(0xC9F7EE):Soft(180),
				x,
				y,
				z
			)
		end
	end
	return { make.Craft.piece(body, "SmoothPlastic", { reflectance = 0.04 }) }
end

-- Its eye, cheek and mouth from above; laid on the skin by hand. Up +y, the nose towards +x.
local function whaleFace(open: boolean): any
	return function(make: Any)
		local Shape = make.Shape
		local out = Shape.new()
		if open then
			out:Add(Shape.ball(Vector3.new(5, 1.5, 5.6), 3):Paint(0xFFFFFF):Soft(180), 0, 0, 0)
			out:Add(Shape.ball(Vector3.new(3.9, 1.2, 4.4), 3):Paint(INK):Soft(180), 0.2, 0.42, 0)
			out:Add(Shape.ball(Vector3.new(1.4, 0.5, 1.5), 2):Paint(0xFFFFFF), 0.9, 0.95, -0.9)
			out:Add(Shape.ball(Vector3.new(0.7, 0.4, 0.7), 1):Paint(0xFFFFFF), -0.5, 0.98, 0.9)
		else
			out:Add(line(Shape, { { 0.6, 0.6, -3 }, { -1, 0.9, 0 }, { 0.6, 0.6, 3 } }, 0.42, INK, 6))
			for i = -1, 1 do
				out:Add(line(Shape, { { -0.8, 0.85, i * 1.3 }, { -2.2, 0.7, i * 1.9 } }, 0.24, INK, 5))
			end
		end
		out:Add(Shape.ball(Vector3.new(4, 0.6, 3), 2):Paint(0xFF9CC2):Soft(180), 5.2, -0.3, 3.4)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end
end

-- ─── Above ───────────────────────────────────────────

-- The surface from below, 124 across, its middle at 0: a skin of light, a net of waves, and foam along the walls.
local function surface(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local ROUND, RINGS = 48, 15
	local rows = {}
	for i = 1, RINGS do
		rows[i] = {}
		for n = 0, ROUND - 1 do
			local a = n / ROUND * TAU
			local far = 62 * (i / RINGS) ^ 0.8
			local x, z = math.cos(a) * far, math.sin(a) * far
			rows[i][n] = out:Vertex(
				x,
				0.8 * math.sin(x * 0.2) * math.cos(z * 0.23) + 0.4 * math.sin(x * 0.47 + z * 0.3),
				z
			)
		end
	end
	local middle = out:Vertex(0, 0, 0)
	for n = 0, ROUND - 1 do
		local m = (n + 1) % ROUND
		out:Triangle(middle, rows[1][n], rows[1][m], 0xE9FFFF, -1, 0)
		for i = 1, RINGS - 1 do
			out:Quad(rows[i][m], rows[i][n], rows[i + 1][n], rows[i + 1][m], 0x7FE9F2, -1, 0)
		end
	end
	out:Paint(function(x, _, z)
		local net = math.min(
			math.abs(math.sin(x * 0.16 + 1.5 * math.sin(z * 0.13))),
			math.abs(math.sin(z * 0.18 + 1.6 * math.sin(x * 0.12 + 2)))
		)
		local far = math.sqrt(x * x + z * z) / 62
		-- There, in the middle, is the sun.
		local tone = mix(0xF6FFE8, 0x4FD3EA, math.clamp(far * 1.5 - 0.1, 0, 1))
		return if net < 0.2 then mix(tone, 0xFFFFFF, 0.8) else tone
	end)
	out:Add(Shape.ball(2, 1):Paint(0xFFFFFF), 0, 4, 0)
	return { make.Craft.piece(tidy(out):Calm(0.6), "SmoothPlastic", { tile = false }) }
end

-- A bath duck from below: it has no idea. 11 long; the water stands at y = 0.
local function duck(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(9, 6.4, 11.4), 4):Paint(0xFFD23E):Soft(180)
	out:Add(Shape.ball(Vector3.new(4, 2.6, 4), 2):Paint(0xFFD23E):Soft(180):Turn(-26, 0, 0), 0, 1.2, -5.8)
	out:Add(Shape.ball(6.4, 3):Paint(0xFFD23E):Soft(180), 0, 3.4, 4)
	out:Add(Shape.ball(Vector3.new(4, 1.5, 3.4), 2):Paint(0xFF7A3D):Soft(180), 0, 2.4, 7.6)
	for _, side in { -1, 1 } do
		out:Add(Shape.ball(Vector3.new(0.5, 1.2, 1.1), 2):Paint(INK), side * 2.7, 4.2, 5.6)
		out:Add(Shape.ball(Vector3.new(1.6, 3.4, 6), 2):Paint(0xFFE27A):Soft(180), side * 4.3, 0.6, -0.6)
	end
	-- A ring of foam where it swims.
	local ring = {}
	for i = 0, 17 do
		local a = i / 18 * TAU
		ring[i + 1] = { math.cos(a) * 5, 0.1, math.sin(a) * 6.2 }
	end
	out:Add(Shape.tube(ring, 0.55, { closed = true, sides = 5, smooth = 1, colour = 0xFFFFFF, soft = 180 }))
	-- Somebody has written a name under it: a heart.
	out:Add(Shape.slab(Shape.Outline.heart(2.2, 16), 0.3, { colour = 0xFF7FA6 }):Turn(90, 0, 0), 0, -3.2, 0)
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.05 }) }
end

-- One foot of it; the hip at 0, it hangs down. Front +z.
local function foot(make: Any): Any
	local Shape = make.Shape
	local out = line(Shape, { { 0, 0, 0 }, { 0, -1.6, 0.1 }, { 0, -2.8, 0 } }, 0.4, 0xFF7A3D, 6)
	for i = -1, 1 do
		out:Add(
			Shape.ball(Vector3.new(1.2, 0.5, 3), 2):Paint(0xFF7A3D):Soft(180):Turn(0, i * 26, 0),
			i * 0.7,
			-3,
			1.2
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

-- ─── Up there with a bubble ────────────────────────────────

-- A table of coral, 16 across, its top at 0; it grows out of the wall behind it (-z).
local function shelf(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.lathe({
		{ 0, 0 },
		{ 6.6, 0 },
		{ 8.2, 0.3 },
		{ 8.4, -0.7 },
		{ 5, -2.2 },
		{ 2.2, -4.4 },
		{ 0, -5 },
	}, {
		sides = 28,
		smooth = 2,
		colour = 0xFF9E86,
		soft = 180,
		wave = function(a: number, share: number)
			return 1 + 0.05 * math.sin(a * 7) * math.min(1, share * 3)
		end,
	})
	out:Paint(function(x, y, z)
		return if y > -0.1
			then mix(0xFFD9C2, 0xFFB69E, math.sqrt(x * x + z * z) / 8)
			else mix(0xE8607F, 0xFF9E86, math.clamp((y + 5) / 4, 0, 1))
	end)
	out:Add(Shape.tube({ { 0, -3, 0 }, { 0, -6.4, -5 }, { 0, -7.5, -13 } }, function(t)
		return 2.2 + 1.6 * t
	end, { sides = 9, smooth = 3, colour = 0xE8607F, soft = 180 }))
	-- A rim of small knobs, and two that hang from it.
	for i = 0, 13 do
		local a = i / 14 * TAU
		out:Add(
			Shape.ball(1.2 + i % 3 * 0.25, 2):Paint(PEARL):Soft(180),
			math.cos(a) * 8.2,
			0.2,
			math.sin(a) * 8.2
		)
	end
	for _, side in { -1, 1 } do
		out:Add(Goo.drip(Shape, 0.8, 4, CORAL), side * 5.2, -1.6, 2.4)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.04 }) }
end

-- A clam that blows bubbles, 9 across.
local function vent(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	local function half(colour: number): Any
		local one = Shape.lathe(
			{ { 0, 1.9 }, { 2.6, 1.6 }, { 4.4, 0.4 }, { 4.6, 0 }, { 3.8, 0.3 }, { 0, 1 } },
			{
				sides = 28,
				smooth = 1,
				colour = colour,
				soft = 180,
				wave = function(a: number, share: number)
					return 1 + 0.07 * math.abs(math.cos(a * 7)) * math.min(1, share * 2)
				end,
			}
		)
		return one
	end
	out:Add(half(0xC9A0FF):Turn(180, 0, 0), 0, 1.4, 0)
	out:Add(half(0xC9A0FF):Move(0, 0, 4):Turn(-62, 0, 0):Move(0, 1.6, -4), 0, 0, 0)
	out:Add(Shape.ball(Vector3.new(6.4, 1.6, 5.6), 3):Paint(0xFF9CC2):Soft(180), 0, 1.5, 0)
	for _, side in { -1, 1 } do
		out:Add(Shape.ball(Vector3.new(0.8, 1, 0.5), 2):Paint(INK), side * 1.1, 2.1, 2.3)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.05 }) }
end

-- 10 across; one stands in it, its bottom at 0.
local function bubble(make: Any): Any
	local Shape = make.Shape
	local skin = Shape.ball(10, 5):Paint(0xD6F9FF):Soft(180):Move(0, 5, 0)
	local shine = Shape.new()
	for _, p in { { 38, 30, 2.6, 1.2 }, { 24, 47, 1, 0.8 }, { -150, -20, 2, 0.6 } } do
		shine:Add(
			Shape.ball(Vector3.new(p[3], p[4], 0.3), 2)
				:Paint(0xFFFFFF)
				:Move(0, 0, 4.95)
				:Turn(-p[2], p[1], 0)
				:Move(0, 5, 0)
		)
	end
	return {
		make.Craft.piece(shine, "SmoothPlastic"),
		make.Craft.piece(skin, "SmoothPlastic", { transparency = 0.72, tile = false, reflectance = 0.1 }),
	}
end

-- A cup 9 across and 6 high.
local function cup(Shape: Any, colour: number, dots: number): Any
	local out = Shape.lathe({
		{ 0, 5 },
		{ 3.6, 5.1 },
		{ 4, 6.2 },
		{ 4.6, 6.2 },
		{ 4.4, 3 },
		{ 2.6, 0.9 },
		{ 2.4, 0 },
		{ 0, 0 },
	}, { sides = 18, smooth = 1, colour = colour, soft = 60 })
	out:Split(function(_, y)
		return 0.35 - math.abs(y - 5.3)
	end, 0xFFFFFF)
	out:Add(
		Shape.tube(
			{ { 4, 5, 0 }, { 6.4, 4.8, 0 }, { 6.4, 2.6, 0 }, { 3.7, 2.2, 0 } },
			0.55,
			{ sides = 7, smooth = 3, colour = colour, soft = 180 }
		)
	)
	for i = 0, 6 do
		local a = math.rad(200 + i * 23)
		out:Add(
			Shape.ball(Vector3.new(1, 1, 0.3), 1):Paint(dots):Turn(0, 90 - math.deg(a), 0),
			math.cos(a) * 4.3,
			2.6 + i % 2 * 1.3,
			-math.sin(a) * 4.3
		)
	end
	-- Foam for a blanket.
	for i = 0, 7 do
		local a = i / 8 * TAU
		out:Add(
			Shape.ball(2 + i % 3 * 0.4, 2):Paint(0xFFFFFF):Soft(180),
			math.cos(a) * 3,
			5.7,
			math.sin(a) * 3
		)
	end
	return out
end

local function sleeper(kind: number, awake: boolean): any
	return function(make: Any)
		local Shape = make.Shape
		local out = if kind == 1 then cup(Shape, 0xFFB3D1, 0xFFF1B8) else cup(Shape, 0xB9F29A, 0xFF9CC2)
		local skin = if kind == 1 then SEA else 0xD8C7F2
		local up = if awake then 1.4 else 0
		local head = Shape.ball(Vector3.new(6, 4.8, 5), 4):Paint(skin):Soft(180)
		head:Split(function(_, y, z)
			return if z < 0 then -9 else -0.7 - y
		end, if kind == 1 then PALE else 0xFFFFFF)
		local plain = head:Clone()
		for _, side in { -1, 1 } do
			if kind == 1 then
				for i = -1, 1 do
					local lift = if awake then 1.5 else 0.2
					head:Add(line(Shape, {
						{ side * 2.6, i * 0.8, -0.2 },
						{ side * 3.8, i * 1.3 + lift * 0.6, -0.4 },
						{ side * 4.8, i * 1.9 + lift, -0.4 },
					}, 0.36, CORAL, 4))
					head:Add(Shape.ball(0.95, 1):Paint(PEARL), side * 4.8, i * 1.9 + lift, -0.4)
				end
			else
				head:Add(Shape.ball(Vector3.new(1.1, 1.3, 0.8), 2):Paint(skin):Soft(180), side * 2.3, 2, 0)
				for i = -1, 1 do -- whiskers
					head:Add(
						line(
							Shape,
							{ { side * 1.4, -0.9 + i * 0.2, 2.3 }, { side * 3.4, -0.9 + i * 0.5, 2.1 } },
							0.06,
							INK,
							3
						)
					)
				end
			end
			-- A paw over the edge, or both in the air.
			head:Add(
				Shape.ball(Vector3.new(1.5, 1.7, 1.4), 2):Paint(skin):Soft(180),
				side * (if awake then 4.1 else 2.9),
				if awake then 1.2 else -2.2,
				if awake then 1.4 else 3.1
			)
			local x, y = side * 1.35, 0.15
			local z = (plain:Front(x, y) or 2.3) + 0.04
			if awake then
				head:Add(Shape.ball(Vector3.new(1.05, 1.35, 0.4), 2):Paint(INK):Soft(180), x, y, z)
				head:Add(
					Shape.ball(Vector3.new(0.42, 0.46, 0.16), 1):Paint(0xFFFFFF),
					x - 0.16,
					y + 0.3,
					z + 0.2
				)
			else
				head:Add(
					line(
						Shape,
						{ { x - 0.5, y + 0.05, z }, { x, y - 0.25, z + 0.05 }, { x + 0.5, y + 0.05, z } },
						0.12,
						INK,
						4
					)
				)
			end
			head:Add(
				disc(Shape, 1, 0.6, 0xFF7FA6, 10),
				side * 2.05,
				-0.7,
				(plain:Front(side * 2.05, -0.7) or 1.9) + 0.06
			)
		end
		local z = (plain:Front(0, -0.8) or 2.4) + 0.06
		if kind == 2 then
			head:Add(Shape.ball(Vector3.new(0.8, 0.5, 0.4), 2):Paint(INK):Soft(180), 0, -0.3, z)
		end
		if awake then
			head:Add(disc(Shape, 1.3, 1.1, 0x8E2348, 14), 0, -1.15, z)
			head:Add(disc(Shape, 0.8, 0.5, 0xFF7FA6, 10), 0, -1.4, z + 0.04)
		else
			head:Add(Shape.ball(Vector3.new(0.4, 0.4, 0.2), 1):Paint(INK), 0, -1, z)
		end
		out:Add(head:Turn(0, 0, if awake then 0 else -9), 0, 7.4 + up, 0.6)
		return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.04 }) }
	end
end

-- ─── The one who lives here ────────────────────────────────

-- Pip the hermit crab: lives in a tea cup, and keeps the window clean. 5 high, front +z.
local function crab(glad: boolean): any
	return function(make: Any)
		local Shape = make.Shape
		local RED = 0xFF6B57
		local out = Shape.ball(Vector3.new(4, 2.9, 3.4), 4):Paint(RED):Soft(180):Move(0, 2, 0.9)
		out:Split(function(_, y)
			return 1.5 - y
		end, 0xFFC2A3)
		local plain = out:Clone()
		-- The cup on its back, upside down, with a chip in it.
		local house = Shape.lathe(
			{ { 0, 3.4 }, { 1.4, 3.4 }, { 1.5, 2.9 }, { 2.5, 1.9 }, { 2.7, -0.4 }, { 2.3, -0.4 }, { 0, 0.4 } },
			{ sides = 18, smooth = 1, colour = 0xFFF6EC, soft = 60 }
		)
		house:Split(function(_, y)
			return 0.32 - math.abs(y - 1)
		end, 0x55BDEB)
		for i = 0, 6 do -- painted by hand, a flower and a dot in turn
			local a = i / 7 * TAU
			local wide = if i % 2 == 0 then 1.1 else 0.5
			house:Add(
				Shape.ball(Vector3.new(wide, wide, 0.3), 1)
					:Paint(if i % 2 == 0 then 0xFF7FA6 else 0xF2B021)
					:Turn(0, math.deg(a), 0),
				math.sin(a) * 2.6,
				0.1,
				math.cos(a) * 2.6
			)
		end
		house:Add(
			Shape.tube(
				{ { 2.5, 1.6, 0 }, { 3.9, 1.5, 0 }, { 3.9, 0.2, 0 }, { 2.6, 0.1, 0 } },
				0.34,
				{ sides = 6, smooth = 2, colour = 0xFFF6EC }
			)
		)
		out:Add(house:Turn(-24, 20, 0), 0, 2.9, -0.9)
		for _, side in { -1, 1 } do
			for i = 0, 2 do
				out:Add(line(Shape, {
					{ side * 1.5, 1.4, 1.3 - i * 0.9 },
					{ side * 2.8, 1.7, 1.5 - i * 1.2 },
					{ side * 3.3, 0, 1.6 - i * 1.4 },
				}, 0.27, RED, 5))
			end
			-- Eyes on stalks.
			out:Add(line(Shape, { { side * 0.7, 2.9, 1.6 }, { side * 0.85, 4, 1.9 } }, 0.22, RED, 6))
			out:Add(Shape.ball(1.25, 3):Paint(0xFFFFFF):Soft(180), side * 0.9, 4.3, 2)
			if glad then
				out:Add(line(Shape, {
					{ side * 0.9 - 0.34, 4.2, 2.6 },
					{ side * 0.9, 4.55, 2.66 },
					{ side * 0.9 + 0.34, 4.2, 2.6 },
				}, 0.1, INK, 4))
			else
				out:Add(
					Shape.ball(Vector3.new(0.74, 0.84, 0.4), 2):Paint(INK):Soft(180),
					side * 0.86,
					4.3,
					2.5
				)
				out:Add(Shape.ball(0.28, 1):Paint(0xFFFFFF), side * 0.86 - 0.12, 4.5, 2.7)
			end
			out:Add(
				disc(Shape, 0.7, 0.4, 0xFF9CC2, 10),
				side * 1.3,
				1.9,
				(plain:Front(side * 1.3, 1.9) or 2.2) + 0.05
			)
			-- Claws: one holds the sponge, the other one is for greeting.
			local lift = if glad then 2.4 else if side == 1 then 0 else 0.6
			out:Add(
				line(Shape, { { side * 1.7, 1.9, 1.7 }, { side * 2.7, 2.1 + lift * 0.5, 2.5 } }, 0.34, RED, 6)
			)
			for i = 0, 1 do
				out:Add(
					Shape.ball(Vector3.new(0.85, 1.7, 0.8), 2)
						:Paint(RED)
						:Soft(180)
						:Turn(0, 0, (i * 2 - 1) * -24),
					side * 2.8 + (i - 0.5) * 0.8,
					2.7 + lift,
					2.8
				)
			end
		end
		out:Add(line(Shape, { { -0.35, 1.7, 2.62 }, { 0, 1.5, 2.66 }, { 0.35, 1.7, 2.62 } }, 0.09, INK, 4))
		return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.05 }) }
	end
end

local function sponge(make: Any): Any
	local Shape = make.Shape
	local out = Shape.box(Vector3.new(2.6, 0.9, 1.8), { round = 0.35, steps = 2, colour = 0xFFE07A })
		:Move(0, 0.45, 0)
	for i = 0, 7 do
		local a = i / 8 * TAU
		out:Add(
			Shape.ball(0.7 + i % 3 * 0.25, 1):Paint(0xFFFFFF):Soft(180),
			math.cos(a) * 1.4,
			0.2,
			math.sin(a) * 1.1
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

-- ─── What stands about ───────────────────────────────────

local function kelp(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for i = -1, 1 do
		local high = 21 - math.abs(i) * 6
		local points = {}
		for n = 0, 6 do
			points[n + 1] = { i * 2.6 + math.sin(n * 1.1 + i) * 1.2, high * n / 6, i * 0.8 }
		end
		out:Add(Shape.tube(points, function(t)
			return 0.6 - 0.35 * t
		end, { sides = 5, smooth = 2, colour = 0x2FA57A, soft = 180 }))
		for n = 1, 5 do
			local side = if n % 2 == 0 then 1 else -1
			local p = points[n + 1]
			local leaf = Shape.ball(Vector3.new(4.6 - n * 0.35, 1.7, 0.5), 2)
				:Paint(if (n + i) % 2 == 0 then 0x5CD08A else 0x38B98C)
				:Soft(180)
			out:Add(leaf:Turn(0, 0, side * 32), p[1] + side * 2, p[2] + 1, p[3])
			if n % 2 == 1 then
				out:Add(Shape.ball(1.1, 1):Paint(0xFFE07A):Soft(180), p[1] - side * 0.7, p[2], p[3] + 0.4)
			end
		end
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.03 }) }
end

-- Coral like a tree in winter, with pearls.
local function fan(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	local function grow(x: number, y: number, z: number, angle: number, long: number, left: number)
		local a = math.rad(angle)
		local tx, ty = x + math.sin(a) * long, y + math.cos(a) * long
		out:Add(
			Shape.tube(
				{ { x, y, z }, { (x + tx) / 2 + math.cos(a) * long * 0.08, (y + ty) / 2, z }, { tx, ty, z } },
				function(t)
					return long * (0.13 - 0.03 * t)
				end,
				{ sides = 6, smooth = 1, colour = if left % 2 == 0 then 0xFF6FA0 else 0xFF8DB4, soft = 180 }
			)
		)
		if left == 0 then
			out:Add(Shape.ball(long * 0.42, 2):Paint(PEARL):Soft(180), tx, ty, z)
			return
		end
		grow(tx, ty, z + 0.3, angle - 27, long * 0.76, left - 1)
		grow(tx, ty, z - 0.3, angle + 25, long * 0.72, left - 1)
	end
	grow(0, -0.6, 0, -4, 4.4, 3)
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.04 }) }
end

local function anemone(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 2.4 }, { 1.8, 2.2 }, { 2.2, 1.2 }, { 2.7, 0 }, { 0, -0.2 } },
		{ sides = 16, smooth = 2, colour = 0x9A6BFF, soft = 180 }
	)
	for i = 0, 12 do
		local a = i * 2.4
		local far = 0.35 + 1.5 * math.sqrt(i / 12)
		local x, z = math.cos(a), math.sin(a)
		out:Add(line(Shape, {
			{ x * far * 0.8, 2, z * far * 0.8 },
			{ x * far * 1.2, 3.6, z * far * 1.2 },
			{ x * far * 1.7, 4.8 - far * 0.6, z * far * 1.7 },
		}, 0.34, 0xC9A0FF, 5))
		out:Add(Shape.ball(0.95, 1):Paint(0xFFE9A0):Soft(180), x * far * 1.7, 5 - far * 0.6, z * far * 1.7)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.04 }) }
end

local function star(make: Any): Any
	local Shape = make.Shape
	local out =
		Shape.slab(Shape.Outline.star(5, 3.4, 1.6, 0.6), 0.9, { puff = 0.8, rings = 2, colour = 0xFFB04F })
			:Soft(180)
			:Turn(-90, 0, 0)
			:Move(0, 0.7, 0)
	for i = 0, 4 do
		local a = i / 5 * TAU + math.pi / 2
		for n = 1, 2 do
			local x, z = math.cos(a) * n * 1.1, -math.sin(a) * n * 1.1
			local y = select(1, out:Top(x, z))
			if y then
				out:Add(Shape.ball(0.5 - n * 0.06, 1):Paint(0xFFE9C2), x, y, z)
			end
		end
	end
	for _, side in { -1, 1 } do
		local y = (select(1, out:Top(side * 0.5, 0.5)) or 1.4) + 0.03
		out:Add(line(Shape, {
			{ side * 0.5 - 0.25, y, 0.35 },
			{ side * 0.5, y + 0.04, 0.6 },
			{ side * 0.5 + 0.25, y, 0.35 },
		}, 0.09, INK, 4))
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.04 }) }
end

-- A snail shell nobody lives in: turned, 6 long.
local function shell(make: Any): Any
	local Shape = make.Shape
	local points = {}
	for i = 0, 26 do
		local t = i / 26
		local a, far = t * TAU * 2.6, 0.2 + 1.7 * t
		points[i + 1] = { math.cos(a) * far, math.sin(a) * far + 1.9, 2.6 - 3.4 * t }
	end
	local out = Shape.tube(points, function(t)
		return 0.35 + 1.05 * t
	end, { sides = 8, smooth = 1, colour = 0xFFD9E6, soft = 180 })
	out:Paint(function(_, _, z)
		return if math.sin(z * 4.2) > 0.2 then 0xFFB3C9 else 0xFFF1E6
	end)
	return { make.Craft.piece(out:Turn(0, 60, 0), "SmoothPlastic", { reflectance = 0.06 }) }
end

-- Built last summer, still inhabited: there is light in it. 10 across.
local function castle(make: Any): Any
	local Shape = make.Shape
	local SAND, LOW = 0xFFE0A3, 0xF2C27E
	local out = Shape.lathe(
		{ { 0, 1.2 }, { 5, 1 }, { 6, -0.4 }, { 0, -0.6 } },
		{ sides = 18, smooth = 1, colour = LOW, soft = 180 }
	)
	local lights = Shape.new()
	for i, p in { { 0, -0.6, 2.1, 7.4 }, { -3, 1.2, 1.5, 4.4 }, { 3, 1.4, 1.5, 5.2 } } do
		out:Add(
			Shape.lathe({
				{ 0, p[4] },
				{ p[3] * 1.12, p[4] },
				{ p[3] * 1.12, p[4] - 0.7 },
				{ p[3], p[4] - 0.9 },
				{ p[3] * 1.08, 0.6 },
				{ 0, 0.6 },
			}, { sides = 14, colour = SAND }),
			p[1],
			0,
			p[2]
		)
		for k = 0, 4 do
			local a = k / 5 * TAU
			out:Add(
				Shape.box(Vector3.new(0.8, 0.8, 0.8), { colour = SAND }):Turn(0, -math.deg(a), 0),
				p[1] + math.cos(a) * p[3] * 0.85,
				p[4] + 0.3,
				p[2] + math.sin(a) * p[3] * 0.85
			)
		end
		lights:Add(disc(Shape, 0.9, 1.2, 0xFFE38A, 10), p[1], p[4] - 2, p[2] + p[3] * 1.06)
		if i == 1 then
			out:Add(line(Shape, { { 0, p[4], -0.6 }, { 0, p[4] + 4, -0.6 } }, 0.14, 0xB9773F, 5))
			out:Add(
				Shape.slab({ { 0, 0 }, { 2.4, 0.8 }, { 0, 1.6 } }, 0.14, { colour = 0xFF6B7D }),
				0.1,
				p[4] + 2.3,
				-0.6
			)
		end
	end
	lights:Add(disc(Shape, 1.7, 2.3, 0xFFC46B, 14), 0, 1.7, 1.75)
	return { make.Craft.piece(tidy(out), "SmoothPlastic"), make.Craft.piece(lights, "Neon") }
end

-- A beam of sun, 44 long, hangs from 0.
local function ray(make: Any): Any
	local out = make.Shape.lathe(
		{ { 2.6, 0 }, { 7, -44 } },
		{ sides = 14, open = true, colour = 0xFFFBE0, soft = 180 }
	)
	return { make.Craft.piece(out:Outward(), "Neon", { transparency = 0.93, tile = false }) }
end

-- A tea pot somebody has lost, up to its belly in the sand. It takes itself for a whale. Spout +x, its tip at 9.6, 7.6.
local function pot(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.lathe({
		{ 0, 8 },
		{ 1.6, 7.9 },
		{ 2.8, 7.2 },
		{ 3, 6.8 },
		{ 5.4, 5.2 },
		{ 6.5, 2.2 },
		{ 6, -1 },
		{ 4, -2.6 },
	}, { sides = 24, smooth = 2, open = true, colour = 0x3F7FE0, soft = 180 })
	out:Paint(function(x, y, z)
		if y > 6.75 then
			return if y > 7.5 then 0xF2B021 else 0xFFF6EC
		elseif y > 6.2 then
			return 0xF2B021
		elseif y < 1.5 + 0.5 * math.sin(math.atan2(z, x) * 6) then
			return 0xFFF6EC -- its belly
		end
		return mix(0x3F7FE0, 0x7CC4FF, math.clamp((y - 2) / 4, 0, 1))
	end)
	out:Add(Shape.ball(1.7, 3):Paint(PEARL):Soft(180), 0, 8.8, 0)
	out:Add(Shape.tube({ { 5, 1, 0 }, { 8, 2.4, 0 }, { 8.6, 5, 0 }, { 9.7, 7.5, 0 } }, function(t)
		return 1.7 - 0.85 * t
	end, { sides = 10, smooth = 3, colour = 0x5AA2F0, soft = 180 }))
	local lip = {}
	for i = 0, 9 do
		lip[i + 1] = { math.cos(i / 10 * TAU) * 0.95, 0, math.sin(i / 10 * TAU) * 0.95 }
	end
	out:Add(
		Shape.tube(lip, 0.3, { closed = true, sides = 5, smooth = 1, colour = 0xF2B021 }):Turn(0, 0, -24),
		9.7,
		7.6,
		0
	)
	-- The handle: a tail, quite clearly.
	out:Add(
		Shape.tube(
			{ { -5.4, 4.4, 0 }, { -8.4, 5.6, 0 }, { -9.8, 3.4, 0 }, { -8.2, 0.6, 0 }, { -5.8, 0.2, 0 } },
			0.75,
			{ sides = 8, smooth = 3, colour = 0x3F7FE0, soft = 180 }
		)
	)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(3.4, 0.7, 2), 2):Paint(0x7CC4FF):Soft(180):Turn(0, side * 28, 34),
			-10.6,
			5.6,
			side * 1.3
		)
		-- Eyes shut, content; a cheek; daisies on its back.
		local pts = {}
		for i = 0, 4 do
			local a = 0.5 + side * (0.55 + (i - 2) * 0.09)
			pts[i + 1] =
				{ math.cos(a - 0.5) * 6.55, 3.4 - 0.5 * math.sin(i / 4 * math.pi), math.sin(a - 0.5) * 6.55 }
		end
		out:Add(Shape.tube(pts, 0.2, { sides = 5, smooth = 1, colour = INK }))
		out:Add(Shape.ball(Vector3.new(0.5, 0.9, 1.3), 2):Paint(0xFF8FB4):Soft(180), 4.6, 2.2, side * 4.5)
	end
	for i = 0, 4 do
		local a = (110 + i * 35) / 360 * TAU
		for k = 0, 4 do
			local w = k / 5 * TAU
			out:Add(
				Shape.ball(0.62, 1):Paint(0xFFFFFF),
				math.cos(a) * 5.75 - math.sin(a) * math.cos(w) * 0.6,
				4.6 + math.sin(w) * 0.6,
				math.sin(a) * 5.75 + math.cos(a) * math.cos(w) * 0.6
			)
		end
		out:Add(Shape.ball(0.7, 1):Paint(0xF2B021), math.cos(a) * 5.9, 4.6, math.sin(a) * 5.9)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.06 }) }
end

-- One of the shoal, 2.6 long, nose +z.
local function fish(colour: number, stripe: number): any
	return function(make: Any)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(0.9, 1.6, 2.2), 2)
			:Paint(function(_, y, z)
				return if math.abs(z - 0.1) < 0.28 then stripe elseif y < -0.35 then 0xFFF6EC else colour
			end)
			:Soft(180)
		out:Add(Shape.ball(Vector3.new(0.25, 1.4, 0.8), 1):Paint(stripe), 0, 0.1, -1.35)
		out:Add(Shape.ball(Vector3.new(0.2, 0.7, 1), 1):Paint(stripe), 0, 0.85, -0.1)
		for _, side in { -1, 1 } do
			out:Add(Shape.ball(Vector3.new(0.2, 0.5, 0.46), 2):Paint(0xFFFFFF), side * 0.31, 0.2, 0.62)
			out:Add(Shape.ball(Vector3.new(0.14, 0.32, 0.28), 2):Paint(INK), side * 0.38, 0.2, 0.68)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end
end

-- A jelly that glows, 5 across; for the deep.
local function medusa(make: Any): Any
	local Shape = make.Shape
	local bell = Shape.lathe(
		{ { 0, 2.4 }, { 1.6, 2 }, { 2.5, 0.6 }, { 2.3, 0 }, { 0, 0.4 } },
		{ sides = 16, smooth = 2, colour = 0xFFB3E6, soft = 180 }
	)
	local out = Shape.new()
	for i = 0, 5 do
		local a = i / 6 * TAU
		local x, z = math.cos(a) * 1.5, math.sin(a) * 1.5
		out:Add(
			line(
				Shape,
				{ { x, 0.3, z }, { x * 1.2, -1.6, z * 0.9 }, { x * 0.9, -4 - i % 2, z * 1.1 } },
				0.2,
				0xF4D8FF,
				4
			)
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic"), make.Craft.piece(bell, "Neon", { transparency = 0.15 }) }
end

return {
	["burble/walls"] = big(walls),
	["burble/sand"] = big(sand),
	["burble/rim"] = big(rim),
	["burble/shaft"] = big(shaft),
	["burble/glow"] = big(glow),
	["burble/ship"] = ship,
	["burble/whale"] = big(whale),
	["burble/whale_shut"] = whaleFace(false),
	["burble/whale_open"] = whaleFace(true),
	["burble/surface"] = big(surface),
	["burble/duck"] = duck,
	["burble/pot"] = pot,
	["burble/fish1"] = fish(0xFFB02E, 0xFFFFFF),
	["burble/fish2"] = fish(0xFF6FA5, 0xFFE27A),
	["burble/fish3"] = fish(0x5E6BFF, 0x8FF3FF),
	["burble/foot"] = foot,
	["burble/shelf"] = shelf,
	["burble/vent"] = vent,
	["burble/bubble"] = bubble,
	["burble/pup"] = sleeper(1, false),
	["burble/pup_awake"] = sleeper(1, true),
	["burble/seal"] = sleeper(2, false),
	["burble/seal_awake"] = sleeper(2, true),
	["burble/crab"] = crab(false),
	["burble/crab_glad"] = crab(true),
	["burble/sponge"] = sponge,
	["burble/kelp"] = kelp,
	["burble/fan"] = fan,
	["burble/anemone"] = anemone,
	["burble/star"] = star,
	["burble/shell"] = shell,
	["burble/castle"] = castle,
	["burble/ray"] = ray,
	["burble/medusa"] = medusa,
}
