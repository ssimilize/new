-- Who lives here besides the dragon: knights no taller than a boot, their marshmallows, a baby dragon, flames with faces. All face +z.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Stone = require(script.Parent.Parent.Stone)

local STEEL, STEEL_DARK = 0xCFCBFF, 0x7F78D8

-- ─── Knights: 14 tall with their plume, on 0. The right paw holds a lance (a thing of its own) at (4.1, 6.4, 2.6) ─────

local KNIGHTS = {
	cat = { fur = 0xFFC078, coat = 0x2F8FE8, trim = Stone.GOLD, plume = 0xFFD13E, iris = 0x2FA85A },
	bunny = { fur = 0xFFF0F2, coat = 0x24B58E, trim = Stone.CREAM, plume = 0xFF5C8A, iris = 0x8A5BFF },
}

local function knight(kind: string)
	local own = KNIGHTS[kind]
	return function(make)
		local Shape = make.Shape
		-- A coat with folds over a skirt of mail, a belt of gold.
		local body = Shape.lathe({
			{ 0, 0.5 },
			{ 3, 0.5, true },
			{ 3.1, 1.2, true },
			{ 2.75, 1.3, true },
			{ 2.5, 3 },
			{ 2.2, 4.6 },
			{ 1.9, 6.4 },
			{ 0, 7 },
		}, {
			sides = 22,
			smooth = 1,
			colour = own.coat,
			wave = function(angle, share)
				return 1 + 0.06 * math.cos(angle * 8) * math.clamp(1.1 - share * 1.4, 0, 1)
			end,
		})
		body:Split(function(_, y)
			return 1.25 - y
		end, function()
			return STEEL_DARK
		end)
		body:Split(function(_, y)
			return 0.32 - math.abs(y - 3.7)
		end, function()
			return own.trim
		end)
		for side = -1, 1, 2 do
			body:Add(Shape.ball(Vector3.new(1.9, 1.3, 2.6), 3):Paint(STEEL), side * 1.3, 0.6, 0.8)
		end
		local head = Skin.make(
			Shape,
			Skin.field({ { 0, 9.3, 0, 3.05 }, { -1, 8.4, 1.2, 1.9 }, { 1, 8.4, 1.2, 1.9 } }, 0.35),
			{ detail = 4, centre = { 0, 9, 0.2 }, reach = 8, colour = own.fur }
		)
		Stone.lit(body, { deep = 0.55 })
		Stone.lit(head, { deep = 0.45 })
		local more = Shape.new()
		-- A pot for a helmet, its visor pushed up, much too large.
		local pot = Shape.lathe({
			{ 0, 10.8 },
			{ 3.1, 10.1, true },
			{ 3.6, 10.1, true },
			{ 3.6, 11, true },
			{ 3.35, 11.1 },
			{ 3.1, 12.4 },
			{ 1.8, 13.7 },
			{ 0, 14 },
		}, { sides = 18, colour = STEEL })
		pot:Split(function(_, y)
			return 11.05 - y
		end, function()
			return own.trim
		end)
		pot:Add(
			Shape.tube(
				{ { -3, 12, 1 }, { -2, 12.3, 2.9 }, { 0, 12.4, 3.6 }, { 2, 12.3, 2.9 }, { 3, 12, 1 } },
				0.62,
				{
					sides = 6,
					smooth = 2,
					flat = 0.5,
					colour = STEEL_DARK,
				}
			)
		)
		more:Add(Stone.lit(pot, { deep = 0.4 }):Turn(-9, 0, 0):Move(0, 0.3, 1.2))
		-- The ears come out through it.
		for side = -1, 1, 2 do
			local ear
			if kind == "cat" then
				ear = Shape.lathe(
					{ { 1.3, 0 }, { 0.9, 1.2 }, { 0.25, 2.3 }, { 0, 2.4 } },
					{ sides = 9, smooth = 1, colour = own.fur }
				)
					:Scale(1, 1, 0.7)
					:Turn(0, 0, -side * 26)
					:Move(side * 2.5, 12.7, -0.6)
			else
				ear = Shape.tube(
					{ { side * 1.8, 12.8, -0.7 }, { side * 2.5, 15.2, -0.9 }, { side * 4.2, 16.6, -0.4 } },
					function(t)
						return 0.75 + 0.3 * math.sin(t * math.pi)
					end,
					{ sides = 8, smooth = 3, colour = own.fur }
				)
			end
			more:Add(Stone.lit(ear, { deep = 0.4 }))
			-- Arms: the left one behind its shield, the right one up at the lance.
			local arm = if side < 0
				then { { -1.7, 6.2, 0.4 }, { -3.2, 5.4, 1.2 }, { -2.9, 4.6, 2.4 } }
				else { { 1.7, 6.2, 0.4 }, { 3.5, 5.3, 1.2 }, { 4.1, 6.3, 2.5 } }
			local sleeve = Shape.tube(arm, 0.72, { sides = 8, smooth = 2, colour = STEEL })
			sleeve:Add(Shape.ball(1.7, 3):Paint(own.fur), arm[3][1], arm[3][2], arm[3][3])
			more:Add(Stone.lit(sleeve, { deep = 0.5 }))
		end
		local plume = Shape.tube(
			{ { 0, 13.8, -0.4 }, { 0, 15.8, -0.8 }, { 0, 16.2, -3 }, { 0, 14.2, -4.4 } },
			function(t)
				return 0.35 + 0.75 * math.sin(math.min(1, t * 1.1 + 0.1) * math.pi) ^ 0.7
			end,
			{ sides = 7, smooth = 3, colour = own.plume }
		)
		more:Add(Stone.lit(plume, { deep = 0.45 }))
		-- The shield: round, with the coat of arms of the guard: a marshmallow with a face.
		local shield = Shape.lathe(
			{ { 2.15, 0 }, { 2.25, 0.3, true }, { 1.85, 0.5, true }, { 0, 0.75 } },
			{ sides = 18, colour = own.trim }
		):Turn(90, 0, 0)
		shield:Split(function(x, y, z)
			return math.min(1.8 - math.sqrt(x * x + y * y), z - 0.35)
		end, function()
			return own.coat
		end)
		Stone.lit(shield, { deep = 0.35 })
		shield:Add(Stone.flat(Shape, Shape.Outline.rect(1.7, 1.6, 0.5, 2), 0xFFFAF2), 0, 0, 0.8)
		for side = -1, 1, 2 do
			shield:Add(Stone.disc(Shape, 0.26, 0.36, Stone.INK, 8), side * 0.36, 0.1, 0.84)
		end
		shield:Add(Stone.bowl(Shape, 0.4, 0.26, Stone.MOUTH, 8), 0, -0.16, 0.84)
		more:Add(shield:Turn(0, -14, 0), -2.9, 4.5, 2.7)
		Stone.face(Shape, head, more, {
			size = 1.6,
			apart = 1.35,
			y = 9.1,
			iris = own.iris,
			mouth = "cat",
			wide = 1.1,
			low = 1.35,
			points = 14,
			cheek = Stone.CHEEK,
		})
		Stone.on(head, Shape.ball(Vector3.new(0.75, 0.5, 0.5), 2):Paint(0xFF6E8E), 0, 8.35, more, 0.1)
		return Stone.with(make, body:Add(head), more)
	end
