--!native
--[[
	Next Please: a belt runs behind her with sushi on small plates. The salmon sleeps under itself. The wasabi is in a bad mood.
	At the end sits a cat with chopsticks and lets nothing pass.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, abs, min, max = math.sin, math.abs, math.min, math.max
local CARD = { line = 0, tones = false }

local function belt(kit: any): any
	return Toon.thing(kit, "sushi.belt", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, k.ink)
		card:Fill({ -0.46, 0.02, 0.46, 0.02, 0.46, -1.02, -0.46, -1.02 }, k.main)
		card:Fill({ -0.36, 0.02, 0.36, 0.02, 0.36, -1.02, -0.36, -1.02 }, k.ink)
		for i = 0, 3 do
			local v = -i / 4
			card:Fill(
				{ -0.34, v - 0.03, 0.34, v - 0.03, 0.34, v - 0.22, -0.34, v - 0.22 },
				if i % 2 == 0 then 0x8790AE else 0x767F9E
			)
		end
		return card.shape
	end, CARD)
end

-- On its plate; the plate at -0.6
local function piece(kit: any, kind: number): any
	return Toon.thing(kit, "sushi.piece" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.oval(0, -0.62, 1.12, 0.36), k.ink)
		card:Fill(Toon.oval(0, -0.6, 1.02, 0.28), ({ 0xFFFFFF, k.glow, k.accent, 0xFFFFFF })[kind])
		card:Fill(Toon.oval(0, -0.58, 0.72, 0.16), 0xE6ECF6)
		if kind == 1 or kind == 3 then
			-- Rice, and over it a blanket of salmon, or an omelette with a belt.
			local rice = Pals.box(-0.8, -0.6, 0.8, 0.16, 0.3)
			card:Rim(rice, 0.09, k.ink)
			card:Fill(rice, 0xFFFFFF)
			local fish = Toon.Brush.smooth({
				{ -0.98, 0.0 },
				{ -0.8, 0.52 },
				{ 0, 0.68 },
				{ 0.8, 0.52 },
				{ 0.98, 0.0 },
				{ 0.6, 0.12 },
				{ 0, 0.2 },
				{ -0.6, 0.12 },
			}, true, 3)
			card:Rim(fish, 0.09, k.ink)
			card:Fill(fish, if kind == 1 then 0xFF8A5C else 0xFFD34A)
			if kind == 1 then
				for i = -1, 1 do
					card:Line(
						{ { i * 0.44 - 0.16, 0.2 }, { i * 0.44 + 0.12, 0.54 } },
						{ 0.05, 0.1, 0.05 },
						0xFFD2BC,
						2
					)
				end
			else
				local band = { -0.2, 0.7, 0.2, 0.7, 0.2, -0.6, -0.2, -0.6 }
				card:Fill(band, 0x2E4A3C)
			end
			Pals.face(card, w, {
				y = -0.16,
				size = if kind == 1 then 0.62 else 0.86,
				mood = if kind == 1 then "sleep" else "smile",
				ink = if kind == 1 then k.ink else k.ink,
			})
		elseif kind == 2 then
			local roll = Toon.oval(0, 0.04, 0.72, 0.7)
			card:Rim(roll, 0.09, k.ink)
			card:Fill(roll, 0x2E4A3C)
			card:Fill(Toon.oval(0, 0.04, 0.58, 0.56), 0xFFFFFF)
			for i, colour in { 0xFF8A5C, 0x79CF58, 0xFFD34A } do
				card:Fill(Toon.oval(-0.18 + 0.18 * (i - 1), 0.4, 0.12, 0.1), colour)
			end
			Pals.face(card, w, { y = 0.06, size = 0.56, mood = "happy", ink = k.ink })
		else
			-- Wasabi: small, green, and hot.
			local lump = Toon.Brush.smooth({
				{ -0.62, -0.56 },
				{ -0.6, -0.1 },
				{ -0.3, 0.16 },
				{ -0.16, 0.56 },
				{ 0.12, 0.4 },
				{ 0.3, 0.14 },
				{ 0.62, -0.14 },
				{ 0.62, -0.56 },
				{ 0, -0.66 },
			}, true, 3)
			card:Rim(lump, 0.09, k.ink)
			card:Fill(lump, 0x9BD65A)
			for side = -1, 1, 2 do
				card:Line({
					{ side * 0.8, 0.0 },
					{ side * 0.96, 0.2 },
					{ side * 0.86, 0.38 },
					{ side * 1.02, 0.58 },
				}, { 0.05, 0.13, 0.04 }, 0xFF6A3C, 3)
			end
			Pals.face(card, w, { y = -0.14, size = 0.62, mood = "grr", ink = k.ink })
		end
		return card.shape
	end, CARD)
end

