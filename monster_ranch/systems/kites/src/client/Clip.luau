--!strict
--[[
	Clip: how a monster lies in the wind. Belly to it, paws spread, ears back, tail streaming, mouth open: nothing it does all day is better. Written in
	the words of the workshop's moves (core/client/Critters/Stunts), so that every line does it with its own body.

	  Clip.wear(critter, name)      name = "kite" | "sail" (asleep on the wind, a large one) | "stuck" (head first in the hay) | nil
]]
local function sway(seconds: number, times: number, size: number, around: number?): { number }
	local out, middle = {}, around or 0
	for i = 0, times * 2 do
		table.insert(out, i / (times * 2) * seconds)
		table.insert(out, middle + (if i % 2 == 0 then -size else size))
	end
	return out
end

local CLIPS: { [string]: any } = {
	kite = {
		len = 0.9,
		loop = true,
		into = 0.14,
		keys = {
			Fw = { 0, 0 },
			Hw = { 0, 0 },
			Fx = { 0, 0.5, 0.45, 0.62, 0.9, 0.5 },
			Fy = { 0, 0.34, 0.45, 0.44, 0.9, 0.34 },
			Fz = { 0, 0.34 },
			Fp = { 0, -20, 0.45, -34, 0.9, -20 },
			Hx = { 0, 0.46, 0.45, 0.36, 0.9, 0.46 },
			Hy = { 0, 0.26 },
			Hz = { 0, -0.4, 0.45, -0.3, 0.9, -0.4 },
			Hp = { 0, 30, 0.45, 46, 0.9, 30 },
			chest = { 0, 7 },
			arch = { 0, -10 },
			neck = { 0, -16 },
			nod = { 0, -20, 0.45, -15, 0.9, -20 },
			roll = { 0, -3, 0.45, 3, 0.9, -3 },
			ear = sway(0.9, 4, 7, 44),
			tailUp = { 0, 10, 0.45, 26, 0.9, 10 },
			tailWag = sway(0.9, 3, 30),
			cy = { 0, 0.3 },
			browY = { 0, 0.7 },
			wing = { 0, 1 },
			flap = sway(0.9, 2, 14, 8),
		},
		face = { { 0, "open", "mOpen" }, { 0.45, "happy", "mOpen" } },
	},
	sail = {
		len = 2.4,
		loop = true,
		into = 0.25,
		keys = {
			Fw = { 0, 0 },
			Hw = { 0, 0 },
			Fx = { 0, 0.58, 1.2, 0.66, 2.4, 0.58 },
			Fy = { 0, 0.3, 1.2, 0.4, 2.4, 0.3 },
			Fz = { 0, 0.3 },
			Fp = { 0, -24 },
			Hx = { 0, 0.48 },
			Hy = { 0, 0.2 },
			Hz = { 0, -0.36, 1.2, -0.44, 2.4, -0.36 },
			Hp = { 0, 36 },
			chest = { 0, 9 },
			arch = { 0, -12 },
			neck = { 0, -14 },
			nod = { 0, -16, 1.2, -10, 2.4, -16 },
			roll = { 0, -4, 1.2, 4, 2.4, -4 },
			ear = sway(2.4, 6, 6, 40),
			tailUp = { 0, 14 },
			tailWag = sway(2.4, 4, 24),
			cy = { 0, 0.3 },
			browY = { 0, 0.5 },
			wing = { 0, 1 },
			flap = sway(2.4, 2, 10, 6),
		},
		face = { { 0, "happy", "mOpen" }, { 1.7, "open", "mOpen" } },
	},
	stuck = {
		len = 0.5,
		loop = true,
		into = 0.08,
		keys = {
			Fw = { 0, 0 },
			Hw = { 0, 0 },
			HLz = { 0, -0.5, 0.25, 0.2, 0.5, -0.5 },
			HRz = { 0, 0.2, 0.25, -0.5, 0.5, 0.2 },
			Hy = { 0, 0.3 },
			Hp = { 0, 40 },
			tailWag = sway(0.5, 2, 40),
			tailUp = { 0, 20 },
			ear = { 0, 40 },
		},
		face = { { 0, "happy", "mOpen" } },
	},
}

local Clip = {}

-- With another size she has another body, and that one begins what she is doing before anybody here has seen it. So the act itself puts
-- the moves into the body that asks for them.
local function own(critter: any, name: string): any
	return {
		__index = function(_, key)
			if key ~= "own" then
				return nil
			end
			local puppet = critter.puppet
			local clips = puppet and puppet.player and puppet.player.clips
			if not clips then
				return nil
			end
			clips[name] = clips[name] or CLIPS[name]
			return name
		end,
	}
end

function Clip.wear(critter: any, name: string?)
	local act = critter.kiteAct
	if act and (act.stopping or critter.kiteName ~= name) then
		if not act.stopping then
			act.handle:Stop()
		end
		critter.kiteAct, critter.kiteName, act = nil, nil, nil
	end
	if name and not act and critter.puppet then
		critter.kiteAct, critter.kiteName = setmetatable(critter:_begin("own", {}), own(critter, name)), name
	end
end

return Clip
