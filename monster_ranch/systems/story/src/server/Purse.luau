--[[
	Purse: the things of the story that lights are in (kind "s" of Big): the mill and the washing of Toon, the fox's brush. Each player has
	a size of it for herself. The lights go out of one, into her hands, and into the other, before they fly home; if they do, all is as before.

		local purse = Purse.new(shelf)          shelf = { ctx, Big, Mount, Story }
		purse:Add(key, { x, z, natural, may = fn(player) -> boolean, reach? })     reach = studs from which her light gets there; else
		                                        that of Mount. She is a kitten when it goes in, so it counts from where she stood
		purse:Pour(player, key) -> boolean      she becomes a kitten, and all she has goes in, as large as it gets
		purse:Keep(player, from, into)          for good: `into` is a hill, `from` is empty, her own lights are hers again
]]

local Purse = {}
Purse.__index = Purse

function Purse.new(shelf: any): any
	local self = setmetatable({ shelf = shelf, rows = {} }, Purse) :: any
	shelf.Big:RegisterKind("s", {
		Look = function(key: string, player: any?)
			local row = self.rows[key]
			return row
				and {
					natural = row.natural,
					cap = 3,
					owner = false,
					mine = true,
					x = row.x,
					z = row.z,
					reach = row.reach,
					may = player ~= nil and shelf.Story:Did(player, "mama") and row.may(player),
				}
		end,
	})
	return self
end

function Purse:Add(key: string, row: any)
	assert(not self.rows[key], "twice: " .. key)
	self.rows[key] = row
end

function Purse:Pour(player: any, key: string): boolean
	local Big, lead = self.shelf.Big, self.shelf.Mount:Lead(player)
	if not lead then
		return false
	end
	if Big:Size(lead) > 0 then
		Big:SetSize(player, lead, 0)
	end
	for to = 3, Big:Size(key, player) + 1, -1 do
		if Big:SetSize(player, key, to, true) then
			return true
		end
	end
	return false
end

function Purse:Keep(player: any, from: string, into: string)
	local Big = self.shelf.Big
	Big:SetSize(player, into, 3)
	Big:SetSize(player, from, 0)
	Big:GiveBack(player, from)
end

return Purse
