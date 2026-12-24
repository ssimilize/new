-- What a flight through the halls meets: star, swim ring, glow ring of the dive, a dust bunny in the way, nest, weather. All face +z.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Yellow = require(script.Parent.Parent.Yellow)

local TAU = 2 * math.pi

return Far.Recipes({
	-- 3.4 studs across: a star of brass with a button sewn on its brow.
	["halls/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.75, 1, 0.55),
			0.55,
			{ puff = 0.6, rings = 3, colour = 0xFFC22E }
		)
		star:Paint(function(_, y, _, _, _, nz)
			return Shape.Colour.mix(0xFF8F1E, 0xFFEE8A, math.clamp(0.5 + y * 0.35 + math.abs(nz) * 0.2, 0, 1))
		end)
		star:Calm(0.8)
		local more = Shape.new()
		Yellow.face(Shape, star, more, {
			size = 0.52,
			apart = 0.42,
			y = 0.1,
			mouth = "smile",
			wide = 0.4,
			low = 0.5,
			iris = 0x7A3A10,
			points = 12,
			cheek = 0xFF7E93,
		})
		local button = Yellow.disc(Shape, 0.62, 0.62, Yellow.RED, 12)
		for i = 0, 3 do
			button:Add(
				Yellow.disc(Shape, 0.13, 0.13, 0x7A1C4C, 6),
				(i % 2 - 0.5) * 0.22,
				(i // 2 - 0.5) * 0.22,
				0.03
			)
		end
		Yellow.on(star, button, 0, 0.95, more, 0.06)
		return Yellow.with(make, star, more)
	end,

	-- The ring one flies through: a swim ring, raspberry and cream, with its rope. 8 studs across.
	["halls/ring"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 15 do
			local a = i / 16 * TAU
			points[i + 1] = { math.cos(a) * 3.8, math.sin(a) * 3.8, 0 }
		end
		local ring = Shape.tube(points, 0.85, { sides = 10, closed = true, smooth = 2, colour = Yellow.RED })
		ring:Paint(function(x, y, _, _, _, _, old)
			local part = (math.atan2(y, x) / TAU * 4 + 0.25) % 1
			return if part < 0.5 then Yellow.CREAM else old
		end)
		local more = Shape.new()
		for i = 0, 3 do
			local a = (i + 0.5) / 4 * TAU
			local rope = {}
			for k = 0, 4 do
				local b = a + (k / 4 - 0.5) * TAU / 4
				local r = 4.7 + math.sin(k / 4 * math.pi) * 0.55
				rope[k + 1] = { math.cos(b) * r, math.sin(b) * r, 0 }
			end
			more:Add(Shape.tube(rope, 0.14, { sides = 5, smooth = 2, colour = Yellow.WATER }))
		end
		return Yellow.with(make, Yellow.lit(ring, { deep = 0.4 }), more)
	end,

	-- The glow ring of the dive: a round lamp tube in its holder. 9 studs across.
	["halls/glow"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 31 do
			local a = i / 32 * TAU
			points[i + 1] = { math.cos(a) * 3.7, math.sin(a) * 3.7, 0 }
		end
		local light = Shape.tube(points, 0.42, { sides = 8, closed = true, smooth = 1, colour = 0xFFF0A0 })
		local more = Shape.new()
		for i = 0, 3 do
			local a = (i + 0.5) / 4 * TAU
			more:Add(
				Yellow.box(Shape, 1.3, 1.5, 1.2, Yellow.RED):Turn(0, 0, math.deg(a)),
				math.cos(a) * 3.7,
				math.sin(a) * 3.7,
				0
			)
		end
		return {
			make.Craft.piece(Yellow.lit(more), "Plaster", { tile = false }),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- In the way: a dust bunny that has been under the bed for too long. Radius 3.
	["halls/dust"] = function(make)
		local Shape = make.Shape
		local fluff = Shape.ball(5.4, 5):Paint(function(_, y, _, _, ny)
			return Shape.Colour.mix(0x7E56A8, 0xD9B4EE, math.clamp(0.45 + ny * 0.5 + y * 0.03, 0, 1))
		end)
		local more = Shape.new()
		for i = 0, 11 do -- tufts all round, so that it is no ball
			local a, up = i * 2.4, 1 - (i + 0.5) / 7
			local flat = math.sqrt(1 - up * up)
			local x, y, z = math.cos(a) * flat, up, math.sin(a) * flat
			if z < 0.55 then
				more:Add(
					Shape.ball(2.3, 2):Paint(Shape.Colour.mix(0x7E56A8, 0xCFA6E6, 0.5 + up * 0.5)),
					x * 2.35,
					y * 2.35,
					z * 2.35
				)
			end
		end
		for side = -1, 1, 2 do
			more:Add(
				Shape.ball(Vector3.new(1.3, 3.8, 0.9), 4):Paint(0xB98AD6):Turn(0, 0, -side * 24),
				side * 1.5,
				3.7,
				-0.2
			)
			more:Add(
				Shape.ball(Vector3.new(0.6, 2.6, 0.3), 3):Paint(0xFF9CC0):Turn(0, 0, -side * 24),
				side * 1.52,
				3.6,
				0.22
			)
			Yellow.on(
				fluff,
				Yellow.line(Shape, { { -0.85, side * 0.4 }, { 0.85, -side * 0.4 } }, 0.42, Yellow.INK),
				side * 1.05,
				1.45,
				more,
				0.3
			)
		end
		Yellow.face(Shape, fluff, more, {
			size = 1.4,
			apart = 1,
			y = 0.4,
			iris = 0xFFB02E,
			mouth = false,
			cheeks = false,
			lift = 0.1,
			points = 16,
		})
		Yellow.on(
			fluff,
			Yellow.line(
				Shape,
				{ { -0.8, -0.3 }, { -0.3, 0.12 }, { 0.3, 0.12 }, { 0.8, -0.3 } },
				0.3,
				Yellow.INK
			),
			0,
			-1.1,
			more,
			0.12
		)
		return Yellow.with(make, fluff:Calm(0.8), more:Calm(0.8))
	end,

	-- A nest: a laundry basket with a towel. 7 studs across, its bowl at 1.2.
	["halls/nest"] = function(make)
		local Shape = make.Shape
		local basket = Shape.lathe({
			{ 0, 0 },
			{ 2.4, 0, true },
			{ 2.9, 1.2 },
			{ 3.3, 2.4, true },
			{ 3.6, 2.5 },
			{ 3.6, 2.9 },
			{ 3.1, 2.9 },
			{ 2.2, 1.5 },
			{ 0, 1.1 },
		}, { sides = 24, smooth = 1, colour = Yellow.WATER })
		basket:Split(function(_, y)
			return y - 2.42
		end, function()
			return Yellow.CREAM
		end)
		local more = Shape.new()
		for i = 0, 11 do -- holes in its side
			local a = i / 12 * TAU
			more:Add(
				Yellow.disc(Shape, 0.55, 1.1, Yellow.DEEP, 8):Turn(-20, 0, 0):Turn(0, 90 - math.deg(a), 0),
				math.cos(a) * 2.98,
				1.25,
				math.sin(a) * 2.98
			)
		end
		more:Add(
			Yellow.lit(Shape.ball(Vector3.new(4.6, 1, 4.4), 4):Paint(Yellow.RED), { deep = 0.4 }),
			0,
			1.35,
			0
		)
		return Yellow.with(make, Yellow.lit(basket, { deep = 0.5 }), more)
	end,

	-- The weather beside the way, before eggs dresses it: soap bubbles that go round. Radius 5.
	["halls/cell"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 5 do
			local a = i / 6 * TAU
			out:Add(
				Shape.ball(1.3 + i % 3 * 0.55, 3):Paint(function(_, y, _, _, ny)
					return Shape.Colour.mix(0x4FD3D0, 0xFFFFFF, math.clamp(0.5 + ny * 0.5 + y * 0.1, 0, 1))
				end),
				math.cos(a) * 3.4,
				math.sin(a) * 3.4,
				math.sin(a * 2)
			)
		end
		return Yellow.with(make, out:Calm(0.8))
	end,
}, { "halls/ring" })
