--!native
--[[
	Belly First: she leaves a slide of ice, and whoever is a penguin cannot walk past a slide. Three come down it on their
	bellies in good order. The fourth has turned round on the way and finds that this is better still.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, abs = math.sin, math.abs
local CARD = { line = 0, tones = false }

local function ice(kit: any, kind: number): any
	return Toon.thing(kit, "penguins.ice" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local function strip(a: number, b: number, colour: number)
			card:Fill({ a, 0.02, b, 0.02, b, -1.02, a, -1.02 }, colour)
		end
		strip(-0.5, 0.5, 0x2B4FA0)
		strip(-0.45, 0.45, 0xF4FCFF)
		strip(-0.33, 0.33, 0x9FDDFB)
		strip(-0.24, 0.24, 0xC4ECFF)
		for i = 1, 2 do
			local u, v =
				(Wake.hash(i, kind) - 0.5) * 0.34, -0.1 - 0.45 * (i - 1) - 0.1 * Wake.hash(i, kind + 3)
			card:Line({ { u - 0.05, v }, { u + 0.05, v - 0.34 } }, { 0.012, 0.045, 0.012 }, 0xFFFFFF, 1)
		end
		if kind == 2 then
			card:Line(
				{ { -0.2, -0.3 }, { -0.08, -0.4 }, { -0.12, -0.52 }, { 0.02, -0.6 } },
				0.016,
				w.Colour.mix(0x2B4FA0, k.white, 0.35),
				1
			)
		end
		return card.shape
	end, CARD)
end

local function snow(kit: any): any
	return Toon.thing(kit, "penguins.snow", function(w)
		local card = Toon.card(w)
		local balls =
			{ { -0.4, -0.02, 0.17 }, { -0.14, -0.1, 0.2 }, { 0.16, -0.08, 0.21 }, { 0.42, -0.02, 0.16 } }
		for _, b in balls do
			card:Fill(Toon.oval(b[1], b[2], b[3] + 0.045, b[3] + 0.045), 0x2B4FA0)
		end
		for _, b in balls do
			card:Fill(Toon.oval(b[1], b[2], b[3], b[3]), 0xD5EEFF)
			card:Fill(Toon.oval(b[1] - 0.03, b[2] + 0.04, b[3] * 0.72, b[3] * 0.68), 0xFFFFFF)
		end
		return card.shape
	end, CARD)
end

-- Seen from above, it slides to +v: the back, the wings, two feet in the air.
local function body(kit: any, scarf: number): any
	return Toon.thing(kit, "penguins.body" .. scarf, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat = 0x33406E
		for side = -1, 1, 2 do
			local foot = Toon.oval(side * 0.26, -1.12, 0.17, 0.22, side * 0.3)
			card:Rim(foot, 0.08, k.ink)
			card:Fill(foot, 0xFF9A3C)
			local wing = Toon.Brush.smooth(
				{ { side * 0.4, 0.34 }, { side * 1.02, -0.02 }, { side * 1.08, -0.3 }, { side * 0.5, -0.2 } },
				true,
				3
			)
			card:Rim(wing, 0.08, k.ink)
			card:Fill(wing, coat)
		end
		local back = Toon.oval(0, -0.3, 0.62, 0.86)
		card:Rim(back, 0.09, k.ink)
		card:Fill(back, coat)
		card:Fill(Toon.oval(-0.2, -0.2, 0.14, 0.4), w.Colour.mix(coat, k.white, 0.28))
		card:Line({ { -0.5, 0.26 }, { 0, 0.12 }, { 0.5, 0.26 } }, 0.32, k.ink, 3)
		card:Line(
			{ { -0.5, 0.26 }, { 0, 0.12 }, { 0.5, 0.26 } },
			0.2,
			({ k.main, k.glow, k.accent })[scarf],
			3
		)
		return card.shape
	end, CARD)
end

local function head(card: any, w: any, c: any, mood: string)
	local k = Pals.colours(w, c)
	local ball = Toon.oval(0, 0, 0.72, 0.66)
	card:Rim(ball, 0.09, k.ink)
	card:Fill(ball, 0x33406E)
	card:Fill(Toon.oval(-0.25, -0.06, 0.33, 0.4), 0xFFFFFF)
	card:Fill(Toon.oval(0.25, -0.06, 0.33, 0.4), 0xFFFFFF)
	card:Fill(Toon.oval(0, -0.28, 0.42, 0.28), 0xFFFFFF)
	Pals.face(card, w, { y = 0.02, size = 0.74, mood = mood, ink = k.ink })
	card:Fill(Toon.oval(0, -0.13, 0.19, 0.13), k.ink)
	card:Fill(Toon.oval(0, -0.12, 0.13, 0.08), 0xFF9A3C)
end

return {
	id = "penguins",
	slot = "trail",
	name = "Belly First",
	line = "You left a slide of ice. Of course there is a queue.",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 24, parts = 26, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, ice = {}, bodies = {}, heads = {} }
		state.wake = Wake.new(kit, { every = 2.3, long = if kit.own then 20 else 15, flow = 15, from = 2 })
		for i = 1, if kit.own then 10 else 8 do
			state.ice[i] = ice(kit, i % 3 + 1)
		end
		state.ends = { snow(kit), snow(kit) }
		Toon.rest()
		for i = 1, if kit.own then 4 else 3 do
			state.bodies[i] = body(kit, i % 3 + 1)
			state.heads[i] = Pals.moods(kit, "penguins.head", { "happy", "open", "oh" }, head)
			Toon.rest()
		end
		state.spot = kit:Point()
		state.flakes = kit:Spray(state.spot, {
			sprite = "puff",
			n = 24,
			rate = 18,
			life = { 0.4, 0.8 },
			speed = { 2, 5 },
			size = { { 0, 0.18 }, { 0.4, 0.42 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xCDEBFF },
			from = "ball",
			gravity = 8,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		wake:Band(state.ice, { wide = 2.5 })
		wake:End(state.ends[1], 0, 2.7, 0.05)
		wake:End(state.ends[2], wake.long, 2.7, 0.05)
		local count = #state.bodies
		for i, one in state.bodies do
			local last = i == count
			local s = 2.0 + 2.75 * (i - 1) + 0.35 * sin(t * 1.3 + i * 1.9)
			local size = wake:Seat(s)
			if size == 0 then
				one:Hide()
				state.heads[i]:Hide()
				continue
			end
			-- They lean into it; the last one turns round and round.
			local side = (if last then 0.35 else 0.5) * sin(t * 1.9 - i * 0.9)
			local turn = if last then t * 2.6 else 0.28 * sin(t * 1.9 - i * 0.9 + 1.4)
			local own = wake:At(s * scale) * CFrame.new(-side * scale, 0, -0.12) * CFrame.Angles(0, 0, turn)
			one:Put(own, V(1, 1 + 0.04 * sin(t * 15 + i), 0.3) * size)
			state.heads[i]:Show(
				if last then "open" elseif (t + i * 0.8) % 2.4 < 1.5 then "happy" else "oh",
				Toon.upright(
					kit,
					(own * CFrame.new(0, 0.72 * scale, 0)).Position
						+ V(0, 0.06 * scale * abs(sin(t * 7 + i)), 0)
				)
					* CFrame.Angles(0, 0, 0.1 * sin(t * 5 + i))
					* CFrame.new(0, 0, -0.18 - (if wake.near > 0.5 then 0.03 * i else 0)),
				V(1, 1, 0.3) * size
			)
			if i == 1 then
				kit:Put(state.spot, own * CFrame.new(0, -0.9 * scale, 0))
			end
		end
		state.flakes:Rate(if wake:Seat(2) > 0 then 1 else 0)
	end,
}
