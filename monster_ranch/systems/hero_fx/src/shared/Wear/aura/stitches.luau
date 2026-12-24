--!native
--[[
	Where Is My Eye: a button rolls round her and a rag bunny runs after it, for it is the bunny's eye. A bear watches, and has
	seen this before. Then the button falls over, the bunny has it, puts it in, sees everything, is very happy, sneezes.
	When she walks the button rolls ahead and both run; when she flies it turns in the air and they swim after it.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Plush = require(Build.Plush)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, abs, min, max, floor, pi =
	math.sin, math.cos, math.abs, math.min, math.max, math.floor, math.pi
local at, soft = Ease.at, Ease.soft

-- Once round and a bit; the button lies; the bunny has it; it is out again.
local ROUND = 11
local STOP, HAS, LOSE = 5.6, 6.5, 9.4
local FROM, LAPS = -0.9, 2 * pi + 1.4
local WIDE, DEEP = 2.9, 2.1
local SIZE = 0.5

-- Where on the ring, from her feet: right in the picture, near.
local function ring(angle: number): (number, number)
	return WIDE * sin(angle), DEEP * cos(angle)
end

return {
	id = "stitches",
	slot = "aura",
	name = "Where Is My Eye",
	line = "A button rolls round you and a rag bunny runs after it. It is the bunny's eye.",
	set = "stitches",
	tier = 3,
	channels = { "main" },
	budget = { particles = 10, parts = 26, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, shades = {}, last = {}, clock = 0, calm = 0, roll = 0 }
		state.bunny = Toon.flip(kit, {
			Plush.doll(kit, "bunny", 1),
			Plush.doll(kit, "bunny", 2),
			Plush.doll(kit, "bunny", 1, true),
			Plush.doll(kit, "bunny", 2, true),
			Plush.doll(kit, "bunny", "look"),
			Plush.doll(kit, "bunny", "sees"),
		})
		Toon.rest()
		state.bear = Toon.flip(kit, {
			Plush.doll(kit, "bear", 1),
			Plush.doll(kit, "bear", 2),
			Plush.doll(kit, "bear", 1, true),
			Plush.doll(kit, "bear", 2, true),
			Plush.doll(kit, "bear", "look"),
			Plush.doll(kit, "bear", "happy"),
		})
		Toon.rest()
		state.button = Plush.button(kit, 1)
		for i = 1, 3 do
			state.shades[i] = Toon.shade(kit)
		end
		state.pack = Pack.new(kit, {
			{ at = V(-2.4, 0, 0.6), air = V(-1.9, -0.8, 2.2) },
			{ at = V(3.1, 0, 0.5), air = V(2.0, -1.2, 2.6) },
			{ at = V(-3.6, 0, 0.8), air = V(0.2, -1.9, 3.0) },
		}, "hop")
		state.spot = kit:Point()
		state.puffs = kit:Spray(state.spot, {
			sprite = "puff",
			n = 5,
			life = { 0.4, 0.8 },
			speed = { 1.4, 3 },
			size = { { 0, 0.1 }, { 0.3, 0.4 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xF4E4F4 },
			from = "up",
			drag = 2,
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local quiet = pack.quiet and not pack.air
		state.calm = math.clamp(state.calm + (if quiet then dt / 0.5 else -dt / 0.25), 0, 1)
		state.clock = if state.calm > 0 then state.clock + dt else 0
		local size = pack.shown * (0.8 + 0.2 * pack.much)
		if size < 0.05 then
			state.bunny:Hide()
			state.bear:Hide()
			state.button:Hide()
			for i = 1, 3 do
				state.shades[i]:Hide()
			end
			return
		end
		local t, p = kit.time, state.clock % ROUND
		local calm = soft(state.calm)
		local feet = Toon.upright(kit, kit.hero:Feet().Position)
		-- What the ring wants of the button and of the one behind it.
		local go = p / STOP
		local e = if go < 1 then go * go * (3 - 2 * go) * 0.4 + go * 0.6 else 1
		local ahead = FROM + LAPS * e
		local behind = FROM + LAPS * min(e, max(e - 0.075, 0)) - 0.1
		if p > STOP then
			behind += (ahead - behind - 0.12) * soft(at(p, STOP, HAS - 0.3))
		end
		if p > LOSE then
			-- And from the beginning.
			ahead = FROM + 2 * pi + 1.4 - (LAPS - 2 * pi) * soft(at(p, LOSE, ROUND))
			behind = FROM + 2 * pi + 1.28 - (LAPS - 2 * pi) * soft(at(p, LOSE + 0.35, ROUND))
		end
		for i, own in pack.ones do
			local place = own.place
			local ground = pack.floor or place.Y
			if not pack.air then
				place = V(place.X, max(place.Y, ground) + 0.03, place.Z)
				if calm > 0 and i ~= 2 then
					local right, near = ring(if i == 1 then behind else ahead)
					local mine = feet * CFrame.new(-right, 0, -near)
					place = place:Lerp(V(mine.X, ground + 0.03, mine.Z), calm)
				end
			end
			local last = state.last[i] or place
			state.last[i] = place
			-- To the right in the picture, a second.
			local speed = if dt > 0 then -feet.RightVector:Dot(place - last) / dt else 0
			local fast = (place - last).Magnitude / max(dt, 0.001)
			local up, roll, w, h = 0, 0, own.wide or 1, own.tall or 1
			if i == 3 then
				state.roll -= speed * dt / SIZE
				local r = SIZE * size
				local flat = 1
				local lift = 0
				if pack.air then
					state.roll += dt * 4
					up = 0.24 * sin(t * 5)
				elseif calm > 0.5 then
					if p > STOP - 0.1 and p < HAS then
						-- Round and round, and down.
						local q = at(p, STOP - 0.1, HAS - 0.3)
						flat = 0.24 + 0.76 * abs(cos(q * q * 20)) * (1 - q)
					elseif p >= HAS and p < LOSE then
						r = 0
					elseif p >= LOSE then
						lift = 1.5 * sin(at(p, LOSE, LOSE + 0.4) * pi)
					end
				end
				if r > 0.03 then
					state.button:Put(
						Toon.upright(kit, place + V(0, r * flat * 1.04 + up + lift, 0))
							* CFrame.Angles(0, 0, if flat < 1 then 0 else state.roll),
						V(r, r * flat, 0.2)
					)
				else
					state.button:Hide()
				end
				state.shades[i]:Put(
					CFrame.new(place.X, ground + 0.03, place.Z),
					V(0.5, 1, 0.26) * max(r, 0.01) * 2
				)
				if pack.air or not pack.floor or r < 0.03 then
					state.shades[i]:Hide()
				end
				continue
			end
			local which = 5
			local foot = floor(t * 9 + i * 0.5) % 2
			if pack.air then
				which = 1 + foot
				roll = 0.4 + 0.12 * sin(t * 4 + i)
				up = 0.2 * sin(t * 3 + i * 2)
			elseif fast > 1.2 then
				which = (if speed > 0 then 3 else 1) + foot
				up = 0.16 * abs(sin(t * 14 + i))
			elseif calm > 0.5 then
				if i == 1 then
					if p > HAS and p < LOSE then
						which = 6
						-- Everything has an outline!
						up = 0.55 * abs(sin((p - HAS) * 6.4)) * (1 - at(p, LOSE - 0.9, LOSE - 0.5))
						-- And then it has to sneeze.
						local q = at(p, LOSE - 0.55, LOSE)
						h = 1 + 0.14 * q
						w = 1 - 0.08 * q
						roll = -0.16 * q
					elseif p >= LOSE and p < LOSE + 0.4 then
						w, h = Ease.squash(p - LOSE, 0.2)
					end
				elseif p > HAS and p < LOSE - 0.6 then
					which = 6
					up = 0.3 * abs(sin((p - HAS) * 6.4 + 0.8))
				else
					-- Its head goes with them.
					roll = -0.1 * sin(ahead)
					h = 1 + 0.03 * sin(t * 3)
				end
			end
			local s = size * (if i == 1 then 1.12 else 1.2)
			local doll = if i == 1 then state.bunny else state.bear
			doll:Show(
				which,
				Toon.upright(kit, place + V(0, up, 0)) * CFrame.Angles(0, 0, roll),
				V(s * w, s * h, 0.3)
			)
			if pack.floor and not pack.air then
				local high = max(place.Y + up - ground, 0)
				state.shades[i]:Put(
					CFrame.new(place.X, ground + 0.03, place.Z),
					V(0.62, 1, 0.34) * s * max(1 - high * 0.3, 0.2)
				)
			else
				state.shades[i]:Hide()
			end
			if i == 1 then
				kit:Put(state.spot, Toon.upright(kit, place + V(0, 1.4 * s, 0)) * CFrame.new(0, 0, -0.4))
			end
		end
		local sneeze = quiet and p > LOSE and p < LOSE + 0.4
		if sneeze ~= state.sneeze then
			state.sneeze = sneeze
			if sneeze then
				state.puffs:Burst(5)
			end
		end
	end,
}
