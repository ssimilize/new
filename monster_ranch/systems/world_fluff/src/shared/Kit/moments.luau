-- What the moments need. Sizes for scale 1.
local Wool = require(script.Parent.Parent.Wool)

return {
	--[[
		The beast: only the head, as large as a town (90 across), origin in the middle, face at +z. Without eyes and
		mouth: these are `beast_nap`, `beast_wake` and `beast_sneeze`, put on the same place.
	]]
	["fluff/beast"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local head = Shape.puff(
				{ { 0, 0, -8, 40 }, { 24, -12, 4, 24 }, { -24, -12, 4, 24 }, { 0, 14, 0, 32 } },
				{ detail = 6, colour = Wool.LILAC }
			)
			local bare = Shape.new()
			local muzzle = Shape.ball(Vector3.new(44, 28, 26), 4):Paint(Wool.CREAM):Move(0, -14, 27)
			bare:Add(muzzle)
			bare:Add(Shape.ball(Vector3.new(17, 11, 11), 4, 2.4):Paint(Wool.PAD), 0, -3, 38)
			for side = -1, 1, 2 do
				bare:Add(Wool.disc(Shape, 3.6, 2.6, 0xB64A70, 8), side * 3.6, -4.6, 43.4)
				for k = -1, 1 do
					bare:Add(Wool.line(Shape, {
						{ side * 17, -14 + k * 4, 33 },
						{ side * 34, -13 + k * 8, 38 },
						{ side * 50, -17 + k * 12, 36 },
					}, 0.8, Wool.PLUM))
				end
			end
			return Wool.done(make, head, {
				puffs = 50,
				length = 0.16,
				seed = 12,
				where = Wool.bare({ 0, -10, 34, 26 }, { 18, 10, 30, 13 }, { -18, 10, 30, 13 }),
			}, bare:Minor())
		end,
	},
	["fluff/beast_ear"] = function(make)
		local Shape = make.Shape
		local ear = Shape.lathe(
			{ { 12, 0 }, { 13.4, 8 }, { 9, 24 }, { 0, 34 } },
			{ sides = 10, smooth = 1, colour = Wool.LILAC }
		):Scale(1, 1, 0.55)
		local inner = Shape.lathe(
			{ { 8, 3 }, { 8.6, 9 }, { 5, 22 }, { 0, 28 } },
			{ sides = 8, smooth = 1, colour = Wool.PAD }
		)
			:Scale(1, 1, 0.3)
			:Move(0, 0, 5.4)
		return Wool.done(make, ear, {
			locks = 90,
			length = 0.22,
			comb = { 0, 1, 0 },
			where = function(_, _, z)
				return z < 3
			end,
		}, inner:Minor())
	end,
	["fluff/beast_nap"] = function(make)
		local Shape = make.Shape
		local face = Shape.new()
		for side = -1, 1, 2 do
			face:Add(
				Wool.line(Shape, { { -7, 2, 0 }, { 0, -2.4, 1.6 }, { 7, 2, 0 } }, 1.5):Turn(0, side * 14, 0),
				side * 18,
				9,
				36.5
			)
			face:Add(
				Wool.line(Shape, { { 0, 0, 0 }, { side * 5, -4, 0.4 }, { side * 11, -1, -1.6 } }, 1.2),
				0,
				-14,
				40.6
			)
			face:Add(Wool.disc(Shape, 13, 8, Wool.ROSE, 10):Turn(0, side * 34, 0), side * 29, -3, 32)
		end
		return { make.Craft.piece(face:Plain("box"), "SmoothPlastic") }
	end,
	-- Eyes pressed shut, mouth wide open.
	["fluff/beast_sneeze"] = function(make)
		local Shape = make.Shape
		local face = Shape.new()
		for side = -1, 1, 2 do
			face:Add(
				Wool.line(Shape, { { side * 6, 5, 0 }, { side * -5, 0, 1.4 }, { side * 6, -5, 0 } }, 1.8)
					:Turn(0, side * 14, 0),
				side * 18,
				9,
				36.8
			)
			face:Add(Wool.disc(Shape, 14, 9, Wool.PAD, 10):Turn(0, side * 34, 0), side * 29, -3, 32)
		end
		face:Add(Shape.ball(Vector3.new(26, 22, 6), 3):Paint(0x7A2F57), 0, -20, 39)
		face:Add(Shape.ball(Vector3.new(16, 9, 4), 2):Paint(Wool.PAD), 0, -26, 41)
		return { make.Craft.piece(face:Minor():Plain("box"), "SmoothPlastic") }
	end,

	-- One of the two mountains that fight: 60 high, laughing. Its arm is `mountain_arm`.
	["fluff/mountain"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe({
			{ 0, -30 },
			{ 17, -26 },
			{ 27, -14 },
			{ 23, 2 },
			{ 13, 20 },
			{ 0, 31 },
		}, { sides = 16, smooth = 1, colour = Wool.BLUE }):Lumps(2.4, 14, 8)
		body:Paint(function(x, y, z)
			return if y > 14 + 3 * math.sin(math.atan2(z, x) * 5)
				then Wool.SNOW
				elseif y < -16 then Wool.LILAC
				else Wool.BLUE
		end)
		local bare = Shape.new()
		Wool.on(body, Wool.face(make, 9, { mouth = "open", nose = false, blush = Wool.PAD }), 0, 0, bare, 1)
		return Wool.done(
			make,
			body,
			{ puffs = 36, length = 0.17, seed = 5, where = Wool.bare({ 0, -2, 22, 14 }) },
			bare:Minor()
		)
	end,
	-- From the shoulder (origin) up, 30 long.
	["fluff/mountain_arm"] = function(make)
		local Shape = make.Shape
		local arm = Wool.limb(Shape, { { 0, -2, 0 }, { 2, 10, 0 }, { 0, 23, 0 } }, function(share)
			return 5 - 1.4 * share
		end, Wool.BLUE, 1)
		return Wool.done(
			make,
			arm,
			{ locks = 60, length = 0.2, comb = { 0, 1, 0 } },
			Wool.paw(make, 13, Wool.SNOW):Move(0, 27, 0):Minor()
		)
	end,

	--[[
		The comb: four teeth 48 apart along x, 118 long up from its back at y = -62. The origin is in the middle of the
		middle gap, where the flyer goes through. Hair is still in it.
	]]
	["fluff/comb"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local comb = Shape.box(Vector3.new(172, 24, 9), { round = 4, steps = 1, colour = Wool.PEACH })
				:Move(0, -66, 0)
			for i = -1.5, 1.5 do
				comb:Add(
					Shape.lathe(
						{ { 5.5, 0 }, { 5.2, 70 }, { 3, 108 }, { 0, 113 } },
						{ sides = 8, smooth = 1, colour = Wool.PEACH }
					),
					i * 48,
					-57,
					0
				)
			end
			local extra = Shape.new()
			for side = -1, 1, 2 do
				extra:Add(
					Wool.face(make, 9, { nap = true, nose = false }):Turn(0, if side == 1 then 0 else 180, 0),
					0,
					-63,
					side * 4.8
				)
			end
			for i, at in { { -72, -30 }, { -24, -42 }, { 24, -38 }, { 72, -26 }, { -72, 10 }, { 72, 18 } } do
				extra:Add(
					Shape.tube(
						Wool.ring(9, function(a)
							return 8 + math.sin(a * 2 + i)
						end),
						2.6,
						{
							closed = true,
							sides = 5,
							smooth = 1,
							soft = 180,
							colour = if i % 2 == 0 then Wool.MINT else Wool.LILAC,
						}
					):Turn(72, i * 30, 0),
					at[1],
					at[2],
					0
				)
			end
			return { make.Craft.piece(comb:Shade({}):Add(extra:Minor()), "SmoothPlastic") }
		end,
	},
	-- What the comb leaves: a long wave of combed fur, 90 long along y, 10 wide.
	["fluff/wave"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 7 do
			points[i + 1] = { math.sin(i * 1.5) * 5, i * 13 - 45, 0 }
		end
		local wave = Shape.tube(points, function(share)
			return 1 + 4 * math.sin(share * math.pi)
		end, { sides = 6, smooth = 2, soft = 180, colour = Wool.LILAC })
		return Wool.done(make, wave, { unit = 30, locks = 90, length = 0.2, comb = { 0, 1, 0 } })
	end,

	-- The hoop of a baby's mobile, radius 48.
	["fluff/mobile"] = function(make)
		local Shape = make.Shape
		local hoop = Shape.tube(
			Wool.ring(28, function()
				return 50
			end),
			2.4,
			{ closed = true, sides = 6, smooth = 1, soft = 180, colour = Wool.CREAM }
		):Paint(function(x, y)
			return if math.floor((math.atan2(y, x) / math.pi + 1) * 12) % 2 == 0
				then Wool.CREAM
				else Wool.BLUE
		end)
		return { make.Craft.piece(hoop:Shade({}), "SmoothPlastic") }
	end,
	-- What hangs in it: a moon with a face, 16 high.
	["fluff/moon"] = function(make)
		local Shape = make.Shape
		local moon = Shape.slab(
			Shape.Outline.crescent(8, 0.82, 18),
			3.4,
			{ puff = 1.2, rings = 1, colour = Wool.LEMON }
		)
		local x0, _, _, x1 = moon:Bounds()
		moon:Move(-(x0 + x1) / 2, 0, 0)
		local face = Shape.new()
		Wool.on(moon, Wool.face(make, 1.9, { nap = true, nose = false, apart = 0.8 }), -1.5, 0.6, face, 0.2)
		return Wool.done(make, moon, { locks = 60, length = 0.12 }, face:Minor())
	end,

	-- A cat's tail without an end: one ring of it, 22 long along y, 9 thick; `tail_tip` closes it.
	["fluff/tail"] = function(make)
		local Shape = make.Shape
		local ring = Shape.lathe(
			{ { 0, -13 }, { 6.8, -11 }, { 8, 0 }, { 6.8, 11 }, { 0, 13 } },
			{ sides = 10, smooth = 1, colour = Wool.PEACH }
		):Paint(function(_, y)
			return if y > 2 then 0xF7966F else Wool.PEACH
		end)
		return Wool.done(make, ring, { unit = 20, locks = 70, length = 0.3, comb = { 0, 1, 0 } })
	end,
	["fluff/tail_tip"] = function(make)
		local Shape = make.Shape
		local tip = Shape.ball(Vector3.new(19, 34, 19), 3):Paint(function(_, y)
			return if y > 0 then Wool.SNOW else Wool.PEACH
		end)
		return Wool.done(make, tip, { locks = 90, length = 0.3, comb = { 0, 1, 0 } })
	end,
}
