--!native
--[[
	Unzipped: the sky has a zip, and she has it on her heel. Behind it the blue falls open like a jacket, and what is under it is
	the night. Somebody lives in there: a pair of eyes looks out, blinks, and thinks that it is much too bright.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, max, min = math.sin, math.max, math.min
local CARD = { line = 0, tones = false }

local function night(kit: any, kind: number): any
	return Toon.thing(kit, "zip.night" .. kind, function(w)
		local card, mix = Toon.card(w), w.Colour.mix
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, 0x1D1550)
		card:Fill({ -0.34, 0.02, 0.34, 0.02, 0.34, -1.02, -0.34, -1.02 }, 0x2C1F74)
		card:Fill({ -0.17, 0.02, 0.17, 0.02, 0.17, -1.02, -0.17, -1.02 }, 0x3F2C96)
		for i = 1, 6 do
			local u, v = (Wake.hash(i, kind) - 0.5) * 0.72, -0.06 - 0.88 * Wake.hash(i, kind + 9)
			local r = if i == 1 then 0.12 else 0.035 + 0.03 * Wake.hash(i, kind + 5)
			card:Fill(
				Toon.Brush.star(u, v, r, 0.36, 4),
				if i % 3 == 1 then 0xFFE27A elseif i % 3 == 2 then 0xFFFFFF else mix(0xFF8FD0, 0xFFFFFF, 0.3)
			)
		end
		return card.shape
	end, CARD)
end

-- Cloth with teeth on the side where the other one was. side = 1: it is the right one.
local function tape(kit: any, side: number): any
	return Toon.thing(kit, "zip.tape" .. side, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local function strip(a: number, b: number, colour: number, over: number?)
			local o = over or 0.015
			card:Fill({ a * side, o, b * side, o, b * side, -1 - o, a * side, -1 - o }, colour)
		end
		strip(-0.22, 0.5, k.ink)
		strip(-0.1, 0.4, k.main)
		strip(0.06, 0.13, k.pale)
		strip(0.26, 0.4, k.deep)
		for i = 0, 5 do
			local v = -(i + 0.5) / 6
			card:Fill(
				{ -0.52 * side, v + 0.066, 0.0, v + 0.066, 0.0, v - 0.066, -0.52 * side, v - 0.066 },
				k.ink
			)
			card:Fill({
				-0.46 * side,
				v + 0.04,
				-0.03 * side,
				v + 0.04,
				-0.03 * side,
				v - 0.04,
				-0.46 * side,
				v - 0.04,
			}, k.glow)
		end
		return card.shape
	end, CARD)
end

-- The slider: its nose goes ahead (+v), its tongue hangs behind.
local function slider(kit: any): any
	return Toon.thing(kit, "zip.slider", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local body = Toon.Brush.smooth({
			{ 0, 0.72 },
			{ 0.36, 0.56 },
			{ 0.5, 0.1 },
			{ 0.52, -0.42 },
			{ 0.2, -0.56 },
			{ 0, -0.36 },
			{ -0.2, -0.56 },
			{ -0.52, -0.42 },
			{ -0.5, 0.1 },
			{ -0.36, 0.56 },
		}, true, 3)
		card:Rim(body, 0.08, k.ink)
		card:Fill(body, k.glow)
		card:Fill(Toon.oval(-0.2, 0.42, 0.14, 0.09, 0.6), 0xFFFFFF)
		return card.shape
	end, CARD)
end

local function tongue(kit: any): any
	return Toon.thing(kit, "zip.tongue", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local path = Pals.box(-0.2, -1.15, 0.2, 0.05, 0.16)
		card:Rim(path, 0.07, k.ink)
		card:Fill(path, k.accent)
		card:Fill(Pals.box(-0.09, -1.0, 0.09, -0.62, 0.085), k.ink)
		return card.shape
	end, CARD)
end

local function peek(card: any, w: any, _c: any, mood: string)
	local mix = w.Colour.mix
	local body = Toon.Brush.smooth({
		{ -0.62, -0.6 },
		{ -0.66, 0.1 },
		{ -0.6, 0.62 },
		{ -0.36, 0.38 },
		{ 0, 0.44 },
		{ 0.36, 0.38 },
		{ 0.6, 0.62 },
		{ 0.66, 0.1 },
		{ 0.62, -0.6 },
	}, true, 3)
	card:Rim(body, 0.07, 0x140E3A)
	card:Fill(body, 0x6E4FD0)
	card:Fill(Toon.oval(0, -0.3, 0.4, 0.26), mix(0x6E4FD0, 0xFFFFFF, 0.3))
	Pals.face(card, w, { y = 0.06, size = 0.72, mood = mood, ink = 0x140E3A })
end

return {
	id = "zip",
	slot = "trail",
	name = "Unzipped",
	line = "The sky was only a jacket. You left it open.",
	set = "yellowrooms",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 22, parts = 40, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, sky = {}, left = {}, right = {}, peeks = {} }
		state.wake = Wake.new(kit, { every = 2.7, long = if kit.own then 21 else 15, flow = 15, from = 2.0 })
		for i = 1, if kit.own then 9 else 7 do
			state.sky[i] = night(kit, i % 3 + 1)
			state.left[i], state.right[i] = tape(kit, -1), tape(kit, 1)
			if i % 3 == 0 then
				Toon.rest()
			end
		end
		state.slider, state.tongue = slider(kit), tongue(kit)
		state.face = Pals.moods(kit, "zip.face", { "happy", "open", "blink" })
		for i = 1, if kit.own then 2 else 1 do
			state.peeks[i] = Pals.moods(kit, "zip.peek", { "oh", "blink", "sulk" }, peek)
		end
		state.spot = kit:Point()
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 22,
			rate = 16,
			life = { 0.5, 1.1 },
			speed = { 1, 4 },
			size = { { 0, 0 }, { 0.25, 0.5 }, { 1, 0 } },
			colour = { 0xFFE27A, 0xFFFFFF, 0xFFB0E0 },
			from = "ball",
			gravity = 5,
			spin = { -90, 90 },
			glow = 0.3,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale, long = kit.time, wake.scale, wake.long
		if wake.shown == 0 then
			for _, list in
				{
					state.sky,
					state.left,
					state.right,
					state.peeks,
					{ state.slider, state.tongue, state.face },
				}
			do
				for _, thing in list do
					thing:Hide()
				end
			end
			state.stars:Rate(0)
			return
		end
		-- It opens fast, and at its end the sky grows together again.
		local function open(s: number): number
			local rise = Ease.soft(min(max(s - 0.3 * scale, 0) / (5.5 * scale), 1))
			local fall = Ease.soft(min(max(long * 1.02 - s, 0) / (6 * scale), 1))
			return (0.14 + 1.15 * rise * fall) * (1 + 0.05 * sin(t * 4 - s))
		end
		wake:Band(state.sky, {
			wide = function(s)
				return 2 * open(s) + 0.1
			end,
		})
		for side, list in { [-1] = state.left, [1] = state.right } do
			wake:Band(list, {
				wide = 0.62,
				near = 0.05 * scale,
				side = function(s)
					return side * (open(s) + 0.1) * scale
				end,
			})
		end
		local grown = min(1, long / 2) * scale
		local own = wake:At(0.25 * scale) * CFrame.new(0, 0, -0.22)
		state.slider:Put(own, V(1.15, 1.15, 0.3) * grown)
		state.tongue:Put(
			own
				* CFrame.new(0, 0.1 * scale, -0.1)
				* CFrame.Angles(0, 0, 0.5 * sin(t * 9) + 0.25 * sin(t * 23)),
			V(1, 1, 0.3) * grown
		)
		state.face:Show(
			if t % 2.3 < 0.12 then "blink" elseif t % 4.1 > 3 then "open" else "happy",
			wake:Upright(0.05 * scale) * CFrame.new(0, 0, -0.42),
			V(0.62, 0.62, 0.3) * grown
		)
		local used = 0
		for _, mark in wake.marks do
			if
				mark.id % 4 == 1
				and used < #state.peeks
				and mark.s > 4.5 * scale
				and mark.s < long - 1.5 * scale
			then
				used += 1
				local which = state.peeks[mark.id // 4 % #state.peeks + 1]
				local up = Ease.pop((mark.s - 4.5 * scale) / wake.flow, 0.8)
					* (1 - Ease.into(Ease.at(mark.s, long - 5 * scale, long - 1.5 * scale)))
				local p = (t + mark.id) % 1.3
				which:Show(
					if p < 0.14 then "blink" elseif mark.id % 8 == 1 then "oh" else "sulk",
					wake:Upright(mark.s, 0.12 * scale * sin(t * 3 + mark.id)) * CFrame.new(0, 0, -0.1),
					V(1.5, 1.5 * (0.94 + 0.06 * sin(t * 7)), 0.3) * up * scale
				)
				which.seen = t
			end
		end
		for _, which in state.peeks do
			if which.seen ~= t then
				which:Hide()
			end
		end
		kit:Put(state.spot, wake:At(long * 0.5))
		state.stars:Rate(if long > 4 * scale then 1 else 0)
	end,
}
