--[[
	What lies under the Painted Forest: the backs of its pictures. From below one sees bars of wood, linen, paint that has soaked
	through and runs down. From above, on the dive, the pictures themselves.
]]
local Brush = require(script.Parent.Parent.Brush)

-- One colour a triangle: paint laid on with a knife, not mist.
local function knife(shape)
	local c = shape.c
	for i = 1, #c, 3 do
		c[i + 1], c[i + 2] = c[i], c[i]
	end
	return shape
end

-- A picture lying on its back: linen `w` by `h`, face up at 0. free = radius of a hole torn into its middle.
-- season = nil: its own summer; or { sky = four colours, land = two, tree = colour }.
local function canvas(make, w, h, free, seed, season)
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local cells = 10
	local linen = Shape.sheet(w, h, {
		cells = { cells, 7 },
		thick = 1.2,
		colour = 0xEFE0C2,
		height = function(u, v)
			return -5 * math.sin(u * math.pi) * math.sin(v * math.pi)
		end,
	})
	-- The picture above: sky in stripes, a hill, a river, a sun. Below: what came through.
	local look = season or { sky = { 0x2E5FB5, 0x4F8AD8, 0x8FC1EE, 0xFFE3A0 }, land = { 0x3E8F55, 0xC8D85A } }
	local sky = look.sky
	linen:Paint(function(x, _, z, _, ny, _, colour)
		local u, v = x / w + 0.5, z / h + 0.5
		local wave = math.noise(u * 7 + seed, v * 7, 0.3)
		if ny > 0 then
			local hill = 0.55 + 0.12 * math.sin(u * 5 + seed) + 0.05 * wave
			local far = math.sqrt((u - 0.7) ^ 2 + ((v - 0.24) * h / w) ^ 2)
			if v > hill then
				local river = math.abs(u - 0.45 - 0.16 * math.sin(v * 9)) < 0.03 + 0.12 * (v - hill)
				return if river
					then 0x6FB8EE
					else mix(
						look.land[1],
						look.land[2],
						math.clamp(0.5 + wave * 1.6 + math.sin(u * 30 + v * 22) * 0.3, 0, 1)
					)
			elseif far < 0.1 then
				return 0xFFD24A
			end
			return sky[math.clamp(
				math.floor(v / hill * 3.4 + wave * 1.4 + math.sin(far * 34) * 0.4) + 1,
				1,
				4
			)]
		end
		-- Stains.
		local stain = math.noise(u * 4 + seed * 2, v * 4, 8.1)
		if stain > 0.16 then
			return mix(
				colour,
				({ 0xE4572E, 0x3E86D8, 0xF6B93A, 0x5FB873 })[math.floor((u + v) * 4 + seed) % 4 + 1],
				0.8
			)
		elseif stain > 0.08 then
			return mix(colour, 0xC98A6A, 0.35)
		end
		return mix(colour, 0xD9BE92, 0.5 + 0.5 * math.sin(x * 1.2) * math.sin(z * 1.2))
	end)
	knife(linen)
	local out = Shape.new()
	if free > 0 then
		-- Only the triangles outside of the hole stay.
		local x, y, z, f = linen.x, linen.y, linen.z, linen.f
		local map = {}
		for n = 1, #x do
			map[n] = out:Vertex(x[n], y[n], z[n])
		end
		local part = out:Part("box")
		for i = 1, #f, 3 do
			local mx, mz =
				(x[f[i]] + x[f[i + 1]] + x[f[i + 2]]) / 3, (z[f[i]] + z[f[i + 1]] + z[f[i + 2]]) / 3
			if mx * mx + mz * mz > free * free then
				local t = (i - 1) / 3 + 1
				out:Triangle(map[f[i]], map[f[i + 1]], map[f[i + 2]], linen.c[i], linen.k[t], part)
				local n = #out.c
				out.c[n - 1], out.c[n] = linen.c[i + 1], linen.c[i + 2]
			end
		end
	else
		out:Add(linen)
	end
	return out
end

