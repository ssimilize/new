--!native
--[[
	Cycle Complete: a round door stands in the air, and behind its glass the washing goes round, and she with it, eyes shut. It slows
	down, it stops. Ping. The door swings open, out comes the steam, out come the socks, and they make a heap; and then she falls out,
	into the heap, warm. The last sock comes late.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Lint = require(Build.Lint)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, max, min, pi = math.sin, math.cos, math.exp, math.max, math.min, math.pi
local at, soft, into, out3, hop, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.hop, Ease.pop

local STOP, PING, OPEN, FALL, LAND, LATE, LEAVE = 1.24, 1.42, 1.56, 2.14, 2.42, 2.9, 3.3
local HIGH, SIZE = 5.4, 2.9 -- the middle of the door, and how far it is to its edge

-- When each sock drops out, and where it comes to lie (right, near), which it is.
local DROPS = {
	{ 1.62, -1.4, 0.9, 1 },
	{ 1.72, 1.5, 1.0, 2 },
	{ 1.8, -2.3, 0.5, 4 },
	{ 1.9, 2.4, 0.4, 3 },
	{ LATE - 0.5, 0.5, 1.4, 1 },
}

return {
	id = "tumbledry",
	slot = "entrance",
	name = "Cycle Complete",
	line = "A dryer opens in the air. Ping. First the socks fall out, then you do, warm.",
	set = "tumbledry",
	tier = 3,
	seconds = 3.7,
	channels = { "main", "second", "accent", "metal", "hair", "tip", "glow" },
	budget = { particles = 30, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit) }
		state.ring = Lint.ring(kit)
		Toon.rest()
		state.wash = Lint.wash(kit)
		Toon.rest()
		state.glass, state.heap = Lint.glass(kit), Lint.heap(kit)
		Toon.rest()
		state.socks, state.steam = {}, {}
		for i, row in DROPS do
			state.socks[i] = Lint.sock(kit, row[4], i % 2 == 0)
		end
		for i = 1, 5 do
			state.steam[i] = Lint.steam(kit)
		end
		state.shade = Toon.shade(kit)
		state.spot = kit:Point()
		state.puffs = kit:Spray(state.spot, {
			sprite = "puff",
			n = 24,
			life = { 0.5, 1.0 },
			speed = { 6, 13 },
			size = { { 0, 0.3 }, { 0.3, 0.6 }, { 1, 0 } },
			colour = { kit.colours.main, 0xFFFFFF, kit.colours.second },
			drag = 2.4,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local gone = into(at(t, LEAVE, LEAVE + 0.34))
		local size = min(pop(t, 0.8), 1.1) * (1 - gone)

		-- ─── The door in the air ───
		if size > 0.03 then
			-- It rattles while it turns; one knock when it stops.
			local much = 1 - at(t, STOP - 0.3, STOP)
			local x, y = 0.07 * sin(t * 61) * much, 0.07 * sin(t * 47) * much
			local tilt = 0.03 * sin(t * 39) * much
				+ 0.1 * exp(-max(t - PING, 0) * 9) * sin((t - PING) * 40) * at(t, PING, PING + 0.01)
			local s = SIZE * size
			local middle = come:At(x, HIGH + y, -1.2) * CFrame.Angles(0, 0, tilt)
			state.ring:Put(middle, V(s, s, 0.3))
			if t < FALL then
				-- Round and round, then slower; then it falls out.
				local angle = -11 * min(t, STOP - 0.4) - 2.2 * out3(at(t, STOP - 0.4, STOP))
				local empty = into(at(t, OPEN + 0.05, FALL))
				state.wash:Put(
					middle * CFrame.new(0, -0.2 * empty * s, -0.12) * CFrame.Angles(0, 0, -angle),
					V(s, s, 0.3) * (1 - empty)
				)
			else
				state.wash:Hide()
			end
			-- Its hinge is on the left: open, one sees it from the side.
			local swing = pop(t - OPEN, 0.55)
			local wide = cos(min(swing, 1.15) * pi * 0.62)
			state.glass:Put(
				middle * CFrame.new(s, 0, -0.3) * CFrame.Angles(0, 0, 0),
				V(if math.abs(wide) < 0.1 then 0.1 else math.abs(wide), 1, 0.3) * s
			)
			if wide < 0 then
				-- (seen from behind it stands on the other side of the hinge)
				state.glass:Put(
					middle * CFrame.new(s, 0, -0.3) * CFrame.Angles(0, 0, pi),
					V(max(-wide, 0.1), 1, 0.3) * s
				)
			end
		else
			state.ring:Hide()
			state.wash:Hide()
			state.glass:Hide()
		end
		for i, cloud in state.steam do
			local s = t - OPEN - 0.05 * i
			if s > 0 and s < 1.1 then
				local e = out3(s / 1.1)
				local side = (i - 3) / 2
				local much = 1.5 * min(s * 7, 1) * (1 - into(s / 1.1))
				cloud:Put(
					come:At(
						side * (1 + 4.4 * e),
						HIGH - 0.6 + 1.2 * e * (1 - side * side) + 1.6 * e,
						0.4 + 0.06 * i
					) * CFrame.Angles(0, 0, i + s),
					V(much, much, 0.3)
				)
			else
				cloud:Hide()
			end
		end

		-- ─── What falls out ───
		local heap = 0
		for i, sock in state.socks do
			local row = DROPS[i]
			local s = t - row[1]
			if i == #DROPS then
				-- The last one has taken its time, and sails.
				local e = at(t, LATE - 0.5, LATE + 0.2)
				if e > 0 and gone < 1 then
					local x = 1.9 + 0.9 * sin(e * 7) * (1 - e)
					sock:Put(
						come:At(x, 1.6 + 5.2 * (1 - e), 1.5)
							* CFrame.Angles(0, 0, 0.5 * sin(e * 9) * (1 - e) + 1.2 * e),
						V(1, 1, 0.3) * (1 - gone)
					)
				else
					sock:Hide()
				end
				continue
			end
			if s > 0 and s < 0.4 then
				local e = s / 0.4
				sock:Put(
					come:At(row[2] * e, HIGH - 0.6 - (HIGH - 1.4) * e * e, row[3])
						* CFrame.Angles(0, 0, 5 * e * (if i % 2 == 0 then 1 else -1)),
					V(1.05, 1.05, 0.3)
				)
			else
				sock:Hide()
			end
			heap += 0.25 * pop(s - 0.36, 0.9)
		end
		if heap > 0.03 and gone < 1 then
			-- She lands in it, and it gives way, with a sigh.
			local w, h = Ease.squash(t - LAND, 0.9)
			local full = min(heap, 1.1)
			state.heap:Put(
				come:At(0, 0.02, if t > LAND then 0.75 else 0.2),
				V((0.5 + 0.5 * full) * w, full * (if t > LAND then 0.72 * h else 1), 0.3) * 1.1 * (1 - gone)
			)
		else
			state.heap:Hide()
		end
		state.shade:Put(come:Flat(0, 0), V(2.6, 1, 1.1) * min(max(heap, 0.4 * at(t, 0, 0.3)), 1) * (1 - gone))

		if t >= LAND + 0.7 then
			come:Home()
		elseif t >= FALL then
			local e = at(t, FALL, LAND)
			local s = t - LAND
			come:She(
				0,
				if t < LAND
					then (HIGH - 2.6) * (1 - e * e)
					else 0.9 * hop(at(s, 0, 0.44)) + 0.3 * hop(at(s, 0.44, 0.7)),
				CFrame.Angles(0, 0, 0.7 * (1 - soft(at(t, FALL, LAND + 0.1))))
			)
		end
		kit:Put(state.spot, come:At(0, 1.0, 0.9))
		if come:Once("on", 0.02) then
			come:Sound("wobble")
		elseif come:Once("round", 0.4) then
			come:Sound("ratchet", 0.6)
		elseif come:Once("ping", PING) then
			come:Sound("ding")
		elseif come:Once("open", OPEN) then
			come:Sound("slide")
			come:Sound("poof")
		elseif come:Once("falls", FALL) then
			come:Here("fall", "surprised", 0.3)
			come:Sound("fall", 0.6)
		elseif come:Once("land", LAND) then
			come:Here("cheer", "laugh", 1)
			come:Sound("bounce")
			come:Sound("cheer", 0.8)
			state.puffs:Burst(24)
		elseif come:Once("late", LATE + 0.2) then
			come:Sound("tap", 0.7)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
