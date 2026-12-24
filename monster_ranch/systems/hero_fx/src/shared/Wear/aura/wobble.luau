--!native
--[[
	Hold Still: she stands on something soft, and every ring under her feet runs outwards as in a pond. Cubes of jelly hop about her,
	each in its own time. Then somebody wants a photograph: they run into a row, breathe in and hold still. Nearly. The lemon one
	cannot; it hiccups, that runs through the row from one to the next, and all of them laugh until they fall out of line.
	When she runs they hop after her, each a beat late. In the air they hang behind her like a string of sweets.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Mould = require(Build.Mould)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, abs, floor, sqrt, clamp =
	math.sin, math.cos, math.exp, math.abs, math.floor, math.sqrt, math.clamp
local at, soft, hop = Ease.at, Ease.soft, Ease.hop

-- Which cube; where it is at home (right in the picture, near to us), how long a hop takes it, where it goes when she runs or flies.
local ROWS = {
	{ cube = 1, x = -3.0, z = 0.9, pace = 0.62, size = 0.44, run = V(-1.5, 0, 2.3), air = V(-1.9, 0.5, 2.6) },
	{ cube = 2, x = 1.5, z = 2.6, pace = 0.47, size = 0.36, run = V(1.3, 0, 2.7), air = V(2.0, 0.1, 2.9) },
	{
		cube = 3,
		x = -1.3,
		z = 2.9,
		pace = 0.55,
		size = 0.38,
		run = V(-0.5, 0, 3.8),
		air = V(-1.2, -1.5, 3.5),
	},
	{ cube = 4, x = 3.1, z = 0.4, pace = 0.71, size = 0.48, run = V(1.9, 0, 4.2), air = V(1.5, -1.8, 3.8) },
	{ cube = 5, x = -2.3, z = -1.6, pace = 0.52, size = 0.4, run = V(0.4, 0, 5.2), air = V(0.2, -0.8, 5) },
}
local ORDER = { [5] = { 4, 1, 2, 3, 5 }, [3] = { 1, 2, 3 } } -- who stands where in the row; the middle one hiccups
local FEET = { at = V(0, 0, 0), run = V(0, 0, 0.6), air = V(0, 0, 3) }
local TOGETHER, STILL, HIC, LAUGH, APART, ROUND = 3.0, 4.3, 5.9, 6.0, 7.7, 8.8
local NEAR, STEP, JUMP = 2.5, 1.0, 0.42
local WAVES, SLOW = 3, 2.1

return {
	id = "wobble",
	slot = "aura",
	name = "Hold Still",
	line = "Five cubes of jelly try to stand in a row for a photograph. One of them has hiccups.",
	set = "wobble",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 12, parts = 34, lights = 0 },
	start = function(kit)
		local many = if kit.own then 5 else 3
		local state: any = { ones = {}, rings = {}, busy = 0, many = many }
		local rows = { FEET }
		for i = 1, many do
			local row = ROWS[i]
			rows[i + 1] = { at = FEET.at, run = row.run, air = row.air }
			local place = table.find(ORDER[many], i) :: number
			state.ones[i] = {
				row = row,
				jelly = Mould.cube(
					kit,
					row.cube,
					if i == 2 then { "smile", "hold", "happy", "oh" } else { "smile", "hold", "happy" }
				),
				place = place - (many + 1) / 2,
				lean = {},
				tall = {},
			}
			Toon.rest()
		end
		for i = 1, WAVES do
			state.rings[i] = Mould.ring(kit)
		end
		state.pack = Pack.new(kit, rows, "glide")
		state.spot = kit:Point()
		state.spot.Size = V(2.6, 0.1, 2.6)
		state.bubbles = kit:Spray(state.spot, {
			sprite = "bubble",
			rate = 4,
			life = { 0.9, 1.5 },
			speed = { 0.8, 1.6 },
			size = { { 0, 0.05 }, { 0.3, 0.22 }, { 0.9, 0.26 }, { 1, 0 } },
			colour = { kit.colours.glow, 0xFFFFFF, kit.colours.main },
			from = "up",
			spread = 20,
			gravity = -1,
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
		local run = air or pack.speed > 4
		state.busy += ((if run then 1 else 0) - state.busy) * (1 - exp(-dt * 5))
		local busy = soft(state.busy)
		local out = pack.eye
		local right = V(0, 1, 0):Cross(out)
		local lies = pack.ones[1].place
		local ground = V(lies.X, (pack.floor or pack.here.Y) + 0.03, lies.Z)
		local r = t % ROUND

		for i, one in state.ones do
			local row = one.row
			-- At home: from spot to spot around its place, a hop, a rest, a hop.
			local n, p = floor(t / (row.pace * 2)), (t / (row.pace * 2)) % 1
			local function near(k: number): Vector3
				return V(row.x + 0.42 * sin(k * 2.4 + i), 0, row.z + 0.4 * cos(k * 1.7 + i * 2))
			end
			local leap = at(p, 0.1, 0.6)
			local place = near(n):Lerp(near(n + 1), soft(leap))
			local lift, landed = 0.75 * hop(leap), p - 0.6
			-- Into the row, and out of it: two hops, the last one is always a little later.
			local late = 0.13 * ((i * 2) % 5)
			local go = at(r, TOGETHER + late, TOGETHER + late + 2 * JUMP)
			local off = at(r, APART + late * 0.6, APART + late * 0.6 + 2 * JUMP)
			local inRow = soft(go) * (1 - soft(off))
			local mood = if (t + i) % 5 < 0.3 then "happy" else "smile"
			local tall, shake = 1, 0
			if go > 0 and off < 1 then
				place = place:Lerp(V(one.place * STEP, 0, NEAR), inRow)
				local s = if off > 0 then off else go
				lift = lift * (1 - at(go, 0, 0.3)) * (1 - inRow)
					+ (if s < 1 then 0.6 * hop((s * 2) % 1) else 0)
				landed = if s == 1 then r - TOGETHER - late - 2 * JUMP else -1
				local mine = LAUGH + 0.13 * abs(one.place)
				if go == 1 and r < mine then
					if r > STILL then
						-- Breath in, and not a wobble. It gets hard towards the end.
						mood = "hold"
						tall = 1 + 0.1 * at(r, STILL, STILL + 0.4)
						shake = 0.035 * at(r, STILL + 0.5, HIC) * sin(t * 47 + i * 2)
						if i == 2 then
							shake *= 2.6
							if r > HIC - 0.32 then
								mood, tall = "oh", 1 + 0.36 * hop(at(r, HIC - 0.32, LAUGH))
								lift = 0.35 * hop(at(r, HIC - 0.3, LAUGH))
							end
						end
					end
				elseif go == 1 then
					local since = r - mine
					mood = "happy"
					tall = 1 + 0.4 * exp(-since * 1.7) * sin(since * 19)
					shake = 0.3 * exp(-since * 1.2) * sin(since * 13 + i)
				end
			end
			local spot = ground + right * place.X + out * place.Z
			if busy > 0.02 then
				local beat = (t / row.pace / (if air then 1.5 else 0.8) + i * 0.37) % 1
				spot = spot:Lerp(
					pack.ones[i + 1].place + V(0, if air then 0.22 * sin(t * 2.6 - i * 1.1) else 0.03, 0),
					busy
				)
				if busy > 0.5 then
					lift = if air then 0 else 0.8 * hop(beat)
					mood, shake, landed = "happy", if air then 0.16 * sin(t * 3.1 - i) else 0, beat - 0.92
					tall = if air then 1 + 0.07 * sin(t * 5 - i) else 0.9 + 0.25 * hop(beat)
				end
			end
			-- Jelly: long while it goes up, flat when it has come down, and then it cannot stop.
			if landed > 0 and landed < 0.6 and lift < 0.05 then
				tall *= 1 - 0.32 * exp(-landed * 7) * cos(landed * 26)
			else
				tall *= 1 + 0.16 * clamp(lift * 1.5, 0, 1)
			end
			local side = (spot - (one.last or spot)):Dot(right) / math.max(dt, 1e-3)
			one.last = spot
			local lean = Mould.spring(one.lean, clamp(side * 0.05, -0.4, 0.4), dt, 13, 0.16) + shake
			local high = clamp(Mould.spring(one.tall, tall, dt, 24, 0.3), 0.5, 1.6)
			local size = row.size * size0
			if size < 0.04 then
				one.jelly:Hide()
			else
				local wide = size / sqrt(high)
				one.jelly:Show(
					mood,
					Toon.upright(kit, spot + V(0, lift * size0, 0)) * CFrame.Angles(0, 0, lean),
					V(wide, size * high, wide)
				)
			end
		end

		-- What she stands on. The photograph stops even that.
		local held = if busy < 0.5 then at(r, STILL, STILL + 0.3) * (1 - at(r, HIC, HIC + 0.05)) else 0
		state.wave = (state.wave or 0) + dt * (1 - 0.92 * held) * (1 + busy)
		for i, ring in state.rings do
			local s = (state.wave / SLOW + i / WAVES) % 1
			local size = (0.8 + 2.7 * s) * size0
			if pack.floor and not air and size > 0.05 then
				ring:Fade(0.15 + 0.85 * soft(at(s, 0.35, 1)))
				ring:Put(CFrame.new(ground + V(0, 0.012 * i, 0)), V(size, 1, size))
			else
				ring:Hide()
			end
		end
		kit:Put(state.spot, CFrame.new(if air then lies else ground))
		state.bubbles:Rate(if size0 > 0.5 then 4 else 0)
	end,
}