-- 1 waits, 2 grabs, 3 chews
local function cat(kit: any, step: number): any
	return Toon.thing(kit, "sushi.cat" .. step, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local body = Pals.box(-0.58, -0.94, 0.58, 0.1, 0.4)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, 0xFFB45E)
		-- A napkin.
		local cloth = Toon.Brush.smooth(
			{ { -0.46, 0.06 }, { 0.46, 0.06 }, { 0.34, -0.5 }, { 0, -0.7 }, { -0.34, -0.5 } },
			true,
			2
		)
		card:Rim(cloth, 0.06, k.ink)
		card:Fill(cloth, 0xFFFFFF)
		card:Fill(Toon.oval(0, -0.26, 0.13, 0.13), k.main)
		Pals.head(card, w, {
			kind = "cat",
			y = 0.56,
			size = 0.8,
			mood = if step == 3 then "happy" elseif step == 2 then "open" else "smile",
			ink = k.ink,
		})
		if step == 3 then
			for side = -1, 1, 2 do
				card:Fill(Toon.oval(side * 0.56, 0.3, 0.24, 0.2), 0xFFB45E)
				card:Fill(Toon.oval(side * 0.6, 0.3, 0.14, 0.1), 0xFF8FA8)
			end
		end
		local hand = if step == 2 then { -0.94, 0.34 } else { -0.74, -0.3 }
		for i = 0, 1 do
			card:Line({ hand, { hand[1] - 0.5 + i * 0.26, hand[2] + 0.86 } }, { 0.17, 0.12 }, k.ink, 1)
			card:Line({ hand, { hand[1] - 0.5 + i * 0.26, hand[2] + 0.86 } }, { 0.09, 0.05 }, 0xE8AE62, 1)
		end
		card:Line({ { -0.5, -0.3 }, hand }, 0.32, k.ink, 1)
		card:Line({ { -0.5, -0.3 }, hand }, 0.18, 0xFFB45E, 1)
		card:Fill(Toon.oval(hand[1], hand[2], 0.2, 0.2), k.ink)
		card:Fill(Toon.oval(hand[1], hand[2], 0.13, 0.13), 0xFFFFFF)
		return card.shape
	end, CARD)
end

return {
	id = "sushi",
	slot = "trail",
	name = "Next Please",
	line = "The belt never stops. Neither does the cat at the end of it.",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 12, parts = 24, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, belt = {}, pieces = {} }
		state.wake = Wake.new(kit, { every = 2.2, long = if kit.own then 20 else 15, flow = 7, from = 2.1 })
		for i = 1, if kit.own then 12 else 9 do
			state.belt[i] = belt(kit)
		end
		Toon.rest()
		for i = 1, 8 do
			state.pieces[i] = piece(kit, ({ 1, 2, 4, 3 })[(i - 1) % 4 + 1])
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.cat = Toon.flip(kit, { cat(kit, 1), cat(kit, 2), cat(kit, 3) })
		state.spot = kit:Point()
		state.crumbs = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 12,
			life = { 0.4, 0.7 },
			speed = { 3, 6 },
			size = { { 0, 0.24 }, { 0.8, 0.24 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xFF8A5C, 0x79CF58 },
			from = "ball",
			gravity = 14,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local seat = min(if wake.near > 0.5 then 5.2 else 14.6, max(wake.long / scale - 1.6, 0))
		wake:Band(state.belt, { wide = 2.2, to = min(wake.long, (seat + 0.9) * scale) })
		-- Every plate rides on its mark. The cat takes it when it arrives.
		local near = 99
		wake:Each(state.pieces, function(one, mark, share)
			local to = seat - mark.s / scale
			if to > 0 then
				near = min(near, to)
			end
			local size = min(share, 1) * scale * Ease.soft(min(max(to - 0.3, 0) / 0.5, 1))
			if size < 0.03 then
				one:Hide()
				return
			end
			one:Put(
				Toon.upright(kit, mark.place + V(0, (0.34 + 0.05 * abs(sin(t * 9 + mark.id))) * scale, 0))
					* CFrame.new(0, 0, -0.16 - (if wake.near > 0.5 then 0.03 * mark.s else 0))
					* CFrame.Angles(0, 0, 0.05 * sin(t * 5 + mark.id * 2)),
				V(0.88, 0.88, 0.3) * size
			)
		end)
		local size = wake:Seat(seat)
		if size > 0 and seat > 2 then
			-- Which plate it is at: it grabs, and then it chews.
			local grab = near < 0.75
			if state.grab and not grab then
				state.ate = t
				state.crumbs:Burst(6)
			end
			state.grab = grab
			local chew = state.ate and t - state.ate < 0.6
			local own = wake:Upright(seat * scale, 0, 0.55 * scale) * CFrame.new(0, 0, -0.45)
			state.cat:Show(
				if grab then 2 elseif chew then 3 else 1,
				own * CFrame.Angles(0, 0, if grab then 0.16 else 0.05 * sin(t * 3)),
				V(1.1, 1.1 * (if chew then 1 + 0.06 * sin(t * 26) else 1), 0.3) * size
			)
			kit:Put(state.spot, own * CFrame.new(0, 0.3 * scale, -0.2))
		else
			state.cat:Hide()
		end
	end,
}