end

-- A lance, 20 long, held at 0: from -5 to 15. What is roasted sits at 15.5.
local function lance(make)
	local Shape = make.Shape
	local out = Shape.tube({ { 0, -5, 0 }, { 0, 15, 0 } }, function(t)
		return 0.5 - 0.28 * t
	end, { sides = 8, cap = "flat", colour = Stone.CREAM })
	for k = 0, 9 do
		out:Split(function(x, y, z)
			return 0.32 - math.abs(y - (-3.77 + k * 1.97) - math.atan2(z, x) * 0.25)
		end, function()
			return 0xFF5470
		end)
	end
	out:Add(
		Shape.lathe({ { 0.5, 0 }, { 1.5, -1.2, true }, { 0.4, -0.7 } }, { sides = 10, colour = Stone.GOLD }),
		0,
		2.4,
		0
	)
	return Stone.with(make, Stone.lit(out, { deep = 0.45 }))
end

-- What the whole business is about: 4.6 across, origin in its middle. Raw it is worried, roasted it is blissful.
local function mallow(done: boolean)
	return function(make)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 0, -2 },
			{ 1.7, -2 },
			{ 2.2, -1.5 },
			{ 2.3, 0 },
			{ 2.2, 1.5 },
			{ 1.7, 2 },
			{ 0, 2 },
		}, { sides = 18, smooth = 2, colour = if done then 0xFFC46A else 0xFFF8F2 })
		if done then
			-- Golden all over, darker where the fire licked it.
			out:Paint(function(x, y)
				return Shape.Colour.mix(
					0xFFD98C,
					0xC8702A,
					math.clamp(0.5 + y * 0.22 + math.sin(x * 2) * 0.12, 0, 1)
				)
			end)
		else
			-- Rose below and cream above, twisted: nobody shall take a white thing on a pole for a skull.
			out:Split(function(x, y)
				return -y - 0.35 + x * 0.22
			end, function()
				return 0xFF9DBE
			end)
			out:Paint(function(_, _, _, nx, ny, nz, old)
				local light = nx * -0.4 + ny * 0.6 + nz * 0.5
				return Shape.Colour.mix(old, 0xB48AE6, math.clamp(0.4 - light, 0, 1) * 0.5)
			end)
		end
		out:Calm(0.8)
		local more = Shape.new()
		Stone.face(Shape, out, more, {
			size = if done then 1.25 else 1,
			apart = if done then 0.95 else 0.85,
			y = 0.62,
			iris = 0x6A4AE0,
			look = { 0, 0.6 },
			eyes = if done then "happy" else "open",
			mouth = if done then "sing" else "smile",
			wide = if done then 1.3 else 0.8,
			low = if done then 0.75 else 1.2,
			points = 14,
			cheek = if done then 0xFF7A5A else Stone.CHEEK,
		})
		return Stone.with(make, out, more)
	end
