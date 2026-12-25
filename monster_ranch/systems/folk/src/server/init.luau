--[[
	Folk, server: people with teams of monsters. Muchlings carry somebody in a sack along the roads; win three against three and the
	sack is yours to open. Champions stand in their place and teach one habit each. Nobody ever loses anything here.
	Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau. Who they are: shared/Cast.luau.

	Save      beaten = { [who] = how often }
	          met = { [who] = { day = the day of the last sack, losses = in a row, week = the last real week in which a champion paid } }
	          wins = n: over champions, each once a real week; the 9th, 18th and 27th are a light of her own (NUMBERS.md 17.1)
	          sack = false | { who, line, stuff, legend, knots = { 1..3 }, step, x, z, home }     won, not open yet; it waits for ever
	          opened = n, things = { [who] = true: his prize has arrived }, swaps = { row }     see Swaps
	          cup = { day, paid, sashes, small, last, belt }                       see Cups
	          since = the real day on which she was here for the first time: cups open by it (content/Opening)
	          row = { now, best }                                            see Rows
	Session   swap, asked                               see Swaps            fire      see Rows
	Global    out = { [who] = { x, z, till } }        he stands still, because somebody is with him; else he is where Rules.walk says
	          camps = { [land] = { x, z, turn, day, coat, team } }     the fire of today, see Camps
	          rows = { [u<id>] = her longest row }         see Rows
	Hears     Ring.Over, Hud.Hid

	API
	  Folk:Beaten(player, who) -> boolean
	  Folk:Where(who) -> x, z                         where one of them is now
	  Folk:Sack(player) -> the sack | nil
	  Folk:MayAsk(from, to) -> ok, why | nil          one question at a time: a system that asks a player something for another one
	  Folk:Ask(from, to, kind, seconds, more?)        says so here, and World/Beside shows it; more = { cup }. Folk:Said(from, to, yes)
	  Folk:Row(player) -> now, best                   fires in a row, see Rows; best = hands of her scarf (global.Folk.rows[u<id>])
	  Folk:Rule(player) -> n | nil                    the rule of the cups this week (shared/Turns), while its patch is not on her belt
	  Folk:Camp(land) -> { x, z } | nil               the fire of today (clouds drink its smoke)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BigRules = require(ReplicatedStorage.Content.Big)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Cast = require(ReplicatedStorage.Systems.Folk.Cast)
local Config = require(ReplicatedStorage.Systems.Folk.Config)
local Rules = require(ReplicatedStorage.Systems.Folk.Rules)
local Turns = require(ReplicatedStorage.Systems.Folk.Turns)
require(ReplicatedStorage.Systems.Folk.Habits) -- six more brains for ring
local Asks = require(script.Asks)
local Camps = require(script.Camps)
local Cups = require(script.Cups)
local Rows = require(script.Rows)
local Swaps = require(script.Swaps)

local Folk = {
	Name = "Folk",
	Dependencies = { "Ring", "Big", "Friends", "Land", "Mount", "Bag", "Story" },
	OptionalDependencies = { "Home", "Hud", "Nests" },
	Profile = {
		Version = 1,
		Default = function()
			return {
				beaten = {},
				met = {},
				sack = false,
				opened = 0,
				things = {},
				swaps = {},
				cup = { day = 0, paid = 0, sashes = {} },
				wins = 0,
				row = { now = 0, best = 0 },
				asks = "all",
			}
		end,
	},
}

local ctx: any
local Ring, Big, Friends, Land, Mount, Bag, Story, Home, Nests
local asks: any -- one question at a time
local swaps: any
local cups: any
local camps: any
local rows: any -- from fire to fire
local spots: { [string]: any } = {} -- [champion] = { x, z }
local fights: { [string]: string } = {} -- [fight] = who
local weeks: { [string]: number } = {} -- [fight] = the week of its bow: a champion fought over Saturday 05:00 pays for the old one

local function save(player: any): any
	return ctx:Section(player)
end

local function met(player: any, who: string): any
	local all = save(player).met
	if not all[who] then
		all[who] = { day = -1, losses = 0 }
	end
	return all[who]
end

-- ─── Where they are ──────────────────────────────────────────────────────────────────

function Folk:Where(who: string): (number?, number)
	local held = ctx:Global().out[who]
	if held then
		return held.x, held.z
	end
	local one = Cast.Muchlings[who]
	if one then
		local x, z = Rules.walk(Rules.road(one.land, who), ctx:Exact())
		return x, z
	end
	local at = spots[who]
	if at then
		return at.x, at.z
	end
	return nil, 0
end

local function campOf(who: string): string?
	local land = string.match(who, "^camp_(.+)$")
	return if land and Lands.ById[land] then land else nil
end

-- He stays where he is as long as somebody is with him, and a while after.
local function hold(who: string, seconds: number)
	local x, z = Folk:Where(who)
	if x and Cast.Muchlings[who] then
		ctx:Global().out[who] = {
			x = math.round(x * 10) / 10,
			z = math.round(z * 10) / 10,
			till = ctx:Exact() + seconds,
		}
		ctx:DirtyGlobal("out", who)
	end
end

function Folk:Beaten(player: any, who: string): boolean
	return (save(player).beaten[who] or 0) > 0
end

function Folk:Sack(player: any): any
	return save(player).sack or nil
end

-- Who may invite me her: "all", "friends" or "none". "none" counts for coming to her and calling her as well (hud, Pals).
function Folk:Asking(player: any): string
	return save(player).asks
end

-- One question at a time, whoever asks it: ring asks here before a play fight. See Asks.
function Folk:MayAsk(from: any, to: any): (boolean, string?)
	return asks:May(from, to)
end

function Folk:Ask(from: any, to: any, kind: string, seconds: number, more: any?)
	asks:Ask(from, to, kind, seconds, more)
end

function Folk:Said(from: any, to: any, yes: boolean)
	asks:Said(from, to, yes)
end

-- How many fires in a row she has won just now, and at most: the length of her scarf.
function Folk:Row(player: any): (number, number)
	local row = save(player).row or { now = 0, best = 0 }
	return row.now, row.best
end

function Folk:Rule(player: any): number?
	local law = Turns.now(ctx:Now())
	return if law and not (save(player).cup.belt or {})[Turns.key(law)] then law else nil
end

function Folk:Camp(land: string): any
	local row, at = camps:At(land)
	return if row and at then { x = at.x, z = at.z } else nil
end

-- ─── A ring ──────────────────────────────────────────────────────────────────────────

-- Around the fire sits somebody's own three. They play as she plays.
local function sit(player: any, who: string, land: string): any
	local row, at = camps:At(land)
	if not row or not Mount:Near(player, at.x, at.z, Config.CAMP.NEAR) then
		ctx:Fail("Nobody is there.")
	end
	local size = math.max(1, BigRules.sizeOf(Big:Pool(player)))
	-- Whoever has just won here finds the next ones.
	local now = rows:Foe(player, land, size) or { team = row.team, habit = row.habit, size = size }
	local first = now.team[1]
	local fight, why = Ring:Start({ player }, {
		key = "f_" .. who,
		kind = "rival",
		team = table.clone(now.team),
		line = first.line,
		stuff = first.stuff,
		coat = first.coat,
		habit = now.habit,
		hops = now.hops,
		size = now.size,
	})
	if not fight then
		ctx:Fail(why or "Not just now.")
	end
	fights[fight] = who
	return { fight = fight }
end

local function greet(player: any, args: any): any
	local who = args.who
	local land = campOf(who)
	if land then
		return sit(player, who, land)
	end
	local rival, champion = Cast.Muchlings[who], Cast.Champions[who]
	local one = rival or champion
	local x, z = Folk:Where(who)
	if not one or not x or not Mount:Near(player, x, z, Config.NEAR) then
		ctx:Fail("Nobody is there.")
	end
	local mine = save(player)
	local now = ctx:Exact()
	local foe: any
	if rival then
		if mine.sack then
			ctx:Fail("Open the sack first. Somebody is in it!")
		end
		local team = Rules.team(who, rival.land, Rules.day(now), mine.opened)
		foe = {
			kind = "rival",
			team = team,
			brain = Rules.brain(rival, mine.beaten[who] or 0),
			-- As large as she could be herself, never smaller than a horse.
			size = math.max(1, BigRules.sizeOf(Big:Pool(player))),
			early = Rules.early(met(player, who).losses),
		}
	else
		if Story:Hearts(player, champion.land) < champion.hearts then
			ctx:Fail("First make this land a little happier.")
		end
		local team = {}
		for n, line in champion.team do
			team[n] = {
				line = line,
				stuff = if champion.stuffs then champion.stuffs[n] else Lands.ById[champion.land].stuff,
			}
		end
		foe = {
			kind = "champion",
			team = team,
			brain = champion.brain,
			hops = champion.n == 3, -- the third of a land swaps out whoever is tired: harder, and his habit stays readable
			size = champion.size,
			early = Rules.early(met(player, who).losses),
		}
	end
	foe.key, foe.name = "f_" .. who, one.name
	foe.line, foe.stuff = foe.team[1].line, foe.team[1].stuff
	local fight, why = Ring:Start({ player }, foe)
	if not fight then
		ctx:Fail(why or "Not just now.")
	end
	fights[fight], weeks[fight] = who, Calendar.week(ctx:Now())
	hold(who, 600)
	return { fight = fight }
end

local function pay(player: any, what: any)
	Bag:Add(player, "star", "all", what.stars, "folk")
end

-- Beaten before, and out on the roads this week: a jar of what its scarf shows, and a silver piece.
local function travel(player: any, champion: any, week: number): string?
	local coat = Rules.travels(champion, week)
	if not coat or not Nests then
		return nil
	end
	Nests:Jar(player, coat)
	Story:Sew(player, champion.land, "turned" .. champion.n)
	return coat
end

-- His prize goes to the ranch; when it is full into the bag; when that is full too he keeps it for her and tries again.
local function hand(player: any, who: string): boolean
	local things, prize = save(player).things, Cast.Champions[who].prize
	if things[who] == true then
		return false
	elseif Home and Home:Add(player, prize, 0, -30) or Bag:Add(player, "thing", prize, 1, "champion") > 0 then
		things[who] = true
	else
		things[who] = "owed"
	end
	ctx:Dirty(player, "things")
	return things[who] == true
end

-- A champion counts and pays once a real week; every ninth such win is a light of her own. After that it is for fun until Saturday.
local function crown(player: any, who: string, champion: any, row: any, result: any, week: number)
	local mine = save(player)
	if (row.week or 0) >= week then
		result.again = true
		return
	end
	row.week = week
	mine.wins = (mine.wins or 0) + 1
	local reason = "champions_" .. mine.wins
	if BigRules.GRANTS[reason] then
		Big:Grant(player, reason)
	end
	local what = Config.PAY.again
	if mine.things[who] then
		result.jar = travel(player, champion, week) or false
	else
		what = Config.PAY.champion
		result.prize = hand(player, who)
		result.owed = not result.prize
	end
	result.stars = what.stars
	pay(player, what)
end

-- The first win of a day opens the jar beside the fire; after that it is only for fun. Whoever does not win loses nothing.
local function camped(player: any, told: any, who: string, land: string)
	local row, at = met(player, who), ctx:Global().camps[land]
	local result = {
		who = who,
		won = told.won,
		draw = told.draw == true,
		sack = false,
		prize = false,
		stars = 0,
		jar = false,
	}
	if told.won and at and row.day ~= at.day then
		row.day = at.day
		result.stars = Config.PAY.rival.stars
		pay(player, Config.PAY.rival)
		if Nests then
			Nests:Jar(player, at.coat)
			result.jar = at.coat
		end
		ctx.Bus:Publish("Camp", player, { land = land, coat = at.coat })
		ctx:RequestSave(player)
	end
	if told.won and at then
		local n, best = rows:Won(player, land)
		result.row = n
		if n > 1 then -- one fire is no row
			ctx.Bus:Publish("Row", player, { n = n, best = best })
		end
	elseif not told.draw then
		rows:Lost(player)
	end
	ctx:Dirty(player)
	ctx.Net:Fire(player, "Met", result)
end

local function over(player: any, told: any)
	local who = string.match(told.foe.key or "", "^f_(.+)$")
	local land = who and campOf(who)
	if land then
		camped(player, told, who, land)
		return
	end
	local rival, champion = Cast.Muchlings[who or ""], Cast.Champions[who or ""]
	if not who or not (rival or champion) then
		return
	end
	hold(who, Config.AFTER)
	local mine, row = save(player), met(player, who)
	local today = Rules.day(ctx:Exact())
	local result = {
		who = who,
		won = told.won,
		draw = told.draw == true,
		sack = false,
		prize = false,
		stars = 0,
		jar = false,
		again = false,
	}
	if not told.won then
		-- He shows his next body a little earlier each time: nobody gets stuck on him.
		row.losses += if told.draw then 0 else 1 -- both laughed: nobody has lost
	else
		row.losses = 0
		mine.beaten[who] = (mine.beaten[who] or 0) + 1
		if rival then
			Friends:Remember(player, "rival")
			if row.day ~= today and not mine.sack then
				row.day = today
				local line, legend = Rules.sack(who, rival.land, today, mine.opened)
				local x, z = Folk:Where(who)
				mine.sack = {
					who = who,
					line = line,
					stuff = Lands.ById[rival.land].stuff,
					legend = legend,
					knots = Rules.knots(Big:Pool(player)),
					step = 1,
					x = x,
					z = z,
					home = false,
				}
				result.sack, result.stars = true, Config.PAY.rival.stars
				pay(player, Config.PAY.rival)
			end
		else
			-- a piece twice is nothing, so it may be said every time
			Story:Sew(player, champion.land, "champion" .. champion.n)
			crown(player, who, champion, row, result, weeks[told.fight] or Calendar.week(ctx:Now()))
		end
		ctx.Bus:Publish("Beaten", player, { who = who, kind = told.kind, land = (rival or champion).land })
		ctx:RequestSave(player)
	end
	ctx:Dirty(player)
	ctx.Net:Fire(player, "Met", result)
end

-- ─── The sack ────────────────────────────────────────────────────────────────────────

local function untie(player: any): any
	local mine = save(player)
	local sack = mine.sack
	if not sack or not Mount:Near(player, sack.x, sack.z, Config.NEAR) then
		ctx:Fail("Nobody is there.")
	end
	local lead = Mount:Lead(player)
	if sack.step <= #sack.knots then
		if not lead or Big:Size(lead) ~= Rules.size(sack.knots[sack.step]) then
			return { slip = "size" }
		elseif not Rules.wriggles(ctx:Exact(), Config.GRACE) then
			return { slip = "still" }
		end
		sack.step += 1
		if sack.step <= #sack.knots then
			ctx:Dirty(player, "sack")
			return { step = sack.step }
		end
	end
	local id = Friends:Join(player, {
		line = sack.line,
		stuff = sack.stuff,
		way = "freed",
		start = Config.START,
	})
	if not id then
		ctx:Dirty(player, "sack")
		ctx:Fail("Your ranch is full. The sack waits for you.")
	end
	mine.sack = false
	mine.opened += 1
	ctx:Dirty(player)
	ctx.Bus:Publish("Freed", player, { id = id, line = sack.line, stuff = sack.stuff, legend = sack.legend })
	ctx:RequestSave(player)
	return { id = id, line = sack.line, stuff = sack.stuff, legend = sack.legend }
end

-- Whoever went on without it finds it at home.
local function carry(player: any, at: any)
	local sack = save(player).sack
	if not sack then
		return
	end
	if not sack.home and at and (at.x - sack.x) ^ 2 + (at.z - sack.z) ^ 2 < Config.AWAY ^ 2 then
		return
	end
	local x, z
	if Home then
		x, z = Home:Spot(player, Config.HOME.x, Config.HOME.z)
	end
	-- The ranch gets up and walks off, or lies in another land by now: the sack goes along.
	if x and not (sack.home and (sack.x - x) ^ 2 + (sack.z - z) ^ 2 < 1) then
		sack.x, sack.z, sack.home = x, z, true
		ctx:Dirty(player, "sack")
	end
end

-- What a champion still owes comes as soon as there is room for it.
local function late(player: any)
	for who, has in save(player).things do
		if has == "owed" and Cast.Champions[who] and hand(player, who) then
			ctx.Net:Fire(player, "Owed", { who = who })
			ctx:RequestSave(player)
		end
	end
	swaps:Forget(player)
end

-- ─── Life of the system ──────────────────────────────────────────────────────────────

function Folk.Init(context)
	ctx = context
	Ring, Big, Friends = ctx:GetSystem("Ring"), ctx:GetSystem("Big"), ctx:GetSystem("Friends")
	Land, Mount, Bag = ctx:GetSystem("Land"), ctx:GetSystem("Mount"), ctx:GetSystem("Bag")
	Story, Home = ctx:GetSystem("Story"), ctx:GetSystem("Home")
	Nests = ctx:GetSystem("Nests")
	ctx:Global().out = {}
	for who, one in Cast.Champions do
		for _, spot in Land:Spots(one.land, "champion") do
			if spot.id == who then
				spots[who] = { x = spot.x, z = spot.z }
			end
		end
	end
	ctx.Net:Handle("Greet", greet)
	ctx.Net:Handle("Untie", untie)
	asks = Asks.new(ctx, {
		Mount = Mount,
		Ring = Ring,
		Home = Home,
		Hud = ctx:GetSystem("Hud"),
		deal = function(player)
			return swaps:Of(player) ~= nil
		end,
	})
	swaps = Swaps.new(ctx, { Friends = Friends, Mount = Mount, asks = asks })
	ctx.Net:Handle("Wave", function(player)
		asks:Wave(player)
		return {}
	end)
	ctx.Net:Handle("Asks", function(player, args)
		save(player).asks = args.who
		ctx:Dirty(player, "asks")
		return {}
	end)
	ctx.Net:Handle("Offer", function(player, args)
		return swaps:Offer(player, args.user)
	end)
	ctx.Net:Handle("Put", function(player, args)
		return swaps:Put(player, args.id)
	end)
	ctx.Net:Handle("Shake", function(player)
		return swaps:Shake(player)
	end)
	ctx.Net:Handle("Leave", function(player)
		return swaps:Leave(player)
	end)
	ctx.Net:Handle("Return", function(player, args)
		return swaps:Return(player, args.n)
	end)
	-- Hiding ends at once whatever is open between the two (PEOPLE.md 1).
	ctx.Bus:Subscribe("Hud.Hid", function(row)
		if row.on then
			asks:Part(row.by, row.who)
			swaps:Part(row.by, row.who)
		end
	end)
	cups = Cups.new(ctx, { Ring = Ring, Mount = Mount, Bag = Bag, Land = Land, Friends = Friends })
	camps = Camps.new(ctx, {
		Ring = Ring,
		Friends = Friends,
		Big = Big,
		Land = Land,
		sits = function(land, at)
			for id, who in fights do
				if who == "camp_" .. land then
					for _, player in ctx:Players() do
						local row = Ring:Of(player)
						if row and row.id == id then
							return true
						end
					end
				end
			end
			return rows:At(land) or #Mount:Within(at.x, at.z, Config.CAMP.GOES) > 0
		end,
	})
	Mount:RegisterNoses("folk", function(x, z, reach)
		return camps:Noses(x, z, reach)
	end)
	rows = Rows.new(ctx, { Mount = Mount, Ring = Ring, camps = camps })
	ctx.Net:Handle("Cup", function(player, args)
		return cups:Enter(player, args.cup)
	end)
	ctx.Bus:Subscribe("Ring.Over", function(player, told)
		if cups:Over(player, told) then
			return
		end
		local who = fights[told.fight]
		if who then
			over(player, told)
		end
	end)
	-- She wakes at home: the sack she has not opened yet hops once.
	if Home and Home.Morning then
		Home:Morning("sack", function(player)
			local x, z = Home:Spot(player, Config.HOME.x, Config.HOME.z)
			return if save(player).sack and x then { x = x, z = z, act = "hop" } else nil
		end)
	end
	local tick = 0
	ctx:Every(1, function()
		tick += 1
		local now = ctx:Exact()
		for who, row in ctx:Global().out do
			if row.till < now then
				ctx:Global().out[who] = nil
				ctx:DirtyGlobal("out", who)
			end
		end
		swaps:Step()
		asks:Step(ctx:Exact())
		if tick % 60 == 0 then
			local runs = {}
			for _, player in ctx:Players() do
				local row = Ring:Of(player)
				if row then
					runs[row.id] = true
				end
			end
			for id in fights do
				if not runs[id] then
					fights[id], weeks[id] = nil, nil
				end
			end
		end
		cups:Step(now)
		camps:Step(now)
		rows:Step()
		for _, player in ctx:Players() do
			if ctx:IsReady(player) then
				local at = Mount:Where(player)
				if at then
					carry(player, at)
				end
				if tick % 5 == 0 then
					late(player)
				end
			end
		end
	end)
end

-- A sack that was not open yet waits at home. (The home of today may stand somewhere else than that of yesterday.)
function Folk.PlayerAdded(player)
	if not save(player).since then
		save(player).since = Calendar.day(ctx:Now())
		ctx:Dirty(player, "since")
	end
	local sack = save(player).sack
	if sack then
		sack.home = false
		if not Lines.ById[sack.line] then
			-- Whoever was in it is no family of ours any more: somebody else has crawled in.
			local rival = Cast.Muchlings[sack.who]
			sack.line, sack.legend = Rules.sack(sack.who, rival.land, 0, save(player).opened)
		end
	end
	ctx:Session(player).swap, ctx:Session(player).asked = false, false
	ctx:Session(player).fire = false
	rows:Lost(player) -- a row ends when she leaves; the longest one stays
	rows:Show(player)
	cups:Show(player)
	ctx:DirtySession(player)
	swaps:Forget(player)
end

function Folk.PlayerRemoving(player)
	swaps:Gone(player)
	asks:Gone(player)
	cups:Gone(player)
	rows:Gone(player)
	ctx:Global().belts["u" .. player.UserId] = nil
	ctx:DirtyGlobal("belts", "u" .. player.UserId)
	camps:Leave(player)
end

return Folk
