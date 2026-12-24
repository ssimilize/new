--!native
--[[
	Chip, Chip: a block of marble, and a mouse with a beret that sees something in it. Chip, chip: a duck. The mouse looks at the
	duck, and at the drawing in its head, and at the duck. Once more, and with feeling: the duck goes to pieces, and there she is.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Marble = require(Build.Marble)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, exp, abs, min, floor = math.sin, math.exp, math.abs, math.min, math.floor
local at, into, soft, pop = Ease.at, Ease.into, Ease.soft, Ease.pop

local HALF, DUCK, WAIT, SWING, OUT, GONE = 0.62, 1.12, 1.24, 1.9, 2.26, 3.2
local HITS = { 0.36, HALF, 0.88, DUCK, OUT }

return {
	id = "laurel",
	slot = "entrance",
	name = "Chip, Chip",
	line = "A mouse with a beret finds a duck in a block of marble. Then it finds you in the duck.",
	set = "laurel",
	tier = 3,
	seconds = 3.6,
	channels = { "main" },
	budget = { particles = 50, parts = 16, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit), shades = {}, hits = 0 }
		state.block = Toon.flip(kit, { Marble.block(kit, 1), Marble.block(kit, 2), Marble.block(kit, 3) })
		Toon.rest()
		state.mouse = Toon.flip(kit, {
			Marble.artist(kit, 1, "smile"),
			Marble.artist(kit, 2, "smile"),
			Marble.artist(kit, 1, "happy"),
			Marble.artist(kit, 1, "oh"),
			Marble.artist(kit, 1, "grr"),
			Marble.artist(kit, 2, "grr"),
			Marble.artist(kit, 2, "happy"),
		})
		Toon.rest()
		state.wreath = Marble.wreath(kit)
		for i = 1, 2 do
			state.shades[i] = Toon.shade(kit)
		end
		state.spot = kit:Point()
		state.chips = kit:Spray(state.spot, {
			sprite = "shard",
			n = 20,
			life = { 0.45, 0.9 },
			speed = { 6, 14 },
			size = { { 0, 0.5 }, { 0.7, 0.42 }, { 1, 0 } },
			colour = { 0xF3F0EE, 0xD2CEDC, 0xA29DB8 },
			gravity = 26,
			drag = 0.6,
			spin = { -300, 300 },
		})
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 14,
			life = { 0.35, 0.8 },
			speed = { 3, 8 },
			size = { { 0, 0.4 }, { 0.4, 1.5 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xE8E4F0 },
			drag = 3,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local gone = 1 - into(at(t, GONE, GONE + 0.26))

		-- ─── The stone ───
		if t < OUT then
			local size = min(pop(t - 0.01, 0.3), 1.1)
			local shake = 0
			for _, when in HITS do
				local e = t - when
				if e > 0 and e < 0.3 then
					shake = 0.05 * exp(-e * 12) * sin(e * 70)
				end
			end
			local w, h = 1, 1
			if t > DUCK then
				w, h = Ease.squash(t - DUCK, 0.12)
			end
			local which = if t < HALF then 1 elseif t < DUCK then 2 else 3
			state.block:Show(
				which,
				come:At(0, 0.03, 0.2) * CFrame.Angles(0, 0, shake),
				V(size * w, size * h, 0.3)
			)
		else
			state.block:Hide()
		end
		state.shades[1]:Put(come:Flat(0, 0), V(2.0, 1, 1.1) * min(at(t, 0, 0.2), 1))

		-- ─── And who sees something in it ───
		local size = 1.12 * min(pop(t - 0.06, 0.3), 1.1) * gone
		if t > 0.06 and size > 0.04 then
			local which, x, roll, up = 1, 3.2, 0, 0
			local hit = false
			for _, when in HITS do
				if t > when - 0.04 and t < when + 0.1 then
					hit = true
				end
			end
			if t < DUCK + 0.1 then
				which = if hit then 2 else 1
			elseif t < WAIT + 0.24 then
				-- A masterpiece.
				which, up = 3, 0.3 * abs(sin((t - DUCK) * 12))
			elseif t < SWING then
				-- Is that not a duck?
				which = 4
				x = 3.2 + 0.7 * soft(at(t, WAIT + 0.24, WAIT + 0.44))
				roll = 0.1 * soft(at(t, WAIT + 0.24, WAIT + 0.44))
			elseif t < OUT + 0.24 then
				which = if t < OUT - 0.04 then 5 else 6
				local e = at(t, SWING, OUT)
				x = 3.9 + 1.4 * sin(min(e * 1.6, 1) * 3.14) * 0.6 - 0.9 * into(e)
				up = 1.5 * sin(at(t, SWING + 0.14, OUT) * 3.14)
			else
				which = if floor(t * 7) % 2 == 0 then 3 else 7
				x = 3.0 + 0.9 * soft(at(t, OUT + 0.24, OUT + 0.44))
				up = 0.4 * abs(sin((t - OUT) * 10))
			end
			state.mouse:Show(
				which,
				come:At(x, 0.03 + up, 0.7) * CFrame.Angles(0, 0, roll),
				V(size, size, 0.3)
			)
			state.shades[2]:Put(come:Flat(x, 0.7), V(0.9, 1, 0.46) * size)
		else
			state.mouse:Hide()
			state.shades[2]:Hide()
		end

		-- A wreath, for the one who has kept still so long.
		local ring = if t > OUT + 0.1 then min(pop(t - OUT - 0.1, 0.8), 1.12) * gone else 0
		if ring > 0.04 then
			state.wreath:Put(
				come:At(0, 3.5, -1.4) * CFrame.Angles(0, 0, 0.06 * sin(t * 5)),
				V(3.7, 3.7, 0.3) * ring
			)
		else
			state.wreath:Hide()
		end

		kit:Put(
			state.spot,
			come:At(if t < OUT - 0.1 then 1.4 else 0, if t < OUT - 0.1 then 2.4 else 2.8, 0.8)
		)
		for i, when in HITS do
			if come:Once("hit" .. i, when) then
				come:Sound(if i == #HITS then "shatter" else "tick")
				if i == #HITS then
					come:Here("royal", "smile", 1)
					come:Sound("fanfare", 0.7)
					state.chips:Burst(18)
					state.dust:Burst(12)
				else
					come:Sound("crack", 0.5)
					state.chips:Burst(5)
					state.dust:Burst(2)
				end
			end
		end
		if come:Once("proud", DUCK + 0.1) then
			come:Sound("proud")
		elseif come:Once("hm", WAIT + 0.24) then
			come:Sound("honk", 0.7)
		elseif come:Once("swing", SWING) then
			come:Sound("whoosh", 0.7)
		elseif come:Once("gone", GONE) then
			come:Sound("poof", 0.6)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
