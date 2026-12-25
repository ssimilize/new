--[[
	Dye, rules: what comes out of the dye tub, as far as both sides count it. The numbers: Config.DYE.

		Rules.coat(n, own) -> coat id          the colour of the pot after n others; never the one the monster wears by itself
		Rules.on(row, now) -> boolean          is that colour or face still on? row = { till } | nil
		Rules.fountain(x, z, high, scale) -> boolean    is she in the paint fountain? x z = from its middle, high = her feet over its foot
		Rules.hill(n) -> index, look           the new colour of the hill after the one with index n (nil = the first)
		Rules.garden() -> { { x, z, turn, tree } }      where the colour grows, in the frame of a ranch
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)
local Config = require(script.Parent.Config)

local Rules = {}

local RING, STEPS = 53, 24 -- studs from the middle of the ranch, inside its fence; places around it
local CLEAR = 13 -- studs kept free at the gate and the washing line

function Rules.coat(n: number, own: any): string
	local coats = Config.DYE.coats
	local index = n % #coats + 1
	if coats[index] == own then
		index = index % #coats + 1
	end
	return coats[index]
end

function Rules.on(row: any, now: number): boolean
	return row ~= nil and row ~= false and now < row.till
end

function Rules.fountain(x: number, z: number, high: number, scale: number): boolean
	local wide = Config.DYE.fountain.wide * scale
	return x * x + z * z <= wide * wide and high >= -2 and high <= 6 * scale
end

function Rules.hill(n: number?): (number, string)
	local looks = Config.DYE.hill.looks
	local index = (n or 0) % #looks + 1
	return index, looks[index]
end

-- A ring along the fence, so that nothing stands where one builds. Every third is a tree.
function Rules.garden(): { { x: number, z: number, turn: number, tree: boolean } }
	local list = {}
	local function free(x: number, z: number, at: any, far: number): boolean
		return (x - at.x) ^ 2 + (z - at.z) ^ 2 > far * far
	end
	for i = 0, STEPS - 1 do
		local a = i / STEPS * 2 * math.pi
		local x, z = RING * math.cos(a), RING * math.sin(a)
		if
			free(x, z, HomeConfig.GATE, CLEAR)
			and free(x, z, Config.LINE, CLEAR)
			and free(x, z, HomeConfig.NEST, HomeConfig.NEST.r)
		then
			table.insert(list, { x = x, z = z, turn = i * 1.9, tree = i % 3 == 0 })
		end
	end
	return list
end

return Rules
