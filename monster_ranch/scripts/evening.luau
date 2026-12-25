--[[
	The bot that plays the first evening (design/wild/BUILD.md 1) on the real servers of the new game, headless, with the
	actions a player has, and says for each step: reached, or stuck and at whose system.
		lune run scripts/evening                      one player, the whole table
		lune run scripts/evening -- --brief           only the table
		lune run scripts/evening -- --nonsense 60     before each step 60 seconds of a player who taps everything and walks off
		lune run scripts/evening -- --players 3       so many newcomers on one server, each at her own pace: a table of who came when, and what stopped whom
		lune run scripts/evening -- --pair 10         two friends for ten minutes: for each minute what they did together (evening/Pair)
		lune run scripts/evening -- --from hill --to giant     only these steps; it goes on from what the step before left in
		                                              build/evening/<step>.json (every run writes it after every step)
		lune run scripts/evening -- --phone --from gap --to gap       with the real client beside it (evening/Thumb): the bot presses what
		                                              the glass shows, and says what nobody could have pressed. One to three minutes a
		                                              step, so through the queue: python tools/line.py start + test ! lune run scripts/evening ...
		lune run scripts/evening -- --clumsy          somebody who gets everything wrong first (evening/Clumsy) and still has to arrive
		lune run scripts/evening -- --minutes 15 --days 10     a small player, so long each day (evening/Small): when does she call a Hill
		                                              --looks 12: so many seconds between two things instead of 3, the bot is quick;
		                                              --eyes 260: she knows only of what is so near, of caps, and of where the light leads
		lune run scripts/evening -- --minutes 52 --days 2 --follow     she only ever follows the light on her shoulder (evening/Led): every goal has
		                                              to end with something she sees
		lune run scripts/evening -- --pay             stars per minute of each kind of play, over all whole runs so far (evening/Pay)
		lune run scripts/evening -- --day 2           the second evening, 16 hours after the first one ended (evening/Day2); --away 504
		lune run scripts/evening -- --release 14      this day of the release (content/Opening); 0 when nothing is said, the day it opens
		lune run scripts/evening -- --out previews/reports/evening.md     --seed 1

	What a step needs from an earlier one that is stuck is given to the bot ("helped"), so that one stuck step does not hide
	the next. Below the table stands the diary (evening/Diary): time in each size, activities per ten minutes, the longest stretch without
	anything new. Every mark is the first thing that went wrong, with the refusal the player would have read.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local Loader = require("./runtime/Loader")
local MockAdapters = require("./runtime/MockAdapters")
local TestKernel = require("./runtime/TestKernel")
local ClientHarness = require("./runtime/ClientHarness")

local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)
local warnings: { string } = {}
Loader.setGlobal("warn", function(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	table.insert(warnings, table.concat(parts, " "))
end)
Loader.setGlobal("print", function() end)
-- Nobody waits for real time here: several bots share one clock, and only they may give up their turn.
local task = table.clone(require("@lune/task"))
task.wait = function()
	return 0
end
Loader.setGlobal("task", task)

local options: any = { seed = 1, nonsense = 0, players = 1, release = 0, day = 1, away = 16 }
local index = if process.args[1] == "--" then 2 else 1
while process.args[index] do
	local name = string.match(process.args[index], "^%-%-(%w+)$")
	assert(name, "unknown argument " .. process.args[index])
	if name == "pay" then
		options.pay = "previews/reports/pay"
	elseif name == "brief" or name == "phone" or name == "clumsy" or name == "follow" then
		options[name] = true
	else
		index += 1
		options[name] = tonumber(process.args[index]) or process.args[index]
	end
	index += 1
end

local ok, err = xpcall(function()
	local Pay = require("./evening/Pay")
	if options.pay then
		print(Pay.report(options.pay))
		return
	end
	local Bot = require("./evening/Bot")
	local Steps = require("./evening/Steps")
	local Thumb = require("./evening/Thumb")
	local Clumsy = require("./evening/Clumsy")
	local t = {
		TestKernel = TestKernel,
		MockAdapters = MockAdapters,
		ClientHarness = ClientHarness,
		Loader = Loader,
		warnings = warnings,
		Content = function(name)
			return Loader.get("Content." .. name)
		end,
		Shared = function(system, module)
			return Loader.get("Systems." .. system .. "." .. module)
		end,
	}
	-- The day the game opens: what comes later (content/Opening) is not there yet. --release 14 and 35 ask for other days.
	t.Content("Opening").pretend(options.release)
	local function plan(bot: any): { any }
		local steps = Steps(bot, t)
		if options.try then
			return require("./evening/Try")(bot, t, options.try)
		end
		return if options.day == 2 then require("./evening/Day2")(bot, t) else steps
	end
	local names = plan({}) -- only to know their order
	local function place(id: string?): number?
		for i, step in names do
			if step.id == id then
				return i
			end
		end
		assert(id == nil, "there is no step " .. tostring(id))
		return nil
	end
	options.first, options.last = place(options.from) or 1, place(options.to) or #names
	options.after = if options.first > 1
		then names[options.first - 1].id
		elseif options.day == 2 or options.try then "bed" -- where the first evening has ended
		else nil
	local bot = Bot.new(t, options)
	bot.trace = options.trace
	local text
	if options.minutes then
		text = require("./evening/Small").play(bot, t, options)
	elseif options.pair then
		text = require("./evening/Pair").play(bot, t, options)
	elseif options.players > 1 then
		text = Bot.crowd(
			Bot.together(bot, options.players, function(one)
				return { bot = one, rows = Bot.play(one, plan(one), options) }
			end),
			options
		)
	else
		if options.phone then
			ClientHarness.SmallSkies = true
			Thumb.take(bot, t)
		end
		if options.clumsy then
			Clumsy.take(bot)
		end
		text = Bot.report(bot, Bot.play(bot, plan(bot), options), options)
		if options.clumsy then
			text ..= "\n" .. Clumsy.report(bot) .. "\n"
		end
		if options.phone then
			text ..= "\n" .. Thumb.report(bot)
		end
	end
	if
		options.players == 1
		and not options.pair
		and not options.minutes
		and options.day == 1
		and not options.from
		and not options.phone
		and not options.clumsy
	then
		Pay.keep(bot, options.seed)
	end
	if options.out then
		fs.writeFile(options.out, text)
	end
	print(text)
end, function(problem)
	return debug.traceback(tostring(problem), 2)
end)
if not ok then
	print(err)
	process.exit(1)
end
process.exit(0)
