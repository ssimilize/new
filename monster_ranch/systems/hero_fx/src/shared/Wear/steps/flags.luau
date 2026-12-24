--!native
--[[
	One Small Step: every footprint is a crater, and a flag stands in it before the dust has come down. By every other one stands a
	mouse in a space suit and salutes; then it hops, as one hops on the moon, very slowly, although this is the garden.
]]
local Build = script.Parent.Parent.Parent.Build
local Cheese = require(Build.Cheese)
local Ease = require(Build.Ease)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp, clamp, pi = math.sin, math.exp, math.clamp, math.pi

return {
	id = "flags",
	slot = "steps",
	name = "One Small Step",
	line = "You were here first. You were also there first, and over there.",
	set = "firstcheese",
	tier = 4,
	channels = { "main" },
	budget = { particles = 26, parts = 26, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, mates = {} }
		state.steps = Steps.new(kit, { most = 6, life = 2.5, few = 4 })
		state.holes = state.steps:Make(function()
			return Cheese.hole(kit)
		end)
		state.flags = state.steps:Make(function()
			return Cheese.flag(kit)
		end)
		state.mates = state.steps:Make(function()
			return Toon.flip(kit, { Cheese.mate(kit, "smile", 1), Cheese.mate(kit, "happy", 0) })
		end)
		state.spot = kit:Point()
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 18,
			life = { 0.7, 1.2 },
			speed = { 1.5, 3.5 },
			size = { { 0, 0.2 }, { 0.4, 0.5 }, { 1, 0 } },
			colour = { 0xFFE9A8, 0xFFFFFF },
			from = "ring",
			drag = 1.5,
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.15, 0)))
			state.dust:Burst(4)
		end
		steps:Each(state.holes, function(one, print)
			local n, age = print.slot, print.age
			local size = Steps.life(print, 0.1, 0.3)
			one:Put(steps:Flat(print, 0.02), V(0.72, 0.72, 0.3) * size)
			-- It comes from above and stands, and trembles.
			local s = age - 0.16
			local flag = state.flags[n]
			if s > 0 then
				local fall = 1 - Ease.into(clamp(s / 0.14, 0, 1))
				local shake = 0.3 * exp(-clamp(s - 0.14, 0, 9) * 6) * sin((s - 0.14) * 34)
				flag:Put(
					steps:Up(print, print.side * -0.3, 2.4 * fall, 0)
						* CFrame.Angles(0, 0, if s > 0.14 then shake else 0),
					V(0.46 * (1 + 0.05 * sin(kit.time * 6 + n)), 0.5, 0.3)
						* clamp(s / 0.06, 0.02, 1)
						* clamp(print.left / 0.3, 0.02, 1)
				)
			else
				flag:Hide()
			end
			local mate = state.mates[n]
			local m = age - 0.4
			if m > 0 and print.id % 2 == 0 then
				local hop = if m > 0.5 then (m - 0.5) / 1.1 else 0
				local up = if hop > 0 and hop < 1 then 1.5 * sin(hop * pi) else 0
				mate:Show(
					if up > 0.05 then 2 else 1,
					steps:Up(print, print.side * -1.25, up, 0)
						* CFrame.new(0, 0, -0.1)
						* CFrame.Angles(0, 0, 0.16 * sin(hop * pi) * print.side),
					V(0.82, 0.82, 0.3) * clamp(Ease.pop(m, 0.6), 0.02, 1.2) * clamp(print.left / 0.3, 0.02, 1)
				)
			else
				mate:Hide()
			end
		end)
		steps:Rest(state.flags)
		steps:Rest(state.mates)
	end,
}
