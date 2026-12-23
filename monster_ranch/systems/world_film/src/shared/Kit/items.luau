-- What a flight through Film City meets. Only the stars and what glows have a colour; everything else is ink and paper.
local Cel = require(script.Parent.Parent.Cel)

return {
	-- 3.4 studs across. The one golden thing in a grey world: she has seen her own film twice.
	["film/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.75, 0.98, 0.7),
			0.5,
			{ puff = 0.62, rings = 2, colour = 0xFFC93A }
		)
		star:Split(function(x, y)
			return y * 0.9 - x * 0.35 - 0.62
		end, 0xFFE27A)
		local face = Shape.new()
		Cel.on(
			star,
			Cel.face(make, 0.52, { mouth = "smile", wide = 1.5, down = 0.95, apart = 1.05 }),
			0,
			0.2,
			face,
			0.1
		)
		face:Hull(0.13, Cel.INK, { of = star, uneven = 0.2, below = 0.3 })
		face:Hull(0.26, 0xFFFFFF, { of = star, uneven = 0, below = 0 })
		return { make.Craft.piece(star, "Neon", { light = true }), make.Craft.piece(face, "SmoothPlastic") }
	end,

	-- A reel standing on edge, 8.4 across: black, with sprocket holes, and lamps that run around it.
	["film/ring"] = function(make)
		local Shape = make.Shape
		local ring = Shape.tube(
			Cel.ring(24, function()
				return 4
			end),
			0.62,
			{ closed = true, sides = 6, smooth = 1, flat = 1.25, colour = Cel.BLACK }
		)
		local holes = Shape.new()
		for i = 0, 15 do
			local a = i / 16 * 2 * math.pi
			for side = -1, 1, 2 do
				if i % 2 == 0 then
					holes:Add(
						Shape.box(Vector3.new(0.5, 0.62, 0.16), { colour = Cel.PAPER })
							:Turn(0, 0, math.deg(a))
							:Calm(0.9)
							:Minor(),
						math.cos(a) * 4,
						math.sin(a) * 4,
						side * 0.72
					)
				end
			end
		end
		local pieces = Cel.done(make, ring, { unit = 6, rim = 0.16, shine = false }, holes)
		local spots = {}
		for i = 0, 11 do
			local a = (i + 0.5) / 12 * 2 * math.pi
			spots[i + 1] = { math.cos(a) * 4, math.sin(a) * 4, 0.85 }
		end
		local lamps = {}
		for i, bulb in make.Craft.Details.bulbs(spots, 0.62) do
			lamps[i] = make.Craft.piece(bulb:Paint(0xFFD46A), "Neon", { light = true, blink = i })
		end
		return make.Craft.pieces(pieces, { lamps[1] }, { lamps[2] })
	end,

	-- The glow ring of the dive: the light of the projector, 9 across, with paper rays.
	["film/glow"] = function(make)
		local Shape = make.Shape
		local rays = Shape.new()
		for i = 0, 15 do
			local a = i / 16 * 360
			local long = if i % 2 == 0 then 1.7 else 1
			rays:Add(
				Shape.slab(
					{ { 0, -0.34 }, { long, -0.1 }, { long, 0.1 }, { 0, 0.34 } },
					0.24,
					{ colour = if i % 2 == 0 then Cel.PALE else Cel.MID }
				)
					:Move(4.55, 0, 0)
					:Turn(0, 0, a)
			)
		end
		local pieces = make.Craft.film(rays:Minor(), { unit = 6, rim = 0.1, shine = false })
		local light = Shape.tube(
			Cel.ring(20, function()
				return 4.1
			end),
			0.42,
			{ closed = true, sides = 6, smooth = 2, colour = 0xFFE9B0 }
		)
		return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
	end,

	-- In the way: a picture of the film that has got stuck, torn, burnt through and furious. Radius 3.
	["film/skip"] = function(make)
		local Shape = make.Shape
		local frame = Shape.slab({
			{ -2.9, -2.2 },
			{ -1.7, -2.6 },
			{ -0.6, -2.1 },
			{ 0.7, -2.7 },
			{ 1.8, -2.2 },
			{ 2.9, -2.5 },
			{ 2.8, 2.3 },
			{ 1.6, 2.8 },
			{ 0.4, 2.2 },
			{ -0.7, 2.7 },
			{ -1.7, 2.3 },
			{ -2.8, 2.6 },
		}, 0.7, { round = 0.15, steps = 1, colour = Cel.BLACK })
		frame:Bend(16, 90)
		local plain = frame:Clone()
		local face = Shape.new()
		for side = -1, 1, 2 do
			for k = -1, 1 do
				Cel.on(
					plain,
					Cel.disc(Shape, 0.6, 0.78, Cel.PAPER, 4):Turn(0, 0, 45),
					side * 2.35,
					k * 1.5,
					face,
					0.12
				)
			end
		end
		-- The hole that the lamp has burnt.
		local burn = {}
		for i = 0, 15 do
			local a = i / 16 * 2 * math.pi
			local r = 1.95 + 0.22 * math.sin(a * 5) + 0.12 * math.sin(a * 9 + 1)
			burn[i + 1] = { math.cos(a) * r, math.sin(a) * r }
		end
		face:Add(Shape.slab(burn, 0.3, { colour = Cel.PALE }):Calm(0.9), 0, 0, 0.45)
		face:Add(
			Cel.face(make, 1.05, { brow = 24, mouth = "teeth", wide = 1.7, look = -80, apart = 1.1 }),
			0,
			0.35,
			0.72
		)
		frame:Add(Cel.hose(Shape, { { -2.8, -0.3, 0 }, { -3.9, -0.7, 0.3 }, { -3.7, -1.9, 0.7 } }, 0.17))
		frame:Add(Cel.hose(Shape, { { 2.8, -0.3, 0 }, { 3.9, 0.2, 0.3 }, { 3.7, 1.5, 0.6 } }, 0.17))
		face:Add(Cel.hand(make, 1.3, 170), -3.65, -1.8, 0.7)
		face:Add(Cel.hand(make, 1.3, -8, true), 3.65, 1.4, 0.6)
		return Cel.done(make, frame, { unit = 5, rim = 0.17 }, face)
	end,

	-- A top hat, put down by somebody who will certainly come back, lined with feathers. 7 across, bowl at 1.6.
	["film/nest"] = function(make)
		local Shape = make.Shape
		local hat = Shape.lathe({
			{ 0, 0 },
			{ 2.3, 0 },
			{ 2.5, 0.3 },
			{ 2.35, 1.5 },
			{ 2.6, 2.1 },
			{ 3.5, 2.6 },
			{ 3.6, 2.35 },
			{ 3.45, 2.95 },
			{ 2.45, 2.5 },
			{ 2.05, 1.75 },
			{ 0, 1.5 },
		}, { sides = 14, smooth = 1, colour = Cel.BLACK })
		hat:Paint(Cel.PALE, function(x, y, z, _, ny)
			return (y > 0.62 and y < 1.25 and x * x + z * z > 4.6) or (ny > 0.3 and x * x + z * z < 5)
		end)
		local down = Shape.new()
		for i = 0, 8 do
			local a = i / 9 * 2 * math.pi
			down:Add(
				Shape.slab(
					Shape.Outline.leaf(1.9, 0.75, 2),
					0.16,
					{ colour = if i % 3 == 0 then Cel.MID else Cel.PAPER }
				)
					:Turn(-40, 0, 14 * (i % 3 - 1))
					:Turn(0, 90 - math.deg(a), 0),
				math.cos(a) * 2.1,
				2.4,
				math.sin(a) * 2.1
			)
		end
		hat:Add(down:Minor())
		-- A golden flower in the band: somebody loves this hat.
		hat:Add(
			Shape.slab(Shape.Outline.gear(6, 0.75, 0.4), 0.24, { colour = Cel.GOLD }):Minor(),
			0.9,
			1,
			2.35
		)
		return make.Craft.film(hat, { unit = 5.5, rim = 0.13 })
	end,

	-- The weather beside the way, before eggs dresses it: a hoop of steam curls. Radius 5.
	["film/cell"] = function(make)
		local Shape = make.Shape
		local hoop = Shape.new()
		for i = 0, 5 do
			local a = i / 6 * 2 * math.pi
			local curl = {}
			for k = 0, 6 do
				local t = k / 6
				local r = 1.7 * (1 - t * 0.78)
				curl[k + 1] = { math.cos(t * 8.2 + 2.6) * r, math.sin(t * 8.2 + 2.6) * r, t * 0.5 }
			end
			hoop:Add(
				Shape.tube(curl, function(t)
					return 0.7 - 0.4 * t
				end, {
					sides = 4,
					smooth = 1,
					soft = 180,
					colour = if i % 2 == 0 then Cel.PALE else Cel.MID,
				}):Turn(0, 0, math.deg(a)),
				math.cos(a) * 3.9,
				math.sin(a) * 3.9,
				0
			)
		end
		return make.Craft.film(hoop, { unit = 7, rim = 0.16, shine = false })
	end,
}
