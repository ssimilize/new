--[[
	Pour: the sentence of the game, by minute six (design/wild/NUMBERS.md 21.11). Her first new friend stands beside her, and all the
	light she has goes into it: it is a house, and Big Mama, who was one a second ago, lands as a kitten on its head. Whoever is
	large is whoever she wants to be large.

		local pour = Pour.new(shelf)         shelf = { ctx, Big, Friends, Mount, Story, Save }
		pour:Open(player)                    the one on the bridge has just come along. Without this moment nothing begins: a friend
		                                     from elsewhere, an old save, a scene or a spec never see her light go by itself
		pour:Do(player) -> boolean           out of her lead into the other one, and she rides that one now. Once in a life
		pour:Sized(player, key, size)        the light leaves the friend (she wants it back, or it has not lived enough and sinks
		                                     back): she stays on it, for a tap on a size does what its picture shows and nothing else
		pour:Step(player, now)               and when she has changed no size for CALM seconds, Mama takes her up again
		pour:Came(player)                    she had left in the middle
	Save   poured = nil | { old, new } while the new one leads | true        Session   pour = true from Open until it is done, or she is
	                                                                         through her first mouse hole
	Nothing waits for it: without it her evening goes on just the same.
]]

local Pour = {}
Pour.__index = Pour

local HOUSE = 2
local CALM = 9

function Pour.new(shelf: any): any
	return setmetatable({ shelf = shelf, up = {}, calm = {} }, Pour)
end

function Pour:_order(player: any, first: string, second: string): boolean
	local Friends = self.shelf.Friends
	local ids = { first, second }
	for _, id in Friends:Team(player) do
		if id ~= first and id ~= second then
			table.insert(ids, id)
		end
	end
	return Friends:Order(player, ids)
end

function Pour:_said(player: any, what: any)
	self.shelf.ctx:Section(player).poured = what
	self.shelf.ctx:Dirty(player, "poured")
end

function Pour:_open(player: any, on: boolean)
	local ctx = self.shelf.ctx
	ctx:Session(player).pour = on
	ctx:DirtySession(player, "pour")
end

function Pour:Open(player: any)
	if not self.shelf.ctx:Section(player).poured then
		self:_open(player, true)
	end
end

function Pour:Do(player: any): boolean
	local shelf = self.shelf
	local Big, Friends = shelf.Big, shelf.Friends
	local save, team = shelf.ctx:Section(player), Friends:Team(player)
	if
		save.poured
		or not shelf.ctx:Session(player).pour
		or shelf.Story:Did(player, "hole")
		or not Friends.Order
		or #team < 2
		or shelf.Mount:Busy(player)
		or Big:Pool(player) < 3
	then
		return false
	end
	local old, new = team[1], team[2]
	local before = Big:Size(Friends:Key(player, old))
	Big:SetSize(player, Friends:Key(player, old), 0)
	if not self:_order(player, new, old) then
		Big:SetSize(player, Friends:Key(player, old), before)
		return false
	end
	Big:SetSize(player, Friends:Key(player, new), HOUSE)
	self.up[player] = Friends:Key(player, new)
	self:_said(player, { old = old, new = new })
	self:_open(player, false)
	return true
end

-- Mama leads again, unless the player has said herself who leads.
function Pour:_back(player: any)
	local Friends, pair = self.shelf.Friends, self.shelf.ctx:Section(player).poured
	if type(pair) ~= "table" then
		return
	end
	local team = Friends:Team(player)
	if team[1] == pair.new and table.find(team, pair.old) then
		self:_order(player, pair.old, pair.new)
	end
	self:_said(player, true)
end

function Pour:Sized(player: any, key: string, size: number)
	if self.calm[player] or self.up[player] == key and size < HOUSE then
		self.up[player], self.calm[player] = nil, self.shelf.ctx:Exact() + CALM
	end
end

function Pour:Step(player: any, now: number)
	local at = self.calm[player]
	if at and now >= at and not self.shelf.Mount:Busy(player) then
		self.calm[player] = nil
		self:_back(player)
	end
end

function Pour:Came(player: any)
	self:_back(player)
end

function Pour:Gone(player: any)
	self.up[player], self.calm[player] = nil, nil
end

return Pour
