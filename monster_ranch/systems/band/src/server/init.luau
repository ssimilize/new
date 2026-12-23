--[[
	Band, server: who sits where, which song, who holds the stick, and the recordings.

	Save      tape = false | { song, seats = { [part] = { line, kg } }, way }; on = the ranch plays it; bands = recordings made
	Global    seats[part] = { user, name, line, kg }; song = id of a world; stick = false | { user, name }; energy = 0 to 10
	Actions, events, topics: Contract.luau          Rules: README.md

	Nothing here is worth anything but fun, so there is nothing to cheat for. What is guarded is that nobody spoils it for
	others: a full stage makes room by itself, a stick that is not used is free again, a recording holds the seats the
	server knows.
]]

local replicated = game:GetService("ReplicatedStorage")
local Worlds = require(replicated.Content.Worlds)
local shared = replicated.Systems.Band
local Config = require(shared.Config)
local Rules = require(shared.Rules)

local Band = {
	Name = "Band",
	Dependencies = { "Pets", "Worlds", "Ranch" },
	Profile = {
		Version = 1,
		Default = function()
			return { tape = false, on = false, bands = 0 }
		end,
	},
}

local PLACE = {}
for place, world in Worlds.List do
	PLACE[world.id] = place
end

local ctx, Pets, Reached
local since, moved = 0, 0 -- when the stick was taken, when it moved last
local last: any = nil -- { tape, users = { [user] = true } }: the newest recording

local function set(name: string, value: any)
	ctx:Global()[name] = value
	ctx:DirtyGlobal(name)
end

local function seat(part: string, value: any)
	ctx:Global().seats[part] = value
	ctx:DirtyGlobal("seats", part)
end

local function mine(player): number
	local count = 0
	for _, row in ctx:Global().seats do
		if row.user == player.UserId then
			count += 1
		end
	end
	return count
end

local function onStage(player)
	if mine(player) == 0 then
		ctx:Fail("Put a pet on the stage first.")
	end
end

local function holds(player): boolean
	local stick = ctx:Global().stick
	return stick and stick.user == player.UserId
end

local function drop()
	set("stick", false)
	set("energy", Config.CALM)
end

local function sit(player, args)
	if not Pets:Has(player, args.line) then
		ctx:Fail("Choose one of your own pets.")
	end
	local seats, user = ctx:Global().seats, player.UserId
	local part, leaves = Rules.place(seats, user, args.line, args.part)
	if not part then
		ctx:Fail("The stage is full.")
	end
	local before = nil
	for name, row in seats do
		if row.user == user and row.line == args.line then
			before = name
		end
	end
	if before == part then
		return { part = part }
	end
	local there = seats[part]
	if before then
		seat(before, if there and there.user == user then there else nil)
	end
	if leaves then
		local owner = ctx:PlayerByUserId(there.user)
		if owner then
			ctx:Notify(owner, "Your pet made room on the stage for a friend.", "heart")
		end
	end
	seat(part, {
		user = user,
		name = player.DisplayName,
		line = args.line,
		kg = math.floor(Pets:Kg(player, args.line)),
	})
	ctx.Bus:Publish("Seated", player, { line = args.line })
	return { part = part }
end

local function stand(player, args)
	for _, part in Config.PARTS do
		local row = ctx:Global().seats[part]
		if row and row.user == player.UserId and (not args.part or args.part == part) then
			seat(part, nil)
		end
	end
	if holds(player) and mine(player) == 0 then
		drop()
	end
end

local function song(player, args)
	onStage(player)
	local stick = ctx:Global().stick
	if stick and stick.user ~= player.UserId then
		ctx:Fail("The one with the stick chooses the song.")
	elseif (PLACE[args.world] or math.huge) > Reached:Highest(player) then -- a dream has no place of its own
		ctx:Fail("You learn this song when you get there.")
	end
	set("song", args.world)
end

local function conduct(player, args)
	if args.off then
		if holds(player) then
			drop()
		end
		return
	end
	onStage(player)
	if ctx:Global().stick and not holds(player) then
		ctx:Fail("Somebody is conducting. You are next!")
	end
	since, moved = ctx:Exact(), ctx:Exact()
	set("stick", { user = player.UserId, name = player.DisplayName })
