--!native
--[[
	Not Yet: three eggs stay with her. Now and then one of them rocks, cracks, lifts its lid and looks out: at the left, at the
	right, at her. It is a bit much for a first day. The lid closes again. When she runs, they grow legs; in the air they have
	two wings each, both too small, and use them as hard as they can.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Nest = require(Build.Nest)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, floor, exp = math.sin, math.floor, math.exp
local at, hop = Ease.at, Ease.hop

local ROWS = {
	{ at = V(-1.95, 0, -0.95), air = V(-1.5, -1.5, 2.6), size = 1.0 },
	{ at = V(2.0, 0, -0.55), air = V(1.7, -1.3, 3.1), size = 1.15 },
	{ at = V(-0.9, 0, 2.1), air = V(0.1, -2.1, 3.9), size = 0.9 },
}
local ROUND = 8.4 -- one looks out every 2.8 seconds
local SHUT, CRACK, PEEK, OUT, GLAD, RUN, FLY = 1, 2, 3, 4, 5, 6, 8

return {
	id = "hatched",
	slot = "aura",
	name = "Not Yet",
	line = "Three eggs follow you. One looks out, sees the world, and closes the lid again.",
	set = "hatched",
	tier = 3,
	channels = { "main", "accent" },
	budget = { particles = 14, parts = 32, lights = 0 },
	start = function(kit)
		local state: any = { ones = {}, shades = {}, last = {} }
		for i in ROWS do
			local list = {}
			for n, how in Nest.EGG do
				list[n] = Nest.egg(kit, how, i)
				if n % 3 == 0 then
					Toon.rest()
				end
			end
			state.ones[i] = Toon.flip(kit, list)
			state.shades[i] = Toon.shade(kit)
		end
		state.pack = Pack.new(kit, ROWS, "hop")
		state.spot = kit:Point()
		state.bits = kit:Spray(state.spot, {
			sprite = "shard",
			n = 8,
			life = { 0.4, 0.7 },
			speed = { 3, 6 },
			size = { { 0, 0.26 }, { 0.8, 0.22 }, { 1, 0 } },
			colour = { 0xFFFBF4, 0xD8CDF0 },
			from = "up",
			gravity = 16,
			spin = { -300, 300 },
		})
		state.heart = kit:Spray(state.spot, {
			sprite = "heart",
			n = 6,
			life = { 0.7, 1.0 },
			speed = { 1.5, 2.5 },
			size = { { 0, 0 }, { 0.2, 0.42 }, { 0.8, 0.36 }, { 1, 0 } },
			colour = { 0xFF7BA8, 0xFFB3CC },
			from = "up",
			gravity = -1,
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t, floorY = kit.time, pack.floor
		for i, flip in state.ones do
			local mine = pack.ones[i]
			local row = mine.row
			local size = row.size * pack.shown * (0.7 + 0.3 * pack.much)
			if size < 0.05 then
				flip:Hide()
				state.shades[i]:Hide()
				continue
			end
			local wide, tall, lift, lean, side = mine.wide, mine.tall, mine.lift, 0, 0
			local which
			local p = (t + 1.4 - (i - 1) * ROUND / 3) % ROUND
			if pack.air then
				which = FLY + floor(t * 13 + i * 0.6) % 2
				lift += 0.25 * sin(t * 9 + i * 2)
				lean = 0.18 * sin(t * 5 + i)
			elseif pack.speed > 2.5 then
				which = RUN + floor(t * 10 + i * 0.5) % 2
				lean = 0.1 * sin(t * 20 + i)
			elseif mine.hop < 1 then
				which = SHUT
			else
				-- Rock, rock, crack. Who is there? Oh. It is you! That was enough for today.
				which = if p < 1.0
					then SHUT
					elseif p < 1.5 then CRACK
					elseif p < 2.3 then PEEK
					elseif p < 2.95 then OUT
					elseif p < 4.1 then GLAD
					elseif p < 4.7 then PEEK
					else SHUT
				if p < 1.5 then
					lean = 0.2 * sin(p * 21) * at(p, 0.1, 0.4) * (0.4 + 0.6 * at(p, 0.4, 1.4))
				elseif which == PEEK then
					side = if p < 1.9 then -0.1 else 0.1
					lean = side
				elseif which == GLAD then
					lift += 0.45 * hop(((p - 2.95) % 0.38) / 0.38)
				end
				local since = if p < 1.5
					then 9
					elseif p < 2.3 then p - 1.5
					elseif p < 2.95 then p - 2.3
					elseif p < 4.7 then 9
					else p - 4.7
				local w1, t1 = Ease.squash(since, 0.3)
				wide, tall = wide * w1, tall * t1
			end
			if which ~= state.last[i] then
				local before = state.last[i]
				state.last[i] = which
				if which == CRACK and before == SHUT then
					state.bits:Burst(4)
				elseif which == GLAD then
					state.heart:Burst(2)
				end
			end
			-- (the sprays stand where the next one opens)
			if not pack.air and p > 0.5 and p < 4 then
				kit:Put(state.spot, CFrame.new(mine.place + V(0, 1.5 * size, 0)))
			end
			local low = if pack.air then mine.place.Y else (floorY or mine.place.Y) + 0.03
			local place = V(mine.place.X, low + lift, mine.place.Z)
			lean += math.clamp(-mine.fast:Dot(kit:Facing(pack.here).RightVector) * 0.02, -0.25, 0.25)
			flip:Show(
				which,
				Toon.upright(kit, place) * CFrame.Angles(0, 0, lean),
				V(size * wide, size * tall, 0.4)
			)
			if floorY and not pack.air then
				state.shades[i]:Put(
					CFrame.new(place.X, floorY + 0.03, place.Z),
					V(0.62, 1, 0.42) * size * (0.4 + 0.6 * exp(-lift))
				)
			else
				state.shades[i]:Hide()
			end
		end
	end,
}
