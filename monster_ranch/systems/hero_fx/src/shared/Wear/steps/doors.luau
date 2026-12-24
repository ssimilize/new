--!native
--[[
	Occupied: every step brings a door. It has a frame, a handle and nobody has asked for it. It opens a little, two eyes look
	out, it opens further, somebody looks at her for a moment and says no with the head; then it shuts and lies down.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Halls = require(Build.Halls)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp, clamp = math.sin, math.exp, math.clamp
local KINDS = { "duck", "mouse", "bear" }
local SIZE = 0.46

return {
	id = "doors",
	slot = "steps",
	name = "Occupied",
	line = "Every step is a door, and somebody lives behind it. They were in the bath.",
	set = "yellowrooms",
	tier = 4,
	channels = { "main" },
	budget = { particles = 0, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		state.steps = Steps.new(kit, { most = 6, life = 2.4, few = 4 })
		state.doors = state.steps:Make(function(i)
			local tone = i % 6 + 1
			return Toon.flip(kit, {
				Halls.door(kit, tone, "shut"),
				Halls.door(kit, tone, "ajar"),
				Halls.door(kit, tone, "light"),
			})
		end)
		state.peeps = state.steps:Make(function(i)
			local kind = KINDS[i % 3 + 1]
			return Toon.flip(kit, { Halls.peep(kit, kind, "oh"), Halls.peep(kit, kind, "grr") })
		end)
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		steps:Each(state.doors, function(one, print)
			local age, left = print.age, print.left
			local foot = steps:Up(print, print.side * -0.55, 0, 0)
			-- It stands up as a card does, and shakes a little when somebody shuts it.
			local tall = clamp(Ease.pop(age - 0.05, 0.6), 0.02, 1.2) * clamp(left / 0.2, 0.02, 1)
			local open = age > 0.5 and left > 0.62
			local shut = if left < 0.62 then 0.62 - left else -1
			local shake = if shut >= 0 then 0.09 * exp(-shut * 9) * sin(shut * 60) else 0
			local which = if open then 3 elseif age > 0.34 and left > 0.62 then 2 else 1
			one:Show(
				which,
				foot * CFrame.Angles(0, 0, shake),
				V(SIZE * clamp(age / 0.06, 0.05, 1), SIZE * tall, 0.3)
			)
			local peep = state.peeps[print.slot]
			if open then
				local come = clamp(Ease.pop(age - 0.5, 0.7), 0.02, 1.15)
					* clamp((left - 0.62) / 0.12, 0.02, 1)
				local no = age > 0.95
				peep:Show(
					if no then 2 else 1,
					foot
						* CFrame.new((if no then 0.1 * sin(t * 22) else 0), 1.0 * SIZE * 2.1, -0.16)
						* CFrame.Angles(0, 0, if no then 0.12 * sin(t * 22) else 0),
					V(0.5, 0.5, 0.3) * come
				)
			else
				peep:Hide()
			end
		end)
		steps:Rest(state.peeps)
	end,
}
