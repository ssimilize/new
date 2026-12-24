--[[
	Story, server: what has happened to a player for the first time, the hearts of the lands, the footprints, and the one on
	the bridge. It gives nothing itself: it counts, and it opens the way when something else has failed.

	Save      step = the first step that has not happened (shared/Config STEPS) | "done",  seen = { [step] = true },
	          twelfths = { [land] = 0..120 }, prints = { [land] = true },
	          lands = { [land] = { step = 0.., done = { [name] = true } } }: how far the story of a land is for this player
	Hears     Big.Sized, Ring.Over, Hold.Given, Friends.Joined, Friends.Team, Tasks.Done, Bag.Got, Home.Placed, Work.Shown, Hills.Over
	Cheat     Seen: only for films, and it pays nothing. Everything else is heard from the systems where it happened

	API
	  Story:Step(player) -> string
	  Story:Did(player, step) -> boolean            whether it has happened
	  Story:Hearts(player, land) -> number
	      0 to 10
	  Story:AddHeart(player, land, twelfths, why) -> number
	      -> hearts of this land. The caller sees to it that each reason counts once
	  Story:Land(player, land) -> { step, done }     read only; whoever draws a story thing looks at this
	  Story:Turn(player, land, step, name?) -> boolean
	      the story of a land goes on: only forward; name = a part of it that is done for good. true = something new

	The one on the bridge belongs to one player: two in the same first evening have one each. If the ring or the hands do not
	answer, it comes along all the same: nobody is stuck on a bridge (Config TRIES, WAIT).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Rules = require(ReplicatedStorage.Systems.Story.Rules)

local Story = {
	Name = "Story",
	Dependencies = { "Big", "Mount", "Land", "Friends", "Bag" },
	OptionalDependencies = { "Ring", "Wild", "Hold", "Home" },
	Profile = {
		Version = 1,
		Default = function()
			return { step = "mama", twelfths = {}, prints = {}, seen = {}, lands = {} }
		end,
	},
}

local FILM = "film"
local ctx, Big, Mount, Land, Friends
local foes: { [any]: any } = {} -- [player] = { key, fight, tries, at = not before, won = unix }
local joined: { [any]: number } = {}
local filmed: { [any]: number } = {} -- when the eye was last sent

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

-- ─── Hearts and footprints ───────────────────────────────────────────────────────────

function Story:Hearts(player: any, land: string): number
	return Rules.hearts(ctx:Section(player).twelfths[land])
end

function Story:AddHeart(player: any, land: string, twelfths: number, _why: string): number
	assert(Lands.ById[land], "no such land: " .. tostring(land))
	local all = ctx:Section(player).twelfths
	local was = Rules.hearts(all[land])
	all[land] = Rules.add(all[land], twelfths)
	ctx:Dirty(player, "twelfths", land)
	local now = Rules.hearts(all[land])
	if now > was then
		ctx.Bus:Publish("Heart", player, { land = land, hearts = now })
	end
	return now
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
	end
	return new
end

-- The footprint of a land lies there for everybody; found is it by who has its hearts and stands in it with a body that
-- has room there: a hill in the lake, a kitten in the pinhead.
local function prints(player: any)
	local at, save = Mount:Where(player), ctx:Section(player)
	if not at or save.prints[at.land] or Story:Hearts(player, at.land) < Config.PRINT then
		return
	end
	local key, spot = Mount:Lead(player), Land:Spots(at.land, "print")[1]
	if not spot or not key or not Rules.fits(Big:Size(key), spot.r) then
		return
	end
	local reach = math.max(Config.PRINT_LEAST, spot.r * 0.7)
	if (at.x - spot.x) ^ 2 + (at.z - spot.z) ^ 2 <= reach * reach then
		save.prints[at.land] = true
		ctx:Dirty(player, "prints", at.land)
		Friends:Remember(player, "print")
		ctx.Bus:Publish("Print", player, { land = at.land })
	end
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
		foe = { tries = 0, at = 0 }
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
	if Wild and not (foe.key and Wild:Get(foe.key)) then -- it sits there and is seen from afar
		foe.key = Wild:Spawn({
			line = first.line,
			stuff = first.stuff,
			size = first.size,
			x = Config.BRIDGE.x,
			z = Config.BRIDGE.z,
			only = player.UserId,
		})
	end
	if now < foe.at or not Mount:Near(player, Config.BRIDGE.x, Config.BRIDGE.z, Config.NEAR) then
		return
	elseif Mount:Busy(player) or Ring and Ring:Of(player) then
		return
	end
	foe.at = now + Config.AGAIN
	foe.fight = Ring
		and Ring:Start({ player }, {
			key = foe.key,
			line = first.line,
			stuff = first.stuff,
			size = first.size,
			kind = "wild",
			brain = first.brain,
		})
	if not foe.fight then
		foe.tries += 1
		if foe.tries >= Config.TRIES then
			did(player, "bridge")
			foe.won = now - Config.WAIT
		end
	end
end

-- ─── The eye ─────────────────────────────────────────────────────────────────────────

local function eye(player: any, now: number)
	local Home = ctx:GetSystem("Home")
	local minutes = ((ctx:Meta(player).playSeconds or 0) + now - (joined[player] or now)) / 60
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
			if what.size >= 1 then
				did(player, "horse")
			end
			if what.size == 3 then
				did(player, "giant")
			end
		end
	end)
	on("Ring.Over", function(player, what)
		local at = Mount:Where(player)
		if what.won and at then
			Story:AddHeart(player, at.land, Config.FIGHT, "fight")
		end
		local foe = foes[player]
		if foe and (foe.fight == what.fight or foe.key and what.foe and what.foe.key == foe.key) then
			if what.won then
				foe.won = ctx:Exact()
				did(player, "bridge")
			else
				foe.at = ctx:Exact() + Config.AGAIN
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
		did(player, "friend")
		Big:Grant(player, "friend")
		local same = 0
		for _, id in Friends:List(player) do
			same += if Friends:Get(player, id).line == what.line then 1 else 0
		end
		local at = Mount:Where(player)
		if at and same == 1 and table.find(Lands.ById[at.land].homes, what.line) then
			Story:AddHeart(player, at.land, Config.FAMILY, "family")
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
		elseif not Config.NO_GAP[what.kind] then
			did(player, "gap")
		end
	end)
	on("Bag.Got", function(player, what)
		if what.kind == "thing" then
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
end

function Story.Init(context)
	ctx = context
	Big, Mount = ctx:GetSystem("Big"), ctx:GetSystem("Mount")
	Land, Friends = ctx:GetSystem("Land"), ctx:GetSystem("Friends")
	listen()
	ctx.Net:Handle("Seen", function(player, args)
		local row = Config.ById[args.step]
		if not row or not row.film or args.step == "eye" and not filmed[player] then
			ctx:Fail("Not just now.")
		end
		if args.step == "mama" and not Story:Did(player, "mama") then
			Mount:Put(
				player,
				Config.SNEEZE.x,
				Land:Height(Config.SNEEZE.x, Config.SNEEZE.z),
				Config.SNEEZE.z,
				FILM
			)
			Mount:Give(player, FILM)
		end
		did(player, args.step)
		return {}
	end)
	ctx:Every(0.5, function()
		local now = ctx:Exact()
		for _, player in ctx:Players() do
			bridge(player, now)
		end
	end)
	ctx:Every(2, function()
		local now = ctx:Exact()
		for _, player in ctx:Players() do
			prints(player)
			eye(player, now)
		end
	end)
end

function Story.PlayerAdded(player)
	joined[player] = ctx:Exact()
	-- A film the last build did not have yet, a step that was taken out: the pointer is always worked out anew.
	local save = ctx:Section(player)
	save.step = Rules.next(save.seen)
	if not save.seen.mama then
		Mount:Take(player, FILM)
		Mount:Put(player, Config.START.x, Land:Height(Config.START.x, Config.START.z), Config.START.z, FILM)
	end
end

function Story.PlayerRemoving(player)
	if not Story:Did(player, "mama") then
		Mount:Give(player, FILM)
	end
	gone(player)
	joined[player], filmed[player] = nil, nil
end

return Story
