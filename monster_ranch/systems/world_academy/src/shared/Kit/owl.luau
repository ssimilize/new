--[[
	The giant of the Star Academy: the professor, an owl, large, warm and always tired. Pieces for client/Owl.luau, front +z:
		owl                      his body, feet on y = 0, 34 wide, 30 high: down on the chest in rows, a velvet waistcoat with a watch
		owl_head                 y = 0 is his neck, around which the whole head can turn once and more; 32 wide, 24 high, ears and beak
		owl_sleep, owl_wide      faces laid on the head: lids shut; eyes as large as ponds
		owl_wing                 the left wing (+x), its shoulder at 0, hanging down; the right one is the same turned by half a circle
		owl_hat                  his hat, y = 0 is where it sits
		owl_glasses              two half moons on the beak
		bubble                   what one blows when one sleeps, 10 across
		teapot                   what he becomes when pupils practise: 46 wide, on y = 0, with his eyes, his hat for a lid
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Spell = require(script.Parent.Parent.Spell)

local BODY = Skin.field({
	{ 0, 13, 0, 13.4 },
	{ 0, 21, -0.4, 10.4 },
	{ 0, 9, 3, 11.6 },
	{ -7, 6, 3, 7 },
	{ 7, 6, 3, 7 },
	-- A tail to sit on.
	{ 0, 5, -10, 5, 0, 2.6, -17, 3.4 },
}, 1.8)

-- Down like tiles: every row a half tile further, `out` = 0 at the root of a feather, 1 at its rim.
local function down(x: number, y: number, z: number): (number, number)
	local row = (33 - y) / 4.2
	local n = math.floor(row)
	local a = math.atan2(x, z) / math.pi * 9 + (n % 2) * 0.5
	local side = math.abs((a % 1) - 0.5) * 2
	local v = row - n
	-- The rim is a bow: lower in the middle of a feather.
	local edge = v + 0.34 * side * side
	return math.clamp(edge, 0, 1.3), side
end

local function owl(make)
	local Shape = make.Shape
	local out = Skin.make(Shape, BODY, { detail = 11, centre = { 0, 13, 0 }, reach = 28, colour = Spell.OWL })
	local field = BODY
	out:Paint(function(x, y, z)
		local rim = down(x, y, z)
		local chest = math.clamp((z - 2 - math.abs(x) * 0.42) * 0.3, 0, 1)
		local base = Shape.Colour.mix(Spell.OWL, Spell.DOWN, chest)
		return Shape.Colour.mix(
			base,
			if chest > 0.4 then 0xD9A878 else Spell.OWLDARK,
			math.clamp((rim - 0.72) * 1.8, 0, 0.75)
		)
	end)
	-- A waistcoat of velvet, open at the neck.
	out:Split(function(x, y, z)
		return math.min(y - 5.4, 19 - y - math.max(0, 5 - math.abs(x)) * 1.5 * (if z > 0 then 1 else 0), 60)
	end, function()
		return Spell.VELVET
	end)
	out:Split(function(x, y, z)
		return if z > 0 then math.min(1.15 - math.abs(x), y - 5.4, 13.4 - y) else -1
	end, function()
		return Spell.DEEP
	end)
	Skin.smooth(out, field, 0.6)
	Spell.lit(out, { deep = 0.55, calm = 0.6 })
	local body = out:Clone()
	local more = Shape.new()
	-- Buttons, a chain of gold with a watch that shows a star.
	for i = 0, 2 do
		Spell.on(
			body,
			Spell.lit(Shape.ball(Vector3.new(1.7, 1.7, 0.9), 2):Paint(Spell.GOLD), { deep = 0.35 }),
			0,
			7.4 + i * 2.8,
			more,
			0.3
		)
	end
	local chain = {}
	for i = 0, 6 do
		local x = 1 + i * 1.35
		local y = 10.4 - 2.2 * math.sin(i / 6 * math.pi)
		chain[i + 1] = { x, y, (body:Front(x, y) or 14) + 0.3 }
	end
	more:Add(
		Spell.lit(Shape.tube(chain, 0.3, { sides = 5, smooth = 2, colour = Spell.GOLD }), { deep = 0.35 })
	)
	local watch = Shape.lathe(
		{ { 0, -0.5 }, { 2.2, -0.5, true }, { 2.4, 0.3 }, { 0, 0.4 } },
		{ sides = 16, colour = Spell.GOLD }
	)
	watch:Turn(90, 0, 0)
	watch:Add(Spell.disc(Shape, 3.6, 3.6, 0xFFFBEC, 16), 0, 0, 0.52)
	watch:Add(Spell.star(Shape, 1.3, 0.2, Spell.WINE), 0, 0, 0.6)
	Spell.on(body, watch, 9.4, 9.2, more, 0.7)
	-- Feet with three toes, soft like slippers: they are slippers, with stars on them.
	for side = -1, 1, 2 do
		local shoe = Shape.ball(Vector3.new(9.4, 6, 12), 4):Paint(Spell.WINE):Soft(180)
		shoe:Add(Shape.ball(Vector3.new(7.4, 3.2, 4), 3):Paint(Spell.WAX):Soft(180), 0, 1.4, -3.4)
		more:Add(Spell.lit(shoe, { deep = 0.45 }):Turn(0, side * 12, 0), side * 6.8, 2.4, 12.4)
		more:Add(
			Spell.lit(Spell.star(Shape, 1.7, 0.6, Spell.GOLD), { deep = 0.3 }):Turn(-42, side * 12, 0),
			side * 7.4,
			4.7,
			16.6
		)
	end
	-- A scarf.
	local ring = {}
	for i = 0, 15 do
		local a = i / 16 * 2 * math.pi
		ring[i + 1] = { math.cos(a) * 10.4, 25.4 + 0.8 * math.sin(a), math.sin(a) * 9.8 }
	end
	local scarf = Shape.tube(ring, 2.6, { sides = 8, smooth = 1, closed = true, colour = Spell.MOSS })
	scarf:Paint(function(x, _, z)
		return if math.floor(math.atan2(z, x) / math.pi * 8) % 2 == 0 then Spell.MOSS else Spell.WAX
	end)
	more:Add(Spell.lit(scarf, { deep = 0.5 }))
	return Spell.with(make, out, more)
end

local HEAD = Skin.field({
	{ 0, 11, 0, 12 },
	{ -5.4, 10.6, 4.4, 9 },
	{ 5.4, 10.6, 4.4, 9 },
	{ 0, 7, 3, 9.6 },
	-- Ears: two tufts that point outwards.
	{ -7, 17.6, 0.4, 4.4, -13.4, 25.6, -0.6, 0.9 },
	{ 7, 17.6, 0.4, 4.4, 13.4, 25.6, -0.6, 0.9 },
}, 1.5)

local function headskin(Shape: any): any
	return Skin.make(Shape, HEAD, { detail = 11, centre = { 0, 12, 0.6 }, reach = 28, colour = Spell.OWL })
end

local function head(make)
	local Shape = make.Shape
	local out = headskin(Shape)
	-- Two pale discs around the eyes, with rays at the rim.
	out:Paint(function(x, y, z)
		local far = 99
		for side = -1, 1, 2 do
			far = math.min(far, math.sqrt((x - side * 6.2) ^ 2 + (y - 11) ^ 2))
		end
		local a = math.atan2(y - 11, math.abs(x) - 6.2)
		local wide = 8.6 + 0.6 * math.sin(a * 9)
		local pale = if z > 1 then math.clamp((wide - far) * 1.1, 0, 1) else 0
		local dark = if z > 1 then math.clamp(1 - math.abs(far - wide - 0.7) * 0.9, 0, 1) * 0.8 else 0
		local rim = down(x, y + 20, z)
		local base = Shape.Colour.mix(
			Spell.OWL,
			Spell.OWLDARK,
			math.clamp((rim - 0.8) * 1.4, 0, 0.5) + math.clamp((y - 19) * 0.12, 0, 0.6)
		)
		return Shape.Colour.mix(Shape.Colour.mix(base, Spell.OWLDARK, dark), Spell.DOWN, pale)
	end)
	Spell.lit(out, { deep = 0.5, calm = 0.6 })
	local more = Shape.new()
	local beak = Shape.lathe({ { 0, -4.4 }, { 1.2, -3 }, { 2.3, 0 }, { 1.7, 2.4 }, { 0, 3.2 } }, {
		sides = 12,
		smooth = 2,
		colour = 0xFFB02E,
		shift = function(share: number)
			return 0, -1.3 * (1 - share) ^ 2
		end,
	})
	more:Add(Spell.lit(beak:Scale(1, 1, 1.1), { deep = 0.45 }), 0, 7.6, 14.2)
	-- Brows like an old man: three long feathers each.
	for side = -1, 1, 2 do
		for i = 0, 2 do
			local feather = Shape.ball(Vector3.new(8.4 - i * 1.4, 2, 1.8), 3):Paint(0xFFF6E2):Soft(180)
			more:Add(
				Spell.lit(feather, { deep = 0.4 }):Turn(0, side * 14, side * (22 + i * 9)),
				side * (6 + i * 1.7),
				19.4 + i * 0.7,
				10.4 - i * 1.5
			)
		end
	end
	return Spell.with(make, out, more)
end

local function face(awake: boolean)
	return function(make)
		local Shape = make.Shape
		local skin = headskin(Shape)
		local out = Shape.new()
		for side = -1, 1, 2 do
			if awake then
				-- As large as ponds: gold, a dark middle, two lights.
				local eye = Spell.disc(Shape, 11.6, 11.6, Spell.INK, 28)
				-- Hidden behind it: what a weak device draws instead.
				eye:Add(Shape.box(Vector3.new(7.8, 7.8, 0.4), { colour = Spell.INK }), 0, 0, -0.3)
				local iris = Spell.disc(Shape, 10.4, 10.4, 0xFFC02E, 28)
				iris:Paint(function(x, y)
					return Shape.Colour.mix(
						0xFFE27A,
						0xF08A1E,
						math.clamp(0.4 + y * 0.12 + math.abs(x) * 0.02, 0, 1)
					)
				end)
				eye:Add(iris, 0, 0, 0.15)
				eye:Add(Spell.disc(Shape, 5.8, 6.2, Spell.INK, 22), -side * 0.4, 0, 0.3)
				eye:Add(Spell.disc(Shape, 2.5, 2.7, 0xFFFFFF, 14), -1.8, 2.2, 0.45)
				eye:Add(Spell.disc(Shape, 1.1, 1.1, 0xFFFFFF, 10), 1.6, -1.8, 0.45)
				Spell.on(skin, eye, side * 6.2, 11, out, 0.5)
			else
				-- Lids like two half moons, lashes, a line where they meet.
				local lid = Spell.disc(Shape, 10.6, 10.2, 0xE8B98A, 24)
				lid:Paint(function(_, y)
					return Shape.Colour.mix(0xF4D2A6, 0xD79C6C, math.clamp(0.5 + y * 0.1, 0, 1))
				end)
				local line = {}
				for i = 0, 8 do
					local u = i / 4 - 1
					line[i + 1] = { u * 5.2, -1.2 - 2.4 * (1 - u * u) }
				end
				lid:Add(Spell.line(Shape, line, 0.8, Spell.INK), 0, 0, 0.3)
				for i = -1, 1 do
					lid:Add(
						Spell.line(
							Shape,
							{ { i * 2.6, -3.4 + math.abs(i) * 0.7 }, { i * 3.5, -5.2 + math.abs(i) } },
							0.6,
							Spell.INK
						),
						0,
						0,
						0.3
					)
				end
				Spell.on(skin, lid, side * 6.2, 11, out, 0.5)
			end
			Spell.on(skin, Spell.disc(Shape, 4.2, 2.6, Spell.CHEEK, 16), side * 10.2, 5.8, out, 0.3)
		end
		return Spell.with(make, out)
	end
end

local function wing(make)
	local Shape = make.Shape
	-- Five long feathers that lie over each other like a fan.
	local out = Shape.ball(Vector3.new(6, 11, 13), 5):Paint(Spell.OWL):Soft(180):Move(0.6, -3, 0)
	for i = 0, 4 do
		local feather = Shape.ball(Vector3.new(2.6, 17 - i * 0.8, 5.6), 3)
			:Paint(if i % 2 == 0 then Spell.OWLDARK else 0x96603C)
			:Soft(180)
		out:Add(feather:Turn(-12 + i * 12, 0, 6), 1.4 + i * 0.3, -11.6 + i * 1.1, 3.4 - i * 3)
	end
	for i = 0, 3 do
		local small = Shape.ball(Vector3.new(2.4, 7, 4.4), 3):Paint(Spell.DOWN):Soft(180)
		out:Add(small:Turn(-8 + i * 10, 0, 5), 2.6, -5.8 + i * 0.4, 3.6 - i * 2.6)
	end
	return Spell.with(make, Spell.lit(out, { deep = 0.55, calm = 0.6 }))
end

local function glasses(make)
	local Shape = make.Shape
	local out = Shape.new()
	for side = -1, 1, 2 do
		local moon = {}
		for i = 0, 10 do
			local a = math.pi + i / 10 * math.pi
			moon[i + 1] = { side * 5.2 + math.cos(a) * 3.6, math.sin(a) * 3.3, 0 }
		end
		out:Add(Shape.tube(moon, 0.42, { sides = 6, smooth = 1, colour = Spell.GOLD }))
		out:Add(
			Shape.tube(
				{ { side * 1.6, 0, 0 }, { side * 8.8, 0, 0 } },
				0.42,
				{ sides = 6, colour = Spell.GOLD }
			)
		)
	end
	out:Add(
		Shape.tube(
			{ { -1.6, 0, 0 }, { 0, 0.9, 0.5 }, { 1.6, 0, 0 } },
			0.42,
			{ sides = 6, smooth = 2, colour = Spell.GOLD }
		)
	)
	return Spell.with(make, Spell.lit(out, { deep = 0.35 }))
end

local function hat(make)
	return Spell.with(make, Spell.hat(make.Shape, 31, 27, 9, Spell.DEEP, Spell.WINE))
end

local function bubble(make)
	local Shape = make.Shape
	local out = Shape.ball(10, 6):Paint(0xBFF4F0):Soft(180)
	out:Paint(function(_, _, _, nx, ny)
		return Shape.Colour.mix(0x8FE4E8, 0xF4FFF4, math.clamp(0.5 - nx * 0.4 + ny * 0.5, 0, 1))
	end)
	out:Add(Spell.disc(Shape, 2.4, 3, 0xFFFFFF, 12):Turn(-24, -26, 20), -2, 2.4, 4.3)
	return Spell.with(make, out:Calm(0.95))
end

local function teapot(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 0 },
		{ 10, 0, true },
		{ 11, 1.6, true },
		{ 9.6, 2.4 },
		{ 17, 8 },
		{ 19.4, 16 },
		{ 16.4, 24 },
		{ 10, 28.4, true },
		{ 10.4, 30, true },
		{ 9.4, 30.4 },
		{ 0, 30 },
	}, { sides = 28, smooth = 2, colour = Spell.OWL })
	out:Paint(function(x, y, z)
		-- He keeps his feathers, his waistcoat and his discs.
		local far = math.min(math.sqrt((x - 6.4) ^ 2 + (y - 19) ^ 2), math.sqrt((x + 6.4) ^ 2 + (y - 19) ^ 2))
		if y > 28 or y < 2.2 then
			return Spell.GOLD
		elseif z > 0 and far < 7.8 then
			return Spell.DOWN
		elseif y < 9.6 then
			return Spell.VELVET
		end
		local rim = down(x, y, z)
		return Shape.Colour.mix(Spell.OWL, Spell.OWLDARK, math.clamp((rim - 0.75) * 1.5, 0, 0.6))
	end)
	out:Soft(60)
	Spell.lit(out, { deep = 0.5, calm = 0.55 })
	local body = out:Clone()
	local more = Shape.new()
	-- Spout and handle; the spout steams at the end.
	local spout = Shape.tube({ { 15, 9, 0 }, { 23, 11, 0 }, { 25, 20, 0 }, { 31, 25, 0 } }, function(t)
		return 4.6 - 2.4 * t
	end, { sides = 12, smooth = 4, colour = Spell.OWL })
	more:Add(Spell.lit(spout, { deep = 0.5 }))
	more:Add(
		Spell.lit(
			Shape.tube(
				{ { -15, 23, 0 }, { -26, 25, 0 }, { -28, 14, 0 }, { -17, 8, 0 } },
				2.4,
				{ sides = 10, smooth = 4, colour = Spell.GOLD }
			),
			{ deep = 0.45 }
		)
	)
	for side = -1, 1, 2 do
		local eye = Spell.disc(Shape, 9.6, 9.6, Spell.INK, 24)
		eye:Add(Spell.disc(Shape, 8.6, 8.6, 0xFFC02E, 24), 0, 0, 0.15)
		-- Two small pupils: he does not understand yet.
		eye:Add(Spell.disc(Shape, 2.6, 2.8, Spell.INK, 14), -side * 0.6, 0, 0.3)
		eye:Add(Spell.disc(Shape, 1.2, 1.2, 0xFFFFFF, 10), -1.6, 2, 0.45)
		Spell.on(body, eye, side * 6.4, 19, more, 0.4)
		Spell.on(body, Spell.disc(Shape, 3.6, 2.2, Spell.CHEEK, 14), side * 10.4, 13.6, more, 0.3)
	end
	local beak = Shape.lathe(
		{ { 0, -2.6 }, { 1, -1.6 }, { 1.7, 0.4 }, { 0, 2 } },
		{ sides = 10, smooth = 2, colour = 0xFFB02E }
	)
	more:Add(Spell.lit(beak, { deep = 0.4 }), 0, 14.6, 19.2)
	more:Add(Spell.hat(Shape, 26, 20, 7, Spell.DEEP, Spell.WINE), 0, 30, 0)
	return Spell.with(make, out, more)
end

return Far.Recipes({
	["academy/owl"] = { landmark = true, make = owl },
	["academy/owl_head"] = { landmark = true, make = head },
	["academy/owl_sleep"] = face(false),
	["academy/owl_wide"] = face(true),
	["academy/owl_wing"] = wing,
	["academy/owl_hat"] = hat,
	["academy/owl_glasses"] = glasses,
	["academy/bubble"] = bubble,
	["academy/teapot"] = { landmark = true, make = teapot },
}, {}, { ["academy/owl"] = 0.002, ["academy/owl_head"] = 0.002, ["academy/teapot"] = 0.004 })
