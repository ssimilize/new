--[[
	Ring, server: monster battles. Who may fight, with whom, and what the world has of it; the beats themselves run in Bout, the
	rules in shared/Rules. It never asks why a fight is fought. Contract: design/wild/CONTRACTS.md; messages: shared/Contract.luau.

	Global    fights = { [f<n>] = { id, kind, x, z, beat, at, ends, over = false | "won" | "lost" | "left",
	                     foe = { key, line, stuff, coat, name, body, turn, max, stars, need, brain, user = false | user id },
	                     sides = { [u<id>] = { user, key, line, stuff, coat, body, stars, charge, may, can, answered, team = { row }, act } } } }
	          at = the foe changes, ends = the clash, foe.turn = the beat its body is for. A hidden choice is in none of them.
	          may = the bodies she may take now, can = those her power goes with (0: not now), both as sets: bit 0 kitten to bit 3 hill
	          asks = { [u<id>] = { user, cup, till } }        a friend wants to fight her

	Hears     nothing. Whoever starts a fight hears Ring.Over.

	API
	  Ring:Start(players, foe) -> id | nil, why     foe = { key, line, stuff, coat?, size, kind = "wild" | "rival" | "champion" | "friend",
	                                                team? = { { line, stuff, coat?, power? } }, brain? = a row of Brains, name?, cup? = 3 | 8 }
	  Ring:Of(player) -> row of fights | nil        Ring:Stop(id, why)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BigRules = require(ReplicatedStorage.Content.Big)
local Lines = require(ReplicatedStorage.Content.Lines)
local Memories = require(ReplicatedStorage.Content.Memories)
local Bout = require(script.Bout)
local Brains = require(ReplicatedStorage.Systems.Ring.Brains)
local Config = require(ReplicatedStorage.Systems.Ring.Config)
local Rules = require(ReplicatedStorage.Systems.Ring.Rules)

local Ring = {
	Name = "Ring",
	Dependencies = { "Big", "Mount", "Friends", "Wild" },
	OptionalDependencies = { "Bag" },
}

local ctx, Big, Mount, Friends, Wild, Bag
local fights: { [string]: any } = {} -- [id] = { bout, foe, x, z, people = { [uid] = { player, ids, keys, shown } }, first }
local inside: { [any]: any } = {} -- [player] = fight
local count = 0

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

local function show(fight: any)
	local bout = fight.bout
	local row = ctx:Global().fights[bout.id]
	if not row then
		return
	end
	row.beat, row.at, row.ends = bout.beat, bout.at, bout.ends
	row.over = if bout.phase ~= "over"
		then false
		elseif bout.won == nil then "left"
		elseif bout.won then "won"
		else "lost"
	local foe = row.foe
	local side = bout.foe
	local at = side.team[math.max(1, side.act)]
	if bout.turned and not bout.hidden and bout.go and bout.phase == "open" then
		foe.body, foe.turn = bout.go.body, bout.beat
	elseif bout.phase == "over" and side.last >= 0 then
		foe.body = side.last
	end
	foe.max, foe.stars = side.most, if at then at.stars else side.need
	for uid, person in fight.people do
		local member = bout.members[uid]
		local mine = row.sides[uid]
		if member and mine then
			local index = if member.go then member.go.monster else Rules.next(member.side)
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
			local asked = bout.phase == "open" and index > 0
			local _, tricks = Rules.ready(member.side)
			mine.may = if asked then set(Rules.bodies(member.side, index)) else 0
			mine.can = if asked then set(tricks) else 0
			mine.answered = member.go ~= nil
			for n, one in member.side.team do
				mine.team[n].stars = one.stars
			end
		end
	end
	ctx:DirtyGlobal("fights", bout.id)
end

-- ─── Who fights ──────────────────────────────────────────────────────────────────────

-- Her three, or only the one she rides: a friend who walks in brings one.
local function team(player: any, one: boolean): { any }
	local list = {}
	for index, id in Friends:Team(player) do
		local monster = Friends:Get(player, id)
		if monster and (index == 1 or not one) and #list < 3 then
			local memories = 0
			for _ in monster.memories or {} do
				memories += 1
			end
			table.insert(list, {
				id = id,
				key = Friends:Key(player, id),
				line = monster.line,
				stuff = monster.stuff,
				coat = monster.coat or false,
				name = monster.name or "",
				power = Lines.ById[monster.line] and Lines.ById[monster.line].trick,
				holds = Friends:Holds(player, id),
				uses = if memories >= #Memories.List then 2 else 1,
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

local function enter(fight: any, player: any, one: boolean): (boolean, string?)
	local list = team(player, one)
	if #list == 0 then
		return false, "You need a monster for that."
	elseif inside[player] or not Mount:Take(player, "ring") then
		return false, "Not just now."
	end
	local uid = uidOf(player)
	local cup = fight.cup
	-- `last` stays empty: with the first change after the bow she may be anything, also what she is.
	local side = Rules.side(list, { most = most(player, list[1].key), act = 1 })
	if cup then
		side = Rules.side(list, { most = BigRules.sizeOf(cup), act = 0 })
		for _, monster in side.team do
			monster.holds = 3
		end
	end
	fight.people[uid] = { player = player, team = list, uid = uid }
	fight.bout:Add(uid, side)
	inside[player] = fight
	local shown = {}
	for index, monster in list do
		shown[index] = {
			id = monster.id,
			line = monster.line,
			stuff = monster.stuff,
			coat = monster.coat,
			power = monster.power,
			holds = side.team[index].holds,
			stars = 0,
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
		answered = false,
		act = 1,
		team = shown,
	}
	ctx.Bus:Publish("Began", player, { fight = fight.bout.id, kind = fight.bout.kind })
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
	end
	local index = member.side.act
	return most(person.player, if index > 0 then person.team[index].key else nil)
end

-- She becomes this. In a cup nobody's lights move, and nobody hears of it.
function hooks.size(bout, uid: string, index: number, size: number): (boolean, string?)
	local fight = fights[bout.id]
	if fight.cup then
		return true
	end
	local person = fight.people[uid]
	local player, key = person.player, person.team[index].key
	for n, other in person.team do
		if n ~= index and Big:Size(other.key) > 0 and bout.members[uid].side.act == n then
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

function hooks.beat(bout, result, answers)
	local fight = fights[bout.id]
	local lights = 0
	local names, players = {}, {}
	for uid in result.sides do
		table.insert(names, uid)
	end
	table.sort(names)
	for _, uid in names do
		table.insert(players, fight.people[uid].player)
	end
	if result.shaken > 0 and fight.held and #players > 0 then
		lights = Big:Shake(players, fight.foe.key)
	end
	-- First times. Whoever hits while a friend is hit has saved the friend.
	local hurt = false
	for _, one in result.sides do
		hurt = hurt or one.won < 0 and not one.spared
	end
	for uid, one in result.sides do
		local person = fight.people[uid]
		local id = person.team[answers[uid].monster].id
		one.monster = answers[uid].monster
		if one.won > 0 and one.body == 0 and result.foe >= 2 then
			remember(person.player, "giant", id)
		end
		if one.won > 0 and hurt then
			remember(person.player, "rescue", id)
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
		over = result.over or false,
	}
	for _, person in fight.people do
		ctx.Net:Fire(person.player, "Beat", told)
	end
end

local function pay(player: any, foe: any)
	if not Bag then
		return
	end
	Bag:Add(player, "star", "all", Config.STARS[foe.size + 1], "ring")
	Bag:Add(player, "stuff", foe.stuff, Config.STUFF, "ring")
end

local function say(fight: any, player: any, won: boolean, first: boolean)
	local foe = fight.foe
	ctx.Bus:Publish("Over", player, {
		fight = fight.bout.id,
		kind = fight.bout.kind,
		won = won,
		first = first, -- the first time today that she wins over this one: only then it pays and trusts
		beats = fight.bout.beat,
		foe = {
			key = foe.key,
			line = foe.line,
			stuff = foe.stuff,
			coat = foe.coat or false,
			size = foe.size,
		},
	})
end

-- She goes home from it: her hands are hers again.
local function out(fight: any, uid: string)
	local person = fight.people[uid]
	fight.people[uid] = nil
	inside[person.player] = nil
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
		if mine and bout.kind == "wild" then
			for _, monster in person.team do
				remember(person.player, "fight", monster.id)
			end
			first = fight.held and Wild:Meet(person.player, foe.key) or false
			if first then
				pay(person.player, foe)
			end
		end
		say(fight, person.player, mine == true, first)
	end
end

-- She goes before it is over: for her it is over.
local function leave(player: any, silent: boolean?)
	local fight = inside[player]
	if fight then
		local uid = uidOf(player)
		out(fight, uid)
		local row = ctx:Global().fights[fight.bout.id]
		if row then
			row.sides[uid] = nil
		end
		fight.bout:Remove(uid)
		if not silent then
			say(fight, player, false, false)
		end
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
	local wild = foe.kind == "wild" and foe.key ~= nil and string.sub(foe.key, 1, 2) == "w_"
	local at = wild and Wild:Get(foe.key)
	if wild and not (at and Wild:Hold(foe.key, "ring")) then
		return nil, "It is busy with somebody."
	end
	at = at or Mount:Where(players[1]) or { x = 0, z = 0 }
	local size = foe.size or at.size or 1
	local list = foe.team or { { line = foe.line, stuff = foe.stuff, coat = foe.coat } }
	local shy = foe.kind == "wild"
	local side = Rules.side(list, {
		act = 1,
		most = if wild then Big:Size(foe.key) else size,
		need = if shy then Rules.SHAKE else Rules.STARS,
		shrinks = shy,
	})
	count += 1
	local id = "f" .. count
	local brain = foe.brain or Brains.of(foe.line)
	local fight = {
		foe = {
			key = foe.key or false,
			line = foe.line,
			stuff = foe.stuff,
			coat = foe.coat,
			size = size,
		},
		held = wild,
		x = at.x,
		z = at.z,
		people = {},
		bout = Bout.new(hooks, {
			id = id,
			kind = foe.kind,
			seed = ctx.Rng:Int(1, 1e9),
			foe = {
				side = side,
				brain = brain,
				lag = Config.lag(if brain == "first" then 1 else Big:Pool(players[1])),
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
		foe = {
			key = foe.key or false,
			line = foe.line,
			stuff = foe.stuff,
			coat = foe.coat or false,
			name = foe.name or false,
			body = side.most,
			turn = 0,
			max = side.most,
			stars = 0,
			need = side.need,
			brain = brain,
			user = false,
		},
		sides = {},
	}
	local why
	for index, player in players do
		local ok, no = enter(fight, player, index > 1)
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

function Ring:Of(player: any): any
	local fight = inside[player]
	return fight and ctx:Global().fights[fight.bout.id]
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

local function check(ok: boolean, why: string?)
	if not ok then
		ctx:Fail(why or "Not just now.")
	end
end

function Ring.Init(context)
	ctx = context
	Big, Mount, Friends, Wild =
		ctx:GetSystem("Big"), ctx:GetSystem("Mount"), ctx:GetSystem("Friends"), ctx:GetSystem("Wild")
	Bag = ctx:GetSystem("Bag")
	ctx:Global().fights = {}

	ctx.Net:Handle("Challenge", function(player, args)
		local row = Wild:Get(args.key)
		if not row or row.only and row.only ~= player.UserId then
			ctx:Fail("It has gone.")
		elseif
			not Mount:Near(player, row.x, row.z, Config.REACH + BigRules.SIZES[row.size + 1].studs / 2)
		then
			ctx:Fail("Go nearer.")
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
		-- Beside the beat of the music: four of them to a beat of the ring, so half of one is the farthest one can be.
		local half = fight.bout.long / 8
		local off = math.abs(args.off)
		check(fight.bout:Answer(uidOf(player), args.beat, args.size, off / 1000 / half, off == 999))
		return { size = args.size }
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
	ctx.Net:Handle("Join", function(player, args)
		local fight = fights[args.fight]
		local inThere = 0
		for _ in fight and fight.people or {} do
			inThere += 1
		end
		if not fight or fight.bout.phase ~= "open" or fight.bout.kind ~= "wild" then
			ctx:Fail("This fight is over.")
		elseif inThere >= Config.MOST then
			ctx:Fail("Four against one is enough.")
		elseif not Mount:Near(player, fight.x, fight.z, Config.REACH * 2) then
			ctx:Fail("Go nearer.")
		end
		check(enter(fight, player, true))
		show(fight)
	end)
	ctx.Net:Handle("Flee", function(player, args)
		mine(player, args.fight)
		leave(player)
	end)
end

function Ring.PlayerRemoving(player)
	leave(player, true)
end

return Ring
