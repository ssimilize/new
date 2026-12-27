--[[
	The table of the first evening, step by step, as a player would do it. Each step ends by looking at what it should have
	brought: at the story (has it happened?), at the pool, at the bag, at home.
]]

local Free = require("./Free")

return function(bot, t)
	local Config = t.Shared("Story", "Config")

	local function story(step: string)
		local done = bot:Wait(3, function()
			return bot:Sys("Story"):Did(bot.player, step)
		end)
		bot:Need(done, "story", "it happened, and the story does not know: " .. step)
	end
	local function pool(): number
		return bot:Sys("Big"):Pool(bot.player)
	end
	local function three()
		if pool() < 3 then
			bot:Help("3 lights", function()
				bot:Sys("Big"):Grant(bot.player, "friend")
			end)
		end
	end
	local function free()
		local Mount = bot:Sys("Mount")
		local why = Mount:Busy(bot.player)
		if why then
			bot:Help("let go by " .. why, function()
				local Ring = bot.h:System("Ring")
				local fight = Ring and Ring:Of(bot.player)
				if fight then
					Ring:Stop(fight.id, "bot")
				end
				Mount:Give(bot.player, why)
			end)
		end
	end
	local function thing(size: number, far: number?): any
		local at, best, least = bot:At(), nil, far or 700
		for _, row in bot:Sys("Land"):Things(at.x, at.z, least) do
			local away = bot:Far(row.x, row.z)
			if row.natural == size and away < least and bot:Sys("Big"):Size(row.key) == size then
				best, least = row, away
			end
		end
		return bot:Need(best, "land", "no thing of size " .. size .. " within " .. (far or 700) .. " studs")
	end
	-- These are asked for; every other kind begins by itself when she stands there in the right body.
	local ASKED = {
		bridge = true,
		copy = true,
		cork = true,
		hole = true,
		lookout = true,
		picture = true,
		race = true,
		seek = true,
	}
	-- One of the open tasks, played with what its kind says; she gives it up after `patience` seconds.
	-- Each kind of place gets this long once an evening. Then she leaves the kind alone, and bot.gaveup says why: it needs two bodies, it
	-- needs a light, or she (the bot, or a hint of the place) does not know the trick.
	local function solve(best: any): any
		local Tasks = bot:Sys("Tasks")
		local patience = if best.kind == "trail" then 240 else 120
		local bodies, lights, hints, lately = false, 0, {}, bot:Now()
		local function because(): string
			if bodies then
				return "needs two bodies"
			elseif lights > 4 then
				return "needs a light"
			elseif next(hints) == nil then
				return "no hint says what to do"
			elseif best.kind == "sneeze" then -- the nose of a Hill that has something else on its mind says nothing at all
				local Hills, row = bot:Client("global.Hills") or {}, Tasks:Place(best.id)
				return string.format(
					"the nose of %s keeps still: coming %s in %.0f s, up %s, hollow %s, waits %s",
					tostring(row and row.hill),
					tostring(Hills.coming),
					(Hills.next or 0) - bot:Unix(),
					tostring(Hills.up and (Hills.up.key or Hills.up) or false),
					tostring(Hills.hollow and (Hills.hollow.key or true) or false),
					tostring(Hills.waits and #Hills.waits)
				)
			elseif bot:Now() - lately > 40 then
				return "does not know the trick, 40 s with nothing new to try"
			end
			return "too slow, still at it"
		end
		three()
		bot:Be(1)
		bot:Doing("ride")
		bot:Walk(best.x, best.z, 24)
		if best.needs then
			bot:Be(best.needs, best.needs == 3)
		end
		bot:Doing("task " .. best.kind)
		local heard = bot:Heard("Tasks.Done")
		local before, till = #heard, bot:Now() + patience
		-- It wears a nightcap: she stamps beside it as a house, and it wakes.
		if not bot:Awake(best.kind) then
			local was = bot:Size()
			bot:Doing("wake a sleeper")
			bot:Be(2)
			local answer = bot:Ask("Tasks.Begin", { task = best.id })
			bot:Need(
				answer.fit == "woke" and bot:Awake(best.kind),
				"caps",
				best.kind .. " sleeps on beside a house that stamps"
			)
			bot:Wait(3)
			bot:Be(was)
			bot:Doing("task " .. best.kind)
		end
		-- A friend is at it, or she lies there herself, or it is bedtime: she waits a little, then it is something for another time.
		if ASKED[best.kind] then
			local fine, why, wait = false, nil, bot:Now() + 40
			repeat
				fine, why = bot:Try("Tasks.Begin", { task = best.id })
				if not fine then
					bot:Need(
						bot:Now() < wait,
						"tasks",
						string.format(
							"%s (%s) says for 40 s: %s (busy: %s)",
							best.id,
							best.kind,
							tostring(why),
							tostring(bot:Sys("Mount"):Busy(bot.player))
						)
					)
					if bot:Far(best.x, best.z) > 12 then
						bot:Walk(best.x, best.z, 10)
					end
					bot:Wait(2)
				end
			until fine
		end
		if bot.clumsy then
			bot:Slip(best.kind)
		end
		local asked = bot:Now()
		local refused, wish = "nothing refused", "nothing"
		local set: string? = nil
		-- Told by the lights, not by the sentence: words change.
		local short = false
		local function try(action: string, args: any): boolean
			local fine, why = bot:Try(action, args)
			short = false
			if not fine then
				local Big, cost = bot:Sys("Big"), bot.Big.cost
				short = action == "Big.Size"
					and Big:Free(bot.player) < cost(args.size) - cost(Big:Size(args.key))
				refused = string.format(
					"%s: %s (%d of %d lights free, she is %d, asked for %s)",
					action,
					tostring(why),
					Big:Free(bot.player),
					Big:Pool(bot.player),
					bot:Size(),
					string.format("%s to %s", tostring(args.key or args.what), tostring(args.size or args.n))
				)
				lights += if short then 1 else 0
			end
			return fine
		end
		while #heard == before do
			local open = best.kind == "sneeze" and (bot:Client("global.Tasks.open") or {})[best.id]
			if open and open.now and open.now.shut and bot:Unix() < open.now.shut then
				bot:Need(
					false,
					"tasks",
					best.id .. " turns away from her feather: its Hill has something else on its mind"
				)
			end
			if bot:Now() >= till then
				bot.gaveup[best.kind] = because()
				if set then -- or her friend stands there as a house for the rest of the evening, with all her lights
					bot:Try("Friends.Whistle", {})
				end
				bot:Stuck(
					"tasks",
					string.format(
						"%s (%s) is not solved after %d s: %s; %s; she is at %s, last asked: %s",
						best.id,
						best.kind,
						patience,
						because(),
						refused,
						bot:Place(),
						wish
					)
				)
			end
			-- Tasks:Hint says what somebody who knows the game does next: make key as big as to, go to x z, be as big as size, a gesture
			local hint = Tasks:Hint(bot.player, best.id)
			local words = {}
			for key, value in hint or {} do
				table.insert(
					words,
					key
						.. " "
						.. (if type(value) == "number" then string.format("%.0f", value) else tostring(value))
				)
			end
			table.sort(words)
			wish = table.concat(words, ", ")
			if hint and not hints[wish] then
				hints[wish], lately = true, bot:Now()
			end
			if bot.trace then
				print(
					string.format("%6.1f  size %d  at %s  hint: %s", bot:Now(), bot:Size(), bot:Place(), wish)
				)
			end
			if hint and hint.key and hint.to then
				if not try("Big.Size", { key = hint.key, size = hint.to }) and short then
					if bot:Size() > 0 and not hint.size then
						bot:Be(0) -- what she rides holds lights as well
					else
						local Big, big = bot:Sys("Big"), t.Content("Big")
						local lacks = big.cost(hint.to) - big.cost(Big:Size(hint.key))
						bot:Borrow(function()
							return Big:Free(bot.player) >= lacks
						end)
					end
				end
			end
			if hint and hint.x then
				bot:Walk(hint.x, hint.z, hint.near or 2, function()
					return #heard > before -- a straw spits her out somewhere else
				end)
			end
			if hint and hint.set then -- two bodies at once: one of the others stays here, in this size
				local Friends = bot:Sys("Friends")
				local lead = Friends:Lead(bot.player)
				if not Friends:Team(bot.player)[2] then -- they are all at work since last night: one comes along
					for _, id in Friends:List(bot.player) do
						if id ~= lead then
							bot:Ask("Friends.Team", { ids = { lead, id } })
							break
						end
					end
				end
				local pal = Friends:Team(bot.player)[2]
				if not pal then
					bodies = true
					bot.gaveup[best.kind] = because()
					bot:Stuck("friends", "this wants two, and she has only one")
				end
				-- She may have whistled for it herself, for its lights.
				local stands = false
				for _, row in Friends:Out(bot.player) do
					stands = stands or row.id == pal
				end
				if not stands or set ~= hint.x .. " " .. hint.z then
					bot:Try("Friends.Whistle", { id = pal })
					bot:Be(0) -- what she rides holds lights as well
					if try("Friends.Set", { id = pal }) then
						set = hint.x .. " " .. hint.z
					end
				end
				try("Big.Size", { key = Friends:Key(bot.player, pal), size = hint.size })
			elseif hint and hint.size then
				bot:Be(hint.size)
			end
			if hint and hint.cast then -- her trick, any trick, where the thing lies
				try("Powers.Cast", { x = best.x, z = best.z })
			end
			if hint and hint.what then
				try("Tasks.Act", { task = best.id, what = hint.what, n = hint.n })
			end
			bot:Wait(0.4)
			-- Too large for it, and then she was small: she asks again.
			if
				ASKED[best.kind]
				and #heard == before
				and bot:Now() > asked + 3
				and type(bot:Client("session.Tasks.now")) ~= "table"
			then
				asked = bot:Now()
				if bot:Far(best.x, best.z) > 24 then -- the race was lost somewhere on its way: back to where it starts
					bot:Walk(best.x, best.z, 20)
				end
				try("Tasks.Begin", { task = best.id })
			end
		end
		if set then
			bot:Try("Friends.Whistle", {})
		end
		return best
	end
	-- One of the open tasks of Toon Meadows, of the first of these kinds that is there.
	local function first(kinds: { string }): any
		local tried, last = {}, nil
		while true do
			local row
			for _, kind in kinds do
				for _, one in bot:Sys("Tasks"):Open("toon") do
					if one.kind == kind and not row and not tried[one.id] and not bot.gaveup[kind] then
						row = one
					end
				end
			end
			if not row then
				return bot:Stuck(
					"tasks",
					last or "none of these is open in Toon: " .. table.concat(kinds, ", ")
				)
			end
			tried[row.id] = true
			local fine, did = pcall(solve, row)
			if fine then
				return did
			elseif type(did) ~= "table" then
				error(did, 0)
			end
			last = did.why
			table.insert(bot.shrugs, string.format("%s at %s: %s", row.id, did.system, did.why))
		end
	end
	-- Goes to this wild one, fights it, and strokes it when she has won.
	local function meet(best: any): boolean
		local Wild, till = bot:Sys("Wild"), bot:Now() + 90
		bot:Doing("ride")
		while bot:Far(best.x, best.z) > 12 do -- it walks about as well
			bot:Need(bot:Now() < till, "wild", best.line .. " runs away from her for 90 seconds")
			bot:Toward(best.x, best.z)
			best = bot:Need(Wild:Get(best.key), "wild", best.line .. " has gone while she rode there")
		end
		bot:Ask("Ring.Challenge", { key = best.key })
		bot.diary:New(bot:Now(), "meets " .. best.line) -- a face she has never stood before
		local won = bot:Fight()
		if won then
			bot:Hold()
		end
		return won
	end
	-- Fights a wild one that is near and takes it home. A family trusts after two hearts or more: she stays with the one that trusts her most.
	local function befriend()
		local Friends, Wild = bot:Sys("Friends"), bot:Sys("Wild")
		local Lines = t.Content("Lines")
		local need = t.Shared("Friends", "Config").HEARTS
		local before, met, not_ = #Friends:List(bot.player), {}, {}
		for _ = 1, 8 do
			local at, best, least = bot:At(), nil, math.huge
			for _, row in Wild:Near(at.x, at.z, 900) do
				local left = need[Lines.ById[row.line].rarity] - Friends:Trust(bot.player, row.line, 0)
				local far = bot:Far(row.x, row.z) + left * 400
				if far < least and not row.only and not row.way and not not_[row.key] and row.size <= 2 then
					best, least = row, far
				end
			end
			bot:Need(best, "wild", "no wild one within 900 studs")
			local fine, won = pcall(meet, best)
			if not fine then -- it plays with somebody else, or has gone: then another one
				if type(won) ~= "table" then
					error(won, 0)
				end
				not_[best.key] = true
				table.insert(met, best.line .. ": " .. won.why)
				continue
			end
			table.insert(
				met,
				string.format(
					"%s %s %d",
					best.line,
					if won then "won" else "lost",
					Friends:Trust(bot.player, best.line, 0)
				)
			)
			if #Friends:List(bot.player) > before then
				return
			end
			bot:Wait(4)
		end
		bot:Stuck(
			"friends",
			"six fights and nobody came along (family, end, hearts): " .. table.concat(met, ", ")
		)
	end

	-- One of the ropes that hold the washing down.
	local function rope(name: string, place: any)
		local Story = bot:Sys("Story")
		bot:Be(place.size)
		bot:Walk(place.x, place.z, place.r * 0.6)
		bot:Ask("Story.Do", { id = name })
		if name == "rope" then -- its loose end in the teeth, and run
			local S = Config.WASHING
			bot:Walk(place.x + (place.x - S.x) * 1.3, place.z + (place.z - S.z) * 1.3, 3, function()
				return Story:Land(bot.player, "toon").done.rope
			end)
		end
		bot:Need(
			bot:Wait(3, function()
				return Story:Land(bot.player, "toon").done[name]
			end),
			"story",
			"the rope does not come off: " .. name
		)
	end
	bot.hands = { solve = solve, meet = meet, rope = rope, free = free }
	local free_ = Free(bot, t, bot.hands)
	bot.shrugs, bot.gaveup = {}, {}
	-- The Hill that is up and wants somebody: not one on its way back to bed.
	local function up(): any
		local see = bot:Sys("Hills"):Awake()
		return if see and see.mood ~= "home" then see else nil
	end
	-- As a hill: runs to the nearest cloud, bats it about, takes it, holds it still until it is full, and wrings it out.
	-- The clock of what she has borrowed runs from the first light, so the hill may be over before her minute is.
	local function wool(till: number)
		local Sky, now = t.Shared("Clouds", "Sky"), nil
		local function over(): boolean
			return bot:Now() >= till or bot:Size() < 3
		end
		local best, least = nil, math.huge
		local function at(id: string): (number, number)
			local x, _, z = Sky.at(bot:Client("global.Clouds.clouds")[id], bot.h.adapters.Clock.Unix())
			return x, z
		end
		for id, row in bot:Client("global.Clouds.clouds") or {} do
			local far = bot:Far(at(id))
			if not row.by and far < least then
				best, least = id, far
			end
		end
		local id = bot:Need(best, "clouds", "no cloud hangs over this land")
		local function reach()
			repeat -- one step more, so that she looks at it
				bot:Toward(at(id))
			until over() or bot:Far(at(id)) < 50
		end
		bot:Doing("plays with a cloud")
		for n = 1, 3 do
			reach()
			if not over() then
				local fine, why = bot:Try("Clouds.Bat", { id = id, x = 0.3 * n - 0.6, z = 0.8 })
				-- With several, another hill may just have batted it away.
				bot:Need(fine or bot.crew, "clouds", "Clouds.Bat says: " .. tostring(why))
				bot:Wait(2.5)
			end
		end
		reach()
		if over() then
			return
		end
		bot:Doing("holds a cloud")
		local took, no = bot:Try("Clouds.Take", { id = id })
		if not took and bot.crew then
			return
		end
		bot:Need(took, "clouds", "Clouds.Take says: " .. tostring(no))
		bot:Wait(math.min(12, till - bot:Now()), function()
			now = bot:Client("global.Clouds.clouds")[id]
			return over() or Sky.full(now, bot.h.adapters.Clock.Unix()) >= 1
		end)
		if over() then
			return
		end
		bot:Doing("wrings a cloud out")
		local fine, why = bot:Try("Clouds.Wring")
		if not fine then
			-- What an old one has wrung out still hangs over the land: then she lets it float, full as it is.
			bot:Need(
				string.find(tostring(why), "hangs in the air") ~= nil,
				"clouds",
				"Clouds.Wring says: " .. tostring(why)
			)
			bot:Ask("Clouds.Drop")
		end
		bot:Wait(3)
	end

	local function play(seconds: number, till: (() -> boolean)?)
		for _, note in free_(seconds, till) do
			if note.why then
				table.insert(bot.shrugs, string.format("%s at %s: %s", note.id, note.system, note.why))
			end
		end
	end

	-- For the second evening (evening/Day2).
	bot.hands.play, bot.hands.first, bot.hands.up = play, first, up
	bot.hands.three, bot.hands.befriend, bot.hands.solve = three, befriend, solve

	return {
		{
			id = "mama",
			does = "arrives",
			minute = 0,
			text = "Big Mama is there, as a hill, and is sucked small",
			run = function()
				local Friends = bot:Sys("Friends")
				local lead = bot:Need(Friends:Lead(bot.player), "friends", "a new player owns no Big Mama")
				bot:Need(
					Friends:Get(bot.player, lead).line == "staticat",
					"friends",
					"the first friend is not Big Mama"
				)
				bot:Need(Friends:Holds(bot.player, lead) == 3, "friends", "Big Mama cannot hold a hill")
				bot:Need(
					bot:Sys("Mount"):Busy(bot.player) == "film",
					"mount",
					'Mount:Take(player, "film") did not hold her'
				)
				bot:Wait(40)
				bot:Ask("Story.Seen", { step = "mama" })
				story("mama")
				bot:Need(bot:Sys("Mount"):Busy(bot.player) == nil, "mount", "still taken after the film")
				bot:Need(bot:Size() == 0 and pool() == 1, "big", "she should be a kitten beside one light")
			end,
		},
		{
			id = "horse",
			does = "ride",
			minute = 1,
			text = "One light, one tap: a horse, and off to the bridge",
			before = free,
			run = function()
				bot:Be(1)
				story("horse")
				bot:Walk(Config.BRIDGE.x, Config.BRIDGE.z, Config.NEAR + 20)
			end,
		},
		{
			id = "bridge",
			does = "ride",
			minute = 1,
			text = "The big one on the bridge: the written fight",
			before = free,
			run = function()
				if bot:Sys("Story"):Did(bot.player, "bridge") then -- lost twice: it has laughed itself over
					return
				end
				-- It may begin before she is all the way there.
				bot:Walk(Config.BRIDGE.x, Config.BRIDGE.z, Config.NEAR - 4, function()
					return bot:FightNow() ~= nil
				end)
				local began = bot:Wait(8, function()
					return bot:FightNow() ~= nil
				end)
				bot:Need(
					began,
					"ring",
					"the story asks for the fight on the bridge and gets none (Ring:Start)"
				)
				local start = bot:Now()
				local won = bot:Fight()
				if bot.clumsy and not won then
					bot:Need(
						bot:Wait(Config.ROLLS + 3, function()
							return bot:Sys("Story"):Did(bot.player, "bridge")
						end),
						"ring",
						"lost, and once more"
					)
					return
				end
				bot:Need(won, "ring", "the written fight was lost with the right answers")
				-- The thumb of the bot is slow to find the ladder; whoever taps at once is through in 14 s, on the glass as well.
				local most = if bot.touched then 60 else 30
				bot:Need(
					bot:Now() - start < most,
					"ring",
					string.format("the written fight takes longer than %d s", most)
				)
				story("bridge")
			end,
		},
		{
			id = "friend",
			minute = 3,
			text = "Held, its Big given back, the first friend: 3 lights",
			run = function()
				if not bot:Sys("Story"):Did(bot.player, "friend") then -- while she tapped nonsense it may have come along by itself
					-- The game was closed while it lay in her hands: it sits on the bridge again and wants to play.
					if bot.clumsy and type(bot:Client("session.Hold.now")) ~= "table" then
						bot:Walk(Config.BRIDGE.x, Config.BRIDGE.z, Config.NEAR - 4)
						bot:Wait(10, function()
							return bot:FightNow() ~= nil or type(bot:Client("session.Hold.now")) == "table"
						end)
						if bot:FightNow() then
							bot:Fight()
						end
					end
					bot:Hold()
				end
				bot:Wait(Config.WAIT + 4, function()
					return bot:Sys("Story"):Did(bot.player, "friend")
				end)
				bot:Need(#bot:Sys("Friends"):List(bot.player) >= 2, "friends", "nobody has come along")
				story("friend")
				bot:Need(pool() == 3, "big", "a friend and not 3 lights")
			end,
		},
		{
			id = "pour",
			does = "play with sizes",
			minute = 5,
			text = "All her light goes into the first friend, Mama lands on its head",
			before = free,
			run = function()
				local Friends, Big = bot:Sys("Friends"), bot:Sys("Big")
				local old, new = Friends:Team(bot.player)[1], Friends:Team(bot.player)[2]
				bot:Need(new, "friends", "the first friend does not walk along")
				bot:Need(
					bot:Client("session.Story.pour") == true,
					"story",
					"her phone does not hear that the moment has come"
				)
				bot:Be(2)
				bot:Wait(1.7)
				bot:Ask("Story.Pour")
				bot:Need(Friends:Lead(bot.player) == new, "friends", "she does not ride her new friend")
				bot:Need(Big:Size(Friends:Key(bot.player, new)) == 2, "big", "the new friend is no house")
				bot:Need(Big:Size(Friends:Key(bot.player, old)) == 0, "big", "Mama is not a kitten")
				-- When the light leaves it (she wants it back, or it has not lived enough and hiccups) she stays on it: a tap on a size is a
				-- size. Once she has played enough Mama takes her up again.
				bot:Wait(4)
				bot:Be(0)
				bot:Need(
					Friends:Lead(bot.player) == new,
					"story",
					"a tap on a size puts her on another monster"
				)
				bot:Need(
					bot:Wait(14, function()
						return Friends:Lead(bot.player) == old
					end),
					"story",
					"Mama does not lead again"
				)
			end,
		},
		{
			id = "hideout",
			does = "build",
			minute = 5,
			text = "Her hideout lies near the bridge; she is there, and the first thing to build is a present",
			before = free,
			run = function()
				local site =
					bot:Need(bot:Sys("Home"):Site(bot.player), "home", "a player without a ranch (Home:Site)")
				bot:Be(1)
				bot:Walk(site.x, site.z, 20)
				story("hideout")
				local toy = t.Shared("Home", "Config").FIRST_TOY
				bot:Ask("Home.Make", { id = toy, have = 0 })
				bot:Ask("Home.Place", { recipe = toy, x = -10, z = 14, turn = 0 })
				story("place")
			end,
		},
		{
			id = "touch",
			does = "play with sizes",
			minute = 6,
			text = "A finger on a thing: it grows, it shrinks",
			before = free,
			run = function()
				three()
				bot:Be(0)
				local one = thing(0)
				bot:Walk(one.x, one.z, 12)
				bot:Ask("Big.Size", { key = one.key, size = 2 })
				bot:Need(
					bot:Sys("Big"):Size(one.key) == 2,
					"big",
					"three lights in a mushroom and it is no house"
				)
				bot:Wait(1)
				bot:Ask("Big.Size", { key = one.key, size = 0 })
				bot:Need(bot:Sys("Big"):Free(bot.player) == 3, "big", "the lights did not come back")
				story("touch")
			end,
		},
		{
			id = "gap",
			minute = 7,
			text = "A house as a bridge",
			before = free,
			run = function()
				first({ "bridge", "gap" })
				story("gap")
			end,
		},
		{
			id = "problems",
			minute = 7,
			text = "Three more things in the wrong size",
			before = free,
			run = function()
				for _, kinds in { { "plug" }, { "scales", "copy" }, { "keyhole", "lookout" } } do
					first(kinds)
				end
			end,
		},
		{
			id = "hole",
			minute = 8,
			text = "Through a mouse hole",
			before = free,
			run = function()
				first({ "hole" })
				bot:Need(
					bot:Sys("Bag"):Count(bot.player, "star", "all") > 0,
					"bag",
					"no stars after a mouse hole"
				)
				story("hole")
			end,
		},
		{
			id = "pocket",
			does = "pocket a house",
			minute = 10,
			text = "A house in the pocket",
			before = free,
			run = function()
				bot:Be(1)
				local one = thing(2)
				bot.note = one.recipe
				bot:Walk(one.x, one.z, 14)
				bot:Ask("Big.Size", { key = one.key, size = 0 })
				bot:Ask("Home.Pocket", { key = one.key })
				bot:Need(
					bot:Sys("Bag"):Count(bot.player, "thing") >= 1,
					"home",
					"pocketed, and the bag is empty"
				)
				story("pocket")
			end,
		},
		{
			id = "place",
			does = "build",
			minute = 11,
			text = "Home: put it down, slide it big",
			before = free,
			run = function()
				local Bag, Home = bot:Sys("Bag"), bot:Sys("Home")
				local site = bot:Need(Home:Site(bot.player), "home", "a player without a ranch (Home:Site)")
				if Bag:Count(bot.player, "thing") == 0 then
					bot:Help("a cottage in the bag", function()
						Bag:Add(bot.player, "thing", "toon/cottage", 1, "bot")
					end)
				end
				bot:Walk(site.x, site.z, 20)
				bot:Need(
					bot:Wait(4, function()
						return bot:Afoot()
					end),
					"story",
					"she comes home and does not hop off"
				)
				local recipe = next(bot.h:Section(bot.player, "Bag").thing)
				local answer = bot:Ask("Home.Place", { recipe = recipe, x = 10, z = 10, turn = 0 })
				local slot = bot:Need(answer and answer.slot, "home", "Home.Place names no slot")
				local key = "h_" .. bot.player.UserId .. "_" .. (string.match(slot, "%d+") :: string)
				bot:Ask("Big.Size", { key = key, size = 1 })
				bot:Need(bot:Sys("Big"):Size(key) == 1, "home", "a piece at home that does not grow")
				story("place")
			end,
		},
		{
			id = "bricks",
			does = "build",
			minute = 11,
			text = "A present beside the door: four bricks, tink, tonk; the light goes from the cottage into the third: TOCK",
			before = free,
			run = function()
				local home = bot.h:Section(bot.player, "Home")
				local site, Big = bot:Sys("Home"):Site(bot.player), bot:Sys("Big")
				local key = nil
				for slot, piece in home.pieces do
					local n = tonumber(string.match(slot, "%d+"))
					if string.sub(piece.recipe, 1, 5) == "toon/" and piece.size > 0 then
						key = "h_" .. bot.player.UserId .. "_" .. n
					end
				end
				bot:Need(key, "home", "no cottage stands there")
				bot:Ask("Big.Size", { key = key, size = 2 })
				bot:Need(
					bot:Wait(5, function()
						return type(home.bricks) == "table"
					end),
					"home",
					"the cottage is a house and no present lies beside its door"
				)
				bot:Walk(site.x + home.bricks.x, site.z + home.bricks.z, 12)
				local row = bot:Ask("Home.Unwrap", {}).slots
				local Chain = t.Shared("Chain", "Chain")
				bot:Wait(1)
				local function last(): boolean -- does the row reach its end?
					for _, link in Chain.run(home.pieces, row[1]) do
						if link.slot == row[4] then
							return true
						end
					end
					return false
				end
				bot:Need(
					not last(),
					"home",
					"the last brick falls before the third is a house: nothing to learn"
				)
				bot:Ask("Chain.Tickle", { site = site.id, slot = row[1] })
				bot:Wait(8)
				bot:Ask("Big.Size", { key = key, size = 0 })
				bot:Ask("Big.Size", {
					key = "h_" .. bot.player.UserId .. "_" .. string.match(row[3], "%d+"),
					size = 2,
				})
				bot:Need(last(), "tools", "three lights in the third brick and the last one stands")
				bot:Ask("Chain.Tickle", { site = site.id, slot = row[1] })
				bot:Wait(8)
				bot:Need(Big:Pool(bot.player) >= 3, "big", "lights are lost")
			end,
		},
		{
			id = "work",
			does = "show work",
			minute = 13,
			text = "Show work once, and it goes on",
			before = free,
			run = function()
				local lead = bot:Need(bot:Sys("Friends"):Lead(bot.player), "friends", "no lead")
				local Home = bot:Sys("Home")
				local _, piece = Home:Find(bot.player, "work_mill")
				bot:Need(piece, "home", "no mill stands on her hill")
				bot:Be(1)
				local x, z = Home:Spot(bot.player, piece.x, piece.z)
				bot:Walk(x, z, 12)
				local fine, why = bot:Try("Work.Show", { place = "mill", id = lead })
				bot:Need(fine, "work", "Work.Show says: " .. tostring(why))
				story("work")
			end,
		},
		{
			id = "team",
			minute = 15,
			text = "Free: wild ones, until the team is three",
			before = free,
			run = function()
				three()
				bot:Be(1)
				local Friends = bot:Sys("Friends")
				-- Who works at the mill does not walk along: then it takes one more.
				for _ = 1, 4 do
					if #Friends:Team(bot.player) < 3 then
						befriend()
					end
				end
				bot:Need(#Friends:Team(bot.player) == 3, "friends", "four more friends and no team of three")
				story("team")
			end,
		},
		{
			id = "race",
			minute = 17,
			text = "The first nightcap flies up; who lies under it is awake: a race through gates in four sizes",
			before = free,
			run = function()
				local Caps = bot:Sys("Caps")
				if not bot:Awake("race") then
					play(180, function()
						return Caps:Up(bot.player) ~= nil
					end)
					local cap = bot:Need(
						Caps:Up(bot.player),
						"caps",
						"three minutes after her house stands no cap has flown"
					)
					bot:Need(cap.id == "race", "caps", "the first cap hangs over " .. cap.id)
					bot:Walk(cap.x, cap.z, 24)
					bot:Need(
						bot:Wait(4, function()
							return bot:Awake("race")
						end),
						"caps",
						"she stands under the cap and the dog sleeps on"
					)
				end
				first({ "race" })
			end,
		},
		{
			id = "free",
			does = "looks round",
			minute = 18,
			text = "Free: what pulls somebody curious, until a hill turns over",
			before = free,
			run = function()
				three()
				local G = Config.GONG
				play(60 * G.minutes + G.long + 60 - bot:Now(), up)
				bot:Need(up(), "hills", "she has played long enough, and no hill gets up")
			end,
		},
		{
			id = "hill",
			does = "wake a hill",
			minute = 20,
			text = "The gong: a hill stands up; everybody pulls; the cub",
			before = free,
			run = function()
				if not up() then -- everybody else has just put it back to bed: she plays on until the next one
					play(1500, up)
				end
				local row = bot:Need(up(), "hills", "no hill gets up for her")
				bot.hill = row.key
				three()
				local done = bot:Hill(t.Shared("Hills", "Config").ByKey[row.key], 480)
				bot:Need(
					done == true,
					"hills",
					"a Hill that is not done after 8 minutes; it stopped at: " .. tostring(done)
				)
				story("hill")
				bot:Hold()
			end,
		},
		{
			id = "hollow",
			does = "the Hollow",
			minute = 26,
			text = "Down into the Hollow",
			before = free,
			run = function()
				-- Whoever left while he was getting up, alone on her server, finds no door: the next one has one as well.
				if not bot:Client("global.Hills.hollow") then
					play(1500, up)
					local next = bot:Need(up(), "hills", "no door, and in 25 minutes no other hill gets up")
					bot.hill = next.key
					three()
					bot:Hill(t.Shared("Hills", "Config").ByKey[next.key], 480)
					if type(bot:Client("session.Hold.now")) == "table" then
						bot:Hold()
					end
				end
				-- Its door is a horse high, and she has just been a hill.
				local row = t.Shared("Hills", "Config").ByKey[bot.hill or "g_toon_1"]
				local door = bot:Need(row and row.door, "hills", "no Hill has a door")
				bot:Be(1)
				bot:Walk(door[1], door[2], 10)
				bot:Ask("Hills.Enter")
				bot:Need(bot:At().y < -40, "hills", "through the door, and not under the ground")
				bot:Wait(6) -- she looks about
				-- Out again as one came in: into the gap in the wall.
				local Hollow = t.Shared("Hills", "Hollow")
				bot:Walk(door[1], door[2], 1, function()
					return Hollow.leaves(row, bot:At().x, bot:At().z)
				end)
				bot:Ask("Hills.Enter")
				bot:Need(bot:At().y > -40, "hills", "she stands in the way out and is not let out")
			end,
		},
		{
			id = "giant",
			does = "be a hill",
			minute = 30,
			text = "The Big of a village in one hand: a hill oneself for 90 seconds",
			before = free,
			run = function()
				three()
				local Friends = bot:Sys("Friends")
				for _, id in Friends:List(bot.player) do
					if Friends:Holds(bot.player, id) == 3 and Friends:Lead(bot.player) ~= id then
						bot:Try("Work.Rest", { place = "mill" }) -- she may be at the mill
						bot:Ask("Friends.Team", { ids = { id } })
					end
				end
				-- For 90 seconds after a hill has got up she has a round of eight lights: that is another one, it ends first.
				bot:Wait(95, function()
					return (bot:Client("session.Big.play") or false) == false
				end)
				bot:Be(1)
				bot:Be(3, true)
				story("giant")
				local began = bot:Now()
				wool(began + 86)
				bot:Wait(began + 92 - bot:Now(), function()
					return bot:Size() < 3
				end)
				bot.tall = bot:Now() - began -- for the table: it should be 90
				bot:Doing("comes down again")
				bot:Wait(1)
				bot:Need(bot:Size() <= 2, "big", "still a hill after 90 seconds")
			end,
		},
		{
			id = "curious",
			does = "looks round",
			minute = 32,
			text = "Free: what pulls somebody curious",
			before = free,
			run = function()
				three()
				play(math.max(300, 60 * Config.EYE.minutes - bot:Now()))
			end,
		},
		{
			id = "step2",
			does = "the ranch grows",
			minute = 36,
			text = "Stars and stuff she has earned herself: her ranch grows a step, and she has two lights more",
			before = free,
			run = function()
				-- Somebody curious does it as soon as she can pay (Free, "a larger home"); whoever is short goes on playing.
				local Home = bot:Sys("Home")
				for _ = 1, 4 do
					if Home:Step(bot.player) < 2 then
						play(60)
					end
				end
				bot:Need(
					Home:Step(bot.player) >= 2,
					"home",
					string.format(
						"after %.0f minutes she still cannot pay for step 2 (%d stars, stuff %s, %s)",
						bot:Now() / 60,
						bot:Sys("Bag"):Count(bot.player, "star", "all"),
						require("@lune/serde").encode("json", bot:Client("profile.Bag.stuff") or {}),
						tostring(bot:Client("session.Home.held"))
					)
				)
			end,
		},
		{
			id = "eye",
			does = "walk home",
			minute = 40,
			text = "Home in the evening: the hill under the ranch opens an eye",
			before = free,
			run = function()
				local Home, Story = bot:Sys("Home"), bot:Sys("Story")
				local site = bot:Need(Home:Site(bot.player), "home", "a player without a ranch (Home:Site)")
				bot:Walk(site.x, site.z, 20)
				for _, step in Config.EYE.needs do
					if not Story:Did(bot.player, step) then
						bot:Stuck("story", "the eye waits for: " .. step)
					end
				end
				bot:Need(
					bot:Wait(65, function() -- time away does not count
						return Story:Did(bot.player, "eye")
							or bot.h:LastEvent(bot.player, "Story.Film") ~= nil
					end),
					"story",
					string.format(
						"at home, everything has happened, and no eye opens (busy: %s, %.0f studs from the middle, %.1f minutes played)",
						tostring(bot:Sys("Mount"):Busy(bot.player)),
						bot:Far(site.x, site.z),
						bot:Now() / 60
					)
				)
				if not Story:Did(bot.player, "eye") then
					bot:Ask("Story.Seen", { step = "eye" })
				end
				story("eye")
				local gone = {}
				for _, row in Config.STEPS do
					if not Story:Did(bot.player, row.id) then
						table.insert(gone, row.id)
					end
				end
				bot:Need(#gone == 0, "story", "over, and never happened: " .. table.concat(gone, ", "))
			end,
		},
		{
			id = "bed",
			does = "good night",
			minute = 45,
			text = "She plays on until her eyes fall shut: a light sleeps in the bowl at the gate, somebody works through the night",
			before = free,
			run = function()
				local Home, Bag = bot:Sys("Home"), bot:Sys("Bag")
				play(math.max(60, 45 * 60 - bot:Now()))
				free()
				local site = Home:Site(bot.player)
				bot:Up()
				bot:Walk(site.x, site.z, 20)
				-- An oven, if she can pay for one: whoever carries her shows how it is done.
				if
					Home:Find(bot.player, "work_oven") == nil
					and Bag:Count(bot.player, "star", "all") >= 150
				then
					bot:Try("Work.Build", { place = "oven", have = 0 })
				end
				local _, oven = Home:Find(bot.player, "work_oven")
				if oven then
					bot:Be(1)
					bot:Walk(Home:Spot(bot.player, oven.x, oven.z))
					bot:Try("Work.Show", { place = "oven", id = bot:Sys("Friends"):Lead(bot.player) })
				end
				-- What is done goes onto the line, and tonight somebody is a house: from that comes something great.
				bot:Try("Work.Fetch")
				local C = t.Shared("Wild", "Config").BOWL
				local x, z = Home:Spot(bot.player, C.x, C.z)
				bot:Walk(x, z, 8)
				-- The lights of the home are few: what she has built large for fun gives some back for the night.
				local fun = {}
				for slot, piece in Home:Pieces(bot.player) do
					if
						piece.size > 0
						and not string.find(piece.recipe, "work_")
						and not string.find(piece.recipe, "cottage")
					then
						table.insert(fun, t.Shared("Home", "Rules").key(bot.player.UserId, slot))
					end
				end
				table.sort(fun)
				while not bot:Try("Work.Tonight", { place = "mill", size = 2 }) and #fun > 0 do
					bot:Try("Big.Size", { key = table.remove(fun), size = 0 })
					bot:Wait(0.5)
				end
				bot:Be(0)
				local fine, why = bot:Try("Wild.Bowl", { lights = 1 })
				bot:Need(fine, "wild", "Wild.Bowl says: " .. tostring(why))
				bot:Need(
					next(bot.h:Section(bot.player, "Work").places) ~= nil,
					"work",
					"nobody works through the night"
				)
				if not bot.crew then
					bot.h:Leave(bot.player) -- good night; whoever walked with her goes back to work
					bot.asleep = true
				end
			end,
		},
	}
end
