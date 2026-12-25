--[[
	Work, client: who works on the ranches in sight, showing a place to the monster one rides, and what is made.

	Get it with ctx:Get("Work"). Hears global.Work, session.Work, profile.Work and profile.Home.
	Asks Home: Yard Mine Rows Makes, Mount: Body Lead Busy, Friends: Key Team, Hud: Offer. Cues: shared/Contract.luau.

	One rides to a place and touches the picture over it: both do it once, and it stays there and goes on. Whoever walks up to a table
	takes along what is finished, from every place at once; over the places float the Thoughts.

	API
	  Work:Places() -> { [place]: { id, size, since } }      mine
	  Work:Crew(user?) -> Crew | nil                         see Crew.luau; without user mine
	  Work:Show(place) -> ok, why                            with the monster I ride; who was at it changes seats with it
	  Work:Rest(place) -> ok, why                            whoever is at it comes along
	  Work:Evening() -> Evening | nil      Work:Morning() -> Morning | nil      Work:Lines(user?) -> Line | nil
	  Work:Uses() -> Uses                  Work:Rounds() -> Rounds | nil
	  Work:Press() -> Press                medals, the offers out of the press, springs and laid bridges (Press.luau)
	  Work:Dye() -> Dye                    colours, war paint, the paint fountain and the hill's colour (Dye.luau)
	  Work:Tower() -> Tower                the lullaby shell, fanfares, the dinner bell and the horn (Tower.luau)
	  Work:Post() -> Post                  the invitation, parcels, the flying chest and the camp (Post.luau)
	  Work:Rain() -> Rain                  the dew drop, the watering cans, the bath cloud and weather on a string (Rain.luau)
	  Work:Collector() -> Collector        the lost button, stardust, the net and the moon (Collector.luau)
	  Work:Dynamo() -> Dynamo              the glow-worm, the string of lamps, the thunder ball, the big wheel (Dynamo.luau)
	  Work:Copier() -> Copier              paper you, three of a kind, the mirror, the glass ball (Copier.luau)
]]

local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)
local HomeConfig = require(replicated.Systems.Home.Config)
local Config = require(replicated.Systems.Work.Config)
local Places = require(replicated.Systems.Work.Places)
local Collector = require(script.Collector)
local Copier = require(script.Copier)
local Crew = require(script.Crew)
local Dye = require(script.Dye)
local Dynamo = require(script.Dynamo)
local Evening = require(script.Evening)
local Fetching = require(script.Fetching)
local Line = require(script.Line)
local Morning = require(script.Morning)
local Party = require(script.Party)
local Pinwheel = require(script.Pinwheel)
local Post = require(script.Post)
local Press = require(script.Press)
local Prompts = require(script.Prompts)
local Rain = require(script.Rain)
local Rounds = require(script.Rounds)
local Thoughts = require(script.Thoughts)
local Tower = require(script.Tower)
local Uses = require(script.Uses)

local Work = { Name = "Work", Dependencies = { "Home" } }

local ctx: any
local crews: { [any]: any } = {} -- [yard] = crew
local lines: { [any]: any } = {} -- [yard] = washing line
local thoughts: any = nil
local evening: any, morning: any, rounds: any = nil, nil, nil -- of my own ranch
local uses: any = nil
local press: any = nil
local fetching: any = nil
local dye: any = nil
local tower: any = nil
local post: any = nil
local rain: any = nil
local collector: any = nil
local dynamo: any = nil
local copier: any = nil
local prompts: any = nil -- the one washing line of prompts (Prompts.luau)
local owners: { [any]: number } = {} -- [yard] = user id
local offer: any = nil -- { place, stop }
local look, busy, fetched = 0, false, -99
local heard = ""
local woken = false

local NEAR = 8 -- studs from a table: what lies there comes along
local AGAIN = 6 -- seconds until the tables are asked again; there may be no peg free

function Work:Places(): { [string]: any }
	return ctx.Store:Get("profile.Work.places") or {}
end

function Work:Crew(user: number?): any
	local yard = ctx:Get("Home"):Yard(user)
	return yard and crews[yard]
