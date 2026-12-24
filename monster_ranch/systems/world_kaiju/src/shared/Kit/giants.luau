-- The giant ones: round pets who sit, 20 high to the hood, each in a monster suit made of boxes, tape and scissors: a snout with
-- paper teeth, eyes painted on it, boards along the back, a tail of cardboard rolls. Their arms and faces are things of
-- their own (all three have the same head), so that they can wave, gasp and sneeze.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Bay = require(script.Parent.Parent.Bay)
local Skin = require(script.Parent.Parent.Skin)

local V = Vector3.new
local sin = math.sin

-- Belly, hips, head, cheeks, feet: the same for all.
local BODY = {
	{ 0, 5.3, 0, 6.2 },
	{ 0, 3.4, -0.2, 5.6 },
	{ 0, 13.6, 0.6, 5.6 },
	{ -2.5, 12.2, 2.9, 3 },
	{ 2.5, 12.2, 2.9, 3 },
	{ -4.5, 2.2, 5.2, 2.5 },
	{ 4.5, 2.2, 5.2, 2.5 },
}
local FIELD = Skin.field(BODY, 0.42)

local function head(Shape: any, detail: number, colour: any): any
	return Skin.make(Shape, FIELD, {
		detail = detail,
		centre = { 0, 8.6, 0.4 },
		reach = 26,
		near = 0.2,
		colour = colour,
	})
end

-- A board of the back: five corners, its foot at the origin, `size` long, looks along x.
local function fin(Shape: any, size: number, colour: any): any
	return Bay.board(Shape, {
		{ size * 0.42, -size * 0.1 },
		{ size * 0.5, size * 0.46 },
		{ 0, size },
		{ -size * 0.5, size * 0.46 },
		{ -size * 0.42, -size * 0.1 },
	}, 0.55, colour)
end

