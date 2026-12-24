--!native
--[[
	Bless You: where she has trodden a flower opens, looks up, breathes in the scent of itself, and sneezes.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp = math.sin, math.exp
local CARD = { line = 0, tones = false }

local function stem(kit: any): any
	return Toon.thing(kit, "bloom.stem", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local rim = w.Colour.mix(k.ink, 0x1E5B3A, 0.6)
		card:Line({ { 0, 0 }, { 0.05, 0.5 }, { 0, 1 } }, 0.24, rim, 3)
		for side = -1, 1, 2 do
			local leaf = Toon.Brush.smooth(
				{ { 0, 0.08 }, { side * 0.3, 0.12 }, { side * 0.72, 0.42 }, { side * 0.34, 0.46 } },
				true,
				3
			)
			card:Rim(leaf, 0.07, rim)
			card:Fill(leaf, 0x5FC458)
			card:Line({ { side * 0.08, 0.14 }, { side * 0.5, 0.36 } }, 0.04, 0xA9E57A, 1)
		end
		card:Line({ { 0, 0 }, { 0.05, 0.5 }, { 0, 1 } }, 0.12, 0x5FC458, 3)
		return card.shape
	end, CARD)
end

local function flower(kit: any, kind: number): any
	return Pals.moods(
		kit,
		"bloom.head" .. kind,
		{ "smile", "oh", "blink", "happy" },
		function(card, w, c, mood)
			local k = Pals.colours(w, c)
			local colour = ({ k.accent, k.main, k.glow })[kind]
			local many = if kind == 3 then 9 else 6
			for pass = 1, 2 do
				for i = 0, many - 1 do
					local a = i / many * math.pi * 2 + 0.26
					local r = if mood == "blink" then 0.5 else 0.62
					local petal =
						Toon.oval(math.cos(a) * r, math.sin(a) * r, 0.42, if many == 9 then 0.22 else 0.33, a)
					if pass == 1 then
						card:Rim(petal, 0.09, k.ink)
					else
						card:Fill(petal, if i % 2 == 0 then colour else w.Colour.mix(colour, k.white, 0.35))
					end
				end
			end
			card:Fill(Toon.oval(0, 0, 0.62, 0.6), k.ink)
			card:Fill(Toon.oval(0, 0, 0.54, 0.52), if kind == 3 then 0xFFF1CF else 0xFFE27A)
			Pals.face(card, w, { y = 0.02, size = 0.62, mood = mood, ink = k.ink })
		end
	)
end

return {
	id = "bloom",
	slot = "steps",
	name = "Bless You",
	line = "Flowers grow where you walk. They are allergic to each other.",
	set = "sixwings",
	tier = 2,
	channels = { "main", "accent", "glow" },
	budget = { particles = 36, parts = 36, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, stems = {}, heads = {} }
		state.steps = Steps.new(kit, { most = 7, life = 2.5 })
		for i = 1, state.steps.most do
			state.stems[i] = stem(kit)
			state.heads[i] = flower(kit, i % 3 + 1)
			if i % 3 == 0 then
				Toon.rest()
			end
		end
		state.spot = kit:Point()
		state.pollen = kit:Spray(state.spot, {
			sprite = "petal",
			n = 36,
			life = { 0.6, 1.1 },
			speed = { 4, 8 },
			size = { { 0, 0.2 }, { 0.3, 0.42 }, { 0.8, 0.36 }, { 1, 0 } },
			colour = { kit.colours.accent, kit.colours.glow, 0xFFFFFF },
			from = "ball",
			gravity = 6,
			drag = 2,
			spin = { -160, 160 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		steps:Each(state.stems, function(one, print)
			local tall = (0.85 + 0.35 * (print.id % 3) / 2)
				* Ease.pop(print.age * 0.8, 1)
				* Ease.soft(math.clamp(print.left / 0.35, 0, 1))
			-- It breathes in (up and back), and then everything goes down at once.
			local sneeze = 0.62 + 0.25 * (print.id % 2)
			local s = print.age - sneeze
			local lean = if s < 0
				then 0.32 * Ease.soft(math.clamp(1 + s / 0.35, 0, 1))
				else 0.32 - 1.0 * exp(-s * 5) * math.cos(s * 14) - 0.32 * math.min(s * 4, 1)
			lean = lean * (if print.id % 4 < 2 then 1 else -1) + 0.07 * sin(t * 3 + print.id)
			local foot = steps:Up(print, 0, 0, 0)
			one:Put(foot * CFrame.Angles(0, 0, lean * 0.5), V(1, math.max(tall, 0.01), 0.3))
			local head = state.heads[print.slot]
			local up = foot
				* CFrame.Angles(0, 0, lean * 0.5)
				* CFrame.new(0, tall, -0.06)
				* CFrame.Angles(0, 0, lean)
			local open = Ease.pop(print.age - 0.12, 0.9)
				* Ease.soft(math.clamp(print.left / 0.45, 0, 1))
				* 0.72
			local wide, high = Ease.squash(s, 0.5)
			head:Show(
				if s < -0.3 then "smile" elseif s < 0 then "oh" elseif s < 0.3 then "blink" else "happy",
				up,
				V(wide, high, 0.3) * math.max(open, 0.01)
			)
			if s >= 0 and not print.sneezed then
				print.sneezed = true
				kit:Put(state.spot, up * CFrame.new(0, 0, -0.3))
				state.pollen:Burst(6)
			end
		end)
		steps:Rest(state.heads)
	end,
}
