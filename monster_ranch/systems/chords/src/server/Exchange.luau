--[[
	Exchange, server: way 20. The swap is one step: hers leaves the team and the guest stands in her save, in the same breath. Nobody ever
	loses anything: hers is on her list all the time, and no other system has to know that it is on a visit.

		local way = Exchange.new(env)      way:Look(now)  way:Step(now)  way:Begin(player, line)  way:Where(player, land)
		way:Did(player, deed)              something happened to her; if the guest was near, it counts
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Stuffs = require(ReplicatedStorage.Content.Stuffs)
local Config = require(ReplicatedStorage.Systems.Chords.Config)
local Rules = require(ReplicatedStorage.Systems.Chords.Exchange)

local Exchange = {}
Exchange.__index = Exchange

local WAY = Rules.WAY
local SITS = { "wave", "sit", "look", "sit", "tilt" }
local AGAIN = 25 -- seconds between two words to it to come along

function Exchange.new(env: any): any
	return setmetatable({ env = env, runs = {}, count = 0, walks = {}, next = 0 }, Exchange)
end

function Exchange:_save(player: any): any
	return self.env.ctx:Section(player)
end

function Exchange:_line(land: string, near: any): any
	return self.env.Sites:Line(WAY, land, near, {}, Rules.ROOM)
end

function Exchange:Where(player: any, land: string?): any
	local here = self.env.Mount:Where(player)
	local to = land or here and here.land
	for _, run in self.runs do
		if run.row.land == to then
			return { x = run.row.x, z = run.row.z }
		end
	end
	local line = to and self:_line(to, if here and here.land == to then here else nil)
	return line and line[1]
end

function Exchange:Look(_now: number)
	local env = self.env
	for _, player in env.ctx:Players() do
		local here = env.Mount:Where(player)
		if not here or not env.Wants(player, WAY) or self:_save(player).guest then
			continue
		end
		local taken = false
		for _, run in self.runs do
			taken = taken or run.row.land == here.land
		end
		local line = not taken and self:_line(here.land, here)
		if line and env.Near(line, here.x, here.z) < Config.NEAR and env.Unseen(line) then
			self:Begin(player, line)
		end
	end
end

function Exchange:Begin(player: any, line: any): string?
	local env = self.env
	local here, at = env.Mount:Where(player), line[1]
	local homes = Lands.ById[here.land].homes
	local wish = env.Friends:Wish(player, homes, here.land)
	local who = wish or { line = homes[1], stuff = Lands.ById[here.land].stuff }
	local now = env.ctx:Exact()
	local row = {
		land = here.land,
		x = at.x,
		z = at.z,
		r = math.atan2(-(here.x - at.x), -(here.z - at.z)),
		size = Rules.sign(env.Most(player), env.ctx:Now() // Lands.DAY),
		line = who.line,
		stuff = who.stuff,
		keys = {},
		by = {},
		lent = false,
		at = now,
	}
	for n = 1, 5 do
		local x, z, r = Rules.seat(row, n)
		local key = env.Wild:Spawn({
			line = who.line,
			stuff = who.stuff,
			size = 0,
			x = x,
			z = z,
			r = r,
			way = WAY,
			life = Config.LIFE,
		})
		row.keys[n] = key or false
		if key then
			env.Wild:Tell(key, SITS[n], Config.LIFE)
		end
	end
	self.count += 1
	local id = "e" .. self.count
	self.runs[id] = { row = row, seen = now, since = {} }
	env.ctx:Global().camps[id] = row
	env.ctx:DirtyGlobal("camps", id)
	return id
end

function Exchange:_drop(id: string)
	local env, row = self.env, self.runs[id].row
	for _, key in row.keys do
		if key then
			env.Wild:Remove(key, "over")
		end
	end
	env.Sites:Drop(WAY, row.land)
	self.runs[id] = nil
	env.ctx:Global().camps[id] = nil
	env.ctx:DirtyGlobal("camps", id)
end

-- ─── The swap ────────────────────────────────────────────────────────────────────────

function Exchange:_swap(id: string, run: any, player: any, stand: any, now: number)
	local env, row = self.env, run.row
	local _, friend = env.Friends:Of(stand.key)
	local one = env.Friends:Get(player, friend)
	env.Friends:Whistle(player, friend) -- its lights come back to her
	if not one or not env.Friends:Leave(player, friend) then
		return
	end
	local save = self:_save(player)
	save.guest = {
		id = friend,
		line = row.line,
		stuff = row.stuff,
		land = row.land,
		y = math.round(env.Land:Height(row.x, row.z)),
		back = false,
		did = {},
	}
	env.ctx:Dirty(player, "guest")
	env.ctx:RequestSave(player)
	-- Hers sits down where the guest has sat, and they are five again.
	local x, z, r = Rules.seat(row, 1)
	if row.keys[1] then
		env.Wild:Remove(row.keys[1], "joined")
	end
	local key = env.Wild:Spawn({
		line = one.line,
		stuff = one.stuff,
		coat = one.coat or nil,
		size = row.size,
		x = x,
		z = z,
		r = r,
		way = WAY,
		life = Rules.STAYS + 20,
	})
	row.keys[1] = key or false
	if key then
		env.Wild:Tell(key, "wave", Rules.STAYS + 20)
	end
	run.till, row.lent = now + Rules.STAYS, true
	env.ctx:DirtyGlobal("camps", id)
	env.ctx.Net:Fire(player, "Guest", { line = row.line, stuff = row.stuff, n = 0 })
end

function Exchange:_camp(id: string, run: any, now: number)
	local env, row = self.env, run.row
	local there = {}
	for _, stand in if run.till then {} else env.Stands(row.x, row.z, Rules.FIRE + 13) do
		local far = math.sqrt((stand.x - row.x) ^ 2 + (stand.z - row.z) ^ 2) - env.Studs(stand.size) / 2
		local player = stand.owner
		if
			far < Rules.FIRE
			and stand.size == row.size
			and env.Wants(player, WAY)
			and not self:_save(player).guest
		then
			there[player] = stand
		end
	end
	local changed = false
	for player, stand in there do
		local since = run.since[player]
		if not since or since.key ~= stand.key then
			run.since[player] = { key = stand.key, at = now }
			row.by[tostring(player.UserId)] = true
			changed = true
		elseif now - since.at >= Rules.STEADY then
			self:_swap(id, run, player, stand, now)
			break
		end
	end
	for player in run.since do
		if not there[player] then
			run.since[player] = nil
			row.by[tostring(player.UserId)] = nil
			changed = true
		end
	end
	if changed then
		env.ctx:DirtyGlobal("camps", id)
	end
end

-- ─── The guest ───────────────────────────────────────────────────────────────────────

function Exchange:Did(player: any, deed: string)
	local env, save = self.env, self:_save(player)
	local guest = save and save.guest
	local walk = self.walks[player]
	if not guest or guest.did[deed] or not walk or walk.till then
		return
	end
	local here, one = env.Mount:Where(player), env.Wild:Get(walk.row.key)
	if not here or not one or (one.x - here.x) ^ 2 + (one.z - here.z) ^ 2 > Rules.SEES ^ 2 then
		return
	end
	guest.did[deed] = true
	env.ctx:Dirty(player, "guest")
	local n = 0
	for _ in guest.did do
		n += 1
	end
	n = math.min(n, Rules.THINGS)
	local now = env.ctx:Exact()
	walk.row.did, walk.row.at = n, now
	env.ctx:DirtyGlobal("guests", "u" .. player.UserId)
	env.Wild:Tell(walk.row.key, if n < Rules.THINGS then "wow" else "dance", 2)
	walk.again = now + 2.2
	if n >= Rules.THINGS then
		walk.till = now + Rules.UNPACKS
	end
	env.ctx.Net:Fire(player, "Guest", { line = guest.line, stuff = guest.stuff, n = n })
end

function Exchange:_away(player: any)
	local walk = self.walks[player]
	self.walks[player] = nil
	if walk then
		self.env.Wild:Remove(walk.row.key, "over")
		local id = "u" .. player.UserId
		self.env.ctx:Global().guests[id] = nil
		self.env.ctx:DirtyGlobal("guests", id)
	end
end

-- A guest from an old save whose family, stuff or land is no more: another one of its land comes instead, and has seen as much.
function Exchange:_known(player: any, guest: any)
	local land = Lands.ById[guest.land] or Lands.ById[Lands.FIRST[1]]
	if Lines.ById[guest.line] and Stuffs.ById[guest.stuff] and land.id == guest.land then
		return
	end
	guest.land = land.id
	guest.stuff = if Stuffs.ById[guest.stuff] then guest.stuff else land.stuff
	if not Lines.ById[guest.line] then
		local wish = self.env.Friends:Wish(player, land.homes, land.id)
		guest.line = if wish then wish.line else land.homes[1]
	end
	self.env.ctx:Dirty(player, "guest")
end

function Exchange:_walk(player: any, guest: any, now: number)
	local env = self.env
	local here = env.Mount:Where(player)
	if not here then
		return
	end
	self:_known(player, guest)
	-- Hers is back as soon as she has called it into the team, and it has slept under the stars.
	if not guest.back and table.find(env.Friends:Team(player), guest.id) then
		guest.back = true
		env.ctx:Dirty(player, "guest")
		env.Friends:Remember(player, "night", guest.id)
	end
	local walk = self.walks[player]
	local one = walk and env.Wild:Get(walk.row.key)
	if walk and walk.till and now >= walk.till then
		if env.Friends:Full(player) then
			if not walk.told then
				env.ctx:Notify(player, "Your ranch is full of friends.")
			end
			walk.till, walk.told = now + 5, true -- it sits on its suitcase until there is room
			env.Wild:Follow(walk.row.key, player, 10)
			return
		end
		if not env.Give(player, WAY, { guest.line }, guest.land, 0) then
			walk.till = now + 30 -- it stays in her save and beside her, and tries again
			env.Wild:Follow(walk.row.key, player, 35)
			return
		end
		self:_away(player)
		self:_save(player).guest = false
		env.ctx:Dirty(player, "guest")
		env.ctx:RequestSave(player)
		return
	end
	if one and (one.x - here.x) ^ 2 + (one.z - here.z) ^ 2 > Rules.LOST ^ 2 then
		self:_away(player)
		one, walk = nil, nil
	end
	if not one then
		self:_away(player)
		local a = here.r or 0
		local key = env.Wild:Spawn({
			line = guest.line,
			stuff = guest.stuff,
			size = 0,
			x = here.x + math.sin(a) * 12,
			z = here.z + math.cos(a) * 12,
			way = WAY,
			life = 3600,
		})
		if not key then
			return
		end
		local n = 0
		for _ in guest.did do
			n += 1
		end
		walk = { row = { key = key, did = math.min(n, Rules.THINGS), at = now }, again = now }
		self.walks[player] = walk
		env.ctx:Global().guests["u" .. player.UserId] = walk.row
		env.ctx:DirtyGlobal("guests", "u" .. player.UserId)
		if n >= Rules.THINGS then
			walk.till = now + Rules.UNPACKS
		end
	end
	if now >= walk.again and not walk.till then
		walk.again = now + AGAIN
		env.Wild:Follow(walk.row.key, player, AGAIN + 5)
	end
	-- What it sees by coming along: the water, the view, a giant.
	if here.y and here.y < -1.5 then
		self:Did(player, "swim")
	elseif env.Land:Height(here.x, here.z) > (guest.y or 0) + Rules.HIGH then
		self:Did(player, "view")
	end
	local lead = env.Mount:Lead(player)
	if lead and env.Big:Size(lead) == 3 then
		self:Did(player, "giant")
	end
end

function Exchange:Gone(player: any)
	self:_away(player)
end

function Exchange:Step(now: number)
	local env = self.env
	if now < self.next then
		return
	end
	self.next = now + 0.4
	for id, run in table.clone(self.runs) do
		local row = run.row
		if #env.Mount:Within(row.x, row.z, Config.GONE) > 0 then
			run.seen = now
		end
		if now - run.seen > Config.WAITS or run.till and now > run.till then
			self:_drop(id)
		else
			self:_camp(id, run, now)
		end
	end
	for _, player in env.ctx:Players() do
		local save = self:_save(player)
		if save and save.guest then
			self:_walk(player, save.guest, now)
		end
	end
end

return Exchange
