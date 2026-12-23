--!strict
--[[
	Release: which systems are switched off in this build. Both boot scripts start every folder under
	systems/ except the names listed here (the system's Name in PascalCase), so an unfinished system
	can be merged without players seeing it.

		return { Off = { Market = true } }
]]

local Off: { [string]: boolean } = {
	Shop = true, -- Robux: the owner decides when, and makes the products first (content/Shop.luau)
}

return { Off = Off }
