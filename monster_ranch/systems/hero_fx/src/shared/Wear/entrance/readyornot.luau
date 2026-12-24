--!native
--[[
	Found You: a blanket falls down and has a lump in it. Two pigs look out at the bottom, so nobody can possibly know who it is. It
	giggles. The smallest rabbit comes looking for her, with both paws before its eyes, and hops right into it. Hush. It peeps with
	one eye; the lump cannot hold it any longer. The blanket is pulled away, and there she is. Now the rabbit is under it, giggles,
	and believes that nobody knows.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Quilt = require(Build.Quilt)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, abs, min, max = math.sin, math.cos, math.exp, math.abs, math.min, math.max
local at, into, soft, out3, hop, pop = Ease.at, Ease.into, Ease.soft, Ease.out, Ease.hop, Ease.pop

local LAND, LUMP, SEEK, BUMP, PEEP = 0.24, 0.32, 0.5, 1.18, 1.42
local AGAIN, GRAB, FOUND, FALL, GONE = 1.68, 2.02, 2.3, 2.78, 3.42
local EDGE = 3.2 -- where the rabbit runs into it
local LAST = 4.3 -- and where it lies at the end

return {
	id = "readyornot",
	slot = "entrance",
	name = "Found You",
	line = "There is a lump under the blanket. It giggles. Its two pigs look out at the bottom.",
	set = "readyornot",
	tier = 3,
	seconds = 3.8,
	channels = { "main", "second", "accent", "metal", "hair", "tip", "glow" },
	budget = { particles = 40, parts = 14, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit) }
		state.lump = Toon.flip(kit, { Quilt.lump(kit, "still"), Quilt.lump(kit, "tug") })
		Toon.rest()
		state.cloth = Toon.flip(kit, { Quilt.cloth(kit, 1), Quilt.cloth(kit, 2) })
		Toon.rest()
		state.rabbit = Quilt.hides(kit)
		state.small = Quilt.runner(kit, 1)
		state.shiver = Quilt.shiver(kit)
		state.shade, state.other = Toon.shade(kit), Toon.shade(kit)
		state.spot = kit:Point()
		state.puffs = kit:Spray(state.spot, {
			sprite = "puff",
			n = 22,
			life = { 0.4, 0.9 },
			speed = { 5, 12 },
			size = { { 0, 0.3 }, { 0.3, 0.9 }, { 1, 0 } },
			colour = { kit.colours.second, 0xFFFFFF },
			drag = 2.8,
		})
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 14,
			life = { 0.6, 1.1 },
			speed = { 7, 14 },
			size = { { 0, 0 }, { 0.2, 0.6 }, { 0.8, 0.5 }, { 1, 0 } },
			colour = { kit.colours.accent, kit.colours.hair, kit.colours.main },
			drag = 1.8,
			spin = { -90, 90 },
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t

		-- ─── The blanket ───
		if t < LAND then
			-- Down it comes.
			local e = at(t, 0.02, LAND)
			state.lump:Hide()
			state.cloth:Show(
				1,
				come:At(0, 9 - 8.4 * e * e, 0.3) * CFrame.Angles(0, 0, 0.12),
				V(1.1, 0.8 - 0.4 * e, 0.3)
			)
		elseif t < FOUND then
			state.cloth:Hide()
			local w, h, lean, x = 1, 1, 0, 0
			if t < LUMP then
				w, h = 1.2, 0.22
			else
				h = 0.22 + 0.78 * min(pop(t - LUMP, 0.62), 1.14)
				w = 1.2 - 0.2 * min(pop(t - LUMP, 0.62), 1.14)
			end
			-- It giggles; and then it does not, and is as flat as it can be.
			local giggle = Ease.bump(t, SEEK + 0.1, BUMP, 0.08) + Ease.bump(t, AGAIN, GRAB, 0.06) * 1.3
			h *= 1 + 0.05 * abs(sin(t * 24)) * giggle
			w *= 1 - 0.025 * abs(sin(t * 24)) * giggle
			lean = 0.045 * sin(t * 24) * giggle
			if t > BUMP then
				local e = t - BUMP
				local q = exp(-e * 9) * cos(e * 24)
				w, h = w * (1 - 0.13 * q), h * (1 + 0.09 * q)
				x = -0.5 * exp(-e * 7) * sin(e * 20)
				h *= 1 - 0.07 * Ease.bump(t, BUMP + 0.12, AGAIN, 0.1)
			end
			local tug = t > GRAB
			if tug then
				local e = at(t, GRAB, FOUND)
				w *= 1 + 0.12 * into(e) + 0.02 * sin(t * 70)
				lean -= 0.07 * soft(e)
			end
			state.lump:Show(
				if tug then 2 else 1,
				come:At(x, 0.04, 0.5) * CFrame.Angles(0, 0, lean),
				V(w, h, 0.3)
			)
		elseif t < FALL then
			-- Off with it, over there, and somebody hangs on to it.
			state.lump:Hide()
			local e = at(t, FOUND, FALL)
			local x, up = 1.2 + (LAST - 1.2) * out3(e), 2.4 + 5.4 * hop(min(e * 0.94 + 0.03, 1)) - 1.9 * e
			state.cloth:Show(
				if (t * 11) % 2 < 1 then 1 else 2,
				come:At(x, up, 0.7) * CFrame.Angles(0, 0, -0.9 * sin(e * 3.1) - 0.2),
				V(1, 1, 0.3) * (1 - 0.42 * into(e))
			)
		else
			state.lump:Hide()
			state.cloth:Hide()
		end
		local under = if t < FOUND then min(at(t, 0, LAND + 0.1), 1) * 3 else 1.5
		state.shade:Put(come:Flat(0, 0), V(under, 1, under * 0.4) * (1 - at(t, GONE, GONE + 0.3)))

		-- ─── Who looks for her ───
		local x, up, roll, w, h, mood = 0, 0, 0, 1, 1, "hide"
		if t < BUMP then
			-- Three hops, and it does not look where it goes.
			local s = at(t, SEEK, BUMP) * 3
			local q = s % 1
			x = 7.6 - (7.6 - EDGE) * at(t, SEEK, BUMP)
			up = if s < 3 then 1.05 * hop(q) else 0
			h = 1 + 0.14 * sin(q * 6.28)
			w, roll = 2 - h, 0.12
		elseif t < GRAB then
			-- Boing, back, and it sits there.
			local e = t - BUMP
			x = EDGE + 0.95 * out3(at(e, 0, 0.3))
			up = 0.55 * hop(at(e, 0, 0.24))
			roll = -0.5 * exp(-e * 6) * cos(e * 15)
			w, h = Ease.squash(e - 0.24, 0.24)
			if t > PEEP then
				mood = if t > AGAIN + 0.1 then "oh" else "peek"
				roll = 0.16
				if t > AGAIN + 0.1 then
					h *= 1 + 0.12 * exp(-(t - AGAIN - 0.1) * 10)
				end
			end
		elseif t < FOUND then
			-- It pulls with everything it has.
			local e = at(t, GRAB, FOUND)
			x, roll, mood = 4.2 + 0.4 * e + 0.05 * sin(t * 70), -0.34, "joy"
			up = 0.06 * abs(sin(t * 50))
		elseif t < FALL then
			local e = at(t, FOUND, FALL)
			x, up, roll, mood = 4.6 + (LAST - 4.6) * e, 1.7 * hop(e), -0.34 - 5.9 * e, "oh"
		end
		if t > SEEK and t < FALL then
			local size = 1.4 * min(at(t, SEEK, SEEK + 0.1), 1)
			-- (it turns about its own middle)
			state.rabbit:Show(
				mood,
				come:At(x, 0.04 + up + 0.8 * size, if t > FOUND then 0.4 else 0.9)
					* CFrame.Angles(0, 0, roll)
					* CFrame.new(0, -0.8 * size, 0),
				V(size * w, size * h, 0.3)
			)
		else
			state.rabbit:Hide()
		end
		-- One sees it giggle: in jerks, eight in a second.
		local jerk = if (t * 8) % 1 < 0.6 then 1 + 0.12 * ((t * 8) % 1) else 0
		if jerk > 0 and ((t > SEEK + 0.1 and t < BUMP) or (t > AGAIN and t < GRAB)) then
			state.shiver:Put(come:At(0, 3.5, 0.6), V(2.35 * jerk, 2 * jerk, 0.3))
		elseif jerk > 0 and t > FALL + 0.22 and t < GONE then
			state.shiver:Put(come:At(LAST, 1.7, 0.8), V(1.9 * jerk, 1.6 * jerk, 0.3))
		else
			state.shiver:Hide()
		end
		-- Now somebody else is under it.
		if t >= FALL and t < GONE + 0.3 then
			local e = t - FALL
			local a, b = Ease.squash(e, 0.5)
			local giggle = Ease.bump(t, FALL + 0.22, GONE, 0.08)
			local size = 1.5 * (1 - into(at(t, GONE, GONE + 0.28)))
			b *= 1 + 0.12 * abs(sin(t * 25)) * giggle
			state.small:Put(
				come:At(LAST, 0.03 + 0.12 * abs(sin(t * 25)) * giggle, 0.7)
					* CFrame.Angles(0, 0, 0.07 * sin(t * 25) * giggle),
				V(size * a, max(size * b, 0.01), 0.3)
			)
		else
			state.small:Hide()
		end
		local mine = if t < SEEK or t > GONE
			then 0
			elseif t < FALL then 0.8 * (1 - min(up * 0.3, 0.7))
			else 1.7
		state.other:Put(come:Flat(if t < FALL then x else LAST, 0.5), V(mine, 1, mine * 0.45))

		kit:Put(state.spot, come:At(if t < FOUND then 0 else 0.6, if t < FOUND then 0.5 else 2.6, 0.9))
		if come:Once("falls", 0.02) then
			come:Sound("flap")
		elseif come:Once("land", LAND) then
			come:Sound("thud", 0.6)
		elseif come:Once("giggle", SEEK + 0.1) then
			come:Sound("giggle", 0.9)
		elseif come:Once("bump", BUMP) then
			come:Sound("bounce")
		elseif come:Once("peep", PEEP) then
			come:Sound("squeak", 0.7)
		elseif come:Once("again", AGAIN) then
			come:Sound("giggle")
		elseif come:Once("grab", GRAB) then
			come:Sound("creak", 0.8)
		elseif come:Once("found", FOUND) then
			come:Here("cheer", "laugh", 1.1)
			come:Sound("whoosh")
			come:Sound("cheer", 0.8)
			state.puffs:Burst(22)
			state.stars:Burst(14)
		elseif come:Once("under", FALL) then
			come:Sound("poof", 0.7)
		elseif come:Once("small", FALL + 0.22) then
			come:Sound("giggle", 0.8)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
