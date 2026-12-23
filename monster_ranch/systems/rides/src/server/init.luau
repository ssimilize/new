--[[
	Rides, server: who sits on whose head, and the races of the small ones.

	Save      nothing
	Global    riders["u" .. user] = { user, name, line, kg, coat, with = false | { user, name }, nap, x, z, r }   where she
	          stood last; races["p" .. plot] = { user, seed, at, runners = { { line, kg } }, cheers = { n } }
	Actions, events, topics: Contract.luau          Rules: README.md

	Where a giant walks is only a picture on the others' phones: it opens nothing and pays nothing, so a phone that lies
	about it wins nothing. What is checked is who sits on whom.
]]

local replicated = game:GetService("ReplicatedStorage")
local shared = replicated.Systems.Rides
local Config = require(shared.Config)
local Rules = require(shared.Rules)

local Rides =
	{ Name = "Rides", Dependencies = { "Pets", "Ranch" }, OptionalDependencies = { "Eggs", "Flight" } }

local ctx, Pets, Ranch
local cheered: { [string]: { [number]: number } } = {} -- by race: how often each player has cheered
local number = 0

local function key(player): string
	return "u" .. player.UserId
end

local function riders(): { [string]: any }
	return ctx:Global().riders
end

local function set(who: string, row: any)
	riders()[who] = row
	ctx:DirtyGlobal("riders", who)
end

local function change(who: string, name: string, value: any)
	local row = riders()[who]
	if row and row[name] ~= value then
		row[name] = value
		ctx:DirtyGlobal("riders", who, name)
	end
end

-- Whoever sits up there with a friend: key of the driver.
local function host(user: number): string?
	for who, row in riders() do
		if row.with and row.with.user == user then
			return who
		end
	end
	return nil
end

local function off(player)
	local who = key(player)
	if riders()[who] then
		set(who, nil)
	end
	local other = host(player.UserId)
	if other then
		change(other, "with", false)
	end
end

local function others(player, event: string, payload: any)
	for _, other in ctx:Players() do
		if other ~= player and ctx:IsReady(other) then
			ctx.Net:Fire(other, event, payload)
		end
	end
end

-- A pet that is still in an egg nobody has opened is a surprise.
local function here(player, line: string): boolean
	local Eggs = ctx:GetSystem("Eggs")
	local shell = Eggs and Eggs.Shell and Eggs:Shell(player)
	return Pets:Has(player, line) and not (shell and shell.new and shell.line == line)
end

-- Two digits are enough to draw her.
local function rough(kg: number): number
	local unit = 10 ^ math.max(0, math.floor(math.log10(math.max(1, kg))) - 1)
	return math.floor(kg / unit + 0.5) * unit
end

local function grounded(player)
	local Flight = ctx:GetSystem("Flight")
	if Flight and Flight:Running(player) then
		ctx:Fail("You are still in the air.")
	end
end

local function mount(player, args)
	grounded(player)
	if not here(player, args.line) then
		ctx:Fail("Choose one of your own pets.")
	elseif not Rules.can(Pets:Kg(player, args.line)) then
		ctx:Fail("She carries you when she weighs one tonne.")
	end
	off(player)
	local pet = Pets:Get(player, args.line)
	set(key(player), {
		user = player.UserId,
		name = player.DisplayName,
		line = args.line,
		kg = rough(Pets:Kg(player, args.line)),
		coat = pet and pet.worn or false,
		with = false,
		nap = false,
	})
	ctx.Bus:Publish("RideBegan", player, { line = args.line })
end

local function climb(player, args)
	grounded(player)
	local who = "u" .. args.user
	local row = riders()[who]
	if args.user == player.UserId or not row then
		ctx:Fail("Nobody is riding there any more.")
	elseif row.with and row.with.user ~= player.UserId then
		ctx:Fail("There is only room for two.")
	end
	off(player)
	change(who, "with", { user = player.UserId, name = player.DisplayName })
	ctx.Bus:Publish("RideBegan", player, { line = row.line, with = args.user })
end

