--!native
--[[
	Handle With Care: soap bubbles as large as heads, and in every one somebody who is out for a ride. A fish, a bunny that sleeps,
	a frog. The hedgehog in the last one has been asked not to stretch.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, cos, max, floor, pi = math.sin, math.cos, math.max, math.floor, math.pi
local CARD = { line = 0, tones = false }

local function bubble(kit: any, kind: number): any
	return Toon.thing(kit, "bubbles.skin" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Ring(Toon.oval(0, 0, 1.04, 1.04), 0.17, k.ink)
		card:Ring(Toon.oval(0, 0, 1.04, 1.04), 0.09, if kind == 1 then 0xBFEFFF else 0xFFD0EC)
		for _, a in { { 1.9, 2.7, 0.15 }, { 3.0, 3.25, 0.12 }, { 5.2, 5.75, 0.09 } } do
			local points = {}
			for i = 0, 4 do
				local x = a[1] + (a[2] - a[1]) * i / 4
				table.insert(points, { cos(x) * 0.78, sin(x) * 0.78 })
			end
			card:Line(points, { 0.02, a[3], 0.02 }, 0xFFFFFF, 2)
		end
		return card.shape
	end, CARD)
end

local function rider(kit: any, kind: string, mood: string): any
	return Toon.thing(kit, "bubbles." .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		if kind == "fish" then
			-- A gold fish that swims to the left; it brought its own water.
			local water = Toon.Brush.smooth({
				{ -0.9, -0.16 },
				{ -0.3, -0.06 },
				{ 0.3, -0.2 },
				{ 0.9, -0.1 },
				{ 0.72, -0.62 },
				{ 0, -0.94 },
				{ -0.72, -0.62 },
			}, true, 3)
			card:Fill(water, 0x8FDCFF)
			card:Line({ { -0.86, -0.16 }, { -0.3, -0.06 }, { 0.3, -0.2 }, { 0.86, -0.1 } }, 0.07, 0xFFFFFF, 3)
			local tail =
				Toon.Brush.smooth({ { 0.36, 0 }, { 0.8, 0.36 }, { 0.72, 0 }, { 0.8, -0.38 } }, true, 2)
			card:Rim(tail, 0.09, k.ink)
			card:Fill(tail, 0xFF7B34)
			local body = Toon.oval(-0.08, 0, 0.56, 0.44)
			card:Rim(body, 0.09, k.ink)
			card:Fill(body, 0xFF9A3E)
			card:Fill(Toon.oval(-0.1, -0.2, 0.36, 0.17), 0xFFD9A8)
			card:Line({ { -0.1, 0.42 }, { 0.12, 0.62 }, { 0.3, 0.36 } }, 0.13, k.ink, 2)
			Pals.face(card, w, { x = -0.18, y = 0.08, size = 0.46, mood = mood, ink = k.ink })
		elseif kind == "hog" then
			local spikes = {}
			for i = 0, 17 do
				local a = -0.5 + i / 17 * (pi + 1)
				local r = if i % 2 == 0 then 0.6 else 0.86
				table.insert(spikes, cos(a) * r)
				table.insert(spikes, 0.02 + sin(a) * r)
			end
			card:Rim(spikes, 0.08, k.ink)
			card:Fill(spikes, 0x8A5A3C)
			local face = Toon.oval(0, -0.1, 0.52, 0.42)
			card:Rim(face, 0.06, k.ink)
			card:Fill(face, 0xFFE2BE)
			for side = -1, 1, 2 do
				card:Fill(Toon.oval(side * 0.26, -0.56, 0.17, 0.12), k.ink)
				card:Fill(Toon.oval(side * 0.26, -0.55, 0.11, 0.07), 0xFFE2BE)
			end
			Pals.face(card, w, { y = 0, size = 0.52, mood = mood, ink = k.ink })
			card:Fill(Toon.oval(0, -0.1, 0.08, 0.06), k.ink)
		else
			local coat = if kind == "bunny" then 0xF6ECE6 else 0x6FCF5E
			local body = Pals.box(-0.42, -0.76, 0.42, 0.0, 0.32)
			card:Rim(body, 0.08, k.ink)
			card:Fill(body, coat)
			for side = -1, 1, 2 do
				card:Fill(Toon.oval(side * 0.36, -0.7, 0.23, 0.14), k.ink)
				card:Fill(Toon.oval(side * 0.36, -0.69, 0.16, 0.08), coat)
			end
			Pals.head(card, w, {
				kind = kind,
				y = if kind == "bunny" then -0.02 else 0.12,
				size = 0.46,
				mood = mood,
				ink = k.ink,
			})
		end
		return card.shape
	end, CARD)
end

return {
	id = "bubbles",
	slot = "trail",
	name = "Handle With Care",
	line = "Five passengers, very thin walls, and one of them is a hedgehog.",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 26, parts = 18, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, skins = {}, riders = {}, two = {} }
		state.wake = Wake.new(kit, { every = 2.4, long = if kit.own then 20 else 15, flow = 9, from = 2.2 })
		for i, kind in
			if kit.own then { "fish", "bunny", "frog", "fish", "hog" } else { "fish", "bunny", "hog" }
		do
			state.two[i] = kind ~= "bunny"
			state.skins[i] = bubble(kit, i % 2 + 1)
			local one = if kind == "bunny" then "sleep" elseif kind == "hog" then "shy" else "smile"
			local two = if kind == "bunny" then "sleep" elseif kind == "hog" then "oh" else "happy"
			state.riders[i] = Toon.flip(
				kit,
				if one == two
					then { rider(kit, kind, one) }
					else { rider(kit, kind, one), rider(kit, kind, two) }
			)
			Toon.rest()
		end
		state.spot, state.burst = kit:Point(), kit:Point()
		state.small = kit:Spray(state.spot, {
			sprite = "bubble",
			n = 16,
			rate = 9,
			life = { 0.8, 1.5 },
			speed = { 1, 3 },
			size = { { 0, 0.1 }, { 0.3, 0.5 }, { 0.95, 0.6 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xBFEFFF },
			from = "ball",
			gravity = -3,
		})
		state.drops = kit:Spray(state.burst, {
			sprite = "drop",
			n = 10,
			life = { 0.35, 0.6 },
			speed = { 6, 10 },
			size = { { 0, 0.34 }, { 1, 0 } },
			colour = { 0xBFEFFF, 0xFFFFFF },
			from = "ball",
			aim = true,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local count = #state.skins
		wake:Queue(state.riders, { first = 2.1, gap = 3.1, close = 2.0 }, function(one, i, own, size)
			local late = i * 1.9
			local float = own
				* CFrame.new(0.3 * sin(t * 1.7 - late) * scale, 0.34 * sin(t * 2.3 - late) * scale, 0)
			local wide = 1 + 0.05 * sin(t * 5 - late)
			local skin = state.skins[i]
			local grown = 1
			if i == count then
				-- It has stretched. A breath without a bubble (it stays up there out of sheer fright), then the next one.
				local p = t % 3.4
				if p < 0.5 then
					grown = 0
				else
					grown = Ease.pop((p - 0.5) * 1.6, 1)
				end
				local n = floor(t / 3.4)
				kit:Put(state.burst, float)
				if state.beat ~= n then
					if state.beat then
						state.drops:Burst(10)
					end
					state.beat = n
				end
				one:Show(
					if p < 0.9 or p > 3 then 2 else 1,
					float
						* CFrame.new(0, if p < 0.5 then -0.3 * sin(p * 2 * pi) * scale else 0, 0)
						* CFrame.Angles(0, 0, 0.12 * sin(t * 3)),
					V(0.95, 0.95, 0.3) * size
				)
			else
				one:Show(
					if state.two[i] and (t + late) % 2.6 < 1.2 then 2 else 1,
					float * CFrame.Angles(0, 0, 0.16 * sin(t * 1.9 - late)),
					V(0.95, 0.95, 0.3) * size
				)
			end
			skin:Put(
				float * CFrame.new(0, 0, -0.04) * CFrame.Angles(0, 0, 0.1 * sin(t - late)),
				V(1.12 * wide, 1.12 * (2 - wide), 0.3) * size * max(grown, 0.01)
			)
			if i == 1 then
				kit:Put(state.spot, own)
			end
		end)
		for i, one in state.skins do
			if wake:Seat(2.1 + (if wake.near > 0.5 then 2.0 else 3.1) * (i - 1)) == 0 then
				one:Hide()
			end
		end
		state.small:Rate(if wake.shown > 0 then 1 else 0)
	end,
}
