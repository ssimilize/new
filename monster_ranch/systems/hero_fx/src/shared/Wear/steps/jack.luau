--!native
--[[
	Surprise Every Time: every step is a box, and in every box somebody has waited all day for this. Out he goes, on a spring that
	is far too long; and there he hangs and swings and is so pleased, until the lid takes him back.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, clamp, max = math.sin, math.cos, math.exp, math.clamp, math.max
local CARD = { line = 0, tones = false }
local KINDS = { "cat", "bear", "chick" }

local function box(kit: any, kind: number): any
	return Toon.thing(kit, "jack.box" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local own = ({ k.main, k.accent, k.glow })[kind]
		local other = ({ k.glow, k.main, k.accent })[kind]
		local side = { -0.52, 0, 0.52, 0, 0.56, 0.84, -0.56, 0.84 }
		card:Rim(side, 0.09, k.ink)
		card:Fill(side, own)
		card:Fill({ -0.52, 0, 0.52, 0, 0.525, 0.14, -0.525, 0.14 }, other)
		card:Fill({ -0.555, 0.7, 0.555, 0.7, 0.56, 0.84, -0.56, 0.84 }, other)
		card:Fill(Toon.Brush.star(0, 0.42, 0.25, 0.45, 5), k.white)
		-- The handle nobody has turned.
		card:Line({ { 0.56, 0.42 }, { 0.78, 0.42 }, { 0.78, 0.6 } }, 0.13, k.ink, 1)
		card:Line({ { 0.56, 0.42 }, { 0.78, 0.42 }, { 0.78, 0.6 } }, 0.05, 0xDCE4F4, 1)
		card:Fill(Toon.oval(0.78, 0.64, 0.11, 0.11), k.ink)
		card:Fill(Toon.oval(0.78, 0.64, 0.07, 0.07), 0xFF6A7A)
		return card.shape
	end, CARD)
end

-- Hangs on its hinge at the origin and goes to the right.
local function lid(kit: any, kind: number): any
	return Toon.thing(kit, "jack.lid" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local top = Pals.box(0, -0.02, 1.2, 0.18, 0.06)
		card:Rim(top, 0.08, k.ink)
		card:Fill(top, ({ k.glow, k.main, k.accent })[kind])
		return card.shape
	end, CARD)
end

local function spring(kit: any): any
	return Toon.thing(kit, "jack.spring", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local points = {}
		for i = 0, 8 do
			points[i + 1] = { (if i % 2 == 0 then -0.2 else 0.2), i / 8 }
		end
		card:Line(points, 0.16, k.ink, 1)
		card:Line(points, 0.07, 0xE6ECF6, 1)
		return card.shape
	end, CARD)
end

-- Whoever it is, his neck at the origin.
local function jack(kit: any, kind: string): any
	return Toon.thing(kit, "jack.head" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		for i = -2, 2 do
			card:Fill(Toon.oval(i * 0.21, 0.02, 0.17, 0.17), k.ink)
		end
		for i = -2, 2 do
			card:Fill(Toon.oval(i * 0.21, 0.02, 0.11, 0.11), if i % 2 == 0 then k.white else k.accent)
		end
		Pals.head(card, w, { kind = kind, y = 0.56, size = 0.56, mood = "open", ink = k.ink })
		local hat = { -0.28, 1.0, 0.28, 1.0, 0.1, 1.62 }
		card:Rim(hat, 0.07, k.ink)
		card:Fill(hat, k.main)
		card:Fill(Toon.oval(0.1, 1.64, 0.15, 0.15), k.ink)
		card:Fill(Toon.oval(0.1, 1.64, 0.1, 0.1), k.glow)
		return card.shape
	end, CARD)
end

return {
	id = "jack",
	slot = "steps",
	name = "Surprise Every Time",
	line = "In every box somebody has waited all day for your foot. He is so pleased.",
	set = "windup",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 26, parts = 30, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		state.steps = Steps.new(kit, { most = 6, life = 2.3, few = 4 })
		state.boxes = state.steps:Make(function(i)
			return box(kit, i % 3 + 1)
		end)
		state.lids = state.steps:Make(function(i)
			return lid(kit, i % 3 + 1)
		end)
		state.springs = state.steps:Make(function()
			return spring(kit)
		end)
		state.heads = state.steps:Make(function(i)
			return jack(kit, KINDS[i % 3 + 1])
		end)
		state.spot = kit:Point()
		state.paper = kit:Spray(state.spot, {
			sprite = "paper",
			n = 20,
			life = { 0.5, 1.0 },
			speed = { 3, 7 },
			size = { { 0, 0.2 }, { 0.7, 0.2 }, { 1, 0 } },
			colour = { 0xFF7BA8, 0xFFE27A, 0x7AD8E8, 0xFFFFFF },
			from = "up",
			gravity = 12,
			drag = 1.5,
			spin = { -200, 200 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		steps:Each(state.boxes, function(one, print)
			local n = print.slot
			local size = 1.0 * Steps.life(print, 0.1, 0.2)
			local s = print.age - 0.24
			local foot = steps:Up(print, print.side * -0.5, 0, 0)
			local w, h = Ease.squash(print.age - 0.06, 0.2)
			one:Put(foot * CFrame.new(0, 0, -0.16), V(size * w, size * h, 0.3))
			-- Far too long; then as long as it is; then back in.
			local back = Ease.into(clamp((print.left - 0.2) / 0.28, 0, 1))
			local long = if s < 0
				then 0
				else (1.05 + 0.75 * exp(-s * 4) * cos(s * 17)) * clamp(s / 0.07, 0, 1) * back
			local swing = if s > 0 then 0.34 * exp(-s * 1.6) * sin(s * 9) * print.side else 0
			local neck = foot * CFrame.new(0, 0.7 * size, 0) * CFrame.Angles(0, 0, swing)
			if long > 0.05 and size > 0.1 then
				state.springs[n]:Put(neck * CFrame.new(0, 0, 0.02), V(size, max(long, 0.05) * size, 0.3))
				state.heads[n]:Put(
					neck * CFrame.new(0, long * size, -0.04) * CFrame.Angles(0, 0, swing * 0.8),
					V(0.92, 0.92 * (1 + 0.12 * exp(-max(s, 0) * 5) * cos(s * 17)), 0.3) * size
				)
			else
				state.springs[n]:Hide()
				state.heads[n]:Hide()
			end
			-- To the left there is a hinge.
			local open = clamp(s / 0.06, 0, 1) * clamp((print.left - 0.2) / 0.1, 0, 1)
			state.lids[n]:Put(
				foot * CFrame.new(0.6 * size, 0.84 * size * h, -0.18) * CFrame.Angles(0, 0, -1.9 * open),
				V(size, size, 0.3)
			)
			if s > 0 and s - dt <= 0 then
				kit:Put(state.spot, CFrame.new((foot * CFrame.new(0, 1.0, 0)).Position))
				state.paper:Burst(5)
			end
		end)
		steps:Rest(state.springs)
		steps:Rest(state.heads)
		steps:Rest(state.lids)
	end,
}
