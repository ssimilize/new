--[[
	Free play: the bot as somebody curious. No list tells it what comes next: it looks round, and what is near and other than the last
	things pulls most. So the diary says whether an evening without a leash is wide.

		local free = Free(bot, t, hands)      hands = { solve(row), meet(row), befriend(), free(), three() }  of Steps
		free(seconds, till?) -> { { kind, at, took, why? } }      why = it did not work out; she shrugs and goes on, and leaves this
		                                                          kind of place alone for today (bot.gaveup, Steps: solve)
		                                                          till() = something calls her away: she ends what she is at

	An idea is { kind, x, z, run }: a kind she can see from afar, where it is, and how it is played. Its pull: how long the way is, and
	how often she has had that kind; never the same kind twice in a row.
]]

local AGAIN = 50 -- one time more of the same is as dull as so many seconds of way
local PATIENCE = 120 -- seconds until somebody stops running after her
local DULL = 60 -- seconds without anything new (story Config.LEAD.dull)
local CALLS = 120 -- how much a call is worth, in seconds of way: she goes, unless something lies right before her feet
local SIGHT = 500 -- studs: so far away she still makes out who walks about
local LOOKS = 3 -- seconds in which she looks round after something is over
local PULLS = 480 -- studs, eight seconds as a horse: so near three things of different kinds should lie after every end (BUILD.md 6)

local VERBS = {
	["a leap"] = "leap",
	["a wild one"] = "fight",
	build = "build",
	["a wish"] = "fit",
	["a champion"] = "fight",
	["a lamp"] = "fight",
}

