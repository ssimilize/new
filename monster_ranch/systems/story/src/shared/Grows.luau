--[[
	Grows: can her home take its next step right now? The same rule as home's own offer (home client/World/Place: _can), for the light on her
	shoulder: whoever follows only the light has all it costs in her bag for days and never hears of it.

		Grows({ step, held, bag = { star, stuff }, stones }) -> the number of the step, or nil
		      held = session.Home.held: a string says why it has to wait, whatever she has      stones = session.Home.stones
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Home.Config)
local Rules = require(ReplicatedStorage.Systems.Home.Rules)

return function(has: any): number?
	local to = has.step and has.step + 1
	if not to or not Config.STEPS[to] or has.held then
		return nil
	end
	local bag, stuffs = has.bag or {}, {}
	for _, land in Lands.List do
		stuffs[land.stuff] = (bag.stuff or {})[land.stuff] or 0
	end
	local cost = Rules.cost(to, stuffs, has.stones or 0)
	return if cost and ((bag.star or {}).all or 0) >= cost.stars then to else nil
end
