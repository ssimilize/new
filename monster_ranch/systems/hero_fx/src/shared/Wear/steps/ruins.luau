--!native
--[[
	Two Thousand Years: under every step grows a column, white and new and very proud. Then the time passes for it, all of it, in a
	second: it cracks, its head falls off, grass grows, and a pigeon sits on it.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Marble = require(Build.Marble)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp, abs, clamp, floor = math.sin, math.exp, math.abs, math.clamp, math.floor
local CARD = { line = 0, tones = false }
local OLD = 0.75

-- What is left of a column (Marble.column): 1 its foot with grass round it, 2 its head, that lies there.
local function rest(kit: any, part: number): any
	return Toon.thing(kit, "ruins.rest" .. part, function(w)
		local card = Toon.card(w)
		local ink, stone, shade, deep = 0x3A3550, 0xE6E0DC, 0xC4BCCB, 0x8E86A4
		local function rim(path: { number }, colour: number)
			card:Rim(path, 0.06, ink)
			card:Fill(path, colour)
		end
		if part == 1 then
			rim({ -0.42, 0, 0.42, 0, 0.42, 0.16, -0.42, 0.16 }, shade)
			rim(
				{ -0.28, 0.14, 0.28, 0.14, 0.26, 0.6, 0.12, 0.74, 0.02, 0.62, -0.12, 0.84, -0.26, 0.7 },
				stone
			)
			for i = -1, 1 do
				card:Line({ { i * 0.14, 0.2 }, { i * 0.13, 0.56 } }, 0.05, shade, 1)
			end
			card:Line({ { 0.2, 0.52 }, { 0.06, 0.4 }, { 0.12, 0.26 } }, 0.05, deep, 1)
			for i, u in { -0.5, -0.36, 0.34, 0.5 } do
				local tall = 0.3 + 0.08 * (i % 2)
				card:Fill(
					{ u - 0.1, 0, u + 0.1, 0, u + 0.04, tall, u - 0.02, tall * 0.5, u - 0.1, tall * 0.9 },
					ink
				)
				card:Fill({
					u - 0.06,
					0,
					u + 0.06,
					0,
					u + 0.03,
					tall - 0.08,
					u - 0.01,
					tall * 0.4,
					u - 0.07,
					tall * 0.74,
				}, 0x7CC96A)
			end
		else
			-- Round its own middle.
			rim({ -0.22, -0.4, -0.06, -0.24, 0.08, -0.42, 0.24, -0.26, 0.24, 0.14, -0.24, 0.14 }, stone)
			for i = -1, 1 do
				card:Line({ { i * 0.13, -0.16 }, { i * 0.13, 0.08 } }, 0.05, shade, 1)
			end
			for side = -1, 1, 2 do
				rim(Toon.oval(side * 0.27, 0.16, 0.14, 0.13), stone)
				card:Fill(Toon.oval(side * 0.27, 0.16, 0.05, 0.05), deep)
			end
			rim({ -0.42, 0.24, 0.42, 0.24, 0.42, 0.4, -0.42, 0.4 }, stone)
		end
		return card.shape
	end, CARD)
end

return {
	id = "ruins",
	slot = "steps",
	name = "Two Thousand Years",
	line = "A column grows under every step, and is a ruin before you have put down the other foot.",
	set = "laurel",
	tier = 4,
	channels = { "main" },
	budget = { particles = 22, parts = 40, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		state.steps = Steps.new(kit, { most = 6, life = 2.6, few = 4 })
		state.columns = state.steps:Make(function()
			return Toon.flip(kit, { Marble.column(kit), rest(kit, 1) })
		end)
		state.heads = state.steps:Make(function()
			return rest(kit, 2)
		end)
		state.birds = state.steps:Make(function()
			return Toon.flip(
				kit,
				{ Marble.pigeon(kit, "fly"), Marble.pigeon(kit, "fly2"), Marble.pigeon(kit, "sit") }
			)
		end)
		state.spot = kit:Point()
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 16,
			life = { 0.3, 0.7 },
			speed = { 1.5, 4 },
			size = { { 0, 0.2 }, { 0.4, 0.6 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xE4DFEA },
			from = "ring",
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		steps:Each(state.columns, function(one, print)
			local n, age, left = print.slot, print.age, print.left
			local gone = clamp(left / 0.3, 0.02, 1)
			local foot = steps:Up(print, print.side * -0.7, 0, 0)
			local s = age - OLD
			local grow = clamp(Ease.pop(age - 0.04, 0.5), 0.02, 1.2)
			-- Before it breaks it shakes.
			local shake = if s > -0.24 and s < 0 then 0.05 * sin(t * 70) else 0
			one:Show(
				if s < 0 then 1 else 2,
				foot * CFrame.Angles(0, 0, shake),
				V(1.05, 1.15 * grow * gone, 0.3)
			)
			local head = state.heads[n]
			if s >= 0 then
				-- Down on its outer side, one hop, and it lies.
				local e = clamp(s / 0.34, 0, 1)
				local out = print.side * 0.95 * e
				local up = if e < 1
					then 1.3 + 0.7 * e - 1.7 * e * e
					else 0.3 + 0.24 * exp(-(s - 0.34) * 8) * abs(sin((s - 0.34) * 15))
				head:Put(
					foot * CFrame.new(out, up, -0.12) * CFrame.Angles(0, 0, -print.side * 1.9 * e),
					V(1.05, 1.05, 0.3) * gone
				)
			else
				head:Hide()
			end
			local bird = state.birds[n]
			local b = s - 0.4
			if b > 0 and print.id % 2 == 0 then
				local e = Ease.out(clamp(b / 0.4, 0, 1))
				bird:Show(
					if e < 1 or left < 0.4 then 1 + floor(t * 12) % 2 else 3,
					foot
						* CFrame.new(
							-1.2 * (1 - e),
							0.92 + 1.6 * (1 - e) + (if left < 0.4 then (0.4 - left) * 6 else 0),
							-0.1
						),
					V(0.62, 0.62, 0.3) * clamp(b / 0.1, 0.02, 1) * clamp(left / 0.16, 0.02, 1)
				)
			else
				bird:Hide()
			end
			for _, when in { 0.05, OLD, OLD + 0.34 } do
				if age >= when and age - dt < when then
					kit:Put(
						state.spot,
						CFrame.new(
							(foot * CFrame.new(if when > OLD then print.side * 0.95 else 0, 0.15, 0)).Position
						)
					)
					state.dust:Burst(2)
				end
			end
		end)
		steps:Rest(state.heads)
		steps:Rest(state.birds)
	end,
}
