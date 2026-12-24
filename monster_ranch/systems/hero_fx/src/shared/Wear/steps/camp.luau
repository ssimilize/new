--!native
--[[
	Small Camp Fire: sparks under her soles are enough. On every little fire a marshmallow is already waiting on its stick: white,
	golden, golden, golden, black.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, max, floor, pi, clamp, exp =
	math.sin, math.cos, math.max, math.floor, math.pi, math.clamp, math.exp
local CARD = { line = 0, tones = false }

local function ash(kit: any): any
	return Toon.thing(kit, "camp.ash", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.oval(0, 0, 0.92, 0.92), 0xFFB35A)
		card:Fill(Toon.oval(0, 0, 0.74, 0.74), 0x5A3B33)
		for i = 0, 6 do
			local a = i / 7 * 2 * pi
			card:Fill(Toon.oval(cos(a) * 0.74, sin(a) * 0.74, 0.27, 0.23, a), k.ink)
		end
		for i = 0, 6 do
			local a = i / 7 * 2 * pi
			card:Fill(Toon.oval(cos(a) * 0.74, sin(a) * 0.74, 0.19, 0.15, a), 0xB8BDD2)
		end
		return card.shape
	end, CARD)
end

local function fire(kit: any, step: number): any
	return Toon.thing(kit, "camp.fire" .. step, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Line({ { -0.62, 0.02 }, { 0.5, 0.3 } }, 0.32, k.ink, 1)
		card:Line({ { 0.62, 0.02 }, { -0.5, 0.3 } }, 0.32, k.ink, 1)
		card:Line({ { -0.62, 0.02 }, { 0.5, 0.3 } }, 0.18, 0xA05F32, 1)
		card:Line({ { 0.62, 0.02 }, { -0.5, 0.3 } }, 0.18, 0xB9733E, 1)
		local q = if step == 1 then 1 else -1
		local function flame(r: number, up: number): any
			return Toon.Brush.smooth({
				{ -0.5 * r, 0.3 },
				{ -0.6 * r, 0.7 },
				{ (-0.42 - 0.08 * q) * r, 0.7 + 0.5 * up },
				{ -0.2 * r, 0.76 + 0.2 * up },
				{ 0.1 * q * r, 0.7 + 1.0 * up },
				{ 0.2 * r, 0.76 + 0.26 * up },
				{ (0.46 - 0.08 * q) * r, 0.7 + 0.42 * up },
				{ 0.6 * r, 0.7 },
				{ 0.5 * r, 0.3 },
				{ 0, 0.18 },
			}, true, 3)
		end
		card:Rim(flame(1, 0.94), 0.1, k.ink)
		card:Fill(flame(1, 0.94), 0xFF7B34)
		card:Fill(flame(0.72, 0.62), 0xFFB83A)
		card:Fill(flame(0.44, 0.3), 0xFFEFA0)
		Pals.face(card, w, { y = 0.62, size = 0.44, mood = "happy", ink = k.ink, cheek = false })
		return card.shape
	end, CARD)
end

-- 1 white, 2 golden, 3 black. On a stick that comes from below right
local function sweet(kit: any, kind: number): any
	return Toon.thing(kit, "camp.sweet" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Line({ { 0.2, -0.3 }, { 1.1, -1.5 } }, 0.15, k.ink, 1)
		card:Line({ { 0.2, -0.3 }, { 1.1, -1.5 } }, 0.06, 0xD98A4A, 1)
		local colour = ({ 0xFFFFFF, 0xF2B45E, 0x4A3A44 })[kind]
		local body = Pals.box(-0.5, -0.44, 0.5, 0.48, 0.2)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, colour)
		card:Fill(
			Toon.oval(0, 0.36, 0.42, 0.11),
			w.Colour.mix(colour, 0xFFFFFF, if kind == 3 then 0.25 else 0.6)
		)
		if kind == 3 then
			card:Fill(Toon.oval(0, 0.0, 0.42, 0.28), 0x8A7480)
		end
		Pals.face(card, w, { y = 0.06, size = 0.5, mood = ({ "smile", "happy", "oh" })[kind], ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "camp",
	slot = "steps",
	name = "Small Camp Fire",
	line = "White, golden, golden, golden, oh no.",
	set = "dragonlord",
	tier = 3,
	channels = {},
	budget = { particles = 26, parts = 46, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		local steps = Steps.new(kit, { most = 6, life = 2.1, few = 4 })
		state.steps = steps
		state.ash = steps:Make(function()
			return ash(kit)
		end)
		state.fires = steps:Make(function()
			return Toon.flip(kit, { fire(kit, 1), fire(kit, 2) })
		end)
		state.sweets = steps:Make(function()
			return Toon.flip(kit, { sweet(kit, 1), sweet(kit, 2), sweet(kit, 3) })
		end)
		state.spot, state.top = kit:Point(), kit:Point()
		state.sparks = kit:Spray(state.spot, {
			sprite = "spark",
			n = 26,
			life = { 0.5, 0.9 },
			speed = { 4, 8 },
			size = { { 0, 0.4 }, { 1, 0 } },
			colour = { 0xFFB83A, 0xFFEFA0, 0xFF7B34 },
			from = "up",
			gravity = -2,
			drag = 1,
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.4, 0)))
			state.sparks:Burst(5)
		end
		steps:Each(state.ash, function(one, print)
			local a = print.age
			one:Put(steps:Flat(print, 0.01), V(0.86, 0.86, 0.05) * max(Steps.life(print, 0.12, 0.3), 0.01))
			local up = Ease.pop(a - 0.03, 1) * Ease.soft(clamp((print.left - 0.1) / 0.35, 0, 1))
			local foot = steps:Up(print, 0, 0, 0)
			state.fires[print.slot]:Show(
				floor(t * 9 + print.id * 0.5) % 2 + 1,
				foot,
				V(0.86, max(0.86 * up * (1 + 0.06 * sin(t * 17 + print.id)), 0.01), 0.3)
					* clamp(up * 4, 0.01, 1)
			)
			-- It turns on its stick, and is black when one is not looking.
			local b = a - 0.12
			local there = Ease.pop(b, 0.9) * Ease.soft(clamp((print.left - 0.05) / 0.25, 0, 1))
			local black = a > 1.25
			local fright = if black then 0.07 * sin(t * 44) * exp(-(a - 1.25) * 4) else 0
			state.sweets[print.slot]:Show(
				if a < 0.42 then 1 elseif not black then 2 else 3,
				foot
					* CFrame.new(-0.12 + fright, 1.72 + 0.1 * sin(t * 5 + print.id), -0.1)
					* CFrame.Angles(0, 0, 0.13 * sin(t * 3.3 + print.id * 2)),
				V(0.8, 0.8, 0.3) * max(there, 0.01)
			)
		end)
		steps:Rest(state.fires)
		steps:Rest(state.sweets)
	end,
}
