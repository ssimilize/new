-- Who came to see it: fans with light sticks. They stand on 0 and face +z.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Lux = require(script.Parent.Parent.Lux)

-- 7 studs tall: one round body, arms up, a light stick in one paw. ears = what grows on its head.
local function fan(colour: number, light: number, stick: number?, ears: string, options: any): any
	return function(make)
		local Shape = make.Shape
		local body = Shape.lathe(
			{ { 0, 0 }, { 1.7, 0.05 }, { 2.35, 1 }, { 2.4, 2.4 }, { 2.05, 4 }, { 1.3, 5.2 }, { 0, 5.7 } },
			{
				sides = 16,
				smooth = 2,
				colour = colour,
			}
		)
		body:Add(
			Lux.cull(Shape.ball(Vector3.new(3.1, 2.5, 1.6), 4):Paint(light), function(_, _, z)
				return z < 0
			end),
			0,
			1.35,
			1.7
		)
		Lux.body(body, { rim = 0.8, calm = 0.85 })
		local more = Shape.new()
		Lux.face(Shape, body, more, {
			size = 1.05,
			apart = 0.86,
			y = 3.75,
			mouth = options.mouth or "sing",
			eyes = options.eyes,
			wide = 1.05,
			low = 0.85,
			iris = options.iris,
			points = 16,
		})
		for side = -1, 1, 2 do
			more:Add(
				Shape.tube(
					{ { side * 2, 2.8, 0.2 }, { side * 3.1, 4, 0.7 }, { side * 3.15, 5.4, 0.9 } },
					function(t)
						return 0.62 - 0.08 * t
					end,
					{ sides = 8, smooth = 2, colour = colour }
				)
					:Calm(0.85)
			)
			more:Add(Shape.ball(Vector3.new(1.9, 1.3, 1.9), 2):Paint(colour):Calm(0.85), side * 1.1, 0.3, 0.9)
			if ears == "cat" then
				local ear = Shape.lathe(
					{ { 0.95, 0 }, { 0.6, 0.9 }, { 0.14, 1.75 }, { 0, 1.85 } },
					{ sides = 10, smooth = 1, colour = colour }
				)
				more:Add(ear:Turn(0, 0, -side * 22):Calm(0.85), side * 1.3, 4.7, 0)
			elseif ears == "bear" then
				more:Add(
					Shape.ball(Vector3.new(1.5, 1.5, 0.9), 3):Paint(colour):Calm(0.85),
					side * 1.45,
					5.2,
					0
				)
			else
				local ear = Shape.tube(
					{ { side * 0.7, 5, 0 }, { side * 1, 6.7, 0 }, { side * 1.5, 8.2, 0.2 } },
					function(t)
						return 0.5 + 0.18 * math.sin(t * math.pi)
					end,
					{ sides = 8, smooth = 2, colour = colour }
				)
				more:Add(ear:Calm(0.85))
			end
		end
		local lamp
		if stick then
			lamp = Lux.neon(
				Shape,
				{ { 3.2, 6.2, 1 }, { 3.5, 10.4, 1.1 } },
				0.46,
				{ colour = stick, sides = 8 }
			)
			more:Add(
				Shape.tube({ { 3.05, 4.8, 0.95 }, { 3.2, 6.2, 1 } }, 0.36, { sides = 6, colour = 0xF3ECFF })
			)
		end
		return Lux.with(make, body, lamp, more)
	end
end

-- A stand full of small ones, 90 wide: heads in four rows. The light sticks are a thing of their own, so that a wave can
-- run through them. Origin in the middle of the front edge.
local COATS = { 0xFF7AC0, 0x54C8FF, 0xB08CFF, 0xFFD36E, 0x6EE6B4 }
local STICKS = { Lux.CYAN, Lux.PINK, Lux.GOLD, Lux.PURPLE }
local function seats(fn: (number, number, number, number) -> ())
	for row = 0, 3 do
		local count = 8 + row
		for i = 1, count do
			local a = ((i - 0.5) / count - 0.5) * 1.5
			local r = 46 + row * 9
			fn(math.sin(a) * r, row * 5.4, 46 - math.cos(a) * r, row * 11 + i)
		end
	end
end

-- One light stick, 40 long, for the hands of nobody: they stand around the way.
local function stick(colour: number): any
	return {
		make = function(make)
			local Shape = make.Shape
			local body = Shape.lathe({
				{ 0, 0 },
				{ 2, 0.2 },
				{ 2.4, 1.6 },
				{ 2.1, 3 },
				{ 2.1, 11 },
				{ 3.4, 12.4 },
				{ 3.4, 14 },
				{ 0, 14 },
			}, { sides = 12, colour = 0xEDE4FF })
			Lux.body(body, { rim = 0.8 })
			local light = Lux.neon(
				Shape,
				{ { 0, 15, 0 }, { 0, 38, 0 } },
				2.7,
				{ colour = colour, sides = 12, out = Lux.outward, core = 0.32 }
			)
			return Lux.with(make, body, light)
		end,
	}
end

