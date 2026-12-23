-- What floats around the tower, stands on the horizon, and lies above: tins, streets, blocks of houses, reels, paper moons.
local Cel = require(script.Parent.Parent.Cel)

-- A house of the horizon: legs under it, arms in the air. Kinds differ in outline, mouth and pose.
local function block(make, o)
	local Shape = make.Shape
	local body = Shape.new()
	local y = 0
	for i, step in o.steps do
		body:Add(
			Shape.box(Vector3.new(step[1], step[2] + 0.6, step[1] * 0.8), {
				round = 0.6,
				steps = 1,
				cells = 2,
				bulge = 0.2,
				colour = if i % 2 == 1 then o.colour else o.second,
			}),
			0,
			y + step[2] / 2,
			0
		)
		y += step[2]
	end
	body:Add(o.hat(Shape), 0, y, 0)
	body:Bend(o.bend, 90)
	local wall = body:Clone()
	local extra = Shape.new()
	Cel.on(wall, Cel.face(make, o.eye, o.face), o.lean or 0, o.look, extra, 0.6)
	local light = if o.colour == Cel.PALE then Cel.INK else Cel.PAPER
	for row = 0, o.rows - 1 do
		for column = -1, 1 do
			if (row * 2 + column) % 4 ~= 1 then
				Cel.on(
					wall,
					Cel.flat(Shape, 1.2, 1.6, light),
					column * o.steps[1][1] * 0.27,
					2.6 + row * 2.7,
					extra,
					0.12
				)
			end
		end
	end
	for side = -1, 1, 2 do
		local x = o.steps[1][1] * 0.45
		body:Add(Cel.hose(Shape, {
			{ x * side, o.arm, 0 },
			{ (x + 3.4) * side, o.arm - 1.6 * side * o.swing, 0.6 },
			{ (x + 4.2) * side, o.arm + 2.4 - 4 * math.max(0, side * o.swing), 1 },
		}, 0.42))
		extra:Add(
			Cel.hand(make, 3.4, if side * o.swing > 0 then 180 - 20 * side else -14 * side, side < 0),
			(x + 4.2) * side,
			o.arm + 2.4 - 4 * math.max(0, side * o.swing),
			1
		)
		body:Add(
			Cel.hose(
				Shape,
				{ { side * 2.2, 0.6, 0 }, { side * 2.9, -2.2, 0.8 }, { side * 2.4, -4.6, 0 } },
				0.5
			)
		)
		body:Add(Cel.shoe(Shape, 3.2, Cel.MID):Turn(0, side * 25, 0), side * 2.4, -4.9, 0)
	end
	return Cel.done(make, body, { unit = 20, rim = 0.32, shine = false }, extra)
end

-- The reel, a wheel lying flat: r = 34. `torn` leaves out the middle.
local function reel(make, torn)
	local Shape = make.Shape
	local out = Shape.new()
	local R, H = 34, 19 -- the rim, and where the round holes sit
	local sheet = Shape.lathe(
		if torn
			then { { 13, 1 }, { R, 1 }, { R + 1, 0 }, { R, -1.2 }, { 13, -1.2 }, { 13, 1 } }
			else { { 0, 1 }, { R, 1 }, { R + 1, 0 }, { R, -1.2 }, { 0, -1.2 } },
		{ sides = 32, smooth = 1, colour = Cel.DARK, open = torn }
	)
	local holes = Shape.new()
	for i = 0, 4 do
		local a = i / 5 * 2 * math.pi + 0.3
		for side = -1, 1, 2 do
			local size = if torn then 10 else 14.4
			local out_ = if torn then 24 else H
			holes:Add(
				Cel.disc(Shape, size, size, Cel.PALE, 16):Turn(-90 * side, 0, 0),
				math.cos(a) * out_,
				if side > 0 then 1.9 else -2.1,
				math.sin(a) * out_
			)
		end
	end
	out:Add(sheet)
	return out, holes:Minor()
end

