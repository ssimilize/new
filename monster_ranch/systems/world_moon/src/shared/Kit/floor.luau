--[[
	What the Moon really is: a biscuit, 690 studs across. Drawn flat, its upper side to +y, 132 from the middle to the crimped rim;
	the place makes it 2.6 times as large (client/Biscuit.luau). From below: baked golden, a moon and stars pressed into it,
	chocolate, legs of hares who fell in. In the hole at +z lies a round lid with a face; that is the way. From above: the Moon as
	everybody knows it, asleep, until somebody falls towards it.
]]
local Stone = require(script.Parent.Parent.Stone)

local TAU = 2 * math.pi
local RIM, HOLE, WIDE = 132, 82, 30 -- also in client/Biscuit
local THICK = 12

-- From the middle of the hole to the rim of the biscuit, in a direction (0 = away from the middle of the biscuit).
local function reach(turn: number): number
	local dz = math.cos(turn)
	return -HOLE * dz + math.sqrt(HOLE * HOLE * dz * dz + RIM * RIM - HOLE * HOLE)
end

local function ring(count: number, at: (number) -> (number, number, number)): { { number } }
	local points = {}
	for i = 0, count - 1 do
		points[i + 1] = { at(i / count * TAU) }
	end
	return points
end

-- The lid that lies in the hole, facing +z and -z, a face on both sides.
local function lid(face: any)
	return {
		landmark = true,
		make = function(make)
			local Shape, Faces = make.Shape, make.Craft.Faces
			local r = WIDE - 0.6
			local half = Shape.lathe({ { 0, 6 }, { r * 0.55, 5.2 }, { r * 0.88, 3.4 }, { r, 0 } }, {
				sides = 32,
				smooth = 1,
				open = true,
				colour = 0xF3B45E,
				soft = 60,
				wave = function(a, t)
					return 1 + 0.02 * t * math.sin(a * 12)
				end,
			}):Turn(90, 0, 0)
			half:Paint(function(x, y)
				return Shape.Colour.mix(
					0xF8C673,
					0xC97A35,
					math.clamp((math.sqrt(x * x + y * y) / r - 0.6) * 2.4, 0, 1)
				)
			end)
			-- Icing around it, laid on in one go by somebody in a hurry.
			half:Add(Shape.tube(
				ring(36, function(a)
					local far = r * (0.86 + 0.045 * math.cos(a * 12))
					return math.sin(a) * far, math.cos(a) * far, 3.7
				end),
				1.5,
				{ closed = true, sides = 5, smooth = 1, colour = 0xFFFDF8, soft = 180 }
			))
			face.cute, face.cell, face.sides = true, 0.9, face.sides or 20 -- one flies right through it
			Faces.put(half, face)
			local back = half:Clone():Turn(0, 180, 0)
			return { make.Craft.piece(half:Add(back), "SmoothPlastic", { reflectance = 0.03 }) }
		end,
	}
end