end

-- ─── Fire: soft balls that fly in a row. 10 across ─────────────────────────────────

local function flame(hot: boolean)
	return function(make)
		local Shape = make.Shape
		local out = Shape.puff({
			{ 0, 0, 0, 4 },
			{ 2.4, 1.6, 1, 2.6 },
			{ -2.4, 1.2, -1, 2.8 },
			{ 0.6, -2.4, 1.2, 2.6 },
			{ -0.4, 3, -0.6, 2.4 },
		}, { detail = 4, blend = 0.12, colour = 0xFFFFFF })
		out:Paint(function(_, y, _, _, ny, nz)
			local t = math.clamp(0.5 + ny * 0.35 + nz * 0.2 + y * 0.04, 0, 1)
			return if hot
				then Shape.Colour.mix(0xFF8A1E, 0xFFC23A, t)
				else Shape.Colour.mix(0xF0402E, 0xFF9A2E, t)
		end)
		if hot then -- it glows
			return { make.Craft.piece(out:Calm(1), "Neon", { light = true }) }
		end
		return Stone.with(make, out:Calm(0.95))
	end
end

-- A piece of the stream he breathes: 64 long, from 0 to +z, ribs of yellow that wind around it.
local function jet(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 0 },
		{ 4, 1 },
		{ 6, 14 },
		{ 8, 32 },
		{ 10, 50 },
		{ 9, 60 },
		{ 0, 66 },
	}, {
		sides = 20,
		smooth = 2,
		colour = 0xFFFFFF,
		wave = function(angle, share)
			return 1 + 0.17 * math.cos(angle * 5 + share * 7)
		end,
	}):Turn(90, 0, 0)
	out:Paint(function(x, y, z)
		local rib = math.sqrt(x * x + y * y) / (5 + z * 0.09)
		local t = math.clamp((rib - 0.75) * 2.2, 0, 1)
		return Shape.Colour.mix(
			Shape.Colour.mix(0xF0402E, 0xFF8A22, math.clamp(t * 2, 0, 1)),
			0xFFE76E,
			math.clamp(t * 2 - 0.9, 0, 1)
		)
	end)
	return Stone.with(make, out:Calm(1))
end

-- A flame in an iron basket that looks at whoever climbs: 30 tall, front +z.
local function torch(make)
	local Shape = make.Shape
	local fire = Shape.puff({
		{ 0, 0, 0, 8.4 },
		{ -1.6, 7, 0, 6 },
		{ 1.6, 12.4, -0.4, 4 },
		{ 0.2, 16.6, -0.6, 2.2 },
		{ 5.4, 5.6, -0.6, 3 },
		{ -6, 5.6, -0.6, 2.6 },
	}, { detail = 7, blend = 0.12, colour = 0xFFFFFF })
	fire:Paint(function(_, y, _, _, ny, nz)
		return Shape.Colour.mix(
			Shape.Colour.mix(0xFFE678, 0xFFA02E, math.clamp(y / 11, 0, 1)),
			0xF24A3A,
			math.clamp((y - 9) / 9 + ny * 0.1 - nz * 0.25, 0, 1)
		)
	end)
	fire:Calm(0.9)
	local more = Shape.new()
	Stone.face(Shape, fire, more, {
		size = 3.8,
		apart = 3.2,
		y = 5.4,
		iris = 0x8A3AD8,
		mouth = "sing",
		wide = 4,
		low = 3.3,
		points = 16,
		cheek = 0xFF7A4A,
		lift = 0.3,
	})
	-- The basket: a ring, six bars, a knob below.
	local iron = Shape.lathe(
		{ { 8, -5.8, true }, { 9, -5.8, true }, { 9, -4.2, true }, { 8, -4.2, true }, { 8, -5.8 } },
		{
			sides = 18,
			open = true,
			colour = Stone.IRON,
		}
	):Outward()
	for i = 0, 5 do
		local a = i / 6 * 2 * math.pi + 0.5
		local x, z = math.cos(a), math.sin(a)
		iron:Add(Shape.tube(
			{
				{ x * 9.4, -2.6, z * 9.4 },
				{ x * 8.4, -5.6, z * 8.4 },
				{ x * 5, -9, z * 5 },
				{ 0, -10.6, 0 },
			},
			0.75,
			{
				sides = 5,
				smooth = 2,
				colour = Stone.IRON,
			}
		))
	end
	iron:Add(Shape.ball(3.4, 3):Paint(Stone.GOLD), 0, -11.4, 0)
	return Stone.with(make, fire, more:Add(Stone.lit(iron, { deep = 0.5 })))
