--[[
	Story, server: what has happened to a player for the first time, the hearts of the lands, the footprints, and the one on
	the bridge. It gives nothing itself: it counts, and it opens the way when something else has failed.

	Save      step = the first step that has not happened (shared/Config STEPS) | "done",  seen = { [step] = true },
	          sewn = { [land] = bits }, silver = { [land] = bits }: the twenty pieces of a land's patch and the ten silver ones
	          (content/Hearts), prints = { [land] = true },
	          enough = { [land] = hearts it took until its Hill could be called },
	          poured = nil | { old, new } | true: the first new friend had all the light, once (server/Pour)
	          feet = true: she has come home for the first time and hopped off (HERO.md 7)
	          under = true: she has been under a Hill; until then the story asks for one (her ranch only grows after that)
	          began = when the first evening began, seconds since 1970, as long as its eye has not been seen,
	          lands = { [land] = { step = 0.., done = { [name] = true } } }: how far the story of a land is for this player
	Session   hands = { what her hands did last, before that }: a word each (shared/Pull)
	          first = { { id, x, z } }: rows of content/Firsts she could do now, the nearest first (Ahead)
	          pour = true: the one on the bridge has just come along, and all her light may go into it (Pour)
	          lambs = nil | "ruff" | "back" | "hip" | "tail": where the three lambs on her back are from (Fluff)
	Hears     Clouds.Made, Leap.Landed, Big.Sized, Ring.Over, Hold.Given, Friends.Joined, Friends.Team, Tasks.Done, Bag.Got, Home.Placed, Work.Shown, Hills.Over
	Cheat     Seen: only for films, and it pays nothing. Everything else is heard from the systems where it happened

	API
	  Story:Step(player) -> string
	  Story:Did(player, step) -> boolean            whether it has happened
	  Story:Hearts(player, land) -> number
	      0 to 10
	  Story:Needed(player, land) -> 6 to 10         so many hearts and the Hill of this land may be called: min(10, 6 + lands that have
	      had enough before it). Never more for a land that has reached it. `Heart` says `enough` in that moment
	  Story:Sew(player, land, piece) -> hearts       a piece of content/Hearts; twice is nothing, so nobody has to remember it.
	      Silver ones only when the land has given its light (ten hearts)
	  Story:Sewn(player, land, piece) -> boolean
	  Story:AddHeart(player, land, twelfths, why)     the old door: sews the next open pieces of that kind. Goes when nobody calls it
	  Story:Land(player, land) -> { step, done }     read only; whoever draws a story thing looks at this
	  Story:Turn(player, land, step, name?) -> boolean
	      the story of a land goes on: only forward; name = a part of it that is done for good. true = something new

	What the Baron did to a land, put right: server/<Land>, one module each with Do, Step and Gone (action Do goes
	to the one of the land she stands in). Toon, Fluff, Painted and Plush are there; the others follow in the same way.
	The one on the bridge belongs to one player: two in the same first evening have one each, and two friends who stand there together
	fight one after the other side by side (Party). If the ring or the hands do not
	answer, it comes along all the same, and whoever loses twice has made it laugh so much that it lies down: nobody is stuck on
	a bridge (Config TRIES, WAIT, LOSES).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Hearts = require(ReplicatedStorage.Content.Hearts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Pull = require(ReplicatedStorage.Systems.Story.Pull)
local Rules = require(ReplicatedStorage.Systems.Story.Rules)
local Ahead = require(script.Ahead)
local Back = require(script.Back)
local Fluff = require(script.Fluff)
local Jelly = require(script.Jelly)
local Greet = require(script.Greet)
local Party = require(script.Party)
local Painted = require(script.Painted)
local Plush = require(script.Plush)
local Pour = require(script.Pour)
local Prints = require(script.Prints)
local Purse = require(script.Purse)
local Toon = require(script.Toon)

local Story = {
	Name = "Story",
	Dependencies = { "Big", "Mount", "Land", "Friends", "Bag" },
	OptionalDependencies = {
		"Ring",
		"Wild",
		"Hold",
		"Home",
		"Hills",
		"Hud",
		"Plush",
		"Caps",
		"Tasks",
		"Folk",
	},
	Profile = {
		Version = 1,
		Default = function()
			return { step = "mama", sewn = {}, silver = {}, prints = {}, seen = {}, lands = {}, enough = {} }
		end,
	},
}

local FILM = "film"
local ctx, Big, Mount, Land, Friends
local foes: { [any]: any } = {} -- [player] = { key, fight, tries, lost, at = not before, won = unix, guest = in the fight of her friend }
local party: any -- who is on the bridge with whom
local joined: { [any]: number } = {}
local filmed: { [any]: number } = {} -- when the eye was last sent
local wanted: { [any]: number } = {} -- not before then she asks for a Hill again
local booked = 0 -- until then the time of somebody's first Hill is kept
local prints: any -- the footprints
local pours: any -- all the light into the first new friend
local ahead: any -- what she could do and perhaps never has
local tales: { [string]: any } = {} -- [land] = what the Baron did there

function Story:Step(player: any): string
	return ctx:Section(player).step
end

function Story:Did(player: any, step: string): boolean
	return ctx:Section(player).seen[step] == true
end

local function did(player: any, id: string)
	local save = ctx:Section(player)
	if not save or save.seen[id] then
		return
	end
	local new = Rules.did(save.seen, id)
	save.step = Rules.next(save.seen)
	ctx:Dirty(player, "seen")
	ctx:Dirty(player, "step")
	for _, step in new do
		ctx.Bus:Publish("Step", player, { step = step })
	end
	ctx:RequestSave(player)
end

-- ─── Hearts ───────────────────────────────────────────────────────────

local SILVER: { [string]: boolean } = {}
for _, row in Hearts.Silver do
	SILVER[row.id] = true
end

function Story:Hearts(player: any, land: string): number
	return Hearts.count(ctx:Section(player).sewn[land] or 0)
end

function Story:Needed(player: any, land: string): number
	return Rules.needed(ctx:Section(player).enough or {}, land)
end

function Story:Sewn(player: any, land: string, piece: string): boolean
	local save = ctx:Section(player)
	return Hearts.has((if SILVER[piece] then save.silver else save.sewn)[land] or 0, piece)
end

function Story:Sew(player: any, land: string, piece: string): number
	assert(Lands.ById[land], "no such land: " .. tostring(land))
	local save, was = ctx:Section(player), Story:Hearts(player, land)
	local silver = SILVER[piece] == true
	if silver and was < Hearts.ENOUGH then
		return was
	end
	local list = if silver then save.silver else save.sewn
	local bits, new = Hearts.sew(list[land] or 0, piece)
	if new then
		list[land] = bits
		ctx:Dirty(player, if silver then "silver" else "sewn", land)
		local hearts, enough = Story:Hearts(player, land), save.enough or {}
		local reached = not enough[land] and hearts >= Story:Needed(player, land)
		if reached then
			enough[land] = Story:Needed(player, land)
			save.enough = enough
			ctx:Dirty(player, "enough")
		end
		ctx.Bus:Publish("Heart", player, { land = land, hearts = hearts, piece = piece, enough = reached })
	end
	return Story:Hearts(player, land)
end

local KIND = {
	hill = "hill",
	champion = "champion",
	hole = "hole",
	race = "game",
	herd = "game",
	lookout = "shape",
	test = "any",
}
function Story:AddHeart(player: any, land: string, twelfths: number, why: string): number
	local open, kind = twelfths, KIND[why] or "wrong" -- of tasks: all others are something in the wrong size
	kind = if kind == "any" then nil else kind
	for _, row in Hearts.List do
		if open <= 0 then
			break
		elseif
			(not kind or string.match(row.id, "^%a+") == kind) and not Story:Sewn(player, land, row.id)
		then
			open -= math.max(row.twelfths, if kind then open else 0) -- of a named kind: one piece
			Story:Sew(player, land, row.id)
		end
	end
	return Story:Hearts(player, land)
end

function Story:Land(player: any, land: string): any
	return ctx:Section(player).lands[land] or { step = 0, done = {} }
end

function Story:Turn(player: any, land: string, step: number, name: string?): boolean
	assert(Lands.ById[land], "no such land: " .. tostring(land))
	local lands = ctx:Section(player).lands
	local row = lands[land] or { step = 0, done = {} }
	local new = step > row.step or name ~= nil and not row.done[name]
	if new then
		row.step = math.max(row.step, step)
		if name then
			row.done[name] = true
		end
		lands[land] = row
		ctx:Dirty(player, "lands", land)
		if row.step >= (Config.TOLD[land] or math.huge) then
			Story:Sew(player, land, "baron")
		end
	end
	return new
end

-- ─── The one on the bridge ───────────────────────────────────────────────────────────

-- It comes along, whoever else has or has not done his part.
local function along(player: any)
	local first = Config.FIRST
	Friends:Join(player, { line = first.line, stuff = first.stuff, way = first.way, start = first.size })
end

local function gone(player: any)
	local foe, Wild = foes[player], ctx:GetSystem("Wild")
	if foe and foe.key and Wild then
		Wild:Remove(foe.key, "story")
	end
	foes[player] = nil
end

-- It sits between the rails and has the hiccups: up it goes, and down.
local function hiccup(foe: any, Wild: any, now: number)
	if now < (foe.hic or 0) then
		return
	end
	foe.up = not foe.up
	foe.hic = now + (if foe.up then 1 else 2.5)
	Wild:Tell(foe.key, if foe.up then "boing" else "sit", 6)
end

-- Does she stand on the bridge for the same reason, with free hands?
local function ready(player: any): boolean
	local foe, Ring = foes[player], ctx:GetSystem("Ring")
	return foe ~= nil
		and not foe.won
		and foe.lost < Config.LOSES
		and Mount:Near(player, Config.BRIDGE.x, Config.BRIDGE.z, Config.NEAR)
		and not Mount:Busy(player)
		and not Ring:Of(player)
end

-- She is in the fight of somebody else on this bridge: one of them is enough in one picture, and hers comes right after.
local function visits(foe: any, Wild: any)
	foe.guest = true
	if foe.key and Wild then
		Wild:Remove(foe.key, "story")
		foe.key = nil
	end
end

-- A friend who comes a little later walks into the fight that has just begun, once for each. -> true: Ring is being asked
local function late(player: any, foe: any, Ring: any): boolean
	if foe.asks then
		return true
	end
	foe.asked = foe.asked or {}
	for other, hers in foes do
		local fight = other ~= player and hers.fight and Ring:Of(other)
		if fight and fight.id == hers.fight and not foe.asked[fight.id] and party:Friends(player, other) then
			foe.asked[fight.id], foe.asks = true, true
			task.spawn(function() -- Ring asks Roblox once more, and that takes a moment
				pcall(Ring.Enter, Ring, player, fight.id)
				foe.asks = nil
			end)
			return true
		end
	end
	return false
end

local function bridge(player: any, now: number)
	local save = ctx:Section(player)
	if not save.seen.mama or save.seen.friend then
		if foes[player] then
			gone(player)
		end
		return
	end
	local foe = foes[player]
	if not foe then
		-- Whoever has won and gone before it was in her hands: it still sits there and waits for her, and nobody fights twice.
		foe = {
			tries = 0,
			lost = if save.seen.bridge then Config.LOSES else 0,
			at = 0,
			waits = save.seen.bridge,
		}
		foes[player] = foe
	end
	local first, Wild, Ring = Config.FIRST, ctx:GetSystem("Wild"), ctx:GetSystem("Ring")
	if foe.won then
		if now >= foe.won + Config.WAIT and Mount:Busy(player) ~= "hold" then
			foe.won = now -- once more later, should the door of Friends be closed
			along(player)
		end
		return
	end
	local fight = Ring and Ring:Of(player)
	if
		fight
		and fight.id ~= foe.fight
		and not foe.guest
		and Mount:Near(player, Config.BRIDGE.x, Config.BRIDGE.z, Config.NEAR * 2)
	then
		visits(foe, Wild)
	end
	if foe.guest then
		if fight then
			return
		end
		foe.guest = nil -- and there it sits again: one for her as well
		foe.at = math.max(foe.at, now + Config.AGAIN)
	end
	if Wild and not (foe.key and Wild:Get(foe.key)) then -- it sits there and is seen from afar
		foe.key = Wild:Spawn({
			line = first.line,
			stuff = first.stuff,
			size = first.size,
			x = Config.BRIDGE.x,
			z = Config.BRIDGE.z,
			way = first.way, -- so it stays where it is put and runs from nobody
			only = player.UserId,
		})
	end
	if foe.waits and not Mount:Near(player, Config.BRIDGE.x, Config.BRIDGE.z, Config.NEAR) then
		if Wild and foe.key then
			hiccup(foe, Wild, now)
		end
		return
	end
	if foe.lost >= Config.LOSES then -- it has rolled about long enough: as after a won fight
		if now >= foe.at and not Mount:Busy(player) then
			local Hold = ctx:GetSystem("Hold")
			foe.won = now
			did(player, "bridge")
			if Hold and Hold.Offer then
				Hold:Offer(player, {
					key = foe.key,
					line = first.line,
					stuff = first.stuff,
					size = first.size,
					way = "giveBack",
					-- One body smaller, and those lights are hers to give back, however long she takes.
					lights = if foe.key and Big.Shake then Big:Shake({ player }, foe.key, 3600) else 0,
					first = true,
				})
			end
		end
		return
	end
	if now < foe.at or not Mount:Near(player, Config.BRIDGE.x, Config.BRIDGE.z, Config.NEAR) then
		Greet.over(foe)
		if Wild and foe.key then
			hiccup(foe, Wild, now)
		end
		return
	elseif Mount:Busy(player) or fight or Ring and late(player, foe, Ring) then
		return
	elseif not Greet.ready(Mount, Wild, player, foe, Config.BRIDGE, now) then
		return
	end
	foe.at = now + Config.AGAIN
	Greet.over(foe)
	local all = if Ring then party:With(player, ctx:Players(), ready) else { player }
	foe.fight = Ring
		and Ring:Start(all, {
			key = foe.key,
			line = first.line,
			stuff = first.stuff,
			size = first.size,
			kind = "wild",
			brain = first.brain,
		})
	for index, friend in all do
		if index > 1 and foe.fight and Ring:Of(friend) then
			visits(foes[friend], Wild)
		end
	end
	if not foe.fight then
		foe.tries += 1
		if foe.tries >= Config.TRIES then
			did(player, "bridge")
			foe.won = now - Config.WAIT
		end
	end
end

-- ─── The first minute ────────────────────────────────────────────────────────────────

-- Out of the film's hands, onto the grass where she sat, with her face to where the gold leads. Whoever ends it: her client that has
-- shown it, or the clock, should that client have broken on the way.
local function release(player: any)
	if Story:Did(player, "mama") then
		return
	end
	local at, to = Config.SNEEZE, Config.BARON
	Mount:Put(player, at.x, Land:Height(at.x, at.z), at.z, FILM, math.atan2(at.x - to.x, at.z - to.z))
	Mount:Give(player, FILM)
	did(player, "mama")
end

-- ─── The first Hill, and the eye ──────────────────────────────────────────────────────

local function played(player: any, now: number): number
	return ((ctx:Meta(player).playSeconds or 0) + now - (joined[player] or now)) / 60
end

-- Only in a first evening; later the gong of the world is enough. The time is booked as soon as she begins: a wonder that chose the same
-- minutes would leave her without a Hill for half an hour, and what lies under one opens the next step of her ranch. Only the kitten that
-- freezes (system warm) goes before it, and until a minute before.
local function gong(player: any, now: number)
	local save, Hills, at = ctx:Section(player), ctx:GetSystem("Hills"), Mount:Where(player)
	if Hills and save.began and not (save.seen.hill and save.under) and booked < now then
		local due = math.max(now + (Config.GONG.minutes - played(player, now)) * 60, wanted[player] or now)
		booked = Hills:Claim(due, Config.GONG.long, "first", {
			moves = function(to)
				booked = to + Config.GONG.long
			end,
			told = 60,
		}) + Config.GONG.long
	end
	if
		Hills
		and at
		and save.began
		and now >= (wanted[player] or 0)
		and Rules.gong(save.seen, played(player, now), save.under)
	then
		wanted[player] = now + Config.GONG.again
		Hills:Claim(now, 0, "first") -- it is hers now: the booking makes room for it
		booked = now + Config.GONG.long
		Hills:Want(player, Lands.at(at.x, at.z), 1, Config.GONG.within)
	end
end

-- The first time she comes home with something in her pocket: she hops off, and walks into her garden on her own feet. In the air, in
-- a fight or in somebody's hands Mount says no; then a little later.
local function feet(player: any)
	local save, Home = ctx:Section(player), ctx:GetSystem("Home")
	local site = Home and not save.feet and save.began and save.seen.pocket and Home:Site(player)
	if
		site
		and Mount.Foot
		and Mount:Near(player, site.x, site.z, Config.GARDEN)
		and Mount:Foot(player, true)
	then
		save.feet = true
		ctx:Dirty(player, "feet")
	end
end

-- She stands on her own ground: it is hers, and from now on she knows it.
local function hideout(player: any)
	local save, Home = ctx:Section(player), ctx:GetSystem("Home")
	local site = Home and save.seen.friend and not save.seen.hideout and Home:Site(player)
	if site and Mount:Near(player, site.x, site.z, Config.HOME) then
		did(player, "hideout")
	end
end

local function eye(player: any, now: number)
	local Home = ctx:GetSystem("Home")
	local minutes = played(player, now)
	local site = Home and Home:Site(player)
	if
		site
		and Rules.eye(ctx:Section(player).seen, minutes)
		and now >= (filmed[player] or 0)
		and not Mount:Busy(player)
		and Mount:Near(player, site.x, site.z, Lands.SITE / 2)
	then
		filmed[player] = now + 60 -- asked for again should the film have been missed
		ctx.Net:Fire(player, "Film", { id = "eye" })
	end
end

-- ─── What the others say ─────────────────────────────────────────────────────────────

local function listen()
	local function on(topic: string, fn: (any, any) -> ())
		ctx.Bus:Subscribe(topic, function(player, what)
			if player and ctx:Section(player) then
				fn(player, what)
			end
		end)
	end
	on("Big.Sized", function(player, what)
		local kind = string.sub(what.key, 1, 1)
		if kind == "t" then
			did(player, "touch")
		elseif kind == "m" and Friends:Of(what.key) == player.UserId then
			pours:Sized(player, what.key, what.size)
			if what.size >= 1 then
				did(player, "horse")
			end
			if what.size == 3 then
				did(player, "giant")
			end
		end
	end)
	on("Ring.Over", function(player, what)
		local foe = foes[player]
		if foe and (foe.fight == what.fight or foe.key and what.foe and what.foe.key == foe.key) then
			if what.won then
				foe.won = ctx:Exact()
				did(player, "bridge")
			else
				foe.lost += 1
				foe.at = ctx:Exact() + Config.AGAIN
				local Wild = ctx:GetSystem("Wild")
				if foe.lost >= Config.LOSES then
					foe.at = ctx:Exact() + Config.ROLLS
					if Wild and foe.key then
						Wild:Tell(foe.key, "tumble", Config.ROLLS)
					end
				end
			end
		end
	end)
	on("Hold.Given", function(player, what)
		local foe = foes[player]
		if foe and foe.won and (what.key == foe.key or not foe.key) then
			foe.won = ctx:Exact() - Config.WAIT + 2 -- Hold lets it join itself when it trusts her; the look after that is ours
		end
	end)
	on("Friends.Joined", function(player, what)
		if what.way == "mama" then
			return
		end
		-- The one on the bridge has come along: now, and only now, all her light may go into it (Pour).
		local foe = foes[player]
		if foe and foe.won and not Story:Did(player, "friend") then
			pours:Open(player)
		end
		did(player, "friend")
		-- New friends bring light, and light makes monsters grow: the first one enough for a house, the next two one each.
		local own = 0
		for _, id in Friends:List(player) do
			local one = Friends:Get(player, id)
			own += if one and one.way == "mama" then 0 else 1
		end
		for n = 1, math.clamp(own, 1, 3) do
			Big:Grant(player, if n == 1 then "friend" else "friend_" .. n)
		end
		for _, land in Lands.List do -- its family is glad at home, wherever it was met
			local n = table.find(land.homes, what.line)
			if n then
				Story:Sew(player, land.id, "family" .. n)
			end
		end
	end)
	on("Friends.Team", function(player)
		if #Friends:Team(player) >= 3 then
			did(player, "team")
		end
	end)
	on("Tasks.Done", function(player, what)
		if what.kind == "hole" then
			did(player, "hole")
		elseif what.problem then
			did(player, "gap")
		end
	end)
	on("Bag.Got", function(player, what)
		if what.kind == "thing" and what.why ~= "made" then -- the toy she makes at her hideout was in no pocket
			did(player, "pocket")
		end
	end)
	on("Home.Placed", function(player)
		did(player, "place")
	end)
	on("Work.Shown", function(player)
		did(player, "work")
	end)
	on("Hills.Over", function(player)
		did(player, "hill")
	end)
	on("Friends.Remembered", function(player, news)
		if news.kind == "hollow" then
			ctx:Section(player).under = true
		end
	end)
	for _, topic in Pull.TOPICS do
		on(topic, function(player, what)
			local verb = Pull.verb(topic, what)
			local session = verb and ctx:Session(player)
			if session then
				session.hands = Pull.after(session.hands, verb :: string)
				ctx:DirtySession(player, "hands")
			end
		end)
	end
end

function Story.Init(context)
	ctx = context
	Big, Mount = ctx:GetSystem("Big"), ctx:GetSystem("Mount")
	Land, Friends = ctx:GetSystem("Land"), ctx:GetSystem("Friends")
	listen()
	local shelf: any = { ctx = ctx, Story = Story, Big = Big, Mount = Mount, Friends = Friends, Land = Land }
	prints = Prints.new(shelf)
	shelf.Purse = Purse.new(shelf)
	pours = Pour.new(shelf)
	party, ahead = Party.new(ctx), Ahead.new(ctx, Story)
	ctx.Net:Handle("Pour", function(player)
		if not pours:Do(player) then
			ctx:Fail("Not just now.")
		end
		return {}
	end)
	tales.toon, tales.fluff = Toon.new(shelf), Fluff.new(shelf)
	tales.painted, tales.plush, tales.jelly = Painted.new(shelf), Plush.new(shelf), Jelly.new(shelf)
	ctx.Net:Handle("Do", function(player, args)
		local at = Mount:Where(player)
		local tale = at and tales[at.land]
		if not tale or Mount:Busy(player) or not tale:Do(player, args.id) then
			ctx:Fail("Not just now.")
		end
		return {}
	end)
	ctx.Net:Handle("How", function(player, args)
		local Tasks, at = ctx:GetSystem("Tasks"), Mount:Where(player)
		local row = Tasks and Tasks:Place(args.task)
		-- Only for who stands there: the lands are no list of answers.
		if not row or not at or (row.x - at.x) ^ 2 + (row.z - at.z) ^ 2 > Config.HOW ^ 2 then
			ctx:Fail("Go a little closer.")
		end
		local hint = Tasks:Hint(player, args.task) or {}
		return {
			x = hint.x,
			z = hint.z,
			size = hint.size,
			key = hint.key,
			to = hint.to,
			what = hint.what,
			set = hint.set and true or nil,
		}
	end)
	ctx.Net:Handle("Photo", function(player)
		if not Story:Did(player, "mama") then
			ctx:Fail("Not just now.")
		end
		Friends:Remember(player, "photo")
		return {}
	end)
	ctx.Net:Handle("Seen", function(player, args)
		local row = Config.ById[args.step]
		if not row or not row.film or args.step == "eye" and not filmed[player] then
			ctx:Fail("Not just now.")
		end
		if args.step == "mama" then
			release(player)
		else
			did(player, args.step)
		end
		return {}
	end)
	ctx:Every(0.5, function()
		local now = ctx:Exact()
		for _, player in ctx:Players() do
			bridge(player, now)
			hideout(player)
			prints:Step(player)
			pours:Step(player, now)
			for _, tale in tales do
				tale:Step(player, now)
			end
		end
	end)
	ctx:Every(1, function()
		ahead:Step()
	end)
	ctx:Every(2, function()
		local now = ctx:Exact()
		for _, player in ctx:Players() do
			if now - (joined[player] or now) > Config.FILM then
				release(player)
			end
			gong(player, now)
			feet(player)
			eye(player, now)
		end
	end)
end

function Story.PlayerAdded(player)
	joined[player] = ctx:Exact()
	pours:Came(player)
	party:Came(player, ctx:Players())
	-- A film the last build did not have yet, a step that was taken out: the pointer is always worked out anew.
	local save = ctx:Section(player)
	if save.seen.place then
		save.seen.hideout = true -- whoever has built there was there: the step is younger than such a save
	end
	save.step = Rules.next(save.seen)
	-- When this evening began, as if it had been played in one go: the light on her screen goes by it (client Story:Hour).
	local played = ctx:Meta(player).playSeconds or 0
	save.began = if save.seen.eye or played > 90 * 60 then nil else math.floor(joined[player] - played)
	if not save.seen.mama then
		Mount:Take(player, FILM)
		Mount:Put(player, Config.START.x, Land:Height(Config.START.x, Config.START.z), Config.START.z, FILM)
	end
	local x, z, r = Back.to(player, { ctx = ctx, Land = Land, save = save })
	if x and z then
		Mount:Put(player, x, Land:Height(x, z), z, "back", r)
	end
end

function Story.PlayerRemoving(player)
	if not Story:Did(player, "mama") then
		Mount:Give(player, FILM)
	end
	gone(player)
	prints:Gone(player)
	pours:Gone(player)
	party:Gone(player)
	for _, tale in tales do
		tale:Gone(player)
	end
	joined[player], filmed[player], wanted[player] = nil, nil, nil
end

return Story
