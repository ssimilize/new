-- The Muchlings: round, in dungarees, each with another vacuum cleaner on the back. Built from the game's own shapes, moved by its own
-- Body (systems/folk). ARGS: kinds. For each kind the frames of FRAMES, from the camera of the yard, looking to the left front.
local MUSTARD, CREAM, NIGHT, STEEL = 0xFFC52E, 0xFFF6E0, 0x33204A, 0xCFE4F5
local WHO = {
	Nib = {
		shirt = 0xFFC52E,
		cloth = 0x3F6BE8,
		skin = 0xF2A97C,
		hair = 0xE8702A,
		iris = 0x2FA8E0,
		vac = 0xFF4D5E,
		hat = "thimble",
	},
	Pip = {
		shirt = 0xFFFFFF,
		cloth = 0x33B864,
		skin = 0xFFC79A,
		hair = 0x7A4A2A,
		iris = 0x7A4A2A,
		vac = 0xFFC52E,
		hat = "acorn",
		slim = 0.88,
	},
	Tub = {
		shirt = 0x7FE0F0,
		cloth = 0xF0569A,
		skin = 0xFFB59A,
		hair = 0xC04A78,
		iris = 0xC04A78,
		vac = 0x59D0E8,
		hat = "bath",
		slim = 1.18,
	},
	Vroom = {
		shirt = 0xFFFFFF,
		cloth = 0xE8362E,
		skin = 0xE0986A,
		hair = 0x2B2440,
		iris = 0x2FA88F,
		vac = 0xFF8A1F,
		hat = "helmet",
	},
	Snatch = {
		shirt = 0xFF9FD0,
		cloth = 0x7A3FD0,
		skin = 0xF7BC94,
		hair = 0x2B2440,
		iris = 0x9A4FE0,
		vac = 0x8CE05A,
		hat = "hats",
	},
	Dusty = {
		shirt = 0xE8E0F8,
		cloth = 0x8A7BB0,
		skin = 0xE8B090,
		hair = 0xB8B0C8,
		iris = 0x6A5BC0,
		vac = 0xFF9FD0,
		hat = "duster",
	},
	Drip = {
		shirt = 0xFFE9A0,
		cloth = 0x1FA8A0,
		skin = 0xFFD0B0,
		hair = 0x2F6FA8,
		iris = 0x1F78C0,
		vac = 0x4F7BE8,
		hat = "umbrella",
		slim = 0.9,
	},
	Coat = {
		shirt = 0xFFC52E,
		cloth = 0x9A6A3A,
		skin = 0xF2A97C,
		hair = 0x7A4A2A,
		iris = 0x3F8A3F,
		vac = 0xCFE4F5,
		hat = "bowler",
		coat = true,
	},
}

local function dress(make, shape, unit, line)
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.24 })
end

local Hats = {}
function Hats.thimble(Shape)
	return Shape.lathe(
		{
			{ 0, 1.5 },
			{ 0.5, 1.46 },
			{ 0.72, 1.2 },
			{ 0.9, 0.2 },
			{ 1.08, 0.12 },
			{ 1.08, -0.06 },
			{ 0, -0.04 },
		},
		{ sides = 14, smooth = 1, colour = STEEL }
	)
end
function Hats.acorn(Shape)
	local hat = Shape.lathe(
		{ { 0, 0.95 }, { 0.6, 0.85 }, { 1.12, 0.3 }, { 1.2, -0.05 }, { 0, -0.1 } },
		{ sides = 14, smooth = 1, colour = 0xA8692F }
	)
	hat:Add(
		Shape.tube({ { 0, 0.85, 0 }, { 0.12, 1.4, 0 } }, 0.13, { sides = 6, smooth = 1, colour = 0x6A3F1C })
	)
	return hat