local function giant(o: any): any
	return function(make)
		local Shape = make.Shape
		local body = head(Shape, o.detail or 6, o.fur)
		-- The belly is pale; whoever has patches has them here.
		body:Split(function(x, y, z)
			return if z > 0 then 4.7 - math.sqrt(x * x + (y - 5) ^ 2) else -1
		end, o.belly)
		if o.patch then
			body:Split(function(x, y, z)
				return 3.4
					- math.sqrt((x - 5) ^ 2 + (y - 8) ^ 2 + (z + 1) ^ 2)
					+ 0.6 * math.noise(x * 0.7, y * 0.7, 7)
			end, o.patch)
			body:Split(function(x, y, z)
				return 2.8
					- math.sqrt((x + 5.4) ^ 2 + (y - 4) ^ 2 + (z - 0.5) ^ 2)
					+ 0.5 * math.noise(x, y, 3)
			end, o.patch)
		end
		local skin = body:Clone()

		-- ─── The hood: a box over the head, open in front, its snout sticks out over the face ──────
		local BOARD, PAINT = Bay.BOARD, o.paint
		for side = -1, 1, 2 do
			body:Add(
				Bay.board(Shape, {
					{ 5, 10.8 },
					{ 4.4, 17 },
					{ 3.6, 20 },
					{ -4.6, 20 },
					{ -5.2, 10.4 },
				}, 0.6):Turn(0, -90, 0),
				side * 6.1,
				0,
				0.4
			)
		end
		body:Add(Shape.box(V(12.8, 0.7, 9.6), { colour = BOARD }), 0, 19.9, 0)
		body:Add(Shape.box(V(12.4, 9, 0.6), { colour = Bay.FOLD }), 0, 15.4, -4.8)
		-- The snout: a smaller box, a little crooked, two holes for a nose, teeth from its edge.
		local snout = Shape.box(V(10.6, 3.5, 6.6), { colour = BOARD })
		snout:Split(function(_, y)
			return y - 1.05
		end, PAINT)
		body:Add(snout:Turn(-7, 0, 1.5), 0, 19.5, 6.6)
		body:Add(Bay.teeth(Shape, 10.2, 6, 1.9, 0.4):Turn(-10, 0, 1.5), 0, 18, 9.6)
		for side = -1, 1, 2 do
			body:Add(Bay.teeth(Shape, 5.4, 3, 1.7, 0.4):Turn(0, side * 90, 0), side * 5.2, 17.8, 6.5)
			-- Two halves of a ball for eyes, on top of the hood, looking past each other.
			body:Add(
				Shape.lathe({
					{ 0, -0.9 },
					{ 1.74, -0.9 },
					{ 1.95, 0 },
					{ 1.69, 0.98 },
					{ 0.98, 1.69 },
					{ 0, 1.95 },
				}, { sides = 18, colour = 0xFFFFFF }):Soft(180),
				side * 3.1,
				22.5,
				4.6
			)
		end

		-- ─── What sticks out of it: ears, horns ─────────────────────────────────────
		if o.ears == "cat" then
			for side = -1, 1, 2 do
				local ear = Shape.lathe(
					{ { 0, -0.6 }, { 2.1, 0 }, { 1.4, 2.6 }, { 0, 4.8 } },
					{ sides = 8, smooth = 1, colour = o.fur }
				):Scale(1, 1, 0.55)
				ear:Add(
					Shape.slab({ { -1.1, 0.5 }, { 1.1, 0.5 }, { 0, 3.4 } }, 0.3, { colour = o.inner }):Minor(),
					0,
					0,
					1
				)
				body:Add(ear:Turn(-6, 0, -side * 14), side * 4.4, 20, -1)
			end
		elseif o.ears == "long" then
			for side = -1, 1, 2 do
				local ear = Shape.lathe(
					{ { 0, -0.6 }, { 1.4, 0 }, { 2, 4.4 }, { 1.5, 8.4 }, { 0, 10.4 } },
					{ sides = 8, smooth = 1, colour = o.fur }
				):Scale(1, 1, 0.5)
				ear:Add(
					Shape.slab(
						Shape.Outline.smooth(
							{ { -0.7, 1 }, { 0.7, 1 }, { 1.1, 5 }, { 0, 8.6 }, { -1.1, 5 } },
							1
						),
						0.3,
						{ colour = o.inner }
					):Minor(),
					0,
					0,
					0.95
				)
				if side > 0 then -- one of them hangs over
					ear:Bend(64, 0)
				end
				body:Add(ear:Turn(-8, 0, -side * 9), side * 3.2, 19.8, -1.4)
			end
		else
			-- A tuft of feathers through a hole in the box.
			for i = -1, 1 do
				body:Add(
					Shape.lathe(
						{ { 0, -0.4 }, { 0.9, 0.6 }, { 1, 2.6 }, { 0, 5 } },
						{ sides = 7, smooth = 1, colour = o.fur }
					)
						:Scale(1, 1, 0.6)
						:Turn(-10, 0, -i * 30),
					i * 1.1,
					19.9,
					-0.6
				)
			end
		end
		if o.horns then
			for side = -1, 1, 2 do
				local horn = Shape.tube(
					{ { 0, 0, 0 }, { side * 2.2, 1, 0 }, { side * 3.5, 3.2, 0.4 }, { side * 3.2, 5.2, 0.9 } },
					function(share)
						return 1.25 * (1 - share) + 0.12
					end,
					{ sides = 7, smooth = 1, cap = "point", colour = Bay.CREAM }
				)
				horn:Split(function(_, y)
					return sin(y * 2.7) - 0.35
				end, PAINT)
				body:Add(horn, side * 5.9, 17.4, -0.6)
			end
		end

		-- ─── The back: two rows of boards, seen from the front as a crown of spikes ─────────────────
		for side = -1, 1, 2 do
			for i, at in
				{ { 5.2, 15.4, -4.6, 4.4, 46 }, { 6.4, 10.6, -4.4, 5.6, 66 }, { 6.6, 6, -4, 4.8, 88 } }
			do
				body:Add(
					fin(Shape, at[4], if (i + (if side > 0 then 1 else 0)) % 2 == 0 then PAINT else BOARD):Turn(
						0,
						0,
						-side * at[5]
					),
					side * at[1],
					at[2],
					at[3]
				)
			end
		end
		-- The tail: rolls of cardboard on a string, it comes round to the side.
		local tail =
			{ { 3, 2, -5 }, { 7.4, 1.7, -4.6 }, { 10.6, 2.2, -1.8 }, { 12.2, 4.4, 0.6 }, { 12, 7, 1.6 } }
		body:Add(Shape.tube(tail, function(share)
			return 2.5 - 1.7 * share
		end, { sides = 8, smooth = 2, colour = BOARD }):Split(function(x, y, z)
			return sin(math.sqrt((x - 3) ^ 2 + (y - 2) ^ 2 + (z + 5) ^ 2) * 2.1) - 0.45
		end, PAINT))
		body:Add(fin(Shape, 3, PAINT):Turn(0, 0, -30), 12, 7.4, 1.6)

		-- Straps of tape that hold a plate on the belly.
		local plate = Bay.board(
			Shape,
			Shape.Outline.smooth({
				{ 3.4, 1.8 },
				{ 2.9, -2.6 },
				{ 0, -3.5 },
				{ -2.9, -2.6 },
				{ -3.4, 1.8 },
				{ 0, 3 },
			}, 1),
			0.5,
			Bay.EDGE
		)
		plate:Split(function(_, y)
			return sin(y * 2.6 + 0.6) - 0.35
		end, PAINT)
		body:Add(plate:Turn(4, 0, 2), 0, 5.6, 6.35)

		local pieces = make.Craft.toon(body, Bay.look(12, 0.26, { shade = 0.14, level = -1 }))
		Skin.smooth(pieces[1].shape, FIELD, 0.25)
		local face = pieces[1].shape
		-- Drawn on the box: nose, pupils, tape, "this side up".
		for side = -1, 1, 2 do
			face:Add(
				Bay.disc(Shape, 1.1, 1.4, Bay.INK, 16):Turn(-7, 0, side * 14):Minor(),
				side * 1.5,
				19.4,
				9.98
			)
			face:Add(
				Bay.disc(Shape, 1.7, 1.9, Bay.INK, 20):Turn(-12, side * 16, 0):Minor(),
				side * 3.1 + 0.5 * side,
				22.5 + side * 0.35,
				6.62
			)
			face:Add(Bay.tape(Shape, 4.4, 1.1, 90 + side * 6):Turn(0, side * 90, 0), side * 6.5, 17.6, 1)
			face:Add(Bay.tape(Shape, 3.6, 1, side * 38), side * 3, 8, 6.75)
			Bay.on(skin, Bay.disc(Shape, 2, 1.25, o.cheek or 0xFF9C94, 16):Minor(), side * 4, 11.7, face, 0.1)
		end
		face:Add(Bay.arrows(Shape, 3.4):Turn(0, 90, 0), 6.48, 14, 0)
		face:Add(Bay.arrows(Shape, 3.4):Turn(0, -90, 0), -6.48, 14, 0)
		for side = -1, 1, 2 do -- soles
			face:Add(Bay.disc(Shape, 2.6, 2, o.inner, 18):Minor(), side * 4.5, 1.8, 7.75)
			for k = -1, 1 do
				face:Add(
					Bay.disc(Shape, 0.9, 1, o.inner, 12):Minor(),
					side * 4.5 + k * 1.1,
					3.35 - 0.25 * math.abs(k),
					7.45
				)
			end
		end
		if o.beak then
			local beak = Shape.lathe(
				{ { 0, 0 }, { 2.3, 0.3 }, { 1.9, 1.5 }, { 0, 2.6 } },
				{ sides = 10, smooth = 1, colour = 0xFF8A2E }
			)
				:Scale(1, 1, 0.62)
				:Turn(90, 0, 0)
			face:Add(beak:Hull(0.2, Bay.INK, { uneven = 0, below = 0 }):Minor(), 0, 12, 5.4)
		end
		return pieces
	end
