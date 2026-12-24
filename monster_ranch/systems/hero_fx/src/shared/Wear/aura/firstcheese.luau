--!native
--[[
	Orbit: three mice in space suits go round her, and a small gouda. One of them hangs head down and has never noticed. When it
	does and turns round, very proud, the two others think they must be the wrong way up, and turn too.
]]
local Build = script.Parent.Parent.Parent.Build
local Cheese = require(Build.Cheese)
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, pi = math.sin, math.cos, math.exp, math.pi
local at, soft = Ease.at, Ease.soft

local ROUND, SEES, TURNS, DOUBT, BACK = 9, 4.0, 4.6, 5.5, 7.6

return {
	id = "firstcheese",
	slot = "aura",
	name = "Orbit",
	line = "Three mice in space suits circle you. One of them never knows which way is up.",
	set = "firstcheese",
	tier = 3,
	channels = { "main" },
	budget = { particles = 14, parts = 14, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, mates = {}, rolls = { 0, 0, pi }, clock = 0, turn = 0 }
		for i = 1, 3 do
			state.mates[i] = Toon.flip(
				kit,
				{ Cheese.mate(kit, "happy", 0), Cheese.mate(kit, "oh", 0), Cheese.mate(kit, "open", 0) }
			)
			Toon.rest()
		end
		state.moon = Cheese.planet(kit, 1)
		state.pack = Pack.new(kit, {
			{ at = V(-2.4, 2.6, 0), air = V(-2.0, -0.6, 2.2) },
			{ at = V(2.4, 2.6, 0), air = V(2.0, -0.4, 2.6) },
			{ at = V(0, 3.4, 2.4), air = V(-0.4, -1.8, 3.2) },
			{ at = V(2, 4.6, 1), air = V(1.2, 1.4, 2.8) },
		}, "float")
		state.spot = kit:Point()
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 8,
			life = { 0.6, 1.0 },
			speed = { 1.5, 3.2 },
			size = { { 0, 0 }, { 0.2, 0.3 }, { 0.8, 0.24 }, { 1, 0 } },
			colour = { 0xFFE58A, 0xFFFFFF, 0xFF9AE0 },
			drag = 1.5,
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		state.turn += dt * 0.85
		-- Where each of them is on its way round.
		for i, one in pack.ones do
			local a = state.turn * (if i == 4 then -1.3 else 1) + (i - 1) * 2 * pi / 3
			local wide = if i == 4 then 2.1 else 2.75
			local tilt = if i == 4 then -0.7 else 0.55
			one.row.at = V(
				wide * cos(a),
				(if i == 4 then 4.9 else 2.7) + tilt * sin(a + 0.7),
				0.3 + wide * 0.72 * sin(a)
			)
		end
		pack:Step(dt)
		state.clock = if pack.quiet then state.clock + dt else 0
		local p = state.clock % ROUND
		local size = pack.shown * (0.8 + 0.2 * pack.much)
		if size < 0.05 then
			for i = 1, 3 do
				state.mates[i]:Hide()
			end
			state.moon:Hide()
			return
		end
		local t = kit.time
		for i = 1, 3 do
			local mood, roll = 1, 0
			if i == 3 then
				-- Head down, until it sees.
				roll = pi * (1 - soft(at(p, TURNS, TURNS + 0.5)))
				if p > SEES and p < TURNS then
					mood = 2
				elseif p > TURNS + 0.5 then
					mood = 3
					roll = 0.3 * exp(-(p - TURNS - 0.5) * 3) * sin((p - TURNS - 0.5) * 12)
				end
				if p > BACK + 0.6 then
					-- And from the beginning.
					roll = pi * soft(at(p, BACK + 0.6, ROUND - 0.2))
					mood = 1
				end
			elseif p > DOUBT - 0.5 and p < BACK then
				local e = p - DOUBT - 0.12 * i
				mood = if e < 0.5 then 2 else 1
				roll = pi * soft(at(e, 0, 0.5))
			elseif p >= BACK then
				roll = pi * (1 - soft(at(p, BACK + 0.12 * i, BACK + 0.12 * i + 0.5)))
			end
			local sway = 0.12 * sin(t * 2 + i * 2.1)
			local place = pack.ones[i].place
			state.mates[i]:Show(
				mood,
				Toon.upright(kit, place)
					* CFrame.Angles(0, 0, roll + sway)
					* CFrame.new(0, -0.95 * size * 0.6, 0),
				V(0.6, 0.6, 0.3) * size
			)
		end
		state.moon:Put(
			Toon.upright(kit, pack.ones[4].place) * CFrame.Angles(0, 0, 0.2 * sin(t)),
			V(0.46, 0.46, 0.3) * size
		)
		kit:Put(state.spot, CFrame.new(pack.ones[3].place))
		local proud = pack.quiet and p > TURNS + 0.5 and p < BACK
		if proud ~= state.proud then
			state.proud = proud
			if proud then
				state.stars:Burst(8)
			end
		end
	end,
}
