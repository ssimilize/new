--!native
--[[
	Raid. A pointer clicks on her, a window opens and is the whole picture: her room at night, a desk, three who look on, one of
	them asleep. She yawns. Pling. Four. Twelve. The number runs, speech bubbles pop up until there is nothing else. Then it is
	quiet: one small cat sits on her desk. And behind her, in the dark, the wall is full of eyes. They have all come: a mountain
	of cats lifts her into the sky, hearts as large as houses, windows open everywhere, each with a cat. A million. And then all of
	them fall asleep, and she does too. Only the small one is awake; it hangs on the cord, click, the screen goes off.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Chat = require(Build.Chat)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Room = require(Build.Room)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, pi, clamp, exp, abs, floor, min, max =
	math.sin, math.cos, math.rad, math.pi, math.clamp, math.exp, math.abs, math.floor, math.min, math.max
local at, soft, into, pop, hop = Ease.at, Ease.soft, Ease.into, Ease.pop, Ease.hop

local CLICK, HALL, PING, RUN, FLOOD, QUIET, EYES = 0.18, 0.44, 1.25, 1.55, 2.25, 2.72, 3.3
local BORN, NAME, SLEEP, CORD, SHUT, DAY = 3.85, 4.45, 5.5, 6.3, 6.85, 7.1
local TOP = 8.6 -- so high the mountain carries her
local NUMBERS = {
	{ 0, "3" },
	{ PING, "4" },
	{ RUN, "12" },
	{ RUN + 0.2, "87" },
	{ RUN + 0.4, "640" },
	{ RUN + 0.6, "9 001" },
	{ RUN + 0.8, "88 888" },
	{ EYES, "999 999" },
	{ BORN + 0.25, "1 000 000" },
	{ SLEEP + 0.45, "z z z" },
}
-- The bubbles: right in the picture, up, near; how large; when; kind, mood.
local TALK = {
	{ -4.6, 3.1, -1.5, 0.85, HALL + 0.05, 1, "sleep" },
	{ 4.7, 4.3, -1.5, 0.8, HALL + 0.15, 3, "hi" },
	{ -4.4, 5.6, -1.8, 0.7, HALL + 0.25, 4, "hi" },
	{ 3.5, 6.1, 0.2, 1.15, PING, 2, "wow" },
	{ -3.3, 6.6, 0.4, 1.05, RUN, 3, "wow" },
	{ -3.6, 4.4, 1.6, 1.1, RUN + 0.2, 1, "love" },
	{ 3.2, 4.1, 1.8, 1.1, RUN + 0.33, 4, "wow" },
	{ 1.7, 6.5, 2.0, 0.95, RUN + 0.45, 3, "cross" },
	{ -1.9, 6.3, 2.3, 0.95, RUN + 0.55, 2, "shy" },
	{ -2.4, 3.2, 3.4, 0.95, RUN + 0.63, 4, "hi" },
	{ 2.3, 3.1, 3.6, 0.95, RUN + 0.7, 1, "wow" },
}
-- Windows in the sky: right, up, near, size, coat, when after BORN.
local PANES = {
	{ -11, 15.2, -9, 2.3, 2, 0.12 },
	{ 11.2, 16.4, -10, 2.5, 5, 0.2 },
	{ -14, 8.2, -8, 1.9, 3, 0.3 },
	{ 14.2, 9.2, -8, 2.0, 1, 0.36 },
	{ -5.2, 19.5, -13, 2.2, 6, 0.44 },
	{ 5.4, 20.6, -13, 2.0, 4, 0.52 },
}
-- Her hearts, three to each side, as large as houses.
local WINGS = { { 4.3, 3.6, 2.3 }, { 6.9, 1.6, 1.6 }, { 8.6, -0.4, 1.0 } }

-- ─── The places ──────────────────────────────────────────────────────────────────────

local function hash(i: number, n: number): number
	local x = sin(i * 71.3 + n * 39.7) * 7331.77
	return x - floor(x)
end

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end

-- Something of blocks on the wall of a dome: each block by itself, or a large one would be bent into the wall.
local function mosaic(
	room: any,
	rows: { string },
	colours: any,
	cell: number,
	turn: number,
	up: number,
	depth: number
)
	for i, row in rows do
		for n = 1, #row do
			local own = colours[string.sub(row, n, n)]
			if own then
				local u, v = (n - 0.5 - #row / 2) * cell, (#rows / 2 - i + 0.5) * cell
				local half = cell / 2 + 0.01
				room:Draw(
					{ u - half, v - half, u + half, v - half, u + half, v + half, u - half, v + half },
					turn,
					up,
					own,
					depth
				)
			end
		end
	end
end

local CLOUD = { "...cccc.....", ".cccccccc...", "cccccccccccc", "ssccsssccsss" }

local function night(kit: any, dark: boolean): any
	return Toon.thing(kit, "streamcat.night" .. tostring(dark), function(w, c)
		local mix, k = w.Colour.mix, Chat.colours(w, c)
		local room = Room.new(w, { far = 44, sides = 40 })
		local much = if dark then 0.12 else 1
		local base = mix(k.ink, k.night, 0.5)
		local function lit(colour: number, share: number?): number
			return mix(base, colour, (share or 1) * much)
		end
		-- (many rows: between two of them the wall is flat, and would hide what is drawn on it)
		local rows: { any } = { { -20, lit(k.violet, 0.5) } }
		for up = 0, 60, 5 do
			table.insert(rows, { up, lit(k.violet, 0.56 - 0.4 * up / 60) })
		end
		table.insert(rows, { 90, base })
		room:Wall(rows)
		-- A thing on the wall in pieces, so that it follows it.
		local function plate(
			turn: number,
			up: number,
			u0: number,
			v0: number,
			u1: number,
			v1: number,
			colour: number,
			depth: number
		)
			local across, high = math.ceil((u1 - u0) / 2.4), math.ceil((v1 - v0) / 2.4)
			for i = 0, across - 1 do
				for n = 0, high - 1 do
					room:Draw(
						box(
							u0 + (u1 - u0) * i / across,
							v0 + (v1 - v0) * n / high,
							u0 + (u1 - u0) * (i + 1) / across,
							v0 + (v1 - v0) * (n + 1) / high
						),
						turn,
						up,
						colour,
						depth
					)
				end
			end
		end
		if not dark then
			-- A tube of pink light runs round the room, and shines on the wall.
			for i = 0, 40 do
				local turn = 100 + i * 4
				for n, own in
					{
						{ 3.6, lit(k.pink, 0.2) },
						{ 2.2, lit(k.pink, 0.36) },
						{ 1.0, lit(k.pink, 0.6) },
						{ 0.32, k.rose },
					}
				do
					room:Draw(box(-1.62, -own[1], 1.62, own[1]), turn, 28, own[2], 0.2 + n * 0.1)
				end
			end
			-- A window with the town at night.
			plate(153, 14, -6.6, -6.2, 6.6, 6.2, k.ink, 0.7)
			plate(153, 14, -6.0, -5.6, 6.0, 5.6, 0x2C3C8C, 0.9)
			room:Draw(Toon.Brush.oval(3.2, 2.9, 1.5, 1.5, 0, 2), 153, 14, 0xFFF3C4, 1.2)
			room:Draw(Toon.Brush.oval(2.5, 3.3, 1.2, 1.2, 0, 2), 153, 14, 0x2C3C8C, 1.3)
			for i = 0, 6 do
				local tall = 1.8 + 4.2 * hash(i, 3)
				plate(153, 14, -6.0 + i * 1.72, -5.6, -4.4 + i * 1.72, -5.6 + tall, 0x171B4C, 1.4)
				for n = 0, floor(tall / 1.1) - 1 do
					for x = 0, 1 do
						if hash(i * 7 + n + x * 50, 5) > 0.4 then
							room:Draw(
								box(
									-5.75 + i * 1.72 + x * 0.65,
									-5.2 + n * 1.1,
									-5.35 + i * 1.72 + x * 0.65,
									-4.7 + n * 1.1
								),
								153,
								14,
								if hash(i + n, 6) > 0.6 then k.pink else 0xFFD879,
								1.5
							)
						end
					end
				end
			end
			plate(153, 14, -0.25, -5.6, 0.25, 5.6, k.ink, 1.6)
			plate(153, 14, -6.0, 0.6, 6.0, 1.0, k.ink, 1.6)
			-- Shelves with what she likes, and a heart that shines.
			for i, up in { 6, 16 } do
				plate(213, up, -6.6, -0.6, 6.6, 0.05, k.ink, 0.7)
				plate(213, up, -6.5, -0.42, 6.5, -0.12, lit(k.lilac, 0.85), 0.9)
				local x = -6
				for n = 1, 11 do
					local wide, tall = 0.6 + 0.75 * hash(n + i * 20, 1), 2 + 2.2 * hash(n + i * 20, 2)
					if x + wide < 6.3 then
						plate(213, up, x - 0.13, 0, x + wide + 0.13, tall + 0.13, k.ink, 1.0)
						plate(
							213,
							up,
							x,
							0.05,
							x + wide,
							tall,
							lit(({ k.pink, k.aqua, k.cream, k.lilac, k.peach })[(n + i) % 5 + 1], 0.88),
							1.1
						)
					end
					x += wide + 0.36
				end
			end
			mosaic(room, Chat.HEART, { p = k.pink, w = 0xFFFFFF, s = lit(k.pink, 0.75) }, 0.72, 193, 19, 0.8)
		end
		room:Floor({
			{ 0, lit(k.lilac, 0.55) },
			{ 5, lit(k.lilac, 0.45) },
			{ 5, lit(k.violet, 0.45) },
			{ 44, lit(k.violet, 0.3) },
		})
		return room.shape
	end, Room.PLAIN)
end

local function sky(kit: any): any
	return Toon.thing(kit, "streamcat.sky", function(w, c)
		local mix, k = w.Colour.mix, Chat.colours(w, c)
		local room = Room.new(w, { far = 44, sides = 40 })
		-- A sky in steps, as on an old screen.
		local low, high = 0xC9FFF0, 0x0F9FC4
		local rows: { any } = { { -20, 0x9EF2E4 } }
		for i = 0, 6 do
			local own = mix(low, high, (i / 6) ^ 0.9)
			table.insert(rows, { 2 + i * 9, own })
			table.insert(rows, { 2 + (i + 1) * 9, own })
		end
		table.insert(rows, { 90, high })
		room:Wall(rows)
		-- Rays from behind her.
		for i = 0, 12 do
			local a = rad(-4 + i * 15.7)
			room:Beam(
				{ 180 + 9 * cos(a), 16 + 9 * sin(a) },
				{ 180 + 84 * cos(a), min(16 + 66 * sin(a), 84) },
				1.6,
				10,
				mix(low, 0xFFFFFF, 0.65),
				mix(high, 0xFFFFFF, 0.16),
				0.2
			)
		end
		local cloud = { c = 0xFFFFFF, s = mix(low, k.lilac, 0.55) }
		for i, row in
			{
				{ 128, 12, 1.5 },
				{ 150, 30, 1.0 },
				{ 207, 27, 1.1 },
				{ 236, 13, 1.6 },
				{ 176, 44, 0.9 },
				{ 101, 28, 1.2 },
				{ 262, 30, 1.2 },
			}
		do
			mosaic(room, CLOUD, cloud, row[3], row[1], row[2], 0.6 + i * 0.05)
		end
		-- And far away more windows, more than one can count.
		for i = 1, 26 do
			local turn, up = 180 + (hash(i, 1) - 0.5) * 170, 8 + 44 * hash(i, 2)
			local size = 0.7 + 0.8 * hash(i, 3)
			local coat = Chat.coats(w, k)[i % 6 + 1]
			room:Draw(box(-1.25 * size, -size, 1.25 * size, size), turn, up, k.ink, 1.0)
			room:Draw(box(-1.1 * size, 0.55 * size, 1.1 * size, 0.85 * size), turn, up, k.lilac, 1.1)
			room:Draw(
				box(-1.1 * size, -0.85 * size, 1.1 * size, 0.5 * size),
				turn,
				up,
				if i % 2 == 0 then k.cream else k.rose,
				1.1
			)
			room:Draw({
				-0.7 * size,
				-0.85 * size,
				0.7 * size,
				-0.85 * size,
				0.62 * size,
				0.3 * size,
				0.35 * size,
				0.02 * size,
				-0.35 * size,
				0.02 * size,
				-0.62 * size,
				0.3 * size,
			}, turn, up, coat[1], 1.2)
			for s = -1, 1, 2 do
				room:Draw(
					box((s * 0.28 - 0.08) * size, -0.42 * size, (s * 0.28 + 0.08) * size, -0.2 * size),
					turn,
					up,
					k.ink,
					1.3
				)
			end
		end
		room:Floor({ { 0, 0x8FE8DC }, { 44, 0x9EF2E4 } })
		return room.shape
	end, Room.PLAIN)
end

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function desk(t: number): (Vector3, Vector3, number)
	return V(-1.2 + 0.5 * t, 4.6, 12.6 - 0.7 * t), V(0, 4.3, 0), 50
end
local function closer(t: number): (Vector3, Vector3, number)
	return V(0.2 * t, 4.6, 11.4 - 1.9 * t), V(0, 4.5, 0), 50
end
local function quiet(t: number): (Vector3, Vector3, number)
	local s = soft(clamp((t - 0.5) / 0.5, 0, 1))
	return V(0, 4.3 + 0.3 * s, 9.4 + 2.6 * s), V(0, 3.7 + 1.9 * s, -1), 48 + 8 * s
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 4)
	return V(-1.2 + 0.5 * t, 3.4 + 2.2 * s, 11.5 + 7.5 * s - 0.8 * t), V(0, 4 + 7.4 * s, -3), 64
end
local function sleep(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 1.3, 0, 1))
	return V(2.6 - 1.2 * s, TOP + 3.4, 11.4 - 1.0 * s), V(0.6, TOP + 1.7, -1), 52
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "streamcat",
	slot = "awakening",
	name = "Raid",
	line = "Three look on, one of them is asleep. Then all the cats of the world arrive at once.",
	set = "streamcat",
	tier = 5,
	seconds = 7.9,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 100, parts = 95, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	c.hair, c.tip = mix(c.hair, 0xFF5FA8, 0.72), mix(c.tip, 0x7DF6EA, 0.85)
	c.main, c.second = mix(c.main, 0xFF9AD2, 0.8), mix(c.second, 0x5A1E8C, 0.55)
	c.accent, c.glow = mix(c.accent, 0x20C8DC, 0.9), mix(c.glow, 0x8FFFF2, 0.8)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye, new.face.eye2 = 0xF0409C, 0xFFD0EC
	return new
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.spot.Size = V(if as == "film" then 12 else 4, 2, 2)
	state.hearts = kit:Spray(state.spot, {
		sprite = "heart",
		n = if as == "film" then 40 elseif as == "flight" then 16 else 14,
		life = { 0.8, 1.7 },
		speed = if as == "film" then { 8, 22 } else { 4, 9 },
		size = { { 0, 0 }, { 0.12, if as == "film" then 1.1 else 0.5 }, { 0.75, 0.8 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0xFF7CC0, 0xFFB6DC, 0x35CBD6 },
		from = "up",
		spread = 60,
		gravity = 9,
		drag = 1.2,
		spin = { -60, 60 },
		glow = 0.6,
		behind = 1.5,
	})
	state.soft = if as == "film" then Away.soft(kit) else nil
	if as == "flight" then
		-- Three who hold on to her and to each other.
		state.chain = { Chat.hang(kit, 1, "wow"), Chat.hang(kit, 4, "joy"), Chat.hang(kit, 2, "wow") }
		return state
	end
	state.wings = {}
	for i = 1, 3 do
		state.wings[i] = Chat.heart(kit, i)
		state.wings[i + 3] = Chat.heart(kit, i)
	end
	state.small = Toon.flip(kit, {
		Chat.cat(kit, 1, "wow"),
		Chat.cat(kit, 1, "joy"),
		Chat.cat(kit, 1, "sleep"),
		Chat.hang(kit, 1, "joy"),
	})
	Toon.rest()
	if as == "far" then
		state.pane = Toon.flip(kit, { Chat.window(kit, 2, "wow"), Chat.window(kit, 2, "joy") })
		return state
	end
	state.pings = kit:Spray(state.spot, {
		sprite = "star",
		n = 6,
		life = { 0.25, 0.5 },
		speed = { 4, 9 },
		size = { { 0, 0.6 }, { 1, 0 } },
		colour = { 0xFFFFFF, c.accent },
		from = "ball",
		drag = 4,
		glow = 0.7,
		behind = 1,
	})
	state.arrow, state.window = Chat.arrow(kit), Chat.frame(kit)
	state.lids = { Chat.lid(kit), Chat.lid(kit, true) }
	state.beam, state.cord = Chat.beam(kit), Chat.cord(kit)
	state.halls = Toon.flip(kit, { night(kit, false), night(kit, true), sky(kit) })
	Toon.rest()
	state.chair, state.desk = Chat.chair(kit), Chat.desk(kit)
	local boards = {}
	for i, row in NUMBERS do
		boards[i] = Chat.counter(kit, row[2])
	end
	state.counter = Toon.flip(kit, boards)
	Toon.rest()
	state.talk = {}
	for i, row in TALK do
		state.talk[i] = Chat.bubble(kit, row[6], row[7], row[1] < 0)
		Toon.rest()
	end
	state.flood = Chat.flood(kit)
	Toon.rest()
	state.eyes = { Chat.eyes(kit, 1), Chat.eyes(kit, 2) }
	state.piles = {}
	for i, kind in { 1, 2, 3 } do
		local awake = Chat.pile(kit, kind, false)
		Toon.rest()
		state.piles[i] = Toon.flip(kit, { awake, Chat.pile(kit, kind, true) })
		Toon.rest()
	end
	state.panes = {}
	for i, row in PANES do
		state.panes[i] =
			Toon.flip(kit, { Chat.window(kit, row[5], "joy"), Chat.window(kit, row[5], "sleep") })
		Toon.rest()
	end
	state.rain = {}
	for i = 1, 7 do
		state.rain[i] = Chat.cat(kit, i % 6 + 1, "wow")
		Toon.rest()
	end
	return state
end

local function beat(t: number): number
	-- As a heart does: twice, and a rest.
	local s = t % 0.9
	return 0.16 * exp(-s * 9) + (if s > 0.22 then 0.1 * exp(-(s - 0.22) * 9) else 0)
end

local function short(state: any, t: number)
	local kit = state.kit
	local hero = kit.hero
	local feet = hero:Feet()
	if state.as == "flight" then
		local place = feet * CFrame.new(0, 0.1, 0.35) * CFrame.Angles(0, pi, 0)
		local top = feet.Position + V(0, 0.15, 0)
		for i, cat in state.chain do
			local size = 1.05
				* pop(t - 0.24 - 0.14 * i, 0.75)
				* (1 - into(at(t, 1.15 + 0.1 * (3 - i), 1.4 + 0.08 * (3 - i))))
			-- The wind draws the chain backwards.
			local lean = 0.35 + 0.16 * i + 0.1 * sin(t * 7 - i * 0.8)
			local side = 0.16 * sin(t * 5 - i)
			if size > 0.05 then
				local own = CFrame.new(top) * place.Rotation * CFrame.Angles(lean, 0, side)
				cat:Put(own, V(size, size, 0.4))
				top = (own * CFrame.new(0, -1.85 * size, 0)).Position
			else
				cat:Hide()
			end
		end
		kit:Put(state.spot, feet)
	else
		local face = Toon.upright(kit, feet.Position)
		local gone = 1 - into(at(t, 1.6, 1.85))
		for i, heart in state.wings do
			local n = (i - 1) % 3 + 1
			local side = if i > 3 then 1 else -1
			local row = WINGS[n]
			local size = row[3] * 0.5 * pop(t - 0.62 - 0.08 * n, 0.65) * gone * (1 + beat(t))
			if size > 0.04 then
				heart:Put(
					face
						* CFrame.new(side * (row[1] * 0.42 + 0.5), 2.6 + row[2] * 0.55, 1.2)
						* CFrame.Angles(0, 0, side * -0.12 * n),
					V(size, size, 0.3)
				)
			else
				heart:Hide()
			end
		end
		local size = 1.9 * pop(t - 0.35, 0.7) * gone
		if size > 0.05 then
			state.pane:Show(
				if t < 0.72 then 1 else 2,
				face * CFrame.new(0, 6.9, 2.2) * CFrame.Angles(0, 0, 0.04 * sin(t * 4)),
				V(size, size, 0.3)
			)
		else
			state.pane:Hide()
		end
		-- One of them jumps out and lands on her head.
		local fall = at(t, 0.5, 0.78)
		if t > 0.5 and gone > 0.05 then
			local wide, tall = Ease.squash(max(t - 0.78, 0), 0.25)
			local top = hero:Head().Position
				+ face.LookVector * 0.45
				+ V(0, 1.75 + 2.2 * (1 - fall * fall), 0)
			state.small:Show(
				if fall < 1 then 1 else 2,
				Toon.upright(kit, top),
				V(0.62 * wide * gone, 0.62 * tall * gone, 0.4)
			)
		else
			state.small:Hide()
		end
		kit:Put(state.spot, CFrame.new(feet.Position + V(0, 2.4, 0)))
	end
	if t > (if state.as == "flight" then 0.5 else 0.7) and not state.done then
		state.done = true
		state.hearts:Burst(if state.as == "flight" then 16 else 14)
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
	state.soft:Step(eye, t, { HALL, { FLOOD + 0.2, QUIET }, BORN, { SHUT, DAY } })
	local inside = t >= HALL and t < DAY
	local bright = t >= BORN
	local function spot(x: number, y: number, z: number): CFrame
		return CFrame.new(Away.spot(ground, x, y, z)) * ground.Rotation
	end
	local lens = if eye then math.tan(rad(eye.FieldOfView or 70) / 2) / 0.7 else 1
	local function glass(x: number, y: number, deep: number): CFrame
		return eye.CFrame * CFrame.new(x, y, -deep / lens) * CFrame.Angles(0, pi, 0)
	end

	-- The pointer, the click, and the window that grows out of it.
	if eye and t < HALL + 0.05 then
		local s = Ease.out(at(t, 0, CLICK - 0.02))
		local press = if t > CLICK - 0.03 and t < CLICK + 0.08 then 0.8 else 1
		local x, y = 0.95 - 0.83 * s, -0.75 + 0.67 * s
		if t < CLICK + 0.14 then
			state.arrow:Put(glass(x, y, 1.6), V(0.3 * press, 0.3 * press, 0.1))
		else
			state.arrow:Hide()
		end
		local wide = into(at(t, CLICK, HALL - 0.04))
		if wide > 0.01 then
			state.window:Put(
				glass(0.12 * (1 - wide), -0.08 * (1 - wide) - 1.5 * wide, 1.62),
				V(0.03 + 0.97 * wide, 1.5 * wide, 0.1)
			)
		else
			state.window:Hide()
		end
	else
		state.arrow:Hide()
		state.window:Hide()
	end
	-- The end: the dark comes from above and below, a line of light, a point, gone.
	if eye and t > SHUT - 0.2 then
		local shut = into(at(t, SHUT - 0.2, SHUT - 0.02)) - soft(at(t, DAY + 0.02, DAY + 0.35))
		for i, lid in state.lids do
			local side = if i == 1 then 1 else -1
			if shut > 0.01 then
				lid:Put(glass(0, side * 1.5 * (1 - shut), 1.6), V(1, 1, 0.1))
			else
				lid:Hide()
			end
		end
		local line = at(t, SHUT - 0.12, SHUT - 0.02) * (1 - into(at(t, SHUT + 0.04, DAY - 0.06)))
		if line > 0.01 and t < DAY then
			state.beam:Put(glass(0, 0, 1.55), V(1.7 * line + 0.03, 1 + 0.6 * (1 - line), 0.1))
		else
			state.beam:Hide()
		end
	else
		state.lids[1]:Hide()
		state.lids[2]:Hide()
		state.beam:Hide()
	end

	state.halls:Show(if not inside then 0 elseif bright then 3 elseif t > EYES - 0.12 then 2 else 1, ground)
	if not inside then
		for _, list in
			{
				state.talk,
				state.eyes,
				state.piles,
				state.panes,
				state.rain,
				state.wings,
				{ state.chair, state.desk, state.counter, state.flood, state.small, state.cord },
			}
		do
			for _, thing in list do
				thing:Hide()
			end
		end
		return
	end

	-- How many look on.
	local which = 1
	for i, row in NUMBERS do
		if t >= row[1] then
			which = i
		end
	end
	if eye then
		local since = t - max(NUMBERS[which][1], HALL + 0.1)
		local size = 0.19
			* (if which == 1 then pop(since, 0.7) else 1 + 0.35 * exp(-since * 9) * abs(cos(since * 14)))
		size *= if which == 9 then 1.25 else 1
		local flat = t > FLOOD and t < QUIET
		if size > 0.01 and not flat then
			state.counter:Show(
				which,
				glass(0, 0.8 + 0.004 * sin(t * 40) * (if t > RUN and t < QUIET then 1 else 0), 1.5),
				V(size, size, 0.05)
			)
		else
			state.counter:Hide()
		end
	end

	-- Her room.
	if bright then
		state.chair:Hide()
		state.desk:Hide()
	else
		state.chair:Put(spot(0, 0, -1.6), V(1, 1, 0.4))
		state.desk:Put(spot(0, 2.05, 1.7), V(1, 1, 0.3))
	end
	for i, thing in state.talk do
		local row = TALK[i]
		local since = t - row[5]
		if since > 0 and t < QUIET then
			local size = row[4] * pop(since, 0.75)
			thing:Put(
				spot(row[1], row[2] + 0.12 * sin(t * 2.2 + i * 2), row[3])
					* CFrame.Angles(0, 0, 0.06 * sin(t * 3 + i)),
				V(size, size, 0.3)
			)
		else
			thing:Hide()
		end
	end
	-- Until there is nothing else; then all of them at once are gone.
	if eye and t > FLOOD and t < QUIET then
		local size = 0.35 + 0.65 * min(pop(t - FLOOD, 0.8), 1.06)
		state.flood:Put(glass(0, 0.01 * sin(t * 30), 1.7), V(size * 1.02, size * 1.02, 0.2))
	else
		state.flood:Hide()
	end

	-- The eyes in the dark.
	for i, thing in state.eyes do
		local since = t - EYES - 0.17 * (i - 1)
		if since > 0 and not bright then
			-- They open, and blink once.
			local open = min(pop(since, 0.5), 1.1)
				* (1 - 0.9 * hop(at(since, 0.2 + 0.05 * i, 0.32 + 0.05 * i)))
			thing:Put(
				spot(0, 0.6 + 6 * (1 - open) * 0.12, -5 - i * 2.5),
				V(1.05 + 0.12 * i, 0.12 + 0.88 * open, 0.3)
			)
		else
			thing:Hide()
		end
	end

	-- The mountain, and she on it.
	local s = t - BORN
	local up = 0
	local breath = 0
	if bright then
		up = TOP * min(pop(s, 0.42), 1.12)
		breath = if t > SLEEP then 0.1 * sin((t - SLEEP) * 3.2) else 0.12 * abs(sin(t * 6)) * exp(-s * 0.8)
	end
	for i, pile in state.piles do
		if bright then
			local rise = pop(s - 0.05 * (3 - i), 0.42)
			local asleep = t > SLEEP + 0.15 + 0.22 * (3 - i)
			-- 1 is wide and behind, 2 the mountain she sits on, 3 the edge before us.
			local x, z, wide, tall = 0, -7, 19, 13
			if i == 2 then
				z, wide, tall = -1.4, 10.5, 9.4
			elseif i == 3 then
				z, wide, tall = 5.4, 15, 9
			end
			pile:Show(
				if asleep then 2 else 1,
				spot(x, -1.2, z),
				V(
					wide,
					tall
						* rise
						* (
							1
							+ 0.012 * breath * i
							+ (if asleep then 0.012 * sin(t * 3 + i) else 0.01 * sin(t * 11 + i * 2))
						),
					0.7
				)
			)
		else
			pile:Hide()
		end
	end
	if bright then
		Away.walk(hero, 0, up - 0.35 + breath, 0, 0)
	else
		Away.walk(hero, 0, 0.35, -0.3, 0)
	end
	for i, heart in state.wings do
		if bright then
			local n = (i - 1) % 3 + 1
			local side = if i > 3 then 1 else -1
			local row = WINGS[n]
			local tired = at(t, SLEEP + 0.2, SLEEP + 0.9)
			local size = row[3]
				* pop(s - 0.12 - 0.08 * n, 0.6)
				* (1 + beat(t) * (1 - tired))
				* (1 - 0.3 * tired)
			if size > 0.05 then
				heart:Put(
					spot(
						side * (row[1] + 0.12 * sin(t * 2 + n)),
						up + 2.4 + row[2] * (1 - 0.7 * tired) + 0.2 * sin(t * 2.4 + n),
						-2.2 - 0.3 * n
					) * CFrame.Angles(0, 0, side * (0.14 * n + 0.2 * tired)),
					V(size, size, 0.4)
				)
			else
				heart:Hide()
			end
		else
			heart:Hide()
		end
	end
	for i, pane in state.panes do
		local row = PANES[i]
		local size = if bright then row[4] * pop(s - row[6], 0.65) else 0
		if size > 0.05 then
			local asleep = t > SLEEP + 0.5 + 0.08 * i
			pane:Show(
				if asleep then 2 else 1,
				spot(row[1], row[2] + 0.25 * sin(t * 1.4 + i), row[3])
					* CFrame.Angles(0, 0, 0.05 * sin(t * 1.1 + i * 2)),
				V(size, size, 0.3)
			)
		else
			pane:Hide()
		end
	end
	-- More of them fall from above.
	for i, cat in state.rain do
		local from = 0.25 + 0.19 * i
		local f = at(s, from, from + 0.62)
		if bright and s > from and s < from + 0.75 then
			local x = (hash(i, 8) - 0.5) * 19
			local z = -3 + 5.5 * hash(i, 9)
			local size = 1.25
			local small = 1 - at(s, from + 0.64, from + 0.75)
			cat:Put(
				spot(x, 24 - (24 - 3.4 - 5 * max(1 - abs(x) / 9, 0)) * f * f, z)
					* CFrame.Angles(0, 0, (hash(i, 4) - 0.5) * 5 * (1 - f)),
				V(size, size * small, 0.4)
			)
		else
			cat:Hide()
		end
	end

	-- The small one: first the only one, at the end the only one awake.
	if t > QUIET and t < BORN then
		local since = t - QUIET
		local wide, tall = Ease.squash(max(since - 0.02, 0), 0.3)
		-- It turns its head, says something, and shuts its eyes with joy.
		local mood = if since < 0.35 then 1 else 2
		local jump = if since > 0.32 then 0.18 * hop(at(since, 0.32, 0.5)) else 0
		state.small:Show(
			mood,
			spot(0, 2.72 + jump, 2.4) * CFrame.Angles(0, 0, 0.12 * sin(since * 5)),
			V(0.78 * wide, 0.78 * tall, 0.4)
		)
	elseif bright and t < CORD then
		local wide, tall = Ease.squash(max(s - 0.5, 0), 0.25)
		local fall = at(s, 0.2, 0.5)
		if s > 0.2 then
			-- On her head, where a cat belongs; later beside her.
			local down = soft(at(t, SLEEP - 0.05, SLEEP + 0.3))
			local top = hero:Head().Position + ground.LookVector * 0.5 + V(0, 1.85 + 9 * (1 - fall * fall), 0)
			local beside = Away.spot(ground, 2.3, up + 0.55, 0.9)
			local place = top:Lerp(beside, down) + V(0, 1.4 * hop(down), 0)
			state.small:Show(
				if fall < 1 then 1 elseif t < SLEEP then 2 else 1,
				CFrame.new(place) * ground.Rotation,
				V(0.72 * wide, 0.72 * tall, 0.4)
			)
		else
			state.small:Hide()
		end
	elseif bright then
		-- A jump to the cord, it hangs there, and pulls.
		local j = at(t, CORD, CORD + 0.2)
		if j < 1 then
			local from, to = Away.spot(ground, 2.3, up + 0.55, 0.9), Away.spot(ground, 3.5, up + 2.6, 0.9)
			state.small:Show(
				1,
				CFrame.new(from:Lerp(to, j) + V(0, 0.8 * hop(j), 0)) * ground.Rotation,
				V(0.72, 0.72 * (1 + 0.25 * hop(j)), 0.4)
			)
		else
			local since = t - CORD - 0.2
			local pull = 0.75 * soft(at(t, SHUT - 0.34, SHUT - 0.2))
				+ 0.16 * exp(-since * 5) * sin(since * 20)
			state.small:Show(
				4,
				spot(3.5, up + 3.7 - pull, 1.0) * CFrame.Angles(0, 0, 0.16 * sin(since * 7)),
				V(0.9, 0.9, 0.4)
			)
		end
	end
	if t > SLEEP + 0.25 then
		local down = min(pop(t - SLEEP - 0.25, 0.5), 1.05)
		local since = t - CORD - 0.2
		local pull = if since > 0
			then 0.75 * soft(at(t, SHUT - 0.34, SHUT - 0.2)) + 0.16 * exp(-since * 5) * sin(since * 20)
			else 0
		state.cord:Put(spot(3.5, up + 3.9 + 8 * (1 - down) - pull, 0.9), V(1, 1, 0.3))
	else
		state.cord:Hide()
	end
	kit:Put(state.spot, if bright then spot(0, up - 1, -1) else spot(0, 4.4, 1.2))
end

function piece.stop(state: any)
	state.kit.hero.Shift = nil
	state.kit.hero.Lift = 0
end

local function ping(when: number, sound: string): any
	return {
		when,
		function(s)
			s:Sound(sound)
		end,
	}
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s.hero:Face("sleepy")
			s:Duck(0.1, 7)
			s:Sound("slide")
			s:Aura(0)
		end,
	},
	ping(CLICK, "press"),
	ping(CLICK + 0.05, "open"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "raid.desk", desk)
			s.hero:Pose("stand")
			s.hero:Face("yawn")
			s:Sound("yawn")
		end,
	},
	{
		PING,
		function(s)
			s:Sound("ding")
			s.hero:Face("surprised")
			s.state.pings:Burst(6)
			Away.camera(s, "raid.closer", closer)
		end,
	},
	ping(RUN, "pop"),
	{
		RUN + 0.2,
		function(s)
			s:Sound("pop")
			s.hero:Face("wobble")
		end,
	},
	ping(RUN + 0.33, "tally"),
	ping(RUN + 0.45, "pop"),
	{
		RUN + 0.55,
		function(s)
			s:Sound("pop")
			s:Shake(0.2)
			s.hero:Face("shout")
			s.hero:Pose("reach")
		end,
	},
	{
		FLOOD,
		function(s)
			s:Sound("unwrap")
			s:Sound("bubble")
			s:Shake(0.3)
		end,
	},
	{
		QUIET,
		function(s)
			Away.camera(s, "raid.quiet", quiet)
			s:Sound("pop")
			s.hero:Pose("stand")
			s.hero:Face("surprised")
		end,
	},
	{
		BORN - 1,
		function(s)
			s:Sound("rise.streamcat")
		end,
	},
	{
		QUIET + 0.33,
		function(s)
			s:Sound("squeak")
			s.hero:Face("happy")
		end,
	},
	{
		EYES,
		function(s)
			s:Sound("creak")
			s.hero:Face("wobble")
			s:Lift(0.6, 0.2)
		end,
	},
	ping(EYES + 0.17, "thunder"),
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			Away.camera(s, "raid.born", born)
			s:Flash(0xBFFFF4, 0.1, 0.45)
			s:Shake(0.9)
			s:Lift(1, 0.15)
			s:Sound("awake.streamcat")
			s.state.hearts:Burst(40)
		end,
	},
	ping(BORN + 0.5, "squeak"),
	{
		NAME,
		function(s)
			Away.title(s, SLEEP - NAME - 0.05, 2.3)
			s:Sound("cheer")
			s.hero:Pose("flare")
		end,
	},
	{
		SLEEP,
		function(s)
			Away.camera(s, "raid.sleep", sleep)
			s.hero:Pose("sit")
			s.hero:Face("yawn")
			s:Lift(0.15, 0.4)
			s:Sound("yawn")
		end,
	},
	{
		SLEEP + 0.55,
		function(s)
			s.hero:Face("blink")
			s:Sound("snore")
		end,
	},
	ping(CORD, "effort"),
	ping(CORD + 0.2, "wobble"),
	{
		SHUT - 0.2,
		function(s)
			s:Sound("press")
			s:Sound("deflate")
		end,
	},
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("stand")
			s.hero:Face("sleepy", 0.8)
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
				s.hero:Face("surprised")
				s:Sound("ding")
				s:Aura(0)
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("laugh", 1.2)
				s:Lift(0.8, 0.15)
				s:Sound("awake.streamcat")
				s:Shake(0.25)
			end,
		},
		{
			when + 0.8,
			function(s)
				s:Lift(0.3, 0.4)
				s:Aura(0.8)
			end,
		},
	}
end

piece.flight = { seconds = 1.6, rows = awake(0.5), budget = { particles = 40, parts = 8, lights = 0 } }
piece.far = { seconds = 1.9, rows = awake(0.72), budget = { particles = 24, parts = 20, lights = 0 } }

piece.aura = Glory.of(piece)
return piece