end

-- What a face does: laid on any of the three heads, at the same place. `beak`: there is no mouth to draw.
local function face(eyes: string, mouth: string): any
	return function(make)
		local Shape = make.Shape
		local skin = head(Shape, 4, 0xFFFFFF)
		local out = Shape.new()
		for side = -1, 1, 2 do
			if eyes == "open" then
				Bay.on(skin, Bay.eye(Shape, 3, { -side * 0.15, 0.1 }), side * 2.5, 14, out, 0.24, 0.7)
			elseif eyes == "tight" then -- about to sneeze: > <
				for k = -1, 1, 2 do
					Bay.on(
						skin,
						Bay.line(Shape, { { side * 1.3, k * 1.15 }, { -side * 1.1, 0 } }, 0.42),
						side * 2.6,
						14,
						out,
						0.3,
						0.7
					)
				end
			else
				Bay.on(skin, Bay.smile(Shape, 2.9, 0.42), side * 2.6, 14, out, 0.28, 0.7)
			end
		end
		if mouth == "laugh" then
			Bay.on(skin, Bay.laugh(Shape, 3.2), 0, 12, out, 0.3, 0.3)
		elseif mouth == "gasp" then
			Bay.on(skin, Bay.gasp(Shape, 2.4, 2.8), 0, 11.3, out, 0.3, 0.4)
		elseif mouth == "choo" then
			-- It blows: a small round mouth, spit to both sides. Wide open it was a laugh.
			Bay.on(skin, Bay.gasp(Shape, 2.5, 2.7), 0, 11, out, 0.35, 0.3)
			for i = -1, 1, 2 do
				Bay.on(
					skin,
					Bay.leaf(Shape, { { -0.42, 0 }, { 0, -0.5 }, { 0.42, 0 }, { 0, 1.5 } }, 0x9BE4F2)
						:Turn(0, 0, i * 58)
						:Minor(),
					i * 2.5,
					10.3,
					out,
					0.4,
					0.3
				)
			end
		end
		local red = mouth == "choo"
		Bay.on(
			skin,
			Bay.disc(
				Shape,
				if red then 1.9 else 1.1,
				if red then 1.4 else 0.75,
				if red then 0xFF3B4E else 0xE8586A,
				10
			):Minor(),
			0,
			12.9,
			out,
			0.3
		)
		return { make.Craft.piece(out:Plain("ball"), "SmoothPlastic") }
	end
end

