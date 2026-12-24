--!native
--[[
	Small Town: the houses here know her. They duck when she comes, wait until the foot is gone, stand up again, and then
	somebody opens the window and says something about it.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local CARD = { line = 0, tones = false }

local sin, clamp, max, abs = math.sin, math.clamp, math.max, math.abs

-- kind 1 a cottage, 2 a tower with a pointed hat, 3 a shop. Its feet at 0.
local function house(kit: any, kind: number): any
	return Toon.thing(kit, "town.house" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local wide = ({ 0.72, 0.5, 0.86 })[kind]
		local high = ({ 0.9, 1.35, 0.95 })[kind]
		local wall = ({ 0xFFF1D6, 0xF7DDE8, 0xDDEBFB })[kind]
		local roof = ({ k.main, k.accent, k.glow })[kind]
		local top = ({ 1.62, 2.3, 1.45 })[kind]
		if kind == 1 then
			card:Fill({ 0.28, 1.0, 0.56, 1.0, 0.56, 1.66, 0.28, 1.66 }, k.ink)
			card:Fill({ 0.35, 1.0, 0.49, 1.0, 0.49, 1.58, 0.35, 1.58 }, 0xC9755A)
		end
		local box = { -wide, 0, wide, 0, wide, high, -wide, high }
		card:Rim(box, 0.09, k.ink)
		card:Fill(box, wall)
		card:Fill({ -wide, 0, wide, 0, wide, 0.12, -wide, 0.12 }, mix(wall, k.ink, 0.25))
		local hat = if kind == 3
			then { -wide - 0.16, high - 0.06, wide + 0.16, high - 0.06, wide * 0.8, top, -wide * 0.8, top }
			else { -wide - 0.2, high - 0.06, wide + 0.2, high - 0.06, 0, top }
		card:Rim(hat, 0.09, k.ink)
		card:Fill(hat, roof)
		card:Line(
			{ { hat[1] + 0.1, hat[2] + 0.1 }, { hat[3] - 0.1, hat[4] + 0.1 } },
			0.09,
			mix(roof, k.white, 0.45),
			1
		)
		-- A door on one side, with a knob.
		local u = if kind == 2 then 0 else -wide * 0.52
		local door = Toon.Brush.smooth(
			{ { u - 0.17, 0.0 }, { u - 0.17, 0.34 }, { u, 0.5 }, { u + 0.17, 0.34 }, { u + 0.17, 0.0 } },
			true,
			2
		)
		card:Rim(door, 0.05, k.ink)
		card:Fill(door, mix(roof, k.ink, 0.25))
		card:Fill(Toon.oval(u + 0.08, 0.22, 0.035, 0.035), 0xFFE27A)
		return card.shape
	end, CARD)
end

-- The window: 1 shut and dark, 2 light and somebody in it, who shakes a fist
local function window(kit: any, kind: number, open: number): any
	return Toon.thing(kit, "town.window" .. kind .. open, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local frame = Pals.box(-0.3, -0.28, 0.3, 0.28, 0.07)
		card:Rim(frame, 0.07, k.ink)
		if open == 0 then
			card:Fill(frame, 0x4B5C9A)
			card:Line({ { -0.18, 0.02 }, { 0.02, 0.2 } }, 0.05, 0x8FA4DC, 1)
			card:Line({ { 0, 0.28 }, { 0, -0.28 } }, 0.05, k.ink, 1)
			card:Line({ { -0.3, 0 }, { 0.3, 0 } }, 0.05, k.ink, 1)
		else
			card:Fill(frame, 0xFFE27A)
			for side = -1, 1, 2 do
				local shutter = { side * 0.34, -0.3, side * 0.56, -0.24, side * 0.56, 0.24, side * 0.34, 0.3 }
				card:Rim(shutter, 0.05, k.ink)
				card:Fill(shutter, ({ k.main, k.accent, k.glow })[kind])
			end
			Pals.head(card, w, {
				kind = ({ "mouse", "bear", "bunny" })[kind],
				y = 0.02,
				size = 0.4,
				mood = "grr",
				ink = k.ink,
			})
			card:Line({ { 0.34, -0.16 }, { 0.56, 0.02 }, { 0.56, 0.3 } }, 0.2, k.ink, 2)
			card:Fill(Toon.oval(0.56, 0.36, 0.16, 0.15), k.ink)
			local coat = ({ 0xB4B8CC, 0xB9794A, 0xF6ECE6 })[kind]
			card:Line({ { 0.34, -0.16 }, { 0.56, 0.02 }, { 0.56, 0.3 } }, 0.1, coat, 2)
			card:Fill(Toon.oval(0.56, 0.36, 0.11, 0.1), coat)
		end
		return card.shape
	end, CARD)
end

return {
	id = "town",
	slot = "steps",
	name = "Small Town",
	line = "The houses duck when you come. Afterwards they have a word with you.",
	set = "tinyterror",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 26, parts = 34, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, houses = {}, windows = {} }
		state.steps = Steps.new(kit, { most = 7, life = 2.7 })
		for i = 1, state.steps.most do
			local kind = i % 3 + 1
			state.houses[i] = house(kit, kind)
			state.windows[i] = Toon.flip(kit, { window(kit, kind, 0), window(kit, kind, 1) })
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.spot = kit:Point()
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 26,
			life = { 0.35, 0.6 },
			speed = { 2, 5 },
			size = { { 0, 0.3 }, { 0.4, 0.6 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xF1E6D4 },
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
			state.dust:Burst(6)
		end
		steps:Each(state.houses, function(one, print)
			local kind = print.slot % 3 + 1
			-- Flat as a pancake at first; then it stands up, longer than it is, and gets itself right.
			local s = print.age - 0.16
			local rise = if s < 0 then 0.1 else 0.1 + 0.9 * Ease.pop(s, 0.75)
			local go = Ease.into(1 - clamp(print.left / 0.35, 0, 1))
			local tall = max(rise * (1 - go), 0.02)
			local wide = (1 + 0.45 * (1 - math.min(tall, 1))) * clamp(print.age / 0.08, 0.1, 1) * (1 - go)
			local angry = s > 0.3 and print.left > 0.5
			local foot = steps:Up(print, print.side * -0.25, 0, 0)
				* CFrame.Angles(0, 0, if angry then 0.05 * sin(t * 20) else 0)
			one:Put(foot, V(1.12 * max(wide, 0.02), 1.12 * tall, 0.3))
			local place = ({ V(0.3, 0.52, 0), V(0, 0.92, 0), V(0.3, 0.5, 0) })[kind]
			-- (right in a drawing is the other way round here)
			local pane = state.windows[print.slot]
			local pop = if angry then 1 + 0.12 * abs(sin(t * 10)) else 1
			pane:Show(
				if angry then 2 else 1,
				foot * CFrame.new(-place.X * 1.12 * wide, place.Y * 1.12 * tall, -0.07),
				V(1.12 * max(wide, 0.02) * pop, 1.12 * tall * pop, 0.3)
			)
		end)
		steps:Rest(state.windows)
	end,
}
