--!native
--[[
	Road Works: she treads as hard as heroes do, and every foot leaves a hole. A cone jumps up beside it, and to every other one
	comes a mouse with a helmet and a broom, who does not say anything. When she looks round the street is as good as new.
]]
local Build = script.Parent.Parent.Parent.Build
local Comics = require(Build.Comics)
local Ease = require(Build.Ease)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp, abs, clamp, floor = math.sin, math.exp, math.abs, math.clamp, math.floor

return {
	id = "roadworks",
	slot = "steps",
	name = "Road Works",
	line = "You tread as heroes do. Somebody has to mend that, and he has a broom.",
	set = "comet",
	tier = 4,
	channels = { "main" },
	budget = { particles = 30, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		state.steps = Steps.new(kit, { most = 6, life = 2.7, few = 4 })
		state.holes = state.steps:Make(function()
			return Toon.flip(kit, { Comics.crater(kit, false), Comics.crater(kit, true) })
		end)
		state.cones = state.steps:Make(function()
			return Comics.cone(kit)
		end)
		state.mice = state.steps:Make(function()
			return Toon.flip(kit, {
				Comics.sweeper(kit, 1, "sulk"),
				Comics.sweeper(kit, 2, "sulk"),
				Comics.sweeper(kit, 1, "happy"),
			})
		end)
		state.spot = kit:Point()
		state.shards = kit:Spray(state.spot, {
			sprite = "shard",
			n = 18,
			life = { 0.3, 0.6 },
			speed = { 4, 8 },
			size = { { 0, 0.24 }, { 0.7, 0.2 }, { 1, 0 } },
			colour = { 0x8A86A8, 0xD8D4E8 },
			from = "up",
			gravity = 24,
			spin = { -300, 300 },
		})
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 12,
			life = { 0.3, 0.6 },
			speed = { 2, 5 },
			size = { { 0, 0.2 }, { 0.4, 0.6 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xE4DFF0 },
			from = "ring",
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.15, 0)))
			state.shards:Burst(4)
			state.dust:Burst(3)
		end
		steps:Each(state.holes, function(one, print)
			local n, age, left = print.slot, print.age, print.left
			local works = print.id % 2 == 0
			local mended = age > (if works then 1.5 else 1.75)
			local size = clamp(Ease.pop(age, 1.6), 0.05, 1.2) * clamp(left / 0.35, 0.02, 1)
			one:Show(if mended then 2 else 1, steps:Flat(print, 0.02), V(1.25, 1.25, 0.3) * size)
			local c = age - 0.2
			if c > 0 and left > 0.5 then
				local up = 0.9 * exp(-c * 5) * abs(sin(c * 11))
				state.cones[n]:Put(
					steps:Up(print, print.side * -1.1, up, 0.2)
						* CFrame.Angles(0, 0, 0.3 * exp(-c * 5) * sin(c * 20)),
					V(0.78, 0.78, 0.3) * clamp(c / 0.06, 0.02, 1) * clamp((left - 0.5) / 0.14, 0.02, 1)
				)
			else
				state.cones[n]:Hide()
			end
			local m = age - 0.5
			if works and m > 0 then
				local come = 1 - Ease.out(clamp(m / 0.24, 0, 1))
				local which = if mended then 3 else 1 + floor(t * 7) % 2
				state.mice[n]:Show(
					which,
					steps:Up(
						print,
						print.side * (-0.5 - 1.2 * come),
						if mended then 0.22 * abs(sin(t * 11)) else 0,
						0
					) * CFrame.new(0, 0, -0.14),
					V(0.95, 0.95, 0.3) * clamp(m / 0.08, 0.02, 1) * clamp(left / 0.3, 0.02, 1)
				)
			else
				state.mice[n]:Hide()
			end
		end)
		steps:Rest(state.cones)
		steps:Rest(state.mice)
	end,
}
