--!native
--[[
	OneMore: the scarf that grows (design/wild/NUMBERS 21.3): one hand for every fire in her longest row, up to fifty. It hangs on the
	knitted roll of neck/onemore, drags over the grass behind her, stands in the wind when she runs, and from twenty hands on its end
	goes round the neck of whoever stands beside her. One can count it from afar: every ten hands have a colour of their own (coral,
	sun, leaf, sky, plum), and the tenth of each is cream with a flame on it.

		hero:Effect(OneMore.of(hands, others?))      runs until it is stopped; again with another number when it has grown. others:
		                                             half as many pieces, without stitches, for heroes who are not herself
		It reads of the hero: her neck, her place, hero.Ground (riding: the ground under her monster) or hero.Floor, hero._wind; and, when somebody sets them,
			hero.Bodies = { { a, b, r } }            what it lies over: capsules in the world, for example the back she rides on
			hero.Necks = { { place = CFrame, r } }   necks near her, +Y up along them; it takes the nearest
		OneMore.hand(w, index, { last?, pair? }) -> shape      one hand of it, by itself: X across, -Z towards her
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Systems = ReplicatedStorage.Systems
local Figure = require(ReplicatedStorage.Packages.Wear.Figure)
local Long = require(script.Parent.Long)
local Toon = require(Systems.HeroFx.Build.Toon)

type Any = any
local V = Vector3.new
local sin, abs, min, max, floor, clamp = math.sin, math.abs, math.min, math.max, math.floor, math.clamp

local HAND, WIDE, OVER = 0.3, 0.46, 0.045
local MOST = 50
local WAIST = Figure.INDEX.waist
local INK = 0x2A1B3D
local CREAM = 0xFFF3DC
-- { wool, stitches, seam, the wool of every second hand } of each ten.
local TENS = {
	{ 0xF2674B, 0xFF9A7A, 0xA83440, 0xE05B48 },
	{ 0xF9B934, 0xFFDC74, 0xC0761E, 0xEBA92F },
	{ 0x55B96A, 0x8ADB92, 0x2B7F52, 0x4BAB64 },
	{ 0x3FA7E0, 0x82CFF6, 0x22659F, 0x3897D0 },
	{ 0x9A63D6, 0xC79BF2, 0x5F3596, 0x8C58C7 },
}
-- Where it comes out of the roll (Build/Scarf: the first of its paths), in the bind pose.
local FROM, OUT = V(-0.3, 2.99, 0.54), V(-0.5, -0.12, 0.86).Unit

local OneMore = {}

local function wool(index: number): (number, number, number, boolean)
	local ten = TENS[clamp((index - 1) // 10 + 1, 1, #TENS)]
	if index % 10 == 0 then
		return CREAM, ten[1], ten[3], true
	end
	-- Every second hand a little darker: so one can count them.
	return ten[if index % 2 == 0 then 4 else 1], ten[2], ten[3], false
end

function OneMore.hand(w: Any, index: number, o: Any?): Any
	local own: Any = o or {}
	local shape = w.Shape.new()
	local hands = if own.pair then 2 else 1
	local long = HAND * hands
	local owner = shape:Part("ball")
	local half, inner = WIDE / 2, WIDE / 2 - 0.03
	local across = { { -half, 0.016 }, { -inner, 0.034 }, { 0, 0.056 }, { inner, 0.034 }, { half, 0.016 } }
	-- Along: each hand is a small cushion, thin at its seams.
	local along = {}
	for k = 0, hands - 1 do
		local z = -long / 2 + k * HAND
		table.insert(along, { z - (if k == 0 then OVER / 2 else 0), 0.62 })
		table.insert(along, { z + HAND / 2, 1 })
	end
	table.insert(along, { long / 2 + OVER / 2, 0.62 })
	local ids = {}
	for s = 1, 2 do
		ids[s] = {}
		for i, a in along do
			ids[s][i] = {}
			for j, b in across do
				ids[s][i][j] = shape:Vertex(b[1], b[2] * a[2] * (if s == 1 then 1 else -1), a[1])
			end
		end
	end
	local rows, cols = #along, #across
	for s = 1, 2 do
		for i = 1, rows - 1 do
			local cloth = wool(index + (i - 1) // 2)
			for j = 1, cols - 1 do
				local colour = if j == 1 or j == cols - 1 then INK else cloth
				local a, b, c, d = ids[s][i][j], ids[s][i][j + 1], ids[s][i + 1][j + 1], ids[s][i + 1][j]
				if s == 1 then
					shape:Quad(a, d, c, b, colour, -1, owner)
				else
					shape:Quad(a, b, c, d, colour, -1, owner)
				end
			end
		end
	end
	for i = 1, rows - 1 do
		shape:Quad(ids[1][i][1], ids[2][i][1], ids[2][i + 1][1], ids[1][i + 1][1], INK, -1, owner)
		shape:Quad(ids[1][i][cols], ids[1][i + 1][cols], ids[2][i + 1][cols], ids[2][i][cols], INK, -1, owner)
	end
	for j = 1, cols - 1 do
		shape:Quad(ids[1][1][j], ids[1][1][j + 1], ids[2][1][j + 1], ids[2][1][j], INK, -1, owner)
		shape:Quad(ids[1][rows][j], ids[2][rows][j], ids[2][rows][j + 1], ids[1][rows][j + 1], INK, -1, owner)
	end
	shape:Touch()

	-- How high the cushion is there.
	local function high(x: number, z: number): number
		local t = 1 - abs(((z + long / 2) / HAND) % 1 - 0.5) * 2
		local s = clamp(abs(x) / inner, 0, 1)
		return (0.056 + (0.034 - 0.056) * s) * (0.62 + 0.38 * clamp(t, 0, 1)) + 0.006
	end
	local function draw(points: { { number } }, colour: number)
		for s = -1, 1, 2 do
			local list = {}
			for i, p in points do
				list[i] = shape:Vertex(p[1] * s, high(p[1], p[2]) * s, p[2])
			end
			for i = 2, #list - 1 do
				shape:Triangle(list[1], list[i], list[i + 1], colour, -1, owner)
			end
		end
	end
	local cloth, light, seam, tenth = wool(index)
	if own.pair then
		for k = 0, 1 do
			local _, _, dark, cream = wool(index + k)
			if cream then
				local z = -long / 2 + (k + 0.5) * HAND
				draw({ { 0, z - 0.1 }, { -0.09, z + 0.03 }, { 0, z + 0.1 }, { 0.09, z + 0.03 } }, dark)
			end
		end
		return shape
	end
	if tenth then
		-- The flame: its tip towards her.
		draw({
			{ 0.01, -0.125 },
			{ -0.045, -0.055 },
			{ -0.1, 0.03 },
			{ -0.075, 0.095 },
			{ 0, 0.12 },
			{ 0.075, 0.095 },
			{ 0.1, 0.02 },
			{ 0.055, -0.02 },
		}, light)
	else
		-- Knitted: three columns of V, each stroke thick above and pointed below.
		for column = -1, 1 do
			local x = column * 0.125
			for row = 0, 1 do
				local z = -0.115 + row * 0.12
				draw({ { x, z + 0.105 }, { x - 0.052, z - 0.012 }, { x - 0.024, z - 0.022 } }, light)
				draw({ { x, z + 0.105 }, { x + 0.024, z - 0.022 }, { x + 0.052, z - 0.012 } }, light)
			end
		end
	end
	draw({
		{ -inner, HAND / 2 - 0.012 },
		{ -inner, HAND / 2 + 0.012 },
		{ inner, HAND / 2 + 0.012 },
		{ inner, HAND / 2 - 0.012 },
	}, seam)
	if own.last then
		-- The fringe: five ends of wool, no two as long.
		for i = -2, 2 do
			local x, size = i * 0.095, 0.17 + 0.035 * sin(i * 2.3 + 1)
			for n, one in
				{
					{ 0.05, 0.02, INK, size + 0.03 },
					{ 0.029, 0.03, if i % 2 == 0 then cloth else light, size },
				}
			do
				local z = HAND / 2 + OVER / 2 - 0.02
				local top, low = shape:Vertex(x, one[2], z), shape:Vertex(x, -one[2], z)
				local left, right =
					shape:Vertex(x - one[1], 0, z + 0.03), shape:Vertex(x + one[1], 0, z + 0.03)
				local tip = shape:Vertex(x + 0.01 * i, 0.004 * n, z + one[4])
				shape:Triangle(top, left, tip, one[3], -1, owner)
				shape:Triangle(top, tip, right, one[3], -1, owner)
				shape:Triangle(low, tip, left, one[3], -1, owner)
				shape:Triangle(low, right, tip, one[3], -1, owner)
			end
		end
	end
	return shape:Touch()
end

local made: { [string]: Any } = {}

function OneMore.of(hands: number, others: boolean?): Any
	hands = clamp(floor(hands), 1, MOST)
	local key = hands .. (if others then " far" else "")
	if made[key] then
		return made[key]
	end
	local each = if others then 2 else 1
	local many = math.ceil(hands / each)
	local piece = {
		id = "onemore",
		slot = "row",
		budget = { particles = 0, parts = many, lights = 0 },
	}
	function piece.start(kit: Any): Any
		local state: Any = { kit = kit, things = {}, long = Long.new(many, HAND * each), ground = nil }
		for i = 1, many do
			local index, last = (i - 1) * each + 1, i == many
			state.things[i] = Toon.thing(
				kit,
				string.format("onemore.%d%s%s", index, if last then "e" else "", if others then "p" else ""),
				function(w)
					return OneMore.hand(w, index, { last = last, pair = others })
				end,
				{ line = 0, tones = false }
			)
		end
		return state
	end
	function piece.step(state: Any, dt: number)
		local kit = state.kit
		local hero = kit.hero
		local body = kit:Frame({ bone = WAIST, at = Vector3.zero })
		local anchor = body * FROM
		local feet, neck = hero:Feet().Position, hero:At("neck").Position
		local up = body.UpVector
		-- Where nobody knows the ground (she flies) there is none.
		local ground = hero.Ground or hero.Floor -- (riding, Ground is what is under her monster)
		if ground then
			state.ground = ground
		elseif state.ground and feet.Y > state.ground + 6 then
			state.ground = nil
		end
		local bodies = { { a = neck - up * 2.75, b = neck, r = 0.6 } }
		for _, one in hero.Bodies or {} do
			table.insert(bodies, one)
		end
		local nearest, best = nil, 6
		for _, one in hero.Necks or {} do
			local far = (one.place.Position - anchor).Magnitude
			if far < best then
				nearest, best = one, far
			end
		end
		local air = hero._wind or Vector3.zero
		state.long:Step(dt, {
			anchor = anchor,
			out = body:VectorToWorldSpace(OUT),
			floor = state.ground or feet.Y - 1000,
			-- Never quite still air: its end always lives a little.
			air = air + V(0.5 * sin(kit.time * 0.9), 0, 0.5 * sin(kit.time * 0.7 + 1)),
			bodies = bodies,
			neck = nearest,
		})
		-- New hands come out of the roll; when it ends they go back in.
		local much = clamp(kit.strength, 0, 1)
		for i, frame in state.long:Frames() do
			state.things[i]:Put(
				frame,
				if much < 0.99 then max(min(much * 1.4 - 0.4 * i / many, 1), 0) else nil
			)
		end
	end
	made[key] = piece
	return piece
end

return OneMore
