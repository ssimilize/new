--!native
--[[
	Torso: what lies around the trunk goes with the trunk only. "body" gives a place near the arm a share of it, so a raised arm
	pulls at a belt, a rope or the waist of a wide jacket.

		Torso.bind(w) -> bind                 belts, ropes, sashes: hips below, chest above
		Torso.bind(w, low, high) -> bind      so below `low`, as "body" above `high` (studs), softly between: a jacket with sleeves
]]
local Torso = {}

function Torso.bind(w: any, low: number?, high: number?): any
	local index, soft = w.Figure.INDEX, w.Bind.soft
	local root, waist = index.root, index.waist
	local function trunk(_: number, y: number, _: number, out: { number }): number
		local chest = soft(1.88, 2.36, y)
		out[1], out[2], out[3], out[4] = root, 1 - chest, waist, chest
		return 2
	end
	if not low then
		return trunk
	end
	return w.Bind.mix(trunk, w.Bind.body(w._fields), function(_, y)
		return soft(low, high or low + 0.2, y)
	end)
end

return Torso
