--!native
--[[
	One More Song. The curtain falls, and when it goes up the hall is black: one light, and she with her eyes shut. We see what
	she sees: a thousand light sticks go on and count for her, three, two, one. Dark. She opens her eyes. Then everything at
	once: the towers of sound shoot out of the floor, the screens show her face, and on every beat of four another picture and
	another pose. She lets herself fall into the crowd, and it carries her to us; the curtain falls.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Fans = require(Build.Fans)
local Glory = require(Build.Glory)
local Room = require(Build.Room)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, rad, pi, clamp, exp, floor =
	math.sin, math.cos, math.rad, math.pi, math.clamp, math.exp, math.floor
local at, soft, out, into, pop, hop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop, Ease.hop
local Brush = Toon.Brush
local FLAT = { line = 0, tones = false }

local HALL, COUNT, BREATH, BORN, NAME, RIDE, SHUT, DAY = 0.36, 1.1, 2.6, 3.0, 3.6, 6.1, 6.82, 7.05
local BEAT = 0.5

-- ─── What is drawn ───────────────────────────────────────────────────────────────────

local function hall(kit: any, lit: boolean): any
	return Toon.thing(kit, "encore.hall" .. tostring(lit), function(w, c)
		local mix, k = w.Colour.mix, Fans.colours(w, c)
		local room = Room.new(w, { far = 40, sides = 40 })
		if lit then
			room:Wall({
				{ -20, mix(k.pink, 0xFFFFFF, 0.25) },
				{ 2, mix(k.pink, 0xFFFFFF, 0.25) },
				{ 16, mix(k.pink, k.violet, 0.45) },
				{ 40, k.violet },
				{ 70, k.dark },
				{ 90, k.night },
			})
			-- Broad rays from behind the stage.
			for i = -5, 5 do
				local turn = 180 + i * 17
				room:Ray(turn, 4.4, 62, mix(k.pink, 0xFFFFFF, 0.55), mix(k.violet, k.pink, 0.35), 0.3)
			end
			room:Floor({
				{ 0, k.violet },
				{ 6.4, mix(k.violet, k.dark, 0.4) },
				{ 6.4, k.cyan },
				{ 6.7, k.cyan },
				{ 6.7, k.dark },
				{ 40, k.night },
			})
		else
			room:Wall({
				{ -20, k.night },
				{ 6, k.night },
				{ 6, mix(k.night, k.violet, 0.1) },
				{ 30, mix(k.night, k.violet, 0.16) },
				{ 60, k.night },
				{ 90, k.night },
			})
			room:Floor({
				{ 0, mix(k.night, k.violet, 0.35) },
				{ 6.4, mix(k.night, k.violet, 0.12) },
				{ 6.4, mix(k.night, k.cyan, 0.35) },
				{ 6.6, mix(k.night, k.cyan, 0.35) },
				{ 6.6, k.night },
				{ 40, k.night },
			})
		end
		return room.shape
	end, Room.PLAIN)
end

local FIGURES = {
	{ "01110", "11011", "00011", "00110", "00011", "11011", "01110" },
	{ "01110", "11011", "00011", "00110", "01100", "11000", "11111" },
	{ "00110", "01110", "00110", "00110", "00110", "00110", "01111" },
}
local WIDE, TALL, STEP = 27, 16, 1.12

-- The stands: number 0 = everybody in the dark, 1 to 3 = who has a light on.
local function stands(kit: any, number: number): any
	return Toon.thing(kit, "encore.stands" .. number, function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		local rows = FIGURES[number]
		for y = 1, TALL do
			for x = 1, WIDE do
				local u = (x - (WIDE + 1) / 2) * STEP + (if y % 2 == 0 then 0.28 else 0)
				local v = (y - 1) * STEP
				if number == 0 then
					card:Fill({
						u - 0.42,
						v - 0.1,
						u - 0.25,
						v + 0.34,
						u + 0.25,
						v + 0.34,
						u + 0.42,
						v - 0.1,
						u + 0.4,
						v - 0.5,
						u - 0.4,
						v - 0.5,
					}, mix(k.night, k.violet, 0.2 + 0.1 * ((x * 7 + y * 3) % 3)))
					card.z = 0
				else
					-- Two sticks to a point of the figure.
					local col, row = floor((x - 9) / 2) + 1, 7 - floor((y - 2) / 2)
					local line = rows[row]
					if line and col >= 1 and col <= 5 and string.sub(line, col, col) == "1" then
						local lean = 0.12 * sin(x * 3 + y * 5)
						local light = ({ k.pink, k.cyan, mix(c.hair, 0xFFE070, 0.6) })[number]
						card.z = -0.2
						card:Fill(Brush.oval(u + lean / 2, v + 0.45, 0.56, 0.7), mix(light, k.night, 0.45))
						card.z = -0.25
						card:Fill({
							u - 0.3,
							v - 0.1,
							u + 0.3,
							v - 0.1,
							u + 0.32 + lean,
							v + 0.86,
							u + lean,
							v + 1.1,
							u - 0.32 + lean,
							v + 0.86,
						}, light)
						card:Fill({
							u - 0.14,
							v + 0.05,
							u + 0.14,
							v + 0.05,
							u + 0.15 + lean,
							v + 0.8,
							u - 0.15 + lean,
							v + 0.8,
						}, 0xFFFFFF)
					end
				end
			end
		end
		return card.shape
	end, FLAT)
end

-- Her eyes, as large as a house. "shut", "open", "wink"
local function screen(kit: any, mood: string, face: any): any
	local eye, eye2 = face.eye or 0xFF6AB0, face.eye2 or 0xFFD0F0
	return Toon.thing(kit, string.format("encore.screen %s %x %x", mood, eye, eye2), function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		local function box(x: number, y: number): { number }
			return { -x, -y, x, -y, x, y, -x, y }
		end
		card:Fill(box(11.7, 5.2), k.ink)
		card:Fill(box(11.45, 4.95), k.cyan)
		card:Fill(box(11.2, 4.7), k.ink)
		local skin = c.skin or 0xFFE0D0
		card:Fill(box(10.95, 4.45), skin)
		local lash = mix(k.ink, c.hair, 0.12)
		for side = -1, 1, 2 do
			local x = side * 4.9
			local open = mood == "open" or (mood == "wink" and side < 0)
			-- Rose cheeks, two strokes.
			for i = -1, 1 do
				card:Line(
					{ { x + side * 1.2 + i * 0.6 - 0.2, -3.6 }, { x + side * 1.2 + i * 0.6 + 0.2, -2.9 } },
					0.16,
					mix(skin, k.pink, 0.65)
				)
			end
			if open then
				local white = Brush.smooth({
					{ x - 2.5, 0.6 },
					{ x - 1.5, 2.3 },
					{ x, 2.7 },
					{ x + 1.5, 2.3 },
					{ x + 2.5, 0.6 },
					{ x + 1.7, -1.9 },
					{ x, -2.5 },
					{ x - 1.7, -1.9 },
				}, true, 4)
				card:Fill(white, 0xFFFFFF)
				card:Fill(Brush.oval(x - side * 0.15, 0.1, 1.95, 2.45), mix(eye, k.ink, 0.6))
				card:Fill(Brush.oval(x - side * 0.15, 0.05, 1.7, 2.2), eye)
				card:Fill(Brush.oval(x - side * 0.15, -0.95, 1.25, 1.15), mix(eye, eye2, 0.75))
				card:Fill(Brush.oval(x - side * 0.15, 0.25, 0.8, 1.15), mix(eye, k.ink, 0.75))
				-- The light in them is a star.
				card:Fill(Brush.star(x - 0.75, 1.15, 0.95, 0.42, 5, 0), 0xFFFFFF)
				card:Fill(Brush.oval(x + 0.75, -1.05, 0.34, 0.38), 0xFFFFFF)
				card:Line({
					{ x - side * 2.4, 0.9 },
					{ x - side * 1.4, 2.3 },
					{ x, 2.75 },
					{ x + side * 1.7, 2.4 },
					{ x + side * 2.9, 1.0 },
				}, { 0.2, 0.55, 0.7, 0.62, 0.12 }, lash, 6)
				card:Line({ { x + side * 1.9, 2.1 }, { x + side * 3.2, 2.2 } }, { 0.45, 0.05 }, lash)
			elseif mood == "wink" then
				card:Line({
					{ x - 2.4, -0.7 },
					{ x - 1.3, 0.75 },
					{ x, 1.15 },
					{ x + 1.3, 0.75 },
					{ x + 2.4, -0.7 },
				}, { 0.2, 0.55, 0.66, 0.55, 0.2 }, lash, 6)
			else
				card:Line({
					{ x - 2.4, 0.2 },
					{ x - 1.3, -0.85 },
					{ x, -1.2 },
					{ x + 1.3, -0.85 },
					{ x + 2.4, 0.2 },
				}, { 0.2, 0.5, 0.6, 0.5, 0.2 }, lash, 6)
				for i = -1, 1 do
					card:Line({ { x + i * 1.1, -1.05 }, { x + i * 1.45, -1.75 } }, { 0.3, 0.04 }, lash)
				end
			end
			card:Line(
				{ { x - side * 1.6, 3.3 }, { x + side * 0.4, 3.75 }, { x + side * 2.3, 3.1 } },
				{ 0.12, 0.34, 0.1 },
				mix(c.hair, k.ink, 0.4)
			)
		end
		-- Hair across the top, cut by the screen.
		local fringe = { -10.95, 4.45, 10.95, 4.45 }
		local teeth = {
			{ 10.95, 0.2 },
			{ 9.3, 3.2 },
			{ 7.9, 1.9 },
			{ 6.6, 3.5 },
			{ 4.2, 2.7 },
			{ 2.7, 3.6 },
			{ 0.6, 1.5 },
			{ -1.1, 3.5 },
			{ -3.4, 2.8 },
			{ -5.2, 3.6 },
			{ -7.6, 2.0 },
			{ -9.2, 3.3 },
			{ -10.95, 0.4 },
		}
		for _, p in teeth do
			table.insert(fringe, p[1])
			table.insert(fringe, p[2])
		end
		card:Fill(fringe, c.hair)
		for i = 2, #teeth - 1, 2 do
			local p = teeth[i + 1]
			if p and p[2] < 3 then
				card:Line(
					{ { p[1] + 0.3, 4.4 }, { p[1] + 0.1, p[2] + 0.5 } },
					{ 0.3, 0.06 },
					mix(c.hair, k.ink, 0.3)
				)
			end
		end
		-- The bolts of the frame.
		for x = -1, 1, 2 do
			for y = -1, 1, 2 do
				card:Fill(Brush.oval(x * 11.32, y * 4.82, 0.2, 0.2), k.pink)
			end
		end
		return card.shape
	end, FLAT)
end

-- A screen at the side with the sound as bars.
local function bars(kit: any, beat: number): any
	return Toon.thing(kit, "encore.bars" .. beat, function(w, c)
		local card, k = Toon.card(w), Fans.colours(w, c)
		local function box(x1: number, y1: number, x2: number, y2: number): { number }
			return { x1, y1, x2, y1, x2, y2, x1, y2 }
		end
		card:Fill(box(-3.4, -3.8, 3.4, 3.8), k.ink)
		card:Fill(box(-3.2, -3.6, 3.2, 3.6), k.pink)
		card:Fill(box(-3.0, -3.4, 3.0, 3.4), k.night)
		for i = 0, 5 do
			local much = 2 + floor(5.9 * math.abs(sin(i * 1.7 + beat * 2.1)))
			for n = 0, much - 1 do
				local x, y = -2.55 + i * 0.93, -3.0 + n * 0.78
				card:Fill(
					box(x, y, x + 0.72, y + 0.56),
					if n > 5 then 0xFFFFFF elseif n > 3 then k.pink else k.cyan
				)
			end
		end
		return card.shape
	end, FLAT)
end

-- Velvet in hard folds, a fringe, and the star of her stage on it.
local function curtain(kit: any): any
	return Toon.thing(kit, "encore.curtain", function(w, c)
		local card, k, mix = Toon.card(w), Fans.colours(w, c), w.Colour.mix
		local folds = 13
		local wide = 4.6 / folds
		local dark, light = mix(k.violet, k.ink, 0.55), mix(k.violet, k.pink, 0.4)
		card:Fill({ -2.3, -1.2, 2.3, -1.2, 2.3, 2.6, -2.3, 2.6 }, k.violet)
		for i = 0, folds - 1 do
			local x = -2.3 + i * wide
			local hem = Brush.smooth({
				{ x, -1.18 },
				{ x + wide * 0.5, -1.36 },
				{ x + wide, -1.18 },
				{ x + wide, -1.0 },
				{ x, -1.0 },
			}, true, 4)
			card:Rim(hem, 0.02, k.ink)
			card:Fill(hem, if i % 2 == 0 then k.cyan else k.pink)
			card:Fill({ x, -1.1, x + wide * 0.26, -1.1, x + wide * 0.16, 2.6, x, 2.6 }, dark)
			card:Fill(
				{ x + wide * 0.5, -1.1, x + wide * 0.8, -1.1, x + wide * 0.74, 2.6, x + wide * 0.56, 2.6 },
				light
			)
			card:Line({ { x, -1.2 }, { x + 0.012, 0.6 }, { x, 2.6 } }, { 0.03, 0.02, 0.016 }, k.ink)
		end
		card:Fill(Brush.oval(0, 0, 0.66, 0.66), k.ink)
		card:Fill(Brush.oval(0, 0, 0.62, 0.62), k.cyan)
		card:Fill(Brush.oval(0, 0, 0.56, 0.56), k.ink)
		card:Fill(Brush.oval(0, 0, 0.53, 0.53), mix(k.violet, k.ink, 0.35))
		card:Fill(Brush.star(0, 0, 0.5, 0.5, 5, 0), k.ink)
		card:Fill(Brush.star(0, 0, 0.44, 0.5, 5, 0), k.pink)
		card:Fill(Brush.star(-0.02, 0.03, 0.27, 0.5, 5, 0), mix(k.pink, 0xFFFFFF, 0.65))
		return card.shape
	end, FLAT)
end

-- Bars of sound around her, like a crown that beats: for the short versions.
local function crown(kit: any, beat: number, low: boolean): any
	return Toon.thing(kit, "encore.crown" .. beat .. tostring(low), function(w, c)
		local card, k = Toon.card(w), Fans.colours(w, c)
		local n = if low then 13 else 22
		for i = 0, n - 1 do
			local a = if low then rad(198 + 144 * i / (n - 1)) else i / n * 2 * pi
			local much = 0.35 + 0.95 * math.abs(sin(i * 2.4 + beat * 1.9))
			local x, y = cos(a), sin(a)
			local r0, r1 = 1.9, 1.9 + much
			card.z = 0
			card:Line({ { x * r0, y * r0 }, { x * r1, y * r1 } }, 0.4, k.ink)
			card:Line(
				{ { x * (r0 + 0.07), y * (r0 + 0.07) }, { x * (r1 - 0.07), y * (r1 - 0.07) } },
				0.27,
				if i % 2 == 0 then k.cyan else k.pink
			)
		end
		return card.shape
	end, FLAT)
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function alone(t: number): (Vector3, Vector3, number)
	return V(0, 3.0 + 0.2 * t, 13.5 - 1.4 * t), V(0, 4.0, 0), 50
end
-- Over her shoulder into the hall; with every number a step nearer.
local function count(t: number): (Vector3, Vector3, number)
	local step = floor(clamp(t / BEAT, 0, 2)) + out(clamp((t / BEAT % 1) * 3, 0, 1)) * 0.6
	return V(5.2, 5, -21.5 + 1.9 * step), V(3, 9.9 + 0.4 * step, 29), 37
end
local function eyes(t: number): (Vector3, Vector3, number)
	return V(0.5, 3.9, 4.9 - 0.7 * t), V(0, 3.75, 0), 44
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 5.5)
	return V(-1.2 + 0.5 * t, 1.5 + 0.1 * t, 5.6 + 11.4 * s), V(0, 4.0 + 5.2 * s, -3), 66
end
-- One picture for every beat.
local function one(t: number): (Vector3, Vector3, number)
	return V(-6.4 + 0.8 * t, 1.3, 7.2), V(0.6, 4.0, -1), 56
end
local function two(t: number): (Vector3, Vector3, number)
	return V(5.6 - 0.8 * t, 6.8, 7.4), V(-0.8, 3.2, -1), 54
end
local function three(t: number): (Vector3, Vector3, number)
	return V(0.8, 3.7, 6.4 - 1.2 * t), V(0, 3.9, 0), 46
end
local function ride(t: number): (Vector3, Vector3, number)
	return V(0.4 * sin(t * 2), 3.4 + 0.5 * t, 18.5), V(0, 6.6, 0), 60
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "encore",
	slot = "awakening",
	name = "One More Song",
	line = "The whole hall counts for you with its lights: three, two, one.",
	set = "encore",
	tier = 5,
	seconds = 7.8,
	channels = { "main", "second", "accent", "glow", "metal", "hair" },
	budget = { particles = 90, parts = 75, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	c.hair, c.tip = mix(c.hair, 0xFF4FA0, 0.6), mix(c.tip, 0x2FE8FF, 0.75)
	c.main, c.accent = mix(c.main, 0xFFFFFF, 0.5), mix(c.accent, 0xFF4FC8, 0.5)
	c.glow, c.ink = mix(c.glow, 0xA8FFFF, 0.5), mix(c.second, 0x1A0A40, 0.6)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye2 = 0x8CF8FF
	return new
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local state: any = { kit = kit, as = as, t = 0, fans = {}, towers = {} }
	state.spot = kit:Point()
	state.bits = {}
	for i, colour in { c.accent, c.glow, 0xFFFFFF } do
		state.bits[i] = kit:Spray(state.spot, {
			sprite = if i == 3 then "star" else "paper",
			n = if as == "film" then 22 elseif as == "flight" then 8 else 6,
			life = { 0.8, 1.7 },
			speed = if as == "film" then { 10, 24 } else { 4, 9 },
			size = { { 0, 0.5 }, { 0.85, 0.45 }, { 1, 0 } },
			colour = colour,
			from = if as == "film" then "up" else "ball",
			spread = 70,
			gravity = 11,
			drag = 2,
			turn = 300,
			glow = if i == 3 then 0.6 else 0,
			behind = 1.4,
		})
	end
	local function fan(kind: number, stick: number): any
		return {
			body = Fans.body(kit, kind),
			face = Toon.flip(kit, { Fans.face(kit, "star"), Fans.face(kit, "cheer") }),
			stick = Fans.stick(kit, stick),
		}
	end
	state.soft = if as == "film" then Away.soft(kit) else nil
	if as ~= "film" then
		local low = as == "flight"
		state.crown = Toon.flip(kit, { crown(kit, 1, low), crown(kit, 2, low), crown(kit, 3, low) })
		if as == "far" then
			state.towers = { Fans.loud(kit), Fans.loud(kit) }
			-- (her aura has its own fans, and it stays too)
			state.fans = if kit.stays then {} else { fan(1, 1), fan(2, 2) }
		end
		return state
	end
	Toon.rest()
	local face = kit.look and kit.look.face or {}
	state.halls = Toon.flip(kit, { hall(kit, false), hall(kit, true) })
	Toon.rest()
	state.stands = stands(kit, 0)
	Toon.rest()
	state.figures = Toon.flip(kit, { stands(kit, 1), stands(kit, 2), stands(kit, 3) })
	Toon.rest()
	state.screen = Toon.flip(kit, { screen(kit, "open", face), screen(kit, "wink", face) })
	Toon.rest()
	state.bars =
		{ Toon.flip(kit, { bars(kit, 1), bars(kit, 2) }), Toon.flip(kit, { bars(kit, 2), bars(kit, 1) }) }
	for i = 1, 6 do
		state.towers[i] = Fans.loud(kit)
	end
	Toon.rest()
	state.rows = { Fans.crowd(kit, 1), Fans.crowd(kit, 2), Fans.crowd(kit, 2), Fans.crowd(kit, 1) }
	state.beams, state.lamps = {}, {}
	for i = 1, 6 do
		state.beams[i] = Fans.beam(kit, i % 2 + 1)
		state.lamps[i] = Fans.lamp(kit)
	end
	state.one, state.pool = Fans.beam(kit, 1), Fans.pool(kit)
	for i = 1, 4 do
		state.fans[i] = fan(i, i % 3 + 1)
	end
	state.curtain = curtain(kit)
	return state
end

local function dance(kit: any, fan: any, place: Vector3, size: number, t: number, i: number)
	if size < 0.05 then
		fan.body:Hide()
		fan.face:Hide()
		fan.stick:Hide()
		return
	end
	local own = Toon.upright(kit, place) * CFrame.Angles(0, 0, 0.12 * sin(t * 6 + i * 2))
	local scale = V(size, size, 0.4)
	fan.body:Put(own, scale)
	fan.face:Show(if i % 2 == 0 then 1 else 2, fan.body:On(own, scale), scale)
	fan.stick:Put(
		own * CFrame.new(-0.44 * size, 0.55 * size, -0.12) * CFrame.Angles(0, 0, 0.7 * sin(t * 12.6 + i)),
		scale
	)
end

local function short(state: any, t: number)
	local kit = state.kit
	local hero = kit.hero
	local flight = state.as == "flight"
	local open = if flight then 0.45 else 0.7
	local middle = hero:Middle().Position
	local eye = kit:Facing(middle)
	-- Three beats, then it goes.
	local s = t - open
	local beat = floor(math.max(s, 0) / 0.3) % 3 + 1
	local size = (if flight then 0.9 else 1.35) * pop(s, 0.55) * (1 - into(at(s, 0.75, 0.95)))
	size *= 1 + 0.12 * exp(-(math.max(s, 0) % 0.3) * 14)
	if size > 0.05 then
		state.crown:Show(
			beat,
			Toon.upright(kit, middle - eye.LookVector * 1.5 + V(0, if flight then -0.4 else 0.5, 0)),
			size
		)
	else
		state.crown:Hide()
	end
	kit:Put(state.spot, CFrame.new(middle))
	if not flight then
		local feet = hero:Feet().Position
		local right = eye.RightVector
		local back = eye.LookVector * V(-1, 0, -1)
		for i, tower in state.towers do
			local side = if i == 1 then 1 else -1
			local up = pop(t - 0.12 - i * 0.08, 0.6) * (1 - into(at(s, 0.7, 0.95)))
			local jump = 1 + 0.05 * exp(-(math.max(s, 0) % 0.3) * 12)
			if up > 0.05 then
				tower:Put(
					Toon.upright(kit, feet + right * side * 3.3 + back * 1.2),
					V(0.62, 0.62 * up * jump, 0.4)
				)
			else
				tower:Hide()
			end
		end
		for i, fan in state.fans do
			local side = if i == 1 then 1 else -1
			local size1 = 1.2 * pop(t - 0.25, 0.7) * (1 - into(at(s, 0.75, 0.95)))
			dance(
				kit,
				fan,
				feet + right * side * 1.9 + V(0, 0.05 + 0.6 * hop((t / 0.3 + i * 0.5) % 1), 0),
				size1,
				t,
				i
			)
		end
	end
	if s > 0 and not state.done then
		state.done = true
		for _, bits in state.bits do
			bits:Burst(if flight then 8 else 6)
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
	local loud = t >= BORN
	local function spot(x: number, y: number, z: number): CFrame
		return CFrame.new(Away.spot(ground, x, y, z)) * ground.Rotation
	end
	-- 1 with every beat, and down again.
	local kick = if loud then exp(-((t - BORN) % BEAT) * 8) else 0

	-- The curtain, twice.
	local down = 0
	if t < HALL + 0.6 then
		down = Ease.pop(t - 0.02, 0.85) * (1 - into(at(t, HALL + 0.1, HALL + 0.52)))
	elseif t > SHUT - 0.05 then
		down = math.min(Ease.pop(t - SHUT, 0.8), 1.06) * (1 - into(at(t, DAY + 0.06, DAY + 0.4)))
	end
	if eye and down > 0.01 then
		state.curtain:Put(
			-- As far away as this lens needs it, so that it always fills the picture.
			eye.CFrame
				* CFrame.new(0, 3.6 * (1 - down), -1.14 / math.tan(rad(eye.FieldOfView or 70) / 2))
				* CFrame.Angles(0, pi, 0),
			V(1 + 0.02 * sin(t * 9), 1, 1)
		)
	else
		state.curtain:Hide()
	end

	state.halls:Show(if not inside then 0 elseif loud then 2 else 1, ground)

	-- The one light on her.
	if inside and (t < COUNT - 0.12 or t >= BREATH) and t < BORN then
		local wide = 2.1
			* out(at(t, HALL + 0.25, HALL + 0.45))
			* (if t > BREATH - 0.05 and t < BREATH + 0.1 then 0.4 else 1)
		local top = Away.spot(ground, 0.5, 17, -1.5)
		state.one:Put(Toon.along(kit, top, Away.spot(ground, 0, 0, -0.4)), V(wide * 2, 17, 0.4))
		state.pool:Put(spot(0, 0.07, 0), V(wide, 1, wide * 0.8))
	else
		state.one:Hide()
		state.pool:Hide()
	end

	-- Who counts. They sit before her, and look at her.
	if inside and t > COUNT - 0.2 and t < BREATH then
		local place = spot(2, 1.6, 29) * CFrame.Angles(0, pi, 0)
		state.stands:Put(place, 1.42)
		local n = floor((t - COUNT) / BEAT) + 1
		local since = (t - COUNT) % BEAT
		if t >= COUNT and n <= 3 and since < BEAT - 0.09 then
			state.figures:Show(
				n,
				place * CFrame.new(0, 0.3 * hop(clamp(since / 0.2, 0, 1)), 0),
				V(1.42, 1.42 * out(clamp(since / 0.07, 0, 1)), 1.42)
			)
		else
			state.figures:Hide()
		end
	else
		state.stands:Hide()
		state.figures:Hide()
	end

	-- Everything at once.
	if inside and loud then
		local s = t - BORN
		for i, tower in state.towers do
			local side = if i % 2 == 1 then 1 else -1
			local row = floor((i - 1) / 2)
			local up = pop(s - row * 0.09, 0.5)
			local x, z, size = side * (7.6 + row * 4.3), -6.5 - row * 2.6, 1.0 + 0.16 * row
			tower:Put(
				spot(x, 0, z) * CFrame.Angles(0, -side * 0.14, 0),
				V(size * (1 - 0.03 * kick), size * math.max(up, 0.01) * (1 + 0.06 * kick), 1)
			)
		end
		local drop = 1 - pop(s - 0.06, 0.55)
		state.screen:Show(
			if (t > NAME + 0.35 and t < NAME + 1.0) or t > RIDE - 0.4 then 2 else 1,
			spot(0, 16.6 + 14 * drop, -15) * CFrame.Angles(rad(-6), 0, 0),
			V(1.06, 1.06, 1) * (1 + 0.02 * kick)
		)
		for i, flip in state.bars do
			local side = if i == 1 then 1 else -1
			flip:Show(
				floor(s / BEAT) % 2 + 1,
				spot(side * 17.6, 17 + 16 * drop, -14) * CFrame.Angles(0, -side * 0.3, 0),
				1.15
			)
		end
		for i = 1, 6 do
			local x = (if i % 2 == 1 then 1 else -1) * (9.5 + 3 * floor((i - 1) / 2))
			local top = Away.spot(ground, x, 23.5, -9)
			local swing = 9 * sin(s * 3.14 + i * 1.1)
			local low = Away.spot(ground, x * 0.95 + 0.7 * swing, 0, -5.5)
			local way = Toon.along(kit, top, low)
			local come = pop(s - 0.1 - i * 0.03, 0.8)
			state.beams[i]:Put(way, V(3.6, 24 * come + 0.01, 0.3))
			state.lamps[i]:Put(way * CFrame.new(0, 0, -0.1), 1.7 * come)
		end
		for i, row in state.rows do
			local back = i > 2
			local side = if i % 2 == 1 then 1 else -1
			local half = hop((s / BEAT + i * 0.5) % 1)
			row:Put(
				spot(side * 8.4, -2.3 + 0.75 * half + (if back then 0.6 else 0), if back then 6.2 else 8.4),
				if back then 0.8 else 1
			)
		end
	else
		for _, tower in state.towers do
			tower:Hide()
		end
		state.screen:Hide()
		for i = 1, 2 do
			state.bars[i]:Hide()
		end
		for i = 1, 6 do
			state.beams[i]:Hide()
			state.lamps[i]:Hide()
		end
		for _, row in state.rows do
			row:Hide()
		end
	end

	-- Her club: on the stage with her, and then below her.
	local rides = inside and t >= RIDE
	local far, high = 0, 0
	if rides then
		local s = t - RIDE
		far = 11.5 * soft(clamp(s / 0.95, 0, 1))
		high = 1.55 * out(clamp(s / 0.14, 0, 1)) + 0.45 * hop((s / 0.24) % 1)
		local lies = CFrame.new(-0.0, high + 0.3, -far)
		hero.Shift = CFrame.new(0, 1400, 0) * lies * CFrame.Angles(rad(-16), 0, 0.12 * sin(s * 13))
	end
	for i, fan in state.fans do
		if inside and loud then
			local s = t - BORN
			local size = 1.7 * pop(s - 0.2 - i * 0.06, 0.6)
			local side = if i % 2 == 1 then 1 else -1
			local x, z = side * (2.9 + 1.5 * floor((i - 1) / 2)), -0.8 - 0.8 * floor((i - 1) / 2)
			local y = 0.9 * hop((s / BEAT + i * 0.5) % 1)
			if rides then
				local r = soft(clamp((t - RIDE) / 0.12, 0, 1))
				x += (side * (0.75 + 0.9 * floor((i - 1) / 2)) - x) * r
				z += (far + 0.4 - 0.5 * floor((i - 1) / 2) - z) * r
				y = 0.45 * hop(((t - RIDE) / 0.24 + i * 0.5) % 1)
				size = 1.55
			end
			dance(kit, fan, Away.spot(ground, x, y, z), size, t, i)
		else
			dance(kit, fan, ground.Position, 0, t, i)
		end
	end
	kit:Put(state.spot, spot(0, if t < BORN + 0.05 then 1.5 else 3, -1))
end

function piece.stop(state: any)
	state.kit.hero.Shift = nil
	state.kit.hero.Lift = 0
end

local function number(n: number): any
	return {
		COUNT + (n - 1) * BEAT,
		function(s)
			s:Sound(if n == 3 then "great" elseif n == 2 then "good" else "tick")
			s:Shake(0.12)
		end,
	}
end

local function beat(n: number, name: string, camera: any, pose: string, face: string): any
	return {
		BORN + n * BEAT + 0.05,
		function(s)
			Away.camera(s, name, camera)
			s.hero:Pose(pose)
			s.hero:Face(face)
			s:Shake(0.3)
			s:Sound(if n % 2 == 0 then "thud" else "land")
		end,
	}
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s:Duck(0.1, 7)
			s:Sound("slide")
			s:Aura(0)
		end,
	},
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "encore.alone", alone)
			s.hero:Face("blink")
			s.hero:Pose("gather")
			s:Sound("clunk")
		end,
	},
	{
		COUNT - 0.12,
		function(s)
			Away.camera(s, "encore.count", count)
			s.hero:Pose("stand")
			s:Rim(0.7, 1.5)
		end,
	},
	number(1),
	number(2),
	number(3),
	{
		BORN - 1,
		function(s)
			s:Sound("rise.encore")
		end,
	},
	{
		BREATH,
		function(s)
			Away.camera(s, "encore.eyes", eyes)
			s.hero:Face("blink")
			s:Slow(0.7, 0.35)
		end,
	},
	{
		BREATH + 0.2,
		function(s)
			s.hero:Face("determined")
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("arrow")
			s.hero:Face("joy")
			Away.camera(s, "encore.born", born)
			s:Flash(0xFFE0F8, 0.1, 0.4)
			s:Shake(0.7)
			s:Lift(0.9, 0.15)
			s:Sound("awake.encore")
			s:Sound("cheer")
			for _, bits in s.state.bits do
				bits:Burst(22)
			end
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, 0.98, -0.2)
			s:Sound("cheer")
		end,
	},
	beat(3.2, "encore.one", one, "star", "wink"),
	beat(4.2, "encore.two", two, "fist", "determined"),
	beat(5.2, "encore.three", three, "flare", "laugh"),
	{
		RIDE,
		function(s)
			Away.camera(s, "encore.ride", ride)
			s.hero:Pose("cheer")
			s.hero:Face("joy")
			s:Sound("whoosh")
			s:Sound("cheer")
			for _, bits in s.state.bits do
				bits:Burst(12)
			end
		end,
	},
	{
		SHUT,
		function(s)
			s:Sound("slide")
		end,
	},
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("star")
			s.hero:Face("wink", 1)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
		end,
	},
}

local function awake(when: number): { any }
	return {
		{
			0,
			function(s)
				s.hero:Face("determined")
				s:Sound("tick")
				s:Aura(0)
			end,
		},
		{
			when * 0.5,
			function(s)
				s:Sound("tick")
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("joy", 1.2)
				s:Lift(0.8, 0.15)
				s:Shake(0.2)
			end,
		},
		{
			when + 0.3,
			function(s)
				s:Sound("thud")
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

piece.flight = { seconds = 1.6, rows = awake(0.45), budget = { particles = 40, parts = 12, lights = 0 } }
piece.far = { seconds = 1.9, rows = awake(0.7), budget = { particles = 24, parts = 20, lights = 0 } }

piece.aura = Glory.of(piece)
return piece