return function(bot, t, hands)
	local had: { [string]: number }, tried: { [string]: boolean }, turn = {}, {}, 0
	local before: string? = nil
	local called: { [string]: number } = {}
	local Pull, LEAD = t.Shared("Story", "Pull"), t.Shared("Story", "Config").LEAD
	local Lead = t.Shared("Story", "Lead")
	local forgets, knows = LEAD.forget, nil

	local function save(system: string): any
		return bot.h:Section(bot.player, system)
	end

	-- Small steps on her own hill: a free place for the next thing.
	local function put(recipe: string): boolean
		for ring = 2, 4 do
			for n = 0, 7 do
				local a = (n + turn) * math.pi / 4
				local fine = bot:Try("Home.Place", {
					recipe = recipe,
					x = math.floor(math.cos(a) * ring * 7),
					z = math.floor(math.sin(a) * ring * 7),
					turn = n % 4,
				})
				if fine then
					return true
				end
			end
		end
		return false
	end

	-- Who of hers has a trick that is a wind, and has seen enough to be a house?
	local function wind(): string?
		local Friends, Lines = bot:Sys("Friends"), t.Content("Lines")
		local blows = t.Shared("Story", "Config").TOON.WIND
		for _, id in Friends:List(bot.player) do
			if
				blows[Lines.ById[Friends:Get(bot.player, id).line].trick]
				and Friends:Holds(bot.player, id) >= 2
			then
				return id
			end
		end
		return nil
	end

	-- As a house into the street of the washing, and one great breath.
	local function blow(id: string)
		local Friends, S = bot:Sys("Friends"), t.Shared("Story", "Config").WASHING
		local old = Friends:Team(bot.player)
		if old[1] ~= id then
			local ids = { id }
			for _, other in old do
				if other ~= id and #ids < 3 then
					table.insert(ids, other)
				end
			end
			bot:Ask("Friends.Team", { ids = ids })
			bot:Wait(2)
		end
		bot:Be(2)
		bot:Walk(S.x, S.z, 40)
		bot:Ask("Powers.Cast", { x = S.x, z = S.z })
		bot:Wait(3)
		bot:Try("Friends.Team", { ids = old })
		bot:Need(
			bot:Sys("Story"):Land(bot.player, "toon").done.wind,
			"story",
			"a wind as large as a house, and the rope holds"
		)
	end

	-- Over the seam by a seesaw: her monster lands on the other end, a little early or late, and she flies.
	local function leap(board: any)
		bot:Be(if bot:Sys("Big"):Pool(bot.player) >= 3 then 2 else 1)
		bot:Walk(board.x, board.z, 12)
		local fine, got = bot:Try("Leap.Jump", { seam = board.seam, off = bot.rng:Int(-160, 160) })
		bot:Need(fine, "leap", "Leap.Jump says: " .. tostring(got))
		local flight = got.flight
		bot:Wait(flight.seconds)
		bot:Ask("Leap.Land", { flight = flight.id, stars = 24 })
		local to = bot.Lands.at(bot:At().x, bot:At().z)
		bot:Need(to == board.to, "leap", string.format("thrown to %s, landed in %s", board.to, to))
		bot:Wait(4) -- she looks about: another world
	end

	local toys, ranch = require("./Toys")(bot, t), require("./Ranch")(bot, t)
	local chances = require("./Chances")(bot, t)

	-- May she stamp somebody awake? One sunrise ahead at most, as the light on her shoulder has it (Pull.new).
	local function early(): boolean
		local Caps = bot.h:System("Caps")
		return Caps == nil or save("Caps").sun <= t.Content("Firsts").sun(bot:Unix())
	end

	local function wants(list: { any })
		local at = bot:At()
		local here = bot.Lands.at(at.x, at.z)
		local function add(
			kind: string,
			id: string,
			x: number,
			z: number,
			run: () -> (),
			verb: string?,
			near: number?,
			beyond: boolean? -- also in another land
		)
			local to = bot.Lands.at(x, z)
			if bot.stays and (to ~= bot.stays or kind == "a leap") then
				return -- an evening in one land (Small, --stay)
			elseif not tried[id] and (beyond or to == here) then
				table.insert(
					list,
					{ kind = kind, id = id, x = x, z = z, run = run, verb = verb or VERBS[kind], near = near }
				)
			end
		end

		-- What lies about: every open task that has not been done today.
		local paid, day = save("Tasks").done, bot:Unix() // bot.Lands.DAY
		local ponds = save("Tasks").ponds
		local Hills = bot.h:System("Hills")
		local up = Hills and Hills:Awake()
		for _, row in bot:Sys("Tasks"):Open(bot.Lands.at(at.x, at.z)) do
			local place = bot:Sys("Tasks"):Place(row.id)
			if up and place and place.hill == up.key then
				continue -- his nose is up there with him
			end
			if row.till or paid[row.id] == day or bot.gaveup[row.kind] then
				continue
			elseif row.kind == "pond" then -- a print in soft ground: she comes back when it is full
				if not ponds[row.id] then
					add("a footprint", row.id, row.x, row.z, function()
						bot:Be(1)
						bot:Walk(row.x, row.z, 8)
						bot:Ask("Tasks.Begin", { task = row.id })
						bot:Wait(4)
					end)
				elseif ponds[row.id].full >= 10 then
					add("task pond", row.id, row.x, row.z, function()
						hands.solve(row)
					end)
				end
			elseif bot:Awake(row.kind) or early() then
				-- Whoever sleeps is left to the sunrises, but somebody curious cannot wait for the next one.
				add("task " .. row.kind, row.id, row.x, row.z, function()
					hands.solve(row)
				end, Pull.verb("Tasks.Done", row))
			end
		end

		ranch(function(kind: string, id: string, x: number, z: number, run: () -> (), verb: string?)
			add(kind, id, x, z, run, verb, nil, true)
		end)

		-- The toys, each of them once in an evening.
		toys(here, function(kind: string, id: string, x: number, z: number, run: () -> (), verb: string?)
			if (had[if kind == "a camp" then id else kind] or 0) == 0 then -- a fire in every land: that is a row
				add(kind, id, x, z, run, verb)
			end
		end)

		-- What waits for her only now.
		chances(function(kind: string, id: string, x: number, z: number, run: () -> ())
			if (had[kind] or 0) < 2 then
				add(kind, id .. (had[kind] or 0), x, z, run)
			end
		end)

		-- The seesaws at the seams, and what is behind them.
		for _, board in bot:Sys("Leap"):Boards(here) do
			if bot.Lands.open(board.to) then
				add("a leap", "leap " .. here .. " " .. board.to, board.x, board.z, function()
					leap(board)
				end)
			end
		end

		-- Who walks about: a family that does not live with her yet. The light shows whose family is still a dark lamp on his collar.
		local dark = Pull.lamp(bot:Light())
		if dark then
			add("a lamp", "lamp" .. dark.line .. turn // 4, dark.x, dark.z, function()
				hands.meet(dark)
			end)
		end
		local known, Friends = {}, bot:Sys("Friends")
		for _, id in Friends:List(bot.player) do
			known[Friends:Get(bot.player, id).line] = true
		end
		local wild, there = bot:Wild(at, SIGHT), {}
		for _, row in wild do -- the nearest of each
			if
				not known[row.line]
				and not there[row.line]
				and not row.only
				and not row.way
				and row.size <= 2
			then
				there[row.line] = true
				add("a wild one", row.line, row.x, row.z, function()
					hands.meet(row)
				end)
			end
		end
		-- Or one she knows in a stuff her book does not have.
		local book = save("Friends").book or {}
		for _, row in wild do
			local page = row.line .. "_" .. tostring(row.stuff)
			local fits = known[row.line] and not book[page] and not there[page]
			if fits and not row.only and not row.way and row.size <= 2 then
				there[page] = true
				add("a new coat", page, row.x, row.z, function()
					hands.meet(row)
				end, "fight")
			end
		end

		-- What a tailor has sewn for her: she tries on what stands there, takes the first she can pay, and keeps it on.
		for _, row in (bot:Coats()) do
			add("a coat", row.id, row.x, row.z, function()
				bot:Walk(row.x, row.z, 8)
				bot:Wait(12)
				bot:Ask("HeroStudio.Buy", { path = row.path })
				local Look, own = t.Shared("HeroStudio", "Look"), save("HeroStudio")
				local look = Look.read(own.looks[own.on]) or Look.born(bot.player.UserId)
				local piece = t.Shared("HeroStudio", "Rows").ById[row.path]
				look.wear[piece.slot] = piece.id
				bot:Ask("HeroStudio.Save", { outfit = own.on, code = Look.code(look) })
				bot:Wait(5)
			end)
		end

		-- Whoever carries a sack along the road, and then the sack.
		local Folk, sack = bot:Sys("Folk"), save("Folk").sack
		if sack then
			add("a sack", "sack" .. sack.who, sack.x, sack.z, function()
				bot:Walk(sack.x, sack.z, 8)
				local till = bot:Now() + 40
				while save("Folk").sack do
					bot:Need(bot:Now() < till, "folk", "the sack does not open in 40 s")
					local now = save("Folk").sack
					local knot = now.knots[now.step]
					if knot then
						bot:Be(t.Shared("Folk", "Rules").size(knot))
					end
					bot:Ask("Folk.Untie", {})
					bot:Wait(0.4)
				end
			end)
		else
			for who, one in t.Shared("Folk", "Cast").Muchlings do
				local x, z = Folk:Where(who)
				if x and one.land == bot.Lands.at(at.x, at.z) then
					add("somebody with a sack", who, x, z, function()
						local till = bot:Now() + PATIENCE
						repeat
							bot:Need(bot:Now() < till, "folk", who .. " walks away from her")
							x, z = Folk:Where(who)
							bot:Toward(x, z)
						until bot:Far(x, z) < 11
						bot:Ask("Folk.Greet", { who = who })
						bot:Fight()
					end)
				end
			end
		end

		-- What the Baron did here: the biggest underpants of the world.
		local story = bot:Sys("Story"):Land(bot.player, "toon")
		local C = t.Shared("Story", "Config")
		if story.step < 4 and bot:Sys("Story"):Hearts(bot.player, "toon") >= C.TOON.HEARTS then
			for name, place in C.TOON.PLACES do
				if not story.done[name] and place.size <= 1 then
					add("the washing", "wash" .. name, place.x, place.z, function()
						hands.rope(name, place)
					end)
				end
			end
			local blower = not story.done.wind and wind()
			if blower then
				add("the washing", "washwind", C.WASHING.x, C.WASHING.z, function()
					blow(blower)
				end)
			end
		elseif story.step == 4 then
			add("the washing", "washpants", C.WASHING.x, C.WASHING.z, function()
				bot:Be(1)
				bot:Walk(C.WASHING.x, C.WASHING.z, 14)
				local down = bot:Try("Story.Do", { id = "pants" })
				if not down then
					local held = {}
					for _, loan in bot:Client("session.Big.loans") or {} do
						table.insert(held, `{loan.n} of {loan.key or loan.sky}`)
					end
					bot:Stuck(
						"story",
						"the pants do not come down, in her hand are " .. table.concat(held, ", ")
					)
				end
				bot:Wait(2)
				-- As a hill to the mill, and all of it in there, before her lights fly home.
				bot:Walk(C.MILL.x, C.MILL.z, C.TOON.POUR * 0.8)
				bot:Ask("Story.Do", { id = "pour" })
				bot:Need(
					bot:Wait(4, function()
						return bot:Sys("Story"):Land(bot.player, "toon").step >= 5
					end),
					"story",
					"poured, and the mill stays small"
				)
			end)
		elseif story.step == 5 then
			local S = C.TOON.STOLEN
			add("the washing", "washleg", S.x, S.z, function()
				bot:Be(1)
				bot:Walk(S.x, S.z, C.TOON.NEAR * 0.6, function()
					return bot:FightNow() ~= nil -- it jumps out before she is quite there
				end)
				bot:Need(
					bot:Wait(8, function()
						return bot:FightNow() ~= nil
					end),
					"story",
					"nobody comes out of the leg"
				)
				if bot:Fight() then
					bot:Hold()
					bot:Wait(20, function() -- it sat in her hands, and now it comes along
						return bot:Sys("Story"):Land(bot.player, "toon").step >= 6
					end)
				end
			end, "fight", 60)
		end

		-- Somebody with a title who takes her seriously by now.
		local Cast, Folks = t.Shared("Folk", "Cast"), bot:Sys("Folk")
		for who, one in Cast.Champions do
			local x, z = Folks:Where(who)
			if
				x
				and one.land == here
				and not Folks:Beaten(bot.player, who)
				and bot:Sys("Story"):Hearts(bot.player, here) >= one.hearts
				and (had["lost to " .. who] or 0) < 2 -- twice in one evening is enough: tomorrow she tries again
			then
				add("a champion", "champion" .. who .. (had["a champion"] or 0), x, z, function()
					bot:Walk(x, z, 11)
					bot:Ask("Folk.Greet", { who = who })
					if not bot:Fight() then
						had["lost to " .. who] = (had["lost to " .. who] or 0) + 1
					end
				end)
			end
		end

		-- One of the old ones is up: from anywhere in this land one sees it, and everybody runs there.
		local up = hands.up()
		local old = up and t.Shared("Hills", "Config").ByKey[up.key]
		if old and old.land == here and Friends:Lead(bot.player) then
			add("wake a hill", "hill" .. tostring(bot:Client("global.Hills.next")), old.x, old.z, function()
				table.clear(bot:Heard("Hills.Over"))
				local over = bot:Hill(old, 420)
				bot:Need(over == true, "hills", "not done after 7 minutes, it stopped at " .. tostring(over))
				if
					bot:Wait(6, function()
						return type(bot:Client("session.Hold.now")) == "table"
					end)
				then
					bot:Hold()
				end
			end, "hill")
		end

		-- He sleeps again: in through the door in his side, a look round, out by the same way.
		local down = bot:Client("global.Hills.hollow")
		local den = down and down.till - bot:Unix() > 60 and t.Shared("Hills", "Config").ByKey[down.key]
		if den and den.door then
			add("the Hollow", "hollow " .. den.key, den.door[1], den.door[2], function()
				bot:Be(1)
				bot:Walk(den.door[1], den.door[2], 10)
				bot:Ask("Hills.Enter")
				bot:Need(bot:At().y < -40, "hills", "through the door, and not under the ground")
				bot:Wait(25) -- she looks about
				local Hollow = t.Shared("Hills", "Hollow")
				bot:Walk(den.door[1], den.door[2], 1, function()
					return Hollow.leaves(den, bot:At().x, bot:At().z)
				end)
				bot:Ask("Hills.Enter")
				bot:Need(bot:At().y > -40, "hills", "she stands in the way out and is not let out")
			end)
		end

		-- Home: a visitor with a present, a step, a new thing for the hill.
		local Home, Rules = bot:Sys("Home"), t.Shared("Home", "Rules")
		local site = bot:Site()
		local mine, home = save("Bag"), save("Home")
		if site then
			for id, guest in home.guests do
				if guest.gift then
					add("a visitor", "guest" .. id, site.x, site.z, function()
						bot:Walk(site.x, site.z, 30)
						bot:Ask("Home.Greet", { guest = id })
						bot:Wait(4)
					end)
					break
				end
			end
			-- What somebody has finished lies on a table: she takes it whenever she comes by, and the place begins again.
			for id, place in save("Work").places do
				if type(place) == "table" and place.done then
					add("takes the work", "work" .. id .. turn // 6, site.x, site.z, function()
						bot:Walk(site.x, site.z, 20)
						bot:Ask("Work.Fetch")
						bot:Wait(3)
					end, "show")
					break
				end
			end
			-- Who visits her carries a picture over the head: that thing, so large.
			for name, wish in (bot:Client("global.Village.wishes") or {})["u" .. bot.player.UserId] or {} do
				if type(wish) == "table" and wish.slot and wish.size and not wish.met and wish.size <= 2 then
					add("a wish", "wish " .. name .. wish.wish, site.x, site.z, function()
						-- A thing beside another: when the first fits, the picture shows the second.
						local function now(): any
							return (
								(bot:Client("global.Village.wishes") or {})["u" .. bot.player.UserId] or {}
							)[name]
						end
						local one, met = wish, false
						for _ = 1, 3 do
							local slot, size = one.slot, one.size
							local piece =
								bot:Need(home.pieces[slot], "village", "wished: a thing that is not there")
							local x, z = Home:Spot(bot.player, piece.x, piece.z)
							bot:Be(1)
							bot:Walk(x, z, 14)
							bot:Ask("Big.Size", { key = Rules.key(bot.player.UserId, slot), size = size })
							bot:Wait(14, function()
								one = now()
								met = not one or one.met ~= nil
								return met or one.slot ~= slot or one.size ~= size
							end)
							if met or not one or not one.slot or not one.size then
								break
							end
						end
					end)
					break
				end
			end
			-- Two things that stand close: she tickles one, and the other falls, too.
			for slot in home.pieces do
				if #t.Shared("Chain", "Chain").run(home.pieces, slot) > 1 then
					add("a chain", "chain " .. #home.pieces .. slot, site.x, site.z, function()
						bot:Walk(site.x, site.z, 20)
						bot:Ask("Chain.Tickle", { site = site.id, slot = slot })
						bot:Wait(8)
					end)
					break
				end
			end
			local cost = Rules.cost(home.step + 1, mine.stuff)
			local rich = cost ~= nil and (mine.star.all or 0) >= cost.stars
			rich = rich and not bot:Client("session.Home.held") -- his lid stays shut: she has not been under a Hill, he has not walked
			for stuff, n in if cost then cost.stuffs else {} do
				rich = rich and (mine.stuff[stuff] or 0) >= n
			end
			if rich then
				add("a larger home", "step" .. home.step + 1, site.x, site.z, function()
					bot:Walk(site.x, site.z, 30)
					local before = Home:Lights(bot.player)
					bot:Ask("Home.Step", { to = home.step + 1 })
					bot:Wait(5)
					local now = bot:Client("session.Home.lights") or 0
					bot:Need(
						now >= before + 2,
						"home",
						before .. " lights before the step, " .. now .. " after"
					)
				end, nil, nil, true) -- he has carried it somewhere else, perhaps
			end
			for _, row in t.Content("Decor").List do
				local stars, stuff, n = Rules.price(row.id)
				if
					stars
					and stars <= (mine.star.all or 0) / 2
					and (mine.stuff[stuff] or 0) >= n
					and mine.thing[row.id] == nil
				then
					add("build", "build" .. row.id, site.x, site.z, function()
						bot:Walk(site.x, site.z, 20)
						bot:Ask("Home.Make", { id = row.id, have = 0 })
						bot:Wait(2)
						bot:Need(put(row.id), "home", "no place on her hill for " .. row.id)
						bot:Wait(8) -- she turns it, and tries it out
					end)
					break
				end
			end
		end

		-- Something to eat for whoever carries her.
		local food = next(mine.treat)
		if food then
			add("a treat", "treat" .. food, at.x, at.z, function()
				bot:Ask("Hold.Treat", { food = food, id = Friends:Lead(bot.player) })
				bot:Wait(3)
			end)
		end

		-- And her trick, at the thing beside her.
		local thing = bot:Sys("Land"):Things(at.x, at.z, 60)[1]
		if thing then
			add("a trick", "trick" .. turn // 8, thing.x, thing.z, function()
				bot:Be(1)
				bot:Ask("Powers.Cast", { x = thing.x, z = thing.z, key = thing.key })
				bot:Wait(3)
			end)
		end
	end

	local led: any = nil

	return function(seconds: number, calls: (() -> boolean)?): { any }
		led = led or bot.follows and require("./Led").new(bot, t, called) or nil
		local till, notes = bot:Now() + seconds, {}
		while bot:Now() < till and not (calls and calls()) do
			local list = {}
			wants(list)
			-- What the light on her shoulder and the marks do: nothing of what her hands did twice already, if something else is near.
			local tired, other = Pull.tired((bot:Client("session.Story") or {}).hands), false
			for _, idea in list do
				other = other or idea.verb ~= tired and idea.kind ~= before and bot:Far(idea.x, idea.z) < 350
			end
			-- Nothing has been new for a minute: the light flies to what she has never done, and a star goes up over it (Pull.new).
			local call = bot:Light(called)
			if bot:Now() > forgets then -- as the light itself does (story client, lead)
				forgets = bot:Now() + LEAD.forget
				Lead.forget(called, false)
			end
			local n = Pull.known(call)
			if n ~= knows then
				knows = n
				Lead.forget(called, true)
			end
			local dull = call.quiet >= DULL
			local light = dull and Pull.where(call) or nil
			call = if light and light.what then light else nil -- something new; else what the light shows then
			local key = light and (Pull.key(light) or light.id)
			if key then
				called[key] = (called[key] or 0) + 1
			end
			local goes = call or light -- she follows it wherever it flies, also to what is not new
			if goes then
				if goes.whom then
					bot.company[goes.whom] = true
				end
				local to = bot.Lands.at(goes.x, goes.z)
				if not bot.stays and not led and to ~= bot.Lands.at(bot:At().x, bot:At().z) then -- over the border, and there she looks round again
					table.insert(list, {
						kind = "over the border",
						id = "over " .. to,
						x = goes.x,
						z = goes.z,
						run = function() end,
					})
				elseif not led and bot:Far(goes.x, goes.z) > SIGHT then -- further than she sees: she rides after it, and then she sees what it is
					table.insert(list, {
						kind = "looks round",
						id = "after it",
						x = goes.x,
						z = goes.z,
						near = 80,
						follows = true,
						run = function() end,
					})
				end
			end
			if light and light.id == "stones" and not led then -- nothing else lies there: the call itself is what she does
				table.insert(list, {
					kind = "calls a hill",
					id = light.key,
					x = light.x,
					z = light.z,
					run = function()
						bot:Stones(light)
					end,
				})
			end
			local goal: any = nil
			if bot.stays then
				local kinds, n = {}, 0
				for _, idea in list do
					if not kinds[idea.kind] and idea.kind ~= before and bot:Far(idea.x, idea.z) < PULLS then
						kinds[idea.kind] = true
						n += 1
					end
				end
				bot.thin = bot.thin or {}
				table.insert(bot.thin, { at = bot:Now(), n = n })
			end
			local best, least = nil, math.huge
			local seen = {} -- --eyes: what lies further away she does not know of, unless the light or a cap leads there
			for _, idea in list do
				local to = call or light
				local led_ = to and math.abs(idea.x - to.x) + math.abs(idea.z - to.z) < 12
				local calls = idea.kind == "wake a hill"
					or idea.kind == "under a cap"
					or idea.kind == "a larger home"
				if not bot.eyes or led_ or calls or bot:Far(idea.x, idea.z) < bot.eyes then
					table.insert(seen, idea)
				end
			end
			for _, pool in { seen, list } do
				for _, idea in if best then {} else pool do
					local way = bot:Far(idea.x, idea.z) / 50
					local worth = way + AGAIN * (had[idea.kind] or 0)
					if idea.kind == "wake a hill" or idea.kind == "under a cap" then
						worth -= 2 * CALLS
					elseif idea.kind == "a larger home" then
						worth -= CALLS -- she has saved for it, and the light says so too
					end
					local to = call or light
					if to and math.abs(idea.x - to.x) + math.abs(idea.z - to.z) < 12 then
						local fresh = idea.verb == "fight" or idea.follows -- a face she has never seen is not the same again
						worth = if fresh then way - CALLS else worth - CALLS
					end
					if
						idea.kind ~= before
						and worth < least
						and not (tired and other and idea.verb == tired)
					then
						best, least = idea, worth
					end
				end
			end
			if led then
				best, goal = led:Next(list)
				if goal and not best then -- she goes there, and stands before it
					local far = bot:Far(goal.x, goal.z)
					local fine = pcall(bot.Walk, bot, goal.x, goal.z, 20)
					bot:Doing("looks round")
					if fine and far > 40 then
						led:_step() -- and what does she see from here?
					elseif fine then
						led:Empty(goal)
					else
						led:Ended(goal, "no way there")
					end
					bot:Wait(LOOKS)
					continue
				elseif not goal then
					bot:Wait(LOOKS)
					continue
				end
			end
			if dull then
				local to = call or light
				local row = {
					at = bot:Now(),
					what = if call then call.what elseif light then "only " .. light.id else "nothing at all",
					far = if to then bot:Far(to.x, to.z) else 0,
					took = best and best.kind,
				}
				bot.calls = bot.calls or {}
				table.insert(bot.calls, row)
			end
			bot:Need(best, "story", "nothing pulls any more, " .. bot:Place())
			turn += 1
			hands.free()
			-- Mostly the fast body; now and then the large one, because one sees more from up there.
			local far = bot:Far(best.x, best.z)
			bot:Doing("ride")
			local began = bot:Now()
			local fine, problem = pcall(function()
				if far > 60 then
					bot:Be(
						if turn % 3 == 0 and bot:Sys("Big"):Pool(bot.player) >= 3 and far < 300 then 2 else 1
					)
				end
				bot:Walk(
					best.x,
					best.z,
					best.near or if best.kind == "a wild one" or best.kind == "a lamp" then 60 else 26
				)
				bot:Doing(best.kind)
				best.run()
			end)
			if led then
				led:Ended(
					goal,
					if fine then nil elseif type(problem) == "table" then problem.why else tostring(problem)
				)
			end
			local note: any = { kind = best.kind, id = best.id, at = began, took = bot:Now() - began }
			if not fine then
				tried[best.id] = true -- not today
				note.system = if type(problem) == "table" then problem.system else "?"
				note.why = if type(problem) == "table" then problem.why else tostring(problem)
				bot.vain = bot.vain or {} -- for a whole week of it (Small)
				table.insert(bot.vain, string.format("%s: %s (%s)", best.kind, note.why, note.system))
				bot:Try("Tasks.Leave")
			end
			table.insert(notes, note)
			before, had[best.kind] = best.kind, (had[best.kind] or 0) + 1
			if best.id ~= best.kind then
				had[best.id] = (had[best.id] or 0) + 1
			end
			hands.free()
			bot:Doing("looks round")
			bot:Wait(bot.looks or LOOKS)
		end
		-- Wherever she has got to: home is in Toon.
		local at = bot:At()
		for _, board in if bot.stays then {} else bot:Sys("Leap"):Boards(bot.Lands.at(at.x, at.z)) do
			if board.to == "toon" and board.land ~= "toon" then
				leap(board)
				break
			end
		end
		return notes
	end
end