end

function Work:Evening(): any
	return evening
end

function Work:Morning(): any
	return morning
end

function Work:Rounds(): any
	return rounds
end

-- What a thumb does on my own ranch, for scenes in Studio that cannot touch the glass: Work:_hand("Evening", "Slide", "oven", 3).
function Work:_hand(part: string, name: string, ...: any): (boolean, any)
	local one = if part == "Evening" then evening elseif part == "Rounds" then rounds else nil
	if part == "Party" then
		local yard = ctx:Get("Home"):Yard()
		one = yard and yard.extras.work_party
	end
	if not one then
		return false, "not here"
	end
	local answer = one[name](one, ...)
	return true, if type(answer) == "table" then { down = answer.down, x = answer.x } else answer
end

-- What of the morning is on, for the same scenes.
function Work:_plays(): string
	return if morning and morning.On
		then "morning"
		elseif evening and evening.On then "evening"
		elseif rounds and rounds.On then "round"
		else "nothing"
end

function Work:Lines(user: number?): any
	local yard = ctx:Get("Home"):Yard(user)
	return yard and lines[yard]
end

function Work:Uses(): any
	return uses
end

function Work:Press(): any
	return press
end

function Work:Dye(): any
	return dye
end

function Work:Tower(): any
	return tower
end

function Work:Post(): any
	return post
end

function Work:Rain(): any
	return rain
end

function Work:Collector(): any
	return collector
end

function Work:Dynamo(): any
	return dynamo
end

function Work:Copier(): any
	return copier
end

local function ranches(): { any }
	local list = {}
	for yard, crew in crews do
		table.insert(list, { user = owners[yard], yard = yard, crew = crew })
	end
	return list
end

local function name(user: number): string
	return "u" .. user
end

local function sync()
	local Home, seen = ctx:Get("Home"), {}
	local users = { ctx.Player.UserId }
	for _, row in ctx.Store:Get("global.Home.sites") or {} do
		if row and row.user ~= ctx.Player.UserId then
			table.insert(users, row.user)
		end
	end
	for _, user in users do
		local yard = Home:Yard(user)
		if yard then
			seen[yard] = true
			owners[yard] = user
			local crew = crews[yard]
			if not crew then
				crew = Crew.new(ctx, yard)
				crews[yard] = crew
				yard:Extra("work", crew)
				lines[yard] = Line.new(ctx, yard)
				yard:Extra("work_line", lines[yard])
				yard:Extra("work_party", Party.new(ctx, yard))
				if yard.own then
					evening = Evening.new(ctx, yard, crew, thoughts)
					yard:Extra("work_evening", evening)
					morning = Morning.new(ctx, yard, crew, lines[yard])
					yard:Extra("work_morning", morning)
					rounds = Rounds.new(ctx, yard, crew)
					yard:Extra("work_round", rounds)
				end
			end
			local rows = ctx.Store:Get("global.Work.crews." .. name(user))
			local heaps = ctx.Store:Get("global.Work.heaps." .. name(user))
			if rows ~= crew.told or heaps ~= crew.piles then
				crew:Set(rows, heaps)
			end
			local line = ctx.Store:Get("global.Work.lines." .. name(user))
			if line ~= lines[yard].told then
				lines[yard]:Set(line)
			end
		end
	end
	for yard in table.clone(crews) do
		if not seen[yard] then
			crews[yard], lines[yard], owners[yard] = nil, nil, nil -- the yard destroys its extras
			if evening and evening.yard == yard then
				evening, morning, rounds = nil, nil, nil
			end
		end
	end
end

-- All places together are one rhythm on the beat of the song.
local function rhythm()
	local list, key = {}, ""
	for _, crew in crews do
		for _, one in crew:Rhythm() do
			table.insert(list, one)
			key ..= one.place .. one.at.X // 1 .. one.at.Z // 1
		end
	end
	if key ~= heard then
		heard = key
		ctx.Stage.Works:Set(list)
	end
end

-- ─── Showing ─────────────────────────────────────────────────────────────────────────

