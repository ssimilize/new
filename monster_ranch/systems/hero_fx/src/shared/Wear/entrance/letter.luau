--!native
--[[
	Special Delivery: a fat letter comes flapping on two wings that are much too small, and lands on its bottom. A rubber stamp as
	big as a door comes down on it. It is offended. It opens, and she jumps out of it. Then it folds itself into a paper plane and flies home.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp, clamp, max, abs = math.sin, math.exp, math.clamp, math.max, math.abs
local at, soft, into, hop = Ease.at, Ease.soft, Ease.into, Ease.hop
local CARD = { line = 0, tones = false }

local LAND, STAMP, LIFT, OPEN, OUT, DOWN, FOLD, FLY = 0.6, 0.95, 1.12, 1.38, 1.5, 2.1, 2.2, 2.45
local PAPER, SHADE = 0xFFF6E4, 0xE9D8B8

-- 5.2 wide, 3.4 high, its foot at 0. back: the inside, behind her. else the front pocket, without the flap
local function envelope(kit: any, back: boolean): any
	return Toon.thing(kit, "letter.env" .. (if back then "b" else "f"), function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local sheet = Pals.box(-2.6, 0, 2.6, 3.4, 0.22)
		card:Rim(sheet, 0.14, k.ink)
		if back then
			card:Fill(sheet, k.accent)
			for i = -2, 2 do
				card:Line(
					{ { i * 0.85 - 0.7, 0.25 }, { i * 0.85 + 0.7, 3.15 } },
					0.18,
					w.Colour.mix(k.accent, 0xFFFFFF, 0.4),
					1
				)
			end
			return card.shape
		end
		card:Fill(sheet, PAPER)
		-- The edge of air mail.
		for i = 0, 9 do
			local u = -2.6 + i * 0.52
			card:Fill(
				{ u + 0.04, 0, u + 0.3, 0, u + 0.44, 0.2, u + 0.18, 0.2 },
				if i % 2 == 0 then k.main else k.accent
			)
		end
		for i = 0, 5 do
			local v = 0.3 + i * 0.52
			for side = -1, 1, 2 do
				card:Fill(
					{ side * 2.6, v, side * 2.6, v + 0.28, side * 2.4, v + 0.4, side * 2.4, v + 0.12 },
					if i % 2 == 0 then k.main else k.accent
				)
			end
		end
		card:Line({ { -2.3, 0.34 }, { -0.55, 1.62 } }, 0.07, SHADE, 1)
		card:Line({ { 2.3, 0.34 }, { 0.55, 1.62 } }, 0.07, SHADE, 1)
		return card.shape
	end, CARD)
end

-- It hangs from its upper edge at 0 down to -1; turned up it is the same thing the other way round.
local function flap(kit: any, inside: boolean): any
	return Toon.thing(kit, "letter.flap" .. (if inside then 1 else 0), function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local path = Toon.Brush.smooth({
			{ -2.5, 0 },
			{ -1.3, -0.96 },
			{ -0.3, -1.76 },
			{ 0, -1.88 },
			{ 0.3, -1.76 },
			{ 1.3, -0.96 },
			{ 2.5, 0 },
			{ 0, 0.02 },
		}, true, 2)
		card:Rim(path, 0.13, k.ink)
		card:Fill(
			path,
			if inside then w.Colour.mix(k.accent, 0xFFFFFF, 0.25) else w.Colour.mix(PAPER, 0xFFFFFF, 0.5)
		)
		if not inside then
			local seal = Toon.Brush.smooth({
				{ 0, -1.36 },
				{ 0.32, -1.08 },
				{ 0.52, -1.3 },
				{ 0.42, -1.66 },
				{ 0, -2.02 },
				{ -0.42, -1.66 },
				{ -0.52, -1.3 },
				{ -0.32, -1.08 },
			}, true, 3)
			card:Rim(seal, 0.1, k.ink)
			card:Fill(seal, k.main)
			card:Fill(Toon.oval(-0.24, -1.34, 0.12, 0.07, 0.6), 0xFFFFFF)
		end
		return card.shape
	end, CARD)
end

local function wing(kit: any, side: number): any
	return Toon.thing(kit, "letter.wing" .. side, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local path = Toon.Brush.smooth({
			{ 0, 0 },
			{ side * 0.6, 0.62 },
			{ side * 1.5, 0.86 },
			{ side * 1.36, 0.42 },
			{ side * 1.6, 0.2 },
			{ side * 1.24, -0.06 },
			{ side * 1.3, -0.36 },
			{ side * 0.7, -0.42 },
		}, true, 3)
		card:Rim(path, 0.11, k.ink)
		card:Fill(path, 0xFFFFFF)
		card:Line({ { side * 0.5, 0.2 }, { side * 1.16, 0.36 } }, 0.07, 0xC9D8F0, 1)
		card:Line({ { side * 0.5, -0.06 }, { side * 1.02, 0.02 } }, 0.07, 0xC9D8F0, 1)
		return card.shape
	end, CARD)
end

local function stamp(kit: any): any
	return Toon.thing(kit, "letter.stamp", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local wood, pale = 0xD98A4A, 0xF2B87E
		local grip = Toon.Brush.smooth({
			{ -0.42, 0.7 },
			{ -0.5, 1.5 },
			{ -0.92, 2.1 },
			{ -0.72, 2.8 },
			{ 0, 3.05 },
			{ 0.72, 2.8 },
			{ 0.92, 2.1 },
			{ 0.5, 1.5 },
			{ 0.42, 0.7 },
		}, true, 3)
		card:Rim(grip, 0.14, k.ink)
		card:Fill(grip, wood)
		card:Fill(Toon.oval(-0.34, 2.36, 0.2, 0.36, 0.2), pale)
		local plate = Pals.box(-1.5, 0.22, 1.5, 0.86, 0.18)
		card:Rim(plate, 0.14, k.ink)
		card:Fill(plate, wood)
		card:Fill(Pals.box(-1.36, 0.6, 1.2, 0.76, 0.07), pale)
		local rubber = Pals.box(-1.3, 0, 1.3, 0.24, 0.08)
		card:Rim(rubber, 0.12, k.ink)
		card:Fill(rubber, k.main)
		return card.shape
	end, CARD)
end

-- What it leaves: a paw in a ring.
local function mark(kit: any): any
	return Toon.thing(kit, "letter.mark", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local ink = w.Colour.mix(k.main, PAPER, 0.12)
		card:Ring(Toon.oval(0, 0, 0.78, 0.78), 0.12, ink)
		card:Fill(Toon.oval(0, -0.16, 0.3, 0.24), ink)
		for i = -1, 1 do
			card:Fill(Toon.oval(i * 0.32, 0.24 - 0.08 * abs(i), 0.13, 0.17), ink)
		end
		return card.shape
	end, CARD)
end

local function plane(kit: any): any
	return Toon.thing(kit, "letter.plane", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		-- Its nose to the left and up.
		local far = { -2.4, 0.5, 1.5, 1.4, 0.5, 0.1 }
		local near = { -2.4, 0.5, 1.9, -0.5, 0.5, 0.1 }
		local keel = { -2.4, 0.5, 0.5, 0.1, 0.1, -0.9 }
		for _, p in { far, keel, near } do
			card:Rim(p, 0.13, k.ink)
		end
		card:Fill(far, PAPER)
		card:Fill(keel, SHADE)
		card:Fill(near, 0xFFFFFF)
		card:Fill({ 1.0, 0.98, 1.34, 1.04, 1.5, 1.4, 1.2, 1.32 }, k.main)
		card:Fill({ 1.3, -0.22, 1.5, -0.12, 1.9, -0.5, 1.56, -0.42 }, k.accent)
		return card.shape
	end, CARD)
end

return {
	id = "letter",
	slot = "entrance",
	name = "Special Delivery",
	line = "Sent by air, stamped too hard, and you were inside.",
	tier = 3,
	seconds = 3.4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 40, parts = 18, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit) }
		state.back, state.front = envelope(kit, true), envelope(kit, false)
		state.flap = Toon.flip(kit, { flap(kit, false), flap(kit, true) })
		state.wings = { [-1] = wing(kit, -1), [1] = wing(kit, 1) }
		Toon.rest()
		state.face = Pals.moods(
			kit,
			"letter.face",
			{ "smile", "oh", "grr", "happy" },
			function(card, w, _, mood)
				Pals.face(card, w, { size = 1.25, mood = mood, ink = 0x2A1B3D })
			end
		)
		state.stamp, state.mark, state.plane, state.shade = stamp(kit), mark(kit), plane(kit), Toon.shade(kit)
		state.spot = kit:Point()
		state.spot.Size = V(3.4, 0.6, 1)
		state.hearts = kit:Spray(state.spot, {
			sprite = "heart",
			n = 20,
			life = { 0.7, 1.2 },
			speed = { 7, 14 },
			size = { { 0, 0 }, { 0.15, 0.6 }, { 0.8, 0.5 }, { 1, 0 } },
			colour = { kit.colours.main, kit.colours.accent, 0xFFFFFF, 0xFF7BA8 },
			from = "up",
			gravity = 12,
			drag = 1.5,
		})
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 20,
			life = { 0.4, 0.7 },
			speed = { 5, 10 },
			size = { { 0, 0.4 }, { 0.3, 0.9 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xF1E6D4 },
			from = "ring",
			drag = 3,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local hero = kit.hero

		-- It flaps in, much too heavy for that: it sinks between two beats.
		local s = at(t, 0, LAND)
		local x = -9 * (1 - soft(s))
		local y = 6.4 * (1 - s * s) + 0.7 * sin(t * 17) * (1 - s)
		local a, b = t - LAND, t - STAMP
		local wide, tall = Ease.squash(a, 0.4)
		if b > 0 then
			tall = 1 - 0.5 * exp(-b * 7) * math.cos(b * 19)
			wide = 1 + (1 - tall) * 0.5
		end
		if t > OUT then
			local c = t - OUT
			tall = 1 + 0.2 * exp(-c * 7) * math.cos(c * 22)
			wide = 2 - tall
		end
		local fold = at(t, FOLD, FLY)
		local shake = if t > LIFT + 0.05 and t < OPEN then 0.05 * sin(t * 50) else 0
		local own = come:At(x + shake, max(y, 0), 0)
			* CFrame.Angles(0, 0, 0.16 * sin(t * 8.5) * (1 - s) + 0.2 * (1 - s))
		local size = V(wide, tall, 0.3) * (1 - into(fold))
		-- Flat while it is shut; with room for her when it opens.
		local room = at(t, OPEN - 0.1, OPEN + 0.05)
		local behind, before = 0.12 + 0.63 * room, -0.12 - 0.98 * room
		if fold < 1 then
			state.back:Put(own * CFrame.new(0, 0, behind), size)
			state.front:Put(own * CFrame.new(0, 0, before), size)
			-- The flap goes over the edge: down, edge on, up.
			local open = soft(at(t, OPEN - 0.06, OPEN + 0.12))
			local lie = math.cos(open * math.pi)
			state.flap:Show(
				if lie > 0 then 1 else 2,
				own
					* CFrame.new(0, 3.4 * tall, if lie > 0 then before - 0.06 else behind - 0.07)
					* (if lie > 0 then CFrame.new() else CFrame.Angles(0, 0, math.pi)),
				V(size.X, max(abs(lie), 0.02) * tall * (1 - into(fold)), 0.3)
			)
			for side, one in state.wings do
				local beat = if t < LAND then 0.75 * sin(t * 34) else -0.55 + 0.1 * sin(t * 5)
				one:Put(
					own
						* CFrame.new(-side * 2.55 * wide, 2.1 * tall, behind + 0.1)
						* CFrame.Angles(0, 0, -side * beat),
					V(1, 1, 0.3) * (1 - into(fold))
				)
			end
			state.face:Show(
				if t < LAND
					then "smile"
					elseif t < STAMP then "happy"
					elseif t < LIFT + 0.05 then "oh"
					elseif t < OPEN then "grr"
					elseif t < OUT + 0.1 then "oh"
					else "happy",
				own * CFrame.new(0, 0.98 * tall, before - 0.2),
				size
			)
			if t > STAMP then
				state.mark:Put(
					own * CFrame.new(-1.55 * wide, 2.35 * tall, before - 0.07) * CFrame.Angles(0, 0, 0.22),
					size
				)
			else
				state.mark:Hide()
			end
		else
			for _, thing in
				{
					state.back,
					state.front,
					state.flap,
					state.wings[-1],
					state.wings[1],
					state.face,
					state.mark,
				}
			do
				thing:Hide()
			end
		end
		state.shade:Put(CFrame.new(come.ground + V(0, 0.03, 0)), V(2.7, 1, 1.2) * max(s * (1 - fold), 0.01))

		-- The stamp.
		if t > STAMP - 0.28 and t < LIFT + 0.4 then
			local down, up = at(t, STAMP - 0.24, STAMP), at(t, LIFT, LIFT + 0.38)
			state.stamp:Put(
				come:At(
					1.55,
					(if b < 0 then 3.4 else 3.4 * tall) - 0.9 + 9 * (1 - into(down)) + 10 * into(up),
					1.5
				) * CFrame.Angles(0, 0, -0.1 * (1 - down)),
				V(1, 1, 0.3)
			)
		else
			state.stamp:Hide()
		end

		-- She: up out of the pocket, over it, down before it.
		if t >= OUT and t < DOWN then
			local r = at(t, OUT, DOWN)
			come:She(0, -3.4 * (1 - Ease.out(clamp(r * 1.6, 0, 1))) + 4.6 * hop(clamp(r, 0.001, 0.999)), nil)
		elseif t >= DOWN and hero.Shift then
			come:Home()
		end

		-- And home.
		if t > FOLD + 0.12 then
			local f = at(t, FLY, FLY + 0.75)
			if f < 1 then
				local big = Ease.pop(t - FOLD - 0.12, 1) * (1 - 0.6 * f)
				state.plane:Put(
					come:At(
						3.2 + 1.2 * sin(f * 4) - 16 * into(f),
						1.6 + 1.0 * soft(at(t, FOLD, FLY)) + 6.5 * soft(f),
						1.2
					) * CFrame.Angles(0, 0, 0.3 * sin(f * 5)),
					V(1, 1, 0.3) * max(big, 0.01) * 0.85
				)
			else
				state.plane:Hide()
			end
		else
			state.plane:Hide()
		end

		kit:Put(state.spot, come:At(0, if t < OPEN then 0.2 else 3.2, 0.4))
		if come:Once("flap", 0.02) then
			come:Sound("flap")
		elseif come:Once("land", LAND) then
			state.dust:Burst(10)
			come:Sound("thud", 0.6)
		elseif come:Once("stamp", STAMP) then
			state.dust:Burst(8)
			come:Sound("bang", 0.8)
			come:Sound("clunk")
		elseif come:Once("cross", LIFT + 0.1) then
			come:Sound("effort", 0.6)
		elseif come:Once("open", OPEN) then
			come:Sound("unwrap")
		elseif come:Once("out", OUT) then
			come:Here("cheer", "joy", 0.9)
			state.hearts:Burst(18)
			come:Sound("pop")
			come:Sound("fanfare", 0.6)
		elseif come:Once("down", DOWN) then
			hero:Pose("land")
			come:Sound("bounce", 0.7)
		elseif come:Once("fold", FOLD + 0.1) then
			come:Sound("rustle")
		elseif come:Once("bye", FLY) then
			hero:Pose("wave")
			hero:Face("happy", 0.9)
			come:Sound("whoosh", 0.7)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
