--[[
	Purse: the things of the story that lights are in (kind "s" of Big): the mill and the washing of Toon, the fox's brush. Each player has
	a size of it for herself. The lights go out of one, into her hands, and into the other, before they fly home; if they do, all is as before.

		local purse = Purse.new(shelf)          shelf = { ctx, Big, Mount, Story }
		purse:Add(key, { x, z, natural, may = fn(player) -> boolean, reach? })     reach = studs from which her light gets there; else
		                                        that of Mount. She is a kitten when it goes in, so it counts from where she stood
		purse:Take(player, key) -> boolean      all its light into her hands. That is a great moment and never fails because she has just made a
		                                        flower small: what she had borrowed flies home first
		purse:Pour(player, key) -> boolean      she becomes a kitten, and all she has goes in, as large as it gets
		purse:Keep(player, from, into)          for good: `into` is a hill, `from` is empty, her own lights are hers again
]]

local Purse = {}
Purse.__index = Purse

function Purse.new(shelf: any): any
	-- hands = [player] = { [key] = true }: what she has made smaller, so its lights may still be with her
	local self =
		setmetatable({ shelf = shelf, rows = {}, hands = setmetatable({}, { __mode = "k" }) }, Purse) :: any
	shelf.ctx.Bus:Subscribe("Big.Sized", function(player, what)
		if player and string.match(what.key, "^[ts]_") then
			local mine = self.hands[player] or {}
			self.hands[player] = mine
			mine[what.key] = true
		end
	end)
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

function Purse:Take(player: any, key: string): boolean
	local Big = self.shelf.Big
	if Big:SetSize(player, key, 0, true) then
		return true
	end
	for other in self.hands[player] or {} do
		if other ~= key then
			Big:GiveBack(player, other)
		end
	end
	self.hands[player] = nil
	Big:GiveBack(player, false :: any) -- and what is left of things that are gone: a house in her pocket
	return (Big:SetSize(player, key, 0, true))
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