return {
	-- Near island: a tin of film that has opened a little, somebody's face stamped into its bottom. 26 across.
	["film/tin"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local tin = Shape.lathe({
				{ 0, 0 },
				{ 11.4, 0 },
				{ 12, 0.7 },
				{ 12.7, 0.6 },
				{ 13, -0.6 },
				{ 12.6, -1.6 },
				{ 12, -1.8 },
				{ 11.9, -6 },
				{ 12.6, -6.5 },
				{ 12.4, -7.4 },
				{ 10.6, -7.6 },
				{ 10, -7 },
				{ 0, -6.8 },
			}, { sides = 26, smooth = 1, colour = Cel.MID, soft = 35 })
			tin:Paint(Cel.PALE, function(x, y, z)
				return y > -0.2 and x * x + z * z < 140
			end)
			tin:Paint(Cel.DARK, function(_, y)
				return y < -1.7 and y > -6.2
			end)
			-- It looks down, at those who come from below.
			local face = Cel.face(make, 5, { mouth = "open", wide = 1.8, apart = 1.15 })
				:Turn(90, 0, 0)
				:Move(0, -7.8, -1.6)
			local extra = Shape.new()
			for i = 0, 2 do
				local a = i * 2.1 + 0.4
				local long = 9 + 5 * (i % 2)
				extra:Add(
					Cel.film(Shape, {
						{ 0, 0 },
						{ -long * 0.22, 2 },
						{ -long * 0.5, 1.4 },
						{ -long * 0.75, -0.6 },
						{ -long, 1 },
					}, 3.4):Turn(0, 90 - math.deg(a), 0),
					math.cos(a) * 12.4,
					-4,
					math.sin(a) * 12.4
				)
			end
			for k = 0, 11 do
				local a = k / 12 * 2 * math.pi
				extra:Add(
					Cel.flat(Shape, 1.3, 1.8, Cel.PAPER):Turn(0, 90 - math.deg(a), 0):Calm(0.95):Minor(),
					math.cos(a) * 12.4,
					-3.9,
					math.sin(a) * 12.4
				)
			end
			return Cel.lit(make, Cel.done(make, tin, { unit = 22, rim = 0.3, shine = false }, extra), face)
		end,
	},

	-- Near island: a piece of a street that has torn off, cobbles above, pipes and a cellar with teeth below. 34 across.
	["film/street"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local isle = Shape.lathe({
				{ 0, 0.4 },
				{ 15, 0 },
				{ 17, -0.6 },
				{ 17.2, -2.4 },
				{ 15.6, -3.4 },
				{ 13.6, -7 },
				{ 8.6, -12 },
				{ 3, -14.6 },
				{ 0, -15 },
			}, {
				sides = 20,
				smooth = 1,
				colour = Cel.BLACK,
				wave = function(angle)
					return 1 + 0.05 * math.sin(angle * 3 + 1) + 0.04 * math.sin(angle * 7)
				end,
			})
			local plain = isle:Clone()
			isle:Paint(Cel.PALE, function(_, y)
				return y > -3
			end)
			-- Kerb and road.
			isle:Split(function(x, y)
				return if y > -0.9 then 4.6 - math.abs(x) else -1
			end, Cel.MID)
			isle:Add(
				Cel.hose(
					Shape,
					{ { -11, -5, 7 }, { -15, -8, 9 }, { -12, -13, 9 }, { -7, -11, 5 } },
					0.9,
					Cel.MID
				)
			)
			isle:Add(Cel.hose(Shape, { { 12, -6, 4 }, { 15, -9, 6 }, { 14, -14, 6 } }, 0.7, Cel.MID))
			local extra = Shape.new()
			for k = -3, 3 do
				local y = plain:Top(0, k * 4.2)
				if y then
					extra:Add(
						Shape.box(Vector3.new(0.9, 0.12, 2.2), { colour = Cel.PAPER }):Calm(0.9):Minor(),
						0,
						y + 0.08,
						k * 4.2
					)
				end
			end
			-- The cellar looks down, half to the front.
			local face = Cel.face(make, 5.6, { mouth = "teeth", wide = 1.7, paper = true, apart = 1.1 })
				:Turn(48, 0, 0)
				:Move(0, -9.4, 11.4)
			return Cel.lit(make, Cel.done(make, isle, { unit = 26, rim = 0.34, shine = false }, extra), face)
		end,
	},

	-- A small house for an island. 7 wide, 9 high.
	["film/hut"] = function(make)
		local Shape = make.Shape
		local hut = Shape.box(Vector3.new(6, 6, 5.4), { round = 0.9, steps = 1, colour = Cel.PALE })
			:Taper(1.2, 0.9)
			:Move(0, 3, 0)
			:Bend(-6, 0)
		local wall = hut:Clone()
		hut:Add(
			Shape.lathe(
				{ { 0, 4.6 }, { 1.1, 3.8 }, { 2.8, 2.1 }, { 5.1, 0.1 }, { 5, -0.5 }, { 0, -0.2 } },
				{ sides = 14, smooth = 1, colour = Cel.BLACK }
			):Bend(-20, 0),
			0.2,
			5.8,
			0
		)
		hut:Add(
			Shape.box(Vector3.new(1.1, 2.6, 1.1), { round = 0.2, steps = 1, colour = Cel.MID })
				:Turn(0, 0, -14),
			2.6,
			8,
			-0.4
		)
		local extra = Shape.new()
		Cel.on(wall, Cel.face(make, 1.5, { mouth = "none", apart = 1.15 }), 0, 4.4, extra, 0.1)
		Cel.on(wall, Cel.disc(Shape, 2.4, 4, Cel.INK, 14), 0, 1.2, extra, 0.06)
		Cel.on(wall, Shape.ball(0.3, 1):Paint(Cel.PAPER), 0.7, 1.2, extra, 0.2)
		return Cel.done(make, hut, { unit = 8, rim = 0.18 }, extra)
	end,

	-- The horizon dances the Charleston. About 14 wide and 34 high, feet at -6.
	["film/block_chimney"] = {
		landmark = true,
		make = function(make)
			return block(make, {
				steps = { { 11, 14 }, { 9.4, 10 } },
				colour = Cel.BLACK,
				second = Cel.DARK,
				bend = 14,
				eye = 3,
				look = 20.4,
				lean = 1.6,
				face = { mouth = "teeth", paper = true, wide = 1.7 },
				rows = 4,
				arm = 12,
				swing = 1,
				hat = function(Shape)
					return Shape.lathe(
						{ { 0, 7 }, { 0.5, 6.6 }, { 0.7, 3 }, { 1.7, 1.6 }, { 2, -0.4 }, { 0, -0.4 } },
						{ sides = 7, smooth = 1, colour = Cel.MID }
					)
				end,
			})
		end,
	},
	["film/block_bowler"] = {
		landmark = true,
		make = function(make)
			return block(make, {
				steps = { { 13, 11 }, { 11.4, 11 } },
				colour = Cel.PALE,
				second = Cel.MID,
				bend = -12,
				eye = 3.3,
				look = 18.2,
				lean = -1.4,
				face = { mouth = "o", brow = -14, nose = 1.6, wide = 1.4, down = 1.1 },
				rows = 3,
				arm = 11,
				swing = -1,
				hat = function(Shape)
					return Shape.lathe({
						{ 0, 6.6 },
						{ 3.4, 5.8 },
						{ 4.6, 2.4 },
						{ 4.7, 1, true },
						{ 7.8, 1.2 },
						{ 7.6, 0.2 },
						{ 0, 0 },
					}, { sides = 14, smooth = 1, colour = Cel.BLACK })
				end,
			})
		end,
	},

	-- The ceiling: a reel as big as a square, seen from below. Its hub is somebody.
	["film/reel"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out, extra = reel(make, false)
			local hub = Shape.lathe(
				{ { 0, -5 }, { 5, -4.6 }, { 7.6, -3 }, { 8, -0.4 }, { 0, -0.4 } },
				{ sides = 20, smooth = 1, colour = Cel.BLACK }
			)
			out:Add(hub)
			local coil = Shape.tube(
				(function()
					local points = {}
					for i, p in
						Cel.ring(28, function()
							return 32
						end)
					do
						points[i] = { p[1], -2.6, p[2] }
					end
					return points
				end)(),
				2.4,
				{ closed = true, sides = 5, smooth = 1, colour = Cel.BLACK }
			)
			out:Add(coil)
			extra:Add(
				Cel.face(make, 5.4, { mouth = "smile", paper = true, wide = 1.5 })
					:Turn(90, 0, 0)
					:Move(0, -6, -1)
			)
			for i = 0, 23 do
				local a = i / 24 * 2 * math.pi
				extra:Add(
					Shape.box(Vector3.new(2.4, 0.2, 1.6), { colour = Cel.PAPER })
						:Turn(0, -math.deg(a), 0)
						:Calm(0.95)
						:Minor(),
					math.cos(a) * 32,
					-5.05,
					math.sin(a) * 32
				)
			end
			return Cel.lit(make, Cel.done(make, out, { unit = 60, rim = 0.7, shine = false }), extra)
		end,
	},

	-- The same reel after somebody went through it: ribbons of film hang down around the hole.
	["film/reel_torn"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out, holes = reel(make, true)
			for i = 0, 8 do
				local a = i / 9 * 2 * math.pi
				local long = 11 + 7 * ((i * 5) % 4) / 3
				holes:Add(
					Cel.film(Shape, {
						{ 0.6, 3 },
						{ -1, 0 },
						{ -long * 0.35, -2.4 },
						{ -long * 0.7, -2 },
						{ -long, 1.2 },
					}, 6.4, if i % 2 == 0 then Cel.PALE else Cel.MID):Turn(0, 90 - math.deg(a), 0),
					math.cos(a) * 13.6,
					-0.8,
					math.sin(a) * 13.6
				)
			end
			return Cel.lit(make, Cel.done(make, out, { unit = 60, rim = 0.6, shine = false }), holes)
		end,
	},

	-- Between the reels: a moon of papier mache, asleep. It opens its eyes when somebody comes near.
	["film/moon_nap"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local moon = Shape.ball(Vector3.new(40, 26, 40), 5):Paint(Cel.PALE):Dents(7, 5, 1.4, 5, 0.5)
			local extra =
				Cel.face(make, 8, { nap = true, mouth = "o", wide = 1 }):Turn(90, 0, 0):Move(0, -14, -1)
			for side = -1, 1, 2 do
				extra:Add(Cel.disc(Shape, 5, 3.4, Cel.MID, 12):Turn(90, 0, 0), side * 9.5, -11.8, 4)
			end
			-- A night cap.
			moon:Add(Shape.tube({ { 12, 2, -14 }, { 19, -5, -19 }, { 24, -13, -19 } }, function(t)
				return 9 * (1 - t) + 0.8
			end, { sides = 9, smooth = 1, colour = Cel.BLACK }))
			moon:Add(Shape.ball(5, 2):Paint(Cel.PAPER), 24, -14, -19)
			return Cel.lit(make, Cel.done(make, moon, { unit = 40, rim = 0.6, shine = false }), extra)
		end,
	},
	["film/moon"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local moon = Shape.ball(Vector3.new(40, 26, 40), 5):Paint(Cel.PALE):Dents(7, 5, 1.4, 5, 0.5)
			local extra = Cel.face(make, 9, { mouth = "open", wide = 1.7, apart = 1.1 })
				:Turn(90, 0, 0)
				:Move(0, -14.6, -2)
			return Cel.lit(make, Cel.done(make, moon, { unit = 40, rim = 0.6, shine = false }), extra)
		end,
	},

	-- Steam from the chimneys, curled as the draughtsman learnt it. 16 wide.
	["film/steam"] = function(make)
		local Shape = make.Shape
		local cloud = Shape.bunch({
			{ 0, 0.4, 0, 4 },
			{ 4.4, -0.4, 0.4, 2.9 },
			{ -4.4, -0.3, 0.4, 3.1 },
			{ 7, -1.2, 0, 1.8 },
			{ 1.2, 2.8, 0, 2.8 },
		}, { detail = 2, colour = 0xFFFFFF })
		local extra = Shape.new()
		for _, at in { { 0.6, 1, 4.1, 1 }, { -4.6, -0.6, 3.5, 0.75 }, { 5, -0.8, 3.2, 0.7 } } do
			local curl = {}
			for k = 0, 7 do
				local a, r = k * 1.05, 1.9 * (1 - k / 9.5)
				curl[k + 1] = { math.cos(a) * r, math.sin(a) * r }
			end
			extra:Add(Cel.line(Shape, curl, 0.2):Scale(at[4]), at[1], at[2], at[3])
		end
		return Cel.done(make, cloud, { unit = 14, rim = 0.22, shine = false }, extra)
	end,

	-- A search light on its foot, the beam is somebody else's business. 9 high.
	["film/searchlight"] = function(make)
		local Shape = make.Shape
		local lamp = Shape.lathe(
			{ { 0, 0 }, { 3.2, 0 }, { 3.3, 0.7 }, { 1.4, 1.4 }, { 0.9, 3 }, { 0, 3 } },
			{ sides = 12, smooth = 1, colour = Cel.BLACK }
		)
		lamp:Add(
			Shape.lathe(
				{ { 0, -2.6 }, { 2, -2.4 }, { 3, -1 }, { 3.1, 2.2 }, { 3.5, 2.5 }, { 3.4, 3 }, { 0, 2.7 } },
				{ sides = 14, smooth = 1, colour = Cel.DARK }
			):Turn(50, 0, 0),
			0,
			5.6,
			0
		)
		local pieces = Cel.done(make, lamp, { unit = 7, rim = 0.16 })
		local glass = Shape.lathe(
			{ { 0, 0.7 }, { 2, 0.5 }, { 2.9, 0 }, { 0, -0.1 } },
			{ sides = 14, smooth = 1, colour = 0xFFF2CE }
		)
			:Move(0, 2.9, 0)
			:Turn(50, 0, 0)
			:Move(0, 5.6, 0)
		return make.Craft.pieces(pieces, { make.Craft.piece(glass, "Neon", { light = true }) })
	end,
}
