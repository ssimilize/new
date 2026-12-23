--!native
--[[
	Candle: the little lights of the set Candlelight (surge). They have faces, hop, go out and light each other again.

		Candle.body(kit, kind) -> thing       kind 1 cream wax, 2 plum with cream wax running down, 3 apricot. One stud high,
		                                      its foot at the origin, looking to -Z; its wick ends at Candle.WICK
		Candle.face(kit, mood, dark?) -> thing       "calm" "oh" "joy" "sad": lies on every body; dark = for the plum one
		Candle.flame(kit, turn, fine?) -> thing          a drawn flame, one stud high, its foot at the origin; turn = 1 or -1;
		                                      fine = one that will be large
		Candle.puff(kit) -> thing             the curl of smoke of a flame that has just gone out
		Candle.pool(kit) -> thing             the wax under her, one stud from its middle to its edge
]]

local Toon = require(script.Parent.Toon)

type Any = any
local V3 = Vector3.new
local sin, cos, rad = math.sin, math.cos, math.rad
local Brush = Toon.Brush

local Candle = { WICK = V3(0.02, 1.1, 0) }

local R = 0.33

-- Wax that has run down one side: a cap over the top and drops of different length, no two alike.
local function wax(
	w: Any,
	shape: Any,
	colour: number,
	r: number,
	top: number,
	drops: { { number } },
	thick: number,
	fine: boolean?
)
	local S = w.Shape
	shape:Add(S.lathe({
		{ 0, top + thick * 0.7 },
		{ r * 0.55, top + thick * 0.75 },
		{ r * 0.98, top + thick * 0.35 },
		{ r + thick * 0.75, top - thick * 0.9 },
		{ r * 0.96, top - thick * 2.2 },
		{ 0, top - thick * 2.2 },
	}, {
		sides = if fine then 30 else 12,
		smooth = if fine then 3 else 1,
		colour = colour,
		soft = 80,
		open = true,
	}))
	for _, d in drops do
		local a = rad(d[1])
		local out = r + thick * 0.12
		local x, z = sin(a) * out, -cos(a) * out
		local points = {
			{ x, top - thick, z },
			{ x * 1.02, top - d[2] * 0.6, z * 1.02 },
			{ x * 1.03, top - d[2], z * 1.03 },
		}
		if fine then
			shape:Add(S.tube(points, function(s: number): number
				return d[3] * (0.8 + 0.5 * s * s)
			end, { sides = 10, smooth = 3, colour = colour, soft = 80, cap = "round" }))
		else
			-- Small ones: four rings, the last one nearly shut.
			points[3][2] += d[3] * 0.3
			points[4] = { x * 0.99, top - d[2] - d[3] * 0.75, z * 0.99 }
			shape:Add(S.tube(points, function(s: number): number
				return d[3] * (if s > 0.95 then 0.4 else 0.85 + 0.4 * s)
			end, { sides = 5, smooth = 1, colour = colour, soft = 80, cap = "flat" }))
		end
	end
end
Candle.wax = wax

function Candle.body(kit: Any, kind: number): Any
	return Toon.thing(kit, "surge.candle" .. kind, function(w, c)
		local S = w.Shape
		local own = ({ c.second, c.main, c.tip })[kind]
		local shape = S.lathe({
			{ 0, 0 },
			{ R * 1.08, 0 },
			{ R * 1.16, 0.07 },
			{ R * 1.02, 0.2 },
			{ R * 0.98, 0.55 },
			{ R * 0.94, 0.86 },
			{ 0, 0.86 },
		}, { sides = 12, smooth = 1, colour = own, soft = 75 })
		local run = if kind == 1 then w.Colour.mix(c.second, c.accent, 0.3) else c.second
		-- In front it stops short: there is the face.
		wax(w, shape, run, R * 0.94, 0.95, {
			{ 42, 0.3, 0.08 },
			{ 92, 0.56, 0.09 },
			{ 180, 0.6, 0.095 },
			{ 280, 0.46, 0.09 },
			{ 338, 0.25, 0.08 },
		}, 0.07)
		local wick = S.tube({ { 0, 0.96, 0 }, { 0.01, 1.04, 0 }, { 0.04, 1.12, 0 } }, 0.03, {
			sides = 4,
			smooth = 1,
			colour = c.metal,
			soft = 90,
		})
		return shape:Add(wick)
	end, { line = 0.028, tones = { level = 0.02, depth = 0.85, shine = 0.7 } })
end

