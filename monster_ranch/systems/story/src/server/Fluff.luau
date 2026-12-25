--[[
	Fluff: what Baron Most did in the Fluff Field, put right by one player (design/wild/lands/fluff.md 6). He wanted something soft to
	sleep on and took the Big out of the whole cloud flock: twelve sheep as small as snowflakes, blown into the fur of the cat.

		The story of the land (Story:Land): done.ruff, .back, .hip, .tail = these three lambs are in the pen again; 1 = all twelve;
		2 = the one who sleeps on the bag has rolled over onto a softer pillow; 3 = the lights are out of the bag; 4 = counted.
		Nothing can be lost: lambs she carries when she leaves the land are in the fur again, and her phone hears it (session.lambs). Nobody wakes up in here, so nobody says no
		loudly: a wrong body gets no answer at all.

		local fluff = Fluff.new(shelf)          shelf = { ctx, Story, Big, Mount, Friends }
		fluff:Do(player, id) -> boolean         ruff, back, hip, tail, pen, pillow, bag, count
		fluff:Carries(player) -> spot | nil     fluff:Step(player, now)       fluff:Gone(player)
	Session   lambs = the spot these three on her back are from
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Story.Config)

local LAND = "fluff"
local C = Config.FLUFF

local Fluff = {}
Fluff.__index = Fluff

function Fluff.new(shelf: any): any
	return setmetatable({ shelf = shelf }, Fluff)
end

function Fluff:_is(player: any, place: string, size: number?): boolean
	local at, Mount = C.PLACES[place], self.shelf.Mount
	local lead = Mount:Lead(player)
	if not lead or size and self.shelf.Big:Size(lead) ~= size then
		return false
	end
	return Mount:Near(player, at.x, at.z, at.r)
end

function Fluff:Carries(player: any): string?
	return self.shelf.ctx:Session(player).lambs
end

function Fluff:_carry(player: any, spot: string?)
	local ctx = self.shelf.ctx
	ctx:Session(player).lambs = spot
	ctx:DirtySession(player, "lambs")
end

function Fluff:Do(player: any, id: string): boolean
	local Story = self.shelf.Story
	local land = Story:Land(player, LAND)
	if C.SPOTS[id] then
		-- Three fit on her back, and only a kitten finds them.
		if land.done[id] or self:Carries(player) or not self:_is(player, id, 0) then
			return false
		end
		self:_carry(player, id)
		return true
	elseif id == "pen" then
		local three = self:Carries(player)
		if not three or not self:_is(player, "pen") then
			return false
		end
		self:_carry(player, nil)
		Story:Turn(player, LAND, land.step, three)
		local done = Story:Land(player, LAND).done
		for spot in C.SPOTS do
			if not done[spot] then
				return true
			end
		end
		Story:Turn(player, LAND, 1)
		return true
	elseif id == "pillow" then
		return land.step == 1 and self:_is(player, "bag", 2) and Story:Turn(player, LAND, 2)
	elseif id == "bag" then
		return land.step == 2 and self:_is(player, "bag", 0) and Story:Turn(player, LAND, 3)
	elseif id == "count" then
		return land.step == 3 and self:_is(player, "pen") and Story:Turn(player, LAND, 4)
	end
	return false
end

function Fluff:Step(player: any, _now: number)
	if self:Carries(player) then
		local at = self.shelf.Mount:Where(player)
		if at and at.land ~= LAND then
			self:_carry(player, nil)
		end
	end
end

function Fluff:Gone(_player: any) end

return Fluff
