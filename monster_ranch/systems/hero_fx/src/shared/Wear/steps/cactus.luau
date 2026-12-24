--!native
--[[
	Free Hugs: a cactus grows where she has been, with both arms wide open and a flower behind the ear. She has gone. It waits. It
	lets its arms down. It will try the next one.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, max, pi, clamp = math.sin, math.cos, math.max, math.pi, math.clamp
local CARD = { line = 0, tones = false }

-- Its foot at 0. arms: 1 half, 2 open wide, 3 down
local function cactus(kit: any, arms: number, mood: string): any
	return Toon.thing(kit, "cactus.c" .. arms .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local green, light, dark = 0x5DBE6A, 0xA6E58F, 0x3C8F52
		for side = -1, 1, 2 do
			local arm = ({
				{ { side * 0.4, 0.86 }, { side * 0.86, 0.9 }, { side * 0.92, 1.24 } },
				{ { side * 0.4, 0.9 }, { side * 1.02, 1.06 }, { side * 1.34, 1.62 } },
				{ { side * 0.4, 0.9 }, { side * 0.84, 0.74 }, { side * 0.88, 0.3 } },
			})[arms]
			card:Line(arm, 0.52, k.ink, 3)
			card:Fill(Toon.oval(arm[3][1], arm[3][2], 0.26, 0.26), k.ink)
			card:Line(arm, 0.34, green, 3)
			card:Fill(Toon.oval(arm[3][1], arm[3][2], 0.17, 0.17), green)
			for i = 1, 3 do
				local p = arm[i]
				card:Fill(Toon.oval(p[1] + side * 0.02, p[2] + 0.05, 0.035, 0.05), light)
			end
		end
		local body = Pals.box(-0.52, -0.06, 0.52, 1.9, 0.5)
		card:Rim(body, 0.1, k.ink)
		card:Fill(body, green)
		for i = -1, 1 do
			card:Line({ { i * 0.28, 0.12 }, { i * 0.3, 0.72 } }, 0.05, dark, 1)
		end
		card:Line({ { -0.26, 1.64 }, { -0.12, 1.74 } }, 0.09, light, 1)
		-- Thorns, small and white: it knows.
		for _, p in { { -0.5, 0.5 }, { 0.5, 0.42 }, { -0.5, 1.66 }, { 0.14, 0.3 }, { -0.16, 0.44 } } do
			card:Line({ { p[1] - 0.07, p[2] + 0.06 }, { p[1] + 0.07, p[2] - 0.06 } }, 0.035, 0xFFFFFF, 1)
			card:Line({ { p[1] - 0.07, p[2] - 0.06 }, { p[1] + 0.07, p[2] + 0.06 } }, 0.035, 0xFFFFFF, 1)
		end
		for i = 0, 4 do
			local a = i / 5 * 2 * pi
			card:Fill(Toon.oval(0.42 + cos(a) * 0.2, 1.78 + sin(a) * 0.2, 0.19, 0.19), k.ink)
		end
		for i = 0, 4 do
			local a = i / 5 * 2 * pi
			card:Fill(Toon.oval(0.42 + cos(a) * 0.2, 1.78 + sin(a) * 0.2, 0.13, 0.13), Pals.bright(w, k.main))
		end
		card:Fill(Toon.oval(0.42, 1.78, 0.12, 0.12), k.glow)
		Pals.face(card, w, { y = 1.22, size = 0.66, mood = mood, ink = k.ink })
		if arms == 3 then
			card:Fill(Toon.oval(-0.42, 1.0, 0.1, 0.14), k.ink)
			card:Fill(Toon.oval(-0.42, 1.0, 0.06, 0.1), 0x8FDCFF)
		end
		return card.shape
	end, CARD)
end

local function sand(kit: any): any
	return Toon.thing(kit, "cactus.sand", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.oval(0, 0, 0.84, 0.84), k.ink)
		card:Fill(Toon.oval(0, 0, 0.75, 0.75), 0xE9B866)
		card:Fill(Toon.oval(0.05, 0.06, 0.5, 0.5), 0xFFDB96)
		return card.shape
	end, CARD)
end

return {
	id = "cactus",
	slot = "steps",
	name = "Free Hugs",
	line = "It has practised all week. Nobody has said yes so far.",
	set = "stitches",
	tier = 3,
	channels = { "main", "glow" },
	budget = { particles = 24, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		local steps = Steps.new(kit, { most = 7, life = 2.4, few = 4 })
		state.steps = steps
		state.sand = steps:Make(function()
			return sand(kit)
		end)
		state.cacti = steps:Make(function()
			return Toon.flip(
				kit,
				{ cactus(kit, 1, "smile"), cactus(kit, 2, "happy"), cactus(kit, 3, "sulk") }
			)
		end)
		state.spot = kit:Point()
		state.hearts = kit:Spray(state.spot, {
			sprite = "heart",
			n = 24,
			life = { 0.6, 1 },
			speed = { 3, 6 },
			size = { { 0, 0 }, { 0.2, 0.44 }, { 0.8, 0.36 }, { 1, 0 } },
			colour = { 0xFF7BA8, 0xFFFFFF },
			from = "up",
			gravity = 3,
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		steps:Each(state.sand, function(one, print)
			local a = print.age
			one:Put(steps:Flat(print, 0.01), V(0.8, 0.8, 0.05) * max(Steps.life(print, 0.14, 0.25), 0.01))
			local up = Ease.pop(a - 0.06, 1) * Ease.soft(clamp((print.left - 0.05) / 0.3, 0, 1))
			local open = a > 0.2 and a < 0.95
			if open and not print.asked then
				print.asked = true
				kit:Put(state.spot, steps:Up(print, 0, 1.7, 0))
				state.hearts:Burst(4)
			end
			local wide, tall = Ease.squash(a - 0.2, 0.35)
			if a > 0.95 then
				wide, tall = Ease.squash(a - 0.95, 0.2)
			end
			state.cacti[print.slot]:Show(
				if a < 0.2 then 1 elseif open then 2 else 3,
				steps:Up(print, 0, 0, 0)
					* CFrame.Angles(0, 0, if open then 0.1 * sin(t * 9 + print.id) else 0.03 * sin(t * 2)),
				V(0.9 * wide, max(0.9 * tall * up, 0.01), 0.3) * clamp(up * 4, 0.01, 1)
			)
		end)
		steps:Rest(state.cacti)
	end,
}