end

-- ─── A baby dragon: 11 long, all head and belly. Its wings are those of the large one, small ─────

local function baby(make)
	local Shape = make.Shape
	local MINT, PALE = 0x2CC9B2, 0xFFF0B4
	local field = Skin.field({
		{ 0, 0, 0, 2.7 },
		{ 0, 0.2, -2.4, 1.9 },
		{ 0, 3.5, 2.6, 2.9 },
		{ 0, 2.7, 5, 1.75 },
		{ -1.5, 2.6, 3.4, 1.5 },
		{ 1.5, 2.6, 3.4, 1.5 },
	}, 0.45)
	local out = Skin.make(Shape, field, { detail = 8, centre = { 0, 1.7, 1.6 }, reach = 11, colour = MINT })
	out:Split(function(x, y, z)
		return math.min(-(y - 0.7) - math.abs(x) * 0.35 + math.max(0, z - 2) * 0.5, 2.1 - y)
	end, function()
		return PALE
	end)
	Skin.smooth(out, field, 0.2)
	out:Add(Shape.tube({ { 0, 0, -3.4 }, { 0, -0.2, -5.6 }, { 0, 1.2, -7.6 } }, function(t)
		return 1.25 * (1 - t) + 0.3
	end, { sides = 9, smooth = 3, colour = MINT }))
	for side = -1, 1, 2 do
		for z = -1, 1, 2 do
			out:Add(Shape.ball(Vector3.new(1.7, 2, 2.2), 3):Paint(MINT), side * 1.5, -2.2, z * 1.6 + 0.4)
		end
	end
	Stone.lit(out, { deep = 0.5, calm = 0.7 })
	local more = Shape.new()
	Stone.face(Shape, out, more, {
		size = 2,
		apart = 1.5,
		y = 4.5,
		iris = 0xFF8A2E,
		mouth = "sing",
		wide = 1.4,
		low = 2.1,
		points = 18,
		cheeks = false,
	})
	for side = -1, 1, 2 do
		Stone.on(out, Stone.disc(Shape, 0.36, 0.45, 0x0E5A78, 8), side * 0.6, 3.6, more, 0.05)
		Stone.on(out, Stone.disc(Shape, 1.1, 0.7, Stone.CHEEK, 12), side * 2.1, 3, more, 0.06)
		local horn = Shape.tube(
			{ { side * 1.2, 5.8, 1.8 }, { side * 1.7, 7, 1.2 }, { side * 1.6, 7.9, 0.3 } },
			function(t)
				return 0.55 * (1 - t) + 0.1
			end,
			{ sides = 7, smooth = 2, colour = 0xFFF0CE }
		)
		more:Add(Stone.lit(horn, { deep = 0.4 }))
	end
	for i, p in { { 5.9, 0.6 }, { 3.6, -0.8 }, { 2.4, -2.2 }, { 1.7, -3.8 } } do
		more:Add(
			Stone.lit(
				Shape.lathe({ { 0.6, 0 }, { 0.1, 1.3 }, { 0, 1.35 } }, { sides = 6, colour = 0xFFC23A }),
				{ deep = 0.4 }
			):Turn(-30 - i * 4, 0, 0),
			0,
			p[1] - 0.2,
			p[2]
		)
	end
	return Stone.with(make, out, more)
end

return Far.Recipes({
	["castle/knight_cat"] = { landmark = true, make = knight("cat") },
	["castle/knight_bunny"] = { landmark = true, make = knight("bunny") },
	["castle/lance"] = lance,
	["castle/mallow"] = mallow(false),
	["castle/mallow_done"] = mallow(true),
	["castle/flame"] = flame(false),
	["castle/flame_hot"] = flame(true),
	["castle/jet"] = jet,
	["castle/torch"] = { landmark = true, make = torch },
	["castle/baby"] = { landmark = true, make = baby },
}, { { "castle/torch", 0.02 } }, {
	["castle/knight_cat"] = 0.006,
	["castle/knight_bunny"] = 0.006,
	["castle/baby"] = 0.008,
	["castle/torch"] = 0.006,
	["castle/mallow"] = 0.006,
})