local function me(): Vector3?
	local character = ctx.Player.Character
	local root = character and character.PrimaryPart
	return root and root.Position
end

-- The monster I ride, by its id among mine.
local function lead(): string?
	local Mount, Friends = ctx:Get("Mount"), ctx:Get("Friends")
	local key = Mount and Mount:Lead()
	for _, id in if Friends and key then Friends:Team() else {} do
		if Friends:Key(id) == key then
			return id
		end
	end
	return nil
end

function Work:Show(place: string): (boolean, any)
	local crew, id = Work:Crew(), lead()
	local slot = crew and crew:Slot(place)
	local piece = slot and crew.yard.pieces[slot]
	if busy or not id or not piece then
		return false, "Not just now."
	end
	busy = true
	local Mount = ctx:Get("Mount")
	local body, size = Mount:Body(), Mount:Size()
	if body then
		body:Do(Places.of[place].move)
	end
	piece:Busy(1.6)
	piece:After(0.35, function()
		Places.of[place].strike(piece, size)
		ctx.Stage.Buzz("medium")
	end)
	crew:Hail(place)
	local ok, news = ctx.Net:Request("Show", { place = place, id = id })
	busy = false
	if ok then
		piece:Burst("hearts", Vector3.new(0, 6, 0), { size = 1.4 })
		ctx.Stage.Sound:Play("proud", { at = piece.At.Position })
	else
		crew.hail = nil
		ctx.UI.Toast({ Text = tostring(news), Icon = "paw", Kind = "bad" })
	end
	return ok, news
end

-- It hops down and comes along.
function Work:Rest(place: string): (boolean, any)
	local crew = Work:Crew()
	local slot = crew and crew:Slot(place)
	local piece = slot and crew.yard.pieces[slot]
	if busy or not piece then
		return false, "Not just now."
	end
	busy = true
	local ok, news = ctx.Net:Request("Rest", { place = place })
	busy = false
	if ok then
		piece:Burst("hearts", Vector3.new(0, 6, 0), { size = 1.2 })
		ctx.Stage.Sound:Play("pop", { at = piece.At.Position, pitch = 1.2 })
		ctx.Stage.Buzz("light")
	else
		ctx.UI.Toast({ Text = tostring(news), Icon = "paw", Kind = "bad" })
	end
	return ok, news
end

local function quiet()
	if offer then
		offer.stop()
		offer = nil
	end
end

--[[
	The prompt over a workplace. Free: ride there and it shows its work. With somebody at it the prompt stands for that one: tapped,
	it hops down and comes along; riding another one there, the two change seats. It never goes before the hand of a round.
]]
local function offers(at: Vector3)
	local crew, id = Work:Crew(), lead()
	local Mount, Hud, Home = ctx:Get("Mount"), ctx:Get("Hud"), ctx:Get("Home")
	local best, found, spot, kind = Config.NEAR - 1, nil, nil, nil
	if crew and Hud and not busy and not Mount:Busy() and not Home:Placing() then
		local mine = Work:Places()
		local riding = id ~= nil and not (Mount.Afoot and Mount:Afoot())
		for place in Places.of do
			local slot, one = crew:Slot(place)
			local piece = slot and crew.yard.pieces[slot]
			local row = mine[place]
			local deed = nil
			if row and not row.away and crew.workers[place] then
				deed = if riding and row.id ~= id then "swap" else "off"
			elseif id and not (row and row.id == id) then
				deed = "show"
			end
			if piece and deed then
				local far = ((piece.At.Position - at) * Vector3.new(1, 0, 1)).Magnitude
				if far < best then
					best, found, spot, kind = far, place, one, deed
				end
			end
		end
	end
	local key = found and (kind .. found .. spot.x .. " " .. spot.z)
	if (offer and offer.key) == key then
		return
	end
	quiet()
	if found then
		local place, deed = found, kind
		local worker = crew.rows[place]
		local where = crew.yard:Frame(spot).Position
		offer = {
			key = key,
			place = place,
			stop = Hud:Offer(if deed == "off" then "work.off" else "work.show", {
				icon = if deed == "show" then Places.of[place].icon else "paw",
				-- whoever stands there looks out of the button
				picture = if deed == "show" or not worker
					then nil
					else {
						line = worker.line,
						form = math.clamp((worker.size or 0) + 1, 1, 4),
						coat = worker.coat or nil,
						stuff = worker.stuff,
					},
				x = where.X,
				y = where.Y + 9,
				z = where.Z,
				reach = Config.NEAR,
				order = if deed == "show" then 3 else 2,
				fn = function()
					task.spawn(function()
						if deed == "off" then
							Work:Rest(place)
						else
							Work:Show(place)
						end
					end)
				end,
			}),
		}
	end