local function walk(player, args)
	local who = key(player)
	local row = riders()[who]
	if not row then
		return -- she got off while this was on its way
	end
	-- Everybody else hears each step; the state only keeps where she stopped, for whoever comes later.
	others(player, "Walked", { user = player.UserId, x = args.x, z = args.z, r = args.r, still = args.still })
	if args.still then
		change(who, "x", args.x)
		change(who, "z", args.z)
		change(who, "r", args.r)
	end
end

local function trick(player, args)
	local who = key(player)
	if not riders()[who] then
		return
	end
	if args.kind == "nap" or args.kind == "wake" then
		change(who, "nap", args.kind == "nap")
	end
	others(player, "Did", { user = player.UserId, kind = args.kind })
end

local function race(player)
	local plot = Ranch:PlotOf(player)
	if not plot then
		ctx:Fail("Your ranch is not ready yet.")
	end
	local at = "p" .. plot
	if ctx:Global().races[at] then
		ctx:Fail("They are running already!")
	end
	local list = {}
	for _, line in Pets:Lines(player) do
		if here(player, line) then
			table.insert(list, { line = line, kg = Pets:Kg(player, line) })
		end
	end
	local runners = Rules.runners(list)
	if not runners then
		ctx:Fail("Two small pets are needed for a race.")
	end
	number += 1
	local mine = number
	local cheers = table.create(#runners :: any, 0)
	cheered[at] = {}
	ctx:Global().races[at] = {
		user = player.UserId,
		id = mine,
		seed = ctx.Rng:Int(1, 1e6),
		at = ctx:Exact() + Config.READY,
		runners = runners,
		cheers = cheers,
	}
	ctx:DirtyGlobal("races", at)
	ctx.Bus:Publish("RaceRun", player, { count = #runners :: any })
	ctx:After(Config.READY + Config.LONGEST + Config.PARTY, function()
		local now = ctx:Global().races[at]
		if now and now.id == mine then
			ctx:Global().races[at] = nil
			cheered[at] = nil
			ctx:DirtyGlobal("races", at)
		end
	end)
end

local function cheer(player, args)
	local at = "p" .. args.plot
	local run = ctx:Global().races[at]
	if not run or not run.cheers[args.lane] or ctx:Exact() > run.at + Config.LONGEST then
		return
	end
	local count = cheered[at][player.UserId] or 0
	if count >= Config.CHEERS then
		return -- loud enough
	end
	cheered[at][player.UserId] = count + 1
	run.cheers[args.lane] += 1
	ctx:DirtyGlobal("races", at, "cheers")
end

-- The line of the pet somebody sits on, their own or a friend's.
function Rides:Riding(player): string?
	local row = riders()[key(player)] or riders()[host(player.UserId) or ""]
	return row and row.line or nil
end

function Rides.Init(context)
	ctx = context
	local global = ctx:Global()
	global.riders, global.races = {}, {}
	ctx.Net:Handle("Mount", mount)
	ctx.Net:Handle("Climb", climb)
	ctx.Net:Handle("Off", off)
	ctx.Net:Handle("Walk", walk)
	ctx.Net:Handle("Trick", trick)
	ctx.Net:Handle("Race", race)
	ctx.Net:Handle("Cheer", cheer)
end

function Rides.Start()
	Pets, Ranch = ctx:GetSystem("Pets"), ctx:GetSystem("Ranch")
	ctx.Bus:Subscribe("Kernel.PlayerLeaving", function(player)
		off(player)
		for at, run in ctx:Global().races do
			if run.user == player.UserId then
				ctx:Global().races[at] = nil
				cheered[at] = nil
				ctx:DirtyGlobal("races", at)
			end
		end
	end)
	-- Whoever flies has got off, also when their phone forgot to say so.
	ctx.Bus:Subscribe("Flight.Started", off)
	-- One pet is in one place: on the stage she carries nobody. The newest wish counts.
	ctx.Bus:Subscribe("Band.Seated", function(player, detail)
		local row = riders()[key(player)]
		if row and row.line == detail.line then
			off(player)
		end
	end)
	-- She grew, or became a star: the picture of the others follows.
	ctx.Bus:Subscribe("Pets.Changed", function(player)
		local row = riders()[key(player)]
		if row then
			local kg = Pets:Kg(player, row.line)
			if Rules.can(kg) then
				change(key(player), "kg", rough(kg))
			else
				off(player)
			end
		end
	end)
end

return Rides
