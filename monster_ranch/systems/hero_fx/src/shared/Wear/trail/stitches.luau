--!native
--[[
	Mended: the sky had a tear, and now it has not. A needle runs in front and pulls the thread, behind it cloud is sewn to cloud,
	with patches where it was bad and a button because there was one left.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, min = math.sin, math.min
local CARD = { line = 0, tones = false }

-- Two hems that nearly touch, padded like a cloud.
local function seam(kit: any, kind: number): any
	return Toon.thing(kit, "stitches.seam" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local rim, cloth = mix(k.ink, 0x5A7FC0, 0.45), 0xF6FAFF
		for side = -1, 1, 2 do
			for i = 0, 2 do
				card:Fill(Toon.oval(side * 0.3, -(i + 0.5) / 3, 0.21, 0.2), rim)
			end
			card:Fill({ side * 0.02, 0.03, side * 0.34, 0.03, side * 0.34, -1.03, side * 0.02, -1.03 }, rim)
			for i = 0, 2 do
				card:Fill(Toon.oval(side * 0.29, -(i + 0.5) / 3, 0.165, 0.165), cloth)
			end
			card:Fill(
				{ side * 0.045, 0.03, side * 0.32, 0.03, side * 0.32, -1.03, side * 0.045, -1.03 },
				cloth
			)
			card:Fill(
				{ side * 0.045, 0.03, side * 0.12, 0.03, side * 0.12, -1.03, side * 0.045, -1.03 },
				0xC9DEF7
			)
		end
		return card.shape
	end, CARD)
end

local function cross(kit: any, kind: number): any
	return Toon.thing(kit, "stitches.cross" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local colour = if kind == 1 then k.accent else k.main
		for _, line in { { { -0.5, 0.36 }, { 0.5, -0.36 } }, { { -0.5, -0.36 }, { 0.5, 0.36 } } } do
			card:Line(line, 0.36, k.ink, 1)
		end
		for i, line in { { { -0.5, 0.36 }, { 0.5, -0.36 } }, { { -0.5, -0.36 }, { 0.5, 0.36 } } } do
			card:Line(line, 0.19, if i == 1 then w.Colour.mix(colour, k.ink, 0.2) else colour, 1)
		end
		card:Line({ { -0.4, -0.24 }, { 0.36, 0.3 } }, 0.05, w.Colour.mix(colour, k.white, 0.6), 1)
		return card.shape
	end, CARD)
end

-- 1 with stripes, 2 with dots, 3 a button with a face
local function patch(kit: any, kind: number): any
	return Toon.thing(kit, "stitches.patch" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		if kind == 3 then
			card:Fill(Toon.oval(0, 0, 0.9, 0.9), k.ink)
			card:Fill(Toon.oval(0, 0, 0.8, 0.8), k.glow)
			card:Fill(Toon.oval(0, 0, 0.62, 0.62), w.Colour.mix(k.glow, k.ink, 0.22))
			card:Fill(Toon.oval(0, -0.02, 0.58, 0.57), w.Colour.mix(k.glow, k.white, 0.25))
			card:Fill(Toon.oval(-0.46, 0.52, 0.17, 0.08, 0.7), k.white)
			Pals.face(card, w, { y = 0.02, size = 0.66, mood = "smile", ink = k.ink })
			return card.shape
		end
		local r = 0.78
		local square = Pals.box(-r, -r, r, r, 0.14)
		card:Rim(square, 0.09, k.ink)
		local colour = if kind == 1 then k.main else k.accent
		card:Fill(square, colour)
		if kind == 1 then
			for i = -1, 1 do
				card:Fill({
					i * 0.48 - 0.1,
					r - 0.04,
					i * 0.48 + 0.1,
					r - 0.04,
					i * 0.48 + 0.1,
					0.04 - r,
					i * 0.48 - 0.1,
					0.04 - r,
				}, k.pale)
				card:Fill({
					0.04 - r,
					i * 0.48 - 0.07,
					r - 0.04,
					i * 0.48 - 0.07,
					r - 0.04,
					i * 0.48 + 0.07,
					0.04 - r,
					i * 0.48 + 0.07,
				}, w.Colour.mix(k.pale, colour, 0.4))
			end
		else
			for i = 0, 4 do
				card:Fill(
					Toon.oval((i % 3 - 1) * 0.44, if i < 3 then 0.36 else -0.02 - 0.34 * (i % 2), 0.12, 0.12),
					k.white
				)
			end
			card:Fill(Toon.oval(-0.44, -0.4, 0.12, 0.12), k.white)
			card:Fill(Toon.oval(0.44, -0.4, 0.12, 0.12), k.white)
		end
		for i = 0, 11 do
			local side, share = i // 3, (i % 3 - 1) * 0.5
			local turn = CFrame.Angles(0, 0, side * math.pi / 2)
			local a, b = turn * V(share, r - 0.14, 0), turn * V(share, r + 0.18, 0)
			card:Line({ { a.X, a.Y }, { b.X, b.Y } }, 0.13, k.ink, 1)
			card:Line({ { a.X, a.Y }, { b.X, b.Y } }, 0.06, k.white, 1)
		end
		return card.shape
	end, CARD)
end

local function needle(kit: any): any
	return Toon.thing(kit, "stitches.needle", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local path = Toon.Brush.smooth({
			{ 0, 1.7 },
			{ 0.14, 0.7 },
			{ 0.2, -0.6 },
			{ 0.14, -1.06 },
			{ 0, -1.16 },
			{ -0.14, -1.06 },
			{ -0.2, -0.6 },
			{ -0.14, 0.7 },
		}, true, 3)
		card:Rim(path, 0.09, k.ink)
		card:Fill(path, 0xDFE7F5)
		card:Line({ { -0.07, 1.1 }, { -0.1, -0.4 } }, { 0.02, 0.07 }, 0xFFFFFF, 1)
		card:Fill(Toon.oval(0, -0.74, 0.08, 0.2), k.ink)
		return card.shape
	end, CARD)
end

local function thread(kit: any, side: number): any
	return Toon.thing(kit, "stitches.thread" .. side, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local way = { { 0, 0 }, { 0.62 * side, -0.24 }, { 0.42 * side, -0.62 }, { 0, -1 } }
		card:Line(way, 0.2, k.ink, 5)
		card:Line(way, 0.1, k.accent, 5)
		return card.shape
	end, CARD)
end

return {
	id = "stitches",
	slot = "trail",
	name = "Mended",
	line = "The sky had a tear. You had a needle.",
	set = "stitches",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 14, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, seam = {}, crosses = {}, patches = {} }
		state.wake = Wake.new(kit, { every = 1.7, long = if kit.own then 19 else 15, flow = 12, from = 3.3 })
		for i = 1, if kit.own then 13 else 10 do
			state.seam[i] = seam(kit, i % 2 + 1)
			state.crosses[i] = cross(kit, i % 2 + 1)
		end
		Toon.rest()
		for i = 1, 3 do
			state.patches[i] = patch(kit, i)
		end
		state.needle, state.thread = needle(kit), { thread(kit, 1), thread(kit, -1) }
		state.spot = kit:Point()
		state.fluff = kit:Spray(state.spot, {
			sprite = "puff",
			n = 14,
			rate = 10,
			life = { 0.4, 0.9 },
			speed = { 1, 4 },
			size = { { 0, 0.2 }, { 0.4, 0.5 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xDDEBFF },
			from = "ball",
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale, long = kit.time, wake.scale, wake.long
		wake:Band(state.seam, {
			wide = function(s)
				-- Still open near the needle, pulled together behind it, gone at the end.
				return 1.6
					* min(1, 0.45 + s / (3 * scale))
					* min(1, 0.1 + math.max(0, long - s) / (2.5 * scale))
			end,
		})
		wake:Each(state.crosses, function(one, mark, share)
			local pull = Ease.pop((mark.age - 0.08) / 0.3, 0.8)
			one:Put(
				wake:At(mark.s) * CFrame.new(0, 0, -0.08),
				V(0.95 * (1.5 - 0.5 * pull), 0.95 * pull, 0.3) * share * scale
			)
		end)
		local size = wake:Seat(0.6)
		if size > 0 then
			-- In, out, in, out: it dives from one side to the other.
			local beat = t * 5
			local side = sin(beat)
			local own = wake:At(-0.5 * scale)
				* CFrame.new(-0.62 * side * scale, 0, -0.3)
				* CFrame.Angles(0, 0, 0.5 * math.cos(beat))
			state.needle:Put(own, V(1, 1, 0.3) * size)
			local eye = own * CFrame.new(0, -0.74 * scale, 0.06)
			local at = wake:At(1.0 * scale) * CFrame.new(0, 0, -0.16)
			local which = if side > 0 then 1 else 2
			local reach = (eye.Position - at.Position).Magnitude
			state.thread[which]:Put(Toon.along(kit, eye.Position, at.Position), V(size * 0.9, reach, 0.3))
			state.thread[3 - which]:Hide()
			kit:Put(state.spot, own)
			state.fluff:Rate(1)
		else
			state.needle:Hide()
			state.thread[1]:Hide()
			state.thread[2]:Hide()
			state.fluff:Rate(0)
		end
		for i, one in state.patches do
			local found = nil
			for _, mark in wake.marks do
				if mark.id % 15 == i * 5 - 1 and mark.s < long - 0.6 * scale then
					found = mark
				end
			end
			if found and size > 0 then
				local open = Ease.pop((found.age - 0.15) / 0.4, 1) * min(1, (long - found.s) / (2.2 * scale))
				local side = if i == 2 then 0.5 else -0.45
				one:Put(
					Toon.upright(kit, found.place - found.x * side * scale)
						* CFrame.new(0, 0, -0.22)
						* CFrame.Angles(0, 0, 0.25 * (i - 2) + 0.08 * sin(t * 6 + i)),
					V(1, 1, 0.3) * math.max(open, 0.01) * scale * (if i == 3 then 0.8 else 0.95)
				)
			else
				one:Hide()
			end
		end
	end,
}
