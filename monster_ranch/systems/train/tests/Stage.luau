--[[
	Stage: the real game around the train, for scenes and for the client spec.
		Stage.SERVER, Stage.CLIENT, Stage.ready      what s:Play and ClientHarness want
]]
local Real = require("../../tasks/tests/Real")

local Stage = { SERVER = table.clone(Real.SERVER), CLIENT = table.clone(Real.CLIENT), ready = Real.ready }
for _, name in { "wild", "hold", "home", "nests", "hills", "powers", "ring", "folk", "train" } do
	for _, list in { Stage.SERVER, Stage.CLIENT } do
		if not table.find(list, name) then
			table.insert(list, name)
		end
	end
end

return Stage
