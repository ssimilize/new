--[[
	Who lives in the Midnight Sea, front +z.
		shoal_shark, shoal_smile, shoal_arrow     the shoal in three figures: a shark, a laughing face, an arrow that points down. Flat, the
		                 middle at 0; 62 wide, 36 across, 34 high
		jelly, jelly_off a jellyfish, shining and not yet shining; 11 wide, its bell from y = 0 to 7, its arms down to -11
		seahorse         a seahorse with a lantern on its tail, 17 high, the middle at 0
		submarine        red and white, 34 long along x, its nose at +x; a hermit crab looks out at the top, the periscope has an eye
		whale            for the horizon: a whale that sleeps standing upright, as whales do, with a nightcap; 96 high from y = 0
		puffer           a pufferfish that has just been frightened. Radius 3
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Glow = require(script.Parent.Parent.Glow)
local Skin = require(script.Parent.Parent.Skin)

local TAU = 2 * math.pi

local SILVER = { 0x9FF4F0, 0x6FD8EC, 0xC4FFF4, 0x58BCE4 }

local function noise(i: number): number
	return (math.sin(i * 127.1 + 311.7) * 43758.5453) % 1
end

local function shark(make)
	local Shape = make.Shape
	local out = Shape.new()
	-- Its nose at +x, its mouth open below.
	local line = Shape.Outline.smooth({
		{ 31, 3 },
		{ 22, 9.6 },
		{ 8, 11.4 },
		{ 1, 22 },
		{ -5, 11 },
		{ -17, 6 },
		{ -30, 17 },
		{ -27, 2 },
		{ -31, -10 },
		{ -18, -2.6 },
		{ -4, -7 },
		{ -9, -17 },
		{ 5, -9 },
		{ 16, -9.6 },
		{ 25, -7 },
		{ 13, -1.4 },
		{ 27, 0 },
	}, 3)
	local count = 0
	for row = 0, 15 do
		for column = 0, 17 do
			local k = row * 31 + column
			local x = -31 + column * 3.7 + (row % 2) * 1.85 + (noise(k) - 0.5) * 0.9
			local y = -17 + row * 2.5 + (noise(k + 0.5) - 0.5) * 0.7
			local eye = (x - 19) ^ 2 + (y - 4.6) ^ 2
			if Glow.inside(line, x, y) and eye > 9 then
				count += 1
				local colour = if y > 4 then SILVER[k % 2 * 3 + 1] else SILVER[k % 3 + 1]
				Glow.fish(out, x, y, 3.9, (noise(k + 0.2) - 0.5) * 16, colour)
			end
		end
	end
	-- Its eye is one round yellow fish, its teeth are eight white ones that stand on their tails.
	Glow.fish(out, 19, 4.8, 6.4, 0, Glow.LAMP)
	for i = 0, 7 do
		local up = i % 2 == 0
		Glow.fish(
			out,
			16.4 + i * 1.5,
			if up then -5.4 + i * 0.1 else -2,
			2.8,
			if up then 90 else -90,
			0xFFFFFF,
			0xFFFFFF
		)
	end
	return Glow.with(make, out:Calm(0.85))
end

local function smile(make)
	local Shape = make.Shape
	local out = Shape.new()
	for ring = 1, 2 do
		local r, n = ({ 16.6, 14 })[ring], ({ 30, 25 })[ring]
		for i = 0, n - 1 do
			local a = (i + ring * 0.5) / n * TAU
			Glow.fish(
				out,
				math.cos(a) * r,
				math.sin(a) * r,
				3.8,
				math.deg(a) + 90,
				SILVER[(i + ring) % 4 + 1]
			)
		end
	end
	for side = -1, 1, 2 do
		for i = 0, 6 do
			local a = i / 7 * TAU
			Glow.fish(
				out,
				side * 5.4 + math.cos(a) * 1.6 * (i % 2 + 0.4),
				5.4 + math.sin(a) * 2.7,
				3,
				90,
				Glow.LAMP
			)
		end
		Glow.fish(out, side * 9.6, -1.6, 4, if side > 0 then 0 else 180, Glow.PINK)
	end
	for i = 0, 14 do
		local a = math.pi * (1.1 + 0.8 * i / 14)
		Glow.fish(out, math.cos(a) * 8.6, 0.8 + math.sin(a) * 8.6, 3.2, math.deg(a) + 90, Glow.LAMP)
	end
	for i = 0, 7 do
		Glow.fish(out, -6.6 + i * 1.9, -1.8 - (i % 2) * 0.3, 2.6, 0, Glow.LAMP)
	end
	return Glow.with(make, out:Calm(0.85))
end

local function arrow(make)
	local Shape = make.Shape
	local out = Shape.new()
	local line = { { -5.4, 17 }, { 5.4, 17 }, { 5.4, -1 }, { 14, -1 }, { 0, -18 }, { -14, -1 }, { -5.4, -1 } }
	for column = 0, 11 do
		for row = 0, 10 do
			local k = row * 17 + column
			local x = -13.6 + column * 2.5
			local y = -18 + row * 3.6 + (column % 2) * 1.8
			if Glow.inside(line, x, y + 0.8) then
				Glow.fish(
					out,
					x,
					y,
					3.9,
					-90 + (noise(k) - 0.5) * 12,
					if k % 5 == 0 then Glow.AQUA else Glow.LAMP
				)
			end
		end
	end
	return Glow.with(make, out:Calm(0.85))
end

local function jelly(lit: boolean)
	return function(make)
		local Shape = make.Shape
		local bell = Shape.lathe(
			{ { 0, 7 }, { 3.6, 6 }, { 5.3, 3 }, { 5.6, 0.4, true }, { 4.6, 0.2 }, { 0, 1.6 } },
			{
				sides = 22,
				smooth = 2,
				colour = Glow.AQUA,
				wave = function(angle: number, share: number)
					return 1 + 0.06 * math.cos(angle * 8) * math.clamp(share * 1.6 - 0.4, 0, 1)
				end,
			}
		)
			:Outward()
		bell:Paint(function(_, y)
			return if lit
				then Shape.Colour.mix(Glow.PINK, 0xD8FFF6, math.clamp(y / 6, 0, 1))
				else Shape.Colour.mix(0x3E3A78, 0x2C5C86, math.clamp(y / 6, 0, 1))
		end)
		local body = bell:Clone()
		if not lit then
			Glow.lit(bell, { deep = 0.5 })
		end
		for i = 0, 5 do
			local a = i / 6 * TAU
			local x, z = math.cos(a) * 3, math.sin(a) * 3
			local arm = Shape.tube({
				{ x, 0.8, z },
				{ x * 1.3, -3, z * 1.1 },
				{ x * 0.8, -6.6, z * 1.3 },
				{ x * 1.2, -10 - i % 2 * 1.6, z },
			}, function(t)
				return 0.62 - 0.4 * t
			end, {
				sides = 5,
				smooth = 2,
				colour = if lit then (if i % 2 == 0 then Glow.PINK else Glow.AQUA) else 0x35487E,
			})
			bell:Add(arm)
		end
		local face = Shape.new()
		Glow.face(Shape, body, face, {
			size = 1.35,
			apart = 1.5,
			y = 3.6,
			eyes = if lit then "open" else "sleep",
			mouth = if lit then "sing" else "smile",
			wide = 1.2,
			low = 1.2,
			iris = 0x8A4FE0,
			points = 14,
			lift = 0.14,
		})
		if lit then
			return Glow.pieces(make, face, bell)
		end
		return Glow.with(make, bell, face)
	end
end

local function seahorse(make)
	local Shape = make.Shape
	local field = Skin.field({
		-- The head with its long mouth, the neck, the belly, a tail that rolls up.
		{ 0, 6, 0.4, 2.5 },
		{ 0, 5.4, 2, 1.3, 0, 4.8, 5.4, 0.8 },
		{ 0, 4.4, -1, 1.9, 0, 0.4, 0, 2.8 },
		{ 0, -0.6, 0.2, 2.8, 0, -4.6, -1.4, 1.5 },
	}, 0.6)
	local out =
		Skin.make(Shape, field, { detail = 7, centre = { 0, 1.6, -0.2 }, reach = 10, colour = 0xFFC24A })
	out:Paint(function(_, y, z)
		local belt = math.floor(y * 1.15) % 2 == 0 and y < 3.6
		local c = if z > 1.2 then 0xFFE9A8 else 0xFFB43C
		return if belt then Shape.Colour.mix(c, 0xF07A3C, 0.35) else c
	end)
	Glow.lit(out, { deep = 0.5 })
	local body = out:Clone()
	local more = Shape.new()
	more:Add(
		Glow.lit(
			Shape.tube(
				{ { 0, -4, -1.2 }, { 0, -7, -1.4 }, { 0, -8.4, 0.8 }, { 0, -7.2, 2.2 }, { 0, -6.2, 1 } },
				function(t)
					return 1.5 - 1 * t
				end,
				{ sides = 8, smooth = 3, colour = 0xFFB43C }
			),
			{ deep = 0.5 }
		)
	)
	Glow.face(
		Shape,
		body,
		more,
		{ size = 1.5, apart = 1.35, y = 6.4, mouth = false, iris = 0xE8607A, points = 14, lift = 0.1 }
	)
	local comb = Shape.slab(
		Shape.Outline.smooth(
			{ { 0, -3 }, { 2.4, -2 }, { 1.6, -0.4 }, { 3, 1 }, { 1.4, 2 }, { 2, 4 }, { 0, 4 } },
			2
		),
		0.5,
		{ puff = 0.2, colour = Glow.AQUA }
	)
	more:Add(Glow.lit(comb:Turn(0, 90, 0), { deep = 0.4 }), 0, 1, -2.6)
	-- Its crown, and the lantern it carries.
	for i = -1, 1 do
		more:Add(
			Glow.lit(Shape.ball(Vector3.new(0.9, 1.8, 0.9), 2):Paint(Glow.AQUA), { deep = 0.3 }),
			i * 0.9,
			8.6 - math.abs(i) * 0.3,
			-0.2
		)
	end
	more:Add(Shape.tube({ { 0, -7, 2.4 }, { 0, -8.6, 3 } }, 0.16, { sides = 4, colour = Glow.CREAM }))
	for _, y in { -8.8, -12 } do
		more:Add(
			Glow.lit(
				Shape.lathe(
					{ { 0, 0.5 }, { 1.5, 0.3, true }, { 1.5, -0.3, true }, { 0, -0.4 } },
					{ sides = 12, colour = 0xE8607A }
				),
				{ deep = 0.4 }
			),
			0,
			y,
			3
		)
	end
	out:Add(more)
	return Glow.pieces(make, out, Shape.ball(Vector3.new(2.7, 3, 2.7), 4):Paint(0xFFEBA4):Move(0, -10.4, 3))
end

local function submarine(make)
	local Shape = make.Shape
	local RED, WHITE = 0xE8505C, 0xFFF4E4
	local out = Shape.lathe(
		{ { 0, -17 }, { 3.4, -16.4 }, { 6.4, -11 }, { 8, -2 }, { 7.8, 7 }, { 5.6, 13.6 }, { 0, 16.6 } },
		{ sides = 20, smooth = 2, colour = RED }
	)
	out:Turn(0, 0, -90)
	out:Paint(function(x, y)
		return if y < -1.8
			then WHITE
			elseif x > 11.8 then WHITE
			elseif x > -10.8 and x < -9 then Glow.LAMP
			else RED
	end)
	Glow.lit(out, { deep = 0.55 })
	local body = out:Clone()
	local more = Shape.new()
	-- Three round windows, in each somebody presses his nose.
	for i = -1, 1 do
		for _, side in { 1, -1 } do
			local window = Shape.lathe(
				{ { 0, 0.1 }, { 1.9, 0.1, true }, { 1.9, 0.6, true }, { 2.6, 0.6, true }, { 2.8, -0.4 } },
				{ sides = 12, colour = Glow.LAMP }
			)
			window:Turn(90, 0, 0)
			window:Paint(function(x, y)
				return if x * x + y * y < 3.5 then 0xFFF3B8 else Glow.LAMP
			end)
			for eye = -1, 1, 2 do
				window:Add(Glow.disc(Shape, 0.6, 0.8, Glow.INK, 8), eye * 0.6, 0.1, 0.2)
			end
			local z = body:Front(i * 6.6, 1.4)
			window:Turn(-10, 0, 0)
			if side < 0 then
				window:Turn(0, 180, 0)
			end
			more:Add(window, i * 6.6, 1.4, side * ((z or 7.6) - 0.1))
		end
	end
	-- The tower with its hatch, the captain in it: a hermit crab with a cap; the periscope is his eye.
	more:Add(
		Glow.lit(
			Shape.lathe({
				{ 4.4, 0 },
				{ 4, 5.4, true },
				{ 4.6, 5.6, true },
				{ 4.6, 6.4, true },
				{ 3.4, 6.4, true },
				{ 3.4, 4 },
			}, { sides = 18, colour = RED, open = true }):Outward(),
			{ deep = 0.5 }
		),
		0.6,
		7,
		0
	)
	local crab = Shape.ball(Vector3.new(5.6, 4.4, 4.8), 4):Paint(0xFF8A4C):Soft(180)
	Glow.lit(crab, { deep = 0.45 })
	local head = crab:Clone()
	Glow.face(Shape, head, crab, {
		size = 1.1,
		apart = 1.1,
		y = 0.5,
		mouth = "smile",
		wide = 1.2,
		low = 1,
		points = 12,
		iris = 0x2A9CA8,
		lift = 0.1,
	})
	crab:Add(
		Glow.lit(
			Shape.lathe(
				{ { 0, 1.8 }, { 2.4, 1.6 }, { 2.5, 0.5, true }, { 2, 0, true }, { 0, 0 } },
				{ sides = 14, colour = 0x2C4C9C }
			),
			{ deep = 0.4 }
		),
		0,
		1.8,
		0
	)
	crab:Add(Glow.disc(Shape, 1, 1, Glow.LAMP, 10), 0, 2.7, 2.6)
	for side = -1, 1, 2 do
		local claw = Shape.ball(Vector3.new(2.4, 3.2, 1.6), 3):Paint(0xFF7038):Soft(180)
		crab:Add(Glow.lit(claw, { deep = 0.4 }):Turn(0, 0, side * -24), side * 3.9, 0.4, 1.2)
	end
	more:Add(crab, 0.6, 14.4, 0)
	more:Add(
		Glow.lit(
			Shape.tube(
				{ { -4.8, 7, 0 }, { -4.8, 18, 0 }, { -3.6, 19.8, 0.4 }, { -2.6, 19.8, 1.8 } },
				0.8,
				{ sides = 8, smooth = 2, colour = Glow.LAMP }
			),
			{ deep = 0.45 }
		)
	)
	more:Add(Glow.eye(Shape, 2, { iris = 0x2A9CA8, points = 14 }):Turn(0, 36, 0), -2.2, 19.8, 2.5)
	-- The screw, and a lamp at the nose.
	for i = 0, 2 do
		local blade = Shape.ball(Vector3.new(0.7, 5.4, 2.2), 3)
			:Paint(Glow.LAMP)
			:Soft(180)
			:Move(0, 3, 0)
			:Turn(i * 120, 0, 0)
		more:Add(Glow.lit(blade, { deep = 0.4 }), -18, 0, 0)
	end
	out:Add(more)
	return Glow.pieces(make, out, Shape.ball(Vector3.new(3, 4.4, 4.4), 4):Paint(0xFFF6CC):Move(16.2, 0, 0))
end

local function whale(make)
	local Shape = make.Shape
	-- Drawn standing: its head above, its tail below.
	local field = Skin.field({
		{ 0, 74, 0, 14.4 },
		{ 0, 62, 0, 15 },
		{ 0, 46, -1, 13, 0, 24, -3, 6 },
		{ 0, 24, -3, 6, 0, 9, -5, 2.6 },
		{ -13, 48, 4, 3.4, -20, 36, 8, 2 },
		{ 13, 48, 4, 3.4, 20, 36, 8, 2 },
	}, 1.8)
	local out = Skin.make(Shape, field, { detail = 11, centre = { 0, 58, 0 }, reach = 74, colour = 0x3E78B4 })
	out:Paint(function(x, y, z)
		local belly = z > 3 + math.max(0, y - 66) * 0.7
		if belly then
			return if math.floor(x * 0.55 + 0.5) % 2 == 0 then 0xDDF2FA else 0xB4DAEE
		end
		local dot = math.sin(x * 0.9) * math.cos(y * 0.7) * math.sin(z * 0.8 + 1)
		return if dot > 0.6 then Glow.AQUA else Shape.Colour.mix(0x2C5C9C, 0x4C90C8, math.clamp(y / 90, 0, 1))
	end)
	Glow.lit(out, { deep = 0.55 })
	local body = out:Clone()
	local more = Shape.new()
	Glow.face(Shape, body, more, {
		size = 5,
		apart = 8.4,
		y = 74,
		eyes = "sleep",
		mouth = "smile",
		wide = 7,
		low = 7,
		points = 16,
		lift = 0.4,
	})
	-- The fluke hangs down like a leaf.
	local fluke = Shape.slab(
		Shape.Outline.smooth(
			{ { 0, 8 }, { 7, 4 }, { 18, -1 }, { 9, -4 }, { 0, -2 }, { -9, -4 }, { -18, -1 }, { -7, 4 } },
			3
		),
		2.4,
		{ puff = 1.2, colour = 0x3E78B4 }
	)
	more:Add(Glow.lit(fluke, { deep = 0.5 }), 0, 4, -5)
	local cap = Shape.tube({ { 0, -2, 0 }, { 0, 6, -1 }, { 6, 12, -2 }, { 14, 8, -2 } }, function(t)
		return 11 * (1 - t) ^ 0.8 + 0.6
	end, { sides = 14, smooth = 3, colour = 0xE8607A })
	cap:Paint(function(x, y)
		return if math.floor((math.sqrt(x * x + y * y) + 1) / 3.2) % 2 == 0 then 0xE8607A else Glow.CREAM
	end)
	cap:Add(Shape.ball(5, 3):Paint(Glow.LAMP):Soft(180), 14.4, 5.4, -2)
	more:Add(Glow.lit(cap, { deep = 0.5 }), 0, 86, 0)
	return Glow.with(make, out, more)
end

local function puffer(make)
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(5, 4.7, 4.8), 6):Paint(0xFFB84A):Soft(180)
	out:Paint(function(x, y, z)
		local spot = math.sin(x * 2.2) * math.cos(z * 2.3 + y)
		return if y < -0.5 + z * 0.1 then 0xFFF6DC elseif spot > 0.5 then 0xE07A2E else 0xFFB84A
	end)
	Glow.lit(out, { deep = 0.45 })
	local body = out:Clone()
	local more = Shape.new()
	-- Spines, everywhere but in the face.
	for i = 0, 27 do
		local y = 1 - (i + 0.5) / 14
		local a = i * 2.4
		local r = math.sqrt(math.max(0, 1 - y * y))
		local x, z = math.cos(a) * r, math.sin(a) * r
		if not (z > 0.55 and math.abs(x) < 0.75 and math.abs(y) < 0.6) then
			local spine = Shape.lathe(
				{ { 0.3, -0.2 }, { 0, 1 } },
				{ sides = 5, colour = 0xFFF0C0, open = true }
			)
				:Outward()
			spine:Turn(math.deg(math.acos(y)), 0, 0):Turn(0, math.deg(math.atan2(x, z)), 0)
			more:Add(spine, x * 2.45, y * 2.3, z * 2.35)
		end
	end
	Glow.face(Shape, body, more, {
		size = 1.35,
		apart = 1.15,
		y = 0.5,
		mouth = "oh",
		wide = 1,
		low = 1.4,
		iris = 0x2A9CA8,
		points = 16,
		lift = 0.08,
	})
	for side = -1, 1, 2 do
		local fin = Shape.ball(Vector3.new(1.7, 1.2, 0.4), 3):Paint(0xF07A3C):Soft(180)
		more:Add(Glow.lit(fin, { deep = 0.4 }):Turn(0, side * 30, side * 20), side * 2.9, 0.1, 0.3)
	end
	return Glow.with(make, out, more)
end

return Far.Recipes({
	["deep/shoal_shark"] = { landmark = true, make = shark },
	["deep/shoal_smile"] = { landmark = true, make = smile },
	["deep/shoal_arrow"] = { landmark = true, make = arrow },
	["deep/jelly"] = jelly(true),
	["deep/jelly_off"] = jelly(false),
	["deep/seahorse"] = seahorse,
	["deep/submarine"] = { landmark = true, make = submarine },
	["deep/whale"] = { landmark = true, make = whale },
	["deep/puffer"] = puffer,
}, { "deep/jelly", "deep/seahorse", "deep/submarine" }, {
	["deep/whale"] = 0.004,
	["deep/seahorse"] = 0.003,
	["deep/submarine"] = 0.003,
	["deep/shoal_shark"] = 0.004,
})
