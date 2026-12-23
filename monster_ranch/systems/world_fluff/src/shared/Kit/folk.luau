-- Who lives here. All of them are tired, none of them sleeps where one should. Feet on the origin, looking at +z.
local Wool = require(script.Parent.Parent.Wool)

local function ear(make, colour, inner, long, wide)
	local Shape = make.Shape
	return Shape.ball(Vector3.new(wide, long, wide * 0.5), 2)
		:Paint(colour)
		:Add(Wool.disc(Shape, wide * 0.55, long * 0.62, inner, 8), 0, 0, wide * 0.26)
end

return {
	-- 4 high. She is the one who is counted.
	["fluff/sheep"] = function(make)
		local Shape = make.Shape
		local wool = Shape.puff(
			{ { 0, 2.6, -0.4, 1.7 }, { 0, 2.9, 0.7, 1.4 }, { 0, 2.6, -1.6, 1.3 } },
			{ detail = 3, colour = Wool.CREAM }
		)
		local bare = Shape.new()
		local head = Shape.ball(Vector3.new(1.9, 2.1, 1.7), 3):Paint(Wool.PLUM):Move(0, 2.9, 2.1)
		bare:Add(head)
		Wool.on(
			head,
			Wool.face(
				make,
				0.62,
				{ ink = 0x241F4A, nose = false, mouth = "w", blush = Wool.PAD, apart = 0.9 }
			),
			0,
			3.05,
			bare,
			0.04
		)
		bare:Add(make.Craft.Details.puff(1.1, Wool.CREAM, Wool.SNOW), 0, 3.8, 1.9)
		for side = -1, 1, 2 do
			bare:Add(ear(make, Wool.PLUM, Wool.PAD, 1.2, 0.6):Turn(0, 0, side * -70), side * 1.35, 3.2, 1.9)
			for z = -1.5, 0.7, 2.2 do
				bare:Add(Shape.ball(Vector3.new(0.6, 1.5, 0.6), 1):Paint(Wool.PLUM), side * 0.8, 0.75, z)
			end
		end
		return Wool.done(
			make,
			wool,
			{ puffs = 20, length = 0.24, where = Wool.bare({ 0, 3, 2.2, 1.2 }) },
			bare:Minor()
		)
	end,

	-- The owl who cannot fall asleep at night. Nobody has told her.
	["fluff/owl"] = function(make)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(4.6, 5, 4), 3, 2.3):Paint(Wool.NIGHT):Move(0, 2.7, 0)
		local bare = Shape.new()
		for side = -1, 1, 2 do
			Wool.on(body, Wool.disc(Shape, 2, 2.1, Wool.CREAM, 14), side * 0.92, 3.3, bare, 0.1)
			bare:Add(
				Shape.ball(Vector3.new(0.7, 3, 2), 2):Paint(Wool.PLUM):Turn(0, 0, side * 12),
				side * 2.35,
				2.4,
				0
			)
			bare:Add(Shape.ball(Vector3.new(0.9, 0.5, 1.2), 1):Paint(Wool.GOLD), side * 0.8, 0.2, 0.8)
		end
		Wool.on(
			body,
			Wool.face(
				make,
				1.15,
				{ half = Wool.LILAC, nose = 0.5, noseColour = Wool.GOLD, mouth = "none", blush = false }
			),
			0,
			3.3,
			bare,
			0.24
		)
		bare:Add(
			Shape.tube({ { 0, 4.6, 0 }, { 0.4, 6.4, 0 }, { 2, 7.2, 0 }, { 3, 5.8, 0.2 } }, function(share)
				return 1.75 - 1.5 * share
			end, { sides = 8, smooth = 2, soft = 180, colour = Wool.ROSE })
		)
		bare:Add(make.Craft.Details.puff(1.2, Wool.CREAM, Wool.SNOW), 3, 5.4, 0.2)
		return Wool.done(
			make,
			body,
			{ locks = 80, length = 0.14, where = Wool.bare({ 0, 3.3, 2, 2 }) },
			bare:Minor()
		)
	end,

	-- A moth who has brought her own lamp, 6 across.
	["fluff/moth"] = function(make)
		local Shape = make.Shape
		local body = Shape.puff(
			{ { 0, 0, 0.4, 1.1 }, { 0, -0.2, -0.9, 0.85 } },
			{ detail = 3, colour = Wool.CREAM }
		)
		local bare = Shape.new()
		for side = -1, 1, 2 do
			local wing = Shape.ball(Vector3.new(2.7, 3.4, 0.35), 2):Paint(Wool.PEACH)
			wing:Add(Wool.disc(Shape, 1.2, 1.5, Wool.ROSE, 10), 0.1, 0.5, 0.2)
			wing:Add(Shape.ball(Vector3.new(1.7, 2, 0.3), 1):Paint(Wool.LEMON), -0.3 * side, -1.7, -0.05)
			bare:Add(wing:Turn(0, side * -16, side * -24), side * 2, 0.7, -0.5)
			bare:Add(
				Wool.line(
					Shape,
					{ { side * 0.3, 0.9, 0.9 }, { side * 0.8, 1.9, 1.2 }, { side * 1.5, 2, 1.6 } },
					0.13,
					Wool.PLUM
				)
			)
		end
		Wool.on(body, Wool.face(make, 0.66, { nose = false, mouth = "w" }), 0, 0.1, bare, 0.1)
		bare:Add(Wool.line(Shape, { { 0, -0.9, 0.6 }, { 0, -2, 0.9 } }, 0.1, Wool.WOOD))
		local pieces = Wool.done(
			make,
			body,
			{ locks = 70, length = 0.24, where = Wool.bare({ 0, 0.1, 1.5, 0.95 }) },
			bare:Minor()
		)
		table.insert(
			pieces,
			make.Craft.piece(
				Shape.ball(Vector3.new(1.2, 1.4, 1.2), 2):Paint(Wool.LEMON):Move(0, -2.6, 0.9),
				"Neon",
				{ light = true }
			)
		)
		return pieces
	end,

	-- A chick, round as a ball, 3 high.
	["fluff/chick"] = function(make)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(3.2, 3, 3), 4):Paint(Wool.LEMON):Move(0, 1.7, 0)
		local bare = Shape.new()
		Wool.on(
			body,
			Wool.face(make, 0.7, { nose = 0.6, noseColour = 0xFF8A3C, mouth = "none" }),
			0,
			2,
			bare,
			0.14
		)
		for side = -1, 1, 2 do
			bare:Add(Shape.ball(Vector3.new(0.7, 0.3, 1), 1):Paint(0xFF8A3C), side * 0.6, 0.15, 0.4)
			bare:Add(
				Shape.ball(Vector3.new(0.4, 1.2, 1.2), 2):Paint(0xFFC84E):Turn(0, 0, side * 24),
				side * 1.6,
				1.6,
				0
			)
		end
		return Wool.done(
			make,
			body,
			{ locks = 100, length = 0.16, where = Wool.bare({ 0, 1.9, 1.5, 1.05 }) },
			bare:Minor()
		)
	end,

	-- An alpaca child, 6 high: practises having a long neck.
	["fluff/alpaca"] = function(make)
		local Shape = make.Shape
		local wool = Shape.puff(
			{ { 0, 2.4, -1, 1.6 }, { 0, 2.4, 0.3, 1.4 }, { 0, 3.8, 0.9, 0.95 }, { 0, 5, 1, 1.05 } },
			{ detail = 4, colour = Wool.ROSE }
		)
		local bare = Shape.new()
		local face = Shape.ball(Vector3.new(1.6, 1.5, 1.3), 3):Paint(Wool.CREAM):Move(0, 4.8, 1.75)
		bare:Add(face)
		Wool.on(face, Wool.face(make, 0.5, { nose = 0.6 }), 0, 4.95, bare, 0.04)
		for side = -1, 1, 2 do
			bare:Add(ear(make, Wool.ROSE, Wool.CREAM, 1.3, 0.6):Turn(0, 0, side * -18), side * 0.7, 6.2, 0.9)
			for z = -1.7, 0.6, 2.3 do
				bare:Add(Shape.ball(Vector3.new(0.75, 1.8, 0.75), 1):Paint(Wool.CREAM), side * 0.8, 0.8, z)
			end
		end
		return Wool.done(
			make,
			wool,
			{ puffs = 18, length = 0.22, where = Wool.bare({ 0, 4.9, 1.9, 1 }) },
			bare:Minor()
		)
	end,

	-- A bumblebee in a jumper of its own hair.
	["fluff/bee"] = function(make)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(3, 2.8, 3.8), 3):Paint(function(_, _, z)
			return if math.floor((z + 9.4) / 0.8) % 2 == 0 then Wool.LEMON else Wool.INK
		end)
		local bare = Shape.new()
		local face = Shape.ball(Vector3.new(2, 1.8, 1.2), 3):Paint(Wool.CREAM):Move(0, 0, 1.55)
		bare:Add(face)
		Wool.on(face, Wool.face(make, 0.62, { nose = false, mouth = "open" }), 0, 0.2, bare, 0.05)
		for side = -1, 1, 2 do
			bare:Add(
				Shape.ball(Vector3.new(2.2, 0.3, 1.3), 2):Paint(0xDCEBFF):Turn(0, side * 20, side * 32),
				side * 1.5,
				1.7,
				-0.3
			)
			bare:Add(Wool.line(Shape, { { side * 0.3, 0.9, 1.6 }, { side * 0.7, 1.7, 1.9 } }, 0.14))
		end
		return Wool.done(
			make,
			body,
			{ locks = 120, length = 0.13, comb = { 0, 0, -1 }, where = Wool.bare({ 0, 0, 1.8, 1.2 }) },
			bare:Minor()
		)
	end,

	-- A sloth who hangs below an island (origin: what he holds on to). He sees the flyer when the flyer is long gone.
	["fluff/sloth"] = function(make)
		local Shape = make.Shape
		local body = Shape.puff({ { 0, -5.4, 0, 2 }, { 0, -7.4, 0, 2.2 } }, { detail = 3, colour = 0xB98E77 })
		local bare = Shape.new()
		for side = -1, 1, 2 do
			bare:Add(
				Wool.limb(
					Shape,
					{ { side * 1.4, -5.4, 0 }, { side * 2.4, -2.6, 0.4 }, { side * 1.7, 0.4, 0 } },
					0.62,
					0xB98E77,
					1
				)
			)
			bare:Add(Wool.paw(make, 1.9, 0xB98E77):Turn(40, 0, 0), side * 1.4, -9.2, 1.4)
		end
		local head = Shape.ball(Vector3.new(3.8, 3.2, 3), 3):Paint(Wool.CREAM):Move(0, -4.2, 1)
		bare:Add(head)
		for side = -1, 1, 2 do
			Wool.on(
				head,
				Wool.disc(Shape, 1.3, 0.85, 0x8A6250, 10):Turn(0, 0, side * -18),
				side * 0.8,
				-4.1,
				bare,
				0.05
			)
		end
		Wool.on(
			head,
			Wool.face(make, 0.66, { nose = 0.8, noseColour = Wool.INK, blush = false }),
			0,
			-4.1,
			bare,
			0.1
		)
		return Wool.done(
			make,
			body,
			{ locks = 70, length = 0.2, where = Wool.bare({ 0, -4.3, 2, 1.9 }) },
			bare:Minor()
		)
	end,

	-- A bat, wrapped in his blanket, upside down (origin above him).
	["fluff/bat"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe(
			{ { 0, 0 }, { 0.7, -0.5 }, { 1.7, -2.4 }, { 1.8, -4 }, { 1.2, -5 }, { 0, -5.2 } },
			{ sides = 12, smooth = 1, colour = Wool.MINT }
		)
		body:Paint(function(x, y, z)
			return if math.floor((y + math.atan2(z, x) * 0.7 + 20) / 0.9) % 2 == 0
				then Wool.MINT
				else Wool.CREAM
		end)
		local bare = Shape.new()
		local head = Shape.ball(Vector3.new(3, 2.6, 2.6), 3):Paint(Wool.PLUM):Move(0, -5.6, 0.2)
		bare:Add(head)
		Wool.on(head, Wool.face(make, 0.62, { nap = true, nose = 0.5 }):Turn(0, 0, 180), 0, -5.7, bare, 0.06)
		for side = -1, 1, 2 do
			bare:Add(ear(make, Wool.PLUM, Wool.PAD, 2, 1.1):Turn(0, 0, side * 28), side * 1.1, -7.1, 0.1)
			bare:Add(Shape.ball(Vector3.new(0.5, 0.9, 0.5), 1):Paint(Wool.PLUM), side * 0.4, 0.1, 0)
		end
		return Wool.done(make, body, { locks = 60, length = 0.13 }, bare:Minor())
	end,

	-- A dust bunny. From under the bed. It is very proud of being a real bunny.
	["fluff/dustbunny"] = function(make)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(3.6, 3.2, 3.2), 3):Paint(0xB9B4CF):Move(0, 1.6, 0)
		local bare = Shape.new()
		Wool.on(body, Wool.face(make, 0.9, { nose = 0.4 }), 0, 1.8, bare, 0.16)
		for side = -1, 1, 2 do
			bare:Add(
				ear(make, 0xB9B4CF, Wool.PAD, 2.8, 0.95):Turn(0, 0, side * (if side == 1 then -52 else 12)),
				side * (if side == 1 then 1.7 else 0.8),
				if side == 1 then 3.3 else 4,
				0
			)
		end
		return Wool.done(
			make,
			body,
			{ locks = 110, length = 0.24, comb = { 0, 0, 0 }, where = Wool.bare({ 0, 1.7, 1.6, 1.25 }) },
			bare:Minor()
		)
	end,

	-- A mouse in a sock.
	["fluff/mouse"] = function(make)
		local Shape = make.Shape
		local sock = Shape.tube(
			{ { 0, 4, 0 }, { 0, 1.7, 0 }, { 0, 0.9, 0.9 }, { 0, 0.85, 2.7 } },
			1.15,
			{ sides = 9, smooth = 2, soft = 180, colour = Wool.ROSE }
		):Paint(function(_, y, z)
			return if z > 2.3 or (y > 3.3 and y < 3.9)
				then Wool.BLUE
				elseif math.floor((y + z) / 0.7) % 2 == 0 then Wool.ROSE
				else Wool.CREAM
		end)
		local bare = Shape.new()
		local head = Shape.ball(Vector3.new(2.4, 2.1, 2.1), 3):Paint(0xC9BFE6):Move(0, 4.8, 0.2)
		bare:Add(head)
		Wool.on(head, Wool.face(make, 0.62, { nose = 0.7 }), 0, 4.9, bare, 0.05)
		for side = -1, 1, 2 do
			bare:Add(ear(make, 0xC9BFE6, Wool.PAD, 1.7, 1.7), side * 1.2, 5.9, 0)
			bare:Add(Shape.ball(0.6, 1):Paint(0xC9BFE6), side * 0.7, 4, 1.1)
		end
		return Wool.done(make, sock, { locks = 60, length = 0.12 }, bare:Minor())
	end,
}
