--!native
--[[
	Say Aah: somebody has stepped on the tube. The toothpaste comes out for as long as the sky is wide, in three stripes; a tooth with
	a crown rides on it, and a brush runs after it and scrubs what it can reach.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, abs, min, max = math.sin, math.abs, math.min, math.max
local CARD = { line = 0, tones = false }

local MINT = 0x5FD9C0

local function stripe(kit: any): any
	return Toon.thing(kit, "paste.stripe", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, k.ink)
		for i, colour in { 0xFFFFFF, k.main, 0xFFFFFF, MINT, 0xFFFFFF } do
			local a = -0.45 + (i - 1) * 0.18
			card:Fill({ a, 0.02, a + 0.18, 0.02, a + 0.18, -1.02, a, -1.02 }, colour)
		end
		card:Line({ { -0.34, -0.16 }, { -0.34, -0.7 } }, { 0.02, 0.07, 0.02 }, 0xDDEBFF, 1)
		card:Line({ { 0.36, -0.3 }, { 0.36, -0.86 } }, { 0.02, 0.06, 0.02 }, 0xDDEBFF, 1)
		return card.shape
	end, CARD)
end

local function tip(kit: any): any
	return Toon.thing(kit, "paste.tip", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local function blob(r: number): any
			return Toon.Brush.smooth({
				{ r, 0.04 },
				{ r * 1.1, -0.2 },
				{ r * 0.6, -0.42 },
				{ r * 0.24, -0.62 },
				{ -0.04, -0.9 * r / 0.5 },
				{ -r * 0.44, -0.5 },
				{ -r * 1.05, -0.26 },
				{ -r, 0.04 },
			}, true, 3)
		end
		card:Fill(blob(0.5), k.ink)
		card:Fill(blob(0.45), 0xFFFFFF)
		card:Line({ { -0.18, 0.03 }, { -0.2, -0.24 }, { -0.06, -0.6 } }, { 0.18, 0.15, 0.03 }, k.main, 3)
		card:Line({ { 0.18, 0.03 }, { 0.2, -0.2 }, { 0.02, -0.56 } }, { 0.18, 0.13, 0.03 }, MINT, 3)
		return card.shape
	end, CARD)
end

-- Its mouth at 0, down; it is squeezed in the middle.
local function tube(kit: any, squeezed: number): any
	return Toon.thing(kit, "paste.tube" .. squeezed, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Pals.box(-0.5, -0.1, 0.5, 0.4, 0.1), k.ink)
		card:Fill(Pals.box(-0.4, 0, 0.4, 0.32, 0.07), k.glow)
		local waist = if squeezed == 1 then 0.98 else 0.62
		local body = Toon.Brush.smooth({
			{ -0.5, 0.36 },
			{ -0.94, 0.8 },
			{ -waist, 1.5 },
			{ -1.02, 2.3 },
			{ 1.02, 2.3 },
			{ waist, 1.5 },
			{ 0.94, 0.8 },
			{ 0.5, 0.36 },
		}, true, 3)
		card:Rim(body, 0.11, k.ink)
		card:Fill(body, 0xFFFFFF)
		card:Fill({ -0.96, 2.0, 0.96, 2.0, 0.98, 2.24, -0.98, 2.24 }, k.main)
		local fold = Pals.box(-1.16, 2.2, 1.16, 2.56, 0.08)
		card:Rim(fold, 0.1, k.ink)
		card:Fill(fold, w.Colour.mix(k.main, k.ink, 0.2))
		card:Line({ { -0.6, 0.62 }, { 0, 0.52 }, { 0.6, 0.62 } }, { 0.05, 0.14, 0.05 }, MINT, 3)
		Pals.face(
			card,
			w,
			{ y = 1.42, size = 0.84, mood = if squeezed == 1 then "smile" else "oh", ink = k.ink }
		)
		return card.shape
	end, CARD)
end

local function tooth(kit: any): any
	return Toon.thing(kit, "paste.tooth", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local crown = { -0.44, 0.5, -0.54, 1.06, -0.22, 0.8, 0, 1.16, 0.22, 0.8, 0.54, 1.06, 0.44, 0.5 }
		card:Rim(crown, 0.09, k.ink)
		card:Fill(crown, k.glow)
		local body = Toon.Brush.smooth({
			{ -0.7, 0.3 },
			{ -0.4, 0.62 },
			{ 0, 0.5 },
			{ 0.4, 0.62 },
			{ 0.7, 0.3 },
			{ 0.6, -0.3 },
			{ 0.4, -0.9 },
			{ 0.14, -0.46 },
			{ -0.14, -0.46 },
			{ -0.4, -0.9 },
			{ -0.6, -0.3 },
		}, true, 3)
		card:Rim(body, 0.1, k.ink)
		card:Fill(body, 0xFFFFFF)
		card:Fill(Toon.oval(-0.46, 0.3, 0.1, 0.17, 0.4), 0xDDEBFF)
		for side = -1, 1, 2 do
			card:Line({ { side * 0.66, 0 }, { side * 1.02, 0.24 } }, 0.18, k.ink, 1)
			card:Line({ { side * 0.66, 0 }, { side * 1.02, 0.24 } }, 0.08, 0xFFFFFF, 1)
		end
		Pals.face(card, w, { y = 0.1, size = 0.66, mood = "happy", ink = k.ink })
		return card.shape
	end, CARD)