end

-- ─── Fetching ────────────────────────────────────────────────────────────────────────

local function fetch(at: Vector3)
	local crew = Work:Crew()
	if not crew or busy or os.clock() - fetched < AGAIN or ctx:Get("Home"):Placing() then
		return
	end
	local near = false
	crew:Tables(function(_, _, where)
		near = near or ((where - at) * Vector3.new(1, 0, 1)).Magnitude < NEAR
	end)
	if near then
		fetched = os.clock()
		task.spawn(function()
			local ok, news = ctx.Net:Request("Fetch", {})
			if ok and #news.works > 0 then
				crew:Empty(news.works)
				ctx.Stage.Buzz("light")
			end
		end)
	end
end

-- ─── The morning ─────────────────────────────────────────────────────────────────────

-- Something was finished while she was away: seen as soon as she stands at her gate and everything is drawn.
local function wake()
	local news = ctx.Store:Get("session.Work.morning")
	local Mount, crew = ctx:Get("Mount"), Work:Crew()
	if not news or woken or not morning or morning.On or not crew or Mount and Mount:Busy() then
		return
	end
	if morning:Here() and next(crew.workers) ~= nil then
		woken = true
		morning:Play(news)
		task.spawn(function()
			ctx.Net:Request("Woken", {})
		end)
	end
end

-- ─── Slid like everything else ───────────────────────────────────────────────────────

local function touchable()
	ctx:Get("Big"):RegisterThings("work", {
		Near = function(x: number, z: number, reach: number): { any }
			local list, crew = {}, Work:Crew()
			for place in if crew then crew.workers else {} do
				local thing = crew:Touchable(place)
				if thing and (thing.at.X - x) ^ 2 + (thing.at.Z - z) ^ 2 < reach * reach then
					table.insert(list, thing)
				end
			end
			return list
		end,
		Under = function(from: Vector3, way: Vector3): (any, number?)
			local crew = Work:Crew()
			local hit = crew and workspace:Raycast(from, way * 700)
			local critter = hit and ctx.Critters.FromPart(hit.Instance)
			for place, worker in if critter then crew.workers else {} do
				if worker.critter == critter then
					return crew:Touchable(place), hit.Distance
				end
			end
			return nil
		end,
		Find = function(key: string): any
			local crew = Work:Crew()
			for place in if crew then crew.workers else {} do
				local thing = crew:Touchable(place)
				if thing and thing.key == key then
					return thing
				end
			end
			return nil
		end,
	})
end

-- ─── New places, on the shelf of the ranch ───────────────────────────────────────────

local function shelf()
	local pieces, stars, step =
		ctx:Use("profile.Home.pieces"), ctx:Use("profile.Bag.star"), ctx:Use("profile.Home.step")
	ctx:Get("Home"):Makes("work", {
		list = function(): { any }
			local stands, have = {}, 0
			for _, piece in pieces() or {} do
				local place = string.match(piece.recipe, "^work_(%l+)$")
				if place then
					stands[place] = true
					have += 1
				end
			end
			local list = {}
			if have < HomeConfig.STEPS[step() or 1].places then
				for _, row in Config.List do
					if not stands[row.id] and Config.OPEN[row.id] then
						local price = Config.PRICE[row.id]
						table.insert(list, {
							id = "work_" .. row.id,
							can = ((stars() or {}).all or 0) >= price,
							price = price,
						})
					end
				end
			end
			return list
		end,
		make = function(id: string): (boolean, any)
			local have = 0
			for _, piece in ctx.Store:Get("profile.Home.pieces") or {} do
				if string.match(piece.recipe, "^work_") then
					have += 1
				end
			end
			return ctx.Net:Request("Build", { place = string.sub(id, 6), have = have })
		end,
	})
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Work.Init(context)
	ctx = context
	ctx:Get("Home"):Rows(function(id)
		local place = string.match(id, "^work_(%l+)$")
		local made = string.match(id, "^made_(%l+)$")
		return place and Places.row(place) or made and Places.made(made)
	end)
