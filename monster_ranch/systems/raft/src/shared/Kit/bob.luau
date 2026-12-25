-- Uncle Bob: a giant who has turned over on his back and does not intend to turn back. All parts lie in his own frame (shared/Body): his head
-- is at -z, the water stands at 0, 1 = 1 stud; only the hat, the flag, the leaf and the eyes have an origin of their own.
local Shared = script.Parent.Parent
local Systems = game:GetService("ReplicatedStorage").Systems
local Body = require(Shared.Body)
local Form = require(Systems.Hills.Form)
local Skin = require(Systems.Hills.Skin)
local Goo = require(Systems.WorldJelly.Goo)

type Any = any

local FUR, DEEP, CREAM, ROSE = 0xFF8B57, 0xE8623F, 0xFFEBD2, 0xFF7E9E
local PAD, BERRY, STRAW, STRAWDARK, INK = 0xFFB9A8, 0xD4315F, 0xFFD55C, 0xE9A93A, 0x5A1F35
local LEAF, LEAFDARK, VEIN = 0x6FD65B, 0x3FB259, 0xD8F7A0

local TILT = -49 -- degrees: his face looks up and along his belly
local HEAD = Body.HEAD

-- In the frame of the head: front +z, up y.
local function skull(Shape: Any): Any
	return Shape.puff({
		{ 0, 1, -1, 17.6 },
		{ -8.5, -6, 5, 11 },
		{ 8.5, -6, 5, 11 },
		{ 0, -6.5, 9.5, 8.5 },
	}, { detail = 6, blend = 0.5, colour = FUR })
end

local function onHead(_Shape: Any, thing: Any): Any
	return thing:Turn(TILT, 0, 0):Move(HEAD.x, HEAD.y, HEAD.z)
end

-- The triangles for which keep(x, y, z of the middle) says yes, and the others.
local function part(shape: Any, keep: (number, number, number) -> boolean): (Any, Any)
	local out = {}
	for n, wanted in { true, false } do
		local one = shape:Clone()
		local f, c, k, g, o = {}, {}, {}, {}, {}
		for t = 1, #shape.o do
			local a, b, d = shape.f[t * 3 - 2], shape.f[t * 3 - 1], shape.f[t * 3]
			local x = (shape.x[a] + shape.x[b] + shape.x[d]) / 3
			local y = (shape.y[a] + shape.y[b] + shape.y[d]) / 3
			local z = (shape.z[a] + shape.z[b] + shape.z[d]) / 3
			if keep(x, y, z) == wanted then
				for i = t * 3 - 2, t * 3 do
					table.insert(f, shape.f[i])
					table.insert(c, shape.c[i])
				end
				table.insert(k, shape.k[t])
				table.insert(g, shape.g[t])
				table.insert(o, shape.o[t])
			end
		end
		one.f, one.c, one.k, one.g, one.o = f, c, k, g, o
		out[n] = one:Touch()
	end
	return out[1], out[2]
end

local function snout(marks: Any, laughs: boolean?): (Any) -> Any
	return function(make: Any)
		local Shape = make.Shape
		local face = skull(Shape)
		marks.nose = { y = -2.2, wide = 7.2, tall = 4.8, colour = BERRY }
		local out = Skin.marks(Shape, face, marks)
		-- a light on his nose
		local z = face:Front(-1.4, -1.2) or 0
		out:Add(Shape.ball(Vector3.new(2, 1.1, 0.8), 2):Paint(0xFFD3DE), -1.5, -0.9, z + 2)
		if laughs then
			Goo.on(face, Goo.mouth(Shape, 12.5, 7.5):Turn(-14, 0, 0), 0, -5.6, out, 1.3)
		end
		return { make.Craft.piece(onHead(Shape, out), "SmoothPlastic") }
	end
end

local FORM = { domes = Body.DOMES, middle = { 0, 2 } }

local function patch(x: number, z: number): number
	local u, v = x / 23.5, (z + 1) / 37
	return 1 - math.sqrt(u * u + v * v) + 0.05 * Skin.soft(x, z, 9, 3)
end