end
function Hats.bath(Shape) -- upside down, down to the eyes, four golden feet in the air
	local hat = Shape.lathe(
		{
			{ 0, 1.35 },
			{ 1.0, 1.25 },
			{ 1.45, 0.7 },
			{ 1.62, -0.2 },
			{ 1.85, -0.32 },
			{ 1.85, -0.52 },
			{ 1.5, -0.5 },
			{ 0, -0.3 },
		},
		{ sides = 18, smooth = 1, colour = 0xFFFFFF }
	)
	for i = 0, 3 do
		local a = pi / 4 + i * pi / 2
		hat:Add(
			Shape.ball(Vector3.new(0.42, 0.6, 0.42), 1):Paint(MUSTARD),
			cos(a) * 0.85,
			1.42,
			sin(a) * 0.85
		)
	end
	return hat
end
function Hats.helmet(Shape)
	local hat = Shape.lathe(
		{ { 0, 1.1 }, { 0.7, 0.95 }, { 1.15, 0.4 }, { 1.26, -0.2 }, { 0, -0.15 } },
		{ sides = 16, smooth = 1, colour = 0xFFFFFF }
	)
	hat:Split(function(x)
		return 0.32 - abs(x)
	end, 0xE8362E)
	for _, side in { -1, 1 } do
		hat:Add(Shape.ball(Vector3.new(0.86, 0.7, 0.3), 2):Paint(NIGHT), side * 0.44, 0.34, 1.12)
		hat:Add(Shape.ball(Vector3.new(0.64, 0.5, 0.3), 2):Paint(0x7FE8FF), side * 0.44, 0.34, 1.2)
	end
	return hat
end
function Hats.hats(Shape) -- one on top of the other, all of them somebody else's
	local hat = Shape.lathe(
		{ { 0, 0.8 }, { 0.8, 0.78 }, { 0.86, 0.1 }, { 1.45, 0.02 }, { 1.45, -0.1 }, { 0, -0.1 } },
		{ sides = 16, smooth = 1, colour = 0xFF5A5F }
	)
	hat:Add(
		Shape.lathe(
			{ { 0, 0.7 }, { 0.6, 0.66 }, { 0.72, 0.1 }, { 1.15, 0.02 }, { 1.15, -0.1 }, { 0, -0.1 } },
			{ sides = 14, smooth = 1, colour = 0x3FB4FF }
		):Turn(4, 0, -9),
		0.08,
		0.86,
		0
	)
	hat:Add(
		Shape.lathe(
			{ { 0, 1.3 }, { 0.08, 1.25 }, { 0.66, 0 }, { 0, -0.05 } },
			{ sides = 12, colour = MUSTARD }
		)
			:Turn(0, 0, 10),
		0,
		1.55,
		0
	)
	hat:Add(Shape.ball(Vector3.new(0.4, 0.4, 0.4), 1):Paint(0xFFFFFF), -0.2, 2.85, 0)
	return hat
end
function Hats.duster(Shape) -- a scarf over the hair and a feather duster stuck in it
	local hat = Shape.ball(Vector3.new(2.45, 1.3, 2.3), 2):Paint(0xFF9FD0):Move(0, 0.1, -0.05)
	hat:Add(Shape.tube({ { 0.3, 0.5, 0 }, { 0.7, 1.4, 0 } }, 0.1, { sides = 6, colour = 0x9A6A3A }))
	local fluff = {}
	for i = 0, 7 do
		local a = i * 0.785
		table.insert(fluff, { cos(a) * 0.42, (i % 2) * 0.3, sin(a) * 0.42, 0.36 })
	end
	table.insert(fluff, { 0, 0.55, 0, 0.42 })
	hat:Add(Shape.puff(fluff, { detail = 1 }):Paint(0xB58CFF), 0.85, 1.75, 0)
	return hat
