--[[
	Who learns at the Star Academy, on y = 0, front +z.
		pupil, pupil_two      a kitten and a bunny in cloaks and hats too large for them, a wand in the right paw; 17 high with the hat
		librarian             a mouse with a bun and a chain on her spectacles, one finger at her mouth; 12 high. Very small, very loud
		book_left, book_right     the two halves of an open book, hinged at 0 along z, lying flat: they are the wings of the books that fly
		frog                  from the potions class, hovering, green for a reason. Radius 3
		broom                 28 long along z, its bristles at -z
]]
local Skin = require(script.Parent.Parent.Skin)
local Spell = require(script.Parent.Parent.Spell)

-- A small body in a cloak: a bell, sleeves, a large head on it.
local function pupil(bunny: boolean)
	return function(make)
		local Shape = make.Shape
		local fur = if bunny then 0xFFF1E4 else 0xF2A85A
		local cloak = if bunny then 0x3E7FC4 else Spell.WINE
		local list = {
			{ 0, 8.6, 0, 4 },
			{ -2, 7.6, 1.2, 2.4 },
			{ 2, 7.6, 1.2, 2.4 },
			{ 0, 7.4, 2.2, 2 },
		}
		if bunny then
			table.insert(list, { -2, 11, -0.6, 1.4, -5.4, 13.4, -1, 1.1 })
			table.insert(list, { 2, 11, -0.6, 1.4, 5.4, 13.4, -1, 1.1 })
		else
			table.insert(list, { -2.6, 10.4, 0, 1.7, -4.3, 13.2, -0.2, 0.5 })
			table.insert(list, { 2.6, 10.4, 0, 1.7, 4.3, 13.2, -0.2, 0.5 })
		end
		local field = Skin.field(list, 0.5)
		local out =
			Skin.make(Shape, field, { detail = 7, centre = { 0, 8.8, 0.3 }, reach = 11, colour = fur })
		out:Paint(function(x, y, z)
			local muzzle =
				math.clamp(1.6 - math.sqrt(x * x * 0.4 + (y - 7) ^ 2) * 0.7 + (z - 3.4) * 0.3, 0, 1)
			local c = Shape.Colour.mix(fur, 0xFFFFFF, muzzle * 0.85)
			if not bunny and y > 9.6 and math.abs(x) < 1.8 and math.floor(x * 1.6 + 0.5) % 2 == 0 then
				c = 0xC87832
			end
			return c
		end)
		Spell.lit(out, { deep = 0.42, calm = 0.75 })
		local body = out:Clone()
		local more = Shape.new()
		Spell.face(Shape, body, more, {
			size = 1.9,
			apart = 1.75,
			y = 8.8,
			iris = if bunny then 0xE0588A else 0x2FA88A,
			mouth = "sing",
			wide = 1.5,
			low = 1.5,
			points = 16,
			lift = 0.1,
		})
		Spell.on(body, Spell.disc(Shape, 0.8, 0.55, 0xE86A7C, 10), 0, 7.75, more, 0.12)
		local gown = Shape.lathe(
			{ { 0, 0 }, { 4.6, 0, true }, { 4.4, 0.5 }, { 3, 3 }, { 2, 5.4 }, { 0, 6 } },
			{
				sides = 18,
				smooth = 1,
				colour = cloak,
				wave = function(angle: number, share: number)
					return 1 + 0.07 * math.cos(angle * 7) * math.clamp(1 - share * 1.3, 0, 1)
				end,
			}
		)
		gown:Paint(function(_, y)
			return if y < 0.55 then Spell.GOLD else cloak
		end)
		more:Add(Spell.lit(gown, { deep = 0.5 }))
		-- Sleeves, and paws that come out of them; the right one holds the wand up.
		for side = -1, 1, 2 do
			local up = side > 0
			local hand = if up then { 5, 6.4, 2.2 } else { -3.6, 2.8, 2.6 }
			more:Add(Spell.lit(
				Shape.tube({ { side * 1.8, 4.6, 0.4 }, hand }, function(t)
					return 0.9 + 0.8 * t
				end, { sides = 7, colour = cloak }),
				{ deep = 0.5 }
			))
			more:Add(
				Spell.lit(Shape.ball(2, 2):Paint(fur):Soft(180), { deep = 0.4 }),
				hand[1] * 1.06,
				hand[2] * 1.03,
				hand[3] * 1.1
			)
		end
		more:Add(
			Spell.lit(
				Shape.tube({ { 5, 6, 2.6 }, { 6.4, 11.4, 4 } }, 0.32, { sides = 6, colour = Spell.WOOD }),
				{ deep = 0.4 }
			)
		)
		more:Add(
			Spell.lit(Spell.star(Shape, 1.4, 0.5, Spell.GOLD), { deep = 0.2 }):Turn(0, 0, -14),
			6.6,
			12.2,
			4.2
		)
		-- The hat: down to the brows.
		more:Add(
			Spell.hat(
				Shape,
				11,
				8.6,
				if bunny then -2.6 else 2.8,
				if bunny then 0x2C4E9C else Spell.DEEP,
				Spell.GOLD
			)
				:Turn(-8, 0, if bunny then 7 else -7),
			0,
			10.7,
			-0.3
		)
		return Spell.with(make, out, more)
	end
