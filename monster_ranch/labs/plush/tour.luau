--[[
	Plays Plush Hills on the true servers of the whole game, with the actions a player has: every cord and pal that one player can do alone.
	Says for each stop: done or stuck and why, how long it took, and what it paid. The bot is the one of scripts/evening.
		python tools/line.py dreams + view ! lune run labs/plush/tour            all            ... tour zip bear        only these
	Given, not earned: the lands (so she has eight lights for a hill) and the way to Plush. Not in it: the sock (ten bodies) and the footprint (story).
]]

local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
local MockAdapters = require("../../scripts/runtime/MockAdapters")
local TestKernel = require("../../scripts/runtime/TestKernel")

Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local warnings = {}
Loader.setGlobal("warn", function(...)
	table.insert(warnings, table.concat({ tostring((...)), tostring((select(2, ...))) }, " "))
end)
Loader.setGlobal("print", function() end)

local t = {
	TestKernel = TestKernel,
	MockAdapters = MockAdapters,
	Loader = Loader,
	warnings = warnings,
	Content = function(name)
		return Loader.get("Content." .. name)
	end,
	Shared = function(system, module)
		return Loader.get("Systems." .. system .. "." .. module)
	end,
}
local Bot = require("../../scripts/evening/Bot")
local bot = Bot.new(t, { seed = 1, nonsense = 0, players = 1 })
local h, me = bot.h, bot.player
local Config, Pull = t.Shared("Plush", "Config"), t.Shared("Plush", "Pull")
local Seek, Wash, Lining, Tug =
	t.Shared("Plush", "Seek"),
	t.Shared("Plush", "Wash"),
	t.Shared("Plush", "Lining"),
	t.Shared("Plush", "Tug")

local heard: { [string]: { any } } = {}
for _, topic in { "Pulled", "Sought", "Lining", "Tug", "Kicked", "Washed", "Carried" } do
	heard[topic] = {}
	h.kernel.Bus:Subscribe("Plush." .. topic, function(player, news)
		if player == me then
			table.insert(heard[topic], news)
		end
	end)
