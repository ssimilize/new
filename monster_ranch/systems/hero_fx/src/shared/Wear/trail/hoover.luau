--!native
--[[
	Somebody Has To: wherever she goes there is confetti in the sky. Behind her comes a vacuum cleaner that has seen enough parties,
	and behind the vacuum cleaner there is nothing. Its plug follows; it is not in anything.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, cos, min, max, floor, pi = math.sin, math.cos, math.min, math.max, math.floor, math.pi
local CARD = { line = 0, tones = false }

local function bit(kit: any, kind: number): any
	return Toon.thing(kit, "hoover.bit" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local colour = ({ k.main, k.glow, k.accent, 0x6FD3E8 })[kind]
		local shape = if kind == 1
			then Toon.Brush.star(0, 0, 1, 0.5, 5)
			elseif kind == 2 then Pals.box(-0.9, -0.5, 0.9, 0.5, 0.2)
			elseif kind == 3 then Toon.oval(0, 0, 0.8, 0.8)
			else { -0.9, -0.7, 0.9, -0.7, 0, 0.9 }
		card:Rim(shape, 0.22, k.ink)
		card:Fill(shape, colour)
		card:Fill(Toon.oval(-0.2, 0.16, 0.2, 0.12, 0.5), 0xFFFFFF)
		return card.shape
	end, CARD)
end

-- It looks at us; its mouth is up at +0.9 (towards the confetti).
local function hoover(kit: any, mood: string, full: number): any
	return Toon.thing(kit, "hoover.body" .. mood .. full, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		for side = -1, 1, 2 do
			card:Fill(Toon.oval(side * 0.62, -0.78, 0.32, 0.32), k.ink)
			card:Fill(Toon.oval(side * 0.62, -0.78, 0.15, 0.15), k.metal)
		end
		-- The hose goes over its head like a trunk.
		local hose = { { 0.5, 0.1 }, { 1.06, 0.5 }, { 0.86, 1.2 }, { 0.2, 1.3 }, { 0, 1.62 } }
		card:Line(hose, 0.42, k.ink, 4)
		card:Line(hose, 0.26, mix(k.metal, k.ink, 0.2), 4)
		for i = 0, 5 do
			local a = i / 5 * 0.8 + 0.1
			local n = a * 4
			local p, q = hose[floor(n) + 1], hose[min(floor(n) + 2, 5)]
			local x, y = p[1] + (q[1] - p[1]) * (n % 1), p[2] + (q[2] - p[2]) * (n % 1)
			card:Fill(Toon.oval(x, y, 0.06, 0.06), k.ink)
		end
		local mouth = { -0.6, 1.62, 0.6, 1.62, 0.8, 2.04, -0.8, 2.04 }
		card:Rim(mouth, 0.11, k.ink)
		card:Fill(mouth, k.main)
		card:Fill({ -0.76, 1.94, 0.76, 1.94, 0.8, 2.06, -0.8, 2.06 }, k.ink)
		local wide = if full == 2 then 1.06 else 0.94
		local body = Toon.Brush.smooth({
			{ -wide, -0.6 },
			{ -wide, 0.1 },
			{ -0.62, 0.72 },
			{ 0, 0.88 },
			{ 0.62, 0.72 },
			{ wide, 0.1 },
			{ wide, -0.6 },
			{ 0, -0.74 },
		}, true, 3)
		card:Rim(body, 0.11, k.ink)
		card:Fill(body, k.main)
		card:Fill(Toon.oval(-0.46, 0.5, 0.26, 0.1, 0.5), mix(k.main, 0xFFFFFF, 0.6))
		card:Fill(
			Toon.Brush.smooth({
				{ -wide + 0.04, -0.3 },
				{ 0, -0.42 },
				{ wide - 0.04, -0.3 },
				{ wide - 0.04, -0.58 },
				{ 0, -0.72 },
				{ -wide + 0.04, -0.58 },
			}, true, 2),
			mix(k.main, k.ink, 0.35)
		)
		local plate = Toon.oval(0, 0.16, 0.66, 0.46)
		card:Rim(plate, 0.07, k.ink)
		card:Fill(plate, 0xFFF6E8)
		Pals.face(card, w, { y = 0.22, size = 0.74, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

local function cable(kit: any): any
	return Toon.thing(kit, "hoover.cable", function(w)
		local card = Toon.card(w)
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, 0x2A1B3D)
		card:Fill({ -0.2, 0.02, 0.1, 0.02, 0.1, -1.02, -0.2, -1.02 }, 0x6F6A8C)
		return card.shape
	end, CARD)
end

local function plug(kit: any): any
	return Toon.thing(kit, "hoover.plug", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		for side = -1, 1, 2 do
			card:Line({ { side * 0.18, -0.6 }, { side * 0.18, -0.98 } }, 0.2, k.ink, 1)
			card:Line({ { side * 0.18, -0.6 }, { side * 0.18, -0.94 } }, 0.1, k.metal, 1)
		end
		local body = Pals.box(-0.42, -0.7, 0.42, 0.06, 0.2)
		card:Rim(body, 0.1, k.ink)
		card:Fill(body, 0xFFFFFF)
		Pals.face(card, w, { y = -0.26, size = 0.44, mood = "happy", ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "hoover",
	slot = "trail",
	name = "Somebody Has To",
	line = "You throw confetti at the sky. This is who cleans up after you.",
	set = "cometunit",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 24, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, bits = {}, cable = {} }
		state.wake = Wake.new(kit, { every = 0.42, long = if kit.own then 19 else 15, flow = 10, from = 1.7 })
		for i = 1, if kit.own then 18 else 14 do
			state.bits[i] = bit(kit, i % 4 + 1)
			if i % 6 == 0 then
				Toon.rest()
			end
		end
		state.hoover =
			Toon.flip(kit, { hoover(kit, "grr", 1), hoover(kit, "sulk", 1), hoover(kit, "blink", 2) })
		for i = 1, 8 do
			state.cable[i] = cable(kit)
		end
		state.plug = plug(kit)
		state.spot = kit:Point()
		state.paper = kit:Spray(state.spot, {
			sprite = "paper",
			n = 24,
			rate = 22,
			life = { 0.5, 0.9 },
			speed = { 3, 7 },
			size = { { 0, 0.2 }, { 0.2, 0.42 }, { 0.8, 0.36 }, { 1, 0 } },
			colour = { kit.colours.main, kit.colours.glow, kit.colours.accent, 0xFFFFFF },
			from = "ball",
			spin = { -300, 300 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local seat = if wake.near > 0.5 then 4.7 else 9
		local mouth = (seat - (if wake.near > 0.5 then 1.3 else 1.5)) * scale
		-- The confetti: it lies about in the sky, and close to the mouth it is pulled together, fast.
		wake:Each(state.bits, function(one, mark, share)
			local to = (mouth - mark.s) / scale
			if to < 0 then
				one:Hide()
				return
			end
			local pull = max(0, 1 - to / 2.2)
			local wide = (Wake.hash(mark.id, 1) - 0.5) * 3.2 * (1 - pull) ^ 1.5
			local size = 0.42 * (0.75 + 0.5 * Wake.hash(mark.id, 2)) * (1 - 0.7 * pull ^ 2)
			one:Put(
				wake:At(mark.s)
					* CFrame.new(wide * scale, 0, -0.06)
					* CFrame.Angles(
						0.6 * sin(t * 6 + mark.id),
						0.6 * cos(t * 5 + mark.id * 2),
						mark.id * 2.1 + t * (2 + 8 * pull)
					),
				V(size, size, 0.2) * max(min(share * 1.4, 1.1), 0.01) * scale
			)
		end)
		local size = wake:Seat(seat)
		if size > 0 then
			-- Its mouth goes to where she is: seen from the side it lies on its back and looks at us all the same.
			local own = wake:At(seat * scale)
			local up = Toon.upright(kit, own.Position)
			local way = up:VectorToObjectSpace(own.YVector)
			local lean = math.atan2(-way.X, way.Y)
			local p = t % 3.2
			local gulp = if p > 2.7 then sin((p - 2.7) / 0.5 * pi) else 0
			state.hoover:Show(
				if p > 2.7 then 3 elseif p > 1.6 then 2 else 1,
				up
					* CFrame.new(0, 0, -0.3)
					* CFrame.Angles(0, 0, lean + 0.05 * sin(t * 30) + 0.12 * sin(t * 2.6)),
				V(0.9 * (1 + 0.14 * gulp), 0.9 * (1 - 0.08 * gulp), 0.3) * size
			)
			local last = min(wake.long, (seat + 6.5) * scale)
			local function wave(s: number): number
				return 0.4 * scale * min((s / scale - seat) / 2, 1) * sin(s * 1.1 / scale - t * 5)
			end
			wake:Band(state.cable, { wide = 0.2, from = (seat + 0.6) * scale, to = last, side = wave })
			state.plug:Put(
				wake:At(last)
					* CFrame.new(-wave(last), 0, -0.1)
					* CFrame.Angles(0, 0, 0.4 * cos(last * 1.1 / scale - t * 5)),
				V(0.72, 0.72, 0.3) * scale
			)
		else
			state.hoover:Hide()
			state.plug:Hide()
			for _, one in state.cable do
				one:Hide()
			end
		end
		kit:Put(state.spot, wake:At(0.4 * scale))
		state.paper:Rate(if wake.shown > 0 then 1 else 0)
	end,
}
