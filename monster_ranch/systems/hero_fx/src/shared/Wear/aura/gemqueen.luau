--!native
--[[
	Yes, Still You: a hand mirror hovers beside her and cannot look away. Every few seconds it is too much, and it faints. Two
	small gems have known this for years: they run, they catch it, they fan it with their legs and throw it up again.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Gems = require(Build.Gems)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, floor, exp, max, pi = math.sin, math.floor, math.exp, math.max, math.pi
local at, hop, soft = Ease.at, Ease.hop, Ease.soft

local ROUND = 6.6
local SWOON, FALL, LAND, TOSS, BACK = 2.6, 3.0, 3.4, 5.0, 5.55
local LOVE, OH, SLEEP = 1, 2, 3
local SIDE = V(2.15, 2.75, -0.5) -- where it hovers
local LOW = 1.12 -- how high it lies on the two

return {
	id = "gemqueen",
	slot = "aura",
	name = "Yes, Still You",
	line = "A mirror cannot stop looking at you. Two small gems catch it when it faints.",
	set = "gemqueen",
	tier = 3,
	channels = { "main" },
	budget = { particles = 22, parts = 14, lights = 0 },
	start = function(kit)
		local state: any = { gems = {}, shades = {}, angle = 0 }
		state.mirror =
			Toon.flip(kit, { Gems.hand(kit, "love"), Gems.hand(kit, "oh"), Gems.hand(kit, "sleep") })
		Toon.rest()
		for i = 1, 2 do
			state.gems[i] = Toon.flip(kit, { Gems.gem(kit, 1, i), Gems.gem(kit, 2, i) })
			state.shades[i] = Toon.shade(kit)
		end
		state.rows = {
			{ at = V(-2.2, 0, -0.7), air = V(-1.7, -1.2, 2.2) },
			{ at = V(-1.4, 0, 1.6), air = V(1.5, -1.6, 2.8) },
		}
		state.pack = Pack.new(kit, state.rows, "glide")
		state.pair = Pack.new(kit, { { at = SIDE, air = V(2.1, 0.6, 0.6) } }, "float")
		state.spot, state.floor = kit:Point(), kit:Point()
		state.heart = kit:Spray(state.spot, {
			sprite = "heart",
			rate = 2.2,
			n = 6,
			life = { 0.9, 1.3 },
			speed = { 0.8, 1.6 },
			size = { { 0, 0 }, { 0.2, 0.36 }, { 0.8, 0.3 }, { 1, 0 } },
			colour = { 0xFF7BB8, 0xFFC0E0 },
			from = "up",
			gravity = -1,
		})
		state.star = kit:Spray(state.spot, {
			sprite = "star",
			n = 8,
			life = { 0.4, 0.8 },
			speed = { 2, 5 },
			size = { { 0, 0.1 }, { 0.3, 0.4 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xFFE9A0, 0xCBEFFF },
			from = "ball",
			drag = 1,
		})
		state.puff = kit:Spray(state.floor, {
			sprite = "puff",
			n = 6,
			life = { 0.3, 0.5 },
			speed = { 1.5, 3 },
			size = { { 0, 0.2 }, { 0.4, 0.45 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xFFE6F6 },
			from = "ring",
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack, pair = state.kit, state.pack, state.pair
		local t = kit.time
		-- In the air and on the run there is no time for it.
		if not pack.quiet then
			state.hold = 0.4
		end
		state.hold = max((state.hold or 0) - dt, 0)
		state.angle += if state.hold > 0 then 0 else dt
		if state.hold > 0 and state.angle % ROUND > SWOON - 0.2 then
			state.angle = (floor(state.angle / ROUND) + 1) * ROUND
		end
		local p = state.angle % ROUND
		local busy = p > SWOON + 0.1 and p < BACK
		state.rows[1].at = if busy then V(SIDE.X - 0.55, 0, SIDE.Z) else V(-2.2, 0, -0.7)
		state.rows[2].at = if busy then V(SIDE.X + 0.55, 0, SIDE.Z + 0.1) else V(-1.4, 0, 1.6)
		pack:Step(dt)
		pair:Step(dt)
		local size = pack.shown * (0.75 + 0.25 * pack.much)
		if size < 0.05 then
			state.mirror:Hide()
			for i = 1, 2 do
				state.gems[i]:Hide()
				state.shades[i]:Hide()
			end
			return
		end

		-- ─── The mirror ───
		local mine = pair.ones[1]
		local low = pack.floor or mine.place.Y - SIDE.Y
		local place, mood, turn = mine.place, LOVE, 0.12 * sin(t * 2.1)
		local w, h = 1, 1
		if pack.air or state.hold > 0 then
			turn += math.clamp(-mine.fast:Dot(kit:Facing(place).RightVector) * 0.02, -0.4, 0.4)
		elseif p > SWOON then
			local down = V(place.X, low + LOW, place.Z)
			if p < FALL then
				mood = OH
				turn = 0.1 * sin(t * 44)
				h = 1 + 0.1 * at(p, SWOON, FALL)
			elseif p < LAND then
				local s = at(p, FALL, LAND)
				mood = SLEEP
				place = place:Lerp(down, s * s)
				turn = 1.5 * s
			elseif p < TOSS then
				mood = SLEEP
				w, h = Ease.squash(p - LAND, 0.35)
				place = down + V(0, 0.06 * sin(t * 12), 0)
				turn = 1.5 + 0.05 * sin(t * 6)
			elseif p < BACK then
				local s = at(p, TOSS, BACK)
				mood = OH
				place = down:Lerp(place, soft(s)) + V(0, 0.8 * hop(math.clamp(s, 0.001, 0.999)), 0)
				turn = 1.5 + (2 * pi - 1.5) * s
			end
		end
		local s = 0.62 * size
		state.mirror:Show(mood, Toon.upright(kit, place) * CFrame.Angles(0, 0, turn), V(s * w, s * h, 0.3))
		state.heart.Enabled = mood == LOVE and pack.much > 0.3
		kit:Put(state.spot, CFrame.new(place + V(0, 0.5, 0)))
		local beat = if p > TOSS and p < BACK then 2 elseif p > LAND and p < TOSS then 1 else 0
		if beat ~= state.beat then
			state.beat = beat
			if beat == 1 then
				kit:Put(state.floor, CFrame.new(V(place.X, low + 0.1, place.Z)))
				state.puff:Burst(6)
			elseif beat == 2 then
				state.star:Burst(8)
			end
		end

		-- ─── Two who know it ───
		for i = 1, 2 do
			local own = pack.ones[i]
			local fast = own.fast.Magnitude
			local step = 1 + floor(t * (if fast > 1 then 15 elseif beat == 1 then 9 else 2) + i * 0.5) % 2
			local ground = if pack.air then own.place.Y else low + 0.03
			local up = if pack.air
				then 0.2 * sin(t * 5 + i * 2)
				elseif fast > 1 then 0.12 * math.abs(sin(t * 22 + i))
				else 0
			local push = if p > TOSS and p < BACK then 0.25 * exp(-(p - TOSS) * 5) else 0
			local lean = math.clamp(own.fast:Dot(kit:Facing(own.place).RightVector) * 0.05, -0.35, 0.35)
			local g = 0.72 * size
			state.gems[i]:Show(
				step,
				Toon.upright(kit, V(own.place.X, ground + up + push, own.place.Z))
					* CFrame.Angles(0, 0, -lean),
				V(g * (1 - push), g * (1 + push), 0.3)
			)
			if pack.floor and not pack.air then
				state.shades[i]:Put(CFrame.new(own.place.X, low + 0.03, own.place.Z), V(0.5, 1, 0.34) * size)
			else
				state.shades[i]:Hide()
			end
		end
	end,
}