return {
	["jelly/raft_body"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local body = Form.mesh(Shape, FORM, {
				x = 0,
				z = 2,
				rings = 14,
				sides = 52,
				colour = function(x, y, z)
					local low = math.clamp((5 - y) / 9, 0, 1)
					return Shape.Colour.mix(FUR, DEEP, low * 0.75 + 0.08 * Skin.soft(x, z, 14, 8))
				end,
			})
			body:Split(function(x, y, z)
				return if y < 4 then -9 else patch(x, z) * 20
			end, CREAM)
			-- the seam of his belly is a little darker, so that one reads the patch from afar
			local solid = Shape.new()
			-- freckles on his flanks
			for i = 0, 25 do
				local side = if i % 2 == 0 then 1 else -1
				local z = -24 + (i * 23) % 56
				local x = side * (25 + (i * 7) % 4)
				local y = Form.top(FORM, x, z)
				if y > 3.5 and patch(x, z) < -0.06 then
					solid:Add(
						Shape.ball(Vector3.new(3.4, 1.1, 2.6) * (0.7 + i % 3 * 0.25), 2):Paint(DEEP):Soft(180),
						x,
						y - 0.1,
						z
					)
				end
			end
			-- his navel: a soft ring one can sit in
			local ring = {}
			for i = 0, 13 do
				local a = i / 14 * 2 * math.pi
				local x, z = math.cos(a) * 3.1, 10 + math.sin(a) * 2.5
				ring[i + 1] = { x, Form.top(FORM, x, z) + 0.05, z }
			end
			solid:Add(
				Shape.tube(ring, 0.8, { closed = true, sides = 7, smooth = 1, colour = 0xF7C9A6, soft = 180 })
			)
			solid:Add(
				Shape.ball(Vector3.new(4.6, 0.5, 3.6), 2):Paint(0xE79C80),
				0,
				Form.top(FORM, 0, 10) + 0.05,
				10
			)
			-- the soles stand up out of the water: a pad and four toes each
			for _, side in { -1, 1 } do
				local foot = Shape.ball(Vector3.new(17.6, 23, 13), 4, 2.3):Paint(FUR):Soft(180)
				foot:Add(Shape.ball(Vector3.new(10.4, 8.4, 3), 3):Paint(PAD):Soft(180), 0, -1.4, 5.7)
				for toe = -1.5, 1.5 do
					local x, y = toe * 3.7, 7 - math.abs(toe) * 1.5
					foot:Add(
						Shape.ball(Vector3.new(4.2, 4.6, 3), 3):Paint(ROSE):Soft(180),
						x,
						y,
						4.9 - math.abs(toe) * 0.7
					)
				end
				solid:Add(foot:Turn(-7, side * 9, side * -5), side * 17.5, 7.6, 53)
			end
			-- At night his belly shines: it is a piece of its own. No wobble after the cut, or a crack shows.
			body:Lumps(0.6, 30, 1)
			local belly, rest = part(body, function(x, y, z)
				return y > 3.9 and patch(x, z) > 0
			end)
			local pieces = Goo.glaze(make, rest, solid, { unit = 60, glow = 0xFFC46B, gloss = 4, wobble = 0 })
			table.insert(
				pieces,
				make.Craft.piece(belly, "SmoothPlastic", { reflectance = 0.03, dusk = 0.75 })
			)
			return pieces
		end,
	},
	-- Folded on his chest. In a thing of their own, so that they can rise and fall with it, and hold on when he laughs.
	["jelly/raft_arms"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local out = Shape.new()
			for n, side in { -1, 1 } do
				local points = {}
				for _, p in Body.ARM do
					table.insert(points, { side * p[1], p[2], p[3] })
				end
				out:Add(Shape.tube(points, function(t)
					return 6.4 - 1.6 * t
				end, { sides = 12, smooth = 4, colour = FUR, soft = 180 }))
				local paw = Body.PAWS[n]
				out:Add(
					Shape.ball(Vector3.new(14.6, 9.6, 13), 4)
						:Paint(FUR)
						:Soft(180)
						:Turn(0, side * 24, side * 8),
					paw[1],
					Body.PAW.y,
					paw[2]
				)
				-- three soft furrows between the fingers
				for finger = -1, 1 do
					local a = math.rad(side * -24)
					local fx, fz = finger * 3, 5
					local x = paw[1] + (fx * math.cos(a) + fz * math.sin(a)) - side * 1.2
					local z = paw[2] + (fz * math.cos(a) - fx * math.sin(a))
					out:Add(Shape.tube({
						{ x, Body.PAW.y + 2.6, z - 2.2 },
						{ x, Body.PAW.y + 1.4, z + 0.8 },
						{ x, Body.PAW.y - 1, z + 1.7 },
					}, 0.5, { sides = 5, smooth = 2, colour = DEEP, soft = 180 }))
				end
			end
			return Goo.glaze(make, out, nil, { unit = 40, glow = 0xFFC46B, gloss = 3 })
		end,
	},
	["jelly/raft_head"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local head = skull(Shape)
			local plain = head:Clone()
			head:Split(function(x, y, z)
				return if z < 2 then -9 else 1 - ((x / 13.5) ^ 2 + ((y + 9.5) / 9) ^ 2)
			end, CREAM)
			local marks = Shape.new()
			for _, side in { -1, 1 } do
				Goo.on(plain, Goo.disc(Shape, 7, 4.4, ROSE, 18), side * 14.2, -4.6, marks, 0.35)
				for i = -1, 1 do -- whiskers
					local z = plain:Front(side * 11, -7 + i * 2)
					if z then
						marks:Add(Shape.tube({
							{ side * 11, -7 + i * 2, z },
							{ side * 17, -6.4 + i * 3.2, z + 1.5 },
							{ side * 23, -7.4 + i * 4.4, z + 1 },
						}, function(t)
							return 0.34 * (1 - 0.6 * t)
						end, { sides = 5, smooth = 2, colour = INK }))
					end
				end
				-- ears, round, the inside berry
				local ear = Shape.ball(Vector3.new(11, 11, 6), 4):Paint(FUR):Soft(180)
				ear:Add(Shape.ball(Vector3.new(6.6, 6.8, 3), 3):Paint(ROSE):Soft(180), 0, -0.2, 2.2)
				head:Add(ear:Turn(0, side * 30, side * -38), side * 16.5, 9.5, -1)
			end
			-- his lower lip, when he snores
			onHead(Shape, head)
			onHead(Shape, marks)
			return Goo.glaze(make, head, marks, { unit = 44, glow = 0xFFC46B, gloss = 4 })
		end,
	},
	-- Three ways to lie there: as always, somebody has lain down on him, he laughs.
	["jelly/raft_mouth"] = snout({ mouth = { y = -7.6, wide = 13, drop = 2.6, thick = 0.62 } }),
	["jelly/raft_mouth_smile"] = snout({
		mouth = { y = -6.4, wide = 18, drop = 4.6, thick = 0.7, smile = true },
	}),
	["jelly/raft_mouth_laugh"] = snout({}, true),
	["jelly/raft_eyes_shut"] = function(make: Any)
		return Skin.eyes(
			make,
			skull(make.Shape),
			{ y = 5.5, size = 8.4, apart = 0.98, lid = 1, iris = 0x35B7A5, skin = FUR }
		)
	end,
	["jelly/raft_eyes"] = function(make: Any)
		return Skin.eyes(
			make,
			skull(make.Shape),
			{ y = 5.5, size = 8.4, apart = 0.98, lid = 0.05, iris = 0x35B7A5, skin = FUR, look = { 0, -0.5 } }
		)
	end,
	-- The brim lies in y = 0, the middle at the origin.
	["jelly/raft_hat"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local R = Body.HAT.r
			local hat = Shape.lathe({
				{ 0, 8.2 },
				{ 3.4, 8 },
				{ 6.8, 6.6 },
				{ 8.3, 3.6 },
				{ 8.8, 0.9 },
				{ 10.4, 0.2 },
				{ R - 2.4, 0.3 },
				{ R - 0.5, 1.2 },
				{ R, 1.7 },
				{ R - 0.2, 0.8 },
				{ R - 2.6, -0.6 },
				{ 9, -0.7 },
				{ 0, -0.6 },
			}, { sides = 34, smooth = 1, colour = STRAW, soft = 60 })
			hat:Split(function(x, y, z) -- woven round and round
				local far = math.sqrt(x * x + z * z)
				local ring = if far > 9 then far else 9 + y * 1.2
				return 0.42 - math.abs((ring / 2.1) % 1 - 0.5) * 2
			end, STRAWDARK)
			local solid = Shape.lathe(
				{ { 8.75, 3.6 }, { 9.25, 3.3 }, { 9.45, 2.2 }, { 9.3, 1 }, { 8.9, 0.8 } },
				{ sides = 34, smooth = 1, colour = BERRY, soft = 180, open = true }
			)
			-- the two ends of the ribbon, and a daisy somebody has put there
			for _, side in { -1, 1 } do
				solid:Add(
					Shape.slab(
						{ { -0.9, 0 }, { 0.9, 0 }, { 1.5, -6 }, { 0, -5 }, { -1.5, -6 } },
						0.35,
						{ colour = BERRY }
					)
						:Turn(-82, 0, 0)
						:Turn(0, side * 17, 0),
					side * 1.4,
					1,
					9.6
				)
			end
			for i = 0, 7 do
				local a = i / 8 * 2 * math.pi
				solid:Add(
					Shape.ball(Vector3.new(1.7, 3, 0.7), 2)
						:Paint(0xFFFFFF)
						:Soft(180)
						:Move(0, 2, 0)
						:Turn(0, 0, math.deg(a)),
					-5.6,
					3.6,
					8
				)
			end
			solid:Add(Shape.ball(Vector3.new(2.2, 2.2, 1.6), 2):Paint(0xFFB52E):Soft(180), -5.6, 3.6, 8.3)
			return Goo.glaze(make, hat, solid, { unit = 40, gloss = 0 })
		end,
	},
	-- The pole stands at the origin; the pennant is a thing of its own, so that it can flutter: its mast is x = 0.
	["jelly/raft_pole"] = function(make: Any)
		local Shape = make.Shape
		local pole = Shape.tube(
			{ { 0, -1, 0 }, { 0.15, 7, 0 }, { 0, 14, 0 } },
			0.42,
			{ sides = 8, smooth = 2, colour = 0xFFFFFF, soft = 180 }
		)
		pole:Split(function(_, y, z)
			return ((y + math.atan2(z, 0.4)) % 2.4) - 1.2
		end, ROSE)
		pole:Add(Shape.ball(1.7, 3):Paint(0xFFC93A):Soft(180), 0, 14.4, 0)
		return Goo.glaze(make, pole, nil, { unit = 12, gloss = 0 })
	end,
	["jelly/raft_flag"] = function(make: Any)
		local Shape = make.Shape
		local flag = Shape.slab(
			{ { 0, 2.6 }, { 4, 3 }, { 9.5, 1.9 }, { 7.6, 0.2 }, { 9.5, -1.6 }, { 4, -2.5 }, { 0, -2.6 } },
			0.36,
			{ colour = 0x45D6C4, puff = 0.3, rings = 1 }
		):Soft(60)
		-- a sleeping face on it, on both sides
		for _, side in { -1, 1 } do
			local face = Shape.new()
			for _, eye in { -1, 1 } do
				face:Add(
					Goo.line(Shape, { { -0.6, 0.2 }, { -0.25, -0.2 }, { 0.25, -0.2 }, { 0.6, 0.2 } }, 0.2),
					eye * 1.2,
					0.6,
					0
				)
			end
			face:Add(Goo.line(Shape, { { -0.7, 0 }, { 0, -0.45 }, { 0.7, 0 } }, 0.2), 0, -0.4, 0)
			flag:Add(face:Turn(0, if side < 0 then 180 else 0, 0), 3.6, 0.1, side * 0.5)
		end
		return Goo.glaze(make, flag, nil, { unit = 12, gloss = 0 })
	end,
	-- The leaf at his toes, as tall as a horse; the root at the origin, it catches the wind from +z.
	["jelly/raft_leaf"] = function(make: Any)
		local Shape = make.Shape
		local rim = {}
		for i = 0, 25 do
			local t = i / 26 * 2 * math.pi
			local wide = math.sin(t) * 3.1 * (1 + 0.28 * math.cos(t))
			local tall = 4.7 - math.cos(t) * 3.7 + (if i == 13 then 0.35 else 0)
			rim[i + 1] = { wide, tall }
		end
		local leaf = Shape.slab(rim, 0.34, { colour = LEAF, puff = 0.26, rings = 3 }):Soft(180)
		leaf:Split(function(x, y)
			return 0.36 - math.abs((y - math.abs(x) * 0.7) % 1.5 - 0.75) - math.abs(x) * 0.02
		end, LEAFDARK)
		local solid = Shape.tube(
			{ { 0, -0.6, 0.2 }, { 0.05, 1, 0.3 }, { 0, 4, 0.34 }, { 0, 7.8, 0.22 } },
			function(t)
				return 0.34 * (1 - 0.7 * t)
			end,
			{ sides = 7, smooth = 3, colour = VEIN, soft = 180 }
		)
		-- bellied, as a sail is
		local function belly(shape)
			for i = 1, #shape.x do
				local u = math.clamp((shape.y[i] - 1) / 7.6, 0, 1)
				shape.z[i] -= math.sin(u * math.pi) * 1.1 * (1 - (shape.x[i] / 4.6) ^ 2)
			end
			return shape:Touch()
		end
		return Goo.glaze(make, belly(leaf), belly(solid), { unit = 9, glow = 0xE9FF9A, gloss = 1 })
	end,
}