end
function Hats.umbrella(Shape)
	local hat = Shape.lathe(
		{ { 0, 1.0 }, { 0.8, 0.85 }, { 1.7, 0.3 }, { 2.25, -0.4 }, { 1.6, 0.05 }, { 0, 0.5 } },
		{
			sides = 16,
			smooth = 1,
			colour = 0xFF5A8F,
			wave = function(a)
				return 1 + 0.05 * cos(a * 8)
			end,
		}
	)
	hat:Split(function(x, _, z)
		return sin(math.atan2(z, x) * 4)
	end, 0xFFF6E0)
	hat:Move(0, 1.0, 0)
	hat:Add(Shape.tube({ { 0, -0.2, 0 }, { 0, 1.7, 0 } }, 0.09, { sides = 6, colour = 0x9A6A3A }))
	hat:Add(Shape.ball(Vector3.new(0.3, 0.4, 0.3), 1):Paint(MUSTARD), 0, 2.15, 0)
	return hat
end
function Hats.bowler(Shape)
	return Shape.lathe(
		{
			{ 0, 1.05 },
			{ 0.6, 0.98 },
			{ 0.92, 0.55 },
			{ 0.92, 0.1 },
			{ 1.4, 0.1 },
			{ 1.42, -0.06 },
			{ 0, -0.06 },
		},
		{ sides = 16, smooth = 1, colour = 0x4A3A6A }
	)
end