-- The gold frame around it, and the stretcher behind.
local function frame(make, w, h, out)
	local Shape = make.Shape
	local function bar(long, x, z, turn)
		local one = Shape.lathe({ { 0, -long / 2 }, { 5, -long / 2 }, { 5, long / 2 }, { 0, long / 2 } }, {
			sides = 4,
			colour = 0xF2BE4A,
			soft = 20,
		}):Turn(0, 45, 0)
		out:Add(one:Turn(90, turn, 0), x, 0, z)
	end
	bar(h + 8, w / 2 + 1, 0, 0)
	bar(h + 8, -w / 2 - 1, 0, 0)
	bar(w + 8, 0, h / 2 + 1, 90)
	bar(w + 8, 0, -h / 2 - 1, 90)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			out:Add(
				Shape.slab(Shape.Outline.star(6, 10, 7, 0), 7, { colour = 0xFFD76A }):Turn(90, 0, 0),
				sx * (w / 2 + 1),
				0,
				sz * (h / 2 + 1)
			)
		end
	end
end
local function wedge(Shape, x, z, long, turn, out)
	out:Add(Shape.box(Vector3.new(long, 3, 5), { colour = 0xC08A55 }):Turn(0, turn, 0), x, -7.4, z)
end

local W, H = 112, 84
-- The picture in the way: it stands, and shows what is behind it.
local SPRING = { sky = { 0x5FB8E8, 0x9FD8F2, 0xFFE3EC, 0xFFF3C8 }, land = { 0x5FB85A, 0xD8EE8A } }
local function picture(make, free)
	local Shape = make.Shape
	local out = canvas(make, W, H, free, 5, SPRING)
	frame(make, W, H, out)
	for i, at in { { -44, 4, 9 }, { -30, 12, 7 }, { 38, 8, 9 }, { 47, 20, 6 }, { 30, 28, 6 } } do
		-- Cherry trees, thick as butter.
		out:Add(Shape.box(Vector3.new(1.6, 1.4, 12), { colour = 0x7A4A5A }), at[1], -1.2, at[2] + 8)
		out:Add(
			Shape.ball(Vector3.new(at[3] * 2, 4, at[3] * 1.7), 2)
				:Paint(if i % 2 == 0 then 0xFF9CC0 else 0xFFC4D8),
			at[1],
			-1,
			at[2]
		)
	end
	return out
end
local function flaps(Shape, out, tones)
	for i = 0, 6 do
		local a = i / 7 * 2 * math.pi
		out:Add(
			Shape.slab({ { -9, 0 }, { 9, 0 }, { 3 - i % 3 * 3, 19 + 5 * (i % 2) } }, 0.8, {
				colour = tones[i % 2 + 1],
			})
				:Turn(150 + 12 * (i % 3), 0, 0)
				:Turn(0, 90 - math.deg(a), 0),
			math.cos(a) * 25,
			-4,
			math.sin(a) * 25
		)
	end
end

