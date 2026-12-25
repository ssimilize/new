--[[
	Day: what work does with the hours, one work a place each time (shared/Tables counts, content/Works says what comes out).

		Save      places = { [place] = { id, size, since, work = 0..1, done = size | nil, on = slot | nil, joined = game day of the last
		          round that gave something, helps = hours rounds have taken off this one } }
		          played = { [place] = game day of the last round there that gave something }: whoever is shown there, again and again
		          left = { [place] = size }     finished, and nobody works there any more: it lies there until she fetches it or shows somebody
		          crate = { fruit, flour, bale, stone }     line = { [work id] = uses }     at = unix it was counted
		          soon = the very first small one is still to come: it is ready after SOON seconds, while she is still looking
		          first = the very first great one is still to come, and it is there whenever she comes back
		Session   lamp = hours, speed = { [place] = n } of those who are at it now: with the save enough to count along (Tables.later)
		          morning = false | { works = { { place, size } }, short }     what was finished while she was away, until she has seen it
		Global    lines = { [u<id>] = { [work id] = uses } }     what hangs on the washing line
		          heaps = { [u<id>] = { [good] = 0..5, ["left_" .. place] = size } }     how full the crates are, and what `left` is
		          crews = { [u<id>] = { [place] = { id, line, stuff, coat, hat, size, away?, done?, on? } } }

		Day.new(ctx, systems) -> day
		day:Count(player, away?)       counts until now with who was at it; what is finished is put where it belongs
		day:Again(player)              somebody came, left, moved, grew or stays here instead of walking along: counts, then looks again who works and how quickly
		day:Show(player, place, id)    from now on it is she            day:Rest(player, place)
		day:Tonight(player, place, size) -> ok, why     whoever works there, from the lantern, also when it walks with her now
		day:Round(player, place) -> "done" | "hour" | false       a round was played with her
		day:Take(player) -> { { id, uses } }          all small ones that find a free peg
		day:Sized(player, place, size), day:Stands(player)       her size has changed; pieces of the home have
		day:Works(player, place) -> boolean          day.Fresh = fn(player, work id): something great has just been finished

	A great one is a piece of the home (`made_<work>`): her lights are poured into it in one step, and she sleeps on it as a kitten. When it
	is made small, put away or used up the lights are free again: she gets up, as large as she was, and goes on. No room for it, or no
	light: she sits beside it and it is tried again. There is one of each kind: a second one makes the first one grow again.
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)
local HomeRules = require(replicated.Systems.Home.Rules)
local Lines = require(replicated.Content.Lines)
local Powers = require(replicated.Content.Powers)
local Big = require(replicated.Content.Big)
local Works = require(replicated.Content.Works)
local Rounds = require(replicated.Systems.Work.Rounds)
local Tables = require(replicated.Systems.Work.Tables)

local Day = {}
Day.__index = Day

local HEAP = 60 -- armfuls: such a crate looks full, also when there is no end to it (stones)
local SOON = 20 -- seconds
local MORNINGS = 3 -- so often it takes its time
local TRICK = 2 -- notes for the one the place is made for

local function same(a: any, b: any): boolean
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for key, value in a do
		if not same(value, b[key]) then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

local powers: { [string]: string } = {} -- [place] = power
for _, power in Powers.List do
	powers[power.work] = power.id
end

function Day.new(ctx: any, systems: any): any
	return setmetatable({
		ctx = ctx,
		Home = systems.Home,
		Friends = systems.Friends,
		Big = systems.Big,
		Land = systems.Land, -- may be missing
		now = {}, -- [player] = { [place] = speed } since `at`
		along = {}, -- [player] = { [friend] = true }: who walked with her until now
	}, Day)
end

function Day:_spots(player: any): { [string]: any }
	local list = {}
	for _, piece in self.Home:Pieces(player) do
		local place = string.match(piece.recipe, "^work_(%l+)$")
		if place then
			list[place] = { x = piece.x, z = piece.z }
		end
	end
	return list
end

-- Who is at it and how quickly. all = also those who walk in the team: so it is while the player is away.
-- What the sky does over this ranch, wherever it lies now.
function Day:_weather(player: any): string?
	local x, z = nil, nil
	if self.Land and self.Land.WeatherAt then
		x, z = self.Home:Spot(player, 0, 0)
	end
	return if x then self.Land:WeatherAt(x, z) else nil
end

function Day:_speeds(player: any, all: boolean): { [string]: number }
	local save = self.ctx:Section(player)
	local spots, team = self:_spots(player), if all then {} else self.Friends:Team(player)
	local list = {}
	for place, row in save.places do
		if spots[place] and self.Friends:Get(player, row.id) and not table.find(team, row.id) then
			table.insert(list, { place = place, since = row.since })
		end
	end
	table.sort(list, function(a, b)
		return if a.since ~= b.since then a.since < b.since else a.place < b.place
	end)
	local crew, speeds = {}, {}
	for index, one in list do
		if index <= HomeConfig.STEPS[self.Home:Step(player)].places then
			crew[one.place] = true
		end
	end
	local times = Tables.helped(crew, spots)
	local weather = if all then nil else self:_weather(player) -- while she was away it was as it was
	for place in crew do
		local monster = self.Friends:Get(player, save.places[place].id)
		local line = Lines.ById[monster.line] -- nil: a family an update took out; she works on as anybody
		local notes = if line and line.trick == powers[place] then TRICK else 0
		if weather and weather == Tables.WEATHER[place] then
			notes += 1
		end
		local boost = if not all and self.Boost then self.Boost(player, place) else 1
		speeds[place] = Tables.speed(notes, times[place]) * boost
	end
	return speeds
end

function Day:_lamp(player: any): number
	return HomeConfig.STEPS[self.Home:Step(player)].hours
end

-- ─── The great ones ──────────────────────────────────────────────────────────────────

function Day:_key(player: any, id: string): string
	return self.Friends:Key(player, id)
end

-- Her lights go into what she has made. false = not now.
function Day:_pour(player: any, place: string, row: any): boolean
	local Home, Big = self.Home, self.Big
	local recipe = "made_" .. Works.At[place][row.done].id
	local slot = Home:Find(player, recipe)
	if not slot then
		local _, stand = Home:Find(player, "work_" .. place)
		if not stand then
			return false
		end
		-- Where it has room as large as it will be, not only as the kitten it starts as.
		local x, z =
			HomeRules.near(Home:Pieces(player), Home:Step(player), recipe, stand.x, stand.z, row.done)
		slot = x and Home:Add(player, recipe, x, z, stand.turn)
		if not slot then
			return false
		end
	end
	local key, her = HomeRules.key(player.UserId, slot), self:_key(player, row.id)
	if Big:Size(key) >= row.done then
		row.on = slot
		self:_fresh(player, place, row)
		return true
	end
	local ok = table.find(self.Friends:Team(player), row.id) == nil
		and Big:Size(her) > 0
		and Big:Pour(player, her, key, row.done)
	if ok then
		Big:SetSize(player, her, 0) -- also when there was light to spare: she sleeps as a kitten
	end
	if ok or Big:SetSize(player, key, row.done) then
		row.on = slot
		self:_fresh(player, place, row)
		return true
	end
	return false
end

-- A new one of its kind stands in the yard, or the old one is whole again.
function Day:_fresh(player: any, place: string, row: any)
	if self.Fresh then
		self.Fresh(player, Works.At[place][row.done].id)
	end
end

-- As large as she was when she last worked, or as large as there is light for. She may be out with her player: then she is his affair.
function Day:_rise(player: any, place: string)
	local save = self.ctx:Section(player)
	local row = save.places[place]
	if table.find(self.Friends:Team(player), row.id) then
		return
	end
	local key = self:_key(player, row.id)
	for size = row.size, self.Big:Size(key) + 1, -1 do
		if self.Big:SetSize(player, key, size) then
			break
		end
	end
	Tables.resize(save, place, self.Big:Size(key)) -- nobody works as a hill without the lights of one
end

function Day:_walks(player: any)
	local along = {}
	for _, id in self.Friends:Team(player) do
		along[id] = true
	end
	self.along[player] = along
end

-- Whoever has been along until now and stays here from now on: as large as it was at its place, with the lights of the home.
function Day:_home(player: any)
	local was = self.along[player] or {}
	self:_walks(player)
	for place, row in self.ctx:Section(player).places do
		if was[row.id] and not self.along[player][row.id] and not row.on then
			self:_rise(player, place)
		end
	end
end

function Day:_great(player: any): boolean
	local any = false
	for place, row in self.ctx:Section(player).places do
		if row.done and row.done >= 2 and not row.on then
			any = self:_pour(player, place, row) or any
		end
	end
	return any
end

function Day:Stands(player: any)
	if not self.now[player] or self.busy then
		return -- the home is only just being put up again
	end
	local save, pieces = self.ctx:Section(player), self.Home:Pieces(player)
	local woke = {}
	for place, row in save.places do
		if row.on and row.done then
			local piece = pieces[row.on]
			if not piece or piece.size < row.done then
				table.insert(woke, place)
			end
		end
	end
	if #woke > 0 then
		self:Count(player)
		for _, place in woke do
			save.places[place].on = nil
			Tables.wake(save, place)
			self:_rise(player, place)
		end
	end
	self:Again(player)
end

-- ─── Counting ────────────────────────────────────────────────────────────────────────

function Day:Count(player: any, away: boolean?)
	local ctx = self.ctx
	local save, now = ctx:Section(player), ctx:Now()
	local speeds = if away then self:_speeds(player, true) else self.now[player] or {}
	local state = { lamp = self:_lamp(player), places = {}, crate = save.crate, first = save.first or nil }
	for place, speed in speeds do
		local row = save.places[place]
		if row then
			state.places[place] = { size = row.size, work = row.work, done = row.done, speed = speed }
		end
	end
	if save.at > 0 then
		Tables.run(state, (now - save.at) / 3600)
	end
	save.at, save.first = now, state.first == true
	for place, row in state.places do
		save.places[place].work = math.round(row.work * 1e5) / 1e5
		save.places[place].done = row.done
	end
	for good, n in save.crate do
		save.crate[good] = math.round(n * 1000) / 1000
	end
end

function Day:_tell(player: any)
	local ctx = self.ctx
	local save, session = ctx:Section(player), ctx:Session(player)
	session.lamp, session.speed = self:_lamp(player), self.now[player]
	for _, key in { "places", "crate", "at", "first", "soon" } do
		ctx:Dirty(player, key)
	end
	ctx:DirtySession(player)
	local team, list = self.Friends:Team(player), {}
	for place, row in save.places do
		local monster = self.Friends:Get(player, row.id)
		if monster then
			list[place] = {
				id = row.id,
				line = monster.line,
				stuff = monster.stuff,
				coat = monster.coat,
				hat = monster.hat,
				size = if row.on then 0 else row.size,
				away = if table.find(team, row.id) then true else nil,
				done = row.done,
				on = row.on,
			}
		end
	end
	local name, heaps = "u" .. player.UserId, {}
	for good, n in save.crate do
		local room = math.min(HEAP, Tables.room(good, save))
		heaps[good] = if n >= 0.5 then math.clamp(math.ceil(5 * n / room - 0.01), 1, 5) else nil
	end
	for place, size in save.left or {} do
		heaps["left_" .. place] = size
	end
	self:_show("crews", name, list)
	self:_show("heaps", name, heaps)
	self:Line(player)
end

-- To everybody on the server, but only what is new: this is asked every 20 seconds for each of them, and mostly nothing is.
function Day:_show(kind: string, name: string, value: any)
	local global = self.ctx:Global()
	if not same(global[kind][name], value) then
		global[kind][name] = value
		self.ctx:DirtyGlobal(kind, name)
	end
end

-- Everybody sees what hangs there.
function Day:Line(player: any)
	self:_show("lines", "u" .. player.UserId, table.clone(self.ctx:Section(player).line))
end

function Day:Again(player: any)
	if not self.now[player] or self.busy then
		return -- she is only just arriving, or it is our own hand that moves the lights
	end
	self.busy = true
	self:Count(player)
	self:_gone(player)
	self:_home(player)
	self:_great(player)
	self.now[player] = self:_speeds(player, false)
	self:_tell(player)
	self.busy = false
end

-- She comes back: everybody was at work, also those who walk with her now.
function Day:Come(player: any)
	self.busy = true
	local places, had = self.ctx:Section(player).places, {}
	for place, row in places do
		had[place] = row.done
	end
	self:Count(player, true)
	self:_great(player) -- first what is finished, then who goes on
	for place, row in self.ctx:Section(player).places do
		if not (row.done and row.done >= 2) then
			self:_rise(player, place)
		end
	end
	local works = {}
	for place, row in places do
		if row.done and row.done ~= had[place] then
			table.insert(works, { place = place, size = row.done })
		end
	end
	table.sort(works, function(a, b)
		return a.place < b.place
	end)
	-- kept in the save until she has seen it: perhaps she does not come home in this visit
	local save = self.ctx:Section(player)
	for _, old in save.woke or {} do
		local row, new = save.places[old.place], true
		for _, one in works do
			new = new and one.place ~= old.place
		end
		if new and row and row.done == old.size then -- it still stands there
			table.insert(works, old)
		end
	end
	save.woke = if #works > 0 then works else nil
	self.ctx:Session(player).morning = #works > 0
		and { works = works, short = (save.mornings or 0) >= MORNINGS }
	self.busy = false
	self.now[player] = {}
	self:_walks(player)
	self:Stands(player) -- a great one that found no light any more has let her go
end

function Day:Go(player: any)
	self:Count(player)
	self.now[player], self.along[player] = nil, nil
	-- Who walks with her goes to work as soon as she is away: as large as the home has light for.
	local save, team, free =
		self.ctx:Section(player), self.Friends:Team(player), self.Big:Free(player, "home")
	for place, row in save.places do
		if not row.on and table.find(team, row.id) then
			Tables.resize(save, place, Tables.fits(row.size, free))
			free -= Big.cost(row.size)
		end
	end
	self.ctx:Dirty(player)
	local name = "u" .. player.UserId
	local global = self.ctx:Global()
	global.crews[name], global.heaps[name], global.lines[name] = nil, nil, nil
	self.ctx:DirtyGlobal("lines", name)
	self.ctx:DirtyGlobal("crews", name)
	self.ctx:DirtyGlobal("heaps", name)
end

-- ─── What a player does ──────────────────────────────────────────────────────────────

function Day:Works(player: any, place: string): boolean
	return self.now[player] ~= nil and self.now[player][place] ~= nil
end

function Day:Where(player: any, id: string): string?
	for place, row in self.ctx:Section(player).places do
		if row.id == id then
			return place
		end
	end
	return nil
end

-- A round has been played with her: worth something once a game day at each place.
function Day:Round(player: any, place: string): string | false
	local save = self.ctx:Section(player)
	local row, played = save.places[place], save.played or {}
	local today = Rounds.day(self.ctx:Exact())
	if not row or played[place] == today then
		return false
	end
	self:Count(player)
	local gave = Tables.round(row)
	if gave then
		row.joined, played[place], save.played = today, today, played
		self:Again(player)
	end
	return gave
end

-- What is finished stays on its table, whoever goes away from it.
function Day:_leave(player: any, place: string)
	local save = self.ctx:Section(player)
	local row = save.places[place]
	if row and row.done and not row.on then
		save.left = save.left or {}
		save.left[place] = row.done
	end
	save.places[place] = nil
end

-- Somebody was given away: she works for her new friend from now on.
function Day:_gone(player: any)
	for place, row in table.clone(self.ctx:Section(player).places) do
		if not self.Friends:Get(player, row.id) then
			self:_leave(player, place)
		end
	end
end

function Day:Rest(player: any, place: string)
	local save = self.ctx:Section(player)
	if save.places[place] then
		self:Again(player)
		local row = save.places[place]
		if not table.find(self.Friends:Team(player), row.id) then
			self.Big:SetSize(player, self:_key(player, row.id), 0) -- while it is still the home that pays
		end
		self:_leave(player, place)
		self:Again(player)
	end
end

function Day:Show(player: any, place: string, id: string)
	local save, size = self.ctx:Section(player), self.Big:Size(self:_key(player, id))
	self:Again(player) -- what was made until now was made by the one before
	local old, was = save.places[place], self:Where(player, id)
	if was and was ~= place then
		self:_leave(player, was)
	end
	-- The one before changes seats with the one she rides there: its lights go back while the home is still the one that pays.
	local gone = if old
			and old.id ~= id
			and not table.find(self.Friends:Team(player), old.id)
		then old.id
		else nil
	if gone then
		self.Big:SetSize(player, self:_key(player, gone), 0)
	end
	-- What the one before has finished stays on the table; what was begun goes on, by the hours it had.
	local row = { id = id, size = size, since = self.ctx:Now(), work = 0 } :: any
	row.joined = save.played and save.played[place]
	if old and not old.on and old.id ~= id then
		row.done = old.done
		row.work = if old.done
			then 0
			else math.min(0.99, old.work * Tables.TIME[old.size + 1] / Tables.TIME[size + 1])
		row.helps = if old.done then nil else old.helps
	end
	if save.left and save.left[place] then
		row.done, save.left[place] = row.done or save.left[place], nil
	end
	if save.soon and size < 2 and not row.done then
		row.work, save.soon = 1 - SOON / 3600 / Tables.TIME[size + 1], false
	end
	save.places[place] = row
	self.busy = true
	local team = self.Friends:Team(player)
	local seat = gone and table.find(team, id)
	if seat then
		team[seat] = gone
		self.Friends:Order(player, team)
	elseif self.Friends.Leave then
		self.Friends:Leave(player, id) -- it stays; the next one of the team leads
	end
	self:_rise(player, place)
	self.busy = false
	self:Again(player)
end

-- Who walks with her stays here from now on; the only one goes to work when she leaves, and is told its size already now.
function Day:Tonight(player: any, place: string, size: number): (boolean, string?)
	local save = self.ctx:Section(player)
	local row = save.places[place]
	if not row then
		return false, "Nobody works there."
	elseif row.on then
		return false, "Its light is in what it has made."
	elseif size > self.Friends:Holds(player, row.id) then
		return false, "It cannot be that big yet."
	end
	local key = self:_key(player, row.id)
	if table.find(self.Friends:Team(player), row.id) then
		if Tables.fits(size, self.Big:Free(player, "home")) < size then
			return false, "You need more lights for that."
		end
		if not self.Friends:Leave(player, row.id) then
			self:Count(player)
			Tables.resize(save, place, size)
			self:Again(player)
			return true
		end
		self.Big:SetSize(player, key, 0)
	end
	local ok, why = self.Big:SetSize(player, key, size) -- Big.Sized comes back to Sized
	self:Again(player)
	return ok, why
end

function Day:Sized(player: any, place: string, size: number)
	local row = self.ctx:Section(player).places[place]
	if self.busy or not row or row.on or table.find(self.Friends:Team(player), row.id) then
		return
	elseif (self.along[player] or {})[row.id] then
		return -- it is just being sent home and gives her its lights back: Again lets it grow with those of the home
	end
	self:Count(player)
	Tables.resize(self.ctx:Section(player), place, size)
	self:Again(player)
end

function Day:Take(player: any): { { id: string, uses: number } }
	self:Again(player)
	local save = self.ctx:Section(player)
	local crew = {}
	for place in self.now[player] or {} do
		crew[place] = true
	end
	local _, copied = Tables.helped(crew, self:_spots(player))
	local list = Tables.pegs(save, save.line, copied)
	if #list > 0 then
		self.ctx:Dirty(player, "line")
		self:Again(player)
	end
	return list
end

return Day
