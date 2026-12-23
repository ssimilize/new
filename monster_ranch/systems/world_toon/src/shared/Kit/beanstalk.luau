-- The tower of Toon Meadows: a beanstalk of three vines, a face in every knot, and Grandpa Bean at its foot.
local Ink = require(script.Parent.Parent.Ink)

local GREEN, DEEP, LIME = 0x7FE65C, 0x3FBF62, 0xCBF76A

-- A leaf with a rib, 1 long, lying along +z, a little hollow.
local function leaf(Shape, long: number, wide: number, colour, rib): any
	local out = Shape.slab(Shape.Outline.leaf(long, wide, 4), long * 0.05, { colour = colour })
	out:Split(function(x)
		return math.abs(x) - long * 0.022
	end, nil, rib)
	return out:Turn(-90, 0, 0)
end

-- What all knots share: the bulge with its collar of leaves.
local function knot(make): any
	local Shape = make.Shape
	local body = Shape.ball(Vector3.new(62, 48, 60), 4, 2.3):Paint(GREEN)
	-- A lighter face, its edge in waves like on a mask.
	body:Split(function(x, y, z)
		return if z < 0 then -9 else 21 + 2 * math.sin(x * 0.4) - math.sqrt(x * x * 0.62 + (y + 2) ^ 2 * 1.3)
	end, LIME)
	for i = 0, 5 do
		local a = i / 6 * 360 + 30
		body:Add(
			leaf(Shape, 34, 17, if i % 2 == 0 then DEEP else GREEN, LIME):Move(0, 0, 14):Turn(-38, a, 0),
			math.sin(math.rad(a)) * 15,
			17,
			math.cos(math.rad(a)) * 15
		)
	end
	return body
end

