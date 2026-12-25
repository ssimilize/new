--[[
	The table of the second evening (design/wild/DAY2.md 2), step by step, as a player would do it who comes back after a night. It begins
	with what the first evening has left (build/evening/bed.json). Nothing is given: where a row of the page is not there yet, or cannot be
	reached, the step says so and names the system, and the next one goes on.

		lune run scripts/evening -- --day 2                 16 hours later
		lune run scripts/evening -- --day 2 --away 504      three weeks later
]]

return function(bot, t)
	local hands = bot.hands or {}
	local TOON = "toon"
	local function free()
		hands.free()
	end
	local function player(): any
		return bot.player
	end
	local function hearts(): number
		return bot:Sys("Story"):Hearts(player(), TOON)
	end
	local function site(): any
		return bot:Need(bot:Site(), "home", "a player without a ranch (Home:Site)")
	end
	local function minute(n: number): number
		return n * 60 - bot:Now()
	end
	-- She plays on until this is so, or it is that late.
	local function until_(late: number, done: () -> any)
		if not done() and minute(late) > 0 then
			hands.play(minute(late), done)
		end
		return done()
	end
	-- So many sleepers she has come to or stamped awake.
	local function woken(): number
		local n = 0
		for _ in bot.h:Section(player(), "Caps").been do
			n += 1
		end
		return n
	end
	-- One Hill from its first itch to the hug.
	local function hill(row: any, text: string)
		bot.hill = row.key
		hands.three()
		local over = bot:Hill(t.Shared("Hills", "Config").ByKey[row.key], 480)
		bot:Need(
			over == true,
			"hills",
			text .. ": not done after 8 minutes, it stopped at " .. tostring(over)
		)
		if bot:Wait(6, function()
			return type(bot:Client("session.Hold.now")) == "table"
		end) then
			bot:Hold()
		end
	end
	local first: string? = nil -- the Hill of tonight that came by itself

	return {
		{
			id = "gate",
			does = "wakes at home",
			minute = "0:00",
			text = "She stands at her own gate, and something tells what has happened meanwhile",
			run = function()
				local began = bot:Now()
				local home = site()
				local there = bot:Wait(6, function()
					return bot:Far(home.x, home.z) < 90 and bot:Sys("Mount"):Busy(player()) == nil
				end)
				bot:Need(
					there,
					"home",
					string.format(
						"after 6 s she is %.0f studs from her ranch, busy: %s",
						bot:Far(home.x, home.z),
						tostring(bot:Sys("Mount"):Busy(player()))
					)
				)
				bot:Need(bot:Now() - began < 5, "home", "more than 5 s until she can walk")
				bot:Wait(2)
				local tells = bot:Client("session.Home.morning") or {}
				local names = {}
				for _, one in tells do
					table.insert(names, one.name)
				end
				bot.note = "says something: " .. table.concat(names, ", ")
				bot:Need(
					#tells >= 3,
					"home",
					#tells
						.. " things say something in the morning, 3 or 4 is good: "
						.. table.concat(names, ", ")
				)
			end,
		},
		{
			id = "sleepers",
			does = "a morning",
			minute = "0:20",
			text = "Her friends bring what they have made; what is on the tables goes onto the line",
			before = free,
			run = function()
				local morning = bot:Client("session.Work.morning")
				bot:Need(
					type(morning) == "table",
					"work",
					"nobody has finished anything over night (session.Work.morning)"
				)
				local home = site()
				bot:Walk(home.x, home.z, 20)
				bot:Try("Work.Fetch")
				bot:Try("Work.Woken")
				bot:Need(#(morning.works or {}) > 0, "work", "a night, and nobody has finished anything")
				bot.note = #morning.works .. " works"
			end,
		},
		{
			id = "cake",
			does = "a morning",
			minute = "1:00",
			text = "One great thing stands there that was not there yesterday",
			before = free,
			run = function()
				local made = {}
				for _, piece in bot:Sys("Home"):Pieces(player()) do
					if string.sub(piece.recipe, 1, 5) == "made_" then
						table.insert(made, piece.recipe .. " " .. piece.size)
					end
				end
				bot.note = table.concat(made, ", ")
				bot:Need(#made > 0, "work", "no great work stands on the ranch (made_*)")
			end,
		},
		{
			id = "bowl",
			does = "a morning",
			minute = "2:00",
			text = "In the bowl at the gate lies a kitten nobody has ever seen",
			before = free,
			run = function()
				local Friends, bowl = bot:Sys("Friends"), bot.h:Section(player(), "Wild").bowl
				bot:Need(
					type(bowl) == "table",
					"wild",
					"there was no light in the bowl over night: the bowl stands only after 40 minutes of play"
				)
				local before = #Friends:List(player())
				local C = t.Shared("Wild", "Config").BOWL
				local x, z = bot:Sys("Home"):Spot(player(), C.x, C.z)
				bot:Be(0)
				bot:Walk(x, z, 8)
				bot:Wait(12, function()
					return type(bot:Client("session.Hold.now")) == "table" or #Friends:List(player()) > before
				end)
				if type(bot:Client("session.Hold.now")) == "table" then
					bot:Hold()
				end
				bot:Need(
					#Friends:List(player()) > before,
					"wild",
					"a whole night with a light in it, and nobody lies in the bowl"
				)
			end,
		},
		{
			id = "wish",
			does = "a wish",
			minute = "3:00",
			text = "Somebody at the fence would like something larger: she slides it, he jumps in, a present",
			before = free,
			run = function()
				local Village, Home = bot:Sys("Village"), bot:Sys("Home")
				local function asks(): (string?, any)
					for name, row in Village:Asks(player()) do
						if row.slot and row.size and not row.met then
							return name, row
						end
					end
					return nil, nil
				end
				bot:Wait(30, function()
					return asks() ~= nil
				end)
				local name, row = asks()
				bot:Need(
					name,
					"village",
					"nobody at the fence wishes for a size within three minutes of her waking"
				)
				-- Some want two things, one after the other ("this one as a hill, and nothing else larger than a horse").
				local said, done = {}, false
				for _ = 1, 4 do
					local piece = bot:Need(
						Home:Pieces(player())[row.slot],
						"village",
						"wished: a thing that is not there"
					)
					local x, z = Home:Spot(player(), piece.x, piece.z)
					bot:Be(1)
					bot:Walk(x, z, 14)
					local key = t.Shared("Home", "Rules").key(player().UserId, row.slot)
					local fine, why = bot:Try("Big.Size", { key = key, size = row.size })
					if not fine then -- she has not lights enough: whoever wishes brings the missing one
						local fits, no = bot:Try("Village.Fit", { user = player().UserId, name = name })
						why = if fits
							then "with a light that was lent"
							else string.format("%s (Village.Fit: %s)", tostring(why), tostring(no))
					end
					table.insert(
						said,
						string.format(
							"%s to %d %s",
							piece.recipe,
							row.size,
							if fine then "by her own hand" else tostring(why)
						)
					)
					local before = row.slot .. row.size
					bot:Wait(20, function()
						local now = Village:Asks(player())[name]
						done = now == nil or now.met ~= nil
						return done or now.slot and now.size and now.slot .. now.size ~= before
					end)
					row = Village:Asks(player())[name]
					if done or not row or not row.slot or not row.size then
						break
					end
				end
				bot.note = table.concat(said, ", then ")
				if not done then
					local says = {}
					for field, value in row or {} do
						table.insert(says, field .. " " .. tostring(value))
					end
					table.sort(says)
					bot:Stuck("village", bot.note .. ", and it is not glad yet: " .. table.concat(says, ", "))
				end
			end,
		},
		{
			id = "cap",
			does = "wake a sleeper",
			minute = "4:00",
			text = "A nightcap flies up over the hill; who lies under it wakes because she came",
			before = free,
			run = function()
				local Caps = bot:Sys("Caps")
				local flew = until_(7, function()
					return Caps:Up(player())
				end)
				local cap = bot:Need(flew, "caps", "the second evening, minute 7, and no cap has flown")
				bot:Up()
				bot:Be(1)
				bot:Walk(cap.x, cap.z, 24)
				bot:Need(
					bot:Wait(5, function()
						return bot:Awake(cap.id)
					end),
					"caps",
					cap.id .. " sleeps on although she stands under its cap"
				)
				bot.note, bot.slept = cap.id, woken()
				hands.first({ cap.id })
			end,
		},
		{
			id = "stranger",
			does = "looks round",
			minute = "5:00",
			text = "At the fence stands a guest made of another land's stuff",
			before = free,
			run = function()
				local seen = {}
				for _, guest in bot:Sys("Home"):Guests(player()) do
					table.insert(seen, guest.line .. " of " .. guest.stuff)
					if guest.stuff ~= t.Content("Lands").ById[TOON].stuff then
						bot.note = guest.line .. " of " .. guest.stuff
						return
					end
				end
				bot:Stuck("home", "today's guests are all of this land: " .. table.concat(seen, ", "))
			end,
		},
		{
			id = "ring",
			does = "fight",
			minute = "6:00",
			text = "First ring of the day against a family she has fought: its habit is written over it",
			before = free,
			run = function()
				local Friends, best, least = bot:Sys("Friends"), nil, math.huge
				local at = bot:At()
				for _, row in bot:Sys("Wild"):Near(at.x, at.z, 900) do
					local far = bot:Far(row.x, row.z)
					if
						Friends:Has(player(), row.line)
						and row.size <= 2
						and not row.only
						and not row.way
						and far < least
					then
						best, least = row, far
					end
				end
				bot:Need(best, "wild", "nobody of a family she knows within 900 studs")
				bot:Need(hands.meet(best), "ring", "lost against somebody whose habit she knows")
				bot.note = best.line
			end,
		},
		{
			id = "roads",
			does = "looks round",
			minute = "9:00",
			text = "On the way: crumbs, a thing in the wrong size, a herd",
			before = free,
			run = function()
				local was = hearts()
				hands.play(math.max(120, minute(14)))
				bot.note = string.format("hearts %d, then %d", was, hearts())
			end,
		},
		{
			id = "honk",
			does = "a champion",
			minute = "14:00",
			text = "Madame Honk stands up from her washing",
			before = free,
			run = function()
				local Folk = bot:Sys("Folk")
				local need = t.Shared("Folk", "Cast").Champions.honk.hearts
				bot:Need(
					until_(30, function()
						return hearts() >= need
					end),
					"story",
					string.format("minute 30 and %d hearts, she takes nobody below %d", hearts(), need)
				)
				free()
				local x, z = Folk:Where("honk")
				bot:Need(x, "folk", "Madame Honk stands nowhere")
				bot:Be(1)
				bot:Walk(x, z, 11)
				bot:Ask("Folk.Greet", { who = "honk" })
				local won = bot:Fight()
				bot.note = if won then "won" else "lost, and nothing is lost"
				bot:Need(not won or Folk:Beaten(player(), "honk"), "folk", "won, and she is not beaten")
			end,
		},
		{
			id = "posy",
			does = "wake a hill",
			minute = "20:00",
			text = "The gong, and it is another one: both soles itch at the same time",
			before = free,
			run = function()
				local row = bot:Need(until_(34, hands.up), "hills", "34 minutes, and no hill gets up")
				first = row.key
				local known = bot.h:Section(player(), "Hills").helped[row.key]
				local both = false
				for _, spot in t.Shared("Hills", "Config").ByKey[row.key].spots do
					both = both or spot.pair ~= nil
				end
				-- The page tells of Posy; for somebody who helped another one yesterday it is whichever of this land is new to her.
				bot.note = row.key .. if both then ", two soles at once" else ""
				hill(row, "the hill of the second evening")
				bot:Need(not known, "hills", "it is " .. row.key .. " again, and she helped it yesterday")
			end,
		},
		{
			id = "hollow2",
			does = "the Hollow",
			minute = "26:00",
			text = "Down into its Hollow",
			before = free,
			run = function()
				bot:Need(first, "hills", "no hill, no door")
				local row = t.Shared("Hills", "Config").ByKey[first]
				bot:Need(row.door and bot:Client("global.Hills.hollow"), "hills", first .. " leaves no door")
				bot:Be(1)
				bot:Walk(row.door[1], row.door[2], 10)
				bot:Ask("Hills.Enter")
				bot:Need(bot:At().y < -40, "hills", "through the door, and not under the ground")
				bot:Wait(20)
				local Hollow = t.Shared("Hills", "Hollow")
				bot:Walk(row.door[1], row.door[2], 1, function()
					return Hollow.leaves(row, bot:At().x, bot:At().z)
				end)
				bot:Ask("Hills.Enter")
			end,
		},
		{
			id = "sunrise",
			does = "wake a sleeper",
			minute = "28:00",
			text = "Sunrise: the second cap of today",
			before = free,
			run = function()
				-- The cap at the gate was this sunrise's, only earlier (NUMBERS.md 21.1): the next one flies 24 to 48 minutes after she has come.
				-- Whoever stamps a sleeper awake in between has had hers already.
				local Caps = bot:Sys("Caps")
				local cap = nil
				bot:Need(
					until_(48, function()
						cap = Caps:Up(player())
						return cap or woken() > (bot.slept or math.huge)
					end),
					"caps",
					"no second cap by minute " .. bot:Now() // 60 .. ", and she has stamped nobody awake"
				)
				if not cap then
					bot.note = string.format("she has stamped %d awake herself", woken() - bot.slept)
					return
				end
				bot:Be(1)
				bot:Walk(cap.x, cap.z, 24)
				bot:Need(
					bot:Wait(5, function()
						return bot:Awake(cap.id)
					end),
					"caps",
					cap.id .. " sleeps on"
				)
				bot.note = cap.id
			end,
		},
		{
			id = "collar",
			does = "walk home",
			minute = "30:00",
			text = "Home: the giant has seen a hill get up; so many lamps burn on his collar",
			before = free,
			run = function()
				local home, Home = site(), bot:Sys("Home")
				bot:Be(1)
				bot:Walk(home.x, home.z, 20)
				bot:Wait(5)
				local lights, at = Home:Lights(player()), Home:Giant(player())
				bot.note = string.format("%d lamps, he is at %d of 3", lights, at)
				bot:Need(lights >= 7, "home", string.format("%d lamps burn, the page counts on 7", lights))
			end,
		},
		{
			id = "ten",
			does = "looks round",
			minute = "34:00",
			text = "The last hearts of Toon",
			before = free,
			run = function()
				local Story = bot:Sys("Story")
				local need = Story:Needed(player(), TOON)
				bot:Need(
					until_(75, function()
						return hearts() >= need
					end),
					"story",
					string.format("75 minutes and %d of %d hearts", hearts(), need)
				)
				bot.note = string.format("%d hearts at minute %.0f of tonight", hearts(), bot:Now() / 60)
			end,
		},
		{
			id = "bolster",
			does = "wake a hill",
			minute = "40:00",
			text = "Three stones at the lake, three notes: she calls the old one of Toon by herself",
			before = free,
			run = function()
				local Hills, C = bot:Sys("Hills"), t.Shared("Hills", "Config")
				local row
				for _, one in C.Rows do
					if one.land == TOON and one.friend then
						row = one
					end
				end
				bot:Be(1)
				bot:Walk(row.x, row.z, C.CALL_FROM * 0.7)
				-- It always hears. With nobody else up it stands there in the same second; else the stones go on shining, and she plays on.
				local fine, why = bot:Try("Hills.Call", { land = TOON })
				bot:Need(fine, "hills", "Hills.Call says: " .. tostring(why))
				local called = bot:Now()
				local up = bot:Need(
					until_(called / 60 + 25, function()
						local awake = hands.up()
						return awake and awake.key == row.key and awake
					end),
					"hills",
					"it has heard, and does not get up within 25 minutes"
				)
				bot.note =
					string.format("called at minute %.0f, up %.0f s later", called / 60, bot:Now() - called)
				hill(up, "the one she has called")
				bot:Need(Hills:Friend(player(), TOON), "hills", "he had his hug and is no friend")
			end,
		},
		{
			id = "fourth",
			does = "play with sizes",
			minute = "46:00",
			text = "A fourth light: a house and a horse at the same time",
			before = free,
			run = function()
				local Big, Friends = bot:Sys("Big"), bot:Sys("Friends")
				local pool = Big:Pool(player())
				bot:Need(
					pool >= 4,
					"big",
					string.format("%d lights of her own after her first called hill", pool)
				)
				local team = Friends:Team(player())
				bot:Need(#team >= 2, "friends", "nobody walks beside her")
				bot:Be(2)
				bot:Ask("Friends.Set", { id = team[2] }) -- a kitten that runs behind her holds no lights: first she sets it down
				bot:Ask("Big.Size", { key = Friends:Key(player(), team[2]), size = 1 })
				bot:Need(
					bot:Size() == 2 and Big:Size(Friends:Key(player(), team[2])) == 1,
					"big",
					"four lights and no house and horse at once"
				)
				bot:Wait(4)
			end,
		},
		{
			id = "rises",
			does = "he gets up",
			minute = "48:00",
			text = "The eighth lamp burns; she slides the picture of another land into the lantern, and he gets up with everything on him",
			before = free,
			run = function()
				local Home, home = bot:Sys("Home"), site()
				until_(48, function() -- she is early: somebody whose lamp is still dark is out there
					return Home:Lights(player()) >= 8
				end)
				bot:Be(1)
				bot:Walk(home.x, home.z, 20)
				bot:Wait(6)
				local lights = Home:Lights(player())
				bot:Need(lights >= 8, "home", lights .. " lamps on his collar, with eight he would get up")
				bot:Need(
					until_(150, function() -- at the next Hill after the eighth lamp, and that can be a while
						return Home:Giant(player()) == 3
					end),
					"home",
					"eight lamps burn and he does not get up; he is at " .. Home:Giant(player())
				)
				local how, why = nil, nil
				for _ = 1, 20 do
					how, why = bot:Try("Walk.Go", { land = "plush" })
					if how then
						break
					end
					bot:Wait(2)
				end
				local Walk = bot:Sys("Walk")
				bot:Need(how or Walk:Row(player()), "walk", "Walk.Go says: " .. tostring(why))
				bot.note = string.format("up at minute %.0f, for %s", bot:Now() / 60, Walk:Land(player()))
			end,
		},
		{
			id = "over",
			does = "rides on her home",
			minute = "50:00",
			text = "Over the seam into another light, with the house, the pond and everybody on him",
			before = free,
			run = function()
				local Walk, began = bot:Sys("Walk"), bot:Now()
				bot:Need(Walk:Row(player()), "walk", "he does not go anywhere")
				local there = bot:Wait(420, function()
					local row = Walk:Row(player())
					return row ~= nil
						and t.Shared("Walk", "Walk").when(row, bot.h.adapters.Clock.Unix()).act == "done"
				end)
				bot:Need(there, "walk", "seven minutes, and he still walks")
				bot.note = string.format("%.0f s on the way", bot:Now() - began)
			end,
		},
		{
			id = "plush",
			does = "another land",
			minute = "55:00",
			text = "Everything is made of plush here",
			before = free,
			run = function()
				local home = site()
				local Frame = bot:Sys("Home"):Frame(player())
				local x, z = if Frame then Frame.X else home.x, if Frame then Frame.Z else home.z
				bot:Need(bot.Lands.at(x, z) ~= TOON, "walk", "her ranch still lies in Toon")
				bot:Up()
				bot:Be(1)
				if bot.Lands.at(bot:At().x, bot:At().z) == TOON then -- she had hopped off: after him
					bot:Walk(x, z, 40)
				end
				hands.play(60)
			end,
		},
		{
			id = "step3",
			does = "the ranch grows",
			minute = "56:00",
			text = "The third step is paid, and he puts one of his lamps into her hand",
			before = free,
			run = function()
				local Home = bot:Sys("Home")
				if Home:Step(player()) < 3 then
					local fine, why = bot:Try("Home.Step", { to = 3 })
					local Bag = bot.h:Section(player(), "Bag")
					local stuffs = {}
					for stuff, n in Bag.stuff do
						table.insert(stuffs, stuff .. " " .. n)
					end
					bot:Need(
						fine,
						"home",
						string.format(
							"Home.Step says: %s (%d stars; %s)",
							tostring(why),
							Bag.star.all or 0,
							table.concat(stuffs, ", ")
						)
					)
				end
			end,
		},
		{
			id = "night",
			does = "good night",
			minute = "57:00",
			text = "Who is big tonight? The lantern at the gate",
			before = free,
			run = function()
				local places = bot.h:Section(player(), "Work").places
				local place, holds = nil, nil
				for id, row in places do
					if not row.on then
						place = id
					else
						holds = { place = id, slot = row.on }
					end
				end
				if not place and holds then -- the great thing of this morning still holds the light: small again, and it is free
					local home = site()
					bot:Be(1)
					bot:Walk(home.x, home.z, 20)
					local piece = bot.h:Section(player(), "Home").pieces[holds.slot]
					bot:Need(piece, "work", "the great thing that holds a light is not on her hill")
					local x, z = bot:Sys("Home"):Spot(player(), piece.x, piece.z)
					bot:Walk(x, z, 12) -- one finger reaches only so far
					local key = t.Shared("Home", "Rules").key(player().UserId, holds.slot)
					bot:Ask("Big.Size", { key = key, size = 0 })
					bot:Wait(4, function()
						return not places[holds.place].on
					end)
					place = holds.place
				end
				bot:Need(place, "work", "nobody of hers works anywhere")
				local fine, why = bot:Try("Work.Tonight", { place = place, size = 1 })
				bot:Need(fine, "work", "Work.Tonight says: " .. tostring(why))
				bot.note = place
			end,
		},
	}
end
