--!native
--[[
	Duck Weather: every step is a puddle, whatever the sky says. In every second one there is a duck of rubber, which is thrown
	up by the splash, comes down again and behaves as if that had been its idea.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local CARD = { line = 0, tones = false }

local sin, clamp, max = math.sin, math.clamp, math.max

local function puddle(kit: any, kind: number): any
	return Toon.thing(kit, "ducks.puddle" .. kind, function(w)
		local card = Toon.card(w)
		local function pool(r: number, colour: number, u: number?, v: number?)
			local points = {}
			for i = 0, 8 do
				local a = i / 9 * 2 * math.pi
				local s = r * (1 + 0.13 * sin(i * 2.4 + kind * 1.9))
				table.insert(points, { (u or 0) + math.cos(a) * s, (v or 0) + math.sin(a) * s * 0.86 })
			end
			card:Fill(Toon.Brush.smooth(points, true, 3), colour)
		end
		pool(1.0, 0x1D3E8C)
		pool(0.91, 0xE9F8FF)
		pool(0.8, 0x4DB2F5)
		pool(0.55, 0x86D3FF, -0.06, 0.08)
		card:Line({ { -0.42, 0.3 }, { -0.12, 0.46 }, { 0.16, 0.44 } }, { 0.02, 0.09, 0.02 }, 0xFFFFFF, 3)
		return card.shape
	end, CARD)
end

local function ripple(kit: any): any
	return Toon.thing(kit, "ducks.ripple", function(w)
		local card = Toon.card(w)
		card:Ring(Toon.oval(0, 0, 0.92, 0.8), 0.1, 0xFFFFFF)
		return card.shape
	end, CARD)
end

local function duck(kit: any, mood: string): any
	return Toon.thing(kit, "ducks.duck" .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat, dark = 0xFFD94A, 0xF2AE2C
		local flying = mood == "oh"
		local body = Toon.Brush.smooth({
			{ -0.72, 0.42 },
			{ -0.62, 0.06 },
			{ 0, -0.12 },
			{ 0.62, 0.06 },
			{ 0.72, 0.42 },
			{ 0.3, 0.62 },
			{ -0.3, 0.62 },
		}, true, 3)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, coat)
		card:Fill(Toon.oval(0, 0.04, 0.42, 0.12), 0xFFF0A8)
		for side = -1, 1, 2 do
			local wing = if flying
				then Toon.Brush.smooth({
					{ side * 0.5, 0.4 },
					{ side * 1.02, 0.86 },
					{ side * 1.08, 0.5 },
					{ side * 0.66, 0.16 },
				}, true, 3)
				else Toon.Brush.smooth({
					{ side * 0.5, 0.46 },
					{ side * 0.84, 0.34 },
					{ side * 0.72, 0.08 },
					{ side * 0.48, 0.14 },
				}, true, 3)
			card:Rim(wing, 0.07, k.ink)
			card:Fill(wing, dark)
		end
		Pals.head(card, w, { kind = "duck", y = 0.98, size = 0.62, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "ducks",
	slot = "steps",
	name = "Duck Weather",
	line = "Puddles where you walk. The ducks came with them.",
	set = "hatched",
	tier = 2,
	channels = { "main" },
	budget = { particles = 36, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, pools = {}, rings = {}, ducks = {} }
		state.steps = Steps.new(kit, { most = 7, life = 2.4 })
		for i = 1, state.steps.most do
			state.pools[i], state.rings[i] = puddle(kit, i % 3 + 1), ripple(kit)
			-- (one in every second puddle)
			state.ducks[i] = if i <= math.ceil(state.steps.most / 2)
				then Toon.flip(kit, { duck(kit, "oh"), duck(kit, "smile"), duck(kit, "happy") })
				else nil
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.spot = kit:Point()
		state.drops = kit:Spray(state.spot, {
			sprite = "drop",
			n = 36,
			life = { 0.35, 0.65 },
			speed = { 5, 10 },
			size = { { 0, 0.3 }, { 0.6, 0.36 }, { 1, 0 } },
			colour = { 0x4DB2F5, 0xBFE9FF, 0xFFFFFF },
			from = "up",
			gravity = 26,
			aim = true,
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.2, 0)))
			state.drops:Burst(9)
		end
		local taken = {}
		steps:Each(state.pools, function(one, print)
			local size = Steps.life(print, 0.3, 0.5)
			one:Put(steps:Flat(print, 0.01 * (print.id % 4)), V(1.15, 1.15, 0.05) * max(size, 0.01))
			if print.id % 2 == 0 and size > 0.05 then
				local n = #state.ducks
				local index = print.id // 2 % n + 1
				if not taken[index] then
					taken[index] = true
					local up = Ease.hop(clamp(print.age / 0.62, 0, 1)) * 2.1
					local landed = print.age - 0.62
					local wide, tall = Ease.squash(landed, 0.45)
					state.ducks[index]:Show(
						if landed < 0 then 1 elseif landed < 0.9 then 3 else 2,
						steps:Up(print, 0, 0.05 + up + (if landed > 0 then 0.05 * sin(t * 6) else 0), 0.1)
							* CFrame.Angles(
								0,
								0,
								if landed < 0
									then print.side * 2 * math.pi * Ease.soft(clamp(print.age / 0.62, 0, 1))
									else 0.12 * sin(t * 4 + print.id)
							),
						V(0.95 * wide, 0.95 * tall, 0.3) * max(size, 0.01)
					)
				end
			end
		end)
		for i, one in state.ducks do
			if not taken[i] then
				one:Hide()
			end
		end
		steps:Each(state.rings, function(one, print)
			local since = (if print.id % 2 == 0 and print.age > 0.62 then print.age - 0.62 else print.age)
				/ 0.55
			if since < 1 then
				local wide = 0.4 + 0.95 * Ease.out(since)
				one:Put(steps:Flat(print, 0.06), V(wide, wide, 0.05))
			else
				one:Hide()
			end
		end)
	end,
}