end
local function news(topic: string, seconds: number): any
	local list, before = heard[topic], #heard[topic]
	return bot:Wait(seconds, function()
		return #list > before
	end) and list[#list] or nil
end
local function unix(): number
	return h.adapters.Clock.Unix()
end
local function go(x: number, z: number, near: number?, till: any?)
	local wx, wz = Config.at(x, z)
	bot:Walk(wx, wz, near or 3, till)
end
local function put(x: number, z: number)
	local wx, wz = Config.at(x, z)
	bot:Sys("Mount"):Put(me, wx, bot:Sys("Land"):Height(wx, wz), wz, "test")
	bot:Wait(0.6)
end
local function out(id: string): number
	return bot:Sys("Plush"):Out(id)
end
local function need(value: any, why: string): any
	return bot:Need(value, "plush", why)
end

-- Takes it, walks until it is all the way out (or as far as `to`), and lets go.
local function pull(id: string, to: number?, keep: boolean?)
	local row, size = Config.ById[id], bot:Size()
	go(row.x, row.z, 3 + Config.WIDE[size + 1])
	bot:Ask("Plush.Grab", { cord = id })
	local at = bot:At()
	local dx, dz = at.x - Config.LAND.x - row.x, at.z - Config.LAND.z - row.z
	local far = math.sqrt(dx * dx + dz * dz)
	local dir = row.dir or (if far > 0.5 then { dx / far, dz / far } else { 0, 1 })
	local goal, till = to or 0.98, bot:Now() + 40
	local reached = false
	while bot:Now() < till and not reached do
		local state = Pull.new(row)
		state.out = out(id)
		local x, z, long = Pull.leash(state, Config.WIDE[size + 1])
		go(x + dir[1] * (long - 0.5), z + dir[2] * (long - 0.5), 1.5, function()
			return out(id) >= goal or not h:Session(me, "Plush").cord
		end)
		bot:Wait(0.1)
		reached = out(id) >= goal
		if not h:Session(me, "Plush").cord then
			break
		end
	end
	need(reached, string.format("%s came only %.2f of its way", id, out(id)))
	if not keep then
		bot:Try("Plush.Let", {})
		bot:Wait(0.2)
	end
end

local stops = {
	{
		"mobile",
		function()
			bot:Be(1)
			put(190, -230)
			pull("mobile")
			local on = false
			go(Config.LIFT.x, Config.LIFT.z, 2, function()
				on = h:Session(me, "Plush").cord == "lift"
				return on
			end)
			local got = need(news("Carried", 12), "the turning mobile takes nobody along")
			local up = bot:At().y
			need(got.by == "mobile" and up > 200, "she was put down at " .. up)
		end,
	},
	{
		"bear",
		function()
			bot:Be(1)
			put(330, 300)
			go(Config.HUG.x, Config.HUG.z)
			local got = news("Carried", 12)
			local at = bot:At()
			need(
				got,
				string.format(
					"the bear does not hug: at %.0f %.0f %.0f, floor %.0f, busy %s",
					at.x - Config.LAND.x,
					at.y,
					at.z - Config.LAND.z,
					bot:Sys("Land"):Floor(at.x, at.z),
					tostring(bot:Sys("Mount"):Busy(me))
				)
			)
			need(got.by == "bear", "carried by " .. tostring(got.by))
		end,
	},
	{
		"toe",
		function()
			bot:Be(1)
			put(Config.TOE.x + 24, -62)
			local before = #heard.Kicked
			for i = 1, 40 do
				local x, z = Config.at(Config.TOE.x + (i % 2 * 2 - 1) * 8, Config.TOE.z)
				if bot:Sys("Mount"):Busy(me) or #heard.Kicked > before then
					break
				end
				bot:Walk(x, z, 3, function()
					return bot:Sys("Mount"):Busy(me) ~= nil
				end)
			end
			need(#heard.Kicked > before or news("Kicked", 6), "no kick")
		end,
	},
	{
		"washer",
		function()
			bot:Be(1)
			put(216, 350)
			pull("washer")
			go(Config.WASH.mouth.x, Config.WASH.mouth.z, 4, function()
				return bot:Sys("Mount"):Busy(me) == "wash"
			end)
			need(
				bot:Wait(2, function()
					return bot:Sys("Mount"):Busy(me) == "wash"
				end),
				"the drum does not take her in"
			)
			local before, last, till = #heard.Washed, 0, bot:Now() + 30
			while #heard.Washed == before and bot:Now() < till do
				local wash = bot:Client("global.Plush.wash")
				if wash then
					local phase, round, share =
						Wash.phase({ shuts = wash.shuts, who = {}, count = 0, hill = false }, unix())
					if phase == "turns" and round ~= last and share > 0.62 and share < 0.86 then
						last = round
						bot:Try("Plush.Hold", {})
					end
				end
				bot:Wait(0.1)
			end
			local got = need(heard.Washed[before + 1], "it never ends")
			need(got.held >= 5, "held only " .. got.held .. " of 7")
			return "held " .. got.held
		end,
	},
	{
		"duck",
		function()
			bot:Be(0)
			put(118, 215)
			pull("duck_5")
			need(bot:Sys("Plush"):Follows(me) == "duck_5", "the duck stays")
			bot:Be(1)
		end,
	},
	{
		"star",
		function()
			bot:Be(0)
			put(-505, -515)
			pull("star")
			need(h:Client(me).global.Plush.lit > unix(), "it stays dark under the bed")
			bot:Be(1)
		end,
	},
	{
		"tug",
		function()
			put(162, -425)
			bot:Be(3)
			go(Config.TUG.x, Config.TUG.z, 24)
			bot:Ask("Plush.Grab", { cord = "tug" })
			local mirror, before, till = Tug.new(), #heard.Tug, bot:Now() + 90
			local walks: boolean? = nil
			while #heard.Tug == before and bot:Now() < till do
				local tug = bot:Client("global.Plush.tug")
				local want = not (tug and tug.heaves)
				if want ~= walks then
					walks = want
					bot:Try("Plush.Lean", { walk = want })
				end
				bot:Wait(0.2)
			end
			local got = need(heard.Tug[before + 1], "undecided after 90 s, rope at " .. tostring(mirror.rope))
			bot:Be(1)
			need(got.won, "a hill who digs in at each heave loses")
		end,
	},
	{
		"zip",
		function()
			put(-80, -9)
			bot:Be(2) -- a house alone, as most players have it on their first day here
			pull("zip", 0.48)
			local stars = bot:Sys("Bag"):Count(me, "star")
			bot:Be(1)
			go(-150, -9, 4, function()
				return h:Session(me, "Plush").lining
			end)
			need(
				bot:Wait(3, function()
					return h:Session(me, "Plush").lining
				end),
				"she does not fall through the open zip"
			)
			bot:Wait(3)
			for n = 1, Config.LINING.pockets do
				local row = Config.ById["pocket_" .. n]
				if row.x > Config.LINING.knot then
					pull(row.id)
				end
			end
			local paid = bot:Sys("Bag"):Count(me, "star") - stars
			need(paid > 0, "pockets pay nothing")
			local knot = h:Client(me).global.Plush.knot
			for _, n in Lining.order(knot.seed) do
				pull("knot_" .. n)
			end
			local before = #heard.Lining
			go(Config.LINING.knot, Lining.street(Config.LINING.knot), 3)
			go(Config.LINING.west + 5, 0, 3, function()
				return #heard.Lining > before
			end)
			need(#heard.Lining > before or news("Lining", 3), "no way out at her chin")
			return "pockets paid " .. paid
		end,
	},
	{
		"seek",
		function()
			bot:Be(1)
			put(-420, -40)
			pull("whisker")
			need(h:Client(me).global.Plush.seek, "she sleeps on")
			local Land = bot:Sys("Land")
			local best, near
			for _, hide in
				Seek.hides(Land:Rows("plush"), function(row)
					return Land:Place(row).Position.Y - Land:Height(row.x, row.z)
				end)
			do
				local at = bot:At()
				local x, z = at.x - Config.LAND.x, at.z - Config.LAND.z
				local far = math.sqrt((x - hide.x) ^ 2 + (z - hide.z) ^ 2)
				if
					Seek.passes(1, hide.x, hide.z, { hide })
					and hide.wide < 30
					and (not near or far < near)
				then
					best, near = hide, far
				end
			end
			need(best, "there is nothing to hide behind")
			local before = #heard.Sought
			local side = 1
			for _ = 1, 8 do
				local r = best.wide / 2 + 5
				pcall(go, best.x + side * r, best.z, 3)
				side = -side
				if bot:Wait(22, function()
					return #heard.Sought > before
				end) then
					break
				end
			end
			local got = need(heard.Sought[before + 1], "the round never ends")
			need(
				not got.found,
				"found beside a thing " .. best.wide .. " wide, " .. near .. " studs from her"
			)
			return "paid " .. got.stars .. ", hid " .. math.floor(near) .. " studs off"
		end,
	},
}

local only = {}
for _, word in process.args do
	if word ~= "--" then
		only[word] = true
	end
end
for id, why in bot.failed do
	print("did not start:", id, why)
end
bot:Sys("Mount")
for _, land in { "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" } do
	pcall(function()
		bot:Sys("Big"):Grant(me, land)
	end)
end
-- Somebody new sits in the opening film; the tour begins after it.
bot:Wait(1)
bot:Try("Story.Seen", { step = "mama" })
bot:Wait(10, function()
	return bot:Sys("Mount"):Busy(me) == nil
end)
local good, all = 0, 0
for _, stop in stops do
	if next(only) == nil or only[stop[1]] then
		all += 1
		local began, had = bot:Now(), bot:Sys("Bag"):Count(me, "star")
		local fine, said = xpcall(stop[2], function(problem)
			return if type(problem) == "table"
				then problem
				else { why = debug.traceback(tostring(problem), 2) }
		end)
		good += if fine then 1 else 0
		print(
			string.format(
				"%-8s %-5s %5.0f s  %4d stars  %s",
				stop[1],
				if fine then "done" else "STUCK",
				bot:Now() - began,
				bot:Sys("Bag"):Count(me, "star") - had,
				if fine then tostring(said or "") else `{said.system or ""}: {said.why}`
			)
		)
		if not fine then -- the next one begins with a free body
			bot:Try("Plush.Let", {})
			bot:Wait(8)
		end
	end
end
print(good .. " of " .. all .. " done; warnings " .. #warnings)
for i = 1, math.min(5, #warnings) do
	print("  " .. string.sub(warnings[i], 1, 300))
end
process.exit(if good == all then 0 else 1)
