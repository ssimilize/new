--[[
	Ahead: what she could do right now, of the rows of content/Firsts; without the kinds of play of `tasks`, those the light on her shoulder
	finds by itself in the list of open places. Her own machine hears it as session.Story.first, for shared/Pull.new, which leaves out what
	she has done already: that stands in the save of `caps`, and only she and `caps` can read it.

		local ahead = Ahead.new(ctx, Story)
		ahead:Step()          one player at a time: every second
		ahead:Of(player) -> { { id, x, z } }      the nearest first, MOST at most
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Opening = require(ReplicatedStorage.Content.Opening)

local MOST = 16
local REACH = 1000 -- studs: what is further away is for another day
local MOVED = 40 -- studs one of them has to move before it is said again

-- Only what always stands there and can be seen: the toys of the lands, seesaws, fires, baths, the rival's den. The odd ones and the chords
-- (Odd, Chords, Stowaway ..) come out when their cap hangs; before that she would be led to an empty meadow.
local STANDS = { Toon = true, Plush = true, Leap = true }
local THESE = {
	["Jelly.Bubble"] = true,
	["Folk.Camp"] = true,
	["Folk.Beaten"] = true,
	["Mount.Dipped"] = true,
}
local ROWS: { any } = {}
for _, row in Firsts.List do
	if row.built and (THESE[row.when] or STANDS[string.match(row.when, "^(%w+)%.") or ""]) then
		table.insert(ROWS, row)
	end
end

local Ahead = {}
Ahead.__index = Ahead

function Ahead.new(ctx: any, Story: any): any
	return setmetatable({ ctx = ctx, Story = Story, turn = 0 }, Ahead)
end

-- What her rows of the list ask for.
function Ahead:_has(player: any): any
	local ctx = self.ctx
	local Big, Friends, Home = ctx:GetSystem("Big"), ctx:GetSystem("Friends"), ctx:GetSystem("Home")
	local friends, winners, hearts = Friends:List(player), 0, 0
	for _, id in friends do
		local one = Friends:Get(player, id)
		winners += if one and one.memories and one.memories.fight then 1 else 0
	end
	for _, land in Lands.List do
		hearts = math.max(hearts, self.Story:Hearts(player, land.id))
	end
	local step, now = if Home then Home:Step(player) else 0, ctx:Now()
	local day = Calendar.day(now) - Calendar.day(ctx:Meta(player).created or now)
	return {
		pool = Big:Pool(player),
		friends = #friends,
		step = step,
		hearts = hearts,
		others = #ctx:Players() > 1,
		open = function(id)
			return Opening.open(id, now, { day = day, step = step, winners = winners })
		end,
	}
end

function Ahead:Of(player: any): { any }
	local Caps, at = self.ctx:GetSystem("Caps"), self.ctx:GetSystem("Mount"):Where(player)
	if not Caps or not at then
		return {}
	end
	local state, list = self:_has(player), {}
	for _, row in ROWS do
		if not Firsts.lacks(row, state) then
			local there = Caps:Place(player, row.id)
			local far = there and math.sqrt((there.x - at.x) ^ 2 + (there.z - at.z) ^ 2)
			if far and far < REACH then
				table.insert(
					list,
					{ id = row.id, x = math.round(there.x), z = math.round(there.z), far = far }
				)
			end
		end
	end
	table.sort(list, function(a, b)
		return a.far < b.far
	end)
	for i, one in list do
		one.far = nil
		if i > MOST then
			list[i] = nil
		end
	end
	return list
end

local function same(old: any, new: { any }): boolean
	if not old or #old ~= #new then
		return false
	end
	local was = {}
	for _, one in old do
		was[one.id] = one
	end
	for _, one in new do
		local before = was[one.id]
		if not before or math.abs(before.x - one.x) + math.abs(before.z - one.z) > MOVED then
			return false
		end
	end
	return true
end

function Ahead:Step()
	local players = self.ctx:Players()
	self.turn = self.turn % math.max(#players, 1) + 1
	local player = players[self.turn]
	local session = player and self.ctx:Session(player)
	if session and self.Story:Did(player, "place") then
		local list = self:Of(player)
		if not same(session.first, list) then
			session.first = list
			self.ctx:DirtySession(player, "first")
		end
	end
end

return Ahead
