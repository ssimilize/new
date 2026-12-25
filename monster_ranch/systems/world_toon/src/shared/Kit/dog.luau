-- The hills of Toon Meadows are a sausage dog (Dog.luau): body, head, lids, ears, paws, tail, and the trees that grow on him.
local Dog = require(script.Parent.Parent.Dog)
local Ink = require(script.Parent.Parent.Ink)

local TAU = 2 * math.pi
local WHEAT, CARAMEL, RED, PINK = Dog.WHEAT, Dog.CARAMEL, 0xFF5A5F, 0xFF8FA3

local function ball(Shape, x: number, y: number, z: number, detail: number, colour: any): any
	return Shape.ball(Vector3.new(x, y, z), detail):Paint(colour):Soft(180)
end

local function toon(make, shape: any, unit: number, line: number, face: any?): any
	return make.Craft.toon(
		shape,
		{ unit = unit, line = line, strokes = 0, shine = false, shade = 0.24, face = face, treads = 0.6 }
	)
end

-- His head: the ground at 0, front +z, the skull 170 across, the nose 215 before its middle.
local function head(Shape, fine: number): any
	local out = Shape.puff({
		{ 0, 88, 0, 84 },
		{ 0, 62, 62, 60 },
		{ 0, 52, 122, 50 },
		{ 22, 44, 160, 38 },
		{ -22, 44, 160, 38 },
		{ 0, 24, 140, 34 },
	}, { detail = fine, blend = 0.4, colour = WHEAT })
	-- A dark cap that comes down between his eyes, and a pale muzzle: two round cheeks that meet under his nose.
	out:Split(function(x, y, z)
		return math.min(y - 96 - math.abs(x) * 0.5 + math.max(0, z - 30) * 0.3, 60 - z)
	end, CARAMEL)
	out:Split(function(x, y, z)
		local side, up = math.abs(x) - 24, math.max(y - 38, 0) * 1.08
		return math.min(z - 104 + math.abs(x) * 0.4, 43 - math.sqrt(side * side + up * up))
	end, 0xFFF1CF)
	return out
end

local function nose(Shape, detail: number): any
	local out = ball(Shape, 54, 38, 36, detail, 0x3A2433)
	out:Add(ball(Shape, 17, 8, 6, 1, 0xFFFFFF):Minor(), -10, 11, 12)
	return out
end

