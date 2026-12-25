--[[
	Ahead: what she could do right now, of the rows of content/Firsts; without the kinds of play of `tasks`, those the light on her shoulder
	finds by itself in the list of open places. Her own machine hears it as session.Story.first, for shared/Pull.new, which leaves out what
	she has done already: that stands in the save of `caps`, and only she and `caps` can read it.
	What lies in another land comes last and says so (away = true): the nearest two of the same rows, the Hill that wakes next when she has
	never helped it ("hill <key>"), where the nearest of FAMILIES play that do not live with her ("wild <line>"), and the nearest PAGES whose
	family she knows, but not in this stuff: that page of her book is empty ("page <line>_<stuff>"). More than one, because she may not want
	the first: shown three times, the light goes on to the next.

		local ahead = Ahead.new(ctx, Story)
		ahead:Step()          one player at a time: every second
		ahead:Of(player) -> { { id, x, z, away } }      the nearest first, MOST at most, and after them AWAY of what is further away
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Opening = require(ReplicatedStorage.Content.Opening)

local MOST = 16
local AWAY = 2 -- so many of the rows that lie further away than REACH
local REACH = 1000 -- studs
local MOVED = 40 -- studs one of them has to move before it is said again
local LOOKS = 10 -- seconds one look round all the lands is good for
local ROUND = 3400 -- studs: from anywhere to anywhere in the lands that are open
local FAMILIES, PAGES = 2, 3
local WAKES = 600 -- seconds: a Hill that sleeps longer than that is a walk for nothing

-- Only what always stands there and can be seen: the toys of the lands, seesaws, fires, baths, the rival, the lawns, and the ranch of
-- somebody who is here. The odd ones and the chords
-- (Odd, Chords, Stowaway ..) come out when their cap hangs; before that she would be led to an empty meadow.
local STANDS = { Toon = true, Plush = true, Leap = true, Plays = true }
local THESE = {
	["Jelly.Bubble"] = true,
	["Folk.Camp"] = true,
	["Folk.Beaten"] = true,
	["Mount.Dipped"] = true,
	["Home.Visited"] = true,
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
	return setmetatable(
		{ ctx = ctx, Story = Story, turn = 0, others = setmetatable({}, { __mode = "k" }) },
		Ahead
	)
end

-- What her rows of the list ask for.
function Ahead:_has(player: any): any
	local ctx = self.ctx
	local Lights, Friends, Home = ctx:GetSystem("Big"), ctx:GetSystem("Friends"), ctx:GetSystem("Home")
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
		pool = Lights:Pool(player),
		friends = #friends,
		step = step,
		hearts = hearts,
		others = #ctx:Players() > 1,
		open = function(id)
			return Opening.open(id, now, { day = day, step = step, winners = winners })
		end,
	}
end

-- The Hill that gets up next, and a family she has never met: not rows of the list, there is always another one.
function Ahead:_others(player: any, at: any, pool: number): { any }
	local ctx, now = self.ctx, self.ctx:Now()
	local old = self.others[player]
	if old and now - old.at < LOOKS then
		return old.list
	end
	local list = {}
	local Hills, Wild, Friends = ctx:GetSystem("Hills"), ctx:GetSystem("Wild"), ctx:GetSystem("Friends")
	local next = Hills and Hills:Next()
	local key = next
		and next.at - now < WAKES
		and Lands.open(next.land)
		and "g_" .. next.land .. "_" .. next.hill
	if key and not Hills:Knows(player, key) then
		local row = (require(ReplicatedStorage.Systems.Hills.Config) :: any).ByKey[key]
		table.insert(list, { id = "hill " .. key, x = math.round(row.x), z = math.round(row.z), away = true })
	end
	local has: { [string]: boolean }, said: { [string]: boolean } = {}, {}
	local families, pages = 0, 0
	local function add(id: string, row: any): number
		if said[id] then
			return 0
		end
		said[id] = true
		table.insert(list, { id = id, x = math.round(row.x), z = math.round(row.z), away = true })
		return 1
	end
	for _, row in if Wild and Friends.Has then Wild:Near(at.x, at.z, ROUND) else {} do -- the nearest first
		if families >= FAMILIES and pages >= PAGES then
			break
		elseif
			not row.only
			and not row.way
			and Big.cost(row.size) <= pool
			and not (Wild.Waits and Wild:Waits(player, row.key)) -- it lies under a blanket for her
		then
			if has[row.line] == nil then
				has[row.line] = Friends:Has(player, row.line)
			end
			if not has[row.line] then
				if families < FAMILIES then
					families += add("wild " .. row.line, row)
				end
			elseif pages < PAGES and not Friends:HasPage(player, row.line, row.stuff) then
				pages += add("page " .. row.line .. "_" .. row.stuff, row)
			end
		end
	end
	self.others[player] = { at = now, list = list }
	return list
end

-- He walks his road all day long: the light leads to him, not to his empty den.
function Ahead:_rival(at: any): any
	local Folk = self.ctx:GetSystem("Folk")
	local best, least = nil, math.huge
	for who, one in if Folk then (require(ReplicatedStorage.Systems.Folk.Cast) :: any).Muchlings else {} do
		local x, z = Folk:Where(who)
		local far = x and Lands.open(one.land) and (x - at.x) ^ 2 + (z - at.z) ^ 2 or math.huge
		if far < least then
			best, least = { x = x, z = z }, far
		end
	end
	return best
end

function Ahead:Of(player: any): { any }
	local Caps, at = self.ctx:GetSystem("Caps"), self.ctx:GetSystem("Mount"):Where(player)
	if not Caps or not at then
		return {}
	end
	local state, list = self:_has(player), {}
	for _, row in ROWS do
		if not Firsts.lacks(row, state) then
			local there = if row.when == "Folk.Beaten" then self:_rival(at) else Caps:Place(player, row.id)
			local far = there and math.sqrt((there.x - at.x) ^ 2 + (there.z - at.z) ^ 2)
			if far then
				table.insert(list, {
					id = row.id,
					x = math.round(there.x),
					z = math.round(there.z),
					far = far,
					away = if far > REACH then true else nil,
				})
			end
		end
	end
	table.sort(list, function(a, b)
		return a.far < b.far
	end)
	local best, near, away = {}, 0, 0
	for _, one in list do
		one.far = nil
		if one.away then
			away += 1
		else
			near += 1
		end
		if if one.away then away <= AWAY else near <= MOST then
			table.insert(best, one)
		end
	end
	for _, one in self:_others(player, at, state.pool) do
		table.insert(best, one)
	end
	return best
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