local function kit(id, who)
	local function add(name, fn)
		W.recipe("toon/wn_" .. id .. name, fn)
	end
	local fat = who.slim or 1
	add("", function(make)
		local Shape = make.Shape
		local body = Shape.lathe(
			{
				{ 0, 1.95 },
				{ 0.55, 1.85 },
				{ 0.95, 1.4 },
				{ 1.36, 0.55 },
				{ 1.4, -0.05 },
				{ 1.05, -0.42 },
				{ 0, -0.5 },
			},
			{ sides = 16, smooth = 1, colour = who.shirt }
		)
		if who.coat then -- down to the ground, buttons that do not match, and somebody looks out between them
			body = Shape.lathe(
				{ { 0, 1.95 }, { 0.6, 1.85 }, { 1.1, 1.2 }, { 1.45, 0.1 }, { 1.75, -0.75 }, { 0, -0.7 } },
				{ sides = 16, smooth = 1, colour = who.cloth }
			)
			body:Split(function(x, y, z)
				return if z > 0.1 then 0.16 - abs(x) + 0.1 * (1 - y) else -1
			end, 0x5A3A1C)
			for i, y in { 1.25, 0.2 } do
				local z = body:Front(0, y)
				for _, side in { -1, 1 } do
					body:Add(Shape.ball(Vector3.new(0.4, 0.46, 0.2), 2):Paint(0xFFFFFF), side * 0.24, y, z)
					body:Add(
						Shape.ball(Vector3.new(0.18, 0.24, 0.2), 1):Paint(NIGHT),
						side * 0.22 + 0.05,
						y - 0.02,
						z + 0.08
					)
				end
				body:Add(
					Shape.ball(Vector3.new(0.34, 0.34, 0.2), 1):Paint(if i == 1 then 0xFF5A8F else 0x59D0E8),
					0.85,
					y - 0.4,
					body:Front(0.85, y - 0.4) or z - 0.4
				)
			end
		else
			body:Split(function(x, y, z) -- trousers, a bib in front
				return max(0.62 + 0.05 * sin(x * 9) - y, if z > 0 then min(1.5 - y, 0.72 - abs(x)) else -1)
			end, who.cloth)
			for _, side in { -1, 1 } do
				body:Add(
					Shape.tube(
						{ { side * 0.55, 1.42, 0.86 }, { side * 0.66, 1.86, 0.35 }, { side * 0.5, 1.5, -0.8 } },
						0.13,
						{ sides = 5, smooth = 2, colour = who.cloth }
					)
				)
				body:Add(
					Shape.ball(Vector3.new(0.3, 0.3, 0.16), 1):Paint(MUSTARD),
					side * 0.52,
					1.36,
					body:Front(side * 0.52, 1.36)
				)
			end
			body:Add(
				Shape.box(Vector3.new(0.62, 0.42, 0.08), { colour = MUSTARD }):Turn(-10, 0, 0),
				0,
				0.82,
				body:Front(0, 0.82) - 0.02
			)
			body:Add(
				Shape.box(Vector3.new(0.4, 0.36, 0.08), { colour = 0x4FC3C9 }):Turn(16, 30, 14),
				0.78,
				0.0,
				1.02
			)
		end
		-- The vacuum on his back: a can with a lid and a little light, two wheels.
		local can = Shape.lathe(
			{ { 0, 1.75 }, { 0.5, 1.7 }, { 0.82, 1.45 }, { 0.86, 0.2 }, { 0.7, 0 }, { 0, 0 } },
			{ sides = 14, smooth = 1, colour = who.vac }
		)
		can:Split(function(_, y)
			return if y > 1.18 and y < 1.38 then 0.2 else -1
		end, CREAM)
		can:Add(Shape.ball(Vector3.new(0.3, 0.3, 0.3), 1):Paint(0xFFE45E), 0, 1.75, 0)
		body:Add(can:Turn(10, 0, 0), 0, -0.05, -1.55)
		body:Add(
			Shape.tube(
				{ { 0.5, 0.35, -1.7 }, { 1.6, 0.0, -1.1 }, { 1.75, 0.5, 0.1 }, { 1.35, 0.75, 0.9 } },
				0.2,
				{ sides = 7, smooth = 2, colour = 0x5A4A80 }
			)
		)
		body:Scale(fat, 1, fat)
		return dress(make, body, 2.4, 0.085)
	end)
	add("_head", function(make)
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(2.3, 2.05, 2.1), 3):Paint(who.skin):Move(0, 0.95, 0)
		for _, side in { -1, 1 } do
			head:Add(
				Shape.ball(Vector3.new(0.34, 0.62, 0.5), 1):Paint(who.skin):Turn(0, 0, -side * 16),
				side * 1.16,
				0.92,
				-0.05
			)
			head:Add(
				Shape.puff(
					{ { 0, 0, 0, 0.36 }, { side * 0.3, 0.12, 0.05, 0.27 }, { side * 0.18, -0.26, 0, 0.25 } },
					{ detail = 1 }
				):Paint(who.hair),
				side * 0.98,
				1.42,
				-0.18
			)
		end
		head:Add(Shape.ball(Vector3.new(0.66, 0.6, 0.64), 1):Paint(0xFF7A62), 0, 0.84, 1.08)
		head:Add(
			Hats[who.hat](Shape):Turn(-9, 0, if who.hat == "bath" or who.hat == "umbrella" then 4 else 10),
			-0.05,
			1.68,
			-0.08
		)
		local bare = head:Clone()
		local pieces = dress(make, head, 2.2, 0.085)
		local shape = pieces[1].shape
		shape.Front = function(_, x, y)
			return bare:Front(x, y)
		end
		make.Craft.Faces.put(
			shape,
			{
				y = 1.12,
				size = 0.78,
				apart = 0.62,
				sides = 10,
				iris = who.iris,
				angle = 0,
				lid = 0.04,
				brow = 8,
				hair = who.hair,
				thick = 0.16,
				cheeks = 0xFF8F86,
				skin = who.skin,
			}
		)
		shape.Front = nil
		return pieces
	end)
	add("_arm", function(make)
		local Shape = make.Shape
		local arm = Shape.tube({ { 0, 0.05, 0 }, { 0.08, -0.55, 0.05 }, { 0, -1.05, 0.2 } }, function(share)
			return 0.32 + share * 0.05
		end, { sides = 8, smooth = 2, colour = if who.coat then who.cloth else who.shirt })
		arm:Add(
			Shape.puff(
				{
					{ 0, 0, 0, 0.36 },
					{ 0.22, -0.2, 0.08, 0.18 },
					{ 0, -0.3, 0.1, 0.19 },
					{ -0.21, -0.2, 0.08, 0.18 },
					{ 0.27, 0.08, 0.18, 0.15 },
				},
				{ detail = 1 }
			):Paint(CREAM),
			0,
			-1.32,
			0.26
		)
		return dress(make, arm, 1.5, 0.075)
	end)
	add("_foot", function(make)
		local Shape = make.Shape
		local foot = Shape.tube({ { 0, 0.5, 0 }, { 0, 0, 0 } }, 0.3, { sides = 6, colour = who.cloth })
		foot:Add(Shape.ball(Vector3.new(0.85, 0.6, 1.36), 2, 2.3):Paint(NIGHT), 0, -0.12, 0.26)
		foot:Add(Shape.box(Vector3.new(0.86, 0.12, 1.3), { colour = CREAM }), 0, -0.36, 0.26)
		return dress(make, foot, 1.4, 0.07)
	end)
	add("_nozzle", function(make) -- in his hand: a pipe and the wide mouth of the vacuum
		local Shape = make.Shape
		local n = Shape.tube(
			{ { 0, 0.7, -0.5 }, { 0, 0, 0.1 }, { 0, -0.62, 0.95 } },
			0.17,
			{ sides = 7, smooth = 2, colour = STEEL }
		)
		n:Add(
			Shape.box(Vector3.new(1.35, 0.34, 0.7), { round = 0.12, steps = 1, colour = who.vac }),
			0,
			-0.72,
			1.25
		)
		return dress(make, n, 1.6, 0.075)
	end)
