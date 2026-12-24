-- Who lives in the Lost Halls: socks, large and small, the shadow one of them throws, lamps that hum. All face +z.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Yellow = require(script.Parent.Parent.Yellow)

-- ─── A sock: 22 tall, stands on 0, the foot to its side (`side` 1 = right), the face on the leg ─────────────

-- colours: { wool, stripe, patch }. fine = it comes near the lens.
local function sock(side: number, colours: { number }, fine: boolean, happy: boolean?)
	return function(make)
		local Shape = make.Shape
		local wool, stripe, patch = colours[1], colours[2], colours[3]
		local body = Shape.tube(
			{
				{ 0, 18.6, 0 },
				{ 0, 14, 0 },
				{ -0.1, 7.6, 0 },
				{ 0.6, 3.9, 0 },
				{ 4.2, 2.9, 0 },
				{ 8.4, 2.75, 0 },
			},
			{ 3.5, 3.45, 3.4, 3.75, 3.1, 2.95, 2.75 },
			{ sides = if fine then 28 else 14, smooth = if fine then 6 else 3, colour = wool, soft = 180 }
		)
		-- Stripes: from each line upwards everything in the other colour, so that no band is left open.
		for i = 0, 5 do
			local from = 8.2 + i * 1.75 + (if i >= 2 then 5.2 else 0)
			if from < 19.6 then
				body:Split(function(_, y)
					return y - from
				end, function(_, _, _, _, _, _, old)
					return if i % 2 == 0 then stripe else wool or old
				end)
			end
		end
		-- Heel and toe.
		body:Split(function(x, y)
			return 3.9 - math.sqrt((x + 2.3) ^ 2 + (y - 1.7) ^ 2)
		end, function()
			return patch
		end)
		body:Split(function(x)
			return x - 8.3
		end, function()
			return patch
		end)
		Yellow.lit(body, { deep = 0.5, calm = 0.75 })
		local more = Shape.new()
		-- The cuff: ribs, and one looks into it from above.
		local count = if fine then 32 else 16
		local cuff = Shape.lathe({
			{ 3.35, 18.7 },
			{ 4.05, 18.8 },
			{ 4.25, 20 },
			{ 4.2, 21.6 },
			{ 3.8, 22.2 },
			{ 3.3, 21.7 },
			{ 3.1, 19.8 },
		}, {
			sides = count,
			open = true,
			colour = patch,
			wave = function(angle)
				return 1 + 0.03 * math.cos(angle * count / 2)
			end,
		}):Outward()
		more:Add(Yellow.lit(cuff, { deep = 0.5 }))
		more:Add(Yellow.disc(Shape, 6.6, 6.6, 0x6E1846, if fine then 20 else 12):Turn(-90, 0, 0), 0, 20.2, 0)
		-- Built with the foot to the right; the face is drawn on afterwards, the light falls the same way on both.
		if side < 0 then
			body:Mirror("x")
			more:Mirror("x")
		end
		Yellow.face(Shape, body, more, {
			size = 2.5,
			apart = 1.6,
			y = 14.3,
			iris = 0x3A8FD9,
			look = if happy then { -side * 1.1, 0.4 } else { side * 0.5, 0.3 },
			mouth = if happy then "sing" else "cat",
			wide = if happy then 1.7 else 1.5,
			low = 2.2,
			points = if fine then 32 else 14,
			cheeks = false,
			lift = 0.09,
		})
		for s = -1, 1, 2 do
			Yellow.on(
				body,
				Yellow.disc(Shape, 1.7, 1.05, 0xFFA3B8, if fine then 24 else 12),
				s * 2.15,
				12.2,
				more,
				0.09
			)
			-- Brows that ask.
			Yellow.on(
				body,
				Yellow.line(
					Shape,
					if happy
						then { { -0.7, -0.1 }, { 0, 0.2 }, { 0.7, -0.1 } }
						else { { -s * 0.75, 0.32 }, { s * 0.7, -0.3 } },
					0.36,
					0x7A1C4C
				),
				s * 1.75,
				16.7,
				more,
				0.16
			)
			-- Two arms of wool; the tips of its fingers touch, as one does who does not dare.
			more:Add(
				Yellow.lit(
					Shape.tube(
						{
							{ s * 3.1, 10.6, 0.8 },
							{ s * 4, 9.2, 2.6 },
							{ s * 2.5, 8.7, 4.6 },
							{ s * 0.95, 9.1, 5 },
						},
						{ 0.62, 0.58, 0.6 },
						{ sides = if fine then 10 else 6, smooth = if fine then 4 else 2, colour = patch }
					),
					{ deep = 0.5 }
				)
			)
			more:Add(
				Yellow.lit(
					Shape.ball(Vector3.new(1.6, 1.35, 1.35), if fine then 5 else 2):Paint(patch),
					{ deep = 0.5 }
				),
				s * 0.85,
				9.15,
				5
			)
		end
		return Yellow.with(make, body, more)
	end
end

local RASPBERRY = { 0xF0437A, 0xFFF1DC, 0xFFD23E }
local LAGOON = { 0x2FBFC4, 0xFFF6DA, 0xF0437A }
local VIOLET = { 0x9A5BE0, 0xFFD6F0, 0xFFB02E }

-- ─── The shadow on the wall: 90 tall, 96 wide, on 0. Horns, teeth, claws ───────────────────────────────────

