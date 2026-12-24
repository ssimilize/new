--[[
	Giant: the four hares who hang up the moon every evening, one on the shoulders of the other. Feet at 0, the next one stands
	at Giant.TALL, ears beside its legs up to 126, front +z.

		Giant.make(make, kind) -> pieces        "strong" "sleepy" "baker" "small", from the bottom to the top

	All four have their eyes in the same place (Giant.EYES), so that one pair of lids closes them all.
]]

type Any = any

local Giant = {}

Giant.TALL = 84
Giant.EYES = { y = 66, size = 16, apart = 0.94 }

local WHITE, INK = 0xFFFDF8, 0x1C1838

type Kind = { coat: number, light: number, ear: number, face: Any, late: (Any, Any) -> () }

local function ball(Shape: Any, x: number, y: number, z: number, detail: number, colour: any): Any
	return Shape.ball(Vector3.new(x, y, z), detail):Paint(colour):Soft(180)
end

local Kinds: { [string]: Kind } = {
	-- He carries them all, and nobody is to notice how heavy they are.
	strong = {
		coat = 0x8E7BEA,
		light = 0xD9CEFF,
		ear = 0xFF9FC4,
		face = {
			mouth = "grin",
			teeth = "row",
			wide = 1.05,
			lid = 0.24,
			angle = 0.7,
			brow = 16,
			hair = 0x4B3BA6,
			iris = 0xFFB52E,
			cheeks = 0xFF7FB0,
			look = { 0, 0.5 },
		},
		late = function(Shape, out)
			local band = {}
			for i = 0, 17 do
				local a = i / 18 * 2 * math.pi
				band[i + 1] = { math.sin(a) * 25.4, 80 + 1.5 * math.cos(a), math.cos(a) * 24.6 }
			end
			local ribbon = Shape.tube(
				band,
				2.9,
				{ closed = true, sides = 5, smooth = 1, colour = 0xE4304A, soft = 180, flat = 0.5 }
			)
			out:Add(ribbon)
			-- One drop runs down beside his eye.
			out:Add(
				Shape.lathe(
					{ { 0, 7 }, { 1.4, 3 }, { 2.6, 0 }, { 0, -2.4 } },
					{ sides = 7, smooth = 1, colour = 0xBFE9FF, soft = 180 }
				),
				-25.5,
				71,
				13
			)
		end,
	},
	-- One eye is asleep already.
	sleepy = {
		coat = 0xFFF1DA,
		light = WHITE,
		ear = 0xFFB7C8,
		face = {
			mouth = "o",
			wide = 0.44,
			lid = 0.56,
			one = { lid = 1 },
			iris = 0x5E8BE8,
			cheeks = 0xFFA5B8,
			look = { 0, -0.3 },
		},
		late = function(Shape, out)
			-- The mask is pushed up, the scarf is somebody's sock.
			for _, side in { -1, 1 } do
				out:Add(
					ball(Shape, 17, 11, 5, 2, 0x6C5BD6):Turn(-26, side * 14, side * -5),
					side * 8.4,
					81,
					18
				)
			end
			local scarf = {}
			for i = 0, 15 do
				local a = i / 16 * 2 * math.pi
				scarf[i + 1] = { math.sin(a) * 23, 43 + math.cos(a * 2), math.cos(a) * 22 }
			end
			local wool =
				Shape.tube(scarf, 5, { closed = true, sides = 6, smooth = 1, colour = 0x5FA8FF, soft = 180 })
			wool:Paint(WHITE, function(x, _, z)
				return math.sin(math.atan2(x, z) * 9) > 0
			end)
			out:Add(wool)
			out:Add(
				Shape.box(Vector3.new(10, 24, 4), { round = 1.6, steps = 1, colour = 0x5FA8FF, cells = 1 })
					:Turn(-6, 0, 9),
				11,
				30,
				26
			)
		end,
	},
	-- The baker: more flour in the face than in the dough.
	baker = {
		coat = 0xFF9DBB,
		light = 0xFFE9EF,
		ear = 0xFFF0C8,
		face = {
			mouth = "laugh",
			wide = 1,
			lid = 0.06,
			iris = 0x3FA66E,
			cheeks = WHITE,
			look = { 0.3, 0.2 },
		},
		late = function(Shape, out)
			-- An apron with a pocket, a spoon in the pocket.
			local bib = ball(Shape, 40, 40, 17, 3, 0xFFFDF8)
			bib:Split(function(_, y)
				return -y - 13
			end, 0x6FD0C0)
			out:Add(bib, 0, 23, 21)
			out:Add(ball(Shape, 17, 11, 5, 2, 0x6FD0C0), 2, 21, 31)
			out:Add(
				Shape.tube(
					{ { 4, 22, 32 }, { 7, 36, 32 } },
					1.4,
					{ sides = 5, smooth = 1, cap = "flat", colour = 0xC98A5A }
				)
			)
			out:Add(ball(Shape, 8, 10, 3.6, 2, 0xD9A06A), 7.6, 39, 32)
			for _, side in { -1, 1 } do
				-- A moustache of flour.
				out:Add(ball(Shape, 13, 5.4, 6, 2, WHITE):Turn(0, side * 20, side * -14), side * 7, 57.6, 31)
			end
		end,
	},
	-- The smallest wears a helmet, because it is the highest.
	small = {
		coat = 0x8FD0FF,
		light = 0xF2FBFF,
		ear = 0xFFB7D8,
		face = {
			mouth = "laugh",
			wide = 1.1,
			teeth = 2,
			lid = 0,
			iris = 0x7A4FD0,
			pupil = 0.66,
			cheeks = 0xFF9FC4,
			look = { 0, 0.7 },
		},
		late = function(Shape, out)
			local collar = {}
			for i = 0, 15 do
				local a = i / 16 * 2 * math.pi
				collar[i + 1] = { math.sin(a) * 25, 42, math.cos(a) * 24 }
			end
			out:Add(
				Shape.tube(
					collar,
					4.4,
					{ closed = true, sides = 6, smooth = 1, colour = 0xFF8A3D, soft = 180 }
				)
			)
			-- Buttons of the suit: one of them is the one that must not be pressed.
			for i, tone in { 0xFFD75E, 0xE4304A } do
				out:Add(ball(Shape, 6, 6, 3, 2, tone), 0, 38 - 12 * i, 27.6 + i)
			end
		end,
	},
}