end

return function(s)
	W.open(s)
	W.bare()
	local Body = require(game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Folk.World.Body)
	local eye = V(-5, 11, 20)
	local function shoot(name)
		s:Shot(name)
	end
	for _, id in ARGS do
		local who = WHO[id]
		kit(id, who)
		W.names = {}
		for _, part in { "", "_head", "_arm", "_foot", "_nozzle" } do
			table.insert(W.names, "toon/wn_" .. id .. part)
		end
		local body = Body.new(
			s.Core,
			s.workspace,
			{
				recipe = "toon/wn_" .. id,
				tall = 6.1,
				hips = 0.95,
				neck = 1.75,
				eyes = 1.15,
				arm = { 0.95 * (who.slim or 1), 1.45 },
				reach = 1.3,
				foot = { 0.55, 0.42 },
				seed = 1,
				holds = "toon/wn_" .. id .. "_nozzle",
			}
		)
		body:Place(CFrame.Angles(0, pi - rad(38), 0))
		W.ready()
		local function on(seconds)
			for _ = 1, math.ceil(seconds * 30) do
				body:Step(1 / 30)
				s:Step(1 / 30)
			end
		end
		W.cam(V(0, 3.6 + 40 * sin(rad(30)), 40 * cos(rad(30))), V(0, 3.6, 0), 17)
		body:Look(eye)
		on(0.8)
		shoot("stand")
		body:Go(9)
		on(0.5)
		-- one round of his legs in four pictures
		local pace = (2 * pi) / (4 + 9 * 0.62) / 4
		for i = 1, 4 do
			shoot("walk" .. i)
			for _ = 1, 4 do
				body:Step(pace / 4)
			end
			s:Step(0.01)
		end
		body:Go(0)
		body:Mood("point")
		body:Look(V(-9, 0, 9))
		on(0.7)
		shoot("suck")
		body:Look(eye)
		body:Mood("laugh")
		on(0.7)
		shoot("laugh1")
		on(0.1)
		shoot("laugh2")
		body:Mood("cheer")
		body:Hop(6)
		on(0.3)
		shoot("fly")
		on(1)
		body:Look(V(-9, 1, 9))
		body:Mood("sulk")
		on(0.8)
		shoot("yawn")
		body:Destroy()
	end
end
