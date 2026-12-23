--!strict
--[[
	Upgrades for the core loop (data only, no code). An expansion adds a row to `upgrades` and
	the game picks it up: the server, the client buttons, the specs and the preview all read this.
	  rate      coins per second each level adds
	  baseCost  price of level 1; level n+1 costs floor(baseCost * growth^n)
	  maxLevel  optional cap
	softCap: past `at` coins/s, the rate grows as at * (raw / at)^power.
]]

return {
	baseRate = 1,
	softCap = { at = 400, power = 0.5 },
	upgrades = {
		{ id = "shovel", name = "Shovel", rate = 1, baseCost = 10, growth = 1.15, maxLevel = 100 },
		{ id = "cart", name = "Mine Cart", rate = 8, baseCost = 120, growth = 1.17, maxLevel = 100 },
		{ id = "drill", name = "Drill", rate = 50, baseCost = 1500, growth = 1.2, maxLevel = 100 },
	},
}