end

local function lead(player, args)
	if not holds(player) then
		return -- the stick went to somebody else on the way here
	end
	moved = ctx:Exact()
	if ctx:Global().energy ~= args.e then
		set("energy", args.e)
	end
	if args.hit then
		for _, other in ctx:Players() do
			if other ~= player and ctx:IsReady(other) then
				ctx.Net:Fire(other, "Hit", { user = player.UserId, hit = args.hit })
			end
		end
	end
end

local function keep(player, record: any)
	local save, seats = ctx:Section(player), {}
	for part, row in record.seats do
		seats[part] = table.clone(row)
	end
	save.tape, save.on = { song = record.song, seats = seats, way = record.way }, true
	ctx:Dirty(player, "tape")
	ctx:Dirty(player, "on")
	ctx:RequestSave(player)
end

local function tape(player, args)
	if not holds(player) then
		ctx:Fail("Take the stick first.")
	elseif not Rules.isWay(args.way) or ctx:Exact() - since < Config.TAPE_AFTER then
		ctx:Fail("Eight bars are needed. Try again!")
	end
	since = ctx:Exact()
	local seats, users, count = {}, {}, 0
	for part, row in ctx:Global().seats do
		seats[part] = { line = row.line, kg = row.kg }
		users[row.user] = true
		count += 1
	end
	local record = { song = ctx:Global().song, seats = seats, way = args.way }
	last = { tape = record, users = users }
	keep(player, record)
	local save = ctx:Section(player)
	save.bands += 1
	ctx:Dirty(player, "bands")
	local players = 0
	for user in users do
		players += 1
		local other = ctx:PlayerByUserId(user)
		if other and ctx:IsReady(other) then
			ctx.Net:Fire(other, "Taped", {
				name = player.DisplayName,
				mine = other == player,
				song = record.song,
			})
		end
	end
	ctx.Bus:Publish("BandPlayed", player, { pets = count, players = players, song = record.song })
end

local function take(player)
	if not last or not last.users[player.UserId] then
		ctx:Fail("There is no new recording with your pets.")
	end
	keep(player, last.tape)
end

local function play(player, args)
	local save = ctx:Section(player)
	if args.on and not save.tape then
		ctx:Fail("Record eight bars first.")
	end
	save.on = args.on
	ctx:Dirty(player, "on")
end

function Band:Tape(player): any
	local save = ctx:Section(player)
	return save and save.tape or nil
end

local function leaving(player)
	stand(player, {})
	if holds(player) then
		drop()
	end
	if last then
		last.users[player.UserId] = nil
	end
end

function Band.Init(context)
	ctx = context
	local global = ctx:Global()
	global.seats, global.song, global.stick, global.energy = {}, "toon", false, Config.CALM
	for name, fn in
		{
			Sit = sit,
			Stand = stand,
			Song = song,
			Conduct = conduct,
			Lead = lead,
			Tape = tape,
			Keep = take,
			Play = play,
		}
	do
		ctx.Net:Handle(name, fn)
	end
	ctx.Bus:Subscribe("Kernel.PlayerLeaving", leaving)
	-- A pet that carries somebody for a walk leaves the stage: one pet is in one place.
	ctx.Bus:Subscribe("Rides.RideBegan", function(player, detail)
		if detail.with then
			return -- on a friend's pet
		end
		for part, row in ctx:Global().seats do
			if row.user == player.UserId and row.line == detail.line then
				stand(player, { part = part })
				break
			end
		end
	end)
end

function Band.Start()
	Pets, Reached = ctx:GetSystem("Pets"), ctx:GetSystem("Worlds")
	ctx:GetSystem("Ranch"):RegisterVisitorView("band", function(player)
		local save = ctx:Section(player)
		return if save and save.on and save.tape then save.tape else nil
	end)
	ctx:Every(5, function()
		if ctx:Global().stick and ctx:Exact() - moved > Config.IDLE then
			drop()
		end
	end)
end

return Band
