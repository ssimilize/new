-- What a flight through Clay Canyon meets: star, ring, glow ring of the dive, the lump, nest and weather cell.
-- The sky here is warm and pale, so what counts wears teal or dark brown around its light.
local Clay = require(script.Parent.Parent.Clay)

return {
	-- 3.4 studs across: a star of light pressed onto a teal one that is a little larger.
	["clay/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.72, 0.98, 0.8),
			0.6,
			{ puff = 0.5, rings = 2, colour = 0xFFD84A }
		)
		star:Split(function(x, y)
			return y * 0.9 - x * 0.35 - 0.55
		end, 0xFFEE94)
		local back = Shape.slab(
			Shape.Outline.star(5, 2.12, 1.3, 0.9),
			0.5,
			{ puff = 0.12, rings = 1, colour = Clay.TEAL }
		)
		local plate = Clay.craft(make, back, { unit = 4, dents = 0, fine = 0.4, lumps = 0.012 })
		-- One face on each side: it spins.
		for _, turn in { 0, 180 } do
			plate[1].shape:Add(
				Clay.face(
					Shape,
					star,
					0,
					0.22,
					0.52,
					{ apart = 0.72, cheeks = 0xFF9A5A, drop = 0.62, lift = 0.02 }
				)
					:Turn(0, turn, 0)
			)
		end
		return make.Craft.pieces({ make.Craft.piece(star, "Neon", { light = true }) }, plate)
	end,

	-- A hoop as big as a door, 8 studs across: two rolls twisted around each other, a ball where they were joined.
	["clay/ring"] = function(make)
		local Shape = make.Shape
		local ring = Shape.new()
		for i, colour in { Clay.TEAL, Clay.CREAM, Clay.RED } do
			local points = {}
			for s = 0, 29 do
				local a = s / 30 * 2 * math.pi
				local t = a * 5 + i / 3 * 2 * math.pi
				local r = 4 + 0.36 * math.cos(t)
				points[s + 1] = { math.cos(a) * r, math.sin(a) * r, 0.36 * math.sin(t) }
			end
			ring:Add(
				Shape.tube(
					points,
					0.42,
					{ closed = true, sides = 5, smooth = 1, colour = colour, parts = 6, soft = 180 }
				)
			)
		end
		ring:Add(Shape.ball(Vector3.new(1.7, 1.5, 1.6), 2):Paint(Clay.OCHRE), 0, 4.1, 0)
		return Clay.craft(make, ring, { unit = 6, dents = 0, fine = 0.6, lumps = 0.01 })
	end,

	-- The glow ring of the dive, 9 across: a wreath of thumbed petals with a light in the middle roll.
	["clay/glow"] = function(make)
		local Shape = make.Shape
		local petals = Shape.new()
		for i = 0, 9 do
			local a = i / 10 * 360
			local r = math.rad(a)
			local petal = Shape.ball(Vector3.new(2.3, 1.7, 0.7), 2, 2.4)
				:Paint(if i % 2 == 0 then Clay.TEAL else Clay.RED)
			petals:Add(petal:Turn(0, 0, a), math.cos(r) * 4.9, math.sin(r) * 4.9, -0.2)
		end
		local light = Shape.tube(
			Clay.ring(18, function(a)
				return 4.05 + 0.06 * math.sin(a * 5)
			end),
			0.46,
			{ closed = true, sides = 6, smooth = 1, colour = 0xFFDE6A }
		)
		return make.Craft.pieces(
			Clay.craft(make, petals, { unit = 7, dents = 0, fine = 0.6 }),
			{ make.Craft.piece(light, "Neon", { light = true }) }
		)
	end,

	-- Thrown by somebody who aims badly: a lump that is as surprised as you are, radius 3. All leftover colours are in it.
	["clay/lump"] = function(make)
		local Shape = make.Shape
		local lump = Shape.ball(Vector3.new(5.6, 5.1, 5.2), 4, 2.3):Paint(0x7A3A5E)
		lump:Split(function(x, y, z)
			return math.sin(y * 1.5 + math.sin(x * 1.2 + z) * 1.3) - 0.5
		end, 0x4F6E8C)
		for i, at in
			{ { 1.9, 1.6, 0.4, 2 }, { -2.1, -1.1, 0.5, 2.2 }, { 0.5, -2, -1.2, 2.2 }, { -1.2, 2, -1, 1.9 } }
		do
			lump:Add(
				Shape.ball(at[4], 2):Paint(if i % 2 == 0 then 0x4F6E8C else 0x7A3A5E),
				at[1],
				at[2],
				at[3]
			)
		end
		local face = Clay.face(Shape, lump, 0, 0.55, 1.55, {
			apart = 0.6,
			brow = 24,
			mouth = "o",
			wide = 1.1,
			drop = 0.75,
			cheeks = false,
			pupil = 0.4,
			hair = 0x3A1420,
		})
		return Clay.done(make, lump, face, { unit = 5.4, dents = 3, print = 0.17, fine = 0.36, lumps = 0.03 })
	end,

	-- A nest that somebody coiled: four rolls, a soft lining, one thumb in the rim. 7 across, its bowl at height 1.2.
	["clay/nest"] = function(make)
		local Shape = make.Shape
		local nest = Shape.lathe(
			{ { 0, 0.1 }, { 2, 0.1 }, { 2.7, 1 }, { 0, 1.1 } },
			{ sides = 12, colour = Clay.CREAM }
		)
		local points = {}
		for i = 0, 42 do
			local t = i / 42
			local a = t * 4 * 2 * math.pi
			local r = 1.9 + 1.35 * math.sin(t * math.pi * 0.55)
			points[i + 1] = { math.cos(a) * r, 0.35 + 2.1 * t, math.sin(a) * r }
		end
		nest:Add(Shape.tube(points, 0.46, { sides = 6, smooth = 1, colour = Clay.RED, soft = 180 }))
		nest:Paint(Clay.OCHRE, function(_, y)
			return y > 1.05 and y < 1.62
		end)
		for i = 0, 2 do
			local a = 0.9 + i * 0.36
			nest:Add(
				Shape.ball(Vector3.new(0.95, 0.95, 0.5), 2)
					:Paint(if i == 1 then Clay.CREAM else Clay.TEAL)
					:Turn(0, 90 - math.deg(a), 0),
				math.cos(a) * 3.55,
				1.75,
				math.sin(a) * 3.55
			)
		end
		return Clay.craft(make, nest, { unit = 5.5, dents = 4, print = 0.1, fine = 0.4 })
	end,

	-- The weather beside the way, before eggs dresses it: a wreath of snail clouds that chase each other. Radius 5.
	["clay/cell"] = function(make)
		local Shape = make.Shape
		local wreath = Shape.new()
		for i = 0, 5 do
			local a = i / 6 * 2 * math.pi
			local size = 1.5 + 0.7 * i / 6
			wreath:Add(
				Clay.coil(
					Shape,
					size,
					1.8,
					size * 0.3,
					if i % 2 == 0 then Clay.WHITE else 0xE9F1EC,
					{ sides = 5 }
				)
					:Turn(0, 0, math.deg(a) + 90),
				math.cos(a) * 4,
				math.sin(a) * 4,
				0.4 * math.sin(a * 3)
			)
		end
		return Clay.craft(make, wreath, { unit = 7, dents = 0, fine = 0.5 })
	end,
}
