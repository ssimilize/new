--!native
--[[
	Upstairs Neighbour: under the meadow somebody is at work, and it is always just there where she puts her foot. A mole with a
	helmet comes up, with a lump on the helmet, and shakes its shovel. Every third one only holds up a sign.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local CARD = { line = 0, tones = false }

local sin, clamp, max, abs = math.sin, math.clamp, math.max, math.abs

local function mound(kit: any): any
	return Toon.thing(kit, "mole.mound", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local heap = Toon.Brush.smooth({
			{ -0.98, 0 },
			{ -0.8, 0.28 },
			{ -0.46, 0.5 },
			{ 0, 0.56 },
			{ 0.46, 0.5 },
			{ 0.8, 0.28 },
			{ 0.98, 0 },
			{ 0, -0.14 },
		}, true, 3)
		card:Rim(heap, 0.09, k.ink)
		card:Fill(heap, 0x9A6238)
		card:Fill(
			Toon.Brush.smooth(
				{ { -0.74, 0.16 }, { -0.4, 0.4 }, { 0, 0.44 }, { 0.3, 0.38 }, { 0, 0.22 } },
				true,
				3
			),
			0xBE8452
		)
		for _, p in { { -0.86, 0.02, 0.15 }, { 0.9, 0.04, 0.17 }, { 0.5, 0.12, 0.13 }, { -0.3, 0.06, 0.12 } } do
			card:Fill(Toon.oval(p[1], p[2], p[3] + 0.06, p[3] + 0.05), k.ink)
			card:Fill(Toon.oval(p[1], p[2], p[3], p[3] - 0.01), 0xA97043)
		end
		return card.shape
	end, CARD)
end

-- Its middle at 0; it looks out down to -0.7. kind 1, 2 the shovel up and down, 3 the sign
local function mole(kit: any, kind: number): any
	return Toon.thing(kit, "mole.mole" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat, skin = 0x6B5A86, 0xFFB3BE
		local body = Pals.box(-0.52, -0.9, 0.52, 0.5, 0.48)
		local function arm(points: { { number } })
			card:Line(points, 0.36, k.ink, 2)
			card:Line(points, 0.2, coat, 2)
			local p = points[#points]
			card:Fill(Toon.oval(p[1], p[2], 0.2, 0.19), k.ink)
			card:Fill(Toon.oval(p[1], p[2], 0.14, 0.13), skin)
		end
		if kind == 3 then
			card:Line({ { 0.72, -0.5 }, { 0.72, 0.7 } }, 0.2, k.ink, 1)
			card:Line({ { 0.72, -0.5 }, { 0.72, 0.7 } }, 0.09, 0xD98A4A, 1)
			local sign = Pals.box(0.22, 0.52, 1.3, 1.36, 0.1)
			card:Rim(sign, 0.09, k.ink)
			card:Fill(sign, 0xFFF6E0)
			-- A shoe, crossed out: everybody can read that.
			local shoe = Toon.Brush.smooth({
				{ 0.5, 1.12 },
				{ 0.72, 1.12 },
				{ 0.78, 0.94 },
				{ 1.06, 0.88 },
				{ 1.08, 0.74 },
				{ 0.5, 0.74 },
			}, true, 2)
			card:Fill(shoe, k.ink)
			card:Line({ { 0.4, 0.66 }, { 1.12, 1.22 } }, 0.13, 0xE8384F, 1)
		else
			local tip = if kind == 1 then { 1.02, 0.92 } else { 1.16, 0.5 }
			local low = if kind == 1 then { 0.62, -0.1 } else { 0.56, -0.08 }
			local dir = V(tip[1] - low[1], tip[2] - low[2], 0).Unit
			card:Line({ low, tip }, 0.2, k.ink, 1)
			card:Line({ low, tip }, 0.09, 0xD98A4A, 1)
			local blade =
				Toon.oval(tip[1] + dir.X * 0.22, tip[2] + dir.Y * 0.22, 0.3, 0.21, math.atan2(dir.Y, dir.X))
			card:Rim(blade, 0.08, k.ink)
			card:Fill(blade, 0xD5DEEE)
		end
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, coat)
		card:Fill(Toon.oval(0, -0.36, 0.32, 0.36), 0x9C8AB8)
		arm({ { 0.42, -0.34 }, { 0.72, -0.2 }, { 0.72, 0.02 } })
		arm({ { -0.42, -0.34 }, { -0.66, -0.36 }, { -0.72, -0.18 } })
		card:Fill(Toon.oval(-0.2, 0.1, 0.28, 0.3), 0xCFC2E6)
		card:Fill(Toon.oval(0.2, 0.1, 0.28, 0.3), 0xCFC2E6)
		card:Fill(Toon.oval(0, -0.08, 0.34, 0.22), 0xCFC2E6)
		Pals.face(card, w, { y = 0.08, size = 0.78, mood = if kind == 3 then "sulk" else "grr", ink = k.ink })
		card:Fill(Toon.oval(0, -0.02, 0.18, 0.14), k.ink)
		card:Fill(Toon.oval(0, 0, 0.12, 0.09), skin)
		-- The helmet, its lamp, and the lump that is her doing.
		local lump = Toon.oval(-0.22, 0.98, 0.18, 0.18)
		card:Rim(lump, 0.07, k.ink)
		card:Fill(lump, 0xFF7B6B)
		local helmet = Toon.Brush.smooth(
			{ { -0.54, 0.38 }, { -0.44, 0.78 }, { 0, 0.98 }, { 0.44, 0.78 }, { 0.54, 0.38 } },
			true,
			3
		)
		card:Rim(helmet, 0.08, k.ink)
		card:Fill(helmet, k.glow)
		local brim = Pals.box(-0.66, 0.32, 0.66, 0.48, 0.07)
		card:Rim(brim, 0.07, k.ink)
		card:Fill(brim, w.Colour.mix(k.glow, k.ink, 0.18))
		card:Fill(Toon.oval(0.08, 0.68, 0.18, 0.17), k.ink)
		card:Fill(Toon.oval(0.08, 0.68, 0.11, 0.1), 0xFFFFFF)
		return card.shape
	end, CARD)
end

return {
	id = "mole",
	slot = "steps",
	name = "Upstairs Neighbour",
	line = "Somebody lives down there. Somebody works nights.",
	set = "lanternmoth",
	tier = 3,
	channels = { "glow" },
	budget = { particles = 28, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, mounds = {}, moles = {} }
		state.steps = Steps.new(kit, { most = 7, life = 2.3 })
		for i = 1, state.steps.most do
			state.mounds[i] = mound(kit)
			state.moles[i] = Toon.flip(kit, { mole(kit, 1), mole(kit, 2), mole(kit, 3) })
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.spot = kit:Point()
		state.earth = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 28,
			life = { 0.4, 0.7 },
			speed = { 5, 9 },
			size = { { 0, 0.3 }, { 0.8, 0.3 }, { 1, 0 } },
			colour = { 0x9A6238, 0xBE8452, 0x7C4A2A },
			from = "up",
			gravity = 26,
			spin = { -200, 200 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.3, 0)))
			state.earth:Burst(7)
		end
		steps:Each(state.mounds, function(one, print)
			local size = Steps.life(print, 0.3, 0.35)
			local wide, tall = Ease.squash(print.age - 0.2, 0.3)
			one:Put(
				steps:Up(print, print.side * -0.2, 0, 0) * CFrame.new(0, 0, -0.12),
				V(wide, tall, 0.3) * max(size, 0.01)
			)
			-- It waits for a moment (is she gone?) and comes up like a cork.
			local s = print.age - 0.22
			local up = Ease.pop(s, 0.9) * Ease.soft(clamp((print.left - 0.25) / 0.25, 0, 1))
			local cross = s > 0.2
			local sign = print.id % 3 == 0
			state.moles[print.slot]:Show(
				if sign then 3 elseif sin(t * 13 + print.id) > 0 then 1 else 2,
				steps:Up(print, print.side * -0.2, -0.55 + 1.35 * up, 0)
					* CFrame.Angles(0, 0, if cross and not sign then 0.09 * sin(t * 26) else 0),
				V(1, 1 + (if cross and not sign then 0.06 * abs(sin(t * 13)) else 0), 0.3)
					* max(clamp(up * 3, 0, 1), 0.01)
			)
		end)
		steps:Rest(state.moles)
	end,
}