end

-- It lies across, bristles down; its head at the left. Two studs long
local function brush(kit: any): any
	return Toon.thing(kit, "paste.brush", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local colour = k.accent
		for i = 0, 5 do
			local u = -1.3 + i * 0.27
			local tuft = Pals.box(u - 0.12, -0.72, u + 0.12, 0, 0.06)
			card:Rim(tuft, 0.07, k.ink)
			card:Fill(tuft, if i % 2 == 0 then 0xFFFFFF else MINT)
		end
		local handle = Toon.Brush.smooth({
			{ -1.56, 0.24 },
			{ -1.3, 0.5 },
			{ -0.2, 0.52 },
			{ 0.3, 0.3 },
			{ 1.6, 0.5 },
			{ 2.1, 0.76 },
			{ 2.2, 0.44 },
			{ 1.7, 0.12 },
			{ 0.3, -0.04 },
			{ -0.2, -0.06 },
			{ -1.3, -0.06 },
		}, true, 3)
		card:Rim(handle, 0.11, k.ink)
		card:Fill(handle, colour)
		card:Line({ { 0.7, 0.24 }, { 1.7, 0.42 } }, { 0.04, 0.1, 0.04 }, 0xFFFFFF, 1)
		local face = Toon.oval(-0.72, 0.36, 0.62, 0.5)
		card:Rim(face, 0.1, k.ink)
		card:Fill(face, colour)
		Pals.face(card, w, { x = -0.72, y = 0.42, size = 0.6, mood = "grr", ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "paste",
	slot = "trail",
	name = "Say Aah",
	line = "Three minutes, twice a day, and once around the sky.",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 28, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, stripes = {} }
		state.wake = Wake.new(kit, { every = 1.9, long = if kit.own then 19 else 15, flow = 11, from = 3.1 })
		for i = 1, if kit.own then 13 else 11 do
			state.stripes[i] = stripe(kit)
		end
		state.tip = tip(kit)
		state.tube = Toon.flip(kit, { tube(kit, 1), tube(kit, 2) })
		Toon.rest()
		state.tooth, state.brush = tooth(kit), brush(kit)
		state.spot = kit:Point()
		state.foam = kit:Spray(state.spot, {
			sprite = "bubble",
			n = 28,
			rate = 24,
			life = { 0.5, 1.0 },
			speed = { 2, 5 },
			size = { { 0, 0.2 }, { 0.3, 0.6 }, { 0.95, 0.7 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xDFFBF4 },
			from = "ball",
			gravity = -1,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local function bend(s: number): number
			return 0.34 * scale * min(s / (4 * scale), 1) * sin(s * 0.62 / scale - t * 2.4)
		end
		local last = max(wake.long - 1.3 * scale, 0)
		wake:Band(state.stripes, { wide = 1.5, side = bend, to = last })
		if last > 1.5 * scale then
			state.tip:Put(wake:At(last) * CFrame.new(-bend(last), 0, -0.04), V(1.5, 1.5, 0.3) * scale)
		else
			state.tip:Hide()
		end
		local size = min(1, wake.long / (4 * scale)) * scale
		if wake.shown > 0 and size > 0.05 then
			local press = sin(t * 7)
			local own = wake:At(0) * CFrame.new(0, 0, -0.3)
			state.tube:Show(
				if press > 0 then 2 else 1,
				own * CFrame.Angles(0, 0, 0.07 * sin(t * 5)),
				V(0.72 * (1 - 0.06 * press), 0.72 * (1 + 0.06 * press), 0.3) * size
			)
		else
			state.tube:Hide()
		end
		local seat = if wake.near > 0.5 then 2.7 else 4.4
		size = wake:Seat(seat)
		if size > 0 then
			state.tooth:Put(
				wake:Upright(seat * scale, bend(seat * scale), (0.42 + 0.1 * abs(sin(t * 6))) * scale)
					* CFrame.new(0, 0, -0.32)
					* CFrame.Angles(0, 0, 0.16 * sin(t * 4.4)),
				V(0.96, 0.96, 0.3) * size
			)
		else
			state.tooth:Hide()
		end
		-- The brush: to and fro, as one is told to, and it still never catches up.
		local far = if wake.near > 0.5 then 4.9 else 9.6
		size = wake:Seat(far)
		if size > 0 then
			local own = wake:Upright(
				far * scale,
				bend(far * scale) + 0.42 * scale * sin(t * 13),
				0.62 * scale
			) * CFrame.new(0, 0, -0.5) * CFrame.Angles(0, 0, 0.1 + 0.06 * sin(t * 13 + 1))
			state.brush:Put(own * CFrame.new(-0.3 * scale, 0, 0), V(0.92, 0.92, 0.3) * size)
			kit:Put(state.spot, own * CFrame.new(0.6 * scale, -0.6 * scale, 0))
			state.foam:Rate(1)
		else
			state.brush:Hide()
			state.foam:Rate(0)
		end
	end,
}
