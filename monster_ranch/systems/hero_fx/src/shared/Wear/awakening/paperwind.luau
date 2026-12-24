--!native
--[[
	Thousand Folds. A page is laid over the picture and turned, and she stands on an empty one: a land that is only drawn, and
	flat. She claps, and it stands up, row behind row, as in a pop-up book, still without a colour. She throws one sheet into the
	air; it folds itself once, twice, holds its breath, and is a crane as large as a house, and with him comes the colour, into
	everything. She rides on him, the book shuts, and is folded away.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Paper = require(Build.Paper)
local Room = require(Build.Room)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, clamp = math.sin, math.cos, math.rad, math.clamp
local at, soft, out, into, pop, hop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop, Ease.hop
local Brush = Toon.Brush
local FLAT = { line = 0, tones = false }

local HALL, CLAP, THROW, ONCE, TWICE, HOLD = 0.34, 1.0, 2.0, 2.5, 2.95, 3.3
local BORN, NAME, RIDE, SHUT, DAY = 3.8, 4.4, 5.55, 6.72, 6.95

-- When each row stands up, how far away it is.
local ROWS = {
	{ name = "houses", from = 1.05, z = -7.5 },
	{ name = "hills", from = 1.2, z = -14 },
	{ name = "peaks", from = 1.36, z = -22 },
	{ name = "waves", from = 1.5, z = 4.6 },
}

-- ─── What is drawn ───────────────────────────────────────────────────────────────────

-- Before she wakes everything is paper: light colours become white paper, dark ones paper in the shade.
local function painter(w: any, blank: boolean): (number) -> number
	local mix = w.Colour.mix
	return function(colour)
		if not blank then
			return colour
		end
		local light = (0.3 * (colour // 65536 % 256) + 0.59 * (colour // 256 % 256) + 0.11 * (colour % 256))
			/ 255
		return mix(0xCFC5AE, 0xF7F2E4, light)
	end
end

local function sky(kit: any, blank: boolean): any
	return Toon.thing(kit, "paperwind.sky" .. tostring(blank), function(w, c)
		local mix, p = w.Colour.mix, painter(w, blank)
		local room = Room.new(w, { far = 44, sides = 40 })
		local low, middle, high =
			mix(c.tip, 0xFFF1C8, 0.5), mix(c.tip, 0x2FA8A0, 0.5), mix(c.second, 0x1C6B78, 0.55)
		-- Bands of paper, one glued over the other: every edge is hard.
		room:Wall({
			{ -30, p(low) },
			{ 9, p(low) },
			{ 9, p(mix(low, middle, 0.45)) },
			{ 19, p(mix(low, middle, 0.45)) },
			{ 19, p(middle) },
			{ 32, p(middle) },
			{ 32, p(mix(middle, high, 0.55)) },
			{ 50, p(mix(middle, high, 0.55)) },
			{ 50, p(high) },
			{ 90, p(high) },
		})
		-- The two pages she stands on, higher towards the middle, and the table round them.
		local shape, owner = room.shape, room.owner
		local function strip(
			x1: number,
			y1: number,
			x2: number,
			y2: number,
			z1: number,
			z2: number,
			colour: number
		)
			local a, b = shape:Vertex(x1, y1, z1), shape:Vertex(x2, y2, z1)
			local d, e = shape:Vertex(x2, y2, z2), shape:Vertex(x1, y1, z2)
			for _, f in { { a, b, d }, { a, d, e }, { a, d, b }, { a, e, d } } do
				shape:Triangle(f[1], f[2], f[3], colour, -1, owner)
			end
		end
		local page, shade = p(mix(c.main, 0xFFF6DC, 0.6)), p(mix(c.tip, 0xFFF6DC, 0.45))
		for side = -1, 1, 2 do
			local rows = { { 0, -0.7 }, { 0.5, -0.12 }, { 1.6, 0.02 }, { 13, 0.02 }, { 30, -0.5 } }
			for i = 1, #rows - 1 do
				local a, b = rows[i], rows[i + 1]
				strip(a[1] * side, a[2], b[1] * side, b[2], -12, 30, if i < 3 then shade else page)
			end
			-- The edges of all the pages below, and the cover.
			strip(30 * side, -0.5, 30.6 * side, -2.4, -12, 30, shade)
			strip(1 * side, -2.4, 33 * side, -2.5, -14, 32, p(c.accent))
			for i = 0, 4 do
				strip(
					(0.8 + i * 5.8) * side,
					-0.55 - i * 0.4,
					(0.8 + (i + 1) * 5.8) * side,
					-0.95 - i * 0.4,
					-12.05,
					-12.05,
					shade
				)
			end
		end
		room.up = -2.7
		room:Floor({ { 0, p(c.second) }, { 44, p(c.second) } })
		return room.shape
	end, Room.PLAIN)
end

local function house(
	card: any,
	p: any,
	ink: number,
	x: number,
	k: number,
	wall: number,
	roof: number,
	light: number,
	floors: number
)
	local y = 0
	for i = 1, floors do
		local wide = (3.2 - i * 0.55) * k
		local tall = 2.5 * k
		local body = { x - wide, y, x + wide, y, x + wide, y + tall, x - wide, y + tall }
		card:Rim(body, 0.13, ink)
		card:Fill(body, p(wall))
		if i == 1 then
			card:Fill(
				{ x - 0.8 * k, y, x + 0.8 * k, y, x + 0.8 * k, y + 1.8 * k, x - 0.8 * k, y + 1.8 * k },
				p(light)
			)
			card:Line({ { x, y }, { x, y + 1.8 * k } }, 0.1, ink)
		end
		for side = -1, 1, 2 do
			local u = x + side * wide * 0.66
			card:Fill({
				u - 0.42 * k,
				y + 0.9 * k,
				u + 0.42 * k,
				y + 0.9 * k,
				u + 0.42 * k,
				y + 1.8 * k,
				u - 0.42 * k,
				y + 1.8 * k,
			}, p(light))
		end
		y += tall
		-- A roof that turns up at its ends.
		local w2, h = wide + 1.35 * k, 1.75 * k
		local eave = Brush.smooth({
			{ x - w2, y + 0.42 * k },
			{ x - wide, y - 0.28 * k },
			{ x, y - 0.36 * k },
			{ x + wide, y - 0.28 * k },
			{ x + w2, y + 0.42 * k },
			{ x + wide * 0.72, y + h * 0.62 },
			{ x + wide * 0.42, y + h },
			{ x - wide * 0.42, y + h },
			{ x - wide * 0.72, y + h * 0.62 },
		}, true, 4)
		card:Rim(eave, 0.13, ink)
		card:Fill(eave, p(roof))
		for n = -2, 2 do
			card:Line(
				{ { x + n * wide * 0.17, y + h * 0.92 }, { x + n * wide * 0.42, y - 0.12 * k } },
				{ 0.05, 0.12 },
				ink
			)
		end
		y += h * 0.86
	end
end

local DRAW: { [string]: (any, any, any, number, any) -> () } = {
	houses = function(card, c, p, ink, mix)
		house(
			card,
			p,
			ink,
			-11.5,
			1.35,
			mix(c.main, 0xFFF1D0, 0.4),
			c.accent,
			mix(c.metal, 0xFFFFFF, 0.35),
			3
		)
		house(
			card,
			p,
			ink,
			10.4,
			1.25,
			mix(c.main, 0xFFF1D0, 0.4),
			mix(c.second, c.tip, 0.35),
			mix(c.metal, 0xFFFFFF, 0.35),
			2
		)
		house(card, p, ink, 17.5, 0.95, mix(c.main, 0xFFF1D0, 0.4), c.accent, mix(c.metal, 0xFFFFFF, 0.35), 1)
		-- Round trees on sticks.
		for i, r in { { -5.6, 1.0 }, { 5.4, 0.85 }, { -17.6, 1.2 }, { 14.1, 0.7 } } do
			local x, k = r[1], r[2]
			card:Line({ { x, 0 }, { x, 2.6 * k } }, 0.42, ink)
			local crown = Brush.oval(x, 3.7 * k, 1.65 * k, 1.75 * k)
			card:Rim(crown, 0.13, ink)
			card:Fill(crown, p(if i % 2 == 0 then mix(c.accent, 0xFFC2B8, 0.55) else c.tip))
			card:Fill(
				Brush.oval(x - 0.4 * k, 4.1 * k, 0.85 * k, 0.8 * k),
				p(if i % 2 == 0 then mix(c.accent, 0xFFFFFF, 0.62) else mix(c.tip, 0xFFFFFF, 0.4))
			)
		end
	end,
	hills = function(card, c, p, ink, mix)
		for layer = 1, 2 do
			local points = {}
			for i = 0, 16 do
				local x = -34 + i * 4.25
				table.insert(
					points,
					{ x, (if layer == 1 then 6.2 else 3.4) + 2.1 * sin(i * 1.9 + layer * 2) + 0.012 * x * x }
				)
			end
			table.insert(points, { 34, -0.5 })
			table.insert(points, { -34, -0.5 })
			local hill = Brush.smooth(points, true, 4)
			card:Rim(hill, 0.17, ink)
			card:Fill(hill, p(if layer == 1 then mix(c.second, c.tip, 0.45) else mix(c.tip, c.second, 0.12)))
			-- Pines, three triangles each.
			for i = 0, 8 do
				local x = -31 + i * 7.6 + layer * 2.3
				if math.abs(x) < 4 then
					continue
				end
				local foot, k = (if layer == 1 then 6.4 else 3.6) + 0.012 * x * x, 0.8 + 0.3 * sin(i * 3.1)
				for n = 0, 2 do
					local y, wide = foot + n * 1.15 * k, (1.5 - n * 0.36) * k
					local tri = { x - wide, y, x + wide, y, x, y + 1.9 * k }
					card:Rim(tri, 0.1, ink)
					card:Fill(tri, p(if layer == 1 then c.second else mix(c.second, c.tip, 0.3)))
				end
			end
		end
	end,
	peaks = function(card, c, p, ink, mix)
		for i, r in { { -21, 19, 15 }, { 22, 16, 14 }, { -2, 13, 13 }, { 36, 12, 11 }, { -37, 13, 12 } } do
			local x, tall, wide = r[1], r[2], r[3]
			local tri = { x - wide, -0.5, x + wide, -0.5, x + 1.2, tall, x - 0.8, tall }
			card:Rim(tri, 0.2, ink)
			card:Fill(tri, p(mix(c.second, 0x4C8FA0, 0.45 + 0.1 * (i % 3))))
			card:Fill({ x + 0.2, -0.5, x + wide, -0.5, x + 1.2, tall }, p(mix(c.second, 0x2C6678, 0.4)))
			local s = 0.36
			card:Fill({
				x + 1.2,
				tall,
				x - 0.8,
				tall,
				x - 0.8 - (wide - 0.8) * s,
				tall * (1 - s),
				x - wide * 0.18,
				tall * (1 - s * 0.62),
				x + 0.1,
				tall * (1 - s * 1.2),
				x + wide * 0.2,
				tall * (1 - s * 0.66),
				x + 1.2 + (wide - 1.2) * s,
				tall * (1 - s),
			}, p(mix(c.main, 0xFFFFFF, 0.5)))
		end
	end,
	waves = function(card, c, p, ink, mix)
		-- Fish-scale water, left and right of her; the middle stays free.
		for side = -1, 1, 2 do
			for row = 1, 0, -1 do
				for i = 0, 5 do
					local x, y = side * (5.4 + i * 2.1 + row * 1.05), row * 0.75 - 0.35
					for n, r in { 1.22, 1.08, 0.78, 0.48, 0.2 } do
						local colour = ({
							ink,
							mix(c.main, 0xFFFFFF, 0.6),
							mix(c.tip, 0x3FB8C0, 0.45),
							mix(c.main, 0xFFFFFF, 0.6),
							mix(c.tip, 0x3FB8C0, 0.45),
						})[n]
						card:Fill(Brush.oval(x, y, r, r), if n == 1 then ink else p(colour))
					end
				end
			end
		end
	end,
	sun = function(card, c, p, ink, mix)
		card:Line({ { 0, 0 }, { 0, -20 } }, 0.8, p(mix(c.main, 0xFFF6DC, 0.6)))
		local points = {}
		for i = 0, 31 do
			local a = i / 32 * 2 * math.pi
			local r = if i % 2 == 0 then 1.2 else 1.05
			table.insert(points, cos(a) * r * 8)
			table.insert(points, sin(a) * r * 8)
		end
		card:Rim(points, 0.22, ink)
		card:Fill(points, p(mix(c.metal, 0xFFFFFF, 0.2)))
		card:Fill(Brush.oval(0, 0, 7.7, 7.7), p(mix(c.accent, 0xFF5A4A, 0.35)))
	end,
	cloud = function(card, c, p, ink, mix)
		card:Line({ { 0, 1 }, { 0, 26 } }, 0.12, ink)
		local cloud = Brush.smooth({
			{ -4.2, -0.9 },
			{ -4.9, 0.2 },
			{ -3.6, 1.1 },
			{ -2.4, 1.0 },
			{ -1.2, 2.3 },
			{ 0.8, 2.1 },
			{ 1.7, 1.1 },
			{ 3.4, 1.3 },
			{ 4.6, 0.2 },
			{ 3.8, -0.9 },
		}, true, 5)
		card:Rim(cloud, 0.17, ink)
		card:Fill(cloud, p(mix(c.main, 0xFFFFFF, 0.6)))
		card:Line(
			{ { -3.2, -0.2 }, { -1.4, 0.2 }, { 0.6, -0.1 }, { 1.6, 0.6 }, { 1.1, 1.0 }, { 0.7, 0.6 } },
			{ 0.05, 0.2, 0.24, 0.22, 0.18, 0.06 },
			p(mix(c.tip, 0xFFFFFF, 0.25))
		)
	end,
}

local function popup(kit: any, name: string, blank: boolean): any
	return Toon.thing(kit, "paperwind." .. name .. tostring(blank), function(w, c)
		local card = Toon.card(w)
		local ink = if blank then 0x6E6A5C else Paper.ink(w, c)
		DRAW[name](card, c, painter(w, blank), ink, w.Colour.mix)
		return card.shape
	end, FLAT)
end

-- The cover of the book, one half of it; the seal in the middle is cut in two.
local function cover(kit: any, side: number): any
	return Toon.thing(kit, "paperwind.cover" .. side, function(w, c)
		local card = Toon.card(w)
		local mix = w.Colour.mix
		local ink = Paper.ink(w, c)
		card:Fill({ 0, -1.7, side * 3.4, -1.7, side * 3.4, 1.7, 0, 1.7 }, c.tip)
		card:Fill({ 0, -1.7, side * 0.03, -1.7, side * 0.03, 1.7, 0, 1.7 }, ink)
		-- Folded paper all over it.
		for i = 0, 5 do
			for k = -3, 2 do
				local x, y = side * (0.55 * i), k * 0.58 + 0.29 * (i % 2)
				card:Fill(
					{ x, y, x + side * 0.55, y + 0.29, x, y + 0.58 },
					mix(c.tip, 0xFFFFFF, if (i + k) % 2 == 0 then 0.3 else 0.14)
				)
			end
		end
		local function half(r: number, colour: number)
			local path = {}
			for i = 0, 20 do
				local a = rad(-90 + 9 * i)
				table.insert(path, side * cos(a) * r)
				table.insert(path, sin(a) * r)
			end
			card:Fill(path, colour)
		end
		half(0.5, ink)
		half(0.46, mix(c.accent, 0xFF5A4A, 0.3))
		half(0.38, mix(c.main, 0xFFFFFF, 0.5))
		half(0.33, mix(c.accent, 0xFF5A4A, 0.3))
		-- A crane as one stamps it: a wing on each side.
		card:Fill({ 0, -0.14, side * 0.24, 0.17, side * 0.04, 0.05, 0, 0.1 }, mix(c.main, 0xFFFFFF, 0.6))
		return card.shape
	end, FLAT)
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function first(t: number): (Vector3, Vector3, number)
	return V(0.2 * t, 4.0, 9.6), V(0, 3.4, 0), 48
end
-- From above, where one sees that all of it is flat; then down with the first clap.
local function page(t: number): (Vector3, Vector3, number)
	local s = soft(clamp((t - 0.62) / 0.75, 0, 1))
	return V(1.4 - 2.4 * s, 11.5 - 8.7 * s, 15.6 - 1.6 * s), V(0, 0.4 + 6.2 * s, -5), 58
end
local function throw(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 1.5, 0, 1))
	return V(-2.6 + 1.9 * s, 2.2 + 0.6 * s, 11.4 + 2.2 * s), V(0, 5.0 + 0.7 * s, -1), 62
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - math.exp(-t * 5)
	return V(1.6 - 0.5 * t, 1.6 + 0.2 * t, 6.4 + 10.8 * s), V(0, 4.4 + 3.2 * s, -2), 63
end
local function ride(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 1.1, 0, 1))
	return V(3.6 - 3.0 * s, 6.4 + 0.8 * s, 9.6), V(-2.0 + 2.0 * s, 9.6 + 0.3 * s, -3), 58
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "paperwind",
	slot = "awakening",
	name = "Thousand Folds",
	line = "An empty page folds itself into a whole land, and a crane as big as a house.",
	set = "paperwind",
	tier = 4,
	seconds = 7.7,
	channels = { "main", "second", "tip", "accent", "metal", "glow" },
	budget = { particles = 90, parts = 60, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	c.hair, c.tip = mix(c.hair, 0xFFFFFF, 0.5), mix(c.tip, 0x2FE8A8, 0.55)
	c.main, c.accent = mix(c.main, 0xFFFFFF, 0.5), mix(c.accent, 0xFF5E58, 0.5)
	c.glow, c.ink = mix(c.glow, 0xE8FFF4, 0.5), mix(c.second, 0x06281C, 0.6)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye2 = 0xE8FF8C
	return new
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local state: any = { kit = kit, as = as, t = 0, blank = {}, full = {} }
	state.spot = kit:Point()
	state.bits = {}
	for i, colour in { c.tip, c.accent, 0xFFFFFF } do
		state.bits[i] = kit:Spray(state.spot, {
			sprite = "paper",
			n = if as == "film" then 18 elseif as == "flight" then 10 else 6,
			life = { 0.7, 1.5 },
			speed = if as == "film" then { 8, 20 } else { 4, 9 },
			size = { { 0, 0.5 }, { 0.85, 0.45 }, { 1, 0 } },
			colour = colour,
			from = "ball",
			gravity = 9,
			drag = 2.2,
			turn = 300,
			glow = 0,
			behind = 1.6,
		})
	end
	state.crane, state.sheet = Paper.great(kit), Paper.sheet(kit, 2)
	state.soft = if as == "film" then Away.soft(kit) else nil
	if as ~= "film" then
		return state
	end
	Toon.rest()
	for _, name in { "houses", "hills", "peaks", "waves", "sun", "cloud" } do
		state.blank[name], state.full[name] = popup(kit, name, true), popup(kit, name, false)
		Toon.rest()
	end
	state.blank.cloud2, state.full.cloud2 = popup(kit, "cloud", true), popup(kit, "cloud", false)
	state.blank.sky, state.full.sky = sky(kit, true), sky(kit, false)
	Toon.rest()
	state.covers = { cover(kit, 1), cover(kit, -1) }
	state.flock = { Paper.crane(kit, 2), Paper.crane(kit, 3), Paper.crane(kit, 2) }
	state.curls = { Paper.curl(kit), Paper.curl(kit) }
	return state
end

local function short(state: any, t: number)
	-- A sheet folds itself behind her and is a crane; its wings are hers for a moment.
	local kit = state.kit
	local hero = kit.hero
	local flight = state.as == "flight"
	local open = if flight then 0.55 else 0.8
	local middle, turn = hero:Middle().Position, hero:Feet().Rotation
	local own = CFrame.new(middle) * turn
	local eye = kit:Facing(middle)
	local back = if flight then own * CFrame.new(0, -2.3, 0.4) else own * CFrame.new(0, 0.9, 1.5)
	if t < open then
		local size = 1.7 * pop(t - 0.03, 1)
		local fold = soft(at(t, open * 0.35, open * 0.6)) + soft(at(t, open * 0.66, open * 0.9))
		state.sheet:Put(
			back
				* CFrame.new(0, (if flight then 0 else 4.4) + 0.3 * sin(t * 12), 0)
				* CFrame.Angles(if flight then 0 else rad(66), t * 5, 0),
			math.max(size, 0.02),
			fold
		)
		state.crane:Hide()
	else
		state.sheet:Hide()
		local s = t - open
		local gone = into(at(s, 0.55, 0.95))
		local size = (if flight then 3.4 else 4.2) * pop(s, 0.8) * (1 - gone)
		if size > 0.05 then
			-- Beyond her: below her in the flight, so that the way stays free; at her back on the ground.
			local place = middle
				- eye.LookVector * 1.6
				+ V(0, if flight then -2.7 - 3 * gone else 1.4 + 3 * gone, 0)
			state.crane:Put(
				Toon.upright(kit, place),
				size,
				at(s, 0, 0.16),
				(if flight then -16 else 4) + 24 * sin(s * 15) * math.exp(-s * 1.6)
			)
		else
			state.crane:Hide()
		end
	end
	kit:Put(state.spot, own)
	if t > open and not state.done then
		state.done = true
		for _, bits in state.bits do
			bits:Burst(if flight then 10 else 6)
		end
	end
end

function piece.step(state: any, dt: number)
	local kit = state.kit
	local hero, t = kit.hero, state.t
	state.t = t + dt
	if state.as ~= "film" then
		return short(state, t)
	end
	local ground = Away.at(hero)
	local eye = workspace and workspace.CurrentCamera
	state.soft:Step(eye, t, { HALL, BORN, { SHUT, DAY } })
	local inside = t >= HALL and t < DAY
	local coloured = t >= BORN
	local function spot(x: number, y: number, z: number): CFrame
		return CFrame.new(Away.spot(ground, x, y, z)) * ground.Rotation
	end

	-- A page over the picture, and turned; at the end both halves of the cover, shut and folded away.
	local right, left = state.covers[1], state.covers[2]
	if t < HALL + 0.42 and eye then
		-- The book, shut: it falls into the picture and opens.
		local fall = 1 - out(at(t, 0.03, 0.2))
		local turn = soft(at(t, HALL + 0.02, HALL + 0.4))
		local place = eye.CFrame * CFrame.new(0, 3.3 * fall + 0.05 * sin(t * 60) * at(t, 0.3, 0.2), -1.55)
		for i, half in state.covers do
			local side = if i == 1 then 1 else -1
			half:Put(
				place
					* CFrame.new(side * 3.35 * turn, 0, -0.9 * turn)
					* CFrame.Angles(0, math.pi + side * rad(64) * turn, 0),
				1
			)
		end
	elseif t > SHUT and t < DAY + 0.62 and eye then
		local shut = into(at(t, SHUT, DAY - 0.05))
		local fold = soft(at(t, DAY + 0.05, DAY + 0.27))
		local away = at(t, DAY + 0.25, DAY + 0.6)
		local size = 1 - 0.93 * out(away)
		local middle = eye.CFrame
			* CFrame.new(1.2 * away, 0.62 * away, -1.55)
			* CFrame.Angles(0, 0, 1.2 * away)
		right:Put(middle * CFrame.new(3 * (1 - shut), 0, 0) * CFrame.Angles(0, math.pi, 0), size)
		if fold < 0.98 then
			left:Put(
				middle
					* CFrame.new(-3 * (1 - shut), 0, -0.02 - 0.1 * fold)
					* CFrame.Angles(0, math.pi - rad(178) * fold, 0),
				size
			)
		else
			left:Hide()
		end
	else
		right:Hide()
		left:Hide()
	end

	local set, other = state.blank, state.full
	if coloured then
		set, other = other, set
	end
	for _, one in other do
		one:Hide()
	end
	if inside then
		set.sky:Put(ground)
		-- Wind in the paper: everything that stands trembles when the great wings beat.
		local wind = if coloured then 0.05 * sin(t * 9) * math.exp(-((t - BORN) % 1.75) * 1.6) else 0
		local function stand(name: string, from: number, x: number, z: number)
			local s = if t < from then 0 else pop(t - from, 0.62)
			if coloured then
				s = 1 + 0.1 * math.exp(-(t - BORN) * 5) * sin((t - BORN) * 22 + z)
			end
			set[name]:Put(spot(x, 0.03 + 0.02 * -z / 10, z) * CFrame.Angles(rad(88 * (1 - s)) + wind, 0, 0))
		end
		for _, row in ROWS do
			stand(row.name, row.from, 0, row.z)
		end
		local risen = pop(t - 1.66, 0.5)
		set.sun:Put(spot(0, -9 + 21.5 * math.max(risen, 0), -25))
		for i = 1, 2 do
			local down = pop(t - 1.55 - i * 0.09, 0.5)
			local x = if i == 1 then -13 else 14
			set[if i == 1 then "cloud" else "cloud2"]:Put(
				spot(x, 40, -11 - i * 2)
					* CFrame.Angles(0, 0, 0.09 * sin(t * 2.2 + i * 2) + wind)
					* CFrame.new(0, -4 - (if i == 1 then 20 else 17.5) * math.max(down, 0), 0)
			)
		end
	else
		for _, one in set do
			one:Hide()
		end
	end

	-- The sheet.
	if t > THROW + 0.12 and t < BORN and inside then
		local s = at(t, THROW + 0.12, ONCE)
		local size = 0.5 + 2.6 * out(s)
		local fold = soft(at(t, ONCE, ONCE + 0.22)) + soft(at(t, TWICE, TWICE + 0.2))
		local jump = 0.7 * hop(at(t, ONCE, ONCE + 0.25)) + 0.7 * hop(at(t, TWICE, TWICE + 0.22))
		local tight = soft(at(t, HOLD, BORN))
		size *= 1 - 0.4 * tight
		local shiver = 0.14 * tight * sin(t * 60)
		state.sheet:Put(
			spot(shiver, 3.6 + 5.2 * out(s) + jump + 0.25 * sin(t * 3), 0.6)
				* CFrame.Angles(
					rad(52 + 8 * sin(t * 2.4)),
					1.2 * (1 - s) + 0.5 * sin(t * 1.7),
					0.1 * sin(t * 2.1)
				),
			size,
			fold
		)
	else
		state.sheet:Hide()
	end

	-- The crane as large as a house.
	if inside and coloured then
		local s = t - BORN
		local beat = 9 + 17 * sin(s * 3.6 - 1.2) * (1 - math.exp(-s * 4))
		local size, place, turn = 11.5 * pop(s, 0.55), V(0, 8.4, -6.5), 0
		if t < RIDE then
			place += V(0, 1.1 * sin(s * 3.6 + 0.4), 0)
		else
			-- He has her on his back and comes.
			local r = at(t, RIDE, DAY)
			size = 8.2
			turn = rad(16 - 16 * soft(r))
			place = V(-4 + 4 * soft(r), 6.2 + 1.1 * sin(s * 7) + 0.4 * r, -9 + 14.5 * into(r))
			beat = 6 + 26 * sin(s * 7 - 1)
		end
		local own = spot(place.X, place.Y, place.Z) * CFrame.Angles(0, turn, 0.05 * sin(s * 3.5))
		state.crane:Put(own, size, at(s, 0, 0.2), beat)
		if t >= RIDE then
			local seat = own * CFrame.new(0, 0.2 * size, -1.3)
			local lies = ground:ToObjectSpace(seat)
			hero.Shift = CFrame.new(0, 1400, 0) * CFrame.new(lies.Position) * CFrame.Angles(0, turn, 0)
		end
	else
		state.crane:Hide()
	end
	-- His small ones, round the sun.
	for i, one in state.flock do
		if inside and coloured then
			local a = (t - BORN) * 1.5 + i * 2.1
			local far = 11 + i * 1.6
			local place = spot(cos(a) * far, 13 + i * 1.7 + 1.2 * sin(a * 2), -12 + sin(a) * 6)
			local ahead = Away.spot(
				ground,
				cos(a + 0.1) * far,
				13 + i * 1.7 + 1.2 * sin(a * 2 + 0.2),
				-12 + sin(a + 0.1) * 6
			)
			one:Put(
				CFrame.lookAt(place.Position, ahead),
				2.1 * pop(t - BORN - 0.12 * i, 0.7),
				0.8 + 0.6 * sin(t * 13 + i * 2)
			)
		else
			one:Hide()
		end
	end
	for i, one in state.curls do
		local go = (t * 1.3 + i * 0.5) % 1
		if inside and t > RIDE then
			local place = spot((if i == 1 then -14 else 3) + 11 * go, if i == 1 then 13.4 else 4.6, -2 - i)
			one:Put(place, V(2.4, 2.2 * Ease.bump(go, 0, 1, 0.25) + 0.01, 1))
		else
			one:Hide()
		end
	end
	kit:Put(state.spot, spot(0, if t < BORN - 0.1 then 4 else 7, 0))
end

function piece.stop(state: any)
	state.kit.hero.Shift = nil
	state.kit.hero.Lift = 0
end

local function flap(when: number, name: string, much: number): any
	return {
		when,
		function(s)
			s:Sound(name)
			s:Shake(much)
		end,
	}
end

piece.rows = {
	{
		0,
		function(s)
			s.hero:Pose("stand")
			s.hero:Face("surprised")
			Away.camera(s, "paperwind.first", first)
			s:Duck(0.1, 7)
			s:Sound("slide")
			s:Aura(0)
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "paperwind.page", page)
			s:Sound("unwrap")
		end,
	},
	{
		CLAP - 0.12,
		function(s)
			s.hero:Pose("gather")
			s.hero:Face("determined")
		end,
	},
	flap(ROWS[1].from, "flap", 0.2),
	flap(ROWS[2].from, "thud", 0.2),
	flap(ROWS[3].from, "land", 0.25),
	flap(ROWS[4].from, "flap", 0.1),
	flap(1.66, "bounce", 0.1),
	{
		THROW,
		function(s)
			Away.camera(s, "paperwind.throw", throw)
			s.hero:Pose("reach")
			s.hero:Face("joy")
			s:Lift(0.5, 0.3)
			s:Sound("whoosh")
		end,
	},
	flap(ONCE, "flap", 0.1),
	{
		BORN - 1,
		function(s)
			s:Sound("rise.paperwind")
		end,
	},
	flap(TWICE, "flap", 0.15),
	{
		HOLD,
		function(s)
			s.hero:Pose("gather")
			s.hero:Face("determined")
			s:Lift(0, 0.3)
			s:Sound("breath")
			s:Slow(0.7, 0.3)
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("star")
			s.hero:Face("joy")
			Away.camera(s, "paperwind.born", born)
			s:Flash(0xF2FFF8, 0.1, 0.4)
			s:Shake(0.6)
			s:Lift(1, 0.15)
			s:Sound("awake.paperwind")
			for _, bits in s.state.bits do
				bits:Burst(18)
			end
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, RIDE - NAME - 0.05, -0.6)
			s:Sound("cheer")
		end,
	},
	{
		RIDE,
		function(s)
			Away.camera(s, "paperwind.ride", ride)
			s.hero:Pose("ready")
			s.hero:Face("determined")
			s:Lift(0.8, 0.3)
			s:Sound("whoosh")
		end,
	},
	flap(SHUT - 0.45, "flap", 0.1),
	flap(SHUT, "unwrap", 0),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("star")
			s.hero:Face("wink", 1)
			s:Sound("clunk")
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
		end,
	},
	flap(DAY + 0.3, "flap", 0),
}

local function awake(when: number): { any }
	return {
		{
			0,
			function(s)
				s.hero:Face("determined")
				s:Sound("flap")
				s:Aura(0)
			end,
		},
		{
			when * 0.66,
			function(s)
				s:Sound("flap")
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("joy", 1.2)
				s:Lift(0.8, 0.15)
				s:Sound("awake.paperwind")
				s:Shake(0.2)
			end,
		},
		{
			when + 0.75,
			function(s)
				s:Lift(0.3, 0.4)
				s:Aura(0.8)
			end,
		},
	}
end

piece.flight = { seconds = 1.6, rows = awake(0.55), budget = { particles = 40, parts = 12, lights = 0 } }
piece.far = { seconds = 1.9, rows = awake(0.8), budget = { particles = 24, parts = 10, lights = 0 } }

piece.aura = Glory.of(piece)
return piece
