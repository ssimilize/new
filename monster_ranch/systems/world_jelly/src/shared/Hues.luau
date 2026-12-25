--[[
	Hues: the flavours of what is made white and gets its colour where it stands: gummy bears, the moulds, Medusa's arms. The mesh is
	shared, so a colour costs nothing.

		Hues.of(recipe, x, z) -> Color3?     x, z from the middle of the land; nil = it has colours of its own. The same place always has the same flavour
]]

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- Strawberry, lime, orange, blueberry, lemon, grape: what is in a bag of them.
local GUMMY = { rgb(0xFF4F7B), rgb(0x5FDC5A), rgb(0xFF9A3D), rgb(0x4FB4FF), rgb(0xFFD84A), rgb(0xB67BFF) }
local ROWS: { [string]: { Color3 } } = {
	["jelly/bear"] = GUMMY,
	["jelly/bear_glad"] = GUMMY,
	["jelly/gummy"] = GUMMY,
	["jelly/gummy_glad"] = GUMMY,
	["jelly/mould"] = { rgb(0xFF9CC8), rgb(0x8FE7F2), rgb(0xFFD98A), rgb(0xB9F0A0) },
	["jelly/tentacle"] = { rgb(0xFF8FC6), rgb(0xE79BFF), rgb(0xFFA9B8) },
}

local Hues = { Gummy = GUMMY }

function Hues.of(recipe: string, x: number, z: number): Color3?
	local list = ROWS[recipe]
	if not list then
		return nil
	end
	-- Along a slant in steps of 17 studs: the eight bears of the wave get all six, and no two neighbours the same.
	return list[math.floor((x * 0.1 - z) / 17) % #list + 1]
end

return Hues