local HALF = { -- one outline, the right half, from the foot up
	{ 0, -4 },
	{ 23, -4 },
	{ 20.5, 22 },
	{ 34, 23.5 },
	{ 43, 34 },
	{ 47, 48 },
	{ 51, 64 }, -- three claws, up
	{ 45, 59 },
	{ 44, 73 },
	{ 39.5, 63 },
	{ 34, 76 },
	{ 33, 58 },
	{ 37, 44 },
	{ 31, 33 },
	{ 19, 31 },
	{ 23, 42 },
	{ 22, 58 },
	{ 30, 72 }, -- a horn
	{ 27, 88 },
	{ 16, 73 },
	{ 9, 82 },
	{ 5, 73 },
	{ 0, 80 },
}
-- What it really is: a sock from the side, 22 high like the sock itself.
local MILD = {
	{ -4, 1.4 },
	{ -2.4, -0.4 },
	{ 0.5, -0.9 },
	{ 10, -0.6 },
	{ 12.4, 0.6 },
	{ 13.2, 2.8 },
	{ 12.2, 5 },
	{ 9.6, 6 },
	{ 6, 6.4 },
	{ 4, 7.8 },
	{ 3.2, 10.4 },
	{ 3.2, 17.4 },
	{ 5, 17.8 }, -- its cuff
	{ 5.2, 21.6 },
	{ -5.2, 21.6 },
	{ -5, 17.8 },
	{ -3.2, 17.4 },
	{ -3.3, 8 },
	{ -4.6, 4.6 },
}

-- A shadow is no board: the paper of the wall shows through it, and it lies flat.
local DARK, THROUGH = 0x8A3A1E, 0.18
local function shadow(make)
	local Shape = make.Shape
	local line = table.clone(HALF)
	for index = #HALF - 1, 2, -1 do
		table.insert(line, { -HALF[index][1], HALF[index][2] })
	end
	local dark = Shape.slab(line, 0.2, { colour = DARK })
	local holes = Shape.new() -- where the light comes through
	for s = -1, 1, 2 do
		holes:Add(
			Yellow.flat(
				Shape,
				{ { s * 4, 50 }, { s * 9, 48 }, { s * 17, 54 }, { s * 16, 60 }, { s * 11, 60 } },
				0xFFF3B0
			),
			0,
			0,
			0.5
		)
		for i = 0, 2 do -- teeth
			local x = 2.8 + i * 5.2
			holes:Add(
				Yellow.flat(
					Shape,
					{ { s * (x - 2.6), 41 }, { s * (x + 2.6), 41 }, { s * x, 32 + i * 1.5 } },
					0xFFF3B0
				),
				0,
				0,
				0.5
			)
		end
	end
	return {
		make.Craft.piece(dark:Calm(0.95), "Plaster", { tile = false, transparency = THROUGH }),
		make.Craft.piece(holes:Calm(0.95), "Plaster", { tile = false }),
	}
end
local function mild(side: number)
	return function(make)
		local line = {}
		for index, p in MILD do
			line[if side > 0 then index else #MILD + 1 - index] = { p[1] * side, p[2] }
		end
		local dark = make.Shape.slab(line, 0.05, { colour = DARK }):Calm(0.95)
		return { make.Craft.piece(dark, "Plaster", { tile = false, transparency = THROUGH }) }
	end
end

-- ─── A lamp that hums: a shade, a bulb with a sleepy face, a cord. 0 = the middle of the bulb ─────────────

local function lamp(make)
	local Shape = make.Shape
	local bulb = Shape.ball(17, 7)
		:Paint(function(_, y)
			return Shape.Colour.mix(0xFFE27A, 0xFFFBE0, math.clamp(0.55 - y * 0.06, 0, 1))
		end)
		:Calm(0.92)
	local more = Shape.new()
	local shade = Shape.lathe({
		{ 5, 14.5 },
		{ 7, 14.2 },
		{ 11, 9 },
		{ 15.5, 2.6, true },
		{ 14.6, 2.6, true },
		{ 9.5, 8.6 },
		{ 5, 11 },
	}, { sides = 26, smooth = 1, open = true, colour = Yellow.RED })
	more:Add(Yellow.lit(shade, { deep = 0.5 }))
	more:Add(
		Yellow.lit(
			Shape.lathe(
				{ { 5.2, 13 }, { 5.2, 16.5 }, { 2, 18.5 }, { 0, 18.6 } },
				{ sides = 14, colour = Yellow.CREAM }
			)
		)
	)
	more:Add(
		Shape.tube(
			{ { 0, 18, 0 }, { 0.8, 30, 0 }, { -0.6, 44, 0 } },
			0.6,
			{ sides = 5, smooth = 3, colour = Yellow.INK }
		)
	)
	Yellow.face(Shape, bulb, more, {
		size = 3.6,
		apart = 3.3,
		y = -0.6,
		eyes = "happy",
		mouth = "oh",
		wide = 1.9,
		low = 3.6,
		points = 24,
		cheek = 0xFFA76A,
		lift = 0.12,
	})
	return Yellow.with(make, bulb, more)
end

return Far.Recipes({
	["halls/sock_left"] = { landmark = true, make = sock(-1, RASPBERRY, true) },
	["halls/sock_right"] = { landmark = true, make = sock(1, RASPBERRY, true) },
	["halls/glad_left"] = { landmark = true, make = sock(-1, RASPBERRY, true, true) },
	["halls/glad_right"] = { landmark = true, make = sock(1, RASPBERRY, true, true) },
	["halls/sock_berry"] = sock(-1, RASPBERRY, false),
	["halls/sock_lagoon"] = sock(1, LAGOON, false),
	["halls/sock_violet"] = sock(-1, VIOLET, false),
	["halls/shadow"] = { landmark = true, make = shadow },
	["halls/mild_left"] = { landmark = true, make = mild(-1) },
	["halls/mild_right"] = { landmark = true, make = mild(1) },
	["halls/lamp"] = { landmark = true, make = lamp },
}, { "halls/lamp", "halls/sock_berry", "halls/sock_lagoon", "halls/sock_violet" })