-- The face of the Moon, lying on top of the biscuit: its forehead to -z, its back at y = 0. 150 wide.
local function face(awake: boolean)
	return {
		landmark = true,
		make = function(make)
			local Shape, Faces = make.Shape, make.Craft.Faces
			local cushion = Shape.lathe(
				{ { 0, 15 }, { 40, 13 }, { 70, 7.5 }, { 84, 0 } },
				{ sides = 26, smooth = 1, open = true, colour = 0xFFF0C4, soft = 180 }
			)
				:Scale(1, 1, 0.82)
				:Turn(90, 0, 0)
			local options = {
				cute = true,
				cell = 0.7,
				y = 10,
				size = 36,
				apart = 0.84,
				lid = if awake then 0 else 1,
				mouth = if awake then "laugh" else "smile",
				wide = if awake then 1 else 0.7,
				teeth = if awake then 1 else nil,
				iris = 0x4DA3FF,
				pupil = 0.64,
				cheeks = 0xFFA5B8,
				skin = 0xF2DBA0,
				sides = 20,
			}
			-- Its edge is baked, and there are craters wherever its face leaves room: close by it is a wall otherwise.
			cushion:Paint(function(x, y)
				local far = math.sqrt(x * x + (y / 0.82) ^ 2) / 84
				return Shape.Colour.mix(0xFFF0C4, 0xEDB98C, math.clamp((far - 0.55) / 0.45, 0, 1))
			end)
			for _, sea in
				{
					{ -52, 34, 9 },
					{ 50, -26, 11 },
					{ 4, 50, 8 },
					{ -44, -34, 7 },
					{ 68, 6, 8 },
					{ 54, 34, 6 },
					{ -70, 4, 7 },
					{ 30, 54, 4 },
					{ -26, 56, 5 },
				}
			do
				Stone.on(
					cushion,
					Stone.disc(Shape, sea[3] * 2.3, sea[3] * 2, 0xFFFBEA, 9):Minor(),
					sea[1],
					sea[2],
					cushion,
					0.4
				)
				Stone.on(
					cushion,
					Stone.disc(Shape, sea[3] * 1.9, sea[3] * 1.6, 0xD9A877, 9):Minor(),
					sea[1],
					sea[2] - 0.6,
					cushion,
					0.9
				)
			end
			Faces.put(cushion, options)
			return { make.Craft.piece(cushion:Turn(-90, 0, 0):Shade({ fall = 0 }), "SmoothPlastic") }
		end,
	}
end

