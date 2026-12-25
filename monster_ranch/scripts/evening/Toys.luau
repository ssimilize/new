--[[
	The toys of a land as the bot plays them: what one feels is on the own phone there (Mount:Lend), so the bot goes the same ways in the
	same time and asks the server for the same things.

		local toys = Toys(bot, t)
		toys(here, add)        add(kind, id, x, z, run) of Free, for everything that stands in this land
]]

return function(bot, t)
	-- Along a line through the air: rise and fall are the phone's affair, the way over the ground is not.
	local function flies(x: number, z: number, seconds: number, high: (number) -> number)
		local from = bot:At()
		local steps = math.max(1, math.ceil(seconds / 0.2))
		for n = 1, steps do
			local k = n / steps
			local nx, nz = from.x + (x - from.x) * k, from.z + (z - from.z) * k
			bot:Try("Mount.Walk", {
				x = nx,
				y = bot:Sys("Land"):Height(nx, nz) + high(k),
				z = nz,
				r = math.atan2(x - from.x, z - from.z),
			})
			bot:Wait(seconds / steps)
		end
	end

	local function toon(add: any)
		local C = t.Shared("Toon", "Config")

		-- Thirteen leaves, one jump each, a look round from the cloud, and down again.
		local S = C.STALK
		add("the beanstalk", "stalk", S.x, S.z, function()
			bot:Be(1)
			bot:Walk(S.x, S.z, 10)
			local leaves = #S.notes
			for n = 1, leaves do
				bot:Try("Mount.Walk", { x = S.x, y = S.top * n / leaves, z = S.z, r = n % 6 })
				bot:Wait(1.6)
			end
			local got = bot:Ask("Toon.Top", {})
			bot:Need(
				type(got) == "table" and got.ok,
				"toon",
				"she stands on the cloud over the beanstalk, and Toon.Top says no"
			)
			bot:Wait(8)
			flies(S.x + 150, S.z + 40, 9, function(k)
				return (1 - k) * S.top
			end)
		end)

		-- Four dents in a row, one for each of her bodies: the last one hums while the first still does. The hill comes first, it is the
		-- one she has to borrow for.
		local D = C.DENTS
		if bot:Sys("Big"):Pool(bot.player) >= 4 then
			add("the four dents", "dents", D[3].x, D[3].z, function()
				local n = 0
				local gone = bot.h.kernel.Bus:Subscribe("Toon.Dents", function(who)
					n += if who == bot.player then 1 else 0
				end)
				bot:Walk(D[4].x, D[4].z, 6)
				bot:Be(3, true)
				for size = 3, 0, -1 do
					local dent = D[size + 1]
					bot:Be(size)
					bot:Walk(dent.x, dent.z, dent.r * 0.6)
					bot:Wait(0.6)
				end
				local sang = bot:Wait(3, function()
					return n > 0
				end) or n > 0
				if type(gone) == "function" then
					gone()
				end
				bot:Need(sang, "toon", "in all four dents one after the other, and no chord")
				bot:Wait(4)
			end)
		end

		-- In a basket round half of the land.
		local P = C.POST
		add("a balloon", "float", P.x, P.z, function()
			bot:Be(1)
			local got
			for _, basket in P.baskets do
				bot:Walk(P.x + basket[1], P.z + basket[2], 6)
				got = bot:Ask("Toon.Float", { on = true })
				if type(got) == "table" and got.ok then
					break
				end
			end
			bot:Need(type(got) == "table" and got.ok, "toon", "no basket lets her in")
			for n = 1, 4 do
				local to = P.way[n]
				flies(to[1], to[2], bot:Far(to[1], to[2]) / P.wind, function()
					return P.high[2]
				end)
			end
			bot:Ask("Toon.Float", { on = false })
			bot:Wait(4)
		end)

		-- As a kitten one flies furthest.
		local Gun = C.CANNON
		add("the cannon", "shot", Gun.x, Gun.z, function()
			bot:Be(0)
			bot:Walk(Gun.x, Gun.z, 12)
			local got = bot:Ask("Toon.Cannon", { shot = false })
			bot:Need(type(got) == "table" and got.ok, "toon", "the cannon does not let her in")
			bot:Wait(2.5)
			got = bot:Ask("Toon.Cannon", { shot = true })
			bot:Need(type(got) == "table" and got.ok, "toon", "she is in the cannon, and it does not go off")
			local shot = Gun.shots[1]
			flies(
				Gun.x + math.sin(Gun.turn) * shot.far,
				Gun.z + math.cos(Gun.turn) * shot.far,
				shot.seconds,
				function(k)
					return 4 * k * (1 - k) * shot.high
				end
			)
			bot:Wait(3)
		end)

		local G = C.GONG
		add("the gong", "gong", G.x, G.z, function()
			bot:Be(1)
			bot:Walk(G.x, G.z, G.reach - 4)
			bot:Ask("Toon.Gong", {})
			bot:Wait(3)
		end)
	end

	-- What the lands have told her about herself, by topic: { [topic] = how often }.
	local heard: { [string]: number }? = nil
	local function hears(): { [string]: number }
		local count = heard
		if not count then
			count = {}
			heard = count
			for _, topic in
				{
					"Plush.Pulled",
					"Plush.Kicked",
					"Plush.Washed",
					"Plush.Carried",
					"Plush.Lining",
					"Plush.Sought",
					"Plush.Tug",
				}
			do
				bot.h.kernel.Bus:Subscribe(topic, function(player)
					if player == bot.player then
						(count :: any)[topic] = ((count :: any)[topic] or 0) + 1
					end
				end)
			end
		end
		return count :: any
	end
	local function news(topic: string, seconds: number, run: (() -> ())?): boolean
		local list = hears()
		local before = list[topic] or 0
		if run then
			run()
		end
		return bot:Wait(seconds, function()
			return (list[topic] or 0) > before
		end) or (list[topic] or 0) > before
	end

	local function plush(add: any)
		local C, Pull, Wash, Lining =
			t.Shared("Plush", "Config"),
			t.Shared("Plush", "Pull"),
			t.Shared("Plush", "Wash"),
			t.Shared("Plush", "Lining")
		local me = bot.player
		hears()
		local function go(x: number, z: number, near: number?, till: any?)
			local wx, wz = C.at(x, z)
			bot:Walk(wx, wz, near or 3, till)
		end
		local function mine(): any
			return bot.h:Session(me, "Plush")
		end
		-- Takes it, walks until it is all the way out (or as far as `to`), and lets go.
		local function pull(id: string, to: number?)
			local row, wide = C.ById[id], C.WIDE[bot:Size() + 1]
			go(row.x, row.z, 3 + wide)
			bot:Ask("Plush.Grab", { cord = id })
			local at = bot:At()
			local dx, dz = at.x - C.LAND.x - row.x, at.z - C.LAND.z - row.z
			local far = math.sqrt(dx * dx + dz * dz)
			local dir = row.dir or (if far > 0.5 then { dx / far, dz / far } else { 0, 1 })
			local goal, till, reached = to or 0.98, bot:Now() + 30, false
			while bot:Now() < till and not reached and mine().cord do
				local state = Pull.new(row)
				state.out = bot:Sys("Plush"):Out(id)
				local x, z, long = Pull.leash(state, wide)
				go(x + dir[1] * (long - 0.5), z + dir[2] * (long - 0.5), 1.5, function()
					return bot:Sys("Plush"):Out(id) >= goal or not mine().cord
				end)
				bot:Wait(0.1)
				reached = bot:Sys("Plush"):Out(id) >= goal
			end
			bot:Try("Plush.Let", {})
			bot:Need(reached, "plush", id .. " does not come out")
		end
		local function toy(kind: string, id: string, at: any, run: () -> ())
			local x, z = C.at(at.x, at.z)
			add(kind, id, x, z, run)
		end
		toy("a cord", "cord", C.ById.mobile, function()
			bot:Be(1)
			pull("mobile")
			bot:Wait(3)
		end)
		toy("the bear", "carried", C.HUG, function()
			bot:Be(1)
			bot:Need(
				news("Plush.Carried", 14, function()
					go(C.HUG.x, C.HUG.z)
				end),
				"plush",
				"the bear does not hug her"
			)
		end)
		toy("the toe", "toe", C.TOE, function()
			bot:Be(1)
			local list = hears()
			local before = list["Plush.Kicked"] or 0
			local function kicked(): boolean
				return bot:Sys("Mount"):Busy(me) ~= nil or (list["Plush.Kicked"] or 0) > before
			end
			for i = 1, 24 do
				if not kicked() then
					go(C.TOE.x + (i % 2 * 2 - 1) * 8, C.TOE.z, 3, kicked)
				end
			end
			bot:Need(bot:Wait(8, function()
				return (list["Plush.Kicked"] or 0) > before
			end) or (list["Plush.Kicked"] or 0) > before, "plush", "she tickles the toe and nobody kicks")
		end)
		-- A whisker, and then beside something as large as herself, quite still, until she has given up.
		toy("hide and seek", "hide", C.ById.whisker, function()
			local Seek, Land = t.Shared("Plush", "Seek"), bot:Sys("Land")
			bot:Be(1)
			pull("whisker")
			bot:Need(
				bot:Wait(6, function()
					return (bot:Client("global.Plush.seek") or false) ~= false
				end),
				"plush",
				"the whisker is out and she does not play"
			)
			-- The great round of the week: seven minutes. She looks what else there is until the quilt is flat again and she counts.
			local round = bot:Client("global.Plush.seek")
			local phase = Seek.phase(round, bot:Unix())
			if round.kind == "week" and (phase == "laugh" or phase == "slope") then
				return
			end
			local at = bot:At()
			local best, least = nil, math.huge
			local hides = Seek.hides(Land:Rows("plush"), function(row)
				return Land:Place(row).Position.Y - Land:Floor(row.x, row.z)
			end)
			for _, hide in hides do
				local far = (hide.x + C.LAND.x - at.x) ^ 2 + (hide.z + C.LAND.z - at.z) ^ 2
				if far < least and Seek.passes(1, hide.x, hide.z, { hide }) then
					best, least = hide, far
				end
			end
			bot:Need(best, "plush", "nothing in the land is as large as a horse")
			go(best.x, best.z, best.wide / 2 + 5)
			bot:Need(news("Plush.Sought", 220, function() end), "plush", "she never gives up looking")
		end)
		-- They heave, she stands; they get their breath, she walks. Alone that takes a hill.
		toy("the tug", "tug", C.TUG, function()
			bot:Be(3, true) -- she looks for the lights round about: only then to the rope
			go(C.TUG.x, C.TUG.z, C.TUG.reach * 0.6)
			bot:Ask("Plush.Grab", { cord = "tug" })
			local list, till, walks = hears(), bot:Now() + 85, nil -- half as long on a real server: here it steps slower
			local before = list["Plush.Tug"] or 0
			while (list["Plush.Tug"] or 0) == before and bot:Now() < till do
				local tug = bot:Client("global.Plush.tug")
				local walk = not (tug and tug.heaves)
				if walk ~= walks and bot:Try("Plush.Lean", { walk = walk }) then
					walks = walk
				end
				bot:Wait(0.2)
			end
			bot:Try("Plush.Let", {})
			bot:Need(
				(list["Plush.Tug"] or 0) > before,
				"plush",
				"85 s at the rope, and nobody sits in the buttons"
			)
		end)
		toy("the washer", "wash", C.WASH.mouth, function()
			bot:Be(1)
			pull("washer")
			local function busy(): boolean
				return bot:Sys("Mount"):Busy(me) == "wash"
			end
			go(C.WASH.mouth.x, C.WASH.mouth.z, 4, busy)
			bot:Need(bot:Wait(3, busy) or busy(), "plush", "the drum does not take her in")
			local list, last, till = hears(), 0, bot:Now() + 30
			local before = list["Plush.Washed"] or 0
			while (list["Plush.Washed"] or 0) == before and bot:Now() < till do
				local wash = bot:Client("global.Plush.wash")
				if wash then
					local phase, round, share =
						Wash.phase({ shuts = wash.shuts, who = {}, count = 0, hill = false }, bot:Unix())
					if phase == "turns" and round ~= last and share > 0.62 and share < 0.86 then
						last = round
						bot:Try("Plush.Hold", {})
					end
				end
				bot:Wait(0.1)
			end
		end)
		toy("the lining", "lining", C.ById.zip, function()
			bot:Be(2)
			pull("zip", 0.48)
			bot:Be(1)
			local function under(): any
				return mine().lining
			end
			go(-150, -9, 4, under)
			bot:Need(bot:Wait(3, under) or under(), "plush", "she does not fall through the open zip")
			bot:Wait(4)
			local knot = bot:Client("global.Plush.knot")
			for _, n in Lining.order(knot.seed) do
				pull("knot_" .. n)
			end
			bot:Need(
				news("Plush.Lining", 4, function()
					go(C.LINING.knot, Lining.street(C.LINING.knot), 3)
					go(C.LINING.west + 5, 0, 3, function()
						return not under()
					end)
				end),
				"plush",
				"no way out at her chin"
			)
		end)
	end

	local function jelly(add: any)
		local Place, Bell, Clock, Sugar, Lift =
			t.Shared("Jelly", "Place"),
			t.Shared("Jelly", "Bell"),
			t.Shared("Jelly", "Clock"),
			t.Shared("Jelly", "Sugar"),
			t.Shared("Jelly", "Lift")
		local function stand(x: number, y: number, z: number, seconds: number)
			bot:Try("Mount.Walk", { x = x, y = y, z = z, r = 0 })
			bot:Wait(seconds)
		end

		-- Three bounces on her bell, into her mouth while it is open, sixteen pearls up, and out with a sneeze.
		local M = Place.MOUTH
		add("the pearls", "pearls", M.x, M.z, function()
			bot:Be(1)
			bot:Walk(M.x, M.z + 30, 8)
			local high = bot:Sys("Land"):Height(M.x, M.z)
			for _ = 1, 3 do
				bot:Wait(1.5)
			end
			local at = bot:At()
			local got
			for _ = 1, 40 do
				if Clock.open(bot:Unix() * 2) then
					stand(M.x, math.max(high, at.y) + 50, M.z, 0.1)
					got = bot:Ask("Jelly.Swallow", {})
					if bot:At().y < 0 then
						break
					end
				end
				bot:Wait(0.2)
			end
			bot:Need(bot:At().y < 0, "jelly", "her mouth does not take her in: " .. tostring(got))
			bot:Wait(2)
			for _, pearl in Bell.PEARLS do
				stand(Place.X + pearl.x, Bell.Y + pearl.y, Place.Z + pearl.z, 1)
			end
			stand(Place.X, Bell.Y + Bell.BUBBLE.y, Place.Z, 1)
			bot:Ask("Jelly.Bubble", {})
			bot:Need(bot:At().y > 0, "jelly", "in the first bubble, and it does not let her out")
			bot:Wait(3)
		end)
		add("the ticklish toe", "hippo", Place.HIPPO.x, Place.HIPPO.z, function()
			bot:Be(0)
			bot:Walk(Place.HIPPO.x, Place.HIPPO.z, 30)
			bot:Wait(14)
			bot:Ask("Jelly.Toe", {})
		end)
		add("the ants", "ants", Place.X + Sugar.X, Place.Z + Sugar.Z, function()
			bot:Be(0)
			bot:Walk(Place.X + Sugar.X, Place.Z + Sugar.Z, 20)
			bot:Wait(20)
			bot:Ask("Jelly.Sugar", {})
		end)
		add("the goldfish", "fish", Place.AXOLOTL.x, Place.AXOLOTL.z, function()
			bot:Be(0)
			bot:Walk(Place.AXOLOTL.x, Place.AXOLOTL.z, 12)
			local floor = bot:Sys("Land"):Height(Place.AXOLOTL.x, Place.AXOLOTL.z)
			for n = 1, 12 do
				stand(Place.AXOLOTL.x, floor + (Lift.HIGH + 4) * n / 12, Place.AXOLOTL.z, 0.9)
			end
			bot:Ask("Jelly.Look", {})
			bot:Wait(4)
		end)
	end

	local LANDS: { [string]: (any) -> () } = { toon = toon, plush = plush, jelly = jelly }

	return function(here: string, add: any)
		if LANDS[here] then
			LANDS[here](add)
		end
		-- In every land: the fire of today with somebody at it, and a bath in which she becomes something else.
		local Folk = bot.h:System("Folk")
		local fire = Folk and Folk:Camp(here)
		if fire then
			add("a camp", "camp_" .. here, fire.x, fire.z, function()
				bot:Walk(fire.x, fire.z, 9)
				bot:Ask("Folk.Greet", { who = "camp_" .. here })
				-- Whoever has won finds the next ones sitting there: from fire to fire, until she loses or has had enough.
				for _ = 1, 2 do
					if not bot:Fight() then
						break
					end
					bot:Wait(3)
					bot:Walk(fire.x, fire.z, 9)
					if not bot:Try("Folk.Greet", { who = "camp_" .. here }) then
						return
					end
				end
				if bot:FightNow() then
					bot:Fight()
				end
			end, "fight")
		end
		-- A round on the lawn: who steps in is in, with folk or friends; she runs about in it until the picture at the end.
		local Plays = bot.h:System("Plays")
		for _, lawn in if Plays then t.Shared("Plays", "Rules").lawns() else {} do
			if lawn.land == here then
				add("a round on the lawn", "plays_" .. here, lawn.x, lawn.z, function()
					local done = bot:Heard("Plays.Done")
					local before, till = #done, bot:Now() + 300
					bot:Be(1)
					bot:Walk(lawn.x, lawn.z, 20)
					local inside = bot:Wait(90, function()
						return Plays:In(bot.player) == here
					end)
					local shown, me = Plays:Row(here), bot:At()
					bot:Need(
						inside,
						"plays",
						string.format(
							"she stands on the lawn for 90 s, and no round takes her in: %s %s until %s, she is %d, %.0f studs from its middle at %.1f over its grass, busy with %s, behind %s",
							tostring(shown.game),
							tostring(shown.phase),
							if type(shown.till) == "number"
								then string.format("%.0f s", shown.till - bot:Unix())
								else tostring(shown.till),
							bot:Size(),
							bot:Far(lawn.x, lawn.z),
							(me.y or lawn.y) - lawn.y,
							tostring(bot:Sys("Mount"):Busy(bot.player)),
							tostring(bot:Sys("Mount"):Behind(bot.player))
						)
					)
					local turn = 0
					while #done == before and bot:Now() < till do
						local row = Plays:Row(here)
						if row and row.phase == "play" and not bot:Sys("Mount"):Busy(bot.player) then
							-- Round and round, from wherever she is: twelve studs a second, a kitten can do that.
							local is = bot:At()
							turn += 0.3
							local x, z =
								lawn.x + 20 * math.sin(turn) - is.x, lawn.z + 20 * math.cos(turn) - is.z
							local far = math.max(math.sqrt(x * x + z * z), 0.1)
							local step = math.min(6, far) / far
							bot:Try("Mount.Walk", {
								x = is.x + x * step,
								y = lawn.y,
								z = is.z + z * step,
								r = math.atan2(-x, -z),
							})
						end
						bot:Wait(0.5)
					end
					bot:Need(#done > before, "plays", "300 s on the lawn, and the round does not end")
				end)
			end
		end
		local at = bot:At()
		local best, least = nil, math.huge
		for _, one in bot:Sys("Land"):Spots(here, "bath") do
			local far = (one.x - at.x) ^ 2 + (one.z - at.z) ^ 2
			if far < least then
				best, least = one, far
			end
		end
		if best then
			add("a bath", "bath " .. best.id, best.x, best.z, function()
				bot:Be(1)
				bot:Walk(best.x, best.z, 2)
				bot:Wait(6) -- she splashes about
			end)
		end
	end
end