function Giant.make(make: Any, name: string): Any
	local Shape, Faces = make.Shape, make.Craft.Faces
	local kind = Kinds[name]
	local coat = kind.coat
	local dark = Shape.Colour.mix(coat, 0x5A4FB8, 0.42)
	-- The body: a pear, its belly light.
	local out = Shape.puff(
		{ { 0, 22, 0, 27 }, { 0, 38, -1, 20 }, { 0, 17, 7, 23 } },
		{ detail = 5, blend = 0.4, colour = coat }
	)
	out:Split(function(x, y, z)
		return math.min(1 - (x / 17) ^ 2 - ((y - 20) / 19) ^ 2, (z - 8) / 8)
	end, kind.light)
	-- The head: cheeks, and a muzzle that is a little lighter.
	local head = Shape.puff({
		{ 0, 66, 0, 24.5 },
		{ 15, 57, 7, 15 },
		{ -15, 57, 7, 15 },
		{ 0, 55, 17, 12.5 },
	}, { detail = 5, blend = 0.4, colour = coat })
	head:Split(function(x, y, z)
		return math.min(1 - (x / 15) ^ 2 - ((y - 54) / 9) ^ 2, (z - 12) / 8)
	end, kind.light)
	for _, side in { -1, 1 } do
		-- Ears that stand beside the legs of the one above; one has a kink.
		local ear = Shape.lathe({
			{ 4.4, 0 },
			{ 8.4, 13 },
			{ 8, 27 },
			{ 4.6, 39 },
			{ 0, 44 },
		}, { sides = 9, smooth = 1, colour = coat, soft = 180 }):Scale(1, 1, 0.5)
		ear:Paint(kind.ear, function(x, y, z, _, _, nz)
			return nz > 0.62 and math.abs(x) < 5.6 and y > 6 and y < 38 and z > 0
		end)
		if (side > 0) ~= (name == "sleepy" or name == "small") then
			ear:Warp(function(x, y, z)
				local t = math.max(0, y - 24) / 20
				return x + side * 13 * t * t, y - 6 * t * t, z + 9 * t * t
			end)
		end
		head:Add(ear:Turn(-6, side * 14, side * -26), side * 17, 82, -3)
		-- Feet: seen from below one sees four pads each.
		local foot = ball(Shape, 21, 13, 31, 3, coat)
		for k = 0, 3 do
			foot:Add(
				ball(Shape, if k == 0 then 9 else 5, 2.4, if k == 0 then 9 else 5, 1, kind.ear):Minor(),
				if k == 0 then 0 else (k - 2) * 5.6,
				-5.9,
				if k == 0 then -3 else 8.6 - math.abs(k - 2) * 1.6
			)
		end
		out:Add(foot:Turn(0, side * 12, 0), side * 14, 5, 12)
		-- Arms up: they hold the ankles of the next one, the smallest holds the moon.
		local arm = Shape.tube({
			{ side * 17, 42, 2 },
			{ side * 34, 47, 5 },
			{ side * 39, 62, 6 },
			{ side * 29, 82, 9 },
		}, function(t)
			return 7.4 - 1.6 * t
		end, { sides = 7, smooth = 1, cap = "round", colour = coat, soft = 180 })
		arm:Add(ball(Shape, 15, 14, 14, 2, kind.light), side * 27.5, 86, 9.6)
		out:Add(arm)
	end
	out:Add(head)
	out:Add(ball(Shape, 21, 20, 19, 3, WHITE), 0, 14, -27)
	local face = table.clone(kind.face)
	face.y, face.size, face.apart = Giant.EYES.y, Giant.EYES.size, Giant.EYES.apart
	face.cute, face.cell, face.sides = true, 0.7, 16
	face.nose = { colour = 0xE8407A, wide = 0.38, tall = 0.24, y = 0.6 }
	local pieces = make.Craft.moon(out, {
		unit = 60,
		craters = 0,
		crystals = 0,
		veins = false,
		dust = false,
		facet = 70,
		fine = 0.34,
		where = Faces.free(face),
	})
	local body = pieces[1].shape
	body:Paint(function(_, _, _, _, _, _, colour)
		return Shape.Colour.mix(colour, dark, 0.55)
	end, function(_, y, z, _, ny)
		return z < -16 and y < 46 and ny < 0.2 and y > 20
	end)
	Faces.put(body, face)
	local late = Shape.new()
	kind.late(Shape, late)
	body:Add(late:Shade({ fall = 0 }))
	pieces[1].reflectance = 0.04
	if name == "small" then
		local glass = Shape.ball(Vector3.new(74, 66, 68), 5):Paint(0xBFE4FF):Soft(180):Move(0, 65, 1)
		return make.Craft.pieces(
			pieces,
			{ make.Craft.piece(glass, "Glass", { transparency = 0.8, reflectance = 0.16 }) }
		)
	end
	return pieces
end

-- Both lids, shut: white, the place dyes them. They lie a little before the eyes.
function Giant.lids(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	local e = Giant.EYES
	for _, side in { -1, 1 } do
		local lid =
			Shape.ball(Vector3.new(e.size * 1.16, e.size * 1.32, e.size * 0.86), 3):Paint(0xFFFFFF):Soft(180)
		local bow = {}
		for i = 0, 6 do
			local u = i / 3 - 1
			local x, y = u * e.size * 0.5, -e.size * 0.16 - (1 - u * u) * e.size * 0.24
			bow[i + 1] =
				{ x, y, e.size * 0.45 * math.sqrt(math.max(0.05, 1 - (u * 0.86) ^ 2 - 0.16 * (1 - u * u))) }
		end
		lid:Add(Shape.tube(bow, e.size * 0.045, { sides = 4, smooth = 1, colour = INK, soft = 180 }))
		out:Add(lid:Turn(-6, side * 14, 0), side * e.size * e.apart, e.y, 21.4)
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

Giant.Kinds = { "strong", "sleepy", "baker", "small" }
function Giant.coat(name: string): number
	return Kinds[name].coat
end

return Giant
