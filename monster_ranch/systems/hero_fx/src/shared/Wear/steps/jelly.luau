--!native
--[[
	Do Not Shake: she steps on it, it goes flat, it comes up again, and then it cannot stop. A jelly on a plate, with a cherry
	that would like to get off.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, max, pi, clamp, exp = math.sin, math.cos, math.max, math.pi, math.clamp, math.exp
local CARD = { line = 0, tones = false }

local function plate(kit: any): any
	return Toon.thing(kit, "jelly.plate", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.oval(0, 0, 1.1, 1.1), k.ink)
		card:Fill(Toon.oval(0, 0, 1.0, 1.0), 0xFFFFFF)
		card:Fill(Toon.oval(0, 0, 0.72, 0.72), 0xDDE6F6)
		return card.shape
	end, CARD)
end

-- Its foot at 0, two high
local function jelly(kit: any, kind: number, mood: string): any
	return Toon.thing(kit, "jelly.j" .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local colour = Pals.bright(w, ({ k.main, k.accent, 0x7BDCA0 })[kind])
		local function shape(r: number): any
			return Toon.Brush.smooth({
				{ -0.95 * r, 0 },
				{ -0.98 * r, 0.24 },
				{ -0.76 * r, 1.0 },
				{ -0.62 * r, 1.4 },
				{ -0.4 * r, 1.56 },
				{ 0, 1.6 },
				{ 0.4 * r, 1.56 },
				{ 0.62 * r, 1.4 },
				{ 0.76 * r, 1.0 },
				{ 0.98 * r, 0.24 },
				{ 0.95 * r, 0 },
				{ 0, -0.08 },
			}, true, 3)
		end
		card:Rim(shape(1), 0.1, k.ink)
		card:Fill(shape(1), colour)
		-- The grooves of the mould, and light that has got in.
		for i = -1, 1 do
			card:Line({ { i * 0.5, 0.12 }, { i * 0.38, 1.3 } }, { 0.16, 0.06 }, mix(colour, k.ink, 0.16), 1)
		end
		card:Fill(Toon.oval(0, 0.16, 0.8, 0.13), mix(colour, 0xFFFFFF, 0.35))
		card:Fill(Toon.oval(0, 1.42, 0.5, 0.1), mix(colour, 0xFFFFFF, 0.4))
		card:Line({ { -0.74, 0.5 }, { -0.62, 1.1 } }, { 0.05, 0.14, 0.04 }, 0xFFFFFF, 2)
		Pals.face(card, w, { y = 0.76, size = 0.8, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

local function cherry(kit: any): any
	return Toon.thing(kit, "jelly.cherry", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Line({ { 0, 0.3 }, { 0.1, 0.7 }, { 0.36, 0.86 } }, 0.12, k.ink, 3)
		card:Fill(Toon.oval(0, 0.1, 0.42, 0.4), k.ink)
		card:Fill(Toon.oval(0, 0.1, 0.33, 0.31), 0xE8384F)
		Pals.face(card, w, { y = 0.14, size = 0.32, mood = "oh", ink = k.ink, cheek = false })
		return card.shape
	end, CARD)
end

return {
	id = "jelly",
	slot = "steps",
	name = "Do Not Shake",
	line = "It will stop in a minute. The cherry does not believe that.",
	set = "moonwitch",
	tier = 2,
	channels = { "main", "accent" },
	budget = { particles = 24, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		local steps = Steps.new(kit, { most = 7, life = 2.4 })
		state.steps = steps
		state.plates = steps:Make(function()
			return plate(kit)
		end)
		state.jellies = steps:Make(function(i)
			return Toon.flip(kit, { jelly(kit, i % 3 + 1, "oh"), jelly(kit, i % 3 + 1, "happy") })
		end)
		state.cherries = steps:Make(function()
			return cherry(kit)
		end)
		state.spot = kit:Point()
		state.drops = kit:Spray(state.spot, {
			sprite = "drop",
			n = 24,
			life = { 0.35, 0.6 },
			speed = { 5, 9 },
			size = { { 0, 0.3 }, { 0.6, 0.3 }, { 1, 0 } },
			colour = { kit.colours.main, kit.colours.accent, 0xFFFFFF },
			from = "up",
			gravity = 24,
			aim = true,
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.3, 0)))
			state.drops:Burst(5)
		end
		steps:Each(state.plates, function(one, print)
			local a = print.age
			one:Put(steps:Flat(print, 0.01), V(0.92, 0.92, 0.05) * max(Steps.life(print, 0.12, 0.25), 0.01))
			local there = clamp(a * 16, 0, 1) * Ease.soft(clamp((print.left - 0.05) / 0.25, 0, 1))
			-- Flat, too high, too flat: a spring that dies out slowly.
			local tall = 1 - 0.82 * exp(-a * 3.2) * cos(a * 17)
			local sway = 0.24 * exp(-a * 1.1) * sin(a * 13 + print.side)
			local foot = steps:Up(print, 0, 0, 0)
			state.jellies[print.slot]:Show(
				if a < 0.5 then 1 else 2,
				foot * CFrame.Angles(0, 0, sway),
				V(0.86 * (1 + (1 - tall) * 0.5), max(0.86 * tall, 0.05), 0.3) * max(there, 0.01)
			)
			-- The cherry is thrown up by it and comes down a little beside where it was.
			local s = clamp((a - 0.1) / 0.62, 0, 1)
			local top = foot
				* CFrame.Angles(0, 0, sway)
				* CFrame.new(0, 1.36 * tall + 1.5 * Ease.hop(s), -0.1)
				* CFrame.Angles(0, 0, sway * 2 + 2 * pi * s * print.side)
			state.cherries[print.slot]:Put(top, V(0.86, 0.86, 0.3) * max(there, 0.01))
		end)
		steps:Rest(state.jellies)
		steps:Rest(state.cherries)
	end,
}
