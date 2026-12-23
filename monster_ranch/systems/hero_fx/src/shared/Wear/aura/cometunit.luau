--!native
--[[
	Pit Crew: three round helper robots work on her all the time. One polishes, one welds, one tightens what is loose. The one
	with the spanner loses its own screw: it falls out, the robot sinks and shows crosses, the other two stare. Then the screw
	hops back in. When she flies they switch their jets on and hurry after her in a row.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)
local Unit = require(Build.Unit)

local V = Vector3.new
local sin, cos, exp, abs, floor, clamp, pi =
	math.sin, math.cos, math.exp, math.abs, math.floor, math.clamp, math.pi
local at, soft, into, hop, pop = Ease.at, Ease.soft, Ease.into, Ease.hop, Ease.pop

-- Where each works, seen from her (she looks along -Z), and where it flies.
local ROWS = {
	{ at = V(-1.95, 2.5, -0.75), air = V(-1.7, 0.9, 2.6), size = 0.5, kind = 1, tool = "cloth", late = 0 },
	{ at = V(1.95, 1.15, -0.95), air = V(1.7, 0.4, 3.1), size = 0.46, kind = 3, tool = "torch", late = 0.3 },
	{ at = V(1.75, 4.15, 0.25), air = V(0.2, 1.9, 4.2), size = 0.54, kind = 2, tool = "spanner", late = 0.6 },
}
local ROUND, OUT, FLOOR, BACK, IN = 8, 2.6, 3.15, 4.7, 5.35

return {
	id = "cometunit",
	slot = "aura",
	name = "Pit Crew",
	line = "Three round helpers polish, weld and tighten. One always loses its own screw.",
	set = "cometunit",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 16, parts = 30, lights = 1 },
	start = function(kit)
		local state: any = { ones = {} }
		for i = 1, if kit.own then 3 else 2 do
			local row = ROWS[if kit.own then i else i * 2 - 1]
			state.ones[i] = {
				row = row,
				body = Toon.flip(kit, {
					Unit.bot(kit, row.kind, "calm"),
					Unit.bot(kit, row.kind, "joy"),
					Unit.bot(kit, row.kind, if row.tool == "spanner" then "off" else "oh"),
					Unit.bot(kit, row.kind, "look"),
				}),
				jet = Toon.flip(kit, { Unit.jet(kit, 1), Unit.jet(kit, 2) }),
				tool = Unit.tool(kit, row.tool),
			}
		end
		state.screw = Unit.screw(kit)
		state.shade = Toon.shade(kit)
		state.pack = Pack.new(kit, {}, "float")
		state.tip = kit:Point()
		state.sparks = kit:Spray(state.tip, {
			sprite = "spark",
			rate = 12,
			life = { 0.2, 0.45 },
			speed = { 2, 5 },
			size = { { 0, 0.3 }, { 1, 0 } },
			colour = { 0xFFFFFF, kit.colours.glow, kit.colours.accent },
			from = "ball",
			gravity = 9,
			drag = 1,
			glow = 0.8,
		})
		state.sparks:Rate(0)
		state.light = kit:Light(state.tip, { range = 7, strength = 0, colour = kit.colours.glow })
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t, shown, much = kit.time, pack.shown, pack.much
		local feet = kit.hero:Feet()
		local here = pack.here
		local floorY = pack.floor
		local p = t % ROUND
		if p < OUT - 0.1 or p > IN + 1.2 then
			state.plays = pack.quiet and floorY ~= nil
		end
		local plays = state.plays and pack.quiet and floorY ~= nil and p > OUT and p < IN
		local right = V(feet.RightVector.X, 0, feet.RightVector.Z).Unit
		local front = V(feet.LookVector.X, 0, feet.LookVector.Z).Unit
		local welds = false
		for i, one in state.ones do
			local row = one.row
			local spanner, torch = row.tool == "spanner", row.tool == "torch"
			local off = if pack.air then row.air else row.at
			-- They change their place a little, as somebody does who works.
			local move = V(0.18 * sin(t * 0.9 + i * 2), 0.2 * sin(t * 1.3 + i), 0)
			local goal = V(here.X, if pack.air then here.Y else (floorY or here.Y), here.Z)
				+ right * (off.X + move.X)
				- front * off.Z
				+ V(0, off.Y + move.Y, 0)
			one.at = one.at or goal
			local lag = goal - one.at
			one.at = one.at + lag * (1 - exp(-dt * (if pack.air then 13 - 2 * i else 6)))
			if (goal - one.at).Magnitude > 7 then
				one.at = goal - lag.Unit * 7
			end
			local broken = spanner and plays
			local sink = if broken
				then 1.5 * soft(at(p, OUT + 0.1, OUT + 0.5)) * (1 - pop(p - BACK - 0.35, 0.8))
				else 0
			local size = row.size * pop(shown * 1.2 - 0.1 * i, 1) * (0.75 + 0.25 * much)
			if size < 0.05 then
				one.body:Hide()
				one.jet:Hide()
				one.tool:Hide()
				continue
			end
			local place = one.at - V(0, sink, 0)
			local lean = clamp(-pack.way:Dot(kit:Facing(here).RightVector) * 0.012, -0.4, 0.4)
				+ 0.06 * sin(t * 2 + i)
			if broken and p > OUT + 0.1 and p < BACK then
				lean = 0.5 + 0.05 * sin(t * 30)
			end
			local own = Toon.upright(kit, place) * CFrame.Angles(0, 0, lean)
			local mood = 1
			if broken then
				mood = if p < OUT + 0.12 then 1 elseif p < BACK + 0.35 then 3 else 2
			elseif plays then
				mood = if p < BACK + 0.35 then (if p < OUT + 0.9 then 3 else 4) else 2
			elseif (t * 0.31 + row.late) % 1 > 0.86 then
				mood = 2
			end
			one.body:Show(mood, own, V(size, size, 0.4))
			local puff = size * (if pack.air then 1.5 elseif broken and p < BACK then 0.45 else 0.95)
			one.jet:Show(
				floor(t * 8 + i) % 2 + 1,
				own * CFrame.new(0, -0.9 * size, 0.08),
				V(puff * 0.9, puff, 0.3)
			)
			-- The arm reaches towards her.
			local side = if row.at.X * right:Dot(-own.RightVector) > 0 then 1 else -1
			if pack.air or (broken and p < BACK) then
				one.tool:Put(
					own * CFrame.new(side * 0.85 * size, -0.2 * size, -0.12) * CFrame.Angles(0, 0, side * 0.3),
					V(side, 1, 0.3) * size * 1.25
				)
			else
				local work = if row.tool == "cloth"
					then 0.45 * sin(t * 11)
					elseif torch then 0.08 * sin(t * 23)
					else 0.5 * math.max(sin(t * 5), -0.2)
				local arm = own
					* CFrame.new(side * 0.8 * size, -0.25 * size, -0.12)
					* CFrame.Angles(0, 0, -side * (if spanner then 0.5 else 1.15) - side * lean + work)
				one.tool:Put(arm, V(1, 1, 0.3) * size * 1.35)
				if torch then
					state.arm = arm * CFrame.new(0, -1.4 * size * 1.35, 0)
					welds = not plays and (t * 0.5) % 1 < 0.6
				end
			end
			if spanner then
				state.home = own * CFrame.new(0, -0.95 * size, -0.2)
			end
		end
		-- The screw.
		if plays and floorY and state.home then
			local away = here + right * 2.6 + front * 1.5
			local ground = V(away.X, floorY + 0.42, away.Z)
			local home = state.home.Position
			local place, turn
			if p < FLOOR then
				local s = at(p, OUT, FLOOR)
				place = home:Lerp(ground, s)
				place = V(place.X, home.Y + 0.5 * hop(s) + (ground.Y - home.Y) * s * s, place.Z)
				turn = 9 * s
			elseif p < BACK then
				local s = p - FLOOR
				place = ground + V(0, 0.7 * abs(cos(s * 6)) * exp(-s * 2.6) * (if s < 1.3 then 1 else 0), 0)
				-- It rolls on its head and looks about for its robot.
				turn = 9 + (if s < 0.8 then s * 6 else 4.8) + (if s > 1.1 then 0.3 * sin(s * 16) else 0)
			else
				local s = at(p, BACK, IN)
				place = ground:Lerp(home, soft(s)) + V(0, 1.6 * hop(s), 0)
				turn = 9 + 4.8 + into(s) * (4 * pi - 13.8 % (2 * pi) + pi)
			end
			state.screw:Put(Toon.upright(kit, place) * CFrame.Angles(0, 0, turn), 0.75 * shown)
			local low = clamp(1 - (place.Y - floorY) / 4, 0, 1)
			state.shade:Put(CFrame.new(place.X, floorY + 0.04, place.Z), V(0.35, 1, 0.35) * low)
		else
			state.screw:Hide()
			state.shade:Hide()
		end
		if state.arm then
			kit:Put(state.tip, state.arm)
		else
			kit:Put(state.tip, CFrame.new(here + V(0, 2, 0)))
		end
		state.sparks:Rate(if welds and not pack.air then much * shown else 0)
		state.light.Brightness = if welds
			then (0.5 + 0.2 * sin(t * 9)) * much * shown
			else 0.25 * much * shown
	end,
}
