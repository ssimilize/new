--[[
	What Film City is wound on: a reel of 340 studs. Drawn flat, its upper side to +y, 132 from the middle to the rim; the place
	makes it 2.6 times as large (client/Reel.luau). Five holes. The one at +z is the way: a countdown is stretched over it. In the
	two beside it roll eyes. On its rim the film runs, and on the film ride those who live here.
]]
local Cel = require(script.Parent.Parent.Cel)

local TAU = 2 * math.pi
local RIM, HOLE, WIDE = 132, 82, 30 -- also in client/Reel
local THICK = 3

-- From the middle of a hole outwards to the edge of its fifth of the wheel, in its own frame (+y away from the hub).
local function reach(turn: number): number
	local dx, dy = math.sin(turn), math.cos(turn)
	local r = WIDE
	while r < 200 do
		local x, y = dx * r, HOLE + dy * r
		if math.sqrt(x * x + y * y) > RIM or math.abs(math.atan2(x, y)) > math.pi / 5 or y < 4 then
			break
		end
		r += 0.5
	end
	return r
end

-- A digit of the countdown, about 34 tall, flat, facing +z.
local DIGITS = {
	{ { -7, 9, 0 }, { 0, 16, 0 }, { 0, 0, 0 }, { 0, -16, 0 } },
	{
		{ -9, 9, 0 },
		{ -5, 15.6, 0 },
		{ 4, 15.6, 0 },
		{ 9, 9, 0 },
		{ 6, 1, 0 },
		{ -9, -15, 0 },
		{ 0, -15, 0 },
		{ 10, -15, 0 },
	},
	{
		{ -8, 12, 0 },
		{ 0, 16, 0 },
		{ 8, 10, 0 },
		{ 5, 2, 0 },
		{ -1, 1, 0 },
		{ 6, -1, 0 },
		{ 10, -8, 0 },
		{ 2, -16, 0 },
		{ -9, -12, 0 },
	},
}

local function leader(number: number)
	return {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local paper = Shape.lathe(
				{ { 0, 0.5 }, { WIDE + 1, 0.5 }, { WIDE + 1, -0.5 }, { 0, -0.5 } },
				{ sides = 30, colour = Cel.PAPER }
			):Turn(90, 0, 0)
			-- The hand of the clock has wiped its share.
			paper:Paint(function(x, y)
				local a = (math.atan2(x, y) / TAU) % 1
				return if a < (3.5 - number) / 3.5 then 0xB9B2A4 else Cel.PAPER
			end)
			local lines = Shape.new()
			for _, r in { 26, 22 } do
				lines:Add(Shape.tube(
					Cel.ring(26, function()
						return r
					end),
					0.5,
					{ closed = true, smooth = 1, sides = 3, colour = Cel.INK }
				))
			end
			for turn = 0, 90, 90 do
				lines:Add(
					Shape.tube(
						{ { -WIDE, 0, 0 }, { WIDE, 0, 0 } },
						0.4,
						{ sides = 4, cap = "flat", colour = Cel.INK }
					)
						:Turn(0, 0, turn)
				)
			end
			lines:Add(
				Shape.tube(DIGITS[number], 3.4, { sides = 4, smooth = 2, cap = "round", colour = Cel.INK })
			)
			-- Flat, and so high that the digit of the other side does not come through.
			lines:Scale(1, 1, 0.35)
			paper:Add(lines:Calm(1):Minor(), 0, 0, 1.6)
			-- The same from behind, or it would be read in a mirror.
			local back = lines:Clone():Turn(0, 180, 0)
			paper:Add(back, 0, 0, -1.6)
			return { make.Craft.piece(paper:Calm(0.9), "SmoothPlastic", { light = true }) }
		end,
	}
end