return {
	["moon/biscuit"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local disc = Shape.sheet(1, 1, {
				cells = { 36, 3 },
				thick = THICK,
				colour = 0xC8CCE0,
				at = function(u, v)
					local turn = u * TAU
					local r = WIDE + (reach(turn) - WIDE) * v
					local x, z = math.sin(turn) * r, HOLE + math.cos(turn) * r
					return x, 1.4 * math.sin(x * 0.05) * math.cos(z * 0.06), z
				end,
			}):Outward()
			local function bottom(_, y: number, _, _, ny: number): boolean
				return ny < -0.25 or y < -THICK * 0.45
			end
			disc:Paint(function(x, _, z)
				local far = math.sqrt(x * x + z * z) / RIM
				local spot = 0.5 + 0.5 * math.noise(x * 0.03, z * 0.03, 2)
				return Shape.Colour.mix(
					0xF8C673,
					0xB9692F,
					math.clamp((far - 0.72) * 3 + (spot - 0.5) * 0.7, 0, 1)
				)
			end, bottom)
			-- The rim: crimped with a fork, thirty-six times.
			disc:Add(Shape.tube(
				ring(72, function(a)
					return math.sin(a) * RIM, -THICK * 0.5, math.cos(a) * RIM
				end),
				function(share)
					return 7.4 + 2.6 * math.cos(share * 72 * math.pi)
				end,
				{ closed = true, sides = 5, smooth = 1, colour = 0xD98B42, soft = 60 }
			))
			-- The edge of the hole, baked darker.
			disc:Add(Shape.tube(
				ring(26, function(a)
					return math.sin(a) * (WIDE + 1), -THICK * 0.5, HOLE + math.cos(a) * (WIDE + 1)
				end),
				6.6,
				{ closed = true, sides = 5, smooth = 1, colour = 0xB9692F, soft = 180 }
			))
			-- What the mould has pressed into it: a sleeping moon and stars. y = below the underside.
			local relief = Shape.new()
			local crescent = Shape.slab(Stone.crescent(46, 0.42, 0.74, 14), 5, { colour = 0xD98B42 })
			crescent:Add(Stone.shut(Shape, 17):Move(0, 0, 0), -29, 6, 3)
			crescent:Add(Stone.shut(Shape, 9, true), -27, -15, 3)
			relief:Add(crescent:Turn(0, 0, -18), 6, 30, 0)
			for i, at in
				{
					{ 48, 52, 30 },
					{ 56, 6, 20 },
					{ 30, 88, 22 },
					{ -66, -8, 24 },
					{ 66, -42, 24 },
					{ -62, 74, 20 },
				}
			do
				relief:Add(
					Shape.slab(
						Shape.Outline.star(5, at[3] / 2, at[3] / 4, 0.2),
						4,
						{ colour = if i % 2 == 0 then 0xE6A254 else 0xD98B42 }
					):Turn(0, 0, i * 17),
					at[1],
					at[2],
					0
				)
			end
			-- Turned so that its front looks down, its upper edge to -z.
			disc:Add(relief:Turn(90, 0, 0):Turn(0, 180, 0), 0, -THICK - 1.4, 0)
			-- Chocolate, half sunk in; on the upper side nobody has seen any.
			for i = 1, 12 do
				local a, r = i * 2.4, 38 + 78 * ((i * 0.382) % 1)
				local x, z = math.sin(a) * r, math.cos(a) * r
				if (x * x + (z - HOLE) ^ 2) > (WIDE + 14) ^ 2 then
					disc:Add(
						Shape.ball(Vector3.new(16, 10, 14), 1):Paint(0x5A3040):Soft(180):Turn(0, i * 50, 0),
						x,
						-THICK - 0.6,
						z
					)
				end
			end
			-- Craters: a wall and a dark floor.
			for _, at in
				{
					{ 98, 28, 15 },
					{ -100, 20, 12 },
					{ -44, 104, 13 },
					{ 54, 106, 10 },
					{ 14, 24, 9 },
					{ 0, -116, 9 },
				}
			do
				disc:Add(
					Shape.lathe({
						{ at[3], -1 },
						{ at[3] * 0.9, 4 },
						{ at[3] * 0.72, 4.4 },
						{ at[3] * 0.62, 1 },
						{ 0, 0.8 },
					}, { sides = 12, open = true, colour = 0xDDE1F0 }):Paint(0x7C86C2, function(x, y, z)
						return y < 2 and math.sqrt(x * x + z * z) < at[3] * 0.75
					end),
					at[1],
					1,
					at[2]
				)
			end
			disc:Shade({ top = 0.1, bottom = 0, hollow = 0.5, contact = 0.35, edge = 0.12, fall = 0 })
			return { make.Craft.piece(disc, "SmoothPlastic") }
		end,
	},
	["moon/lid"] = lid({
		y = 4,
		size = 13,
		apart = 0.8,
		lid = 0.3,
		sides = 13, -- not afraid yet, so still far away
		mouth = "smile",
		wide = 0.8,
		iris = 0x7A4FD0,
		cheeks = 0xFF8FA8,
		skin = 0xE6A254,
	}),
	-- Somebody comes, and it has seen who.
	["moon/lid_oh"] = lid({
		y = 5,
		size = 15,
		apart = 0.74,
		lid = 0,
		mouth = "o",
		wide = 0.7,
		iris = 0x7A4FD0,
		pupil = 0.4,
		cheeks = 0xFF8FA8,
		skin = 0xE6A254,
	}),
	-- A piece of the lid, 20 long, with a bit of its icing.
	["moon/crumb"] = function(make)
		local Shape = make.Shape
		local crumb = Shape.slab(
			{ { -9, -6 }, { -2, -9 }, { 8, -5 }, { 10, 4 }, { 3, 9 }, { -7, 7 } },
			7,
			{ round = 1.4, steps = 1, colour = 0xF3B45E }
		)
		crumb:Paint(0xC97A35, function(_, _, _, _, _, nz)
			return math.abs(nz) < 0.5
		end)
		crumb:Add(
			Shape.tube(
				{ { -8, 3, 3.8 }, { 0, 6, 3.8 }, { 8, 2, 3.8 } },
				1.4,
				{ sides = 5, smooth = 1, colour = 0xFFFDF8 }
			)
		)
		return { make.Craft.piece(crumb:Shade(), "SmoothPlastic") }
	end,
	["moon/face_nap"] = face(false),
	["moon/face_wake"] = face(true),
}