return {
	-- 1,800 across: everything from his neck to his rump, with his collar and his thigh.
	["toon/dog"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Dog.meadows(Dog.body(Shape, 60, 7))
			-- The thigh he lies on.
			local x, _, z = Dog.skin(0.952, 0.1)
			body:Add(ball(Shape, 152, 120, 152, 2, 0xF8CC7C), x * 0.985, 34, z * 0.985)
			-- The collar, and a tag as big as a square.
			local ring = {}
			for i = 0, 12 do
				local px, py, pz = Dog.skin(0.021, i / 12)
				local far = math.sqrt(px * px + pz * pz)
				local out = 1 + (i / 12 - 0.5) * 0.014
				ring[i + 1] = { px / far * far * out, py * 1.05, pz / far * far * out }
			end
			body:Add(Shape.tube(ring, 10, { sides = 6, smooth = 1, colour = RED, soft = 180 }))
			return toon(make, body, 120, 2)
		end,
	},
	-- The tag at his collar, 46 across, front +z: somebody has scratched a paw into it.
	["toon/dog_tag"] = function(make)
		local Shape = make.Shape
		local tag = Shape.lathe(
			{ { 0, 3 }, { 20, 3 }, { 23, 0 }, { 20, -3 } },
			{ sides = 14, colour = Ink.GOLD }
		)
			:Turn(90, 0, 0)
		local pieces = toon(make, tag, 40, 1.1)
		local paw = ball(Shape, 17, 14, 3, 1, 0xB97A1E)
		for i = -1, 1 do
			paw:Add(ball(Shape, 7, 8, 3, 1, 0xB97A1E), i * 8, 11 - math.abs(i) * 3, 0)
		end
		pieces[1].shape:Add(paw:Minor(), 0, -4, 3.4)
		return pieces
	end,
	["toon/dog_head"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local Faces = make.Craft.Faces
			local skull = head(Shape, 4)
			-- His tongue lies in the river: that is as good as drinking.
			local tongue = Shape.tube(
				{ { 14, 34, 176 }, { 17, 20, 206 }, { 19, 4, 226 }, { 20, 2, 262 }, { 18, 1, 306 } },
				function(t)
					return 17 + 5 * math.sin(t * 3)
				end,
				{ sides = 7, smooth = 1, flat = 0.24, colour = PINK, soft = 180 }
			)
			skull:Add(tongue)
			local eyes = Dog.EYES
			local pieces = toon(make, skull, 90, 1.7, {
				y = eyes.y,
				size = eyes.size,
				apart = eyes.apart,
				mouth = false,
				cheeks = false,
				iris = 0x8A4B22,
				lid = 0.14,
				brow = 6,
				hair = 0xFFEFC2,
				thick = 0.24,
				brows = 0.76,
				skin = CARAMEL,
				cute = true,
				cell = 1.2,
				sides = 14,
				look = { 0, -0.35 },
			})
			local out = pieces[1].shape
			out:Add(nose(Shape, 2), 0, 76, 188)
			-- The line of his mouth, from under the nose to both sides.
			local smile = Shape.new()
			for _, side in { -1, 1 } do
				local line = Shape.tube(
					{ { 0, 20, 0 }, { 0, 4, 0 }, { side * 18, -8, 0 }, { side * 40, 2, 0 } },
					2.2,
					{ sides = 4, smooth = 3, colour = Ink.INK, soft = 180 }
				)
				smile:Add(Faces.lay(line, out, 0, 42, 0.6))
			end
			out:Add(smile:Calm(0.95):Minor())
			return pieces
		end,
	},
	-- One lid, closed: its middle is the middle of an eye, front +z.
	["toon/dog_lid"] = function(make)
		local Shape = make.Shape
		local e = Dog.EYES.size
		local lid = ball(Shape, e * 1.15, e * 1.24, e * 1.15, 3, CARAMEL)
		local bow = {}
		for i = 0, 6 do
			local u = i / 3 - 1
			local y = -e * 0.16 - (1 - u * u) * e * 0.22
			local x = u * e * 0.5
			bow[i + 1] =
				{ x, y, e * 0.58 * math.sqrt(math.max(0.02, 1 - (x / e / 0.575) ^ 2 - (y / e / 0.62) ^ 2)) }
		end
		lid:Add(Shape.tube(bow, e * 0.045, { sides = 4, smooth = 1, colour = Ink.INK, soft = 180 }))
		return { make.Craft.piece(lid:Calm(0.5), "SmoothPlastic") }
	end,
	-- An ear, 150 long: hangs from 0 along -y, front +z.
	["toon/dog_ear"] = function(make)
		local Shape = make.Shape
		local ear = Shape.lathe(
			{ { 0, 8 }, { 26, 0 }, { 34, -40 }, { 44, -92 }, { 34, -136 }, { 0, -152 } },
			{
				sides = 9,
				smooth = 1,
				soft = 180,
				colour = 0xB4703A,
			}
		)
			:Scale(1, 1, 0.3)
		ear:Warp(function(x, y, z)
			return x, y, z + 12 * math.sin(math.clamp(-y / 152, 0, 1) * 3)
		end)
		return toon(make, ear, 60, 1.5)
	end,
	-- A paw, 120 long towards +z, sole at 0. Its pads are under it: who turns it up sees them.
	["toon/dog_paw"] = function(make)
		local Shape = make.Shape
		local paw = ball(Shape, 79, 53, 112, 2, 0xF8CC7C):Move(0, 24, 0)
		for i = -1, 1 do
			paw:Add(ball(Shape, 36, 38, 42, 1, 0xFFF1CF), i * 24, 17, 46 - math.abs(i) * 7)
		end
		paw:Flat(0)
		local pieces = toon(make, paw, 60, 1.5)
		local pads = ball(Shape, 40, 5, 36, 1, PINK):Move(0, 0, -14)
		for i = -1, 1 do
			pads:Add(ball(Shape, 17, 5, 20, 1, PINK), i * 23, 0, 38 - math.abs(i) * 7)
		end
		pieces[1].shape:Add(pads:Minor())
		return pieces
	end,
	-- His tail, 300 long along +z from the rump; it swings about its root.
	["toon/dog_tail"] = function(make)
		local Shape = make.Shape
		local tail = Shape.tube(
			{ { 0, 40, -30 }, { 0, 46, 60 }, { 0, 34, 160 }, { 0, 42, 240 }, { 0, 72, 296 } },
			function(t)
				return 30 * (1 - t) + 7
			end,
			{ sides = 8, smooth = 2, colour = WHEAT, soft = 180 }
		)
		tail:Split(function(_, _, z)
			return z - 226 + 0 * z
		end, CARAMEL)
		return toon(make, tail, 60, 1.6)
	end,
	-- What grows on his back: a few trees and a house, 90 across, standing at 0.
	["toon/grove"] = function(make)
		local Shape = make.Shape
		local grove = Shape.new()
		for i, at in { { -30, 6, 27 }, { -6, -14, 22 }, { 16, 14, 30 }, { 36, -8, 19 }, { -20, 26, 17 } } do
			local r = at[3] * 0.5
			local tone = if i % 2 == 0 then 0x74CB62 else 0x57B56A
			local low, top = Shape.Colour.mix(tone, 0x2C8C6C, 0.4), Shape.Colour.mix(tone, 0xE4F28C, 0.42)
			local crown = Shape.lathe({
				{ 0, r * 1.12 },
				{ r * 0.62, r * 0.9 },
				{ r * 0.98, r * 0.3 },
				{ r * 0.94, -r * 0.35 },
				{ r * 0.5, -r * 0.95 },
			}, { sides = 9, smooth = 1, open = true, soft = 180, colour = tone })
			crown:Paint(function(_, y)
				return Shape.Colour.mix(low, top, math.clamp(y / at[3] + 0.5, 0, 1))
			end)
			grove:Add(crown:Calm(0.9), at[1], at[3] * 0.42, at[2])
		end
		grove:Add(Shape.box(Vector3.new(13, 16, 11), { colour = 0xFFF3DC }), 6, 5, -34)
		grove:Add(
			Shape.lathe({ { 0, 11 }, { 12, 0 }, { 0, 0 } }, { sides = 4, colour = 0xF0847C }):Turn(0, 45, 0),
			6,
			12.6,
			-34
		)
		return { make.Craft.piece(grove, "SmoothPlastic") }
	end,
	-- All of him in one piece, for who is still far above: asleep.
	["toon/dog_far"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local all = Dog.meadows(Dog.body(Shape, 48, 5))
			local a = Dog.HEAD * TAU
			local front = head(Shape, 1)
			front:Add(nose(Shape, 1), 0, 76, 188)
			for _, side in { -1, 1 } do
				front:Add(ball(Shape, 40, 12, 20, 1, Ink.INK), side * 45, 124, 62)
				front:Add(ball(Shape, 60, 34, 150, 2, 0xB4703A), side * 100, 26, 6)
				front:Add(ball(Shape, 78, 52, 110, 2, 0xF8CC7C), side * 150, 20, 90)
			end
			front:Turn(0, math.deg(-math.pi / 2 - a), 0)
			all:Add(front, math.cos(a) * 776, 0, math.sin(a) * 776)
			return { make.Craft.piece(all, "SmoothPlastic") }
		end,
	},
}
