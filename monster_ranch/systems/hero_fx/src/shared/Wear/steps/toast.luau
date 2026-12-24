--!native
--[[
	Breakfast Is Up: the ground is a toaster. Under every step a slot glows, and out of it jumps a slice, turns over in the air,
	comes down, and has butter on its head like a hat.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local CARD = { line = 0, tones = false }

local sin, clamp, max = math.sin, math.clamp, math.max

local function slot(kit: any): any
	return Toon.thing(kit, "toast.slot", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Pals.box(-1.05, -0.46, 1.05, 0.46, 0.4), k.ink)
		card:Fill(Pals.box(-0.96, -0.37, 0.96, 0.37, 0.33), 0xDCE4F2)
		card:Fill(Pals.box(-0.84, -0.2, 0.84, 0.2, 0.16), k.ink)
		card:Fill(Pals.box(-0.78, -0.13, 0.78, 0.13, 0.1), 0xFF6A2B)
		card:Fill(Pals.box(-0.7, -0.05, 0.7, 0.07, 0.05), 0xFFD04A)
		return card.shape
	end, CARD)
end

-- kind 1 butter, 2 jam, 3 an egg. Its middle at 0.
local function slice(kit: any, kind: number, mood: string): any
	return Toon.thing(kit, "toast.slice" .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local crust = Toon.Brush.smooth({
			{ -0.6, -0.72 },
			{ -0.66, 0.1 },
			{ -0.82, 0.38 },
			{ -0.62, 0.74 },
			{ 0, 0.82 },
			{ 0.62, 0.74 },
			{ 0.82, 0.38 },
			{ 0.66, 0.1 },
			{ 0.6, -0.72 },
			{ 0, -0.76 },
		}, true, 3)
		card:Rim(crust, 0.1, k.ink)
		card:Fill(crust, 0xB96A2C)
		card:Fill(Toon.grow(crust, -0.12), 0xFFD592)
		card:Fill(Toon.grow(crust, -0.2), 0xFFE4B0)
		if kind == 1 then
			local melt = Toon.Brush.smooth({
				{ -0.5, 0.62 },
				{ -0.42, 0.34 },
				{ -0.24, 0.42 },
				{ -0.1, 0.26 },
				{ 0.1, 0.42 },
				{ 0.32, 0.3 },
				{ 0.5, 0.62 },
				{ 0, 0.72 },
			}, true, 3)
			card:Fill(melt, 0xFFD23C)
			local block = { -0.3, 0.62, 0.3, 0.62, 0.36, 0.94, -0.24, 0.94 }
			card:Rim(block, 0.08, k.ink)
			card:Fill(block, 0xFFE76A)
			card:Fill({ -0.24, 0.84, 0.34, 0.84, 0.36, 0.94, -0.24, 0.94 }, 0xFFF6B8)
		elseif kind == 2 then
			local jam = Toon.Brush.smooth({
				{ -0.56, 0.56 },
				{ -0.5, 0.18 },
				{ -0.34, 0.32 },
				{ -0.16, 0.18 },
				{ 0.06, 0.34 },
				{ 0.3, 0.16 },
				{ 0.54, 0.32 },
				{ 0.54, 0.6 },
				{ 0, 0.72 },
			}, true, 3)
			card:Fill(jam, 0xE23A5E)
			card:Fill(Toon.oval(-0.3, 0.52, 0.14, 0.06, 0.2), 0xFF9CB0)
		else
			local egg = Toon.Brush.smooth({
				{ -0.52, 0.5 },
				{ -0.36, 0.86 },
				{ 0.12, 0.9 },
				{ 0.54, 0.7 },
				{ 0.44, 0.34 },
				{ 0, 0.26 },
				{ -0.36, 0.28 },
			}, true, 3)
			card:Rim(egg, 0.06, k.ink)
			card:Fill(egg, 0xFFFFFF)
			card:Fill(Toon.oval(0.04, 0.6, 0.2, 0.18), 0xFFB52E)
			card:Fill(Toon.oval(-0.02, 0.66, 0.06, 0.04), 0xFFF0C0)
		end
		Pals.face(card, w, { y = -0.16, size = 0.72, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "toast",
	slot = "steps",
	name = "Breakfast Is Up",
	line = "Step, clack, toast. It lands on the good side.",
	set = "toasted",
	tier = 2,
	channels = { "main" },
	budget = { particles = 24, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, slots = {}, slices = {} }
		state.steps = Steps.new(kit, { most = 7, life = 2.2 })
		for i = 1, state.steps.most do
			local kind = i % 3 + 1
			state.slots[i] = slot(kit)
			state.slices[i] = Toon.flip(kit, { slice(kit, kind, "open"), slice(kit, kind, "happy") })
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.spot = kit:Point()
		state.crumbs = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 24,
			life = { 0.4, 0.7 },
			speed = { 4, 8 },
			size = { { 0, 0.24 }, { 0.8, 0.24 }, { 1, 0 } },
			colour = { 0xB96A2C, 0xFFD592, 0xFFE4B0 },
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
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.4, 0)))
			state.crumbs:Burst(6)
		end
		steps:Each(state.slots, function(one, print)
			local size = Steps.life(print, 0.2, 0.3)
			local flat = steps:Flat(print, 0.01) * CFrame.new(0, 0, 0)
			one:Put(flat, V(1.05, 1.05, 0.05) * max(size, 0.01))
			-- Up it goes, over it turns, down it comes into its slot and looks out.
			local s = clamp((print.age - 0.06) / 0.78, 0, 1)
			local landed = print.age - 0.84
			local wide, tall = Ease.squash(landed, 0.45)
			local go = Ease.into(1 - clamp((print.left - 0.15) / 0.3, 0, 1))
			local up = 0.62 + 2.4 * Ease.hop(s) - 1.5 * go
			local turn = print.side * 2 * math.pi * Ease.soft(s)
			state.slices[print.slot]:Show(
				if landed < 0 then 1 else 2,
				steps:Up(print, 0, up, 0)
					* CFrame.Angles(0, 0, if landed < 0 then turn else 0.1 * sin(t * 5 + print.id)),
				V(0.92 * wide, 0.92 * tall, 0.3) * clamp(s * 8, 0.01, 1) * max(1 - go, 0.01)
			)
		end)
		steps:Rest(state.slices)
	end,
}
