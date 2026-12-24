--!native
--[[
	Full Breakfast: a slice of toast, a fried egg and a pat of butter are always with her. The butter is in love with the toast.
	Every few seconds it cannot stand it any more and jumps on its head; there it melts, of course. The egg has seen it before.
	Then the toast shakes itself, and the butter is butter again.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Toast = require(Build.Toast)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, floor, exp, max, pi = math.sin, math.floor, math.exp, math.max, math.pi
local at, soft = Ease.at, Ease.soft

local ROUND = 7.5
local SHY, JUMP, LAND, SHAKE, BACK = 2.6, 3.4, 3.85, 5.9, 6.4

return {
	id = "toasted",
	slot = "aura",
	name = "Full Breakfast",
	line = "Toast, egg and butter come along. The butter is in love with the toast, and it melts.",
	set = "toasted",
	tier = 3,
	channels = { "main" },
	budget = { particles = 18, parts = 18, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, shades = {}, clock = 0 }
		state.toast = Toon.flip(kit, {
			Toast.slice(kit, 2, "smile", 1),
			Toast.slice(kit, 2, "smile", 2),
			Toast.slice(kit, 2, "oh", 1),
			Toast.slice(kit, 2, "happy", 1),
		})
		Toon.rest()
		state.egg = Toon.flip(
			kit,
			{ Toast.egg(kit, "open", 1), Toast.egg(kit, "open", 2), Toast.egg(kit, "sulk", 1) }
		)
		Toon.rest()
		state.butter = Toon.flip(kit, {
			Toast.butter(kit, "smile", 1),
			Toast.butter(kit, "smile", 2),
			Toast.butter(kit, "shy", 1),
			Toast.butter(kit, "happy", 2),
			Toast.butter(kit, "flat", 1),
		})
		for i = 1, 3 do
			state.shades[i] = Toon.shade(kit)
		end
		state.pack = Pack.new(kit, {
			{ at = V(-2.0, 0, 0.3), air = V(-1.6, -1.5, 2.2) },
			{ at = V(2.1, 0, 0.5), air = V(1.6, -1.3, 2.4) },
			{ at = V(-3.3, 0, -0.5), air = V(0, -2.2, 2.9) },
		}, "hop")
		state.spot = kit:Point()
		state.heart = kit:Spray(state.spot, {
			sprite = "heart",
			n = 6,
			life = { 0.8, 1.2 },
			speed = { 1.2, 2.4 },
			size = { { 0, 0 }, { 0.2, 0.36 }, { 0.8, 0.3 }, { 1, 0 } },
			colour = { 0xFF7BB8, 0xFFD24A },
			from = "up",
			gravity = -1,
		})
		state.crumb = kit:Spray(state.spot, {
			sprite = "crumb",
			n = 8,
			life = { 0.4, 0.8 },
			speed = { 2, 4.5 },
			size = { { 0, 0.1 }, { 0.2, 0.2 }, { 0.8, 0.18 }, { 1, 0 } },
			colour = { 0xFFD27A, 0xC8752C },
			from = "up",
			gravity = 12,
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		-- In the air and on the run everybody has enough to do.
		if pack.quiet then
			state.clock += dt
		else
			state.clock = 0
		end
		local p = state.clock % ROUND
		local size = pack.shown * (0.8 + 0.2 * pack.much)
		if size < 0.05 then
			state.toast:Hide()
			state.egg:Hide()
			state.butter:Hide()
			for i = 1, 3 do
				state.shades[i]:Hide()
			end
			return
		end
		local t = kit.time
		local love = pack.quiet and p > SHY
		local things = { state.toast, state.egg, state.butter }
		local sizes = { 0.72, 0.92, 0.86 }
		local head = nil
		for i, thing in things do
			local own = pack.ones[i]
			local fast = own.fast.Magnitude
			local step = 1 + floor(t * (if fast > 1 then 9 else 2.2) + i * 0.4) % 2
			local w, h = own.wide or 1, own.tall or 1
			local place, roll, which = own.place, 0, step
			local ground = pack.floor or place.Y
			if pack.air then
				place += V(0, 0.18 * sin(t * 3.4 + i * 2), 0)
				roll = 0.12 * sin(t * 2.6 + i)
			else
				place = V(place.X, max(place.Y, ground) + 0.03, place.Z)
			end
			local s = sizes[i] * size
			if i == 1 then
				if love and p > LAND and p < SHAKE then
					which = if p < LAND + 0.7 then 3 else 4
					local e = p - LAND
					w, h = Ease.squash(e, 0.25)
				elseif love and p > SHAKE and p < BACK then
					which = 4
					roll = 0.22 * sin((p - SHAKE) * 34) * (1 - at(p, SHAKE, BACK))
				end
				head = Toon.upright(kit, place)
					* CFrame.Angles(0, 0, roll)
					* CFrame.new(0, 2.44 * s * h, -0.12)
			elseif i == 2 then
				if love and p > LAND + 0.4 and p < SHAKE then
					which = 3 -- again
				end
			elseif love and head then
				if p < JUMP then
					which = 3
					roll = 0.1 * sin(p * 9)
				elseif p < LAND then
					local e = at(p, JUMP, LAND)
					which = 4
					place = place:Lerp(head.Position, e) + V(0, 1.3 * sin(e * pi), 0)
				elseif p < SHAKE then
					which = 5
					local e = p - LAND
					local melt = 0.25 * exp(-e * 5) * sin(e * 20)
					w, h = 1.05 * (1 + melt), 1.05 * (1 - melt)
					place = head.Position
				elseif p < BACK then
					local e = at(p, SHAKE + 0.1, BACK)
					which = 4
					place = head.Position:Lerp(place, soft(e)) + V(0, 1.6 * sin(e * pi), 0)
					roll = -2 * pi * e
				end
			end
			thing:Show(which, Toon.upright(kit, place) * CFrame.Angles(0, 0, roll), V(s * w, s * h, 0.3))
			if
				pack.floor
				and not pack.air
				and not (i == 3 and love and p > JUMP + 0.1 and p < BACK - 0.1)
			then
				state.shades[i]:Put(
					CFrame.new(place.X, ground + 0.03, place.Z),
					V(({ 0.85, 0.8, 0.62 })[i], 1, 0.42) * size
				)
			else
				state.shades[i]:Hide()
			end
		end
		kit:Put(state.spot, if head then head else CFrame.new(pack.ones[1].place + V(0, 1.6, 0)))
		local beat = if love then (if p > SHAKE then 2 elseif p > LAND then 1 else 0) else 0
		if beat ~= state.beat then
			state.beat = beat
			if beat == 1 then
				state.heart:Burst(6)
			elseif beat == 2 then
				state.crumb:Burst(8)
			end
		end
	end,
}
