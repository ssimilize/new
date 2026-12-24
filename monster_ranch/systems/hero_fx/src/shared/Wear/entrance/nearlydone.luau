--!native
--[[
	Hold Still, Please: an easel, and we stand behind it. A brush of nobody looks past its edge, paints, takes a step back, sighs, and
	paints. Then the picture is turned round: it is she, with a moustache. She does not think so. She climbs out, and leaves a
	hole of her own shape; the moustache she wipes off, and it creeps away.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Gouache = require(Build.Gouache)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, abs, max, min, pi = math.sin, math.cos, math.abs, math.max, math.min, math.pi
local at, soft, out, into, pop, hop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop, Ease.hop

local STEP, SIGH, MORE, TURN, SEEN, OUT, LAND, WIPE, GONE =
	0.72, 0.86, 1.06, 1.38, 1.7, 2.12, 2.44, 2.72, 3.45
local BEHIND = -1.5

return {
	id = "nearlydone",
	slot = "entrance",
	name = "Hold Still, Please",
	line = "Somebody paints you, sighs, and turns the picture round. You do not have a moustache.",
	set = "nearlydone",
	tier = 3,
	seconds = 3.6,
	channels = { "main", "second", "accent", "metal", "glow", "hair", "skin" },
	budget = { particles = 42, parts = 18, lights = 0 },
	start = function(kit)
		local c = kit.colours
		local state: any = { come = Come.new(kit) }
		state.easel = Gouache.easel(kit)
		Toon.rest()
		state.brush, state.moustache = Gouache.brush(kit, 3), Gouache.moustache(kit)
		state.shade = Toon.shade(kit)
		state.spot = kit:Point()
		state.spot.Size = V(2.4, 3, 0.3)
		state.drops = {}
		for i, colour in { c.second, c.accent, c.main } do
			state.drops[i] = kit:Spray(state.spot, {
				sprite = "drop",
				n = 14,
				life = { 0.6, 1.1 },
				speed = { 7, 15 },
				size = { { 0, 0.6 }, { 0.7, 0.45 }, { 1, 0 } },
				colour = colour,
				from = "ball",
				gravity = 28,
				glow = 0,
			})
		end
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local gone = 1 - into(at(t, GONE - 0.35, GONE))

		-- ─── The easel ───
		local size = 0.95 * min(pop(t, 0.8), 1.12) * gone
		if size > 0.03 then
			local s = at(t, TURN, SEEN)
			-- It turns round its middle: thin, thinner, and it is the other side.
			local wide = max(abs(cos(pi * soft(s))), 0.04)
			local which = if t >= OUT then 3 elseif s > 0.5 then 2 else 1
			local jump = 0.5 * hop(s)
			local lean = 0.035
				* sin(t * 38)
				* (at(t, 0.3, 0.36) - at(t, 0.66, 0.72) + at(t, MORE, MORE + 0.05) - at(t, 1.3, 1.36))
			if t > SEEN then
				lean = 0.12 * math.exp(-(t - SEEN) * 6) * sin((t - SEEN) * 26)
				if t > OUT then
					lean = 0.16 * math.exp(-(t - OUT) * 4) * sin((t - OUT) * 22)
				end
			end
			state.easel:Show(
				which,
				come:At(0, jump, BEHIND) * CFrame.Angles(0, 0, lean),
				V(size * wide, size, 0.4)
			)
			state.shade:Put(come:Flat(0, BEHIND), V(2.8, 1, 1.2) * size)
		else
			state.easel:Hide()
			state.shade:Hide()
		end

		-- ─── The brush ───
		do
			local x, y, near, tilt, mood = 2.7, 5.4, -2.0, -0.5, 1
			if t < STEP then
				-- One sees the end of its stick go to and fro over the edge.
				local s = t * 15
				x, y = 1.9 + 0.7 * sin(s), 5.8 + 0.35 * cos(s * 0.7)
				tilt = -0.5 + 0.35 * sin(s)
			elseif t < MORE then
				-- A step back. Oh dear.
				local s = soft(at(t, STEP, STEP + 0.12))
				x, y = 2.4 + 1.6 * s, 5.4 - 0.5 * s
				mood, tilt = if t > SIGH - 0.04 then 2 else 1, -0.5 + 0.4 * s
				y -= 0.35 * hop(at(t, SIGH, MORE))
			elseif t < TURN then
				local s = t * 24
				x, y, tilt = 1.9 + 0.8 * sin(s), 5.7 + 0.4 * cos(s * 0.6), -0.4 + 0.4 * sin(s)
			else
				local s = soft(at(t, TURN, TURN + 0.2))
				x, y, near, tilt, mood = 3.6 * s + 1.9 * (1 - s), 4.0, 0.2, 0.25 * sin(t * 7), 3
				if t > OUT then
					mood = 2
					x += 1.1 * out(at(t, OUT, OUT + 0.2))
				end
			end
			local own = 0.82 * min(pop(t - 0.1, 0.9), 1.1) * gone
			if own > 0.03 then
				state.brush:Show(mood, come:At(x, y, near) * CFrame.Angles(0, 0, -tilt), V(own, own, 0.3))
			else
				state.brush:Hide()
			end
		end

		-- ─── She ───
		if t >= OUT and t < LAND then
			local s = at(t, OUT, LAND)
			come:She(0, 1.9 * (1 - s) + 1.1 * hop(s))
		elseif t >= LAND and not state.home then
			state.home = true
			come:Home()
		end

		-- ─── The moustache. It holds on until she wipes ───
		if t >= OUT and t < WIPE then
			local up = if t < LAND then 1.9 * (1 - at(t, OUT, LAND)) + 1.1 * hop(at(t, OUT, LAND)) else 0
			state.moustache:Show(1, come:At(0, up + 2.86, 1.5), V(0.62, 0.62, 0.3))
		elseif t >= WIPE then
			local s = at(t, WIPE, WIPE + 0.34)
			local x, y = 2.3 * out(s), 2.86 * (1 - s * s) + 0.5 * hop(s)
			local turn, step = 5 * s, 1
			if s >= 1 then
				-- It creeps: together, long, together.
				local creep = (t - WIPE - 0.34) * 4.2
				step = if creep % 1 < 0.5 then 1 else 2
				x, y, turn = 2.3 + 0.55 * creep, 0.1, 0
			end
			local own = 0.95 * (1 - into(at(t, GONE - 0.05, GONE + 0.12)))
			if own > 0.03 then
				state.moustache:Show(step, come:At(x, y, 1.7) * CFrame.Angles(0, 0, turn), V(own, own, 0.3))
			else
				state.moustache:Hide()
			end
		else
			state.moustache:Hide()
		end

		kit:Put(state.spot, come:At(0, 4.2, BEHIND + 0.5))
		if come:Once("easel", 0) then
			come:Sound("wood")
		elseif come:Once("paint", 0.26) then
			come:Sound("sweep", 0.8)
		elseif come:Once("sigh", SIGH) then
			come:Sound("yawn", 0.6)
		elseif come:Once("more", MORE) then
			come:Sound("sweep")
		elseif come:Once("turn", TURN) then
			come:Sound("whoosh")
		elseif come:Once("seen", SEEN) then
			come:Sound("asks")
		elseif come:Once("out", OUT) then
			come:She(0, 1.9)
			come:Here("star", "angry", 0.4)
			come:Sound("rip")
			come:Sound("splat")
			for _, drops in state.drops do
				drops:Burst(14)
			end
		elseif come:Once("land", LAND) then
			come:Sound("land")
			kit.hero:Pose("stand")
			kit.hero:Face("smug", 0.4)
		elseif come:Once("wipe", WIPE) then
			come:Sound("slide")
			kit.hero:Pose("wave")
			kit.hero:Face("joy", 0.7)
		elseif come:Once("creep", WIPE + 0.4) then
			come:Sound("squeak", 0.6)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
