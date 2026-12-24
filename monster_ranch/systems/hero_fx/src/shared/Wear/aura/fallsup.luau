--!native
--[[
	Falls Up: whatever lies on the ground round her leaves it and rises, slowly: stones, corners of biscuit, and a pebble that had
	other plans for today. A very small moon lives on it. It is new, and hungry: it goes from crumb to crumb and snaps, and with
	every crumb there is more of it, until it is full. Then it has to burp, and is new again.
]]
local Build = script.Parent.Parent.Parent.Build
local Biscuit = require(Build.Biscuit)
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp, min, max, clamp, sqrt = math.sin, math.exp, math.min, math.max, math.clamp, math.sqrt
local at, soft, into, pop, hop = Ease.at, Ease.soft, Ease.into, Ease.pop, Ease.hop

-- Places as they are in the picture: right, near. Where it eats, up.
local MEALS = {
	{ x = 2.5, z = 1.0, up = 2.3 },
	{ x = -2.6, z = 0.7, up = 1.9 },
	{ x = 2.9, z = -0.3, up = 2.8 },
	{ x = -2.8, z = 0.2, up = 2.6 },
}
local FIRST, EVERY = 1.7, 1.75
local BURP, NEW, ROUND = 8.7, 9.0, 10.2
local RISE = 1.6 -- so long before its end a crumb leaves the ground
local FREE = {
	{ x = 1.6, z = 1.9, crumb = 2, size = 0.42, long = 4.6, late = 0 },
	{ x = -3.2, z = -0.8, crumb = 1, size = 0.5, long = 5.4, late = 0.4 },
	{ x = -1.5, z = 2.1, crumb = 3, size = 0.36, long = 4.1, late = 0.7 },
	{ x = 3.3, z = 0.9, crumb = 2, size = 0.5, long = 5.9, late = 0.55 },
}
local HIGH = 5.2

