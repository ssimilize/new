--[[
	Seesaw, client: the launch from the tap on Jump to the bang, the seesaw as a thing, the ruler, empty places.

	Hears     Pets.Poured, Pets.PourEnded (the flag climbs while she eats), session.Flight.next, session.Seesaw
	Asks      Pets: Team Kg Borrow GiveBack    Flight: Flyer Begin Answer Release Busy    all of them may be missing
	Cues      Called Leapt Tapped Landing Launched Bought
	API       design/CLIENTS.md section 4: Launch Height Preview CanBuy Expect Spot

	The show never waits for the server. It starts from session.Flight.next, the own team and Rules.timetable; Jump and
	Taps carry the id of the launch and are sent again until there is an answer, which gives the same launch again.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Lines = require(ReplicatedStorage.Content.Lines)
local Sky = require(ReplicatedStorage.Content.Sky)
local Live = require(ReplicatedStorage.Packages.Live)

local shared = ReplicatedStorage.Systems.Seesaw
local Config = require(shared.Config)
local Rules = require(shared.Rules)

local Horizon = require(script.Horizon)
local Plank = require(script.Plank)
local Ruler = require(script.Ruler)
local Signs = require(script.Signs)
local Show = require(script.Show)
local Spots = require(script.Spots)

local AGAIN = 0.55 -- seconds between two tries: the server takes two a second
local TRIES = 14
local PATIENCE = 12 -- seconds after the last landing: then nobody knows this launch
-- Not an answer, only bad luck on the way.
local LOST = {
	["Connection problem. Try again."] = true,
	TooFast = true,
	NotReady = true,
	Busy = true,
}
-- The sentences of the server. Anything else is ours to fix and nothing a player should read.
local REASONS = {
	["They are already on their way."] = true,
	["You are still in the air."] = true,
	["Put a pet on the ramp first."] = true,
}

-- What a live value holds now, without listening to it.
local function peek(live: any): any
	return Live.Untrack(function()
		return live()
	end)
end

local Seesaw = { Name = "Seesaw", Screens = {} }

local ctx: any
local plot: CFrame
local plank: any, ruler: any, signs: any, spots: any, show: any
local golden: ((number) -> boolean)?
local ready = Live.Value(false)
local running = Live.Value(false)
local poured: any = Live.Value({}) -- [line] = kg while the thumb is held
local wished: any = Live.Value({}) -- places that are paid here and not yet there

-- ─── What the player has ─────────────────────────────────────────────────────────────

local store: { [string]: any } = {}

local function team(): { jump: { string }, fly: { string } }
	local own = store.pets()
	local Pets = ctx:Get("Pets")
	return Pets and Pets:Team() or own and own.team or { jump = {}, fly = {} }
end

local function weigh(line: string): number
	local now = poured()[line]
	if now then
		return now
	end
	local own = store.pets()
	local Pets = ctx:Get("Pets")
	local kg = Pets and Pets:Kg(line)
	if kg then
		return kg
	end
	local pet = own and own.pets and own.pets[line]
	return if pet then Laws.kg(pet.eaten or 0, pet.rank) else 0
end

local function jar(): number
	local own = store.pets()
	return own and own.jar or 0
end

local function heaviest(lines: { string }): number
	local most = 0
	for _, line in lines do
		most = math.max(most, weigh(line))
	end
	return most
end

local function guest(): any
	local session = store.session()
	return session and session.guest or nil
end

local function ranch(): any
	local now, own = team(), store.pets()
	local bought, worlds = store.seesaw(), store.worlds()
	local function row(line: string): any
		local pet = own and own.pets and own.pets[line] or {}
		local rank = pet.rank or 0
		-- What is poured right now counts at once.
		local kg = poured()[line]
		return { line = line, rank = rank, eaten = if kg then Laws.eatenFor(kg, rank) else pet.eaten or 0 }
	end
	local jump, home = {}, {}
	for _, line in now.jump do
		table.insert(jump, row(line))
	end
	for line in own and own.pets or {} do
		if not table.find(now.jump, line) then
			table.insert(home, row(line))
		end
	end
	table.sort(home, function(a, b)
		return a.line < b.line
	end)
	return {
		open = worlds and worlds.open or 1,
		places = bought and bought.places or 1,
		jump = jump,
		home = home,
		crew = #now.fly,
		jar = jar(),
	}
end

-- ─── Live values other systems read ──────────────────────────────────────────────────

local height, fed, goal, offers, best, canBuy

local function build()
	height = Live.Map(function()
		local now = team()
		local visitor = guest()
		local more = if visitor and #now.jump > 0 then heaviest(now.jump) else 0
		return Seesaw:Preview(now) + Laws.ruler(more, #now.fly)
	end)
	-- Where the flag would be if the whole jar went into the pet that Feed means, else the one who makes most of it.
	fed = Live.Map(function()
		local now = ranch()
		local Pets = ctx:Get("Pets")
		local meant = Pets and Pets.Meant and Pets:Meant()
		local kg, most, hers = 0, 0, nil
		for _, pet in now.jump do
			local before = Laws.kg(pet.eaten, pet.rank)
			local more = Laws.kg(pet.eaten + now.jar, pet.rank) - before
			kg += before
			most = math.max(most, more)
			if pet.line == meant then
				hers = more
			end
		end
		most = hers or most
		return Laws.ruler(kg + most, now.crew)
	end)
	goal = Live.Map(function()
		return Rules.goal(ranch())
	end)
	-- The next place and the next seat, as soon as the player has been high enough for them.
	offers = Live.Map(function()
		local bought, worlds, own = store.seesaw(), store.worlds(), store.pets()
		local open = worlds and worlds.open or 1
		local out = {}
		if not bought then
			return out
		end
		local count = 0
		for _ in own and own.pets or {} do
			count += 1
		end
		for what, n in { place = bought.places + 1, seat = bought.seats + 1 } do
			local price = Rules.price(what, n)
			if price and price.place <= open and wished()[what] ~= n and (what == "place" or count >= 2) then
				out[what] = { what = what, n = n, stars = price.stars }
			end
		end
		return out
	end)
	-- The one that breathes: the cheapest the jar can pay.
	best = Live.Map(function()
		local have, found, least = jar(), "", math.huge
		for what, offer in offers() do
			if offer.stars <= have and offer.stars < least then
				found, least = what, offer.stars
			end
		end
		return found
	end)
	canBuy = Live.Map(function()
		return best() ~= ""
	end)
end

function Seesaw:Preview(lines: { jump: { string }, fly: { string } }, kg: { [string]: number }?): number
	local sum = 0
	for _, line in lines.jump do
		sum += kg and kg[line] or weigh(line)
	end
	return Laws.ruler(sum, #lines.fly)
end

function Seesaw:Height(): number
	return height()
end

function Seesaw:CanBuy(): boolean
	return canBuy()
end

-- Where the empty nest of the next "place" or "seat" lies; nil: there is none now.
function Seesaw:Spot(what: string): Vector3?
	local row = spots and spots.rows[what]
	return row and row.thing and row.thing:GetPivot().Position
end

-- ─── The launch ──────────────────────────────────────────────────────────────────────

-- Asks until somebody answers, and does not wait for a call that hangs before it sends the next: the id makes the same
-- launch of them all. The first real answer counts.
local function ask(action: string, args: any, enough: () -> boolean): (boolean?, any)
	local settled, fine, said = false, nil, nil
	for try = 1, TRIES do
		task.spawn(function()
			local ok, answer = ctx.Net:Request(action, args)
			if not settled and (ok or not LOST[answer]) then
				settled, fine, said = true, ok, answer
			end
		end)
		local patience = os.clock() + if try == TRIES then 3 else AGAIN
		repeat
			task.wait(0.03)
			if settled then
				return fine, said
			elseif enough() then
				return nil, nil
			end
		until os.clock() >= patience
	end
	return nil, nil
end

-- The drum is over: what the fingers did goes to the server, what it says to the flight.
local function sendTaps(one: any)
	task.spawn(function()
		local launch = one.launch
		-- Only a launch the server knows has taps, and it wants them no earlier than its own last landing.
		while one.answered == nil do
			if one.refused or one.dropped or one:Time() > launch.last + PATIENCE then
				return
			end
			task.wait(0.05)
		end
		local early = one.answered + launch.last - Config.EARLY + 0.05 - one:Time()
		if early > 0 then
			task.wait(early)
		end
		local taps = one:Taps()
		for index = #taps + 1, one.told or #taps do
			taps[index] = 999
		end
		local ok, answer = ask("Taps", { id = launch.id, taps = taps }, function()
			return false
		end)
		local Flight = ctx:Get("Flight")
		if Flight then
			Flight:Answer(launch.id, ok == true, answer)
		end
	end)
end

function Seesaw:Launch(launch: any, options: any?): any
	if show or not plank then
		return nil
	end
	launch = table.clone(launch)
	show = Show.new(ctx, {
		plank = plank,
		plot = plot,
		taps = sendTaps,
		horizon = function()
			golden = golden or Horizon.play(plot.Position)
		end,
	}, launch, options)
	running(true)
	local mine = show
	local handle = {}
	function handle.Answer(_, ok: boolean, answer: any)
		mine:Answer(ok, answer)
	end
	return handle
end

-- What the server is going to say, from what is known here.
local function predict(): any
	local dealt = ctx.Store:Get("session.Flight.next")
	local now = peek(team)
	if type(dealt) ~= "table" or #now.jump == 0 then
		return nil
	end
	return Live.Untrack(function()
		local jumpers, falls, kg = {}, {}, 0
		local function add(jumper: any)
			table.insert(jumpers, jumper)
			table.insert(falls, jumper.fall)
			kg += jumper.kg
		end
		for _, line in now.jump do
			add({ line = line, fall = Lines.ById[line].fall, kg = weigh(line) })
		end
		local visitor = guest()
		if visitor then
			add({ line = visitor.line, fall = visitor.fall, kg = heaviest(now.jump), guest = visitor.name })
		end
		return {
			id = dealt.id,
			seed = dealt.seed,
			by = "jump",
			jumpers = jumpers,
			crew = table.clone(now.fly),
			ruler = Laws.ruler(kg, #now.fly),
			last = Rules.timetable(falls).last,
		}
	end)
end

local function jump()
	local Flight = ctx:Get("Flight")
	if show or Flight and Flight:Busy() then
		return
	end
	local launch = predict()
	local handle = launch and Seesaw:Launch(launch)
	if not handle then
		return
	end
	local mine = show
	local ok, answer = ask("Jump", { id = launch.id }, function()
		return mine.dropped == true
	end)
	if ok then
		handle:Answer(true, answer)
	else
		handle:Answer(false, if REASONS[answer] then answer else nil)
	end
end

-- ─── Buying ──────────────────────────────────────────────────────────────────────────

local function buy(offer: any)
	spots:Bang(offer)
	task.spawn(function()
		task.wait(0.12) -- the bang is seen before the nest goes
		wished({ [offer.what] = offer.n })
		local ok = ask("Buy", { what = offer.what, n = offer.n }, function()
			return false
		end)
		if ok then
			ctx.Cue:Publish("Bought", offer.what, offer.n)
		else
			spots:Back(offer)
		end
		wished({})
	end)
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

local expected = 2

-- Somebody as big as this is going to jump: the plank already stands ready for her. nil: only the team.
function Seesaw:Expect(studs: number?)
	expected = studs or 2
end

local function biggest(): number
	local studs = expected
	for _, line in peek(team).jump do
		studs = math.max(
			studs,
			Laws.bodyStuds(Live.Untrack(function()
				return weigh(line)
			end))
		)
	end
	return studs
end

local grown = 0
local function step(dt: number)
	local still = dt * ctx.Stage.Time()
	if show then
		show:Step(dt)
		if show.over then
			show = nil
			running(false)
		end
	else
		grown -= dt
		if grown <= 0 then
			grown = 0.5
			plank:Size(biggest())
		end
		spots:Step(still)
	end
	plank:Step(still)
	ruler:Step(still)
	signs:Step(dt)
	if golden and golden(dt) then
		golden = nil
	end
end

local function open()
	plot = Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1)
	plank = ctx.Bin:Add(Plank.new(ctx, plot))
	plank:Size(biggest())
	signs = Signs.new(ctx)
	ruler =
		ctx.Bin:Add(Ruler.new(ctx, { plot = plot, signs = signs, height = height, fed = fed, goal = goal }))
	spots = ctx.Bin:Add(Spots.new(ctx, {
		plot = plot,
		plank = plank,
		signs = signs,
		offers = offers,
		best = best,
		jar = jar,
		buy = buy,
	}))
	ctx.Bin:Add(function()
		if show then
			show.dropped = true
			show:Destroy()
			show = nil
		end
	end)
	ctx:OnStep(step, { name = "Seesaw" })
	ready(true)
end

function Seesaw.Init(context)
	ctx = context
	local UI = ctx.UI
	for name, path in
		{
			pets = "profile.Pets",
			seesaw = "profile.Seesaw",
			worlds = "profile.Worlds",
			session = "session.Seesaw",
		}
	do
		store[name] = ctx:Use(path)
	end
	local _, stop = Live.Scope(function()
		build()
		return nil
	end)
	ctx.Bin:Add(stop)

	ctx.Cue:Subscribe("Pets.Poured", function(line, _, kg)
		local now = table.clone(peek(poured))
		now[line] = kg
		poured(now)
	end)
	ctx.Cue:Subscribe("Pets.PourEnded", function()
		-- The server's number follows; until then the last one we saw stays.
		task.delay(1, function()
			poured({})
		end)
	end)

	ctx.Bin:Add(UI.Hud:Add({
		id = "jump",
		slot = "bottomRight",
		order = 1,
		modes = { "ranch" },
		build = function()
			return UI.Thumb({
				Name = "Jump",
				Icon = "jump",
				Text = "Jump",
				Wants = function()
					local Pets = ctx:Get("Pets")
					return not canBuy() and not (Pets and Pets:FeedFirst()) and not running()
				end,
				Off = function()
					return if ready() and #team().jump > 0 then false else "Put a pet on the ramp first."
				end,
				Do = jump,
			})
		end,
	}))
	ctx.Store:WhenReady(open)
end

return Seesaw
