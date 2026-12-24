--[[
	Prints: nine footprints of somebody who became smaller from land to land. A footprint lies there for everybody; it is found by who
	has eight hearts of its land. Into the first one she only has to step. The others want the right body in the right place
	(Config.PRINTS): one after the other, or all at once, and then a stand stays down for a while after she has left it, so that one
	player can do it with three bodies, and with friends beside her it is quicker.

		local prints = Prints.new(shelf)          shelf = { ctx, Story, Big, Mount, Friends, Land }
		prints:Step(player)                       twice a second: where she stands counts, nobody presses anything
		prints:Gone(player)
	Event Tread { land, down = { [stand] = true } }   what is pressed for her now
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Rules = require(ReplicatedStorage.Systems.Story.Rules)

local Prints = {}
Prints.__index = Prints

function Prints.new(shelf: any): any
	return setmetatable({ shelf = shelf, down = {} }, Prints)
end

function Prints:_found(player: any, land: string)
	local ctx = self.shelf.ctx
	ctx:Section(player).prints[land] = true
	ctx:Dirty(player, "prints", land)
	self.shelf.Friends:Remember(player, "print")
	ctx.Bus:Publish("Print", player, { land = land })
end

function Prints:_tell(player: any, land: string, row: any?)
	local down = {}
	for i in if row then row.at else {} do
		down[tostring(i)] = true
	end
	self.shelf.ctx.Net:Fire(player, "Tread", { land = land, down = down })
end

function Prints:_treads(player: any, at: any, size: number)
	local rule, now = Config.PRINTS[at.land], self.shelf.ctx:Exact()
	local row = self.down[player]
	if row and row.land ~= at.land then
		self:_tell(player, row.land, nil)
		row = nil
	end
	local new = row == nil
	row = row or { land = at.land, at = {}, count = 0 }
	self.down[player] = row
	local changed = false
	-- What was left long ago comes up again.
	if rule.holds then
		for i, since in row.at do
			if now - since > rule.holds then
				row.at[i] = nil
				row.count -= 1
				changed = true
			end
		end
	end
	local on = Rules.stand(rule.stands, at.x, at.z, size)
	if on and row.at[on] then
		row.at[on] = now
	elseif on and (rule.holds or on == row.count + 1) then
		row.at[on] = now
		row.count += 1
		changed = true
	elseif on then -- the wrong one: from the beginning, and if it is the first, that counts already
		changed = changed or on == 1 or row.count > 0
		row.at = if on == 1 then { now } else {}
		row.count = if on == 1 then 1 else 0
	end
	if changed or new then
		self:_tell(player, at.land, row)
	end
	if row.count == #rule.stands then
		self.down[player] = nil
		self:_found(player, at.land)
	end
end

function Prints:Step(player: any)
	local shelf = self.shelf
	local at, save = shelf.Mount:Where(player), shelf.ctx:Section(player)
	local land = at and at.land
	if not land or save.prints[land] or shelf.Story:Hearts(player, land) < Config.PRINT then
		return
	end
	local key = shelf.Mount:Lead(player)
	if not key then
		return
	end
	local size = shelf.Big:Size(key)
	if Config.PRINTS[land] then
		self:_treads(player, at, size)
		return
	end
	local spot = shelf.Land:Spots(land, "print")[1]
	if spot and Rules.fits(size, spot.r) then
		local reach = math.max(Config.PRINT_LEAST, spot.r * 0.7)
		if (at.x - spot.x) ^ 2 + (at.z - spot.z) ^ 2 <= reach * reach then
			self:_found(player, land)
		end
	end
end

function Prints:Gone(player: any)
	self.down[player] = nil
end

return Prints