end

local function librarian(make)
	local Shape = make.Shape
	local FUR = 0xB9A7C4
	local field = Skin.field({
		{ 0, 7.4, 0, 2.7 },
		{ 0, 6.6, 1.6, 2, 0, 6.2, 3.4, 1 },
		{ -1.3, 6.4, 1.4, 1.3 },
		{ 1.3, 6.4, 1.4, 1.3 },
	}, 0.4)
	local out = Skin.make(Shape, field, { detail = 7, centre = { 0, 7.2, 0.4 }, reach = 8, colour = FUR })
	Spell.lit(out, { deep = 0.45 })
	local body = out:Clone()
	local more = Shape.new()
	for side = -1, 1, 2 do
		local ear = Shape.lathe(
			{ { 0, -0.3 }, { 2, -0.3 }, { 2.2, 0.1 }, { 1.7, 0.3, true }, { 0, 0.1 } },
			{ sides = 16, colour = FUR }
		)
		ear:Turn(90, 0, 0)
		ear:Add(Spell.disc(Shape, 3, 3, 0xF7A8B4, 14), 0, 0, 0.32)
		more:Add(Spell.lit(ear, { deep = 0.4 }):Turn(0, side * 12, 0), side * 2.9, 9.8, -0.6)
		-- Spectacles on the nose, eyes that see everything over them.
		local eye = Spell.disc(Shape, 1.2, 1.4, Spell.INK, 12)
		eye:Add(Spell.disc(Shape, 0.44, 0.44, 0xFFFFFF, 8), -0.2, 0.26, 0.05)
		Spell.on(body, eye, side * 1.15, 7.9, more, 0.1)
		Spell.on(
			body,
			Spell.line(Shape, { { -0.8, side * 0.3 }, { 0.8, -side * 0.3 } }, 0.36, Spell.INK),
			side * 1.2,
			9.1,
			more,
			0.12
		)
		local rim = {}
		for i = 0, 9 do
			local a = i / 10 * 2 * math.pi
			rim[i + 1] = { side * 1.15 + math.cos(a) * 0.86, 6.8 + math.sin(a) * 0.66, 3.3 }
		end
		more:Add(Shape.tube(rim, 0.13, { sides = 5, smooth = 1, closed = true, colour = Spell.GOLD }))
	end
	more:Add(Shape.ball(0.8, 2):Paint(0xF0607A), 0, 6.4, 4.4)
	-- Her bun, with a pencil through it.
	more:Add(Spell.lit(Shape.ball(2.8, 4):Paint(0x7E6A92):Soft(180), { deep = 0.5 }), 0, 10.8, -0.6)
	more:Add(
		Spell.lit(
			Shape.tube(
				{ { -2.6, 10.2, -0.6 }, { 2.6, 11.6, -0.6 } },
				0.24,
				{ sides = 6, colour = Spell.GOLD }
			)
		)
	)
	local dress = Shape.lathe(
		{ { 0, 0 }, { 3.4, 0, true }, { 3, 1 }, { 1.7, 4 }, { 1.6, 5 }, { 0, 5.6 } },
		{ sides = 18, smooth = 2, colour = Spell.MOSS }
	)
	more:Add(Spell.lit(dress, { deep = 0.5 }))
	more:Add(
		Spell.lit(
			Shape.lathe(
				{ { 1.4, 4.6 }, { 2.2, 4.4 }, { 2, 5.2 }, { 1.4, 5.4 } },
				{ sides = 14, colour = Spell.WAX, open = true }
			):Outward(),
			{ deep = 0.35 }
		)
	)
	-- One finger at her mouth, the other hand on her hip.
	more:Add(
		Spell.lit(
			Shape.tube(
				{ { 1.6, 4.2, 0.6 }, { 3.2, 4.2, 2.6 }, { 0.7, 5, 4.2 } },
				0.62,
				{ sides = 8, smooth = 3, colour = Spell.MOSS }
			),
			{ deep = 0.5 }
		)
	)
	more:Add(
		Spell.lit(
			Shape.tube({ { 0.7, 5, 4.2 }, { 0.2, 6.1, 4.7 } }, 0.4, { sides = 7, colour = FUR }),
			{ deep = 0.4 }
		)
	)
	more:Add(
		Spell.lit(
			Shape.tube(
				{ { -1.6, 4.2, 0.4 }, { -3.8, 3.4, 0.4 }, { -2.2, 2.2, 1.2 } },
				0.62,
				{ sides = 8, smooth = 3, colour = Spell.MOSS }
			),
			{ deep = 0.5 }
		)
	)
	return Spell.with(make, out, more)
end

