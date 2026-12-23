-- What a flight through Blossom Shrine meets: star, ring (a round red gate), glow ring of the dive, what gets in the way,
-- nest and weather cell. All of them face +z and wear a pale rim outside their ink line.
local Feast = require(script.Parent.Parent.Feast)

local V = Vector3.new
local cos, sin, pi = math.cos, math.sin, math.pi

local function sticker(pieces: any, plain: any, line: number, rim: number, colour: any?): any
	pieces[1].shape:Hull(line + rim, colour or 0xFFFFFF, { of = plain, uneven = 0, below = 0 })
	return pieces
end

local function ring(count: number, bend: (number) -> (number, number?)): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * pi
		local r, z = bend(a)
		points[i] = { cos(a) * r, sin(a) * r, z or 0 }
	end
	return points
end

return {
	-- 3.4 studs across: a star folded of gold paper, one side of each ray in the light.
	["shrine/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.new()
		local colour = Shape.Colour.of
		local front, back = star:Vertex(0, 0, 0.75), star:Vertex(0, 0, -0.75)
		local rim = {}
		for i = 0, 9 do
			local a = math.rad(90 + i * 36)
			local r = if i % 2 == 0 then 1.78 else 0.86
			rim[i + 1] = star:Vertex(cos(a) * r, sin(a) * r, 0)
		end
		for i = 1, 10 do
			local a, b = rim[i], rim[i % 10 + 1]
			local bright = i % 2 == 0
			star:Triangle(front, a, b, colour(if bright then 0xFFE873 else 0xFFB62E), 1, star:Part("ball"))
			star:Triangle(back, b, a, colour(0xFFB62E), 1, 0)
		end
		local face = Shape.new()
		face:Add(
			Feast.blossom(Shape, 1.25, { puff = 0.02, colour = 0xFF7FB0, deep = 0xFFFFFF }):Minor(),
			0,
			0,
			0.72
		)
		face:Hull(0.12, Feast.INK, { of = star, uneven = 0.2, below = 0.2 })
		face:Hull(0.24, 0xFFFFFF, { of = star, uneven = 0, below = 0 })
		return { make.Craft.piece(star, "Neon", { light = true }), make.Craft.piece(face, "SmoothPlastic") }
	end,

	-- A gate one flies through: a round one of red lacquer, 8 studs across, with the ears of a fox and a bell at its foot.
	["shrine/ring"] = function(make)
		local Shape = make.Shape
		local wood = Shape.tube(
			ring(26, function(a)
				return 4 + 0.05 * sin(a * 3)
			end),
			0.52,
			{ closed = true, sides = 5, smooth = 1, colour = Feast.LACQUER }
		)
		wood:Split(function(x, y)
			local a = math.atan2(y, x)
			return math.max(math.cos(a * 4) - 0.94, -1)
		end, Feast.GOLD)
		-- The two beams of a gate lie across its head.
		local top, low = {}, {}
		for i = 0, 8 do
			local u = i / 4 - 1
			local a = math.abs(u)
			local ear = if a > 0.75 then 1.5 * ((a - 0.75) / 0.25) ^ 1.5 else 0
			table.insert(low, { u * 5.1, 1.0 * a ^ 2.2 - 0.4 })
			table.insert(top, 1, { u * 5.5, 1.0 * a ^ 2.2 + 0.42 + ear })
		end
		for _, p in top do
			table.insert(low, p)
		end
		local crown = Shape.slab(low, 1.35, { colour = Feast.INDIGO })
		crown:Split(function(x)
			return math.abs(x) - 4.75
		end, Feast.GOLD)
		wood:Add(crown, 0, 4.75, 0)
		wood:Add(Shape.box(V(6.6, 0.66, 0.75), { colour = Feast.LACQUER }), 0, 3.35, 0)
		wood:Add(Shape.box(V(1.3, 1.25, 0.6), { colour = Feast.GOLD }), 0, 4.05, 0.4)
		local plain = wood:Clone()
		local pieces = make.Craft.toon(
			wood,
			{ unit = 7, line = 0.14, strokes = 0, shine = false, shade = 0.3, ink = Feast.INK }
		)
		sticker(pieces, plain, 0.14, 0.13, 0xFFF1DC)
		pieces[1].shape:Add(Feast.paw(Shape, 0.95, 0xFFFFFF), 0, 4.05, 0.86)
		-- Two small lanterns, and light along the inner edge: a ring that says: here.
		local light = Shape.tube(
			ring(24, function()
				return 3.42
			end),
			0.17,
			{ closed = true, sides = 4, smooth = 1, colour = 0xFFD257 }
		):Minor()
		for side = -1, 1, 2 do
			local lamp, cap = Feast.lantern(Shape, 1.5, { ribs = 1, sides = 6, tassel = false })
			light:Add(lamp, side * 4.75, 3.3, 0)
			pieces[1].shape:Add(cap:Minor(), side * 4.75, 3.3, 0)
		end
		return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
	end,
}
