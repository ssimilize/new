--[[
	Tower, rules: what comes out of the call tower, as far as both sides count it. The numbers: Config.TOWER.

		Rules.wish(id) -> boolean              is this one of the three pictures of the lullaby shell?
		Rules.dreams(row, now) -> boolean      is that lullaby still in its ear? row = { till } | nil
		Rules.hill(rows, land, x, z) -> row | nil      of the hills of that land the one that lies nearest to (x, z)
		Rules.PICTURES, Rules.ICONS            [wish] = what floats in the cloud, what stands on the button
]]
local Config = require(script.Parent.Config)

local Rules = {}

Rules.PICTURES = { moon = "toon/good_star", choir = "toon/made_fanfares", party = "toon/made_party" }
Rules.ICONS = { moon = "moon", choir = "music", party = "gift" }

function Rules.wish(id: any): boolean
	return table.find(Config.TOWER.shell.wishes, id) ~= nil
end

function Rules.dreams(row: any, now: number): boolean
	return row ~= nil and row ~= false and now < row.till
end

function Rules.hill(rows: { any }, land: string, x: number, z: number): any
	local best, near = nil, math.huge
	for _, row in rows do
		if row.land == land then
			local far = (row.x - x) ^ 2 + (row.z - z) ^ 2
			if far < near then
				best, near = row, far
			end
		end
	end
	return best
end

return Rules
