--!native
--[[
	Folding Itself: sheets of paper that cannot lie still. One lies at her feet, folds itself once, twice, is a crane, flies up
	around her, unfolds and rocks down again like a leaf. There are three, never two at the same moment of it. Drawn wind runs
	around her. When she flies they all stay cranes and fly in a row behind her.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Paper = require(Build.Paper)

local V = Vector3.new
local sin, cos, rad, exp, clamp, pi = math.sin, math.cos, math.rad, math.exp, math.clamp, math.pi

-- Where each lies, where it flies behind her, coat, size.
local ROWS = {
	{ at = V(-2.4, 0, -0.7), air = V(-2.7, 0.3, 2.0), run = V(-2.6, 0, 2.2), coat = 1, size = 1.05 },
	{ at = V(2.5, 0, -0.5), air = V(2.8, 0.7, 1.8), run = V(2.7, 0, 1.6), coat = 2, size = 1.15 },
	{ at = V(1.2, 0, -2.2), air = V(0.3, -0.9, 3.4), run = V(0.6, 0, 3.6), coat = 3, size = 0.95 },
}
local ROUND = { lie = 0.9, once = 1.3, twice = 1.7, born = 1.85, fly = 6.0, open = 6.3, land = 8.4 }

return {
	id = "paperwind",
	slot = "aura",
	name = "Folding Itself",
	line = "Paper folds itself into cranes, flies around you and lands again.",
	set = "paperwind",
	tier = 2,
	channels = { "main", "second", "tip", "accent", "glow" },
	budget = { particles = 12, parts = 30, lights = 0 },
	start = function(kit)
		local state: any = { ones = {}, turn = 0 }
		local rows = {}
		for i = 1, if kit.own then 3 else 2 do
			local row = ROWS[i]
			rows[i] = row
			state.ones[i] = {
				sheet = Paper.sheet(kit, row.coat),
				crane = Paper.crane(kit, row.coat),
				late = (i - 1) * ROUND.land / 3,
			}
		end
		state.pack = Pack.new(kit, rows, "glide")
		state.gusts = { Paper.gust(kit), if kit.own then Paper.gust(kit) else nil }
		state.low = kit:Point()
		state.low.Size = V(3.4, 3.5, 3.4)
		state.bits = kit:Spray(state.low, {
			sprite = "paper",
			rate = 2.6,
			life = { 1.6, 2.4 },
			speed = { 0.5, 1.4 },
			size = { { 0, 0 }, { 0.15, 0.2 }, { 0.85, 0.2 }, { 1, 0 } },
			colour = { kit.colours.tip, kit.colours.accent },
			gravity = 0.8,
			turn = 160,
			glow = 0,
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t, shown, much = kit.time, pack.shown, pack.much
		local air, here = pack.air, pack.here
		local floor = pack.floor or here.Y
		local size0 = shown * (0.4 + 0.6 * much)
		-- They only turn as fast as she stands still; when she runs they fly with her.
		local run = air or pack.speed > 4
		state.busy = (state.busy or 0) + ((if run then 1 else 0) - (state.busy or 0)) * (1 - exp(-dt * 5))
		local busy = state.busy

		for i, one in state.ones do
			local mine = pack.ones[i]
			local row = mine.row
			local r = (t + one.late) % ROUND.land
			if one.was and run and r < ROUND.born then
				-- Who still lies there hurries up.
				one.late += dt * 3
			end
			one.was = run
			local size = row.size * size0
			local ground = V(mine.place.X, floor + 0.05, mine.place.Z)
			-- The round it flies: once and a half around her, from the floor to over her head.
			local s = clamp((r - ROUND.born) / (ROUND.fly - ROUND.born), 0, 1)
			local first = math.atan2(row.at.X, row.at.Z) + (state.face or 0)
			local a = first + 1.5 * 2 * pi * Ease.soft(s)
			local far = 2.75 + 0.35 * sin(s * 7)
			local up = 0.5 + 4.6 * Ease.soft(math.min(1, s * 1.15)) + 0.2 * sin(t * 2.6 + i)
			local round = V(here.X + sin(a) * far, floor + up, here.Z + cos(a) * far)
			local ahead = V(cos(a), 0.18 * (1 - s), -sin(a))
			if r < ROUND.born then
				round = round:Lerp(ground, 1)
			end
			-- Beside her on the way.
			local with = mine.place
				+ V(0, (if air then 0.4 else 2.2 + i * 0.5) + 0.3 * sin(t * 2.2 + i * 2), 0)
			local place = round:Lerp(with, busy)
			if size < 0.03 then
				one.sheet:Hide()
				one.crane:Hide()
			elseif r >= ROUND.born and r < ROUND.fly or busy > 0.5 then
				one.sheet:Hide()
				local look = if busy > 0.5
					then CFrame.Angles(0, pack.look, 0).LookVector + V(0, 0.1 * sin(t * 2 + i), 0)
					else ahead
				local pop = if busy > 0.5 then 1 else Ease.pop(r - ROUND.born + 0.05, 1)
				-- A few beats, then it glides.
				local beat = (t * 2.1 + i * 0.4) % 2.4
				local open = if beat < 1.5
					then 0.95 + 0.5 * sin(beat * 2 * pi * 2)
					else 0.98 + 0.05 * sin(t * 5)
				open *= clamp((r - ROUND.born) * 4, 0.05, 1) ^ (1 - busy)
				local lean = if busy > 0.5 then 0.12 * sin(t * 1.7 + i) else -0.62
				one.crane:Put(
					CFrame.lookAt(place, place + look) * CFrame.Angles(rad(12), 0, lean),
					size * 1.4 * pop,
					open
				)
				one.fell = place
			else
				one.crane:Hide()
				if r >= ROUND.fly then
					-- Open again, high up: down like a leaf, from side to side.
					local d = clamp((r - ROUND.open) / (ROUND.land - ROUND.open), 0, 1)
					local from = one.fell or round
					local swing = sin(d * 4 * pi) * (1 - d)
					local side = V(cos(a), 0, -sin(a))
					local at = from:Lerp(ground, d) + side * swing * 0.8
					at = V(at.X, from.Y + (ground.Y - from.Y) * (d + 0.05 * sin(d * 8 * pi) * (1 - d)), at.Z)
					local fold = 2 * (1 - Ease.soft(Ease.at(r, ROUND.fly, ROUND.open)))
					one.sheet:Put(
						CFrame.new(at)
							* CFrame.Angles(0, first + d * 2, 0)
							* CFrame.Angles(0.35 * swing, 0, -0.7 * cos(d * 4 * pi) * (1 - d)),
						size,
						fold
					)
				else
					-- It lies, then it cannot any more.
					local fold = Ease.soft(Ease.at(r, ROUND.lie, ROUND.once))
						+ Ease.soft(Ease.at(r, ROUND.once + 0.06, ROUND.twice))
					local hop = 0.75 * Ease.hop(Ease.at(r, ROUND.lie, ROUND.once))
						+ 0.9 * Ease.hop(Ease.at(r, ROUND.once + 0.06, ROUND.twice))
					local ripple = 0.05 * sin(t * 6 + i) * Ease.bump(r, 0.3, ROUND.lie, 0.2)
					one.sheet:Put(
						CFrame.new(ground + V(0, hop, 0)) * CFrame.Angles(ripple, first + 2 + 0.4 * fold, 0),
						size,
						fold
					)
				end
			end
		end

		-- Drawn wind: it comes, runs around her and is gone; never the same height twice.
		for i, gust in state.gusts do
			local r = (t * 0.62 + i * 0.5) % 1
			-- It stays below her face, and in the air there is wind enough.
			local thick = Ease.bump(r, 0, 1, 0.22) * size0 * (1 - busy)
			if thick < 0.05 then
				gust:Hide()
				continue
			end
			local turn = (t * 0.62 + i * 0.5 - r) * 2.4 + r * 5.2
			local wide = 1.7 + 0.35 * i
			local centre =
				V(here.X, floor + 0.35 + (i * 0.9 + math.floor(t * 0.62 + i * 0.5) * 0.7) % 1.7, here.Z)
			gust:Put(
				CFrame.new(centre) * CFrame.Angles(rad(9) * sin(i * 3), turn, rad(8)),
				V(wide, 1.15 * thick, wide)
			)
		end
		state.face = pack.look
		state.bits:Rate(much * shown)
		kit:Put(state.low, CFrame.new(here + V(0, 2.2, 0)))
	end,
}