return Far.Recipes({
	["neon/stand"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			-- Steps above, one round belly below: { from the middle of the bend, height }.
			local PROFILE = {
				{ 40.5, -3.4 },
				{ 40.5, 1.8 },
				{ 50, 2.4 },
				{ 50, 7.4 },
				{ 59, 7.8 },
				{ 59, 12.8 },
				{ 68, 13.2 },
				{ 68, 18.2 },
				{ 78, 18.6 },
				{ 80, 15 },
				{ 74, 2 },
				{ 62, -7 },
				{ 49, -8.6 },
			}
			local body, SLICES, n = Shape.new(), 11, #PROFILE
			local skin, ends = Shape.Colour.of(Lux.BODY), {}
			local before
			for k = 0, SLICES do
				local a = (k / SLICES - 0.5) * 1.72
				local ring = {}
				for i, p in PROFILE do
					ring[i] = body:Vertex(math.sin(a) * p[1], p[2], 46 - math.cos(a) * p[1])
				end
				if before then
					for i = 1, n do
						local q = i % n + 1
						body:Triangle(before[i], ring[q], ring[i], skin, 0.6, 0)
						body:Triangle(before[i], before[q], ring[q], skin, 0.6, 0)
					end
				end
				if k == 0 or k == SLICES then
					ends[#ends + 1] = ring
				end
				before = ring
			end
			for side, ring in ends do
				-- The two ends are closed fan by fan from the belly.
				for i = 1, n - 1 do
					local a, b, c = ring[n], ring[i], ring[i + 1]
					if i + 1 < n then
						if side == 1 then
							b, c = c, b
						end
						body:Triangle(a, b, c, skin, 0.6, 0)
					end
				end
			end
			body:Outward()
			Lux.body(body, { calm = 0.4 })
			local eyes = Shape.new()
			seats(function(x, y, z, n)
				local colour = COATS[(n * 3 + n // 4) % #COATS + 1]
				-- Nobody sees the back of their heads.
				local head = Lux.cull(Shape.ball(Vector3.new(6, 6.4, 5.4), 2):Paint(colour), function(_, y, z)
					return z < -1.3 or (z < 0 and y < -1)
				end)
				for side = -1, 1, 2 do
					head:Add(
						Shape.lathe({ { 1.3, 0 }, { 0, 2.6 } }, { sides = 4, colour = colour })
							:Turn(0, 0, -side * 24),
						side * 1.8,
						2.2,
						0
					)
					head:Add(Lux.disc(Shape, 1.1, 1.5, Lux.INK, 8), side * 1.25, 0.5, 2.75)
				end
				head:Add(Lux.disc(Shape, 1.5, 1.3, Lux.MOUTH, 8), 0, -1, 2.72)
				local a = math.atan2(-x, 46 - z)
				eyes:Add(head:Calm(0.5), CFrame.new(x, y + 5, z) * CFrame.Angles(0, a, 0))
			end)
			body:Add(eyes)
			local rim = {}
			for k = 0, 16 do
				local a = (k / 16 - 0.5) * 1.66
				rim[k + 1] = { math.sin(a) * 40.2, -1, 46 - math.cos(a) * 40.2 }
			end
			local light = Lux.neon(Shape, rim, 0.8, { colour = Lux.PINK, sides = 6, smooth = 1 })
			return Lux.with(make, body, light)
		end,
	},
	["neon/stand_sticks"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local light = Shape.new()
			seats(function(x, y, z, n)
				local colour = STICKS[(n * 7 + n // 3) % #STICKS + 1]
				local lean = ((n * 5) % 7 - 3) * 0.35
				light:Add(
					Lux.neon(
						Shape,
						{ { 0, 0, 0 }, { lean, 6.4, 0.4 } },
						0.62,
						{ colour = colour, sides = 5, cap = "flat" }
					),
					x + 3,
					y + 7.4,
					z + 1.4
				)
			end)
			return { make.Craft.piece(light, "Neon", { light = true }) }
		end,
	},
	["neon/stick_pink"] = stick(Lux.PINK),
	["neon/stick_cyan"] = stick(Lux.CYAN),
	["neon/stick_gold"] = stick(Lux.GOLD),
	["neon/fan_cat"] = fan(0xFF7AC0, 0xFFD6EC, Lux.CYAN, "cat", { iris = 0x2FA0FF }),
	-- One of the nine: no light stick, its coat comes from `colour`.
	["neon/voice"] = fan(0xFFF6FA, 0xFFFFFF, nil, "cat", { iris = 0x7A3DFF }),
	["neon/fan_bear"] = fan(0x54C8FF, 0xD2F4FF, Lux.PINK, "bear", { eyes = "happy" }),
	["neon/fan_bunny"] = fan(0xB08CFF, 0xEBDFFF, Lux.GOLD, "bunny", { eyes = "wink", iris = Lux.PINK }),
}, {
	{ "neon/fan_cat", 0.02 },
	{ "neon/fan_bear", 0.02 },
	{ "neon/fan_bunny", 0.02 },
	"neon/stand",
	"neon/stand_sticks",
}, { ["neon/stand"] = 0.004 })