local CAT =
	{ fur = 0xFFF4E4, belly = 0xFFFFFF, patch = 0xF58A4A, inner = 0xFF9EA0, paint = 0x24A89E, ears = "cat" }
local BUN = {
	fur = 0xFFB4C6,
	belly = 0xFFE6EC,
	inner = 0xFF7F9E,
	paint = 0xE8452E,
	ears = "long",
	horns = true,
	detail = 7,
}
local DUCK = {
	fur = 0xFFD63E,
	belly = 0xFFF0A8,
	inner = 0xFF9A3C,
	paint = 0x7A4FB0,
	ears = "tuft",
	horns = true,
	beak = true,
}

-- An arm, held at the shoulder, up: 8.6 long, a paw in a glove with cardboard claws.
local function arm(fur: number, pad: number): any
	return function(make)
		local Shape = make.Shape
		local limb = Shape.tube(
			{ { 0, -1.4, 0 }, { 0, 2, 0.2 }, { 0, 5, 0.6 }, { 0, 7.8, 1.5 } },
			{ 1.7, 1.9, 2, 2.2 },
			{ sides = 10, smooth = 2, colour = fur, soft = 180 }
		)
		local plain = limb:Clone()
		for k = -1, 1 do
			limb:Add(
				Bay.board(Shape, { { 0.75, 0 }, { 0, 2.6 }, { -0.75, 0 } }, 0.4, Bay.CREAM)
					:Turn(14, 0, -k * 24),
				k * 1.5,
				9.2 - 0.4 * math.abs(k),
				2.3
			)
		end
		limb:Add(
			Shape.lathe(
				{ { 2.25, 3.4 }, { 2.5, 3.6 }, { 2.5, 5 }, { 2.25, 5.2 } },
				{ sides = 10, open = true, colour = Bay.BOARD }
			):Outward(),
			0,
			0,
			0.5
		)
		local pieces = make.Craft.toon(limb, Bay.look(9, 0.26, { shade = 0.17 }))
		local paw = pieces[1].shape
		Bay.on(plain, Bay.disc(Shape, 1.9, 1.5, pad, 18):Minor(), 0, 6.9, paw, 0.12)
		for k = -1, 1 do
			Bay.on(
				plain,
				Bay.disc(Shape, 0.8, 0.95, pad, 12):Minor(),
				k * 1.08,
				8.4 - 0.3 * math.abs(k),
				paw,
				0.14
			)
		end
		return pieces
	end
end

return Far.Recipes(
	Skin.matte({
		["kaiju/cat"] = { landmark = true, make = giant(CAT) },
		["kaiju/bun"] = { landmark = true, make = giant(BUN) },
		["kaiju/duck"] = { landmark = true, make = giant(DUCK) },
		["kaiju/cat_arm"] = arm(CAT.fur, CAT.inner),
		["kaiju/bun_arm"] = arm(BUN.fur, BUN.inner),
		["kaiju/duck_arm"] = arm(DUCK.fur, DUCK.inner),
		["kaiju/face_happy"] = face("open", "laugh"),
		["kaiju/face_gasp"] = face("open", "gasp"),
		["kaiju/face_ah"] = face("tight", "gasp"),
		["kaiju/face_choo"] = face("tight", "choo"),
		["kaiju/face_beak"] = face("open", "none"),
		-- The sole of a paw that treads on the ceiling of the world below: 26 long, looks down (-y), toes to +z.
		["kaiju/sole"] = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			local function pad(x: number, z: number, wide: number, long: number, colour: any, low: number)
				out:Add(Bay.disc(Shape, wide, long, colour, 14):Turn(90, 0, 0), x, low, z)
			end
			pad(0, -1, 21, 24, Bay.INK, 0.1)
			for k = -1, 1 do
				pad(k * 7.4, 11 - 2.4 * math.abs(k), 9.6, 11.4, Bay.INK, 0.1)
			end
			pad(0, -1, 19, 22, 0xFFF4E4, -0.1)
			for k = -1, 1 do
				pad(k * 7.4, 11 - 2.4 * math.abs(k), 7.8, 9.6, 0xFFF4E4, -0.12)
				pad(k * 7.2, 11 - 2.4 * math.abs(k), 5, 6, 0xFF8C94, -0.35)
			end
			pad(0, -2.4, 12, 10.6, 0xFF8C94, -0.35)
			return { make.Craft.piece(out:Plain("ball"), "SmoothPlastic", { tile = false }) }
		end,
	}),
	{
		{ "kaiju/cat", 0.03 },
		{ "kaiju/bun", 0.03 },
		{ "kaiju/duck", 0.03 },
		"kaiju/cat_arm",
		"kaiju/bun_arm",
		"kaiju/duck_arm",
	},
	{ ["kaiju/cat"] = 0.008, ["kaiju/bun"] = 0.008, ["kaiju/duck"] = 0.008 }
)
