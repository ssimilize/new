--!native
--[[
	Good for the Pose: a mouse with a helmet has just swept here, and the traffic cone is proud of it. A shadow grows. She comes
	down on one knee and one fist, the way it has to be, and the floor is no longer a floor. She holds that pose for as long as
	the knee allows it. The mouse has plasters.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Comics = require(Build.Comics)
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, exp, abs, min, pi, floor = math.sin, math.exp, math.abs, math.min, math.pi, math.floor
local at, into, out3, pop = Ease.at, Ease.into, Ease.out, Ease.pop

local LOOK, LAND, STAND, MEND, GONE = 0.5, 0.92, 1.86, 2.3, 3.2

return {
	id = "comet",
	slot = "entrance",
	name = "Good for the Pose",
	line = "One knee, one fist, one crater. Bad for the knee, worse for the pavement. A mouse has plasters.",
	set = "comet",
	tier = 3,
	seconds = 3.6,
	channels = { "main" },
	budget = { particles = 40, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit), shades = {} }
		state.hole = Toon.flip(kit, { Comics.crater(kit, false), Comics.crater(kit, true) })
		state.pow = Comics.pow(kit)
		Toon.rest()
		state.cone = Comics.cone(kit)
		state.mouse = Toon.flip(kit, {
			Comics.sweeper(kit, 1, "smile"),
			Comics.sweeper(kit, 2, "smile"),
			Comics.sweeper(kit, 1, "oh"),
			Comics.sweeper(kit, 1, "sulk"),
			Comics.sweeper(kit, 1, "happy"),
			Comics.sweeper(kit, 2, "happy"),
		})
		Toon.rest()
		state.drop = Comics.say(kit, "drop")
		for i = 1, 3 do
			state.shades[i] = Toon.shade(kit)
		end
		state.spot = kit:Point()
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 16,
			life = { 0.4, 0.9 },
			speed = { 7, 13 },
			size = { { 0, 0.4 }, { 0.4, 1.7 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xE8DCC8 },
			from = "ring",
			drag = 3,
		})
		state.bits = kit:Spray(state.spot, {
			sprite = "shard",
			n = 14,
			life = { 0.5, 0.9 },
			speed = { 8, 15 },
			size = { { 0, 0.5 }, { 0.7, 0.42 }, { 1, 0 } },
			colour = { 0xB8A690, 0x7A6A66, 0xFFD22E },
			from = "up",
			gravity = 30,
			spin = { -300, 300 },
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local gone = 1 - into(at(t, GONE, GONE + 0.26))
		local since = t - LAND

		-- ─── She ───
		if t >= LAND - 0.24 and t < LAND then
			local e = at(t, LAND - 0.24, LAND)
			come:She(0, 13 * (1 - e))
		elseif since >= 0 and since < 0.4 then
			come:She(0, 0.12 * exp(-since * 9) * sin(since * 60))
		end
		local much = at(t, 0.2, LAND)
		state.shades[1]:Put(
			come:Flat(0, 0),
			if t < LAND then V(0.4 + 1.8 * much, 1, 0.3 + 1.1 * much) else V(1.5, 1, 1)
		)

		-- ─── The hole ───
		if since > 0 then
			local size = 2.5 * min(pop(since, 0.3), 1.12) * gone
			if size > 0.05 then
				state.hole:Show(
					if t > MEND then 2 else 1,
					come:Flat(0, 0.1) + V(0, 0.02, 0),
					V(size * 1.15, 0.2, size * 0.9)
				)
			else
				state.hole:Hide()
			end
		else
			state.hole:Hide()
		end
		local star = if since > 0 then min(pop(since, 0.2), 1.1) * (1 - into(at(since, 0.24, 0.46))) else 0
		if star > 0.04 then
			state.pow:Put(
				come:At(0, 2.4, -1.4) * CFrame.Angles(0, 0, floor(t * 12) * 0.12),
				V(4.4, 3.6, 0.3) * star
			)
		else
			state.pow:Hide()
		end

		-- ─── Who swept here ───
		local jolt = if since > 0 then 1.5 * abs(sin(min(since * 5.4, pi))) * exp(-since * 1.2) else 0
		local size = 1.05 * min(pop(t - 0.02, 0.3), 1.1) * gone
		if t > 0.02 and size > 0.04 then
			local which, x, roll = 1 + floor(t * 8) % 2, 4.2, 0
			if t > LOOK and t < LAND then
				which = 3
			elseif since > 0 and since < 0.6 then
				which, roll = 3, 0.2 * sin(since * 14)
			elseif t < MEND - 0.1 then
				which = 4
			elseif t < MEND + 0.24 then
				which = 5
				x = 4.2 - 1.3 * sin(at(t, MEND - 0.1, MEND + 0.24) * pi)
			else
				which = 5 + floor(t * 9) % 2
			end
			state.mouse:Show(
				which,
				come:At(x, 0.03 + (if since > 0 and since < 0.6 then jolt * 0.8 else 0), 0.7)
					* CFrame.Angles(0, 0, roll),
				V(size, size, 0.3)
			)
			state.shades[2]:Put(come:Flat(x, 0.7), V(1.0, 1, 0.5) * size)
			-- The cone flies further, and stands again as if nothing had been.
			local e = at(since, 0, 0.95)
			local up = if since > 0 then 6.4 * 4 * e * (1 - e) else 0
			local w, h = 1, 1
			if e >= 1 then
				w, h = Ease.squash(since - 0.95, 0.3)
			end
			state.cone:Put(
				come:At(-3.9, 0.03 + up * 0.7, 0.4)
					* CFrame.new(0, 0.8, 0)
					* CFrame.Angles(0, 0, if e > 0 and e < 1 then -2 * pi * out3(e) else 0)
					* CFrame.new(0, -0.8, 0),
				V(1.15 * w, 1.15 * h, 0.3) * (size / 1.05)
			)
			state.shades[3]:Put(come:Flat(-3.9, 0.4), V(1.0, 1, 0.5) * size * (1 - 0.1 * up))
		else
			state.mouse:Hide()
			state.cone:Hide()
			state.shades[2]:Hide()
			state.shades[3]:Hide()
		end
		-- That did hurt.
		if t > STAND and t < MEND + 0.3 then
			local s = 0.8 * min(pop(t - STAND, 0.25), 1.12) * (1 - into(at(t, MEND + 0.14, MEND + 0.3)))
			state.drop:Put(come:At(2.0, 4.9, 0.5), V(s, s, 0.3))
		else
			state.drop:Hide()
		end

		kit:Put(state.spot, come:At(0, 0.3, 0.6))
		if come:Once("sweep", 0.04) then
			come:Sound("sweep")
		elseif come:Once("look", LOOK) then
			come:Sound("fall")
		elseif come:Once("in", LAND - 0.24) then
			come:Here("heroland", "power", 1)
		elseif come:Once("land", LAND) then
			come:Sound("thunder")
			come:Sound("land")
			state.dust:Burst(14)
			state.bits:Burst(12)
		elseif come:Once("still", LAND + 0.42) then
			come:Home()
		elseif come:Once("cone", LAND + 0.95) or come:Once("gone", GONE) then
			come:Sound("poof", 0.6)
		elseif come:Once("stand", STAND) then
			come:Here("knock", "squint", 0.5)
			come:Sound("creak")
		elseif come:Once("mend", MEND) then
			come:Here("royal", "smile", 1)
			come:Sound("sticker")
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
