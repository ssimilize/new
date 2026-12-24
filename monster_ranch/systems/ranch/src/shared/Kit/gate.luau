-- The gate: a cat who is glad to see everybody and holds the name of the house. One walks through under it; the same from
-- both sides. How the pieces sit: Gate.luau. The board: middle (0, 10.8, 0), 10 wide, 2.8 high.
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)
local Gate = require(script.Parent.Parent.Gate)

local FUR, TABBY, MILK, ROSE = 0xFFC874, 0xF28A36, 0xFFEBC4, 0xFF8FB4
local WOOD, BOARD = 0xC98A4E, 0xFFF0CC

local function dress(make: any, shape: any, unit: number, line: number, shade: number?): any
	return make.Craft.toon(
		shape,
		{ unit = unit, line = line, strokes = 0, shine = false, shade = shade or 0.16 }
	)
end

return {
	-- Two striped legs with white socks, a tail that has something to say, the board on its ropes.
	["toon/gate"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local gate = Shape.new()
			for _, side in { -1, 1 } do
				-- One row of points in the middle of every ring and every gap, so the rings are cut clean.
				-- Broad at the shoulder: a head on two straight posts is a sign, not a cat.
				local rows = { { 0, 14.6 }, { 1.7, 14.2 } }
				for k, wide in { 2.35, 2.2, 1.8, 1.45, 1.3, 1.32 } do
					table.insert(rows, { wide, 14.75 - k * 1.75 })
				end
				table.insert(rows, { 1.5, 2.4 })
				table.insert(rows, { 1.6, 0.4 })
				local leg = Shape.lathe(rows, { sides = 9, colour = FUR, open = true, soft = 180 })
				leg:Split(function(x, y, z)
					-- Rings that thin out to the inside of the leg, as tabbies have them.
					local a = math.atan2(z, x)
					return math.cos((13 - y) / 1.75 * math.pi)
						- 0.1
						- 0.7 * math.max(0, math.cos(a) * -side)
						- math.max(0, 4 - y) * 2
				end, TABBY)
				leg:Split(function(x, y, z)
					return 3 + 0.32 * math.sin(math.atan2(z, x) * 5) - y
				end, MILK)
				gate:Add(leg, side * 7.5, 0, 0)
				local paw = Shape.ball(Vector3.new(4.3, 2.5, 5), 3, 2.3):Paint(MILK)
				gate:Add(paw, side * 7.6, 0.85, 0)
			end
			-- The board in its frame.
			local tilt = -1.6
			local board = Shape.slab(Shape.Outline.rect(11.4, 3.7, 1.1, 2), 0.62, { colour = WOOD })
			for _, front in { 0, 180 } do
				board:Add(
					Shape.slab(Shape.Outline.rect(10.5, 2.85, 0.75, 2), 0.1, { colour = BOARD })
						:Move(0, 0, 0.33)
						:Turn(0, front, 0)
				)
			end
			for _, x in { -4.9, 4.9 } do
				board:Add(Shape.ball(Vector3.new(0.6, 0.6, 1.1), 2):Paint(0xFFD23F):Minor(), x, 1.35, 0)
			end
			gate:Add(board:Turn(0, 0, tilt), 0, 10.8, 0)
			for _, x in { -3.6, 3.6 } do
				gate:Add(
					Shape.tube(
						{ { x, 12.3, 0 }, { x * 0.94, 14.2, 0 } },
						0.24,
						{ sides = 6, colour = 0xB5703F }
					)
				)
			end
			local pieces = dress(make, gate, 10, 0.2)
			local toes = Shape.new()
			for _, side in { -1, 1 } do
				for _, front in { 1, -1 } do
					for _, toe in { -0.62, 0.62 } do
						toes:Add(
							Ink.line(Shape, { { toe, 0.5, 0 }, { toe * 1.05, -0.35, 0.12 } }, 0.1)
								:Turn(-24, 0, 0)
								:Move(0, 0.75, 2.42)
								:Turn(0, if front == 1 then 0 else 180, 0),
							side * 7.6,
							0.35,
							0
						)
					end
				end
			end
			-- Flowers somebody stuck to the corners of the board.
			for i, at in { { -5.2, -1.2, 0xFF8FB4 }, { -4.4, -1.65, 0xFFFDF5 }, { 5.1, 1.15, 0x9CB8FF } } do
				for _, front in { 0, 180 } do
					local flower = Shape.new()
					for petal = 1, 5 do
						local a = petal / 5 * 2 * math.pi + i
						flower:Add(
							Ink.disc(Shape, 0.62, 0.62, at[3], 8),
							math.cos(a) * 0.4,
							math.sin(a) * 0.4,
							0
						)
					end
					flower:Add(Ink.disc(Shape, 0.5, 0.5, 0xFFC93C, 8), 0, 0, 0.04)
					toes:Add(flower:Move(at[1], at[2], 0.46):Turn(0, front, tilt):Minor(), 0, 10.8, 0)
				end
			end
			pieces[1].shape:Add(toes)
			return pieces
		end,
	},

	-- All of her in one, for those who see her from the other side of the plaza: legs, board, head, ears, eyes.
	["toon/gate_far"] = function(make)
		local Shape = make.Shape
		local gate = Shape.new()
		for _, side in { -1, 1 } do
			gate:Add(
				Shape.lathe(
					{ { 1.2, 13.6 }, { 1.3, 2.6 }, { 2.2, 1.4 }, { 2.2, 0 } },
					{ sides = 5, colour = FUR, open = true }
				):Paint(MILK, function(_, y)
					return y < 2
				end),
				side * 7.5,
				0,
				0
			)
			local ear = Shape.lathe({ { 0, 4 }, { 2, -0.6 } }, { sides = 4, colour = TABBY, open = true })
				:Scale(1, 1, 0.5)
			gate:Add(ear, CFrame.new(Gate.HEAD) * Gate.EAR[(side + 3) // 2])
		end
		gate:Add(Shape.box(Vector3.new(11, 3.4, 0.6), { colour = BOARD }):Turn(0, 0, -1.6), 0, 10.8, 0)
		gate:Add(
			Shape.puff(
				{ { 0, 0.5, 0, 5 }, { -4, -0.9, 0, 4.1 }, { 4, -0.9, 0, 4.1 } },
				{ detail = 2, blend = 0.3, colour = FUR, soft = 180 }
			):Scale(1, 0.92, 0.66),
			Gate.HEAD.X,
			Gate.HEAD.Y,
			Gate.HEAD.Z
		)
		local pieces = dress(make, gate, 10, 0.22)
		for _, front in { 1, -1 } do
			for _, side in { -1, 1 } do
				local eye = Ink.disc(Shape, 1.5, 2, Ink.INK, 8)
				eye:Add(Ink.disc(Shape, 0.6, 0.7, 0xFFFFFF, 6), 0.25, 0.4, 0.06)
				pieces[1].shape:Add(eye, CFrame.new(Gate.HEAD) * Gate.socket(side, front))
			end
		end
		return pieces
	end,

	-- Her head without ears and pupils: those move.
	["toon/gate_head"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local head = Shape.puff({
				{ 0, 0.5, 0, 5 },
				{ -4, -0.9, 0, 4.1 },
				{ 4, -0.9, 0, 4.1 },
			}, { detail = 5, blend = 0.3, colour = FUR, soft = 180 }):Scale(1, 0.92, 0.66)
			-- Milk around the mouth and under the chin.
			head:Split(function(x, y)
				return 1 - (x / 4.1) ^ 2 - ((y + 3.6) / 2.5) ^ 2
			end, MILK)
			-- Three marks on the brow, two on each cheek, drawn on both sides.
			local marks = Shape.new()
			for _, at in
				{
					{ -1.7, 3.9, 0.1, -1, 2.1, 0.9 },
					{ 0, 4.4, 0, -1, 2.6, 1.05 },
					{ 1.7, 3.9, -0.1, -1, 2.1, 0.9 },
					{ -7.4, 0.5, 1, -0.1, 2, 0.7 },
					{ -7.5, -1, 1, 0.1, 2, 0.7 },
					{ 7.4, 0.5, -1, -0.1, 2, 0.7 },
					{ 7.5, -1, -1, 0.1, 2, 0.7 },
				}
			do
				local z, nx, ny, nz = head:Front(at[1], at[2])
				if z then
					marks:Add(
						head:Strip(
							{ at[1], at[2], z, nx, ny, nz },
							{ at[3], at[4], 0 },
							at[5],
							function(share)
								return at[6] * math.sqrt(math.max(0.01, 1 - (share * 1.25 - 0.25) ^ 2))
							end,
							{ cells = { 2, 4 }, height = 0.03, lift = 0.09, colour = TABBY }
						)
					)
				end
			end
			local face = Shape.new()
			local eye = Gate.EYE
			for _, side in { -1, 1 } do
				-- Flat, not Ink.eye: its ball stands out, and her pupils are things of their own that wander over the white.
				local white = Ink.disc(Shape, eye.size, eye.size * 1.25, Ink.INK, 16)
				white:Add(
					Ink.disc(Shape, eye.size * 0.84, eye.size * 1.08, 0xFFFFFF, 16),
					0,
					0,
					eye.size * 0.03
				)
				face:Add(white:Minor(), Gate.socket(side, 1))
				Ink.on(head, Ink.disc(Shape, 2, 1.25, 0xFF9FA8, 12):Minor(), side * 5.5, -1.5, face, 0.06)
				for k, up in { 0.42, -0.2 } do
					face:Add(Ink.line(Shape, {
						{ side * 3.5, -1.9 + up, 2.95 },
						{ side * 6.4, -1.7 + up * 2.4, 2.7 },
						{ side * 9.4, -1.9 + up * 4.6 - k * 0.2, 2.2 },
					}, 0.1, 0xFFFDF5))
				end
			end
			-- Two soft cheeks at the mouth, a nose, a smile.
			local muzzle = Shape.puff(
				{ { -1.1, 0, 0, 1.28 }, { 1.1, 0, 0, 1.28 } },
				{ detail = 3, blend = 0.12, colour = MILK, soft = 180 }
			)
				:Scale(1, 0.78, 0.58)
				:Move(0, -1.85, 3.05)
			local nose =
				Shape.slab(Shape.Outline.heart(1.7, 12), 0.5, { puff = 0.5, rings = 1, colour = ROSE })
			face:Add(nose:Turn(0, 0, 180):Minor(), 0, -0.75, 3.75)
			face:Add(Ink.line(Shape, {
				{ -2.1, -2.05, 3.55 },
				{ -1.15, -2.7, 3.72 },
				{ 0, -1.75, 3.6 },
				{ 1.15, -2.7, 3.72 },
				{ 2.1, -2.05, 3.55 },
			}, 0.15))
			face:Add(Ink.mouth(Shape, 1.3, 1, { points = 6 }), 0, -2.35, 3.62)
			for _, turn in { 0, 180 } do
				head:Add(muzzle:Clone():Turn(0, turn, 0))
			end
			local pieces = dress(make, head, 9, 0.2)
			face:Add(marks:Minor())
			pieces[1].shape:Add(face:Clone():Turn(0, 180, 0))
			pieces[1].shape:Add(face)
			return pieces
		end,
	},

	-- One ear, its foot at the origin, 4.4 high.
	["toon/gate_ear"] = function(make)
		local Shape = make.Shape
		local function leaf(size: number): any
			return Shape.Outline.smooth({
				{ -2.1 * size, -0.8 },
				{ 2.1 * size, -0.8 },
				{ 1.5 * size, 1.9 * size },
				{ 0, 4.3 * size },
				{ -1.5 * size, 1.9 * size },
			}, 3)
		end
		local ear = Shape.slab(leaf(1), 1.5, { puff = 0.35, rings = 1, colour = FUR, soft = 180 })
		ear:Split(function(_, y)
			return y - 3.1
		end, TABBY)
		for _, turn in { 0, 180 } do
			ear:Add(
				Shape.slab(leaf(0.64), 0.3, { colour = ROSE }):Move(0, 0.35, 1.12):Turn(0, turn, 0):Minor()
			)
		end
		return dress(make, ear, 4, 0.2)
	end,

	-- What her eyes look with; faces +z.
	["toon/gate_pupil"] = function(make)
		local Shape = make.Shape
		local size = Gate.EYE.size
		local out = Shape.new()
		local plain = out:Part("rod")
		local ring = Ink.disc(Shape, size * 0.62, size * 0.8, 0x4E8F5C, 16)
		ring:Add(Ink.disc(Shape, size * 0.5, size * 0.68, Ink.INK, 16), 0, 0, 0.03)
		ring:Add(Ink.disc(Shape, size * 0.22, size * 0.26, 0xFFFFFF, 10), size * 0.1, size * 0.16, 0.06)
		ring:Add(Ink.disc(Shape, size * 0.1, size * 0.12, 0xFFFFFF, 7), -size * 0.09, -size * 0.17, 0.06)
		out:Add(ring)
		for t = 1, #out.o do
			out.o[t] = plain
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,

	-- An eye closed for a moment: lies over the white.
	["toon/gate_lid"] = function(make)
		local Shape = make.Shape
		local size = Gate.EYE.size
		local lid = Shape.new()
		local plain = lid:Part("rod")
		lid:Add(Ink.disc(Shape, size * 1.02, size * 1.27, FUR, 16))
		lid:Add(
			Ink.line(Shape, { { -1.1, 0.15 }, { -0.55, -0.45 }, { 0.55, -0.45 }, { 1.1, 0.15 } }, 0.16),
			0,
			-0.2,
			0.05
		)
		for t = 1, #lid.o do
			lid.o[t] = plain
		end
		return { make.Craft.piece(lid, "SmoothPlastic") }
	end,

	-- Her tail, from the origin up and to +x, 9 high.
	["toon/gate_tail"] = function(make)
		local Shape = make.Shape
		local tail = Shape.tube({
			{ -0.4, 0.4, 0 },
			{ 1.7, 0.9, 0 },
			{ 3, 3, 0 },
			{ 2.4, 5.6, 0 },
			{ 3, 8, 0 },
			{ 4.6, 8.7, 0 },
		}, function(t)
			return 0.85 + 0.2 * math.sin(t * 3)
		end, { sides = 5, smooth = 2, colour = FUR, soft = 180 })
		tail:Split(function(x, y)
			return math.sin((x * 0.5 + y) * 1.9) - 0.5
		end, TABBY)
		tail:Split(function(x, y)
			return x * 0.7 + y - 9.7
		end, MILK)
		return dress(make, tail, 5, 0.18)
	end,
}