return {
	["film/reel"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local wheel = Shape.new()
			for i = 0, 4 do
				local part = Shape.sheet(1, 1, {
					cells = { 30, 2 },
					thick = THICK,
					colour = Cel.DARK,
					at = function(u, v)
						local turn = u * TAU
						local r = WIDE + (reach(turn) - WIDE) * v
						return math.sin(turn) * r, 0, HOLE + math.cos(turn) * r
					end,
				}):Outward()
				wheel:Add(part:Turn(0, i * 72, 0))
			end
			-- Ribs between the fifths, a ring around every hole, a double rim, a hub.
			for i = 0, 4 do
				local a = (i + 0.5) / 5 * TAU
				wheel:Add(Shape.tube({
					{ math.sin(a) * 30, 0, math.cos(a) * 30 },
					{ math.sin(a) * 78, 1.5, math.cos(a) * 78 },
					{ math.sin(a) * 128, 0, math.cos(a) * 128 },
				}, 5.4, { sides = 6, smooth = 1, cap = "flat", colour = Cel.BLACK, soft = 180 }))
				local b = i / 5 * TAU
				local ring = Shape.tube(
					Cel.ring(24, function()
						return WIDE + 1
					end),
					3,
					{ closed = true, smooth = 1, sides = 4, colour = Cel.PALE, soft = 180 }
				):Turn(90, 0, 0)
				wheel:Add(ring, math.sin(b) * HOLE, 0, math.cos(b) * HOLE)
			end
			-- It is a face: the hole that counts is its mouth, the two beside it are its eyes, with brows and lashes above and below.
			for side = -1, 1, 2 do
				local b = side * TAU / 5
				local brow = Shape.new()
				local bow = {}
				for i = -3, 3 do
					local t = i / 3
					bow[i + 4] = { t * 33, 0, -(WIDE + 15) - 8 * (1 - t * t) - side * t * 3 }
				end
				brow:Add(Shape.tube(bow, function(t)
					return 1.6 + 4 * math.sin(math.clamp(t, 0, 1) * math.pi)
				end, { sides = 6, smooth = 1, cap = "round", colour = Cel.PALE, soft = 180 }))
				for i = -1, 1 do
					local turn = math.rad(i * 26 + side * 8)
					local dx, dz = math.sin(turn), -math.cos(turn)
					brow:Add(Shape.tube({
						{ dx * (WIDE + 2), 0, dz * (WIDE + 2) },
						{ dx * (WIDE + 11) + i * 2, 0, dz * (WIDE + 11) },
					}, function(t)
						return 2.4 * (1 - t) + 0.4
					end, { sides = 5, smooth = 1, colour = Cel.INK, soft = 180 }))
				end
				for up = -1, 1, 2 do
					wheel:Add(brow:Clone(), math.sin(b) * HOLE, up * (THICK / 2 + 1.5), math.cos(b) * HOLE)
				end
			end
			for _, one in { { RIM + 1, 0, 5, Cel.PALE }, { 112, 2, 1.6, Cel.MID } } do
				wheel:Add(
					Shape.tube(
						Cel.ring(44, function()
							return one[1]
						end),
						one[3],
						{ closed = true, smooth = 1, sides = 5, colour = one[4], soft = 180 }
					):Turn(90, 0, 0),
					0,
					one[2],
					0
				)
			end
			for side = -1, 1, 2 do
				wheel:Add(
					Shape.lathe(
						{ { 0, 9 }, { 22, 8 }, { 32, 5 }, { 40, 0 }, { 0, 0 } },
						{ sides = 24, colour = Cel.BLACK, soft = 60 }
					):Turn(if side < 0 then 180 else 0, 0, 0)
				)
			end
			-- No line of ink around it: it is so large that its own rims are the lines.
			wheel:Shade({ top = 0.1, bottom = 0, hollow = 0.5, contact = 0.4, edge = 0.1, fall = 0 })
			return { make.Craft.piece(wheel, "SmoothPlastic", { reflectance = 0.05 }) }
		end,
	},

	-- An eye that rolls in a hole: a ball of 58, its pupil at +z.
	["film/eyeball"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local ball = Shape.ball(58, 5):Paint(0xF6F0E2):Soft(180)
			local eye = Shape.new()
			local ink = Shape.Colour.of(Cel.INK)
			local before
			local R = 29.8
			for i = 0, 18 do
				local at = math.rad(64 + i / 18 * 308)
				local now = {}
				for k = 0, 3 do
					local off = k / 3 * 0.62
					local s = math.sin(off)
					local x, y = math.cos(at) * s * R * 0.84, math.sin(at) * s * R * 1.1
					now[k] = eye:Vertex(x, y, math.sqrt(R * R - x * x - y * y))
				end
				if before then
					eye:Triangle(before[0], before[1], now[1], ink, -1, 0)
					for k = 2, 3 do
						eye:Triangle(before[k - 1], before[k], now[k], ink, -1, 0)
						eye:Triangle(before[k - 1], now[k], now[k - 1], ink, -1, 0)
					end
				end
				before = now
			end
			ball:Add(eye:Calm(0.9):Minor())
			return {
				make.Craft.piece(
					ball:Shade():Calm(0.4),
					"SmoothPlastic",
					{ reflectance = 0.06, light = true }
				),
			}
		end,
	},
	-- The same, shut: a lid all over, and lashes.
	["film/eyeball_shut"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local ball = Shape.ball(59, 3):Paint(Cel.MID)
			local extra = Shape.new()
			local points = {}
			for i = 0, 8 do
				local a = math.rad(-70 + i / 8 * 140)
				points[i + 1] = { math.sin(a) * 29.5, -5, math.cos(a) * 29.5 }
			end
			extra:Add(
				Shape.tube(
					points,
					1.6,
					{ sides = 5, smooth = 1, cap = "round", colour = Cel.INK, soft = 180 }
				)
			)
			for i = -2, 2 do
				local a = math.rad(i * 26)
				extra:Add(Shape.tube({
					{ math.sin(a) * 30, -5, math.cos(a) * 30 },
					{ math.sin(a) * 36, -9, math.cos(a) * 36 },
					{ math.sin(a) * 40, -8, math.cos(a) * 40 },
				}, function(t)
					return 1.6 * (1 - t) + 0.3
				end, { sides = 4, smooth = 1, cap = "flat", colour = Cel.INK }))
			end
			return Cel.done(make, ball, { unit = 58, rim = 0.9, shine = true }, extra:Calm(0.9):Minor())
		end,
	},

	["film/lead_1"] = leader(1),
	["film/lead_2"] = leader(2),
	["film/lead_3"] = leader(3),

	-- What is left when somebody has gone through: rags all around.
	["film/lead_torn"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local rags = Shape.new()
			for i = 0, 11 do
				local a = i / 12 * TAU
				local long = 9 + 6 * ((i * 5) % 7) / 6
				local rag = Shape.sheet(1, 1, {
					cells = { 2, 5 },
					thick = 0.5,
					colour = if i % 4 == 1 then 0xB9B2A4 else Cel.PAPER,
					at = function(u, v)
						local wide = 8.6 * (1 - v ^ 1.6 * 0.94)
						return (u - 0.5) * 2 * wide, -v * long, 7 * math.sin(v * 2.4 + i) * v
					end,
				}):Outward()
				rags:Add(
					rag:Turn(0, 0, -math.deg(a)),
					math.sin(a) * (WIDE + 0.6),
					math.cos(a) * (WIDE + 0.6),
					0
				)
			end
			return { make.Craft.piece(rags:Shade():Calm(0.6), "SmoothPlastic", { light = true }) }
		end,
	},

	-- An eighth of the film that runs around the rim: black, pictures in it, holes on both sides.
	["film/strip"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			local function band(from, to, a0, a1, y, colour, cells)
				out:Add(Shape.sheet(1, 1, {
					cells = { cells, 1 },
					thick = 0.8,
					colour = colour,
					at = function(u, v)
						local a, r = a0 + (a1 - a0) * u, from + (to - from) * v
						return math.sin(a) * r, y, math.cos(a) * r
					end,
				}):Outward())
			end
			local all = TAU / 8
			band(113, 131, -all / 2, all / 2, 6, Cel.INK, 8)
			for k = 0, 3 do
				local a = ((k + 0.5) / 4 - 0.5) * all
				band(
					116.6,
					127.4,
					a - all * 0.105,
					a + all * 0.105,
					6.6,
					if k % 2 == 0 then Cel.PAPER else 0xC9C1B0,
					2
				)
				for h = -1, 1 do
					local b = a + h * all / 12
					for _, r in { 114, 128.6 } do
						band(r, r + 1.5, b - 0.012, b + 0.012, 6.6, Cel.PAPER, 1)
					end
				end
			end
			return { make.Craft.piece(out:Calm(0.7), "SmoothPlastic", { reflectance = 0.04, light = true }) }
		end,
	},
}