return {
	-- 122 by 94, face up; its back looks at whoever comes from below.
	["painted/canvas"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = canvas(make, W, H, 0, 2)
			frame(make, W, H, out)
			wedge(Shape, 0, 0, W, 0, out)
			wedge(Shape, 0, 0, H, 90, out)
			for _, sx in { -1, 1 } do
				for _, sz in { -1, 1 } do
					wedge(Shape, sx * (W / 2 - 10), sz * (H / 2 - 10), 30, sx * sz * 45, out)
				end
			end
			-- Somebody painted a face where nobody should see it.
			local face = Shape.new()
			for _, side in { -1, 1 } do
				face:Add(Brush.eye(Shape, 11, side, { mood = "wide", look = { 0, 0 } }), side * 13 + 2, 6, 0)
				face:Add(Brush.disc(Shape, 9, 6, 0xF28C8C, 8), side * 24 + 2, -5, 0)
			end
			face:Add(Brush.mouth(Shape, 15, 11), 2, -4, 0)
			out:Shade({ top = 0.05, bottom = 0, hollow = 0.35, contact = 0.3, fall = 0, under = 0.2 })
			Brush.lit(out)
			out:Add(face:Turn(0, 0, 90):Scale(0.9):Turn(90, 0, 0), 27, -7.2, 20)
			for i = 0, 3 do
				out:Add(
					make.Craft.Details.drip(
						12 + 7 * (i % 3),
						1.5,
						({ 0xE4572E, 0x3E86D8, 0xF6B93A, 0x5FB873, 0xF7A8C4 })[i + 1],
						i
					),
					-44 + i * 21,
					-6,
					(if i == 3 then -1 else i % 2 * 2 - 1) * 22
				)
			end
			return { make.Craft.piece(out, "SmoothPlastic") }
		end,
	},
	-- The same one after somebody flew through it.
	["painted/canvas_torn"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = canvas(make, W, H, 25, 2)
			frame(make, W, H, out)
			flaps(Shape, out, { 0xEFE0C2, 0x8FC1EE })
			out:Shade({ top = 0.05, bottom = 0, hollow = 0.3, contact = 0.2, fall = 0, under = 0.2 })
			Brush.lit(out)
			return { make.Craft.piece(out, "SmoothPlastic") }
		end,
	},
	-- The picture of a spring that hangs in the way, face up as made; and what is left of it.
	["painted/picture"] = {
		landmark = true,
		make = function(make)
			local out = picture(make, 0)
			out:Shade({ top = 0.05, bottom = 0, hollow = 0.3, contact = 0.25, fall = 0, under = 0.2 })
			Brush.lit(out)
			return { make.Craft.piece(out, "SmoothPlastic") }
		end,
	},
	["painted/picture_torn"] = {
		landmark = true,
		make = function(make)
			local out = picture(make, 26)
			flaps(make.Shape, out, { 0xFFE3EC, 0x9FD8F2 })
			out:Shade({ top = 0.05, bottom = 0, hollow = 0.3, contact = 0.25, fall = 0, under = 0.2 })
			Brush.lit(out)
			return { make.Craft.piece(out, "SmoothPlastic") }
		end,
	},
	-- Paint that somebody spilt up there: it hangs through the floor in fat drops, and the drops are awake. 100 across.
	["painted/puddle"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			local body = Shape.ball(Vector3.new(96, 17, 80), 6):Lumps(9, 30, 3):Paint(0xF6B93A)
			body:Paint(0xE4572E, function(x, _, z)
				return math.sin(math.atan2(z, x) * 2 + math.sqrt(x * x + z * z) * 0.08) > 0.3
			end)
			body:Paint(0x3E86D8, function(x, _, z)
				return math.sin(math.atan2(z, x) * 2 + math.sqrt(x * x + z * z) * 0.08) < -0.55
			end)
			knife(body)
			local face = Shape.new()
			local drops = {
				{ 4, 10, 15, 46, 0xE4572E, "laugh" },
				{ -26, -8, 11, 30, 0x3E86D8, "o" },
				{ 28, -12, 12, 36, 0xF6B93A, "smile" },
				{ -10, -26, 9, 22, 0xF7A8C4, "smile" },
				{ 24, 20, 8, 20, 0x5FB873, "o" },
			}
			for i, d in drops do
				local r, long = d[3], d[4]
				local one = Shape.lathe({
					{ r * 1.2, 4 },
					{ r * 0.42, -long * 0.25 },
					{ r * 0.36, -long * 0.5 },
					{ r * 0.8, -long * 0.76 },
					{ r * 0.86, -long * 0.94 },
					{ r * 0.45, -long * 1.12 },
					{ 0, -long * 1.16 },
				}, { sides = 9, smooth = 1, colour = d[5], open = true, soft = 180 }):Outward()
				local print = Brush.face(Shape, one, {
					y = -long * 0.9,
					apart = r * 0.34,
					size = r * 0.44,
					mood = "wide",
					mouth = d[6],
					look = { 0, -0.7 },
					low = r * 0.44,
					lash = false,
				})
				local yaw = i * 72 - 40
				body:Add(one:Turn(0, yaw, 0), d[1], 0, d[2])
				face:Add(print:Turn(0, yaw, 0), d[1], 0, d[2])
			end
			Brush.lit(body)
			body:Soft(180)
			body:Paint(function(_, _, _, nx, ny, nz, colour)
				local up = ny * 0.7 + 0.5 * nx + 0.4 * nz
				if up > 0.45 then
					return mix(colour, 0xFFFFFF, 0.5 * math.clamp((up - 0.45) / 0.4, 0, 1))
				end
				return mix(colour, 0x5A2A6B, 0.3 * math.clamp(-up - 0.1, 0, 1))
			end)
			return {
				make.Craft.piece(body, "SmoothPlastic", { reflectance = 0.14 }),
				make.Craft.piece(face, "SmoothPlastic"),
			}
		end,
	},
}
