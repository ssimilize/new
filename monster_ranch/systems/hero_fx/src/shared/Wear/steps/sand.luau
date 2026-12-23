--!native
--[[
	Building Permit: a sand castle for every foot. A crab climbs on top, plants a flag, and is king there until the next wave,
	which is on its way.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local CARD = { line = 0, tones = false }

local sin, clamp, max, abs = math.sin, math.clamp, math.max, math.abs

local function castle(kit: any, kind: number): any
	return Toon.thing(kit, "sand.castle" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local sand, dark, pale = 0xF2C878, 0xD79E4C, 0xFFE3A8
		local function tower(u: number, r: number, high: number)
			local path = { u - r, 0, u + r, 0, u + r * 0.86, high, u - r * 0.86, high }
			card:Rim(path, 0.09, k.ink)
			for i = -1, 1 do
				card:Rim({
					u + i * r * 0.62 - r * 0.2,
					high - 0.04,
					u + i * r * 0.62 + r * 0.2,
					high - 0.04,
					u + i * r * 0.62 + r * 0.2,
					high + 0.2,
					u + i * r * 0.62 - r * 0.2,
					high + 0.2,
				}, 0.09, k.ink)
			end
			card:Fill(path, sand)
			for i = -1, 1 do
				card:Fill({
					u + i * r * 0.62 - r * 0.2,
					high - 0.04,
					u + i * r * 0.62 + r * 0.2,
					high - 0.04,
					u + i * r * 0.62 + r * 0.2,
					high + 0.2,
					u + i * r * 0.62 - r * 0.2,
					high + 0.2,
				}, sand)
			end
			card:Fill(
				{ u - r * 0.9, 0.04, u - r * 0.6, 0.04, u - r * 0.54, high - 0.06, u - r * 0.8, high - 0.06 },
				pale
			)
			card:Fill(
				{
					u + r * 0.66,
					0.02,
					u + r * 0.97,
					0.02,
					u + r * 0.84,
					high - 0.04,
					u + r * 0.6,
					high - 0.04,
				},
				dark
			)
		end
		if kind == 1 then
			tower(-0.72, 0.34, 0.8)
			tower(0.72, 0.34, 0.8)
		else
			tower(0.7, 0.36, 0.66)
		end
		tower(if kind == 1 then 0 else -0.2, 0.62, 1.1)
		local u = if kind == 1 then 0 else -0.2
		local gate = Toon.Brush.smooth(
			{ { u - 0.2, 0.0 }, { u - 0.2, 0.34 }, { u, 0.54 }, { u + 0.2, 0.34 }, { u + 0.2, 0.0 } },
			true,
			2
		)
		card:Fill(gate, k.ink)
		card:Fill(Toon.oval(u, 0.78, 0.1, 0.1), 0xFFFFFF)
		card:Fill(Toon.oval(u, 0.78, 0.05, 0.05), 0xFF8FA8)
		local heap = Toon.Brush.smooth({
			{ -1.2, 0 },
			{ -0.9, 0.14 },
			{ -0.4, 0.08 },
			{ 0.2, 0.12 },
			{ 0.8, 0.16 },
			{ 1.2, 0 },
			{ 0, -0.12 },
		}, true, 3)
		card:Rim(heap, 0.07, k.ink)
		card:Fill(heap, pale)
		return card.shape
	end, CARD)
end

-- Its feet at 0; 1, 2 the claws up and open or shut
local function crab(kit: any, kind: number): any
	return Toon.thing(kit, "sand.crab" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat = 0xF2564B
		card:Line({ { 0.62, 0.5 }, { 0.7, 1.7 } }, 0.17, k.ink, 1)
		card:Line({ { 0.62, 0.5 }, { 0.7, 1.7 } }, 0.07, 0xD98A4A, 1)
		local wave = if kind == 1 then 0.08 else -0.08
		local flag = Toon.Brush.smooth({
			{ 0.72, 1.66 },
			{ 1.0, 1.66 + wave },
			{ 1.36, 1.6 - wave },
			{ 1.3, 1.14 - wave },
			{ 0.98, 1.14 + wave },
			{ 0.7, 1.14 },
		}, true, 2)
		card:Rim(flag, 0.08, k.ink)
		card:Fill(flag, k.main)
		card:Fill(Toon.Brush.star(1.0, 1.4, 0.16, 0.45, 5), k.glow)
		for side = -1, 1, 2 do
			for i = 0, 1 do
				card:Line({
					{ side * 0.36, 0.26 },
					{ side * (0.66 + 0.12 * i), 0.24 - 0.04 * i },
					{ side * (0.6 + 0.2 * i), 0 },
				}, 0.12, k.ink, 1)
			end
			card:Line({ { side * 0.3, 0.6 }, { side * 0.3, 0.92 } }, 0.13, k.ink, 1)
		end
		local body = Toon.oval(0, 0.42, 0.6, 0.38)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, coat)
		card:Fill(Toon.oval(-0.24, 0.62, 0.2, 0.08, 0.3), 0xFF9A8A)
		-- Its left claw waves to the people.
		local open = if kind == 1 then 0.16 else 0.04
		card:Line({ { -0.5, 0.5 }, { -0.86, 0.66 }, { -0.9, 0.9 } }, 0.24, k.ink, 2)
		for side = -1, 1, 2 do
			local claw = Toon.Brush.smooth({
				{ -0.92, 0.88 },
				{ -0.92 + side * (0.24 + open), 1.06 },
				{ -0.92 + side * (0.12 + open), 1.42 },
				{ -0.92 + side * 0.03, 1.12 },
			}, true, 3)
			card:Rim(claw, 0.07, k.ink)
			card:Fill(claw, coat)
		end
		card:Line({ { -0.5, 0.5 }, { -0.86, 0.66 }, { -0.9, 0.9 } }, 0.12, coat, 2)
		for side = -1, 1, 2 do
			card:Fill(Toon.oval(side * 0.3, 0.98, 0.19, 0.2), k.ink)
			card:Fill(Toon.oval(side * 0.3, 0.98, 0.14, 0.15), 0xFFFFFF)
			card:Fill(Toon.oval(side * 0.28, 0.98, 0.08, 0.09), k.ink)
		end
		card:Line({ { -0.2, 0.42 }, { 0, 0.3 }, { 0.2, 0.42 } }, 0.08, k.ink, 3)
		return card.shape
	end, CARD)
end

local function wave(kit: any): any
	return Toon.thing(kit, "sand.wave", function(w)
		local card = Toon.card(w)
		local crest = Toon.Brush.smooth({
			{ -1.5, -0.1 },
			{ -1.3, 0.5 },
			{ -0.8, 0.82 },
			{ -0.4, 0.62 },
			{ 0, 0.92 },
			{ 0.42, 0.62 },
			{ 0.8, 0.84 },
			{ 1.3, 0.5 },
			{ 1.5, -0.1 },
			{ 0, -0.16 },
		}, true, 3)
		card:Rim(crest, 0.09, 0x1D3E8C)
		card:Fill(crest, 0xFFFFFF)
		card:Fill(
			Toon.Brush.smooth({
				{ -1.36, -0.06 },
				{ -1.14, 0.34 },
				{ -0.76, 0.56 },
				{ -0.4, 0.38 },
				{ 0, 0.62 },
				{ 0.42, 0.38 },
				{ 0.78, 0.58 },
				{ 1.14, 0.34 },
				{ 1.36, -0.06 },
				{ 0, -0.1 },
			}, true, 3),
			0x4DB2F5
		)
		card:Fill(
			Toon.Brush.smooth(
				{ { -1.0, 0 }, { -0.7, 0.24 }, { 0, 0.3 }, { 0.7, 0.24 }, { 1.0, 0 }, { 0, -0.04 } },
				true,
				3
			),
			0x86D3FF
		)
		return card.shape
	end, CARD)
end

return {
	id = "sand",
	slot = "steps",
	name = "Building Permit",
	line = "One foot, one castle, one very short king.",
	tier = 3,
	channels = { "main", "glow" },
	budget = { particles = 28, parts = 36, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, castles = {}, crabs = {}, waves = {} }
		state.steps = Steps.new(kit, { most = 7, life = 2.5 })
		for i = 1, state.steps.most do
			state.castles[i] = castle(kit, i % 2 + 1)
			state.crabs[i] = Toon.flip(kit, { crab(kit, 1), crab(kit, 2) })
			state.waves[i] = wave(kit)
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.spot = kit:Point()
		state.grains = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 28,
			life = { 0.35, 0.65 },
			speed = { 4, 8 },
			size = { { 0, 0.22 }, { 0.8, 0.22 }, { 1, 0 } },
			colour = { 0xF2C878, 0xFFE3A8, 0xD79E4C },
			from = "up",
			gravity = 22,
			spin = { -200, 200 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.3, 0)))
			state.grains:Burst(7)
		end
		steps:Each(state.castles, function(one, print)
			local a = print.age
			local rise = Ease.pop(a - 0.04, 0.8)
			-- The wave comes from the side, stands before it, and takes it along.
			local s = clamp((0.62 - print.left) / 0.62, 0, 1)
			local gone = Ease.soft(clamp((s - 0.35) / 0.4, 0, 1))
			local foot = steps:Up(print, print.side * -0.2, 0, 0)
			one:Put(
				foot * CFrame.new(0.3 * gone, -0.1 * gone, 0),
				V(1.0 + 0.3 * gone, max(rise * (1 - gone), 0.01), 0.3) * max(clamp(a / 0.05, 0, 1), 0.01)
			)
			local b = a - 0.3
			local hop = Ease.hop(clamp(b / 0.34, 0, 1)) * 0.9
			local wide, tall = Ease.squash(b - 0.34, 0.45)
			local u = if print.slot % 2 == 0 then 0 else -0.2
			local scale = 0.62 * clamp(b * 9, 0, 1) * (1 - gone)
			local top = if print.slot % 2 == 0 then 1.24 else 1.24
			if scale > 0.02 then
				state.crabs[print.slot]:Show(
					math.floor(t * 6 + print.id * 0.5) % 2 + 1,
					foot
						* CFrame.new(
							-u,
							top * Ease.out(clamp(b / 0.3, 0, 1)) + hop + 0.05 * abs(sin(t * 9)),
							-0.08
						)
						* CFrame.Angles(0, 0, 0.1 * sin(t * 9)),
					V(wide, tall, 0.3) * scale
				)
			else
				state.crabs[print.slot]:Hide()
			end
			if s > 0 then
				local high = Ease.hop(clamp(s, 0.02, 0.98)) * 1.15
				state.waves[print.slot]:Put(
					foot * CFrame.new(1.4 - 2.4 * s, 0, -0.2),
					V(0.85, max(high, 0.02), 0.3)
				)
			else
				state.waves[print.slot]:Hide()
			end
		end)
		steps:Rest(state.crabs)
		steps:Rest(state.waves)
	end,
}
