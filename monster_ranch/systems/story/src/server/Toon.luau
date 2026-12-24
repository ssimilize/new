--[[
	Toon: what Baron Most did in Toon Meadows, put right by one player (design/wild/lands/toon.md 5). He sucked the mill small and
	all its Big went into the washing. Four ropes hold the underpants down, one for each size of a body; then they are touched, and
	their eight lights are carried to the mill, ninety seconds, as a hill.

	The story of the land (Story:Land): step 1 = looked, the mill has turned once; done.mole, .snail, .rope, .wind = the ropes, in
	any order, with or without that look; 4 = all are off; 5 = the mill is whole; 6 = the stolen one came out of a leg and along.
	Mill and washing are bodies s_mill and s_pants with a size for each player (content of Big, `mine`). Nothing here can be lost: if
	the lights fly home first, both are as before, and one does it again.

		local toon = Toon.new(shelf)          shelf = { ctx, Story, Big, Mount, Friends }
		toon:Do(player, id) -> boolean        the prompt at a place: mole, snail, rope, pants, pour
		toon:Step(player, now)                twice a second
		toon:Gone(player)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Story.Config)

local LAND = "toon"
local MILL, PANTS = "s_mill", "s_pants"
local C = Config.TOON

local Toon = {}
Toon.__index = Toon

function Toon.new(shelf: any): any
	local self = setmetatable({ shelf = shelf, players = {} }, Toon) :: any
	local Story, Big = shelf.Story, shelf.Big
	Big:RegisterKind("s", {
		Look = function(key: string, player: any?)
			local at = if key == MILL then Config.MILL elseif key == PANTS then Config.WASHING else nil
			if not at then
				return nil
			end
			local step = if player then Story:Land(player, LAND).step else 0
			return {
				natural = if key == MILL then 0 else 3,
				cap = 3,
				owner = false,
				mine = true,
				x = at.x,
				z = at.z,
				may = player ~= nil and Story:Did(player, "mama") and step < 5 and (key == MILL or step == 4),
			}
		end,
	})
	local bus = shelf.ctx.Bus
	bus:Subscribe("Big.Sized", function(player, what)
		if player and (what.key == MILL or what.key == PANTS) then
			self:_sized(player, what)
		end
	end)
	bus:Subscribe("Powers.Cast", function(player, what)
		if player and what.size >= 2 and C.WIND[what.power] then
			local S = Config.WASHING
			for _, at in { { what.x, what.z }, { what.tx or what.x, what.tz or what.z } } do
				if (at[1] - S.x) ^ 2 + (at[2] - S.z) ^ 2 <= C.STREET ^ 2 then
					self:_off(player, "wind")
					return
				end
			end
		end
	end)
	bus:Subscribe("Ring.Over", function(player, what)
		local row = player and self.players[player]
		if row and row.fight and row.fight == what.fight then
			row.fight = nil
			if what.won then
				self:_freed(player, row)
			end
		end
	end)
	return self
end

function Toon:_row(player: any): any
	local row = self.players[player]
	if not row then
		row = { at = 0, tries = 0 }
		self.players[player] = row
	end
	return row
end

function Toon:_size(player: any): number
	local key = self.shelf.Mount:Lead(player)
	return if key then self.shelf.Big:Size(key) else 0
end

function Toon:_near(player: any, at: any, reach: number): boolean
	return self.shelf.Mount:Near(player, at.x, at.z, reach)
end

-- ─── The ropes ───────────────────────────────────────────────────────────────────────

function Toon:_off(player: any, name: string): boolean
	local Story = self.shelf.Story
	if not Story:Did(player, "mama") or Story:Land(player, LAND).done[name] then
		return false
	end
	Story:Turn(player, LAND, Story:Land(player, LAND).step, name)
	local done = Story:Land(player, LAND).done
	if done.mole and done.snail and done.rope and done.wind then
		Story:Turn(player, LAND, 4)
	end
	return true
end

-- ─── The lights ──────────────────────────────────────────────────────────────────────

function Toon:_sized(player: any, what: any)
	local Story, Big = self.shelf.Story, self.shelf.Big
	if what.key ~= MILL or Story:Land(player, LAND).step >= 5 or not Story:Did(player, "mama") then
		return
	elseif what.size == 3 then
		-- From now on that is how they are; her own lights come back to her at once, the borrowed ones stay in the mill.
		Story:Turn(player, LAND, 5)
		Big:SetSize(player, MILL, 3)
		Big:SetSize(player, PANTS, 0)
		Big:GiveBack(player, PANTS)
	elseif what.size == 2 then
		Story:Turn(player, LAND, 1)
		self:_row(player).home = self.shelf.ctx:Exact() + C.TURNS
	end
end

function Toon:Do(player: any, id: string): boolean
	local Big, Mount = self.shelf.Big, self.shelf.Mount
	local lead, size = Mount:Lead(player), self:_size(player)
	if id == "mole" or id == "snail" then
		return size == 0 and self:_near(player, C.PLACES[id], C.PLACES[id].r) and self:_off(player, id)
	elseif id == "rope" then
		if size < 1 or not self:_near(player, C.PLACES.rope, C.PLACES.rope.r) then
			return false
		end
		self:_row(player).pulls = self.shelf.ctx:Exact() + C.PULL.seconds
		return true
	elseif id == "pants" then
		if not Big:SetSize(player, PANTS, 0, true) then
			return false
		elseif lead and size < 3 then
			Big:SetSize(player, lead, 3, true) -- no room in the street: then the lights circle, and she grows outside
		end
		return true
	elseif id == "pour" then
		if not lead or not self:_near(player, Config.MILL, C.POUR) then
			return false
		end
		if size > 0 then
			Big:SetSize(player, lead, 0)
		end
		for to = 3, Big:Size(MILL, player) + 1, -1 do
			if Big:SetSize(player, MILL, to, true) then
				return true
			end
		end
	end
	return false
end

-- ─── Who sat in a leg ────────────────────────────────────────────────────────────────

function Toon:_freed(player: any, row: any)
	local shelf, S = self.shelf, C.STOLEN
	local Wild = shelf.ctx:GetSystem("Wild")
	if not shelf.Story:Turn(player, LAND, 6) then
		return
	end
	if Wild and row.key then
		Wild:Give(player, S.way, { line = S.line, stuff = S.stuff }, S.size)
		Wild:Remove(row.key, "story")
		row.key = nil
	else
		shelf.Friends:Join(player, { line = S.line, stuff = S.stuff, way = S.way, start = S.size })
	end
end

function Toon:_stolen(player: any, row: any, now: number)
	local shelf, S = self.shelf, C.STOLEN
	local ctx = shelf.ctx
	local Wild, Ring = ctx:GetSystem("Wild"), ctx:GetSystem("Ring")
	if Wild and not (row.key and Wild:Get(row.key)) then
		row.key = Wild:Spawn({
			line = S.line,
			stuff = S.stuff,
			size = S.size,
			x = S.x,
			z = S.z,
			way = S.way,
			only = player.UserId,
		})
	end
	if now < row.at or row.fight or not self:_near(player, S, C.NEAR) or shelf.Mount:Busy(player) then
		return
	end
	row.at = now + Config.AGAIN
	row.fight = Ring
		and Ring:Start({ player }, {
			key = row.key,
			line = S.line,
			stuff = S.stuff,
			size = S.size,
			kind = "wild",
		})
	if not row.fight then
		row.tries += 1
		if row.tries >= Config.TRIES then
			self:_freed(player, row)
		end
	end
end

function Toon:Step(player: any, now: number)
	local shelf = self.shelf
	local row, land = self.players[player], shelf.Story:Land(player, LAND)
	if land.step == 5 then
		self:_stolen(player, self:_row(player), now)
	end
	if not row then
		return
	end
	if row.home and now >= row.home then
		row.home = nil
		if land.step < 5 then
			shelf.Big:SetSize(player, MILL, 0, true) -- it was only a look; should she be far away, they come by themselves
		end
	end
	if row.pulls then
		local at, rope = shelf.Mount:Where(player), C.PLACES.rope
		if now > row.pulls or self:_size(player) < 1 then
			row.pulls = nil
		elseif at and at.x >= rope.x + C.PULL.studs and math.abs(at.z - rope.z) < C.PULL.wide then
			row.pulls = nil
			self:_off(player, "rope")
		end
	end
end

function Toon:Gone(player: any)
	local row = self.players[player]
	local Wild = self.shelf.ctx:GetSystem("Wild")
	if row and row.key and Wild then
		Wild:Remove(row.key, "story")
	end
	self.players[player] = nil
end

return Toon
