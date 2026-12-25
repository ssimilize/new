--!native
--[[
	Sidewalk Piano: she walks on keys. Each one goes down under her foot, lights up, and lets out its note, who has been in there
	since the last concert and is glad to see the light.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local CARD = { line = 0, tones = false }

local sin, clamp, max = math.sin, math.clamp, math.max

-- Three keys across her way, together one stud long along it (from v = 0 to -1). The middle one is hers.
local function key(kit: any, lit: number): any
	return Toon.thing(kit, "piano.key" .. lit, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		card:Fill({ -0.52, 0.01, 0.52, 0.01, 0.52, -1.01, -0.52, -1.01 }, k.ink)
		for i = 0, 2 do
			local a, b = -i / 3 - 0.02, -(i + 1) / 3 + 0.02
			local colour = if i == 1 then ({ 0xFFFDF6, k.accent, k.glow, k.main })[lit + 1] else 0xFFFDF6
			local front = if i == 1 and lit > 0 then mix(colour, k.ink, 0.3) else 0xD3CCE2
			card:Fill({ -0.47, a, 0.48, a, 0.48, b, -0.47, b }, front)
			card:Fill({ -0.47, a, 0.41, a, 0.41, b, -0.47, b }, colour)
			if i == 1 and lit > 0 then
				card:Fill(
					{ 0.12, a - 0.04, 0.34, a - 0.04, 0.34, a - 0.09, 0.12, a - 0.09 },
					mix(colour, k.white, 0.65)
				)
			end
		end
		for i = 1, 2 do
			local v = -i / 3
			card:Fill({ -0.52, v + 0.105, 0.06, v + 0.105, 0.06, v - 0.105, -0.52, v - 0.105 }, k.ink)
			card:Fill(
				{ -0.45, v + 0.05, -0.02, v + 0.05, -0.02, v + 0.01, -0.45, v + 0.01 },
				mix(k.ink, k.white, 0.35)
			)
		end
		return card.shape
	end, CARD)
end

local function note(kit: any, kind: number): any
	return Toon.thing(kit, "piano.note" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local colour = ({ k.accent, k.glow, k.main })[kind]
		local function head(u: number, r: number)
			card:Line({ { u + r * 0.86, 0.5 }, { u + r * 0.86, 1.85 } }, 0.24, k.ink, 1)
			local path = Toon.oval(u, 0.5, r, r * 0.86, 0.25)
			card:Rim(path, 0.09, k.ink)
			card:Fill(path, colour)
			card:Fill(
				Toon.oval(u - r * 0.4, 0.5 + r * 0.42, r * 0.26, r * 0.13, 0.5),
				w.Colour.mix(colour, k.white, 0.6)
			)
			card:Line({ { u + r * 0.86, 0.6 }, { u + r * 0.86, 1.8 } }, 0.11, colour, 1)
			Pals.face(card, w, {
				x = u,
				y = 0.54,
				size = r * 0.95,
				mood = if kind == 2 then "happy" else "open",
				ink = k.ink,
			})
		end
		if kind == 2 then
			local bar = { -0.22, 1.86, 1.12, 2.08, 1.12, 1.74, -0.22, 1.52 }
			card:Rim(bar, 0.08, k.ink)
			head(-0.6, 0.46)
			head(0.62, 0.46)
			card:Fill(bar, colour)
		else
			head(0, 0.6)
			if kind == 3 then
				local flag = Toon.Brush.smooth(
					{ { 0.48, 1.9 }, { 0.92, 1.5 }, { 1.0, 1.0 }, { 0.72, 1.3 }, { 0.48, 1.36 } },
					true,
					3
				)
				card:Rim(flag, 0.07, k.ink)
				card:Fill(flag, colour)
			end
		end
		return card.shape
	end, CARD)
end

return {
	id = "piano",
	slot = "steps",
	name = "Sidewalk Piano",
	line = "You walk, it plays. Nobody said it plays well.",
	set = "encore",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 24, parts = 32, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, keys = {}, notes = {} }
		state.steps = Steps.new(kit, { most = 8, life = 2.3 })
		for i = 1, state.steps.most do
			state.keys[i] = Toon.flip(kit, { key(kit, 0), key(kit, i % 3 + 1) })
			state.notes[i] = note(kit, i % 3 + 1)
			if i % 3 == 0 then
				Toon.rest()
			end
		end
		state.spot = kit:Point()
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 24,
			life = { 0.4, 0.7 },
			speed = { 3, 7 },
			size = { { 0, 0 }, { 0.25, 0.46 }, { 1, 0 } },
			colour = { kit.colours.glow, kit.colours.accent, 0xFFFFFF },
			from = "up",
			gravity = 8,
			spin = { -90, 90 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.4, 0)))
			state.stars:Burst(4)
		end
		-- The keys lie side by side along the line she walks, however she turns: each reaches to the next one.
		local prints = steps.prints
		local function middle(print: any): Vector3
			return print.place + print.right * print.side * 0.32
		end
		local index = {}
		for i, print in prints do
			index[print] = i
		end
		steps:Each(state.keys, function(one, print)
			local i = index[print]
			local here = middle(print)
			local newer, older = prints[i - 1], prints[i + 1]
			local front = if newer then (here + middle(newer)) / 2 else here + print.way * 1.1
			local back = if older then (here + middle(older)) / 2 else here - print.way * 1.1
			local y = front - back
			local long = clamp(y.Magnitude, 0.6, 3.4)
			y = if y.Magnitude > 0.05 then y.Unit else print.way
			local z = V(0, -1, 0)
			local come = Ease.pop(print.age * 1.6, 1)
			local go = Ease.soft(clamp(print.left / 0.4, 0, 1))
			-- It goes down under the foot and comes up again.
			local down = 0.12 * Ease.soft(clamp((print.age - 0.16) / 0.2, 0, 1))
			one:Show(
				if print.age < 1.15 then 2 else 1,
				CFrame.fromMatrix(front + V(0, down + 0.004 * (print.id % 2), 0), y:Cross(z), y, z),
				V(3.1 * max(come * go, 0.01), long, 0.05)
			)
		end)
		steps:Each(state.notes, function(one, print)
			local s = print.age - 0.08
			local up = 0.3 + 1.5 * Ease.out(clamp(s / 1.6, 0, 1))
			local size = Ease.pop(s, 0.9) * Ease.soft(clamp(print.left / 0.5, 0, 1)) * 0.78
			local wide, tall = Ease.squash(s, 0.4)
			one:Put(
				steps:Up(print, print.side * -0.5 + 0.25 * sin(t * 3 + print.id), up, 0)
					* CFrame.Angles(0, 0, 0.22 * sin(t * 6 + print.id)),
				V(wide, tall, 0.3) * max(size, 0.01)
			)
		end)
	end,
}
