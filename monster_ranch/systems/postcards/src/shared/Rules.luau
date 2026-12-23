--[[
	Postcards, rules. All places on a card are shares of the picture: 0 to 1, from its upper left corner.

		Rules.group(pets) -> { { line, x, z } }, wide, tall    where they stand around the player, +z towards the camera
		Rules.sticker(stickers, x, y, wide) -> index?          the uppermost one under a finger (wide = width / height)
		Rules.out(x, y) -> boolean                             so far off the card that it is thrown away
]]
local Config = require(script.Parent.Config)

local Rules = {}

local ME = 1.6 -- room of the player to each side
local SMALL = 5

-- Small ones left and right of the player and a little in front, the others behind them, giants over everybody.
function Rules.group(pets: { any }): ({ any }, number, number)
	local list = table.clone(pets)
	table.sort(list, function(a, b)
		return if a.studs ~= b.studs then a.studs < b.studs else a.line < b.line
	end)
	local out = {}
	local front, back = { ME, ME }, { 0.8, 0.8 }
	local wide, tall = ME, 6
	for index, pet in list do
		local side = if index % 2 == 1 then 1 else 2
		local room = 0.5 + 0.42 * pet.studs
		local x, z
		if pet.studs < SMALL then
			x = front[side] + room
			front[side] = x + room * 0.9
			z = 1.6 - 0.12 * x
		else
			-- Beside the player's head, never behind it.
			x = back[side] + room
			back[side] = x + room * 0.9
			z = -(2 + room)
		end
		wide, tall = math.max(wide, x + room), math.max(tall, pet.studs)
		table.insert(out, { line = pet.line, x = if side == 1 then x else -x, z = z })
	end
	return out, wide, tall
end

function Rules.sticker(stickers: { any }, x: number, y: number, wide: number): number?
	for index = #stickers, 1, -1 do
		local one = stickers[index]
		local half = Config.STICKER * Config.SIZES[one.size] * 0.62
		if math.abs(y - one.y) < half and math.abs(x - one.x) * wide < half then
			return index
		end
	end
	return nil
end

function Rules.out(x: number, y: number): boolean
	return x < 0.02 or x > 0.98 or y < 0.03 or y > 0.97
end

return Rules