local function half(side: number)
	return function(make)
		local Shape = make.Shape
		local out = Shape.new()
		-- Cover below, a cushion of pages on it that is thick at the back.
		out:Add(Shape.box(Vector3.new(11, 0.7, 15), { round = 0.3, colour = Spell.WINE }), 5.5, -0.5, 0)
		local pages = Shape.sheet(10.2, 13.8, {
			cells = { 5, 1 },
			thick = 0.5,
			colour = Spell.PAGE,
			height = function(u)
				return 0.4 + 1.3 * math.sin(math.min(1, u * 1.3 + 0.12) * math.pi) ^ 0.8 * (1 - 0.6 * u)
			end,
		})
		out:Add(pages, 5.4, 0, 0)
		-- What is written in it: lines, and a picture of a star.
		for i = 0, 3 do
			out:Add(
				Spell.lit(Shape.box(Vector3.new(6 - i % 2 * 1.6, 0.16, 0.5), { colour = 0xA98C78 })),
				5.6,
				1.36,
				-4.6 + i * 1.5
			)
		end
		out:Add(Spell.star(Shape, 1.9, 0.3, Spell.GOLD):Turn(-90, 0, 0), 5.6, 1.5, 3.6)
		-- Eyes on the back, so that one knows from below that it is alive.
		local eye = Spell.eye(Shape, 3, { iris = 0x2FA88A, points = 14 })
		out:Add(eye:Turn(90, 0, 0), 3.6, -0.92, 2.4)
		out:Add(Shape.box(Vector3.new(9.4, 0.2, 0.7), { colour = Spell.GOLD }), 5.6, -0.92, -5.8)
		Spell.lit(out, { deep = 0.35 })
		if side < 0 then
			out:Mirror("x")
		end
		return Spell.with(make, out)
	end
end

local function frog(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ 0, -0.4, 0, 2.3 },
		{ -1.1, 1.5, 0.7, 1 },
		{ 1.1, 1.5, 0.7, 1 },
		{ 0, 0.1, 1.2, 1.6 },
	}, 0.35)
	local out = Skin.make(Shape, field, { detail = 7, centre = { 0, 0, 0.2 }, reach = 6, colour = 0x6FCB4A })
	out:Paint(function(x, y, z)
		local spot = math.sin(x * 2.6 + 1) * math.cos(y * 2.4) * math.sin(z * 2.2 + 0.6)
		return if y < -1 and z > 0 then 0xE6F7A8 elseif spot > 0.42 then 0x3E9A44 else 0x6FCB4A
	end)
	Spell.lit(out, { deep = 0.45 })
	local body = out:Clone()
	local more = Shape.new()
	for side = -1, 1, 2 do
		Spell.on(body, Spell.eye(Shape, 1.15, { iris = 0xF0A020, points = 14 }), side * 1.15, 1.6, more, 0.08)
		more:Add(
			Spell.lit(
				Shape.tube(
					{ { side * 1.4, -1.2, 0.8 }, { side * 2.8, -1.6, 1.2 }, { side * 2.4, -3, 1.6 } },
					0.42,
					{ sides = 7, smooth = 3, colour = 0x6FCB4A }
				),
				{ deep = 0.4 }
			)
		)
	end
	Spell.on(
		body,
		Spell.line(
			Shape,
			{ { -1.4, 0.16 }, { -0.7, -0.14 }, { 0, 0 }, { 0.7, -0.14 }, { 1.4, 0.16 } },
			0.22,
			0x1F5A3A
		),
		0,
		-0.1,
		more,
		0.08
	)
	-- A crown, because he insists on it.
	more:Add(
		Spell.lit(
			Shape.lathe({ { 0.9, 0 }, { 1.05, 0.9, true }, { 0.85, 0.9, true }, { 0.7, 0 } }, {
				sides = 15,
				colour = Spell.GOLD,
				open = true,
			}):Outward(),
			{ deep = 0.3 }
		),
		0,
		2.4,
		0
	)
	return Spell.with(make, out, more)
end

local function broom(make)
	local Shape = make.Shape
	local out = Shape.tube(
		{ { 0, 0, -6 }, { 0, 0.6, 4 }, { 0, 0, 14 }, { 0, 1.6, 20 } },
		0.8,
		{ sides = 8, smooth = 3, colour = Spell.WOOD }
	)
	local brush = Shape.lathe(
		{ { 0, 0 }, { 1.4, 0.4 }, { 1.7, 2.4 }, { 4.2, 8 }, { 4.6, 12 }, { 3.6, 14.4, true }, { 0, 12.4 } },
		{
			sides = 22,
			smooth = 2,
			colour = 0xE8B458,
			wave = function(angle: number, share: number)
				return 1 + 0.09 * math.cos(angle * 11) * share
			end,
		}
	)
	out:Add(brush:Turn(-90, 0, 0), 0, 0, -4)
	out:Add(Shape.tube({ { 0, 0, -6.6 }, { 0, 0, -7.6 } }, 2.5, { sides = 14, colour = Spell.WINE }))
	return Spell.with(make, Spell.lit(out, { deep = 0.5 }))
end

return {
	["academy/pupil"] = { landmark = true, make = pupil(false) },
	["academy/pupil_two"] = { landmark = true, make = pupil(true) },
	["academy/librarian"] = { landmark = true, make = librarian },
	["academy/book_left"] = half(-1),
	["academy/book_right"] = half(1),
	["academy/frog"] = frog,
	["academy/broom"] = broom,
}
