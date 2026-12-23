-- Decor of Plush Hills: stuffed, sewn, buttoned. What each does: src/client/Acts/plush.luau.
local Bits = require(script.Parent.Parent.Bits)

local ROSE, SKY, MINT, CREAM, HONEY, PLUM = 0xFF9EC4, 0x8CCBF2, 0xA9E5BB, 0xFFF6E0, 0xF6C667, 0xB48CE0
local BEAR, THREAD = 0xC98F5E, 0x6B4A5E

-- Plush, with few long stitches: they are what costs.
local function plush(make, shape, face, options)
	local o = options or {}
	local pieces = make.Craft.plush(shape, {
		unit = o.unit,
		seams = if o.seams == nil then false else o.seams,
		thread = o.thread or CREAM,
		patch = o.patch or false,
		button = o.button or false,
		stitch = o.stitch or 0.08,
		fine = o.fine or 0.4,
	})
	if face then
		pieces[1].shape:Add(face)
	end
	return pieces
end

-- Button eyes with a cross of thread, and a stitched mouth.
local function buttons(Shape, body, into, x, y, size, options)
	local o = options or {}
	for _, side in { -1, 1 } do
		local eye = Shape.lathe({
			{ 0, 0.12 * size },
			{ 0.36 * size, 0.12 * size },
			{ 0.5 * size, 0.2 * size },
			{ 0.5 * size, 0 },
		}, { sides = 10, colour = o.colour or 0x3B2A3F }):Turn(90, 0, 0)
		eye:Add(
			Shape.box(Vector3.new(size * 0.4, size * 0.09, size * 0.06), { round = 0 })
				:Paint(CREAM)
				:Turn(0, 0, 45),
			0,
			0,
			size * 0.16
		)
		eye:Add(
			Shape.box(Vector3.new(size * 0.4, size * 0.09, size * 0.06), { round = 0 })
				:Paint(CREAM)
				:Turn(0, 0, -45),
			0,
			0,
			size * 0.16
		)
		Bits.on(body, eye:Minor(), side * x, y, into, 0.04)
		if o.cheeks ~= false then
			Bits.on(
				body,
				Bits.disc(Shape, size * 0.9, size * 0.6, o.cheeks or 0xFF8FB0, 9),
				side * x * 1.75,
				y - size * 0.75,
				into,
				0.1
			)
		end
	end
	local w = o.mouth or size
	Bits.on(
		body,
		Bits.line(Shape, {
			{ -w * 0.7, w * 0.1 },
			{ -w * 0.35, -w * 0.25 },
			{ 0, 0.05 * w },
			{ w * 0.35, -w * 0.25 },
			{ w * 0.7, w * 0.1 },
		}, size * 0.13, THREAD),
		0,
		y - size * 1.05,
		into,
		0.12
	)
	return into
end

local function sleepy(Shape, body, into, x, y, size)
	for _, side in { -1, 1 } do
		Bits.on(
			body,
			Bits.line(
				Shape,
				{ { -size * 0.5, size * 0.1 }, { 0, -size * 0.25 }, { size * 0.5, size * 0.1 } },
				size * 0.13,
				THREAD
			),
			side * x,
			y,
			into,
			0.1
		)
		Bits.on(
			body,
			Bits.disc(Shape, size * 0.8, size * 0.55, 0xFF8FB0, 9),
			side * x * 1.6,
			y - size * 0.6,
			into,
			0.1
		)
	end
	Bits.on(body, Bits.disc(Shape, size * 0.3, size * 0.36, THREAD, 8), 0, y - size * 0.75, into, 0.1)
	return into
end

local function cushion(Shape, w, h, d, colour)
	return Shape.box(
		Vector3.new(w, h, d),
		{ round = math.min(w, h, d) * 0.45, steps = 2, cells = 2, bulge = h * 0.12, colour = colour }
	)
end

