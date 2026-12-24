--!native
--[[
	Toy Parade: three tin toys march round her in a row, bear, duck, cat. After a while the spring has run down: slower, slower,
	the last one falls over. A mouse comes out from behind her, turns the bear's key, and the music goes on.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)
local Toys = require(Build.Toys)

local V = Vector3.new
local sin, cos, floor, abs, max, pi = math.sin, math.cos, math.floor, math.abs, math.max, math.pi
local at, soft = Ease.at, Ease.soft

local ROUND = 9
local SLOW, STILL, COME, WIND, GO = 5.0, 6.2, 6.5, 7.1, 7.9
local KINDS = { "bear", "duck", "cat" }
local ASLEEP = 3 -- 1 and 2 are its steps
local RING = 2.55

return {
	id = "windup",
	slot = "aura",
	name = "Toy Parade",
	line = "A tin band marches round you until its spring runs down. A mouse has the key.",
	set = "windup",
	tier = 3,
	channels = { "main" },
	budget = { particles = 16, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, band = {}, shades = {}, rows = {}, walk = 0, clock = 0 }
		for i, kind in KINDS do
			state.band[i] = Toon.flip(kit, {
				Toys.band(kit, kind, 1, "happy"),
				Toys.band(kit, kind, 2, "happy"),
				Toys.band(kit, kind, 1, "sleep"),
			})
			state.shades[i] = Toon.shade(kit)
			state.rows[i] = { at = V(-2, 0, i - 2), air = V((i - 2) * 1.5, -1.6 - 0.3 * abs(i - 2), 2.2) }
			Toon.rest()
		end
		state.mouse =
			Toon.flip(kit, { Toys.mouse(kit, "stand"), Toys.mouse(kit, "push"), Toys.mouse(kit, "idea") })
		state.pack = Pack.new(kit, state.rows, "glide")
		state.spot = kit:Point()
		state.note = kit:Spray(state.spot, {
			sprite = "star",
			rate = 2.4,
			n = 5,
			life = { 0.7, 1.1 },
			speed = { 0.8, 1.6 },
			size = { { 0, 0 }, { 0.2, 0.3 }, { 0.8, 0.26 }, { 1, 0 } },
			colour = { 0xFFC23A, 0x35C4CC, 0xF0484E },
			from = "up",
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		-- Only who stands still can listen to the whole thing.
		if pack.quiet then
			state.clock += dt
		else
			state.clock = 0
		end
		local p = state.clock % ROUND
		local pace = 1
		if state.clock > 0 then
			if p > SLOW and p < GO then
				pace = max(1 - (p - SLOW) / (STILL - SLOW), 0)
			elseif p >= GO then
				pace = 1.5 - 0.5 * at(p, GO, ROUND)
			end
		end
		state.walk += dt * pace
		-- One behind the other, on a ring; nobody stands before her face.
		for i, row in state.rows do
			local a = state.walk * 0.85 - (i - 1) * 0.74
			row.at = V(RING * cos(a), 0, RING * sin(a))
		end
		pack:Step(dt)
		local size = pack.shown * (0.8 + 0.2 * pack.much)
		if size < 0.05 then
			for i, one in state.band do
				one:Hide()
				state.shades[i]:Hide()
			end
			state.mouse:Hide()
			state.note.Enabled = false
			return
		end
		local beat = state.walk * 5.2
		for i, one in state.band do
			local own = pack.ones[i]
			local fast = own.fast.Magnitude
			local moving = if pack.air then 1 elseif fast > 6 then 1.6 else pace
			local which = if moving < 0.03
				then ASLEEP
				else 1 + floor(beat * (if fast > 6 then 1.8 else 1) + i * 0.5) % 2
			local up = 0.1 * abs(sin(beat * pi)) * (if moving > 0.03 then 1 else 0)
			local roll = 0.09 * sin(beat * pi) * moving
			if i == 3 and state.clock > 0 and p > STILL - 0.25 and p < GO + 0.15 then
				-- The last one goes over.
				local e = at(p, STILL - 0.25, STILL + 0.1)
				roll = 1.5 * e * e * (1 - soft(at(p, GO - 0.1, GO + 0.15)))
				up = 0
				if e > 0.99 and roll > 1.45 then
					roll = 1.5 - 0.12 * sin(math.min(at(p, STILL + 0.1, STILL + 0.3), 1) * pi)
				end
			end
			if pack.air then
				up = 0.12 * sin(kit.time * 4 + i)
				roll = 0.14 * sin(kit.time * 3 + i * 2)
			end
			local s = 0.78 * size
			one:Show(
				which,
				Toon.upright(kit, own.place + V(0, up + 0.03, 0)) * CFrame.Angles(0, 0, roll),
				V(s, s, 0.3)
			)
			if pack.floor and not pack.air then
				state.shades[i]:Put(
					CFrame.new(own.place.X, pack.floor + 0.03, own.place.Z),
					V(0.62, 1, 0.4) * size
				)
			else
				state.shades[i]:Hide()
			end
		end

		-- ─── The mouse ───
		local bear = pack.ones[1].place
		if state.clock > 0 and p > COME and p < GO + 0.5 and pack.floor then
			-- From behind her to the bear's back, and away again.
			local ways = Toon.upright(kit, bear) * CFrame.new(-0.62, 0, -0.06)
			local from = kit.hero:Feet().Position + V(0, 0.03, 0)
			local e = soft(at(p, COME, WIND - 0.1)) * (1 - soft(at(p, GO + 0.1, GO + 0.5)))
			local way = from:Lerp(ways.Position, e)
			local busy = p > WIND and p < GO - 0.12
			local hop = if busy
				then 0.12 * abs(sin((p - WIND) * 14))
				else 0.16 * abs(sin(p * 17)) * (if e > 0.02 and e < 0.98 then 1 else 0)
			local s = 0.6 * size * math.min(1, e * 6)
			state.mouse:Show(
				if busy then 2 elseif p > GO - 0.12 then 3 else 1,
				Toon.upright(kit, V(way.X, pack.floor + 0.03 + hop, way.Z))
					* CFrame.Angles(0, 0, if busy then 0.2 * sin((p - WIND) * 14) else 0),
				V(s, s, 0.3)
			)
		else
			state.mouse:Hide()
		end
		state.note.Enabled = pace > 0.3 and pack.much > 0.3
		local lead = pack.ones[2].place
		kit:Put(state.spot, CFrame.new(lead + V(0, 1.7 * size, 0)))
	end,
}