end

function Work.Start()
	ctx.Store:WhenReady(function()
		Live.Untrack(shelf)
		touchable()
		thoughts = Thoughts.new(ctx)
		local pinwheel = Pinwheel.new(ctx)
		uses = Uses.new(ctx, function()
			return Work:Lines()
		end)
		press = Press.new(ctx, ranches, function()
			return Work:Lines()
		end)
		fetching = Fetching.new(ctx, ranches, function()
			return Work:Lines()
		end)
		dye = Dye.new(ctx, ranches, function()
			return Work:Lines()
		end)
		tower = Tower.new(ctx, ranches, function()
			return Work:Lines()
		end)
		post = Post.new(ctx, ranches, function()
			return Work:Lines()
		end)
		rain = Rain.new(ctx, ranches, function()
			return Work:Lines()
		end)
		collector = Collector.new(ctx, ranches, function()
			return Work:Lines()
		end)
		dynamo = Dynamo.new(ctx, ranches, function()
			return Work:Lines()
		end)
		copier = Copier.new(ctx, ranches, function()
			return Work:Lines()
		end)
		prompts = Prompts.new()
		for _, one in { uses, press, fetching, dye, tower, post, rain, collector, dynamo, copier } do
			one.prompts = prompts
		end
		ctx:OnStep(function(dt)
			press:Step(dt)
			fetching:Step(dt)
			dye:Step(dt)
			tower:Step(dt)
			post:Step(dt)
			rain:Step(dt)
			collector:Step(dt)
			dynamo:Step(dt)
			prompts:Step(dt)
			thoughts:Step(dt)
			pinwheel:Step(dt)
			uses:Step(dt)
			look -= dt
			if look > 0 then
				return
			end
			look = 0.25
			sync()
			rhythm()
			wake()
			local dusk = evening ~= nil and evening.On
			local at = me()
			uses:Look(at)
			press:Look(if dusk then nil else at)
			fetching:Look(if dusk or ctx:Get("Home"):Placing() then nil else at)
			dye:Look(if dusk or ctx:Get("Home"):Placing() then nil else at)
			tower:Look(if dusk or ctx:Get("Home"):Placing() then nil else at)
			post:Look(if dusk or ctx:Get("Home"):Placing() then nil else at)
			rain:Look(if dusk or ctx:Get("Home"):Placing() then nil else at)
			collector:Look(if dusk or ctx:Get("Home"):Placing() then nil else at)
			dynamo:Look(if dusk or ctx:Get("Home"):Placing() then nil else at)
			copier:Look(if dusk or ctx:Get("Home"):Placing() then nil else at)
			if rounds then
				rounds:Look(if dusk or ctx:Get("Home"):Placing() then nil else at)
			end
			if at and Work:Crew() then
				offers(at)
				fetch(at)
			else
				quiet()
			end
			local building = ctx:Get("Home"):Placing()
			thoughts:Sync(
				if building then nil else Work:Crew(),
				offer and offer.place,
				offer and ctx:Get("Mount"):Size(),
				if evening and evening.Above then evening else nil
			)
		end, { name = "Work" })
		ctx.Bin:Add(function()
			quiet()
			thoughts:Destroy()
			pinwheel:Destroy()
			uses:Destroy()
			press:Destroy()
			fetching:Destroy()
			dye:Destroy()
			tower:Destroy()
			post:Destroy()
			rain:Destroy()
			collector:Destroy()
			dynamo:Destroy()
			copier:Destroy()
			prompts:Destroy()
			ctx.Stage.Works:Set({})
		end)
	end)
end

return Work
