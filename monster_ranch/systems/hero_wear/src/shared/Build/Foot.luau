--!native
--[[
	Foot: how a big shoe goes with the leg. By height alone ("limb") the upper half of a high toe goes with the shin and sinks into
	the lower one when she crouches or kicks: here the whole front goes with the foot, only the shaft above the heel with the shin.

		Foot.bind(w, { ankle = 0.43, soft = 0.13, toe = 0.33, reach = 0.4 }) -> bind
			ankle = height where shin and foot take turns at the heel; toe = how much higher that lies `reach` studs in front
		w:Put(boot, { on = "leg", at = w.Figure.bind("righthip"):Inverse(), bind = Foot.bind(w), ... })     the shoe cut in the space of
		the hero, never nearer to the middle than its own ink: the leg is told by x
]]
local Foot = {}

function Foot.bind(w: any, o: any?): any
	local want = o or {}
	local ankle, wide, toe, reach = want.ankle or 0.43, want.soft or 0.13, want.toe or 0.33, want.reach or 0.4
	local soft, index = w.Bind.soft, w.Figure.INDEX
	return function(x: number, y: number, z: number, out: { number }): number
		local side = if x > 0 then "right" else "left"
		local foot = soft(-wide, wide, ankle + toe * soft(0, reach, -z) - y)
		out[1], out[2], out[3], out[4] = index[side .. "knee"], 1 - foot, index[side .. "ankle"], foot
		return 2
	end
end

return Foot
