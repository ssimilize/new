--[[
	Jelly: what Baron Most did in Jelly Lagoon, put right by one player (design/wild/lands/jelly.md 6). He wanted to take the sea home, and
	it did not fit into his bag. So Whale Bay is in a bathtub now, small as a kitten, and all the Big of the sea is in the bath duck: she
	is as tall as a hill, stuck in the strait, and very pleased. The bay is dry, the whale lies in it and sighs, and in its floor is a
	plug hole. In whatever order one likes: the cherry into the hole (a kitten falls through and is spat out, a horse rattles, a house
	fits, a hill lies on it like a hat); the tub onto her back and to the hole, without galloping, or the sea slops over; up onto the hat
	of the duck, and then she can be made small: eight lights, just as many as a tub needs that is a sea again. If the hole is still
	open, the sea runs out, gurgles, and is back in its tub: nothing is lost.

		The story of the land: done.hat, .plug, .tub; 1 = the bay is full.

		local jelly = Jelly.new(shelf)              shelf = { ctx, Story, Big, Mount, Purse }
		jelly:Do(player, id) -> boolean             hat, tub, pour
		jelly:Step(player, now)                     twice a second: does the sea slop over, is she at the hole
	Event Sea { what, n }: "held" (the tub is on her back), "slop" (a wave went over, the n-th), "spilt" (it is back on the bank), "down" (it
	stands at the hole), "drain" (the hole was open)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Rules = require(ReplicatedStorage.Systems.Story.Rules)

local LAND = "jelly"
local DUCK, PLUG, TUB = "s_duck", "s_plug", "s_tub"
local C = Config.JELLY

local Jelly = {}
Jelly.__index = Jelly

function Jelly.new(shelf: any): any
	local self = setmetatable({ shelf = shelf, players = {}, drains = {} }, Jelly) :: any
	local function may(name: string?, open: string?): (any) -> boolean
		return function(player: any): boolean
			local land = shelf.Story:Land(player, LAND)
			return land.step == 0 and (not name or land.done[name] == true) and not (open and land.done[open])
		end
	end
	shelf.Purse:Add(DUCK, { x = C.DUCK.x, z = C.DUCK.z, natural = 3, may = may("hat") })
	shelf.Purse:Add(PLUG, { x = C.HOLE.x, z = C.HOLE.z, natural = 0, may = may(nil, "plug") })
	shelf.Purse:Add(TUB, { x = C.HOLE.x, z = C.HOLE.z, natural = 0, may = may("tub") })
	shelf.ctx.Bus:Subscribe("Big.Sized", function(player, what)
		if not player or shelf.Story:Land(player, LAND).step > 0 then
			return
		elseif what.key == PLUG and what.size == 2 and not shelf.Story:Land(player, LAND).done.plug then
			-- It fits: her lights come out of it again, and from now on it is that large by itself.
			shelf.Big:SetSize(player, PLUG, 0, true)
			shelf.Story:Turn(player, LAND, 0, "plug")
			shelf.Big:SetSize(player, PLUG, 2)
		elseif what.key == TUB and what.size == 3 then
			if shelf.Story:Land(player, LAND).done.plug then
				shelf.Story:Turn(player, LAND, 1)
				shelf.Purse:Keep(player, DUCK, TUB)
			else
				self.drains[player] = shelf.ctx:Exact() + C.DRAINS
				self:_tell(player, "drain")
			end
		end
	end)
	return self
end

function Jelly:_tell(player: any, what: string, n: number?)
	self.shelf.ctx.Net:Fire(player, "Sea", { what = what, n = n or 0 })
end

function Jelly:Do(player: any, id: string): boolean
	local shelf = self.shelf
	local Story, Mount = shelf.Story, shelf.Mount
	local land = Story:Land(player, LAND)
	local function near(at: any): boolean
		return Mount:Near(player, at.x, at.z, at.r)
	end
	if land.step > 0 then
		return false
	elseif id == "hat" then
		local at = Mount:Where(player)
		return near(C.HAT)
			and ((at.y or 0) > C.HAT.least or shelf.Big:Size(Mount:Lead(player) or "") == 3) -- a hill just bows down to it
			and shelf.Big:Size(DUCK, player) == 3
			and Story:Turn(player, LAND, 0, "hat") ~= false
	elseif id == "tub" then
		if land.done.tub or self.players[player] and self.players[player].slops or not near(C.TUB) then
			return false
		end
		local at = Mount:Where(player)
		self.players[player] = { slops = 0, at = { x = at.x, z = at.z }, last = shelf.ctx:Exact() }
		self:_tell(player, "held")
		return true
	elseif id == "pour" then
		return land.done.tub == true and near(C.HOLE) and shelf.Purse:Pour(player, TUB)
	end
	return false
end

function Jelly:Step(player: any, now: number)
	local shelf = self.shelf
	if self.drains[player] and now >= self.drains[player] then
		self.drains[player] = nil
		if shelf.Story:Land(player, LAND).step == 0 then
			shelf.Big:SetSize(player, TUB, 0, true)
		end
	end
	local row = self.players[player]
	if not row then
		return
	end
	local at = shelf.Mount:Where(player)
	if not at or at.land ~= LAND then
		self.players[player] = nil
		self:_tell(player, "spilt")
		return
	end
	local from = row.at
	local far = math.sqrt((at.x - from.x) ^ 2 + (at.z - from.z) ^ 2)
	local fast = far / math.max(now - row.last, 0.1)
	row.at, row.last = { x = at.x, z = at.z }, now
	if fast > C.SPILL then
		row.slops += 1
		if row.slops >= C.SLOPS then
			self.players[player] = nil
			self:_tell(player, "spilt")
			return
		end
		self:_tell(player, "slop", row.slops)
	end
	if Rules.passes(from, row.at, C.HOLE, C.HOLE.r - 8) then
		self.players[player] = nil
		shelf.Story:Turn(player, LAND, 0, "tub")
		self:_tell(player, "down")
	end
end

function Jelly:Gone(player: any)
	self.players[player], self.drains[player] = nil, nil
end

return Jelly
