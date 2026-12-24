--[[
	The table of the first evening, step by step, as a player would do it. Each step ends by looking at what it should have
	brought: at the story (has it happened?), at the pool, at the bag, at home.
]]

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
	local ASKED = { bridge = true, copy = true, hole = true, lookout = true, race = true }
	-- One of the open tasks of Toon Meadows, of the first of these kinds that is there; played with what its kind says.
	local function solve(kinds: { string }): any
		local Tasks = bot:Sys("Tasks")
		local open, best = Tasks:Open("toon"), nil
		for _, kind in kinds do
			for _, row in open do
				if row.kind == kind and not best then
					best = row
				end
			end
		end
		bot:Need(best, "tasks", "none of these is open in Toon: " .. table.concat(kinds, ", "))
		three()
		bot:Be(1)
		bot:Doing("ride")
		bot:Walk(best.x, best.z, 10)
		if best.needs then
			bot:Be(best.needs)
		end
		bot:Doing("task " .. best.kind)
		local how = {}
		local heard = bot:Heard("Tasks.Done")
		local before, till = #heard, bot:Now() + 240
		if ASKED[best.kind] then
			bot:Ask("Tasks.Begin", { task = best.id })
		end
		local refused = "nothing refused"
		local function try(action: string, args: any): boolean
			local fine, why = bot:Try(action, args)
			if not fine then
				refused = string.format("%s: %s", action, tostring(why))
			end
			return fine
		end
		while #heard == before do
			bot:Need(
				bot:Now() < till,
				"tasks",
				string.format("%s (%s) is not solved after four minutes; %s", best.id, best.kind, refused)
			)
			-- Tasks:Hint says what somebody who knows the game does next: make key as big as to, go to x z, be as big as size, a gesture
			local hint = Tasks:Hint(bot.player, best.id)
			if hint and hint.key and hint.to then
				how.thing = true
				if
					not try("Big.Size", { key = hint.key, size = hint.to })
					and not hint.size
					and bot:Size() > 0
					and string.find(refused, "more Big")
				then
					bot:Be(0) -- what she rides holds lights as well
				end
			end
			if hint and hint.x then
				how.go = true
				bot:Walk(hint.x, hint.z, 5)
			end
			if hint and hint.size then
				how.body = true
				bot:Be(hint.size)
			end
			if hint and hint.what then
				how.act = true
				try("Tasks.Act", { task = best.id, what = hint.what, n = hint.n })
			end
			bot:Wait(0.4)
		end
		bot.diary:Trick(best.id, how)
		return best
	end
	-- Fights whatever wild one is near and takes it home.
	local function befriend()
		local Friends, Wild = bot:Sys("Friends"), bot:Sys("Wild")
		local before = #Friends:List(bot.player)
		for _ = 1, 4 do
			local at, best, least = bot:At(), nil, 900
			for _, row in Wild:Near(at.x, at.z, 900) do
				local away = bot:Far(row.x, row.z)
				if away < least and not row.only and row.size <= 2 then
					best, least = row, away
				end
			end
			bot:Need(best, "wild", "no wild one within 900 studs")
			bot:Doing("ride")
			bot:Walk(best.x, best.z, 14)
			bot:Ask("Ring.Challenge", { key = best.key })
			if bot:Fight() then
				bot:Hold()
			end
			if #Friends:List(bot.player) > before then
				return
			end
			bot:Wait(4)
		end
		bot:Stuck("friends", "four fights and nobody came along")
	end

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
				bot:Need(bot:Fight(), "ring", "the written fight was lost with the right answers")
				bot:Need(bot:Now() - start < 30, "ring", "the written fight takes longer than 30 s")
				story("bridge")
			end,
		},
		{
			id = "friend",
			minute = 3,
			text = "Held, its Big given back, the first friend: 3 lights",
			before = free,
			run = function()
				bot:Hold()
				bot:Wait(Config.WAIT + 4, function()
					return bot:Sys("Story"):Did(bot.player, "friend")
				end)
				bot:Need(#bot:Sys("Friends"):List(bot.player) >= 2, "friends", "nobody has come along")
				story("friend")
				bot:Need(pool() == 3, "big", "a friend and not 3 lights")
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
				solve({ "bridge", "gap" })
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
					solve(kinds)
				end
			end,
		},
		{
			id = "hole",
			minute = 8,
			text = "Through a mouse hole",
			before = free,
			run = function()
				solve({ "hole" })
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
				while #Friends:List(bot.player) < 3 do
					befriend()
				end
				bot:Need(#Friends:Team(bot.player) == 3, "friends", "three friends and no team of three")
				story("team")
			end,
		},
		{
			id = "race",
			minute = 17,
			text = "A race through gates in four sizes",
			before = free,
			run = function()
				solve({ "race" })
			end,
		},
		{
			id = "hill",
			does = "wake a hill",
			minute = 20,
			text = "The gong: a hill stands up; everybody pulls; the cub",
			before = free,
			run = function()
				local Hills = bot:Sys("Hills")
				if not Hills:Awake() then
					bot:Need(Hills:Wake("g_toon_1"), "hills", "no Hill wakes (Hills:Wake)")
				end
				local row = bot:Need(Hills:Awake(), "hills", "awake, and Hills:Awake knows nothing")
				bot.hill = row.key
				bot:Be(1)
				bot:Walk(row.x, row.z, 60)
				local over = bot:Heard("Hills.Over")
				local till = bot:Now() + 420
				while #over == 0 do
					bot:Need(bot:Now() < till, "hills", "a Hill that is not done after 7 minutes")
					bot:Try("Hills.Itch", { spot = bot.rng:Int(1, 4) })
					bot:Try("Hills.Pull", { ms = 500 })
					bot:Wait(0.5)
				end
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
				-- Its door is a horse high, and she has just been a hill.
				local row = t.Shared("Hills", "Config").ByKey[bot.hill or "g_toon_1"]
				local door = bot:Need(row and row.door, "hills", "no Hill has a door")
				bot:Be(1)
				bot:Walk(door[1], door[2], 10)
				bot:Ask("Hills.Enter")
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
					if Friends:Get(bot.player, id).line == "staticat" then
						bot:Try("Friends.Team", { ids = { id } })
					end
				end
				bot:Be(1)
				bot:Be(3, true)
				story("giant")
				bot:Wait(92)
				bot:Need(bot:Size() <= 2, "big", "still a hill after 90 seconds")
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
					bot:Wait(60 * math.max(0, Config.EYE.minutes - bot:Now() / 60) + 10, function()
						return bot.h:LastEvent(bot.player, "Story.Film") ~= nil
					end),
					"story",
					"at home, everything has happened, and no eye opens"
				)
				bot:Ask("Story.Seen", { step = "eye" })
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
	}
end