local function ears(Shape, body, x, y, z, size, colour, inner)
	for _, side in { -1, 1 } do
		body:Add(Shape.ball(Vector3.new(size, size, size * 0.6), 2):Paint(colour), side * x, y, z)
		body:Add(
			Shape.ball(Vector3.new(size * 0.6, size * 0.6, size * 0.4), 2):Paint(inner):Minor(),
			side * x,
			y,
			z + size * 0.18
		)
	end
end

return {
	-- The bed that puts everybody to sleep, giants too.
	["plush/decor_bed"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local bed = cushion(Shape, 10, 2.2, 12, SKY):Move(0, 1.6, 0)
			for _, x in { -4.2, 4.2 } do
				for _, z in { -5, 5 } do
					bed:Add(Shape.ball(Vector3.new(1.6, 1.4, 1.6), 1):Paint(BEAR), x, 0.6, z)
				end
			end
			-- The headboard is a bear who has gone to sleep already.
			local head = Shape.ball(Vector3.new(8.6, 6.4, 2.4), 3, 2.6):Paint(BEAR):Move(0, 4.8, -6)
			ears(Shape, head, 3.3, 7.6, -6, 2.4, BEAR, 0xF2CFA8)
			local face = sleepy(Shape, head, Shape.new(), 1.7, 5.9, 1.6)
			bed:Add(head)
			bed:Add(cushion(Shape, 4, 1.4, 2.6, CREAM):Turn(-14, 8, 0), -2.3, 3.2, -3.9)
			bed:Add(cushion(Shape, 4, 1.4, 2.6, ROSE):Turn(-14, -6, 0), 2.3, 3.2, -3.9)
			local quilt = Shape.box(
				Vector3.new(10.8, 1.5, 7.8),
				{ round = 0.6, steps = 2, cells = 4, bulge = 0.35, colour = ROSE }
			):Move(0, 2.4, 2.4)
			quilt:Split(function(x, _, z)
				return math.sin(x * 1.2) * math.sin(z * 1.2)
			end, MINT)
			bed:Add(quilt)
			return plush(make, bed, face, {
				unit = 12,
				seams = {
					function(x, y, z)
						return if z > -4 then y - 1.6 + 0 * x else 1
					end,
				},
				fine = 0.3,
			})
		end,
	},

	-- A tomato full of pins. It is softer than it looks.
	["plush/decor_tomato"] = function(make)
		local Shape = make.Shape
		local tomato = Shape.lathe(
			{ { 0, 2.9 }, { 1.4, 3.3 }, { 3.4, 2.9 }, { 4.6, 1.5 }, { 3.8, 0.2 }, { 0, 0 } },
			{
				sides = 20,
				smooth = 1,
				colour = 0xF2545B,
				wave = function(a)
					return 1 + 0.045 * math.sin(a * 5)
				end,
			}
		)
		local face = buttons(Shape, tomato, Shape.new(), 1.1, 1.75, 1)
		local leaf = Shape.slab(
			Shape.Outline.star(5, 2.2, 0.8, 0.2),
			0.25,
			{ round = 0.1, steps = 1, colour = 0x5BB56A }
		):Turn(-90, 0, 0)
		tomato:Add(leaf, 0, 3.25, 0)
		return plush(make, tomato, face, {
			unit = 9,
			seams = {
				function(x, y)
					return if y < 2.6 then x else 1
				end,
			},
			stitch = 0.07,
		})
	end,
	["plush/decor_pin"] = function(make)
		-- Its tip at the origin.
		local Shape = make.Shape
		local pin = Bits.post(Shape, { 0, 0, 0 }, { 0, 2.6, 0 }, 0.1, 0xD8DEE8, 5)
		pin:Add(Shape.ball(0.9, 2):Paint(0xFFFFFF), 0, 2.8, 0)
		return { make.Craft.piece(pin, "SmoothPlastic", { reflectance = 0.08 }) }
	end,

	-- The biggest ball of wool there is. Kittens have been waiting for it all their lives.
	["plush/decor_yarn"] = function(make)
		local Shape = make.Shape
		local ball = Shape.ball(5.4, 3):Paint(PLUM)
		for i = 0, 5 do
			local ring = Shape.tube(
				Bits.ring(10, 2.66, true),
				0.3,
				{ closed = true, sides = 4, colour = if i % 2 == 0 then 0xC9A6EE else 0x9A6BD0 }
			)
			ball:Add(ring:Turn(i * 34, i * 61, i * 23))
		end
		local face = Shape.new()
		face:Add(Bits.face(Shape, 2.3, { mood = "tongue" }), 0, 0, 3.02)
		return plush(make, ball, face, { fine = 0.6 })
	end,

	-- A kangaroo with room for one more.
	["plush/decor_roo"] = function(make)
		local Shape = make.Shape
		local fur = 0xE0A070
		local roo = Shape.bunch(
			{ { 0, 2.8, 0, 2.7 }, { 0, 5.4, 0, 1.8 }, { 0, 7.8, 0.4, 1.7 } },
			{ detail = 3, colour = fur }
		)
		for _, side in { -1, 1 } do
			roo:Add(
				Shape.ball(Vector3.new(0.9, 2.8, 0.7), 2):Paint(fur):Turn(0, 0, -side * 16),
				side * 0.95,
				10.1,
				0.2
			)
			roo:Add(Shape.ball(Vector3.new(1.3, 1, 4), 2):Paint(fur), side * 1.7, 0.45, 1.6)
			roo:Add(
				Shape.tube(
					{ { side * 1.6, 5.6, 0.4 }, { side * 2.4, 4.8, 1.3 }, { side * 1.7, 4.7, 2.2 } },
					0.45,
					{ sides = 6, smooth = 1, cap = "round", colour = fur }
				)
			)
		end
		roo:Add(Shape.tube({ { 0, 1.4, -2 }, { 0, 0.7, -4 }, { 0.6, 0.6, -5.6 } }, function(t)
			return 1.1 - 0.7 * t
		end, { sides = 7, smooth = 1, cap = "round", colour = fur }))
		local face = buttons(Shape, roo, Shape.new(), 0.72, 8.1, 0.7)
		-- The pocket: a felt patch with an open top.
		local pocket = Shape.lathe(
			{ { 0, 0 }, { 1.4, 0.1 }, { 2.1, 1.1 }, { 2.2, 2.2 }, { 1.95, 2.3 }, { 1.7, 1.4 }, { 0, 0.8 } },
			{ sides = 14, colour = CREAM }
		):Scale(1, 1, 0.75)
		roo:Add(pocket, 0, 1.6, 1.75)
		return plush(make, roo, face, { unit = 8, thread = ROSE })
	end,

	-- A caterpillar to crawl through. Something goes in, a bump runs along, something comes out.
	["plush/decor_tunnel"] = function(make)
		-- One ring of it, standing, its hole along z.
		local Shape = make.Shape
		local ring =
			Shape.tube(Bits.ring(14, 2.6), 0.95, { closed = true, sides = 8, smooth = 1, colour = 0xFFFFFF })
				:Move(0, 2.7, 0)
		for _, side in { -1, 1 } do
			ring:Add(Shape.ball(Vector3.new(1.3, 0.8, 1.6), 1):Paint(0xFFB35C), side * 1.7, 0.3, 0.2)
		end
		return plush(make, ring, nil, { fine = 0.7 })
	end,
	["plush/decor_tunnel_head"] = function(make)
		local Shape = make.Shape
		-- The way in is its mouth.
		local head =
			Shape.tube(Bits.ring(16, 2.7), 1.25, { closed = true, sides = 8, smooth = 1, colour = 0x8FD46A })
				:Move(0, 2.9, 0)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			head:Add(Shape.ball(2, 2):Paint(0x8FD46A), side * 1.3, 6.4, 0.3)
			face:Add(Bits.eye(Shape, 1.5, { look = { -side * 0.3, -0.6 } }), side * 1.3, 6.5, 1.35)
			head:Add(
				Shape.tube(
					{ { side * 1.4, 7, 0 }, { side * 1.9, 8.3, -0.2 }, { side * 2.7, 8.9, -0.2 } },
					0.16,
					{ sides = 5, smooth = 1, colour = THREAD }
				)
			)
			head:Add(Shape.ball(0.9, 2):Paint(ROSE), side * 2.8, 9, -0.2)
			face:Add(Bits.disc(Shape, 1.2, 0.8, 0xFF8FB0, 9), side * 2.7, 4.5, 1.15)
		end
		return plush(make, head, face, { fine = 0.6 })
	end,

	-- A bear on a drum. Wind it up.
	["plush/decor_music"] = function(make)
		local Shape = make.Shape
		local drum = Shape.lathe(
			{ { 0, 1.9 }, { 2.9, 1.9 }, { 3.2, 1.6 }, { 3.2, 0.3 }, { 3.4, 0 }, { 0, 0 } },
			{ sides = 16, colour = SKY }
		)
		Bits.around(8, function(a)
			drum:Add(
				Shape.box(Vector3.new(0.3, 1.5, 0.2), { round = 0.08, steps = 1 })
					:Paint(CREAM)
					:Turn(0, 90 - math.deg(a), 24),
				math.cos(a) * 3.2,
				0.95,
				math.sin(a) * 3.2
			)
		end)
		return plush(make, drum, nil, { fine = 0.6 })
	end,
	["plush/decor_music_bear"] = function(make)
		-- Turns on the drum; its feet at the origin.
		local Shape = make.Shape
		local bear = Shape.ball(Vector3.new(2.7, 2.9, 2.4), 3):Paint(BEAR):Move(0, 1.9, 0)
		bear:Add(Shape.ball(Vector3.new(2.9, 2.6, 2.5), 3):Paint(BEAR), 0, 4.2, 0)
		ears(Shape, bear, 1.15, 5.4, 0, 1, BEAR, 0xF2CFA8)
		for _, side in { -1, 1 } do
			bear:Add(
				Shape.ball(Vector3.new(0.9, 2, 0.9), 2):Paint(BEAR):Turn(0, 0, side * 118),
				side * 1.8,
				2.9,
				0.1
			)
			bear:Add(Shape.ball(Vector3.new(1.1, 0.8, 1.5), 2):Paint(BEAR), side * 0.75, 0.45, 0.3)
		end
		bear:Add(Shape.ball(Vector3.new(1.3, 0.9, 0.8), 2):Paint(0xF2CFA8), 0, 3.85, 1.05)
		local face = Shape.new()
		face:Add(Shape.ball(Vector3.new(0.45, 0.32, 0.3), 1):Paint(THREAD), 0, 4.1, 1.45)
		buttons(Shape, bear, face, 0.6, 4.6, 0.55, { mouth = 0.4 })
		-- A tutu, and the key in its back.
		bear:Add(
			Shape.lathe({ { 1.1, 0.25 }, { 2.4, 0.1 }, { 2.5, -0.1 }, { 1.1, 0 } }, {
				sides = 18,
				colour = ROSE,
				wave = function(a)
					return 1 + 0.06 * math.sin(a * 9)
				end,
			}),
			0,
			1.7,
			0
		)
		return plush(make, bear, face, { fine = 0.5 })
	end,
	["plush/decor_key"] = function(make)
		-- The winding key: turns around z, sits at the origin.
		local Shape = make.Shape
		local key = Bits.post(Shape, { 0, 0, 0 }, { 0, 0, -1 }, 0.16, Bits.GOLD, 6)
		for _, side in { -1, 1 } do
			key:Add(
				Shape.tube(Bits.ring(9, 0.5), 0.17, { closed = true, sides = 5, colour = Bits.GOLD }),
				side * 0.55,
				0,
				-1.1
			)
		end
		return { make.Craft.piece(key, "SmoothPlastic", { reflectance = 0.15 }) }
	end,

	-- Pillows, piled up on purpose.
	["plush/decor_fort"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local fort = Shape.new()
			local colours = { ROSE, SKY, MINT, HONEY, PLUM, CREAM }
			local n = 0
			local function pillow(x, y, z, w, h, d, turn, tilt)
				n += 1
				fort:Add(
					cushion(Shape, w, h, d, colours[n % 6 + 1]):Turn(tilt or 0, turn or 0, (n % 3 - 1) * 4),
					x,
					y,
					z
				)
			end
			for row = 0, 2 do
				for _, side in { -1, 1 } do
					pillow(side * 3.7, 0.9 + row * 1.65, 0.6 * (row % 2), 2.2, 1.9, 5, side * 3)
				end
				if row < 2 then -- above them a window to throw through
					pillow(0, 0.9 + row * 1.65, -3.4, 5.6, 1.9, 2.1, 0)
				end
			end
			pillow(0, 5.8, -0.6, 9.4, 1.5, 7.4, 0, 3)
			fort:Add(Shape.tube({ { 2.6, 6, -1 }, { 2.9, 10, -1 } }, 0.18, { sides = 4, colour = BEAR }))
			fort:Add(
				Shape.slab({ { 0, 0 }, { 2.8, 0.9 }, { 0, 1.8 } }, 0.3, { colour = 0xF2545B }),
				2.95,
				8.1,
				-1
			)
			local face = Shape.new()
			face:Add(Bits.eye(Shape, 0.8, { look = { 0, 0 } }), -0.55, 2.4, -2.2)
			face:Add(Bits.eye(Shape, 0.8, { look = { 0, 0 } }), 0.55, 2.4, -2.2)
			return plush(make, fort, face, { unit = 10, fine = 0.64 })
		end,
	},

	-- A hammock knitted by somebody's grandmother, between two trees of felt.
	["plush/decor_hammock"] = function(make)
		local Shape = make.Shape
		local trees = Shape.new()
		local face = Shape.new()
		for _, side in { -1, 1 } do
			trees:Add(
				Shape.tube({ { side * 5.6, 0, 0 }, { side * 5.9, 3, 0 }, { side * 5.4, 6, 0 } }, function(t)
					return 0.95 - 0.3 * t
				end, { sides = 8, smooth = 1, cap = "round", colour = BEAR })
			)
			local crown = Shape.ball(Vector3.new(4.6, 4.8, 4), 2, 2.3)
				:Paint(if side < 0 then MINT else 0x7FCFA0)
				:Move(side * 5.5, 7.8, 0)
			trees:Add(crown)
			face:Add(
				Bits.face(Shape, 1.7, { mood = if side < 0 then "sleep" else "smile" }),
				side * 5.5,
				7.8,
				2.12
			)
		end
		return plush(make, trees, face, { unit = 8 })
	end,
	["plush/decor_hammock_net"] = function(make)
		-- Hangs between -5 and 5, from the origin's height.
		local Shape = make.Shape
		local net = Shape.sheet(8, 3.4, {
			cells = { 10, 4 },
			thick = 0.35,
			colour = ROSE,
			at = function(u, v)
				local x = (u - 0.5) * 8
				local open = 0.35 + 0.65 * math.sin(u * math.pi) ^ 0.5
				local z = (v - 0.5) * 3.4 * open
				return x, -2.9 * math.sin(u * math.pi) + 0.9 * (2 * v - 1) ^ 2 * open, z
			end,
		})
		net:Split(function(x)
			return math.sin(x * 2.6)
		end, CREAM)
		for _, side in { -1, 1 } do
			for _, z in { -0.5, 0.5 } do
				net:Add(Bits.post(Shape, { side * 5.2, 0.4, 0 }, { side * 3.9, 0, z }, 0.12, THREAD, 4))
			end
		end
		return plush(make, net, nil, { fine = 0.8 })
	end,

	-- Two socks and a drama in one act.
	["plush/decor_theatre"] = function(make)
		local Shape = make.Shape
		local stage = cushion(Shape, 8, 3.2, 2.6, 0xD94F70):Move(0, 1.6, 0)
		for _, side in { -1, 1 } do
			stage:Add(Bits.post(Shape, { side * 3.6, 2.6, 0 }, { side * 3.6, 8, 0 }, 0.4, HONEY, 7))
			stage:Add(Shape.sheet(1.8, 4.6, {
				cells = { 7, 2 },
				thick = 0.25,
				colour = 0xD94F70,
				at = function(u, v)
					local pull = 1 - 0.35 * math.sin(v * math.pi)
					return side * (3.4 - u * 1.9 * pull), 7.8 - v * 4.6, 0.7 + 0.22 * math.sin(u * 15)
				end,
			}))
		end
		local roof = cushion(Shape, 9, 1.7, 2.8, HONEY):Move(0, 8.4, 0)
		stage:Add(roof)
		for i = -2, 2 do
			stage:Add(Shape.ball(Vector3.new(1.6, 1.3, 0.5), 1):Paint(0xD94F70), i * 1.7, 7.4, 1.3)
		end
		local face = Bits.face(Shape, 1.6, { mood = "laugh", cheeks = false }):Move(0, 8.5, 1.6)
		face:Add(Shape.slab(Shape.Outline.star(5, 1, 0.5), 0.2, { colour = HONEY }):Minor(), 0, 1.7, 1.8)
		return plush(make, stage, face, { unit = 8, fine = 0.6 })
	end,
	["plush/decor_sock"] = function(make)
		-- Looks out over the stage; comes up from the origin.
		local Shape = make.Shape
		local sock = Shape.tube(
			{ { 0, -1.5, 0 }, { 0, 0.6, 0 }, { 0, 1.8, 0.1 }, { 0, 2.4, 1 }, { 0, 2.3, 1.7 } },
			function(t)
				return 0.72 + 0.16 * math.sin(t * 5)
			end,
			{ sides = 9, smooth = 2, cap = "round", colour = 0xFFFFFF }
		)
		sock:Split(function(_, y)
			return math.sin(y * 4.5) - 0.3
		end, 0xE6E0F0)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			sock:Add(Shape.ball(0.62, 2):Paint(CREAM), side * 0.38, 3.15, 1)
			face:Add(Shape.ball(0.3, 1):Paint(0x3B2A3F), side * 0.36, 3.2, 1.26)
			sock:Add(
				Shape.tube(
					{ { side * 0.2, 3, 0.2 }, { side * 0.6, 3.6, 0 }, { side * 0.9, 3.3, -0.2 } },
					0.14,
					{ sides = 4, smooth = 1, colour = 0xF2545B }
				)
			)
		end
		face:Add(Shape.ball(Vector3.new(0.9, 0.2, 0.7), 1):Paint(0xF2545B), 0, 2, 2.2)
		return plush(make, sock, face, { fine = 0.8 })
	end,

	-- A monster whose mouth is a zipper. It eats hats and gives them back clean.
	["plush/decor_zip"] = function(make)
		local Shape = make.Shape
		local jaw = Shape.lathe(
			{ { 0, 2.3 }, { 2.9, 2.3 }, { 3.6, 2.1 }, { 3.7, 0.9 }, { 3, 0 }, { 0, 0 } },
			{ sides = 18, smooth = 1, colour = MINT }
		)
		for _, side in { -1, 1 } do
			jaw:Add(Shape.ball(Vector3.new(1.8, 1, 2.2), 2):Paint(0x7FCFA0), side * 1.9, 0.4, 2.6)
			jaw:Add(
				Shape.ball(Vector3.new(1.2, 2.2, 1.2), 2):Paint(MINT):Turn(0, 0, side * 40),
				side * 3.8,
				1.5,
				0.6
			)
		end
		local inside = Shape.lathe(
			{ { 0, 0.05 }, { 2.9, 0.05 }, { 2.9, 0 } },
			{ sides = 14, colour = 0x7A2E4F }
		)
			:Move(0, 2.32, 0)
		inside:Add(Shape.ball(Vector3.new(2, 0.6, 2.6), 1):Paint(0xFF7F96), 0, 2.4, 1.2)
		Bits.around(18, function(a)
			inside:Add(
				Shape.box(Vector3.new(0.5, 0.42, 0.4), { round = 0.06, steps = 1 })
					:Paint(Bits.GOLD)
					:Turn(0, 90 - math.deg(a), 0),
				math.cos(a) * 3.35,
				2.4,
				math.sin(a) * 3.35
			)
		end)
		return plush(make, jaw, inside:Minor(), { fine = 0.5 })
	end,
	["plush/decor_zip_lid"] = function(make)
		-- Hinged at its back edge.
		local Shape = make.Shape
		local head = Shape.lathe(
			{ { 0, 3 }, { 2, 2.7 }, { 3.4, 1.4 }, { 3.7, 0.2 }, { 3.3, 0 }, { 0, 0 } },
			{ sides = 18, smooth = 1, colour = MINT }
		):Move(0, 0, 3.4)
		for i, at in { { -1.4, 2.8, 1.5 }, { 1.4, 2.8, 1.5 }, { 0, 3.5, 1.2 } } do
			head:Add(
				Shape.lathe(
					{ { 0, 1.1 }, { 0.5, 0 }, { 0, -0.1 } },
					{ sides = 7, colour = if i == 3 then ROSE else HONEY }
				),
				at[1],
				at[2] - 0.1,
				at[3] + 1.2
			)
		end
		local face = buttons(Shape, head, Shape.new(), 1.3, 1.75, 1.3, { mouth = 0.01 })
		Bits.around(18, function(a)
			face:Add(
				Shape.box(Vector3.new(0.4, 0.36, 0.4), { round = 0.06, steps = 1 })
					:Paint(Bits.GOLD)
					:Turn(0, 90 - math.deg(a), 0),
				math.cos(a) * 3.35,
				0,
				math.sin(a) * 3.35 + 3.4
			)
		end, 0.17)
		return plush(make, head, face:Minor(), { fine = 0.5 })
	end,

	-- A teddy as an armchair. It hugs back.
	["plush/decor_chair"] = function(make)
		local Shape = make.Shape
		local fur = 0xE8B48A
		local bear = Shape.bunch({ { 0, 2.6, -1.4, 3 }, { 0, 6.6, -1.5, 2.3 } }, { detail = 3, colour = fur })
		bear:Flat(0)
		ears(Shape, bear, 1.8, 8.5, -1.5, 1.6, fur, CREAM)
		for _, side in { -1, 1 } do
			bear:Add(Shape.ball(Vector3.new(2, 1.9, 4.2), 2):Paint(fur), side * 2, 1, 2)
			bear:Add(Shape.ball(Vector3.new(1.4, 1.5, 0.5), 2):Paint(CREAM), side * 2, 1.1, 4)
		end
		bear:Add(cushion(Shape, 3.2, 1, 2.8, ROSE), 0, 1.6, 1.5)
		bear:Add(Shape.ball(Vector3.new(1.7, 1.2, 1), 2):Paint(CREAM), 0, 6.2, 0.6)
		local face = Shape.new()
		face:Add(Shape.ball(Vector3.new(0.65, 0.45, 0.4), 1):Paint(THREAD), 0, 6.55, 1.05)
		buttons(Shape, bear, face, 0.95, 7.3, 0.8, { mouth = 0.6 })
		return plush(make, bear, face, { unit = 8, patch = SKY, fine = 0.4 })
	end,
	["plush/decor_chair_arm"] = function(make)
		-- From the shoulder at the origin along +z.
		local Shape = make.Shape
		local arm = Shape.tube({ { 0, 0, 0 }, { 0, -0.7, 1.6 }, { 0, -0.8, 3.4 } }, function(t)
			return 0.75 + 0.2 * t
		end, { sides = 8, smooth = 2, cap = "round", colour = 0xE8B48A })
		return plush(make, arm, nil, { fine = 0.7 })
	end,

	-- It shows the real time and does not think much of it.
	["plush/decor_clock"] = function(make)
		local Shape = make.Shape
		local house = Shape.box(
			Vector3.new(4.4, 7, 2.6),
			{ round = 0.5, steps = 2, cells = 1, bulge = 0.2, colour = PLUM }
		):Move(0, 3.6, 0)
		for _, side in { -1, 1 } do
			house:Add(cushion(Shape, 4.2, 1, 3.6, 0xF2545B):Turn(0, 0, -side * 40), side * 1.35, 7.9, 0)
			house:Add(Shape.ball(Vector3.new(1.4, 0.9, 1.6), 1):Paint(HONEY), side * 1.4, 0.3, 0.4)
		end
		house:Add(
			Shape.lathe(
				{ { 0, 0.3 }, { 1.65, 0.25 }, { 1.85, 0 }, { 1.6, -0.2 } },
				{ sides = 16, smooth = 1, colour = CREAM }
			):Turn(90, 0, 0),
			0,
			4,
			1.35
		)
		house:Add(Bits.arch(Shape, 1.7, 1.8, 0.3, 0x5A3A80), 0, 6, 1.35)
		local face = Shape.new()
		Bits.around(12, function(a, i)
			face:Add(
				Bits.disc(
					Shape,
					if i % 3 == 1 then 0.34 else 0.18,
					if i % 3 == 1 then 0.34 else 0.18,
					THREAD,
					6
				),
				math.sin(a) * 1.35,
				4 + math.cos(a) * 1.35,
				1.72
			)
		end)
		for _, side in { -1, 1 } do
			face:Add(Bits.disc(Shape, 0.32, 0.42, THREAD, 8), side * 0.5, 4.3, 1.74)
			face:Add(Bits.disc(Shape, 0.4, 0.26, 0xFF8FB0, 8), side * 0.85, 3.8, 1.73)
		end
		face:Add(
			Bits.line(Shape, { { -0.3, 0.05 }, { 0, -0.12 }, { 0.3, 0.05 } }, 0.08, THREAD),
			0,
			3.45,
			1.76
		)
		return plush(make, house, face, { unit = 7, fine = 0.5 })
	end,
	["plush/decor_hand"] = function(make)
		-- Points up from the origin, one stud long.
		local Shape = make.Shape
		return {
			make.Craft.piece(
				Shape.slab(
					Shape.Outline.leaf(1.2, 0.34, 3),
					0.14,
					{ round = 0.05, steps = 1, colour = 0xF2545B }
				)
					:Move(0, 0.5, 0),
				"SmoothPlastic"
			),
		}
	end,
	["plush/decor_cuckoo"] = function(make)
		local Shape = make.Shape
		local bird = Shape.ball(Vector3.new(1.3, 1.3, 1.6), 3):Paint(SKY)
		bird:Add(
			Shape.lathe({ { 0, 0.8 }, { 0.28, 0 }, { 0, -0.1 } }, { sides = 6, colour = 0xFFB35C })
				:Turn(90, 0, 0),
			0,
			0,
			0.7
		)
		for i = -1, 1 do
			bird:Add(
				Shape.ball(Vector3.new(0.2, 0.7, 0.2), 1):Paint(ROSE):Turn(0, 0, i * 28),
				i * 0.2,
				0.8,
				0
			)
		end
		local face = buttons(Shape, bird, Shape.new(), 0.32, 0.25, 0.34, { mouth = 0.01, cheeks = false })
		return plush(make, bird, face, { fine = 0.8 })
	end,
}
