--[[
	The first ten minutes of two friends (lune run scripts/evening -- --pair 10): two who know each other on Roblox join one server
	together, find each other, and try one thing after the other with four hands, with the actions their phones have. For each minute
	the report says what they did together, how long they stood side by side, and what each had to do alone, and whose turn that is.

		Pair.play(bot, t, options) -> report

	An act is { id, lane, does, one(me, her), two(me, her), proof?(a, b) }: `one` is what the first friend does, `two` the second, at the same
	time; both have to come to its end. proof = did it need the two of them? Without one it is something each does beside the other. What the servers refuse is kept with
	the words the player would have read. Nothing is given to them ("helped"): an act that does not work is a finding.
]]

local Bot = require("./Bot")
local Steps = require("./Steps")

local Pair = {}

local NEAR = 60 -- studs: they see each other's faces
local GAP = 120 -- the promise: something with four hands at least every two minutes

local function clock(seconds: number): string
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

local function words(problem: any): string
	if type(problem) == "table" then
		return string.format("%s: %s", problem.system, tostring(problem.why))
	end
	return "broke: " .. string.gsub(string.gsub(tostring(problem), "\n.*", ""), "^.-/systems/", "")
end

function Pair.play(first: any, t: any, options: any): string
	local h, pair = first.h, {} :: { any }
	local seconds, acts, near = {}, {}, {}
	local long = (tonumber(options.pair) or 10) * 60

	-- ─── What both of them know ───────────────────────────────────────────────────────

	local function both(a: any, b: any): boolean
		for _, fight in a:Client("global.Ring.fights") or {} do
			if type(fight) == "table" and fight.sides then
				if fight.sides["u" .. a.player.UserId] and fight.sides["u" .. b.player.UserId] then
					return true
				end
			end
		end
		return false
	end
	local function far(a: any, b: any): number
		local Mount = first.h:System("Mount")
		local one, two = Mount:Where(a.player), Mount:Where(b.player)
		return if one and two then math.sqrt((one.x - two.x) ^ 2 + (one.z - two.z) ^ 2) else math.huge
	end
	local seen = { fight = false, ride = false }
	local function look()
		local a, b = pair[1], pair[2]
		if not a or not b then
			return
		end
		local now = math.floor(a:Now())
		if seconds[now] or now < 0 then
			return
		end
		seconds[now] = true
		local minute = now // 60
		if far(a, b) <= NEAR then
			near[minute] = (near[minute] or 0) + 1
		end
		seen.fight = seen.fight or both(a, b)
		local riders = a:Client("global.Mount.riders") or {}
		for n, me in { a, b } do
			local row = riders["u" .. me.player.UserId]
			if row and row.behind == pair[3 - n].player.UserId then
				seen.ride = true
			end
		end
	end

	-- ─── What their hands do ──────────────────────────────────────────────────────────

	local function step(me: any, id: string)
		for _, row in me.steps do
			if row.id == id then
				if row.before then
					row.before()
				end
				row.run()
				return
			end
		end
		error("there is no step " .. id)
	end
	local function beside(me: any, her: any, studs: number)
		local at = her:At()
		if me:Far(at.x, at.z) > 150 then
			me:Ask("Hud.Go", { user = her.player.UserId })
			me:Wait(1)
			at = her:At()
		end
		if me:Far(at.x, at.z) > studs then
			me:Walk(at.x, at.z, studs)
		end
	end
	-- Off the lawn, also when nobody plays there yet: a game that begins gives both of them its own sizes.
	local function aside(me: any)
		local at, off = me:At(), t.Shared("Plays", "Config").EDGE + 40
		for _, lawn in t.Shared("Plays", "Rules").lawns() do
			if me:Far(lawn.x, lawn.z) < off then
				local a = math.atan2(at.x - lawn.x, at.z - lawn.z)
				me:Walk(lawn.x + math.sin(a) * off, lawn.z + math.cos(a) * off, 6)
			end
		end
	end
	local function face(me: any, her: any)
		local mine, at = me:At(), her:At()
		me:Try(
			"Mount.Walk",
			{ x = mine.x, y = mine.y, z = mine.z, r = math.atan2(mine.x - at.x, mine.z - at.z) }
		)
	end
	local function wait(me: any, most: number, what: string, system: string, fn: () -> any)
		me:Need(
			me:Wait(most, function()
				return fn() ~= nil and fn() ~= false
			end),
			system,
			what
		)
	end
	-- Her friend is in a fight: she walks up and in, as its button says.
	local function join(me: any, her: any)
		wait(me, 60, "her friend never came into a fight", "ring", function()
			return her:FightNow()
		end)
		beside(me, her, 40)
		local id = me:Need(her:FightNow(), "ring", "the fight was over before she stood there")
		if not me:FightNow() then
			me:Ask("Ring.Join", { fight = id })
		end
		me:Fight()
	end
	local function wild(me: any): any
		local at, best, least = me:At(), nil, math.huge
		for _, row in me:Sys("Wild"):Near(at.x, at.z, 900) do
			local away = me:Far(row.x, row.z)
			-- one that lies under its blanket for her says "Not just now." to her
			if
				not row.only
				and row.size <= 2
				and away < least
				and not me:Sys("Wild"):Waits(me.player, row.key)
			then
				best, least = row, away
			end
		end
		return me:Need(best, "wild", "no wild one for two within 900 studs")
	end

	local ACTS = {
		{
			id = "arrive",
			lane = "start",
			does = "each sees her own film of Big Mama; the face of the other one comes over her ranch",
			one = function(me)
				step(me, "mama")
			end,
			two = function(me)
				step(me, "mama")
			end,
		},
		{
			id = "find",
			lane = "hud",
			does = "a tap on her face on the map, and they stand beside each other",
			one = function(me, her)
				wait(me, 6, "her friend is not on her map", "hud", function()
					return (me:Client("session.Hud.pals") or {})["u" .. her.player.UserId]
				end)
				me:Try("Hud.Call", {})
			end,
			two = function(me, her)
				wait(me, 8, "her friend is not on her map", "hud", function()
					return (me:Client("session.Hud.pals") or {})["u" .. her.player.UserId]
				end)
				me:Ask("Hud.Go", { user = her.player.UserId })
				me:Wait(1)
			end,
			proof = function(a, b)
				return far(a, b) <= NEAR
			end,
		},
		{
			id = "ride out",
			lane = "body",
			does = "one light each, and off to the bridge side by side",
			one = function(me)
				step(me, "horse")
			end,
			two = function(me)
				step(me, "horse")
			end,
		},
		{
			id = "bridge",
			lane = "ring",
			does = "the big one on the bridge, both of them",
			one = function(me)
				step(me, "bridge")
			end,
			two = function(me, her)
				local fine, why = pcall(join, me, her)
				if not fine then
					step(me, "bridge") -- then hers, alone
					error(why, 0)
				end
			end,
			proof = function()
				return seen.fight
			end,
		},
		{
			id = "friend",
			lane = "friends",
			does = "each strokes the one she has won: three lights",
			one = function(me)
				step(me, "friend")
			end,
			two = function(me)
				if not me:Sys("Story"):Did(me.player, "bridge") then
					step(me, "bridge")
				end
				step(me, "friend")
			end,
		},
		{
			id = "carry",
			lane = "body",
			does = "one is a house, the other one sits up behind her and is carried to a wild one",
			one = function(me, her)
				me.hands.free()
				me:Be(2)
				wait(me, 20, "her friend does not get up behind her", "mount", function()
					if pair.up then -- she asks, and gets her yes
						pair.up = nil
						me:Try("Mount.Lift", { user = her.player.UserId })
					end
					local row = (me:Client("global.Mount.riders") or {})["u" .. her.player.UserId]
					return row and row.behind == me.player.UserId
				end)
				local best = wild(me)
				me:Walk(best.x, best.z, 60)
			end,
			two = function(me, her)
				me.hands.free()
				me:Be(0)
				wait(me, 20, "her friend is no house", "big", function()
					return her:Size() == 2
				end)
				beside(me, her, 12)
				local fine, no = me:Try("Mount.Climb", { user = her.player.UserId })
				local Mount = me:Sys("Mount")
				me:Need(
					fine,
					"mount",
					string.format(
						"Mount.Climb says: %s (she is held by %s, her friend by %s, %.0f studs apart)",
						tostring(no),
						tostring(Mount:Busy(me.player)),
						tostring(Mount:Busy(her.player)),
						far(me, her)
					)
				)
				pair.up = type(no) == "table" and no.asked
				me:Wait(120, function()
					return her.done == true
				end)
				me:Try("Mount.Off", {})
				me:Wait(1)
			end,
			proof = function()
				return seen.ride
			end,
		},
		{
			id = "wild one",
			lane = "ring",
			does = "one wild one, two monsters against it",
			one = function(me)
				me.hands.free()
				me.hands.meet(wild(me))
			end,
			two = function(me, her)
				join(me, her)
				if
					me:Wait(3, function()
						return type(me:Client("session.Hold.now")) == "table"
					end)
				then
					me:Hold()
				end
			end,
			proof = function()
				return seen.fight
			end,
		},
		{
			id = "noses",
			lane = "body",
			does = "their monsters touch noses: one light more for each",
			one = function(me)
				me.hands.free()
				aside(me)
				me:Be(1)
				me:Wait(12)
			end,
			two = function(me, her)
				me.hands.free()
				me:Be(1)
				beside(me, her, 8)
				face(me, her)
				face(her, me)
				wait(me, 6, "they stand nose to nose and nothing comes of it", "mount", function()
					return #me.heard["Mount.Nosed"] > 0
				end)
			end,
			proof = function(a, b)
				return #a.heard["Mount.Nosed"] > 0 and #b.heard["Mount.Nosed"] > 0
			end,
		},
		{
			id = "one thing",
			lane = "body",
			does = "the lights of both in one house: it gets up as a hill",
			one = function(me)
				me.hands.free()
				me:Be(0)
				local at, best, least = me:At(), nil, 700
				for _, row in me:Sys("Land"):Things(at.x, at.z, 700) do
					local away = me:Far(row.x, row.z)
					if row.natural == 2 and me:Sys("Big"):Size(row.key) == 2 and away < least then
						best, least = row, away
					end
				end
				best = me:Need(best, "land", "no house to fill within 700 studs")
				pair.thing = best
				me:Walk(best.x, best.z, 30)
				local fine, why
				for _ = 1, 8 do -- alone she has not enough for it: it begins when her friend stands there as well
					fine, why = me:Try("Big.Size", { key = best.key, size = 3 })
					if fine then
						break
					end
					me:Wait(1.5)
				end
				me:Wait(8)
				me:Need(fine, "big", "the first hand on a house: " .. tostring(why))
			end,
			two = function(me, her)
				me.hands.free()
				me:Be(0)
				wait(me, 60, "her friend has chosen nothing", "big", function()
					return pair.thing and her:Far(pair.thing.x, pair.thing.z) <= 34
				end)
				beside(me, her, 16)
				me:Wait(1)
				me:Ask("Big.Size", { key = pair.thing.key, size = 3 })
				me:Wait(3)
				me:Try("Big.Size", { key = pair.thing.key, size = 2 })
			end,
			proof = function(a, b)
				return #a.heard["Big.Together"] + #b.heard["Big.Together"] > 0
			end,
		},
		{
			id = "play fight",
			lane = "folk",
			does = "a play fight between the two",
			one = function(me, her)
				me.hands.free()
				beside(me, her, 20)
				me:Ask("Ring.Duel", { user = her.player.UserId, cup = 3 })
				wait(me, 15, "asked, and no fight came", "ring", function()
					return me:FightNow()
				end)
				me:Fight()
			end,
			two = function(me, her)
				me.hands.free()
				me:Wait(4)
				me:Ask("Ring.Duel", { user = her.player.UserId, cup = 3 })
				wait(me, 6, "said yes, and no fight came", "ring", function()
					return me:FightNow()
				end)
				me:Fight()
			end,
			proof = function()
				return seen.fight
			end,
		},
		{
			id = "visit",
			lane = "home",
			does = "home to one of them, and the other one gets the hammer there",
			one = function(me, her)
				me.hands.free()
				local site = me:Need(me:Sys("Home"):Site(me.player), "home", "she has no ranch")
				me:Walk(site.x, site.z, 60)
				me:Need(
					me:Wait(20, function()
						return far(me, her) <= NEAR
					end),
					"home",
					"her friend does not come in"
				)
				me:Ask("Home.Invite", { user = her.player.UserId, on = true })
				pair.asked = true
				me:Wait(4)
			end,
			two = function(me, her)
				me.hands.free()
				wait(me, 90, "her friend is not at home", "home", function()
					local site = her:Sys("Home"):Site(her.player)
					return site and her:Far(site.x, site.z) <= 70
				end)
				me:Ask("Hud.Go", { user = her.player.UserId })
				wait(me, 25, "nobody gives her the hammer", "home", function()
					return pair.asked
				end)
				me:Wait(2)
			end,
			proof = function(a, b)
				return pair.asked and far(a, b) <= 2 * NEAR
			end,
		},
		{
			id = "seesaw",
			lane = "games",
			does = "both on one seesaw, into the next land",
			one = function(me)
				me.hands.free()
				local best, least
				for _, board in me:Sys("Leap"):Boards("toon") do
					local away = me:Far(board.x, board.z)
					if not least or away < least then
						best, least = board, away
					end
				end
				pair.board = me:Need(best, "leap", "Toon has no seesaw")
				me:Be(1)
				me:Walk(best.x, best.z, 20)
				me:Need(
					me:Wait(60, function()
						return pair.ready
					end),
					"leap",
					"her friend is not there"
				)
				me:Ask("Leap.Jump", { seam = best.seam, off = 40 })
				me:Wait(12)
			end,
			two = function(me, her)
				me.hands.free()
				me:Be(1)
				wait(me, 60, "her friend has chosen no seesaw", "leap", function()
					return pair.board
				end)
				me:Walk(pair.board.x, pair.board.z, 20)
				pair.ready = true
				me:Wait(2)
				me:Ask("Leap.Jump", { seam = pair.board.seam, off = 40 })
				me:Wait(12)
				local _ = her
			end,
			proof = function(a, b)
				for _, me in { a, b } do
					for _, leap in me.heard["Leap.Leapt"] do
						if leap.with then
							return true
						end
					end
				end
				return false
			end,
		},
		{
			id = "come",
			lane = "hud",
			does = "one rides off, calls, and the other one says yes and is there",
			one = function(me)
				me.hands.free()
				local at = me:At()
				me:Be(1)
				me:Walk(at.x * 0.4, at.z * 0.4 + 60, 40)
				me:Ask("Hud.Call", {})
				me:Wait(8)
			end,
			two = function(me, her)
				local before = h:LastEvent(me.player, "Hud.Pal")
				wait(me, 90, "nobody calls her", "hud", function()
					local last = h:LastEvent(me.player, "Hud.Pal")
					return last and last ~= before and last.payload.kind == "come"
				end)
				me:Ask("Hud.Yes", { user = her.player.UserId })
				me:Ask("Hud.Go", { user = her.player.UserId })
				me:Wait(1)
			end,
			proof = function(a, b)
				return far(a, b) <= NEAR
			end,
		},
		{
			id = "small thing",
			lane = "body",
			does = "a small thing gets a light from one and two from the other: a house",
			one = function(me)
				me.hands.free()
				me:Be(0)
				local at, best, least = me:At(), nil, 700
				for _, row in me:Sys("Land"):Things(at.x, at.z, 700) do
					local away = me:Far(row.x, row.z)
					if
						row.natural == 0
						and me:Sys("Big"):Size(row.key) == 0
						and away < least
						and (me:Sys("Big"):Look(row.key, me.player) or {}).may
					then
						best, least = row, away
					end
				end
				best = me:Need(best, "land", "nothing small within 700 studs")
				me:Walk(best.x, best.z, 20)
				me:Ask("Big.Size", { key = best.key, size = 1 })
				pair.small = best
				me:Wait(10)
				me:Try("Big.Size", { key = best.key, size = 0 })
			end,
			two = function(me, her)
				me.hands.free()
				me:Be(0)
				wait(me, 60, "her friend has chosen nothing", "big", function()
					return pair.small
				end)
				beside(me, her, 16)
				me:Ask("Big.Size", { key = pair.small.key, size = 2 })
				me:Wait(4)
				me:Try("Big.Size", { key = pair.small.key, size = 0 })
			end,
			proof = function(a, b)
				return #a.heard["Big.Together"] + #b.heard["Big.Together"] > 0
			end,
		},
		{
			id = "all in one",
			lane = "body",
			does = "one lends the other all her lights: a hill to ride for a minute and a half",
			one = function(me, her)
				me.hands.free()
				me:Be(0)
				beside(me, her, 20)
				me:Wait(20, function()
					return pair.open
				end)
				me:Ask("Big.Lend", { user = her.player.UserId, n = me:Sys("Big"):Free(me.player) })
				me:Wait(6)
			end,
			two = function(me)
				me.hands.free()
				me:Be(0)
				local Big = me:Sys("Big")
				local had = Big:Free(me.player)
				pair.open = true
				wait(me, 60, "no light comes", "big", function()
					return Big:Free(me.player) > had
				end)
				me:Need(
					Big:Free(me.player) >= 8,
					"big",
					string.format("both together have %d lights, a hill wants 8", Big:Free(me.player))
				)
				me:Be(3)
				me:Wait(4)
				pair.hill = true
			end,
			proof = function()
				return pair.hill == true
			end,
		},
		{
			id = "another one",
			lane = "ring",
			does = "the next wild one, found by the other one",
			one = function(me, her)
				join(me, her)
				if
					me:Wait(3, function()
						return type(me:Client("session.Hold.now")) == "table"
					end)
				then
					me:Hold()
				end
			end,
			two = function(me)
				me.hands.free()
				me.hands.meet(wild(me))
			end,
			proof = function()
				return seen.fight
			end,
		},
		{
			id = "swap",
			lane = "folk",
			does = "a swap: each lays one of hers on the blanket",
			one = function(me, her)
				me.hands.free()
				beside(me, her, 12)
				me:Ask("Folk.Offer", { user = her.player.UserId })
				me:Wait(8)
			end,
			two = function(me, her)
				me.hands.free()
				me:Wait(12, function()
					return her.last[#her.last] == "Folk.Offer"
				end)
				me:Wait(2)
				pair.swap = me:Try("Folk.Offer", { user = her.player.UserId })
				me:Wait(2)
				me:Try("Folk.Leave", {})
			end,
			proof = function()
				return pair.swap == true
			end,
		},
		{
			id = "a light at her gate",
			lane = "home",
			does = "one leaves a light burning at the other one's gate, and she finds it",
			one = function(me, her)
				me.hands.free()
				me:Be(0)
				local x, z = me:Sys("Home"):Spot(her.player, 0, 46)
				me:Walk(x, z, 10)
				me:Ask("Home.Light", { user = her.player.UserId, on = true })
				pair.lamp = true
				me:Wait(4)
			end,
			two = function(me, her)
				me.hands.free()
				local x, z = me:Sys("Home"):Spot(me.player, 0, 46)
				me:Walk(x, z, 14)
				wait(me, 90, "no light burns at her gate", "home", function()
					return pair.lamp
				end)
				me:Wait(1)
				me:Ask("Home.Found", { user = her.player.UserId })
				pair.found = true
			end,
			proof = function()
				return pair.found == true
			end,
		},
		{
			id = "the gong",
			lane = "hills",
			does = "a hill wakes: both scratch it and pull its hearts",
			one = function(me)
				me.hands.free()
				local see = me:Need(me.hands.up(), "hills", "no hill is awake at this minute")
				pair.awake = see
				me:Need(
					me:Hill(me.t.Shared("Hills", "Config").ByKey[see.key], 240) == true,
					"hills",
					"it went to sleep again"
				)
			end,
			two = function(me)
				me.hands.free()
				local see = me:Need(me.hands.up(), "hills", "no hill is awake at this minute")
				me:Need(
					me:Hill(me.t.Shared("Hills", "Config").ByKey[see.key], 240) == true,
					"hills",
					"it went to sleep again"
				)
			end,
			proof = function(a, b)
				return #a.heard["Hills.Over"] > 0 and #b.heard["Hills.Over"] > 0
			end,
		},
		{
			id = "one more",
			lane = "ring",
			does = "and one more wild one",
			one = function(me)
				me.hands.free()
				me.hands.meet(wild(me))
			end,
			two = function(me, her)
				join(me, her)
			end,
			proof = function()
				return seen.fight
			end,
		},
	}

	-- ─── Both at once ─────────────────────────────────────────────────────────────────

	Steps({}, t) -- once before they start: what it requires must be loaded, loading would give up a turn
	-- Friends on Roblox from the start: the servers ask in the moment the second one arrives.
	local everybody = setmetatable({}, {
		__index = function()
			return true
		end,
	})
	setmetatable(h.adapters.friends, {
		__index = function()
			return everybody
		end,
	})
	Bot.together(first, 2, function(me: any, n: number)
		pair[n] = me
		me._write = function(self)
			Bot._write(self)
			look()
		end
		for _, topic in { "Mount.Nosed", "Big.Together", "Leap.Leapt" } do
			me.heard[topic] = {}
			h.kernel.Bus:Subscribe(topic, function(player, detail)
				if player == me.player then
					table.insert(me.heard[topic], detail)
				end
			end)
		end
		me.steps, me.shrugs, me.gaveup = Steps(me, t), {}, {}
		me:Wait(2, function()
			return pair[2] ~= nil
		end)
		local her = pair[3 - n]
		for i, act in ACTS do
			-- Whoever is ready first waits for the other one.
			me.at_, me.done = i, false
			me:Wait(200, function()
				return her.at_ == i or her.over
			end)
			if her.over or me:Now() >= long and i > 1 then
				break
			end
			local row = acts[i]
			if not row then
				row = { act = act, from = me:Now(), why = {} }
				acts[i] = row
				seen.fight, seen.ride = false, false
			end
			me:Doing(act.does)
			local fine, problem = pcall(if n == 1 then act.one else act.two, me, her)
			if not fine then
				row.why[n] = words(problem)
			end
			me.done = true
			row.till = me:Now()
			me:Wait(200, function()
				return her.done == true and her.at_ == i or her.at_ and her.at_ > i or her.over
			end)
			if row.together == nil then -- the first of the two to get here says how it was
				if act.proof then
					row.together = act.proof(pair[1], pair[2]) == true
				end
			end
			me:_say(
				string.format(
					"%s %s %s %s\n",
					clock(me:Now()),
					if n == 1 then "A" else "B",
					act.id,
					row.why[n] or "fine"
				)
			)
		end
		me.over = true
		return true
	end)

	-- ─── The report ───────────────────────────────────────────────────────────────────

	local lines = {
		"# The first ten minutes of two friends\n",
		string.format(
			"`lune run scripts/evening -- --pair %d --seed %d`. Two friends on Roblox join one server together. Time is time played by the bots; children take longer.\n",
			long // 60,
			options.seed
		),
		"| Minute | Together, with four hands | Side by side | Each for herself |\n|---|---|---|---|",
	}
	for minute = 0, long // 60 - 1 do
		local with, alone = {}, {}
		for _, row in acts do
			if row.from // 60 <= minute and (row.till or row.from) // 60 >= minute then
				local list = if row.together then with else alone
				table.insert(list, row.act.does)
			end
		end
		table.insert(
			lines,
			string.format(
				"| %d | %s | %d s | %s |",
				minute,
				table.concat(with, "; "),
				near[minute] or 0,
				table.concat(alone, "; ")
			)
		)
	end
	table.insert(lines, "\n## Every act\n")
	local last, worst, gaps = 0, 0, {}
	for _, row in acts do
		local why = {}
		for n = 1, 2 do
			if row.why[n] then
				table.insert(why, (if n == 1 then "the first: " else "the second: ") .. row.why[n])
			end
		end
		table.insert(
			lines,
			string.format(
				"- %s to %s **%s** (%s): %s%s",
				clock(row.from),
				clock(row.till or row.from),
				row.act.id,
				row.act.lane,
				if row.together
					then "together"
					elseif row.act.proof then "NOT together"
					else "each her own, by design",
				if #why > 0 then ". " .. table.concat(why, "; ") else ""
			)
		)
		if row.together then
			worst = math.max(worst, row.from - last)
			if row.from - last > GAP then
				table.insert(gaps, clock(last) .. " to " .. clock(row.from))
			end
			last = row.till
		end
	end
	local ends = math.min(long, pair[1]:Now())
	if ends < long - 1 then
		table.insert(lines, string.format("- At %s they had tried everything this run knows.", clock(ends)))
	end
	worst = math.max(worst, ends - last)
	if ends - last > GAP then
		table.insert(gaps, clock(last) .. " to " .. clock(ends))
	end
	table.insert(
		lines,
		string.format(
			"\nThe longest time without anything for four hands: %s. %s",
			clock(worst),
			if #gaps == 0
				then "Never more than two minutes."
				else "Longer than two minutes: " .. table.concat(gaps, ", ") .. "."
		)
	)
	return table.concat(lines, "\n") .. "\n"
end

return Pair
