--[[
	Ring, server: monster battles. Who may fight, with whom, and what the world has of it; the beats themselves run in Bout, the
	rules in shared/Rules. It never asks why a fight is fought. Contract: design/wild/CONTRACTS.md; messages: shared/Contract.luau.

	Save      fights = how many she has begun: with the first ten the beat waits for her thumb
	          ties = how many she has met: the first two are slow and cost nothing
	          habit = { 68 numbers }: what she chooses after what (Brains.learn)
	          duels = { day, ["<user>"] = true }: with whom she has fought today
	          tricks = { [stuff] = true }: against which stuffs she has won or lost, so she knows their habit (Ring.Trick)


	Global    fights = { [f<n>] = { id, kind, x, z, beat, at, ends, over = false | "won" | "lost" | "draw" | "left", patient, hidden,
	                     foe = { key, line, stuff, coat, name, body, turn, max, stars, need, brain, user = false | user id,
	                             trick = it has the habit of its stuff: whoever knows it may be reminded },

	                     sides = { [u<id>] = { user, key, line, stuff, coat, body, stars, charge, may, can, answered, act, stands, team = { row } } } } }
	          	          	          law = coat | false: the weather whose law counts in it (Laws), from the bow to the end
	          owner = "u<id>": whose fight it is; help = she holds up the paw: not only friends of Roblox may walk in
	          at = the foe changes, ends = the clash, foe.turn = the beat its body is for; foe.glows, use: its trick comes
	          next beat, in this one; foe.yawns: a dreamer, it is about to be a kitten. A hidden choice is in none of them.
	          gone = the user who has left a duel; again = lost, and this wild one can be asked once more at once
	          stay = what she is if she says nothing. stands = who of hers stands there (0 = nobody), act = who answers. may = the bodies she may take now, can = those her power goes with (0: not now), both as sets: bit 0 kitten to bit 3 hill
	          

	Hears     nothing. Whoever starts a fight hears Ring.Over.

	API
	  Ring:Start(players, foe) -> id | nil, why     foe = { key, line, stuff, coat?, size, kind = "wild" | "rival" | "champion" | "friend",
	                                                team? = { { line, stuff, coat?, power? } }, brain? = a row of Brains, name?, cup? = 3 | 8,
	                                                early? = seconds its new body is seen before its time (0 to 0.8),
	                                                hops? = swaps out whoever is tired; a team row may have a `brain` of its own }
	                                                habit? = Ring:Habit of somebody: it fights as she does
	                                                a champion plays hidden, like people. Against a wild one that is no hill
	                                                her friends may hop in, but the first of hers that rests ends it (RING.md 1)
	  	  Ring:Enter(player, id) -> boolean, why        walks into a fight that is open, by the rules of Join; asks Roblox, so it may
	                                                take a moment
	  Ring:Duel(a, b, cup) -> id | nil, why         two players, hidden, the lights of the cup for both; nobody's Big moves
	  Ring:Of(player) -> row of fights | nil        Ring:Stop(id, why)        Ring:Habit(player) -> { 68 numbers }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BigRules = require(ReplicatedStorage.Content.Big)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Loves = require(ReplicatedStorage.Content.Loves)
local Bout = require(script.Bout)
local Brains = require(ReplicatedStorage.Systems.Ring.Brains)
local Config = require(ReplicatedStorage.Systems.Ring.Config)
local Laws = require(ReplicatedStorage.Systems.Ring.Laws)
local Rules = require(ReplicatedStorage.Systems.Ring.Rules)

local TableUtil = require(ReplicatedStorage.Packages.TableUtil)

local Ring = {
	Name = "Ring",
	Dependencies = { "Big", "Mount", "Friends", "Wild" },
	OptionalDependencies = { "Bag", "Clouds", "Dew", "Folk", "Hud", "Land" },
	Profile = {
		Version = 1,
		Default = function()
			return { fights = 0, ties = 0, habit = table.create(68, 0) }
		end,
	},
}

local ctx, Big, Mount, Friends, Wild, Bag, Dew, Clouds

local fights: { [string]: any } = {} -- [id] = { bout, foe, x, z, people = { [uid] = { player, ids, keys, shown } }, first }
local inside: { [any]: any } = {} -- [player] = fight
local asked: { [any]: any } = {} -- [player] = { from = player, cup, till }: who wants to play against her

local count = 0
local ORDER = {} -- land ids in the order in which they open: the later, the quicker and the cleverer are its wild ones
for _, list in { Lands.FIRST, Lands.NEXT } do
	for _, id in list do
		table.insert(ORDER, id)
	end
end

local function uidOf(player: any): string
	return "u" .. player.UserId
end

-- ─── What everybody can see ──────────────────────────────────────────────────────────

local function set(bodies: { number }): number
	local bits = 0
	for _, body in bodies do
		bits += 2 ^ body
	end
	return bits
end

-- Only what is new since the last time goes out to everybody on the server: ten fights somewhere else cost her phone nothing.
local function differ(row: any, was: any, ...: any)
	for key, value in row do
		if type(value) == "table" and type(was[key]) == "table" then
			local path = table.pack(...)
			table.insert(path, key)
			differ(value, was[key], table.unpack(path))
		elseif not TableUtil.equal(value, was[key]) then
			was[key] = TableUtil.deepCopy(value)
			local path = table.pack(...)
			table.insert(path, key)
			ctx:DirtyGlobal("fights", table.unpack(path))
		end
	end
	for key in table.clone(was) do
		if row[key] == nil then
			was[key] = nil
			local path = table.pack(...)
			table.insert(path, key)
			ctx:DirtyGlobal("fights", table.unpack(path))
		end
	end
end

local function show(fight: any)
	local bout = fight.bout
	local row = ctx:Global().fights[bout.id]
	if not row then
		return
	end
	row.beat, row.at, row.ends = bout.beat, bout.at, bout.ends
	row.patient = bout.patient -- with a second player nobody waits any more
	row.hush, row.away = bout.lull and bout.hush or false, bout.away == true
	row.gone = bout.gone or false
	row.owner, row.help = bout.rules.owner or false, fight.help == true

	row.over = if bout.phase ~= "over"
		then false
		elseif bout.draw then "draw"
		elseif bout.won == nil then "left"
		elseif bout.won then "won"
		else "lost"
	-- Nobody has won it: with one press it may begin once more. Not the one of the story, and none that belongs to an errand.
	local it = bout.phase == "over"
		and not bout.won
		and fight.held
		and not fight.first
		and Wild:Get(fight.foe.key)
	row.again = it and not it.way or false
	local foe = row.foe
	local side = bout.foe
	local at = side.team[math.max(1, side.act)]
	if bout.turned and not bout.hidden and bout.go and bout.phase == "open" then
		foe.body, foe.turn = bout.shown or bout.go.body, bout.beat
		foe.use = bout.go.use and at and at.power or false
	elseif bout.phase == "over" and side.last >= 0 then
		foe.body = side.last
	end
	foe.max, foe.stars, foe.need = side.most, if at then at.stars else side.need, side.need
	foe.glows = bout.glows
	foe.yawns = bout.yawns and bout.phase == "open"
	if not bout.foeUser then
		local open_ = bout.turned and not bout.hidden and bout.phase == "open" and bout.go
		local index = if open_ then bout.go.monster else math.max(1, Rules.next(side))
		local dress = fight.list[index]
		foe.act, foe.line, foe.stuff, foe.coat = index, dress.line, dress.stuff, dress.coat or false
		foe.stars = side.team[index].stars
		for n, one in side.team do
			foe.team[n].stars = one.stars
			foe.team[n].lights = if side.burns then one.lights else nil
		end
	end
	for uid, person in fight.people do
		local member = bout.members[uid]
		local mine = row.sides[uid]
		if member and mine then
			-- Hidden: that she has answered is seen, not what, and not with whom.
			local index = if member.go and not bout.hidden then member.go.monster else Rules.next(member.side)
			local monster = member.side.team[math.max(1, index)]
			local dress = person.team[math.max(1, index)]
			mine.act, mine.key, mine.line = index, dress.key, dress.line
			mine.stuff, mine.coat = dress.stuff, dress.coat
			if member.go and not bout.hidden then
				mine.body = member.go.body
			elseif member.side.last >= 0 then
				mine.body = member.side.last
			end
			mine.stars, mine.charge = monster.stars, monster.charge
			-- Of whoever stands there, also when another one hops in: she may think better of it.
			local stood = Rules.next(member.side)
			local asked = bout.phase == "open" and stood > 0
			local _, tricks = Rules.ready(member.side, stood)
			mine.may = if asked then set(Rules.bodies(member.side, stood)) else 0
			mine.can = if asked then set(tricks) else 0
			mine.stay = if asked then Rules.stay(member.side, stood, member.body) else 0
			mine.answered = member.go ~= nil
			-- A cup of duets: whose power would sound along.
			mine.with = if member.side.duet and stood > 0 then Rules.partner(member.side, stood) else nil
			-- What everybody sees of the wild one is enough to know it: with her power, and only with it, the body it loves pops it now.
			mine.brings = false
			if person.love and asked and not member.go and foe.turn == bout.beat and bout.go then
				local its = { body = foe.body, off = 0, use = foe.use and true or nil }
				local function pops(use: boolean?): boolean
					local answer = { body = person.love, off = 1, monster = stood, use = use }
					return Rules.pops(bout.rules, uid, answer, its)
				end
				mine.brings = table.find(tricks, person.love) ~= nil and pops(true) and not pops(nil)
			end
			-- Hidden: that a trick comes is heard when the beat is open to all.
			mine.use = if member.use and not bout.hidden then monster.power else false
			mine.stands = member.side.act -- who of hers stands there: whoever hops in for this one is a kitten. 0 = nobody
			mine.most = Rules.limit(member.side, math.max(1, stood))
			for n, one in member.side.team do
				local seat = mine.team[n]
				-- What anybody can see: its stars, the lights on its collar; and so whether it may come in, and with its trick.
				seat.stars, seat.charge = one.stars, one.charge
				seat.lights = if member.side.burns then one.lights else nil -- what it still has, where they are used up
				seat.may = bout.phase == "open" and Rules.may(member.side, n)
				local _, fits = Rules.ready(member.side, n)
				seat.can = if seat.may then set(fits) else 0
			end
		end
	end
	if fight.told then
		differ(row, fight.told, bout.id)
	else
		fight.told = TableUtil.deepCopy(row)
		ctx:DirtyGlobal("fights", bout.id)
	end
end

-- ─── Who fights ──────────────────────────────────────────────────────────────────────

-- Her three, or only the one she rides: a friend who walks in brings one.
local function team(player: any, one: boolean): { any }
	local list = {}
	for index, id in Friends:Team(player) do
		local monster = Friends:Get(player, id)
		if monster and (index == 1 or not one) and #list < 3 then
			table.insert(list, {
				id = id,
				key = Friends:Key(player, id),
				line = monster.line,
				stuff = monster.stuff,
				coat = monster.coat or false,
				power = Lines.ById[monster.line] and Lines.ById[monster.line].trick,

				stars = 0,
			})
		end
	end
	return list
end

-- The largest size her lights allow for the one in the ring, whose own lights count as free.
local function most(player: any, key: string?): number
	return BigRules.sizeOf(Big:Free(player) + (if key then BigRules.cost(Big:Size(key)) else 0))
end

-- For a cup: everybody's monsters may be everything the cup allows, and the first answer names who comes in.
local function cupSize(cup: number, law: any): number
	return BigRules.sizeOf(cup + (law and law.lights or 0))
end

local function cupSide(list: { any }, cup: number, law: any)
	return Rules.side(list, { most = cupSize(cup, law), act = 0 })
end

-- A law may say what all of them are made of.
local function dress(list: { any }, law: any)
	if law and law.stuff then
		for _, one in list do
			one.stuff = law.stuff
		end
	end
end

-- A team in the hands of the other one: only in there, and nothing of it goes into anybody's album.
local function lent(list: { any }): { any }
	local out_ = {}
	for index, one in list do
		local new = table.clone(one)
		new.id, new.key, new.stars = "lent" .. index, one.key or "lent" .. index, 0
		new.power = one.power or Lines.ById[one.line] and Lines.ById[one.line].trick
		out_[index] = new
	end
	return out_
end

local function began(fight: any, player: any)
	ctx:Section(player).fights += 1
	ctx.Bus:Publish("Began", player, { fight = fight.bout.id, kind = fight.bout.kind })
end

local function enter(fight: any, player: any, one: boolean, given: any?): (boolean, string?)
	local list = if given then given.list else team(player, one)
	if #list == 0 then
		return false, "You need a monster for that."
	elseif inside[player] or not Mount:Take(player, "ring") then
		return false, "Not just now."
	end
	local uid = uidOf(player)
	local cup = fight.cup
	dress(list, fight.law)
	-- On the bridge a friend is a kitten beside hers and nothing else (NUMBERS.md 22.2): no trick, no stuff, none of its lights.
	local guest = fight.first and next(fight.people) ~= nil
	if guest then
		for _, monster in list do
			monster.power = nil
		end
	end
	-- `last` stays empty: with the first change after the bow she may be anything, also what she is.
	local side = Rules.side(list, {
		most = if guest then 0 else most(player, list[1].key),

		act = 1,
		single = fight.single,
		kept = fight.first,
		load = if fight.bout.kind == "wild" then Rules.WILD else nil,
	})
	if fight.first then
		side.mask = 1 -- on the bridge only the kitten is lit in the first beat
	end
	if guest then
		side.team[1].stuff = nil
	end

	if cup then
		side = if given then given.side else cupSide(list, cup, fight.law)
	end
	-- How it would love to be beaten: whoever cannot be that big yet sees the heart on the largest body she can be.
	-- It asks only the one whose fight it is.
	local love = if fight.loves and next(fight.people) == nil
		then math.min(fight.loves, Rules.limit(side))
		else false

	fight.people[uid] =
		{ player = player, team = list, uid = uid, love = love, hearts = 0, hopped = {}, guest = guest }
	fight.bout:Add(uid, side, if cup then 0 else Big:Size(list[1].key))
	inside[player] = fight
	fight.company = fight.company or fight.bout.rules.owner ~= uid
	if fight.held then -- what she still has from the last time with it stays as long as this one lasts
		Big:Clock(player, fight.foe.key, Config.HOURS)
		Big:Clock(false, fight.foe.key, Config.HOURS)
	end
	local shown = {}
	for index, monster in list do
		shown[index] = {
			id = monster.id,
			line = monster.line,
			stuff = monster.stuff,
			coat = monster.coat,
			power = monster.power,

			stars = 0,
			charge = 0,
			may = false,
			can = 0,
		}
	end
	ctx:Global().fights[fight.bout.id].sides[uid] = {
		user = player.UserId,
		key = list[1].key,
		line = list[1].line,
		stuff = list[1].stuff,
		coat = list[1].coat,
		body = if cup then 0 else Big:Size(list[1].key),
		stars = 0,
		charge = 0,
		may = 0,
		can = 0,
		stay = 0,
		answered = false,
		brings = false,
		stands = 1,
		use = false,
		most = side.most,
		act = 1,
		love = love,
		team = shown,
	}
	if not fight.bout.foeUser then -- between two people it has begun when both are in (Duel)
		began(fight, player)
	end
	return true
end

-- ─── What a beat does to the world ───────────────────────────────────────────────────

local hooks = {}

function hooks.now()
	return ctx:Exact()
end

function hooks.after(seconds: number, fn)
	ctx:After(seconds, fn)
end

function hooks.changed(bout)
	local fight = fights[bout.id]
	if fight then
		show(fight)
	end
end

function hooks.most(bout, uid: string): number?
	local fight = fights[bout.id]
	local person, member = fight.people[uid], bout.members[uid]
	if fight.cup then
		return nil
	elseif person.guest then
		return 0
	end
	local index = member.side.act
	return most(person.player, if index > 0 then person.team[index].key else nil)
end

-- What the law lends for a beat. Outside of a cup it lies in her hands like every light.
function hooks.light(bout, uid: string, side: any, n: number)
	local fight = fights[bout.id]
	local person = fight.people[uid]
	if fight.cup or not person then
		if not side.shrinks then
			side.plain = side.plain or side.most
			side.most = BigRules.sizeOf(BigRules.cost(side.plain) + n)
		end
	elseif n ~= (person.lent or 0) then
		Big:Shine(person.player, n, "ring")
		person.lent = n
	end
	if person and not fight.cup then
		local index = bout.members[uid].side.act
		local key = if index > 0 then person.team[index].key else nil
		side.plain =
			BigRules.sizeOf(Big:Free(person.player) - n + (if key then BigRules.cost(Big:Size(key)) else 0))
	end
end

-- She becomes this. In a cup nobody's lights move, and nobody hears of it.
function hooks.size(bout, uid: string, index: number, size: number): (boolean, string?)
	local fight = fights[bout.id]
	if fight.cup then
		return true
	end
	local person = fight.people[uid]
	local player, key = person.player, person.team[index].key
	person.hopped[index] = true
	-- Whoever has stood there, and whoever she has only thought of, is a kitten again: one of hers has the lights at a time.
	for n, other in person.team do
		if
			n ~= index
			and Big:Size(other.key) > 0
			and (person.hopped[n] or bout.members[uid].side.act == n)
		then
			Big:SetSize(player, other.key, 0)
		end
	end
	if Big:Size(key) == size then
		return true
	end
	return Big:SetSize(player, key, size)
end

local function remember(player: any, kind: string, id: string)
	Friends:Remember(player, kind, id)
end

function hooks.sees(bout, uid: string, what: any)
	local fight = fights[bout.id]
	ctx.Net:Fire(fight.people[uid].player, "Sees", {
		fight = bout.id,
		beat = bout.beat,
		body = what.body,
		kitten = what.kitten,
	})
end

-- How many ties she has met before this one.
function hooks.ties(bout, uid: string): number
	local save = ctx:Section(fights[bout.id].people[uid].player)
	save.ties = (save.ties or 0) + 1
	return save.ties - 1
end

-- A tie. Both bodies stand there now, so everybody hears of them, also in a hidden fight.
function hooks.nose(bout, nose)
	local fight = fights[bout.id]
	local its = nose.answers.foe
	local told = {
		fight = bout.id,
		beat = bout.beat,
		at = nose.at,
		long = nose.long,
		foe = its.body,
		foeIndex = its.monster or 1,
		who = nose.who,
		sides = {},
	}
	for uid in bout.rules.sides do
		local answer = nose.answers[uid]
		if answer then
			told.sides[uid] = { body = answer.body, monster = answer.monster }
		end
	end
	for _, person in fight.people do
		ctx.Net:Fire(person.player, "Nose", told)
	end
end

-- Won or lost: from now on she knows the habit of this stuff. -> { [uid] = true } for whom it is new, or nil
local function learn(fight: any, bout: any, over: any): { [string]: boolean }?
	if not fight.trick or over ~= "us" and over ~= "foe" then
		return nil
	end
	local stuff, new = fight.foe.stuff, nil
	for uid, person in fight.people do
		local member, save = bout.members[uid], ctx:Section(person.player)
		if save and member and member.taps > 0 and not (save.tricks and save.tricks[stuff]) then
			save.tricks = save.tricks or {}
			save.tricks[stuff] = true
			new = new or {}
			new[uid] = true
			ctx:Dirty(person.player, "tricks")
			ctx.Bus:Publish("Trick", person.player, { stuff = stuff })
		end
	end
	return new
end

-- All that it had to lose it has lost in the body it loves.
local function loved(fight: any, person: any): boolean
	return person.hearts > 0 and person.hearts >= fight.foe.size
end

function hooks.beat(bout, result, answers)
	local fight = fights[bout.id]
	if bout.kind == "wild" and not fight.alone and ctx:Exact() - fight.began > Config.HELP then
		fight.help = true -- so long: the paw goes up by itself
	end
	local lights = 0
	local names, players = {}, {}

	for uid in result.sides do
		if not fight.people[uid].guest then
			table.insert(names, uid)
		end
	end
	table.sort(names)
	for _, uid in names do
		table.insert(players, fight.people[uid].player)
	end
	if result.shaken > 0 and fight.held and #players > 0 then
		local had = {}
		for index, player in players do
			had[index] = Big:Free(player)
		end
		-- On the bridge the next beat waits without end, so these must not fly home meanwhile; `out` sees to them.
		lights = Big:Shake(players, fight.foe.key, Config.HOURS) -- their clock begins when she goes (out)
		for index, uid in names do -- each of them, for whoever holds it afterwards
			local person = fight.people[uid]
			person.got = (person.got or 0) + Big:Free(players[index]) - had[index]
		end
	end
	-- Whoever sits down lets go of its lights: the next one of hers may need them.
	if not result.over and not fight.cup then
		for uid, index in result.rests do
			local person = fight.people[uid]
			if person and Big:Size(person.team[index].key) > 0 then
				Big:SetSize(person.player, person.team[index].key, 0)
			end
		end
	end
	-- First times. Whoever hits while a friend is hit has saved the friend; two powers on one beat are a duet.
	local hurt, powers = false, 0
	for _, one in result.sides do
		hurt = hurt or one.won < 0 and not one.spared
		powers += if one.power then 1 else 0
	end

	for uid, one in result.sides do
		local person = fight.people[uid]
		local id = person.team[answers[uid].monster].id
		one.id = id
		one.monster = answers[uid].monster
		local side = bout.members[uid].side
		if one.law or one.gain > 0 and side.plain and one.body > side.plain then
			one.law = true
			if Clouds and not fight.cup then
				Clouds:Use(person.player, fight.law.coat) -- outside of a cup every law is a weather
			end
		end
		if one.won > 0 and one.body == 0 and result.foe >= 2 then
			remember(person.player, "giant", id)
		end
		if one.won > 0 and hurt then
			remember(person.player, "rescue", id)
		end
		if one.power and powers > 1 then
			remember(person.player, "duet", id)
		end

		-- It pops smaller, and it was the body it loves: with the lights a heart flies.
		-- Her echo may have been that body as well.
		local hit = one.won > 0 and one.gain > 0 and one.body == person.love
		if result.shaken > 0 and person.love and (hit or one.sprung == person.love) then
			person.hearts += result.shaken
			one.hearts = person.hearts
			ctx:Global().fights[bout.id].sides[uid].hearts = person.hearts
		end
	end
	local hugs = nil -- it has become a kitten in the bodies she is loved in, every time: that is how it ends (client/Hug)
	if result.over == "us" then
		for uid, person in fight.people do
			if loved(fight, person) then
				hugs = hugs or {}
				hugs[uid] = true
			end
		end
	end
	local told = {
		fight = bout.id,
		beat = bout.beat,
		at = bout.ends,
		foe = result.foe,
		sides = result.sides,
		lost = result.lost,
		shaken = result.shaken,
		lights = lights,
		rests = result.rests,
		power = result.power or false,
		with = result.with,
		shows = result.shows,
		slid = result.slid,
		sprung = result.sprung,
		over = result.over or false,
		foeStars = result.foeStars,
		foeIndex = result.foeIndex,
		learnt = learn(fight, bout, result.over),
		hugs = hugs,
	}
	for _, person in fight.people do
		ctx.Net:Fire(person.player, "Beat", told)
	end
	return if hugs then Config.HUG elseif told.learnt then Config.TELL else nil
end

local function pay(player: any, foe: any)
	if not Bag then
		return
	end
	Bag:Add(player, "star", "all", Config.STARS[foe.size + 1], "ring")
	Bag:Add(player, "stuff", foe.stuff, Config.STUFF, "ring")
end

-- told = { won, first?, draw?, real?, helped? }
local function say(fight: any, person: any, told: any)
	local foe, player = fight.foe, person.player
	local hearts = if told.won then person.hearts else 0
	ctx.Bus:Publish("Over", player, {
		fight = fight.bout.id,
		kind = fight.bout.kind,
		won = told.won,
		draw = told.draw == true, -- both laugh, nobody has won
		fled = told.fled == true, -- she has gone before it was over
		-- The first time today that she wins over this one, and she has done something for it: only then it pays and trusts.
		-- Between people: the first real one of the day with this player, for both (NUMBERS.md 17.4).
		first = told.first == true,
		real = told.real == true, -- she tapped in at least half of the beats: only such a defeat means anything
		helped = told.helped == true, -- it was her fight, or she has given a right answer in it
		beats = fight.bout.beat,
		lights = person.got or 0,
		hearts = hearts,
		loved = told.won and loved(fight, person),
		-- Won against a wild one by one monster that stood there alone, no friend and nobody on the bench: the line of hers.
		alone = told.won
			and fight.bout.kind == "wild"
			and #person.team == 1
			and not fight.company
			and person.team[1].line,
		own = fight.first == true and not person.guest, -- the one on the bridge: it comes along whatever happens
		foe = {
			key = foe.key,
			line = foe.line,
			stuff = foe.stuff,
			coat = foe.coat or false,
			size = foe.size,
		},
	})
end

-- The first fight of the day with this player?
local function met(player: any, other: number): boolean
	local save = ctx:Section(player)
	local day = Calendar.day(ctx:Now())
	if not save.duels or save.duels.day ~= day then
		save.duels = { day = day }
	end
	local key = tostring(other)
	if save.duels[key] then
		return false
	end
	save.duels[key] = true
	return true
end

-- She goes home from it: her hands are hers again.
local function out(fight: any, uid: string)
	local person = fight.people[uid]
	fight.people[uid] = nil
	inside[person.player] = nil
	if (person.lent or 0) > 0 then
		Big:Shine(person.player, 0, "ring")
	end
	if not fight.cup then
		for index = 2, #person.team do -- whoever has hopped in walks beside her again, as a kitten; its lights are hers
			if person.hopped[index] and Big:Size(person.team[index].key) > 0 then
				Big:SetSize(person.player, person.team[index].key, 0)
			end
		end
	end
	if fight.held then -- its lights stay with her a while; hold may give them back sooner
		Big:Clock(person.player, fight.foe.key, Config.LOAN)
		if next(fight.people) == nil then
			Big:Clock(false, fight.foe.key, Config.LOAN)
		end
	end
	Mount:Give(person.player, "ring")
end

function hooks.over(bout, won: boolean?)
	local fight = fights[bout.id]
	if not fight then
		return
	end
	fights[bout.id] = nil
	local foe = fight.foe
	local people = {}
	for uid, person in fight.people do
		table.insert(people, person)
		out(fight, uid)
	end
	table.sort(people, function(a, b)
		return a.uid < b.uid
	end)
	local real = {}
	for _, person in people do
		local member = bout.members[person.uid]
		real[person.uid] = member ~= nil and member.taps * 2 >= member.beats
		person.helped = member ~= nil and (bout.rules.owner == person.uid or member.right > 0)
	end
	if fight.held then
		Wild:Free(foe.key)
	end
	ctx:Global().fights[bout.id] = nil
	ctx:DirtyGlobal("fights", bout.id)
	for _, person in people do
		local mine = won
		if bout.foeUser == person.uid and won ~= nil then
			mine = not won
		end
		local first = false
		if Dew and bout.kind == "wild" and (mine or real[person.uid]) then
			Dew:Take(person.player, "ring")
		end
		if mine and bout.kind == "wild" and person.helped then
			for _, monster in person.team do
				remember(person.player, "fight", monster.id)
			end
			first = fight.held and Wild:Meet(person.player, foe.key) or false
			if first then
				pay(person.player, foe)
			end
		elseif bout.foeUser and won ~= nil and #people == 2 then
			local other = if people[1] == person then people[2] else people[1]
			local loser = if mine then other else person
			first = real[loser.uid] and met(person.player, other.player.UserId)
		end
		say(fight, person, {
			won = mine == true,
			first = first,
			draw = bout.draw,
			real = real[person.uid],
			helped = person.helped,
		})
	end
end

-- She goes before it is over: for her it is over.
local function leave(player: any, silent: boolean?)
	local fight = inside[player]
	if fight then
		local uid = uidOf(player)
		local person = fight.people[uid]
		out(fight, uid)
		local row = ctx:Global().fights[fight.bout.id]
		if row then
			row.sides[uid] = nil
		end
		-- Who has gone is told first: in a cup the ring belongs to whoever still stands there when it is heard.
		if not silent then
			say(fight, person, { won = false, fled = true })
		end
		fight.bout:Remove(uid)
	end
end

function hooks.learn(bout, uid: string, was: number, had: number, body: number)
	local person = fights[bout.id].people[uid]
	local save = person and ctx:Section(person.player)
	if save then
		Brains.learn(save.habit, was, had, body)
	end
end

function hooks.silent(bout, uid: string)
	local fight = fights[bout.id]
	local person = fight and fight.people[uid]
	if person then
		leave(person.player)
	end
end

-- ─── Beginning ───────────────────────────────────────────────────────────────────────

-- The weather that stands over a ring when they bow, if it has a law. A cup names its turned rule (CALENDAR.md 3) by number, and then
-- the sky has no say.
local function lawOf(at: any, turned: number?): any
	if turned then
		return Laws.ByCup[turned]
	end
	local Land = ctx:GetSystem("Land")
	return Land and Laws.ByCoat[Land:WeatherAt(at.x, at.z)]
end

-- The fight and its row in the state. how = { law = a row of Laws, { held = a wild one stands still for it, first = the player, hidden, user = "u<id>" }
local function open(foe: any, side: any, at: any, how: any): string
	local shown = {}
	for index, one in foe.team or { foe } do
		shown[index] =
			{ line = one.line, stuff = one.stuff, coat = one.coat or false, stars = one.stars or 0 }
	end
	count += 1
	local id = "f" .. count
	local brain = if foe.habit then "herself" else foe.brain or Brains.of(foe.stuff)
	local size = foe.size or side.most
	local brains = {}
	local star = side.team[1].stars
	for index, one in foe.team or {} do
		brains[index] = one.brain
	end
	local old = foe.kind == "wild" and size == 3
	local trick = foe.kind == "wild" and not old and not foe.brain

	local land = table.find(ORDER, Lands.at(at.x, at.z)) or 1
	local fight = {
		foe = {
			key = foe.key or false,
			line = foe.line,
			stuff = foe.stuff,
			coat = foe.coat,
			size = size,
		},
		held = how.held,
		began = ctx:Exact(),
		alone = how.endless == true or foe.brain ~= nil, -- one of the story: nobody walks into it
		help = false, -- she holds up the paw: everybody may come
		trick = trick,

		cup = foe.cup,
		law = how.law,
		list = foe.team or { foe },

		x = at.x,
		z = at.z,
		people = {},
		bout = Bout.new(hooks, {
			id = id,
			kind = foe.kind,
			law = how.law,
			hidden = how.hidden,
			patient = how.patient,
			endless = how.endless,
			seed = ctx.Rng:Int(1, 1e9),
			foe = {
				side = side,
				brain = brain,
				user = how.user,
				early = foe.early,
				brains = brains,
				habit = foe.habit,
				hops = foe.hops,
				moody = old,
				feints = if old and land >= Config.FEINTS then 0.5 else 0,
				tells = foe.kind == "wild",

				lag = Config.lag(if brain == "first" then 1 else land, old),
			},
		}),
	}
	fights[id] = fight
	ctx:Global().fights[id] = {
		id = id,
		kind = foe.kind,
		x = at.x,
		z = at.z,
		beat = 0,
		at = 0,
		ends = 0,
		over = false,
		hidden = fight.bout.hidden,
		law = how.law and how.law.id or false,
		patient = how.patient or false,
		endless = how.endless == true,
		alone = fight.alone and how.endless ~= true, -- nobody walks into it; on the bridge a friend of Roblox may
		owner = false,
		help = false,
		foe = {
			key = foe.key or false,
			line = foe.line,
			stuff = foe.stuff,
			coat = foe.coat or false,
			name = foe.name or false,
			body = side.most,
			turn = 0,
			max = side.most,
			stars = star,
			need = side.need,
			brain = if how.user then false else brain,
			user = foe.user or false,
			trick = trick,
			cup = foe.cup or false,
			act = 1,
			use = false,
			glows = false,
			yawns = false,
			team = shown,
		},
		sides = {},
	}
	return id
end

function Ring:Start(players: { any }, foe: any): (string?, string?)
	if foe == nil then
		return nil -- the kernel calls every `Start` once, after `Init`: nobody fights yet
	end
	assert(#players > 0 and foe and foe.line and foe.kind, "a fight needs players and a foe")
	for _, player in players do
		if inside[player] then
			return nil, "Not just now."
		end
	end
	local wild = foe.kind == "wild" and type(foe.key) == "string" and string.sub(foe.key, 1, 2) == "w_"
	local at = wild and Wild:Get(foe.key)
	if wild and Wild.Waits and Wild:Waits(players[1], foe.key) then
		return nil, "Not just now." -- it lies under a blanket for her: not due yet (NUMBERS.md 21.4)
	elseif wild and not (at and Wild:Hold(foe.key, "ring")) then
		return nil, "It is busy with somebody."
	end
	at = at or Mount:Where(players[1]) or { x = 0, z = 0 }
	-- Somebody with a brain of his own is under a law only if a cup says so.
	local law = if foe.law or not foe.brain then lawOf(at, foe.law) else nil
	local size = if foe.cup then cupSize(foe.cup, law) else foe.size or at.size or 1
	local list = foe.team or { { line = foe.line, stuff = foe.stuff, coat = foe.coat } }
	if law and law.stuff then -- in there, not in the album of whoever has sent them
		local all = {}
		for index, one in list do
			all[index] = table.clone(one)
		end
		dress(all, law)
		list, foe = all, table.clone(foe)
		foe.stuff, foe.team = law.stuff, foe.team and all
	end
	local given
	if law and law.lent then
		local hers = team(players[1], false)
		if #hers == 0 then
			return nil, "You need a monster for that."
		end
		given = lent(list)
		given = { list = given, side = cupSide(given, foe.cup or BigRules.cost(size), law) }
		list, foe = lent(hers), table.clone(foe)
		foe.line, foe.stuff, foe.coat, foe.team = list[1].line, list[1].stuff, list[1].coat, list
	end
	local shy = foe.kind == "wild"
	-- Monsters of somebody have learnt their trick. Wild ones have it from the third land on, once, the old hills always,
	-- once in every body.
	local land = table.find(ORDER, Lands.at(at.x, at.z)) or 1
	local first = shy and foe.brain == "first" -- the fight on the bridge: it has bumped its head, and it waits for her
	if first then
		list[1] = table.clone(list[1])
		list[1].stars, list[1].spent = 1, true -- four beats, no fifth one
	end
	local clever = not first and (size == 3 or size > 0 and land >= Config.TRICKS)
	if not shy or clever then
		for index, one in list do
			list[index] = table.clone(one)
			list[index].power = one.power or Lines.ById[one.line] and Lines.ById[one.line].trick
			list[index].uses = if shy and size == 3 then 4 else 1
		end
	end
	local side = Rules.side(list, {
		act = 1,
		most = if wild then Big:Size(foe.key) else size,
		need = if not shy then Rules.STARS elseif size == 3 then Rules.OLD else Rules.SHAKE,
		shrinks = shy,
	})
	local id = open(foe, side, at, {
		law = law,
		held = wild,

		hidden = foe.kind == "champion",
		patient = first and Config.PATIENCE
			or shy and #players == 1 and Config.patience(ctx:Section(players[1]).fights),
		endless = first,
	})
	local fight = fights[id]
	fight.first = first
	fight.loves = shy and size > 0 and not first and Loves[foe.line] or nil -- a kitten has no lights left to lose, and no heart
	fight.single = shy and size < 3
	local why
	for index, player in players do
		-- In her very first fight nobody waits on the bench.
		local ok, no = enter(fight, player, index > 1 or first, if index == 1 then given else nil)
		why = why or no
		if not ok and index == 1 then
			fights[id] = nil
			ctx:Global().fights[id] = nil
			if wild then
				Wild:Free(foe.key)
			end
			return nil, no
		end
	end
	fight.bout:Begin()
	return id
end

-- Two friends, or two in a cup: both choose hidden, both have the same lights, nobody's Big moves.
function Ring:Duel(a: any, b: any, cup: number, turned: number?): (string?, string?)
	if a == b or inside[a] or inside[b] or Mount:Busy(a) or Mount:Busy(b) then
		return nil, "Not just now."
	end
	local list = team(b, false)
	if #list == 0 then
		return nil, "You need a monster for that."
	end
	local from, to = Mount:Where(a), Mount:Where(b)
	if not from or not to then
		return nil, "Not just now."
	end
	local at = { x = (from.x + to.x) / 2, z = (from.z + to.z) / 2 }
	local law = lawOf(at, turned)
	dress(list, law)
	local hers = nil
	if law and law.lent then
		local other = team(a, false)
		if #other == 0 then
			return nil, "You need a monster for that."
		end
		list, other = lent(other), lent(list)
		hers = { list = other, side = cupSide(other, cup, law) }
	end
	local given = { list = list, side = cupSide(list, cup, law) }
	local uid = uidOf(b)
	local lead = list[1]
	local id = open({
		kind = "friend",

		line = lead.line,
		stuff = lead.stuff,
		coat = lead.coat,
		size = cupSize(cup, law),
		user = b.UserId,
		cup = cup,
	}, given.side, at, { hidden = true, user = uid, law = law })

	local fight = fights[id]
	local ok, why = enter(fight, a, false, hers)
	if ok then
		ok, why = enter(fight, b, false, given)
		if not ok then
			out(fight, uidOf(a))
		end
	end
	if not ok then
		fights[id] = nil
		ctx:Global().fights[id] = nil
		return nil, why
	end
	began(fight, a)
	began(fight, b)
	fight.bout:Begin()
	return id
end

function Ring:Habit(player: any): { number }
	return table.clone(ctx:Section(player).habit)
end

function Ring:Of(player: any): any
	local fight = inside[player]
	return fight and ctx:Global().fights[fight.bout.id]
end

-- From the next question on each beat is so much longer: more time to look. Between people nobody is given time.
function Ring:Slow(player: any, seconds: number): boolean
	local fight = inside[player]
	if not fight or fight.bout.hidden then
		return false
	end
	fight.bout.slow = math.clamp(fight.bout.slow + seconds, 0, Config.SLOWEST)
	return true
end

function Ring:Stop(id: string, _why: string?)
	if fights[id] then
		fights[id].bout:Stop()
	end
end

-- ─── What players ask ────────────────────────────────────────────────────────────────

local function mine(player: any, id: string): any
	local fight = inside[player]
	if not fight or fight.bout.id ~= id then
		ctx:Fail("This fight is over.")
	end
	return fight
end

-- Friends of Roblox walk in; everybody else stands at the rope until the owner holds up the paw (NUMBERS.md 21.15).
local function welcome(fight: any, player: any): boolean
	local owner = fight.people[fight.bout.rules.owner]
	local Hud = ctx:GetSystem("Hud")
	if not owner then
		return false
	end
	for _, person in fight.people do -- one who does not want to see her is enough
		if Hud and Hud:Hidden(player, person.player) then
			return false
		end
	end
	local Folk = ctx:GetSystem("Folk")
	if fight.help then
		return true
	elseif Folk and Folk:Asking(owner.player) == "none" then -- nobody means nobody (PEOPLE.md 2); the paw held up is a word of its own
		return false
	end
	return ctx.Services.Players.IsFriendsWith(player, owner.player.UserId)
end

function Ring:Enter(player: any, id: string): (boolean, string?)
	local may = fights[id] and welcome(fights[id], player)
	local fight = fights[id] -- asking Roblox has taken a moment
	local inThere = 0

	for _ in fight and fight.people or {} do
		inThere += 1
	end
	local it = fight and fight.held and Wild:Get(fight.foe.key)
	if not fight or fight.bout.phase ~= "open" or fight.bout.kind ~= "wild" then
		return false, "This fight is over."
	elseif not fight.first and (fight.alone or it and it.only and it.only ~= player.UserId) then
		return false, "Not just now." -- one of the story: that is between those two
	elseif not may then
		return false, "Wait until you are called."
	elseif inThere >= Config.MOST then
		return false, "Four against one is enough."
	elseif not Mount:Near(player, fight.x, fight.z, Config.REACH * 2) then
		return false, "Go a little closer."
	end
	local ok, why = enter(fight, player, true)
	if ok then
		show(fight)
	end
	return ok, why
end

local function check(ok: boolean, why: string?)
	if not ok then
		ctx:Fail(why or "Not just now.")
	end
end

function Ring.Init(context)
	ctx = context
	Big, Mount, Friends, Wild =
		ctx:GetSystem("Big"), ctx:GetSystem("Mount"), ctx:GetSystem("Friends"), ctx:GetSystem("Wild")
	Bag, Dew, Clouds = ctx:GetSystem("Bag"), ctx:GetSystem("Dew"), ctx:GetSystem("Clouds")

	ctx:Global().fights = {}

	ctx.Net:Handle("Challenge", function(player, args)
		local row = Wild:Get(args.key)
		if not row or row.only and row.only ~= player.UserId then
			ctx:Fail("It has gone.")
		elseif row.way then
			ctx:Fail("Not just now.") -- it belongs to a chord or an errand, which has its own way to end
		elseif
			not Mount:Near(player, row.x, row.z, Config.REACH + BigRules.SIZES[row.size + 1].studs / 2)
		then
			ctx:Fail("Go a little closer.")
		end
		local id, why = Ring:Start({ player }, {
			key = args.key,
			line = row.line,
			stuff = row.stuff,
			coat = row.coat,
			size = row.size,
			kind = "wild",
		})
		check(id ~= nil, why)
		return { fight = id }
	end)
	ctx.Net:Handle("Answer", function(player, args)
		local fight = mine(player, args.fight)
		check(fight.bout:Answer(uidOf(player), args.beat, args.size))
		return { size = args.size }
	end)
	ctx.Net:Handle("Shove", function(player, args)
		check(mine(player, args.fight).bout:Shove(uidOf(player), args.beat, args.off / 1000))
	end)
	ctx.Net:Handle("Power", function(player, args)
		check(mine(player, args.fight).bout:Use(uidOf(player), args.beat))
	end)
	ctx.Net:Handle("Swap", function(player, args)
		local fight = mine(player, args.fight)
		local uid = uidOf(player)
		for index, monster in fight.people[uid].team do
			if monster.id == args.id then
				check(fight.bout:Name(uid, fight.bout.beat, index))
				return
			end
		end
		ctx:Fail("Not just now.")
	end)
	-- The paw of the wheel: only whose fight it is can call, and anywhere else it is just a sign.
	ctx.Net:Handle("Help", function(player)
		local fight = inside[player]
		if
			fight
			and fight.bout.kind == "wild"
			and not fight.alone
			and fight.bout.rules.owner == uidOf(player)
		then
			fight.help = true
			show(fight)
		end
	end)
	ctx.Net:Handle("Join", function(player, args)
		check(Ring:Enter(player, args.fight))
	end)
	-- Whoever is out of it still helps (NUMBERS.md 22.4): a loan like every other, it flies home after its 90 seconds.
	ctx.Net:Handle("Lend", function(player, args)
		local friend = ctx:PlayerByUserId(args.user)
		local fight = fights[args.fight]
		if
			not fight
			or inside[player] ~= fight
			or not friend
			or friend == player
			or inside[friend] ~= fight
		then
			ctx:Fail("This fight is over.")
		end
		local mine, hers = fight.bout.members[uidOf(player)], fight.bout.members[uidOf(friend)]
		if
			fight.cup
			or fight.bout.phase ~= "open"
			or fight.people[hers.uid].guest
			or Rules.left(mine.side) > 0
			or Rules.left(hers.side) == 0
		then
			ctx:Fail("Not just now.")
		end
		check(Big:Lend(player, friend, 1))
		fight.bout:Lit(hers.uid)
		for _, person in fight.people do
			ctx.Net:Fire(person.player, "Lent", { fight = args.fight, from = mine.uid, to = hers.uid, n = 1 })
		end
		return { free = Big:Free(player) }
	end)
	ctx.Net:Handle("Duel", function(player, args)
		local friend = ctx:PlayerByUserId(args.user)
		if not friend or friend == player then
			ctx:Fail("Your friend has gone.")
		elseif inside[player] or inside[friend] then
			ctx:Fail("Not just now.")
		end
		local at = Mount:Where(friend)
		if not at or not Mount:Near(player, at.x, at.z, Config.REACH * 2) then
			ctx:Fail("Go a little closer.")
		end
		-- How a question looks, how often it may come and whom nobody may ask, that is folk's (NUMBERS.md 21.17).
		local Folk = ctx:GetSystem("Folk")
		local now = ctx:Exact()
		local hers = asked[player]
		if hers and hers.from == friend and hers.till > now then
			asked[player] = nil -- she has asked me the same: that is a yes, to the cup she has named
			if Folk then
				Folk:Said(friend, player, true)
			end
			local Hud = ctx:GetSystem("Hud")
			if Hud and Hud:Hidden(friend, player) then -- since she has asked
				ctx:Fail("Not just now.")
			end
			local id, why = Ring:Duel(friend, player, hers.cup)
			check(id ~= nil, why)
			return { fight = id }
		end
		-- One question at a time. Folk knows which one still stands (she may have waved it off); without folk it is mine to know.
		local waits = asked[friend]
		if Folk then
			check(Folk:MayAsk(player, friend))
		elseif waits and waits.from ~= player and waits.till > now then
			ctx:Fail("Somebody is asking already.")
		end
		asked[friend] = { from = player, cup = args.cup, till = now + Config.ASK }
		if Folk then
			Folk:Ask(player, friend, "ring", Config.ASK, { cup = args.cup })
		end
		return {}
	end)

	-- Who closes the game while the last clash is still being seen has won, or lost, all the same. Said before the systems let go of
	-- her: what it brings goes through the hands of others (hold, bag).
	ctx.Bus:Subscribe("Kernel.PlayerLeaving", function(player)
		local fight = inside[player]
		if fight and fight.bout.phase == "over" then
			hooks.over(fight.bout, fight.bout.won)
		end
	end)

	ctx.Net:Handle("Stay", function(player, args)
		mine(player, args.fight).bout:Stay(uidOf(player), args.here)
	end)
	ctx.Net:Handle("Flee", function(player, args)
		-- The last clash is decided before anybody has seen it: whoever leaves then has won all the same.
		if mine(player, args.fight).bout.phase ~= "over" then
			leave(player)
		end
	end)
end

function Ring.PlayerRemoving(player)
	leave(player, true)
	for to, ask in asked do
		if to == player or ask.from == player then
			asked[to] = nil
		end
	end
end

return Ring