return {
	id = "fallsup",
	slot = "aura",
	name = "Falls Up",
	line = "Crumbs leave the ground around you and rise. A very small moon lives on them.",
	set = "fallsup",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 22, parts = 30, lights = 0 },
	start = function(kit)
		local state: any = { busy = 0, free = {}, meals = {} }
		state.pal = Biscuit.pal(kit)
		Toon.rest()
		for i = 1, if kit.own then #FREE else 2 do
			state.free[i] = Biscuit.crumb(kit, FREE[i].crumb)
		end
		for i = 1, 2 do
			state.meals[i] = Biscuit.crumb(kit, if i == 1 then 1 else 3)
		end
		if kit.own then
			state.pebble = Biscuit.pebble(kit)
		end
		state.shade = Toon.shade(kit)
		state.pack = Pack.new(kit, {
			{ at = V(0, 0, 0), run = V(0, 0, 1.2), air = V(0, 0, 3) },
			{ at = V(2.4, 1.6, 0), run = V(2.0, 1.7, 1.4), air = V(2.2, 0.4, 2.4), late = 0.12 },
		}, "float")
		state.spot = kit:Point()
		state.spot.Size = V(0.4, 0.4, 0.4)
		state.crumbs = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 6,
			life = { 0.6, 1.1 },
			speed = { 1.5, 3.5 },
			size = { { 0, 0.26 }, { 0.7, 0.2 }, { 1, 0 } },
			colour = { kit.colours.accent, kit.colours.glow },
			from = "ball",
			drag = 2,
			gravity = -5,
			glow = 0,
		})
		state.ground = kit:Point()
		state.ground.Size = V(6, 0.1, 6)
		state.dust = kit:Spray(state.ground, {
			sprite = "glow",
			rate = 5,
			life = { 1.4, 2.2 },
			speed = { 1.2, 2.2 },
			size = { { 0, 0 }, { 0.3, 0.2 }, { 0.8, 0.16 }, { 1, 0 } },
			colour = { kit.colours.main, kit.colours.glow, kit.colours.metal },
			from = "up",
			spread = 6,
			glow = 0,
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t = kit.time
		local size0 = pack.shown * (0.5 + 0.5 * pack.much)
		local air = pack.air
		state.busy += ((if air or pack.speed > 4 then 1 else 0) - state.busy) * (1 - exp(-dt * 5))
		local busy = soft(state.busy)
		local out = pack.eye
		local right = V(0, 1, 0):Cross(out)
		local feet = pack.ones[1].place
		local ground = V(feet.X, if air then feet.Y - 2.2 else (pack.floor or pack.here.Y) + 0.03, feet.Z)
		-- On the way they rise in a line behind her, not round her.
		local close = 1 - 0.45 * busy
		local function spot(x: number, up: number, z: number): Vector3
			return ground + right * (x * close) + out * (z * (1 - 0.6 * busy)) + V(0, up, 0)
		end

		for i, thing in state.free do
			local row = FREE[i]
			local s = (t / row.long + row.late) % 1
			-- It hesitates, then there is no holding it.
			local up = HIGH * (0.25 * s + 0.75 * s * s)
			local size = row.size * size0 * min(pop(s * row.long, 0.6), 1.1) * (1 - into(at(s, 0.86, 1)))
			if size > 0.03 then
				local shiver = 0.12 * sin(t * 31) * (1 - at(s, 0.03, 0.12))
				thing:Put(
					Toon.upright(kit, spot(row.x, 0.25 + up, row.z))
						* CFrame.Angles(0, 0, shiver + s * 5 * (if i % 2 == 0 then 1 else -1)),
					V(size, size, 0.4)
				)
			else
				thing:Hide()
			end
		end

		-- ─── The small moon ───
		local r = t % ROUND
		local fed, open, chew = 0, false, 0
		local from, to, share = V(2.2, 1.7, 0.6), V(2.2, 1.7, 0.6), 1
		for i, meal in MEALS do
			local when = FIRST + (i - 1) * EVERY
			local since = r - when
			if since >= 0 then
				fed = i
				chew = since
				from = V(meal.x, meal.up, meal.z)
				to = from
			elseif since > -EVERY then
				-- On the way; it goes round before her, low, and never in front of her face.
				to = V(meal.x, meal.up, meal.z)
				share = soft(at(r, when - EVERY + 0.5, when - 0.04))
				open = since > -0.42
			end
		end
		if fed == #MEALS then
			to = V(2.2, 1.7, 0.6)
			share = soft(at(r, NEW, NEW + 1.0))
		end
		local where = from:Lerp(to, share)
		local dip = hop(share) * (if from.X * to.X < 0 then 1 else 0)
		where += V(0, -1.0 * dip, 1.6 * dip)
		local n = if r > NEW + 0.42
			then 1
			elseif r > NEW + 0.28 then 2
			elseif r > NEW + 0.14 then 3
			elseif r > BURP then 6
			else fed + 1
		-- With every crumb it is a little larger, and the last one was one too many.
		local big = 0.44 + 0.05 * min(fed, 4) * (1 - at(r, BURP, NEW + 0.3))
		local wide, tall = 1, 1
		if chew > 0 and chew < 0.9 and fed < 5 then
			local k = 0.16 * exp(-chew * 3) * sin(chew * 26)
			wide, tall = 1 + k, 1 - k
		elseif open then
			wide, tall = 0.95, 1.06
		end
		if r > BURP and r < BURP + 0.3 then
			local k = hop(at(r, BURP, BURP + 0.3))
			wide, tall = 1 - 0.14 * k, 1 + 0.2 * k
		end
		local home = spot(where.X, where.Y + 0.1 * sin(t * 2.3), where.Z)
		home = home:Lerp(pack.ones[2].place + V(0, 0.15 * sin(t * 3), 0), busy)
		local size = big * size0
		if size > 0.03 then
			state.pal:Show(
				Biscuit.phase(n, open),
				Toon.upright(kit, home) * CFrame.Angles(0, 0, 0.12 * sin(t * 1.7) - 0.2 * dip),
				V(size * wide, size * tall, 0.3)
			)
		else
			state.pal:Hide()
		end
		if pack.floor and not air and size > 0.05 then
			local low = 0.5 - 0.1 * clamp(where.Y, 0, 3)
			state.shade:Put(CFrame.new(home.X, pack.floor + 0.05, home.Z), V(low, 1, low) * size0)
		else
			state.shade:Hide()
		end

		-- Its next meal, and the one after that: they do not know.
		for i, thing in state.meals do
			local shown = false
			for m = i, #MEALS, 2 do
				local meal = MEALS[m]
				local when = FIRST + (m - 1) * EVERY
				local s = at(r, when - RISE, when)
				if s > 0 and r < when then
					shown = true
					local own = 0.46 * size0 * min(pop(s * RISE, 0.7), 1.1)
					local place = spot(meal.x, 0.25 + (meal.up - 0.35) * s * sqrt(s), meal.z)
					place = place:Lerp(home, busy * into(s))
					thing:Put(Toon.upright(kit, place) * CFrame.Angles(0, 0, s * 3 + m), V(own, own, 0.4))
				end
			end
			if not shown then
				thing:Hide()
			end
		end
		if state.fed ~= fed then
			if fed > (state.fed or 9) and size0 > 0.4 then
				kit:Put(state.spot, CFrame.new(home))
				state.crumbs:Burst(6)
			end
			state.fed = fed
		end

		-- ─── The pebble. It goes up with its eyes open, and holds on to nothing ───
		if state.pebble then
			local s = (t / 7.4 + 0.2) % 1
			local up = if s < 0.16 then 0 else HIGH * 1.02 * at(s, 0.16, 0.9) ^ 1.6
			local own = 0.62 * size0 * min(pop(s * 7.4, 0.7), 1.1) * (1 - into(at(s, 0.86, 0.94)))
			local mood = if s < 0.1 then 1 elseif s < 0.3 then 2 elseif s < 0.62 then 4 else 3
			if own > 0.03 and busy < 0.5 then
				local shiver = if s > 0.1 and s < 0.17
					then 0.1 * sin(t * 40)
					else 0.16 * sin(t * 1.9) * at(s, 0.17, 0.3)
				state.pebble:Show(
					mood,
					Toon.upright(kit, spot(-2.1, max(up, 0), 1.5)) * CFrame.Angles(0, 0, shiver),
					V(own, own, 0.3)
				)
			else
				state.pebble:Hide()
			end
		end
		kit:Put(state.ground, CFrame.new(ground))
		state.dust:Rate(if size0 > 0.5 then 1 else 0)
	end,
}
