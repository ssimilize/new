-- What the moments need. Sizes for scale 1.
local Wool = require(script.Parent.Parent.Wool)

local GREY, TUSK, SNOW, SKIN = 0xA58AE0, 0xFFEFD2, 0xFFF7EE, 0x86AEFF

-- Where the front of a swollen ball { width, height, depth, power } is.
local function front(size: { number }, x: number, y: number): number
	local p = size[4]
	local left = 1 - (math.abs(x) / size[1] * 2) ^ p - (math.abs(y) / size[2] * 2) ^ p
	return size[3] / 2 * math.max(left, 0) ^ (1 / p)
end

local HEAD = { 84, 74, 62, 2.2 } -- the mammoth
local EYES = { x = 21, y = 5, size = 19 }

return {
	--[[
		The one who sneezes: the head of a mammoth, as large as a town (90 across), origin in the middle, face at +z. Trunk and ears
		are things of their own, because they do the work; `beast_lids` lie on her eyes while she sneezes.
	]]
	["fluff/beast"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local head = Shape.ball(Vector3.new(HEAD[1], HEAD[2], HEAD[3]), 5, HEAD[4]):Paint(GREY):Soft(180)
			head:Add(Shape.ball(Vector3.new(50, 40, 44), 3):Paint(GREY):Soft(180), 0, 32, -4)
			head:Add(Shape.ball(Vector3.new(58, 34, 40), 3):Paint(GREY):Soft(180), 0, -24, 12)
			local function free(x: number, y: number, z: number): boolean
				return y > -36 and not (z > 8 and y < 24 and math.abs(x) < 36)
			end
			local pieces = make.Craft.fluff(head, {
				unit = 80,
				seed = 12,
				face = {
					cute = true,
					cell = 0.62,
					y = EYES.y,
					size = EYES.size,
					apart = EYES.x / EYES.size,
					mouth = false,
					skin = GREY,
					iris = 0xE0903A,
					lid = 0.3,
					angle = -0.6,
					look = { 0, 0.1 },
					cheeks = 0xFF9EB0,
				},
				tufts = {
					count = 66,
					length = 0.24,
					width = 1,
					pale = 0.36,
					comb = { 0, -1, -0.2 },
					where = free,
				},
				where = free,
			})
			local out, last = pieces[1].shape, Shape.new()
			for _, side in { -1, 1 } do
				last:Add(Shape.tube({
					{ side * 16, -22, 24 },
					{ side * 24, -36, 40 },
					{ side * 26, -40, 60 },
					{ side * 18, -30, 74 },
				}, function(t)
					return 5.6 * (1 - t) ^ 0.6 + 0.9
				end, { sides = 10, smooth = 2, cap = "round", colour = TUSK, soft = 180 }))
			end
			out:Add(last:Bare())
			-- A parting that nobody has combed for ten thousand years.
			for i = 0, 10 do
				local a = math.rad(-75 + 15 * i)
				local dx, dz = math.sin(a), math.cos(a)
				make.Craft.Details.stand(
					out,
					make.Craft.Details.tuft(0.62, 0x8A6FC8, 0xDCCBFF, if i % 2 == 0 then 0.12 else -0.12),
					{ dx * 15, 46 - 2 * (i % 2), 8 + dz * 12, dx * 0.66, -0.55, dz * 0.66 },
					27 + 5 * math.sin(i * 2.2),
					-dx * 0.5,
					-0.75,
					-dz * 0.5,
					0
				)
			end
			return pieces
		end,
	},
	-- Her trunk, from its root (origin) down, 62 long, two fingers at the end.
	["fluff/beast_trunk"] = function(make)
		local Shape = make.Shape
		local trunk = Shape.tube(
			{ { 0, 6, -8 }, { 0, -8, 4 }, { 0, -28, 8 }, { 0, -46, 11 }, { 0, -58, 20 } },
			function(t)
				return 14.5 - 7.6 * t ^ 0.8 + 0.7 * math.sin(t * 44)
			end,
			{ sides = 12, smooth = 4, cap = "round", colour = GREY, soft = 180 }
		)
		local tip = Shape.ball(Vector3.new(11, 11, 5), 3):Paint(0xFFB0BE):Soft(180):Turn(-54, 0, 0)
		trunk:Add(tip, 0, -61.6, 25)
		for _, side in { -1, 1 } do
			trunk:Add(
				Shape.ball(Vector3.new(3, 4, 2), 2):Paint(0x8E4668):Soft(180):Turn(-54, 0, 0),
				side * 2.4,
				-62.8,
				27.2
			)
		end
		return { make.Craft.piece(trunk, "Snow", { tile = "fluff", unit = 80 }) }
	end,
	-- An ear like a carpet: it hangs from the origin along -y, its inner side looks to +z.
	["fluff/beast_ear"] = function(make)
		local Shape = make.Shape
		local ear = Shape.ball(Vector3.new(36, 50, 9), 3, 2.5):Paint(GREY):Soft(180):Move(0, -21, 0)
		ear:Add(Shape.ball(Vector3.new(24, 35, 5), 3, 2.4):Paint(0xFFA9BC):Soft(180), 0, -21, 3.4)
		return Wool.done(make, ear, {
			unit = 80,
			tufts = {
				count = 14,
				length = 0.3,
				width = 1,
				comb = { 0, -1, 0 },
				where = function(_, _, z)
					return z < 2
				end,
			},
		})
	end,
	-- Eyes pressed shut.
	["fluff/beast_lids"] = function(make)
		local Shape = make.Shape
		local lids = Shape.new()
		for _, side in { -1, 1 } do
			local z = front(HEAD, EYES.x, EYES.y)
			local lid = Shape.ball(Vector3.new(25, 23, 13), 3):Paint(GREY):Soft(180)
			lid:Add(Shape.tube({
				{ side * 9, 5.6, 3.8 },
				{ side * -1, 0, 7.2 },
				{ side * -7, -1, 6.2 },
				{ side * -1, -2, 7.2 },
				{ side * 9, -6.6, 3.8 },
			}, 1.3, { sides = 6, smooth = 1, cap = "round", colour = 0x4A2F6E, soft = 180 }):Bare())
			lids:Add(lid:Turn(-3, side * 20, 0), side * EYES.x, EYES.y, z + 1.4)
		end
		return { make.Craft.piece(lids, "Snow", { tile = "fluff", unit = 80 }) }
	end,

	-- One of the two who fight: a yeti, 60 high, laughing. Its arm is `yeti_arm`.
	["fluff/yeti"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.lathe({
				{ 0, -30 },
				{ 17, -28 },
				{ 26, -17 },
				{ 25.5, -2 },
				{ 21, 15 },
				{ 12, 27 },
				{ 0, 31 },
			}, { sides = 18, smooth = 1, colour = SNOW, soft = 180 }):Scale(1, 1, 0.86)
			body:Add(Shape.ball(Vector3.new(35, 28, 18), 4, 2.4):Paint(SKIN):Soft(180), 0, 7, 15)
			for _, side in { -1, 1 } do
				body:Add(Shape.ball(Vector3.new(17, 12, 23), 3):Paint(SNOW):Soft(180), side * 12, -28, 8)
			end
			local function free(x: number, y: number, z: number): boolean
				return y > -26 and not (z > 8 and math.abs(x) < 18 and y > -8 and y < 23)
			end
			local pieces = make.Craft.fluff(body, {
				unit = 60,
				seed = 5,
				face = {
					cute = true,
					cell = 0.52,
					y = 11.5,
					size = 10.5,
					apart = 0.8,
					mouth = false,
					skin = SKIN,
					iris = 0x6C5BD0,
					look = { 0, 0.1 },
					cheeks = 0xFF9EC0,
				},
				tufts = {
					count = 70,
					length = 0.24,
					width = 1,
					pale = 0.3,
					comb = { 0, -1, 0 },
					where = free,
				},
				where = free,
			})
			local out = pieces[1].shape
			local last = Shape.new()
			last:Add(
				make.Craft.Faces.lay(
					make.Craft.Faces.mouth(19, { kind = "laugh", tall = 0.62, teeth = 2, tongue = 0xF2707C }),
					out,
					0,
					-0.6,
					0.5
				)
			)
			for _, side in { -1, 1 } do
				last:Add(
					Shape.ball(Vector3.new(11, 9, 3), 2):Paint(SKIN):Soft(180):Turn(8, 0, 0),
					side * 12,
					-28.6,
					18.6
				)
			end
			out:Add(last:Bare())
			-- A tuft on top that never lies down.
			for i = 0, 4 do
				local a = (i - 2) * 0.42
				make.Craft.Details.stand(
					out,
					make.Craft.Details.tuft(0.6, 0xE6DCF6, 0xFFFFFF, 0.1 * (i - 2)),
					{ (i - 2) * 2, 28, 4, math.sin(a), math.cos(a) * 0.9, 0.3 },
					14,
					0,
					0.3,
					-0.95,
					0
				)
			end
			return pieces
		end,
	},
	-- From the shoulder (origin) up, 32 long.
	["fluff/yeti_arm"] = function(make)
		local Shape = make.Shape
		local arm = Shape.tube({ { 0, -2, 0 }, { 2, 10, 0 }, { 0, 23, 0 } }, function(t)
			return 6.4 + 0.8 * t
		end, { sides = 10, smooth = 1, cap = "round", colour = SNOW, soft = 180 })
		local pieces = make.Craft.fluff(arm, {
			unit = 60,
			tufts = { count = 14, length = 0.36, width = 1, comb = { 0, -1, 0 }, pale = 0.3 },
		})
		local hand = Shape.ball(Vector3.new(12, 13, 9), 3):Paint(SKIN):Soft(180)
		for i = -1, 1 do
			hand:Add(Shape.ball(Vector3.new(4.6, 7, 5), 2):Paint(SKIN):Soft(180), i * 4.2, 7 - math.abs(i), 0)
		end
		pieces[1].shape:Add(hand:Bare(), 0, 29, 0)
		return pieces
	end,

	--[[
		The comb: four teeth 48 apart along x, 118 long up from its back at y = -62. The origin is in the middle of the
		middle gap, where the flyer goes through. Hair is still in it.
	]]
	["fluff/comb"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local comb =
				Shape.ball(Vector3.new(178, 30, 17), 4, 5):Paint(Wool.PEACH):Soft(180):Move(0, -67, 0)
			for i = -1.5, 1.5 do
				comb:Add(
					Shape.lathe(
						{ { 5.5, 0 }, { 5.2, 70 }, { 3, 108 }, { 0, 113 } },
						{ sides = 10, smooth = 1, colour = Wool.PEACH, soft = 180 }
					),
					i * 48,
					-57,
					0
				)
			end
			local extra = Shape.new()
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
			make.Craft.Faces.put(comb, {
				y = -64,
				size = 13,
				apart = 0.9,
				sides = 14,
				lid = 0.34,
				angle = 0.5,
				iris = 0x6C5BD0,
				mouth = "smirk",
				cheeks = 0xFF7F92,
				skin = Wool.PEACH,
			})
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
	-- What hangs in it: a star that is asleep, 18 across.
	["fluff/nap_star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 9.4, 5.4),
			4.6,
			{ puff = 2.4, rings = 3, colour = 0xFFD972, soft = 180 }
		)
		make.Craft.Faces.put(star, {
			y = 0.8,
			size = 2.7,
			sides = 12,
			lid = 1,
			mouth = "smile",
			cheeks = 0xFF9E8A,
			skin = 0xFFD972,
		})
		return { make.Craft.piece(star, "Snow", { tile = "fluff", unit = 26 }) }
	end,
}
