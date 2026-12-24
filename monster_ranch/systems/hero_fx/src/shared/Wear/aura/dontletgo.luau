--!native
--[[
	Static: balloons somebody let go of drift past. She is full of static, as foil is: there is a shock, the balloon is startled, and it
	sticks to her. One after the other, until four of them hang on her and look about. Then she has had enough and shakes herself, and
	all four fly off, up and away, to be lost again. On the way they flutter after her.
]]
local Build = script.Parent.Parent.Parent.Build
local Balloon = require(Build.Balloon)
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, floor, max = math.sin, math.floor, math.max
local at, soft, out3, into = Ease.at, Ease.soft, Ease.out, Ease.into

local ROUND, EACH = 7.4, 0.95
local DRIFT, SHOCK, STUCK = 1.2, 0.24, 0.42 -- after its turn has come
local SHAKE, OFF = 5.5, 6.0

-- Where each of them sticks; from where it comes (right, up) as one sees it; how it hangs.
local LIST = {
	{ at = V(1.5, 3.0, 0.5), air = V(1.5, -0.4, 2.6), from = { -5.2, 2.6 }, lean = 0.3 },
	{ at = V(-1.6, 1.5, -0.3), air = V(-1.4, -0.9, 3.4), from = { 5.6, 1.0 }, lean = -0.35 },
	{ at = V(-1.7, 3.3, 0.5), air = V(-0.6, 0.6, 4.0), from = { 4.8, 3.2 }, lean = -0.24 },
	{ at = V(1.6, 1.2, -0.4), air = V(0.8, -1.4, 4.4), from = { -5.6, -0.2 }, lean = 0.4 },
}

return {
	id = "dontletgo",
	slot = "aura",
	name = "Static",
	line = "Lost balloons drift by, get a shock and stick to you until you shake them off.",
	set = "dontletgo",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "hair", "glow" },
	budget = { particles = 12, parts = 8, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, clock = 0, ones = {} }
		for i = 1, 4 do
			state.ones[i] =
				Toon.flip(kit, { smile = Balloon.lost(kit, i, "smile"), oh = Balloon.lost(kit, i, "oh") })
			Toon.rest()
		end
		state.zap, state.spark = Balloon.zap(kit), Balloon.spark(kit)
		state.pack = Pack.new(kit, LIST, "float")
		state.spot = kit:Point()
		state.stars = kit:Spray(state.spot, {
			sprite = "spark",
			n = 6,
			life = { 0.25, 0.5 },
			speed = { 4, 9 },
			size = { { 0, 0.3 }, { 0.6, 0.22 }, { 1, 0 } },
			colour = { kit.colours.second, 0xFFFFFF },
			drag = 2,
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		state.clock += dt
		local clock = state.clock
		local round = floor(clock / ROUND)
		local p = clock - round * ROUND
		local shown = pack.shown * (0.8 + 0.2 * pack.much)
		local hit = false
		for i, now in state.ones do
			local row, one = LIST[i], pack.ones[i]
			local t = p - 0.1 - (i - 1) * EACH
			local card = Toon.upright(kit, one.place)
			local x, y, w, h, size, roll, mood = 0, 0, 1, 1, 1, row.lean, "smile"
			if pack.quiet then
				local stuck = DRIFT + STUCK
				if t < 0 then
					size = 0
				elseif t < stuck then
					-- It drifts by, further away than it will be.
					local e = at(t, 0, DRIFT)
					local rest = 1 - soft(at(t, DRIFT + SHOCK, stuck))
					local fx, fy = row.from[1], row.from[2]
					local come = 0.36 + 0.64 * (1 - out3(e))
					x, y = fx * come * rest, (fy * come + 0.3 * sin(t * 4)) * rest
					roll = row.lean * (1 - rest) + 0.16 * sin(t * 3.4) * rest
					size = at(t, 0, 0.3)
					if t > DRIFT then
						mood = "oh"
						local e2 = t - DRIFT
						if e2 < SHOCK then
							x += 0.12 * sin(e2 * 90)
							w, h = 1.14, 0.9
							hit = true
							local own = card * CFrame.new(-x, y, 0)
							local her = Toon.upright(kit, pack.here + V(0, 2.4, 0))
								* CFrame.new(-0.5 * fx / 5, 0, -0.9)
							state.zap:Put(
								Toon.along(kit, her.Position, own.Position),
								V(1.5, (own.Position - her.Position).Magnitude, 0.3)
							)
							state.spark:Put(
								own
									* CFrame.new(-0.4 * fx / 5, 0, -0.4)
									* CFrame.Angles(0, 0, floor(clock * 14)),
								V(0.8, 0.8, 0.3) * shown
							)
							if state.last ~= round * 8 + i then
								state.last = round * 8 + i
								kit:Put(state.spot, own)
								state.stars:Burst(6)
							end
						end
					end
				else
					local e = t - stuck
					w, h = Ease.squash(e, 0.7)
					mood = if e < 0.4 or p > SHAKE then "oh" else "smile"
					roll += 0.07 * sin(clock * 3 + i * 1.7)
					if p > OFF then
						-- Off with it.
						local s = p - OFF
						local go = into(math.min(s / 1.1 + 0.3, 1)) - 0.027
						local side = if one.row.at.X > 0 then -1 else 1
						x, y = side * (6 * s + 4 * go), 3.4 * s + 6 * go
						roll += side * -2.2 * s
						size = 1 - at(s, 0.55, 1.0)
					elseif p > SHAKE then
						local s = p - SHAKE
						x = 0.34 * sin(s * 44 + i)
						roll += 0.3 * sin(s * 44)
					end
				end
			else
				-- In the wind: all of them hang on for their life.
				mood = "oh"
				roll = 0.34 * sin(clock * 9 + i * 1.6)
			end
			local s = 0.78 * size * shown
			if s > 0.03 then
				now:Show(mood, card * CFrame.new(-x, y, 0) * CFrame.Angles(0, 0, roll), V(s * w, s * h, 0.3))
			else
				now:Hide()
			end
		end
		if not hit or max(shown, 0) < 0.05 then
			state.zap:Hide()
			state.spark:Hide()
		end
	end,
}
