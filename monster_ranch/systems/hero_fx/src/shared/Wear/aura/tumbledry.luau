--!native
--[[
	Cling: four balls of lint float beside her and mind their own business. She is as full of static as only wool is: a spark jumps to
	the first, from there to the second, and on. One after the other stands on end. Then they cling to each other and are one large ball
	with eight eyes, and nobody knows whose is whose; until it sneezes, and there are four of them again.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Lint = require(Build.Lint)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, floor, abs = math.sin, math.floor, math.abs
local at, soft, into, out3, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop

local ROUND, SPARK, EACH, CLING, ONE, SNIFF, SNEEZE, BACK = 7.2, 1.5, 0.22, 3.0, 3.4, 5.0, 5.5, 6.1
local ROWS = {
	{ at = V(-3.4, 1.5, -0.4), air = V(-1.6, -1.0, 2.6) },
	{ at = V(-3.0, 4.3, 0.6), air = V(0.5, -1.7, 3.2) },
	{ at = V(3.1, 4.5, 0.6), air = V(1.9, -0.5, 3.4) },
	{ at = V(3.4, 1.7, -0.4), air = V(-0.6, 0.4, 4.2) },
	-- (where all of them are one)
	{ at = V(-3.7, 2.8, -0.2), air = V(0, -0.8, 3.2) },
}

return {
	id = "tumbledry",
	slot = "aura",
	name = "Cling",
	line = "Four balls of lint get a shock from you, cling together, and sneeze apart.",
	set = "tumbledry",
	tier = 3,
	channels = { "main", "second", "accent", "glow" },
	budget = { particles = 14, parts = 16, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, clock = 0, balls = {}, zaps = {} }
		for i = 1, 4 do
			state.balls[i] = Toon.flip(kit, {
				calm = Lint.ball(kit, i, "calm"),
				["end"] = Lint.ball(kit, i, "end"),
			})
			state.zaps[i] = Lint.zap(kit)
			Toon.rest()
		end
		state.clump = Toon.flip(kit, { calm = Lint.clump(kit, "calm"), shut = Lint.clump(kit, "shut") })
		state.pack = Pack.new(kit, ROWS, "float")
		state.spot = kit:Point()
		state.puffs = kit:Spray(state.spot, {
			sprite = "puff",
			n = 9,
			life = { 0.4, 0.8 },
			speed = { 4, 8 },
			size = { { 0, 0.2 }, { 0.3, 0.45 }, { 1, 0 } },
			colour = { kit.colours.main, kit.colours.second },
			drag = 2.6,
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
		local quiet = pack.quiet
		local home = pack.ones[5].place
		local places = {}
		for i = 1, 4 do
			local one = pack.ones[i]
			local ball, zap = state.balls[i], state.zaps[i]
			local place, how, w, h, size = one.place, "calm", 1, 1, 1
			local hit = SPARK + (i - 1) * EACH
			if quiet then
				if p > hit and p < CLING + 0.4 then
					local e = p - hit
					how = "end"
					size = 0.8 + 0.24 * pop(e, 1)
					place += V(0, 0.4 * Ease.hop(at(e, 0, 0.34)) + 0.03 * sin(e * 70), 0)
				end
				if p > CLING and p < ONE then
					place = place:Lerp(home, into(at(p, CLING, ONE)))
				elseif p >= ONE and p < SNEEZE then
					size = 0
				elseif p >= SNEEZE then
					local e = at(p, SNEEZE, BACK)
					place = home:Lerp(place, out3(e))
					w, h = Ease.squash(p - SNEEZE, 0.5)
				end
			end
			places[i] = place
			local s = 0.66 * size * shown
			if s > 0.03 then
				local roll = if quiet then 0.14 * sin(clock * 2 + i * 1.9) else 0.4 * sin(clock * 7 + i)
				ball:Show(how, Toon.upright(kit, place) * CFrame.Angles(0, 0, roll), V(s * w, s * h, 0.3))
			else
				ball:Hide()
			end
			-- From her to the first of them, from there to the next.
			if quiet and shown > 0.3 and p > hit - 0.05 and p < hit + 0.2 and floor(clock * 30) % 3 > 0 then
				local from = if i == 1 then pack.here + V(0, 2.3, 0) + pack.eye * 0.8 else places[i - 1]
				zap:Put(Toon.along(kit, from, place), V(1.5, (from - place).Magnitude, 0.3))
			else
				zap:Hide()
			end
		end
		if quiet and p >= ONE and p < SNEEZE then
			local e = p - ONE
			local w, h = Ease.squash(e, 0.8)
			local how, size = "calm", 0.8
			if p > SNIFF then
				-- It comes ... it comes ...
				local s = at(p, SNIFF, SNEEZE)
				how = "shut"
				size = 0.8 + 0.22 * soft(s) * abs(sin(s * 7.8))
			end
			state.clump:Show(
				how,
				Toon.upright(kit, home) * CFrame.Angles(0, 0, 0.1 * sin(e * 5)),
				V(w, h, 0.3) * size * shown
			)
		else
			state.clump:Hide()
		end
		if quiet and p >= SNEEZE and state.last ~= round then
			state.last = round
			if p < SNEEZE + 0.3 then
				kit:Put(state.spot, CFrame.new(home))
				state.puffs:Burst(9)
			end
		end
	end,
}
