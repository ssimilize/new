--!native
--[[
	Thin Ice: under her foot the ground is suddenly frozen, and the ice breaks. Out of the hole looks a fish with a woollen hat,
	who had just got warm, and answers with a mouthful of water.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local CARD = { line = 0, tones = false }

local sin, cos, clamp, max = math.sin, math.cos, math.clamp, math.max

local function hole(kit: any, kind: number): any
	return Toon.thing(kit, "ice.hole" .. kind, function(w)
		local card = Toon.card(w)
		local function floe(r: number, colour: number, wild: number, many: number)
			local path = {}
			for i = 0, many - 1 do
				local a = i / many * 2 * math.pi
				local s = r * (1 + wild * sin(i * 2.7 + kind * 2.1))
				table.insert(path, cos(a) * s)
				table.insert(path, sin(a) * s * 0.9)
			end
			card:Fill(path, colour)
		end
		floe(1.12, 0x2B4FA0, 0.1, 11)
		floe(1.02, 0xF4FCFF, 0.1, 11)
		floe(0.86, 0xBDE9FF, 0.1, 11)
		for i = 0, 6 do
			local a = i / 7 * 2 * math.pi + kind
			card:Line({
				{ cos(a) * 0.5, sin(a) * 0.46 },
				{ cos(a + 0.12) * 0.74, sin(a + 0.12) * 0.68 },
				{ cos(a) * 0.96, sin(a) * 0.86 },
			}, { 0.06, 0.03, 0.01 }, 0x5C8FD0, 1)
		end
		floe(0.62, 0x2B4FA0, 0.12, 9)
		floe(0.53, 0x2F78D6, 0.12, 9)
		card:Line({ { -0.26, 0.12 }, { 0, 0.22 }, { 0.2, 0.16 } }, { 0.01, 0.06, 0.01 }, 0xBFE9FF, 2)
		return card.shape
	end, CARD)
end

-- 1 round eyes, 2 with a full mouth, 3 spitting. It looks out of the hole down to -0.5.
local function fish(kit: any, kind: number): any
	return Toon.thing(kit, "ice.fish" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local coat = 0xFF8C52
		for side = -1, 1, 2 do
			local fin = Toon.Brush.smooth(
				{ { side * 0.5, 0.1 }, { side * 1.0, 0.34 }, { side * 1.02, -0.1 }, { side * 0.56, -0.24 } },
				true,
				3
			)
			card:Rim(fin, 0.08, k.ink)
			card:Fill(fin, mix(coat, 0xFFD04A, 0.5))
		end
		local fat = if kind == 2 then 0.72 else 0.6
		local body = Toon.Brush.smooth({
			{ -0.44, -0.6 },
			{ -fat, 0.0 },
			{ -0.5, 0.56 },
			{ 0, 0.78 },
			{ 0.5, 0.56 },
			{ fat, 0.0 },
			{ 0.44, -0.6 },
			{ 0, -0.7 },
		}, true, 3)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, coat)
		card:Fill(Toon.oval(0, -0.36, 0.36, 0.3), 0xFFE3C4)
		for side = -1, 1, 2 do
			if kind == 3 then
				card:Line(
					{ { side * 0.42, 0.34 }, { side * 0.26, 0.26 }, { side * 0.42, 0.18 } },
					0.08,
					k.ink,
					1
				)
			else
				card:Fill(Toon.oval(side * 0.32, 0.28, 0.19, 0.2), k.ink)
				card:Fill(Toon.oval(side * 0.32, 0.28, 0.15, 0.16), 0xFFFFFF)
				card:Fill(Toon.oval(side * 0.3, 0.27, 0.09, 0.1), k.ink)
			end
			card:Fill(Toon.oval(side * 0.48, 0.02, 0.11, 0.07), 0xFF6A6A)
		end
		if kind == 2 then
			card:Fill(Toon.oval(0, -0.08, 0.12, 0.08), k.ink)
		else
			card:Fill(Toon.oval(0, -0.08, 0.21, 0.19), k.ink)
			card:Fill(Toon.oval(0, -0.08, 0.13, 0.11), 0xB8324A)
		end
		-- The hat its grandmother has knitted.
		card:Fill(Toon.oval(0, 1.32, 0.24, 0.24), k.ink)
		local hat = Toon.Brush.smooth(
			{ { -0.52, 0.56 }, { -0.4, 1.04 }, { 0, 1.22 }, { 0.4, 1.04 }, { 0.52, 0.56 } },
			true,
			3
		)
		card:Rim(hat, 0.08, k.ink)
		card:Fill(hat, k.main)
		card:Line({ { -0.4, 0.88 }, { 0, 0.98 }, { 0.4, 0.88 } }, 0.12, k.glow, 3)
		card:Fill(Toon.oval(0, 1.32, 0.16, 0.16), 0xFFFFFF)
		local band = Pals.box(-0.6, 0.46, 0.6, 0.7, 0.11)
		card:Rim(band, 0.07, k.ink)
		card:Fill(band, k.soft)
		return card.shape
	end, CARD)
end

return {
	id = "ice",
	slot = "steps",
	name = "Thin Ice",
	line = "Somebody had just got warm under there.",
	tier = 3,
	channels = { "main", "glow" },
	budget = { particles = 36, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, holes = {}, fish = {} }
		state.steps = Steps.new(kit, { most = 7, life = 2.3 })
		for i = 1, state.steps.most do
			state.holes[i] = hole(kit, i % 3 + 1)
			state.fish[i] = Toon.flip(kit, { fish(kit, 1), fish(kit, 2), fish(kit, 3) })
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.spot, state.mouth = kit:Point(), kit:Point()
		state.shards = kit:Spray(state.spot, {
			sprite = "shard",
			n = 16,
			life = { 0.35, 0.6 },
			speed = { 5, 9 },
			size = { { 0, 0.34 }, { 0.7, 0.34 }, { 1, 0 } },
			colour = { 0xE9F8FF, 0x9FDDFB, 0xFFFFFF },
			from = "up",
			gravity = 24,
			spin = { -200, 200 },
		})
		state.water = kit:Spray(state.mouth, {
			sprite = "drop",
			n = 20,
			life = { 0.35, 0.6 },
			speed = { 7, 11 },
			size = { { 0, 0.26 }, { 0.6, 0.34 }, { 1, 0 } },
			colour = { 0x4DB2F5, 0xBFE9FF, 0xFFFFFF },
			from = "up",
			gravity = 20,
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
			state.shards:Burst(5)
		end
		steps:Each(state.holes, function(one, print)
			local size = Steps.life(print, 0.16, 0.35)
			one:Put(steps:Flat(print, 0.01), V(1.1, 1.1, 0.05) * max(size, 0.01))
			local a = print.age - 0.2
			local up = Ease.pop(a, 0.8) * Ease.soft(clamp((print.left - 0.3) / 0.25, 0, 1))
			-- It looks, it fills its cheeks, it fires.
			local kind = if a < 0.24 then 1 elseif a < 0.46 then 2 elseif a < 0.78 then 3 else 1
			local foot = steps:Up(print, 0, -0.75 + 1.25 * up, 0)
			local fat = if kind == 2 then 1.08 elseif kind == 3 then 0.92 else 1
			state.fish[print.slot]:Show(
				kind,
				foot * CFrame.Angles(0, 0, if a > 0.8 then 0.12 * sin(t * 5 + print.id) else 0),
				V(fat, 2 - fat, 0.3) * 0.92 * max(clamp(up * 3, 0, 1), 0.01)
			)
			if a > 0.46 and not print.spat then
				print.spat = true
				kit:Put(state.mouth, foot * CFrame.new(0, 0.1, -0.4) * CFrame.Angles(0, 0, print.side * 0.35))
				state.water:Burst(6)
			end
		end)
		steps:Rest(state.fish)
	end,
}