return {
	-- 100 studs of the stalk. The vines turn by a third on the way up, so the pieces stand on each other without a seam.
	["toon/stalk"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local stalk = Shape.new()
			for v = 0, 2 do
				local points = {}
				for i = 0, 8 do
					local t = i / 8
					local a = (v + t) / 3 * 2 * math.pi
					points[i + 1] = { math.cos(a) * 11.5, t * 100, math.sin(a) * 11.5 }
				end
				stalk:Add(Shape.tube(points, function(t)
					return 10.5 + 1.1 * math.sin(t * 4 * math.pi + v)
				end, { sides = 8, smooth = 1, cap = "flat", colour = ({ GREEN, DEEP, LIME })[v + 1] }))
			end
			-- Curls that hold on to nothing.
			for i = 0, 2 do
				local a = i / 3 * 2 * math.pi + 0.7
				local curl = {}
				for k = 0, 8 do
					local t = k / 8
					local r = 7 * (1 - t * 0.8)
					curl[k + 1] = { 8 + math.sin(t * 9) * r, t * 5, (1 - math.cos(t * 9)) * r }
				end
				stalk:Add(
					Shape.tube(curl, function(t)
						return 1.5 * (1 - 0.6 * t)
					end, { sides = 5, smooth = 1, colour = LIME }):Turn(0, -math.deg(a), 0),
					math.cos(a) * 15,
					18 + i * 29,
					math.sin(a) * 15
				)
			end
			return make.Craft.toon(
				stalk,
				{ unit = 34, line = 0.8, strokes = 0, seed = 6, shine = false, shade = 0.28 }
			)
		end,
	},

	-- A knot asleep: 60 across, its middle in the stalk.
	["toon/knot_nap"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = knot(make)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				Ink.on(
					body,
					Ink.line(Shape, { { -5.5, 1.5 }, { -2.5, -1.7 }, { 2.5, -1.7 }, { 5.5, 1.5 } }, 1),
					side * 11,
					1,
					face,
					0.9
				)
				Ink.on(body, Ink.disc(Shape, 7, 4.6, Ink.CHEEK, 10):Minor(), side * 19, -7, face, 0.7)
			end
			Ink.on(body, Ink.disc(Shape, 5, 6, 0x8E1F3C, 10):Minor(), 0, -10, face, 0.8)
			face:Add(Shape.ball(Vector3.new(9, 8, 8), 2):Paint(DEEP), 0, -1.5, 30)
			local pieces =
				make.Craft.toon(body, { unit = 34, line = 0.8, strokes = 0, shine = false, shade = 0.28 })
			pieces[1].shape:Add(face)
			return pieces
		end,
	},
	-- The same one when somebody flies by.
	["toon/knot"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = knot(make)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				Ink.on(body, Ink.eye(Shape, 12, {}), side * 10, 3, face, 0.8)
				Ink.on(body, Ink.disc(Shape, 7, 4.6, Ink.CHEEK, 10):Minor(), side * 20, -8, face, 0.7)
				face:Add(
					Ink.line(Shape, { { -5, -1 }, { 0, 1.6 }, { 5, 0 } }, 1.2):Turn(-10, side * 14, -side * 8),
					side * 11,
					14.5,
					27.5
				)
			end
			local z = body:Front(0, -9)
			face:Add(Ink.mouth(Shape, 15, 9), 0, -8, z + 0.9)
			face:Add(Shape.ball(Vector3.new(9, 8, 8), 2):Paint(DEEP), 0, -2.5, 30)
			local pieces =
				make.Craft.toon(body, { unit = 34, line = 0.8, strokes = 0, shine = false, shade = 0.28 })
			pieces[1].shape:Add(face)
			return pieces
		end,
	},

	-- A leaf as big as a tennis court, its stem at the origin, along +z.
	["toon/leaf"] = function(make)
		local Shape = make.Shape
		local big = leaf(Shape, 46, 25, GREEN, LIME)
		big:Move(0, 0, 25)
		big:Add(Shape.tube({ { 0, 0, -4 }, { 0, 0.6, 4 }, { 0, 0.4, 20 } }, 1, { sides = 5, colour = LIME }))
		big:Warp(function(x, y, z)
			return x, y + math.sin(z / 46 * 2.6) * 9 - 3 + math.abs(x) * 0.22, z
		end)
		return make.Craft.toon(big, { unit = 26, line = 0.6, strokes = 0, shine = false, shade = 0.28 })
	end,

	-- The roots at its foot. 118 across, 34 tall.
	["toon/roots"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local roots = Shape.lathe(
				{ { 0, 30 }, { 24, 30 }, { 27, 14 }, { 36, 2 }, { 38, -2 }, { 0, -2 } },
				{
					sides = 11,
					colour = DEEP,
				}
			)
			for i = 0, 6 do
				local a = i / 7 * 2 * math.pi + 0.35
				local c, s, long = math.cos(a), math.sin(a), 48 + 9 * (i % 2)
				roots:Add(Shape.tube({
					{ c * 16, 27, s * 16 },
					{ c * 29, 17, s * 29 },
					{ c * 38 - s * 5, 4, s * 38 + c * 5 },
					{ c * long + s * 3, -0.5, s * long - c * 3 },
				}, function(t)
					return 9 - 6 * t
				end, { sides = 6, smooth = 1, colour = if i % 2 == 0 then GREEN else DEEP }))
			end
			return make.Craft.toon(roots, { unit = 34, line = 0.7, strokes = 0, shine = false, shade = 0.28 })
		end,
	},

	-- Grandpa Bean, 58 tall: the oldest knot of all, with a moustache of leaves. Front +z, his chin at 0.
	["toon/grandpa"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local head = Shape.ball(Vector3.new(62, 56, 56), 4, 2.4):Paint(GREEN):Move(0, 27, 0)
			head:Split(function(x, y, z)
				return if z < 0
					then -9
					else 22 + 2 * math.sin(x * 0.4) - math.sqrt(x * x * 0.6 + (y - 24) ^ 2 * 1.3)
			end, LIME)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				local eye = Ink.eye(Shape, 12, { lid = 0.34, skin = GREEN, look = { -side * 0.2, 0 } })
				Ink.on(head, eye, side * 11, 32, face, 0.9)
				Ink.on(head, Ink.disc(Shape, 8.5, 5.5, Ink.CHEEK, 10):Minor(), side * 21, 20, face, 0.8)
				-- A leaf for a brow and three for half a moustache.
				face:Add(
					leaf(Shape, 19, 8, 0xF4FBE8, 0xCFE8B8):Turn(90, 0, side * 97):Turn(8, side * 30, 0),
					side * 14,
					41,
					23.5
				)
				for k = 0, 2 do
					face:Add(
						leaf(Shape, 33 - 5 * k, 11, 0xFFFFFF, 0xCFE8B8)
							:Move(0, 0, 13 - 2 * k)
							:Turn(90, 0, side * (100 - 24 * k))
							:Turn(0, side * 13, 0),
						side * 2,
						17 - k * 1.6,
						34.5 - k * 0.8
					)
				end
			end
			face:Add(Shape.ball(Vector3.new(14, 12, 12), 2):Paint(0xFF8A5B), 0, 22, 33)
			-- A sprout for hair.
			for i = -1, 1 do
				face:Add(
					leaf(Shape, 26, 12, if i == 0 then LIME else DEEP, GREEN)
						:Move(0, 0, 11)
						:Turn(-66, 0, 0)
						:Turn(0, 0, i * 42),
					i * 2,
					52,
					0
				)
			end
			head:Add(face)
			return make.Craft.toon(head, { unit = 34, line = 0.8, strokes = 0, shine = false, shade = 0.28 })
		end,
	},
}
