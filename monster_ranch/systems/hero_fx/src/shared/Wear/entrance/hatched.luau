--!native
--[[
	First Steps: an egg rolls in and stops. Two legs come out below, and nobody has told them that they cannot see yet. They
	run to the right, they run to the left, they fall over a snail who was here first. The egg flies, lands, breaks: there she sits.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Nest = require(Build.Nest)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, floor, abs, max, pi =
	math.sin, math.cos, math.exp, math.floor, math.abs, math.max, math.pi
local at, soft, into, hop, pop = Ease.at, Ease.soft, Ease.into, Ease.hop, Ease.pop

local STOP, LEGS, RUN, TURN, TRIP, LAND, STAND, GONE = 0.62, 0.86, 1.08, 1.42, 1.86, 2.24, 2.75, 3.1
local SIZE = 2.7
local SNAIL = -2.3

local function snail(kit: any, mood: string): any
	return Toon.thing(kit, "hatched.snail" .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local skin = 0xE9B9F2
		local body = Toon.Brush.smooth({
			{ -0.95, 0 },
			{ -0.98, 0.42 },
			{ -0.7, 0.66 },
			{ -0.42, 0.44 },
			{ 0.3, 0.3 },
			{ 1.05, 0.02 },
			{ 0.4, -0.02 },
		}, true, 4)
		for i = 0, 1 do
			card:Line({ { -0.74 + i * 0.22, 0.5 }, { -0.86 + i * 0.34, 1.02 } }, 0.2, k.ink, 1)
		end
		card:Rim(body, 0.08, k.ink)
		card:Fill(body, skin)
		for i = 0, 1 do
			local u, v = -0.86 + i * 0.34, 1.04
			card:Line({ { -0.74 + i * 0.22, 0.5 }, { u, v } }, 0.09, skin, 1)
			card:Fill(Toon.oval(u, v, 0.18, 0.18), k.ink)
			card:Fill(Toon.oval(u, v, 0.12, 0.12), 0xFFFFFF)
			card:Fill(Toon.oval(u - 0.02, v, 0.06, 0.07), k.ink)
			if mood == "grr" then
				card:Line({
					{ u - 0.16, v + (if i == 0 then 0.2 else 0.06) },
					{ u + 0.16, v + (if i == 0 then 0.06 else 0.2) },
				}, 0.08, k.ink, 1)
			end
		end
		if mood == "grr" then
			card:Line({ { -0.84, 0.24 }, { -0.7, 0.32 }, { -0.56, 0.24 } }, 0.06, k.ink, 3)
		else
			card:Line({ { -0.84, 0.32 }, { -0.7, 0.24 }, { -0.56, 0.32 } }, 0.06, k.ink, 3)
		end
		local house = Toon.oval(0.2, 0.68, 0.62, 0.58)
		card:Rim(house, 0.08, k.ink)
		card:Fill(house, 0x8FD8C8)
		local coil = {}
		for i = 0, 14 do
			local a, r = i * 0.72, 0.5 - i * 0.033
			table.insert(coil, { 0.2 + cos(a) * r, 0.68 + sin(a) * r })
		end
		card:Line(coil, 0.09, 0x4FA898, 2)
		card:Fill(Toon.oval(0.02, 1.0, 0.12, 0.07, 0.5), 0xFFFFFF)
		return card.shape
	end, { line = 0, tones = false })
end

return {
	id = "hatched",
	slot = "entrance",
	name = "First Steps",
	line = "The legs hatched first. Nobody had told the eyes.",
	set = "hatched",
	tier = 3,
	seconds = 3.4,
	channels = { "main", "accent" },
	budget = { particles = 44, parts = 24, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit) }
		state.egg = Toon.flip(kit, {
			Nest.egg(kit, "shut", 1),
			Nest.egg(kit, "crack", 1),
			Nest.egg(kit, "legs1", 1),
			Nest.egg(kit, "legs2", 1),
		})
		Toon.rest()
		state.shell = { Nest.half(kit, "front"), Nest.half(kit, "back"), Nest.half(kit, "top") }
		state.shards = {}
		for i = 1, 5 do
			state.shards[i] = Nest.shard(kit, i % 2 + 1)
		end
		Toon.rest()
		state.snail = Toon.flip(kit, { snail(kit, "smile"), snail(kit, "grr") })
		state.shade, state.under = Toon.shade(kit), Toon.shade(kit)
		state.spot = kit:Point()
		state.spot.Size = V(3, 0.6, 1)
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 24,
			life = { 0.35, 0.7 },
			speed = { 5, 10 },
			size = { { 0, 0.4 }, { 0.3, 1.0 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xF1E6D4 },
			from = "ring",
			drag = 3,
		})
		state.down = kit:Spray(state.spot, {
			sprite = "feather",
			n = 20,
			life = { 0.8, 1.5 },
			speed = { 5, 12 },
			size = { { 0, 0 }, { 0.1, 0.7 }, { 0.8, 0.55 }, { 1, 0 } },
			colour = { 0xFFDF45, 0xFFF1A0 },
			from = "up",
			spread = 65,
			gravity = 5,
			drag = 1.8,
			spin = { -160, 160 },
			glow = 0.2,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local hero = kit.hero

		-- The egg: where it is, how it lies.
		local x, up, turn, which = 0, 0, 0, 1
		local wide, tall = 1, 1
		local high = 0.85 * SIZE -- its middle, when it stands
		if t < STOP then
			-- It rolls, and because it is no ball it hops at each turn.
			local s = at(t, 0, STOP)
			local way = 1 - (1 - s) * (1 - s)
			x = -11 * (1 - way)
			turn = -x / 1.9
			up = 0.35 * abs(sin(turn)) * SIZE * 0.3 + 3.4 * abs(cos(s * pi * 1.5)) * (1 - s)
		elseif t < LEGS then
			turn = 0.24 * sin((t - STOP) * 26) * exp(-(t - STOP) * 7)
			which = if t > LEGS - 0.12 then 2 else 1
		elseif t < TRIP then
			which = 3 + floor(t * 16) % 2
			wide, tall = Ease.squash(t - LEGS, 0.4)
			local a, b = at(t, RUN, TURN), at(t, TURN, TRIP)
			x = 3.6 * soft(a) - 5.6 * b * b
			turn = if t < RUN then 0 elseif t < TURN then -0.16 * sin(a * pi) else 0.24 * b
			up = 0.16 * abs(sin(t * 25)) * (if t > RUN then 1 else 0)
		else
			which = 3 + floor(t * 26) % 2
			local s = at(t, TRIP, LAND)
			x = -2.0 + 2.0 * s
			up = 3.6 * hop(math.clamp(s, 0.001, 0.999))
			turn = 0.24 + (2 * pi - 0.24) * s
		end
		if t < LAND then
			local size = V(SIZE * wide, SIZE * tall, 0.35)
			state.egg:Show(
				which,
				come:At(x, high * tall + up, 0) * CFrame.Angles(0, 0, turn) * CFrame.new(0, -high * tall, 0),
				size
			)
		else
			state.egg:Hide()
		end
		state.shade:Put(CFrame.new(come:At(x, 0.03, 0).Position), V(1.7, 1, 0.9) * (1 - 0.5 * at(up, 0, 4)))

		-- Somebody who was here first.
		local crawl = pop(t - 0.25, 0.9) * (1 - into(at(t, GONE - 0.05, GONE + 0.2)))
		if crawl > 0.03 then
			local hit = t - TRIP
			local flat = if hit > 0 then 1 - 0.55 * exp(-hit * 6) * cos(hit * 20) else 1 + 0.08 * sin(t * 9)
			state.snail:Show(
				if hit > 0.05 then 2 else 1,
				come:At(SNAIL - 1.9 + 0.9 * at(t, 0.3, TRIP) - 0.5 * at(t, TRIP + 0.3, GONE), 0.04, 1.6),
				V(1.15 * (2 - flat), 1.15 * flat, 0.3) * crawl
			)
		else
			state.snail:Hide()
		end

		-- It breaks: she sits in what is left of it.
		local s = t - LAND
		if s >= 0 then
			local w2, t2 = Ease.squash(s, 0.42)
			local away = 1 - into(at(t, GONE - 0.1, GONE + 0.2))
			local size = V(1.24 * w2, 0.95 * t2, 0.3) * max(away, 0.001)
			state.shell[1]:Put(come:At(0, 0.03, 1.15), size)
			state.shell[2]:Put(come:At(0, 0.03, -1.15), size)
			local fly = at(s, 0, 0.75)
			if fly < 1 then
				state.shell[3]:Put(
					come:At(4.2 * fly, 4.4 + 7 * fly - 11 * fly * fly, -0.8) * CFrame.Angles(0, 0, -5 * fly),
					V(1.24, 1.24, 0.3) * (1 - into(fly))
				)
			else
				state.shell[3]:Hide()
			end
			for i, one in state.shards do
				local a = 0.35 + i * 0.41
				if fly < 1 then
					one:Put(
						come:At(cos(a) * (1.5 + 8 * s), 2.4 + sin(a) * 9 * s - 11 * s * s, 1.4)
							* CFrame.Angles(0, 0, (i - 3) * 6 * s + i),
						V(1, 1, 0.3) * (1 - into(fly))
					)
				else
					one:Hide()
				end
			end
			-- She jumps up out of it.
			if t < STAND then
				come:She(0, 0.45 + 0.3 * exp(-s * 6) * sin(s * 20), nil)
			elseif t < STAND + 0.3 then
				local r = at(t, STAND, STAND + 0.3)
				come:She(0, 0.45 * (1 - r) + 1.5 * hop(math.clamp(r, 0.001, 0.999)), nil)
			elseif hero.Shift then
				come:Home()
			end
		else
			for _, list in { state.shell, state.shards } do
				for _, thing in list do
					thing:Hide()
				end
			end
		end
		state.under:Put(CFrame.new(come.ground + V(0, 0.028, 0)), V(1.5, 1, 1) * (if s >= 0 then 1 else 0.01))

		kit:Put(state.spot, come:At(if s >= 0 then 0 else x, if s > -0.1 and s < 0.3 then 1.6 else 0.3, 0))
		for i = 0, 7 do
			if t < TRIP and come:Once("step" .. i, RUN + i * 0.095) then
				come:Sound("tap", 0.7)
			end
		end
		if come:Once("roll", 0.02) then
			come:Sound("bounce", 0.7)
		elseif come:Once("again", 0.28) then
			come:Sound("bounce", 0.6)
		elseif come:Once("crack", LEGS - 0.12) then
			come:Sound("crack")
		elseif come:Once("legs", LEGS) then
			come:Sound("pop")
			state.dust:Burst(6)
		elseif come:Once("trip", TRIP) then
			come:Sound("squeak")
			come:Sound("effort", 0.6)
			state.dust:Burst(6)
		elseif come:Once("land", LAND) then
			come:Here("sit", "surprised", 0.5)
			come:Sound("shatter", 0.8)
			come:Sound("hatch")
			state.dust:Burst(12)
			state.down:Burst(20)
		elseif come:Once("stand", STAND) then
			hero:Pose("cheer")
			hero:Face("joy", 0.8)
			come:Sound("bounce", 0.7)
			come:Sound("cheer", 0.5)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