-- Drawn on a piece of a cylinder, so that a face stays a face from half a side.
function Candle.face(kit: Any, mood: string, plum: boolean?): Any
	return Toon.thing(kit, "surge.face." .. mood .. (if plum then "2" else ""), function(w, c)
		local card = Toon.card(w)
		local dark, white, rose = Toon.ink(c), 0xFFFFFF, w.Colour.mix(c.tip, 0xFF5A6E, 0.55)
		-- What is drawn as a line has to stand out from the wax it lies on.
		local line = if plum then w.Colour.mix(c.second, 0xFFFFFF, 0.3) else dark
		local y = 0.55
		for side = -1, 1, 2 do
			local x = side * 0.135
			if mood == "joy" then
				card:Line({ { x - 0.05, y - 0.012 }, { x, y + 0.045 }, { x + 0.05, y - 0.012 } }, 0.034, line)
			elseif mood == "sad" then
				card:Line({ { x - 0.05, y + 0.02 }, { x, y - 0.025 }, { x + 0.05, y + 0.02 } }, 0.032, line)
			else
				local big = if mood == "oh" then 1.25 else 1
				if plum then
					card:Fill(Brush.oval(x, y, 0.074 * big, 0.098 * big), line)
				end
				card:Fill(Brush.oval(x, y, 0.05 * big, 0.072 * big), dark)
				card:Fill(Brush.oval(x + 0.016, y + 0.026 * big, 0.018 * big, 0.022 * big), white)
			end
			card:Fill(Brush.oval(x + side * 0.075, y - 0.085, 0.045, 0.026), rose)
		end
		if mood == "joy" then
			card:Fill(
				Brush.smooth({
					{ -0.06, y - 0.055 },
					{ 0, y - 0.075 },
					{ 0.06, y - 0.055 },
					{ 0.035, y - 0.13 },
					{ -0.035, y - 0.13 },
				}, true, 4),
				dark
			)
			card:Fill(Brush.oval(0, y - 0.118, 0.026, 0.016), rose)
		elseif mood == "oh" then
			card:Fill(
				Brush.oval(0, y - 0.12, 0.032, 0.042),
				if plum then w.Colour.mix(c.main, dark, 0.7) else dark
			)
		elseif mood == "sad" then
			card:Line({ { -0.035, y - 0.12 }, { 0, y - 0.095 }, { 0.035, y - 0.12 } }, 0.026, line)
		else
			card:Line({ { -0.035, y - 0.075 }, { 0, y - 0.1 }, { 0.035, y - 0.075 } }, 0.026, line)
		end
		local shape = card.shape
		local r = R * 1.0 + 0.012
		shape:Warp(function(px, py, pz)
			local a = px / r
			local out = r - pz * 0.6
			return sin(a) * out, py, -cos(a) * out
		end)
		return shape
	end, { line = 0, tones = false })
end

function Candle.flame(kit: Any, turn: number, fine: boolean?): Any
	return Toon.thing(kit, "surge.flame" .. turn .. tostring(fine), function(w, c)
		local card = Toon.card(w)
		local mix = w.Colour.mix
		local steps = if fine then 9 else 4
		local path = Toon.flame(0.3 * turn, 1, 0.66, steps)
		card:Rim(path, 0.05, mix(c.tip, c.main, 0.75))
		card:Fill(path, mix(c.tip, 0xFF7A1E, 0.45))
		local function inner(share: number, low: number, colour: number)
			local small = Toon.flame(0.24 * turn, share, 0.66, steps)
			for i = 2, #small, 2 do
				small[i] += low
			end
			card:Up(0.01)
			card:Fill(small, colour)
		end
		inner(0.74, 0.05, mix(c.accent, c.glow, 0.5))
		inner(0.46, 0.08, mix(c.second, 0xFFFFFF, 0.5))
		return card.shape
	end, { line = 0, tones = false })
end

function Candle.puff(kit: Any): Any
	return Toon.thing(kit, "surge.puff", function(w, c)
		local card = Toon.card(w)
		local grey = w.Colour.mix(c.second, 0x8C7FA6, 0.45)
		local points = {
			{ 0, 0 },
			{ 0.09, 0.16 },
			{ -0.07, 0.34 },
			{ 0.08, 0.52 },
			{ 0.24, 0.62 },
			{ 0.3, 0.48 },
			{ 0.18, 0.44 },
		}
		card:Line(points, { 0.05, 0.11, 0.13, 0.13, 0.11, 0.09, 0.05 }, Toon.ink(c), 5)
		card:Line(points, { 0.01, 0.055, 0.075, 0.075, 0.06, 0.04, 0.01 }, grey, 5)
		return card.shape
	end, { line = 0, tones = false })
end

function Candle.pool(kit: Any): Any
	return Toon.thing(kit, "surge.pool", function(w, c)
		local function edge(angle: number): number
			return 1 + 0.07 * sin(angle * 5 + 0.6) + 0.05 * sin(angle * 8 + 2) + 0.03 * sin(angle * 3)
		end
		local rim = w.Colour.mix(c.tip, c.main, 0.55)
		local shape = w.Shape.lathe({ { 0, 0.03 }, { 1.035, 0.03 }, { 1.0, 0.031 } }, {
			sides = 36,
			smooth = 1,
			colour = rim,
			soft = 80,
			wave = edge,
		})
		shape:Add(w.Shape.lathe({ { 1.0, 0.03 }, { 0.97, 0.06 }, { 0.88, 0.075 }, { 0, 0.06 } }, {
			sides = 36,
			smooth = 1,
			colour = c.second,
			soft = 80,
			wave = edge,
		}))
		-- Two arcs of light and a darker ring: it is wet.
		local card = Toon.card(w)
		local shade = w.Colour.mix(c.second, c.tip, 0.38)
		for _, arc in
			{
				{ 20, 100, 0.8, 0.05, shade },
				{ 130, 250, 0.82, 0.05, shade },
				{ 262, 330, 0.8, 0.04, shade },
				{ 205, 240, 0.62, 0.05, 0xFFFFFF },
				{ 30, 52, 0.6, 0.045, 0xFFFFFF },
			}
		do
			local points = {}
			for i = 0, 5 do
				local a = rad(arc[1] + (arc[2] - arc[1]) * i / 5)
				points[i + 1] = { sin(a) * arc[3], cos(a) * arc[3] }
			end
			card:Line(points, { 0.01, arc[4], arc[4], arc[4], 0.01 }, arc[5], 3)
		end
		return shape, card.shape:Turn(90, 0, 0):Move(0, 0.082, 0)
	end, { line = 0, tones = false })
end

return Candle
