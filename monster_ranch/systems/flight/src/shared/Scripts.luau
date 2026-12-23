--!strict
--[[
	Scripts: courses made by hand, for a launch with `script = "<name>"`. A row is a function that gets the plan
	and returns a course like Course.climb does. The way home of such a flight is a normal dive.
]]

local Course = require(script.Parent.Course)
local Rules = require(script.Parent.Rules)

local Scripts = {
	List = {} :: { [string]: (Rules.Plan) -> Course.Course },
}

-- The hand-made climb of a plan; nil when it has none.
function Scripts.climb(plan: Rules.Plan): Course.Course?
	local make = if plan.script then Scripts.List[plan.script] else nil
	return if make then make(plan) else nil
end

return Scripts
