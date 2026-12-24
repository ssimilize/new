--[[
	The bot that plays the first evening (design/wild/BUILD.md 1) on the real servers of the new game, headless, with the
	actions a player has, and says for each step: reached, or stuck and at whose system.
		lune run scripts/evening                      one player, the whole table
		lune run scripts/evening -- --brief           only the table
		lune run scripts/evening -- --nonsense 60     before each step 60 seconds of a player who taps everything and walks off
		lune run scripts/evening -- --players 3       so many newcomers on one server, each at her own pace: a table of who came when, and what stopped whom
		lune run scripts/evening -- --from hill --to giant     only these steps; it goes on from what the step before left in
		                                              build/evening/<step>.json (every run writes it after every step)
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

local options: any = { seed = 1, nonsense = 0, players = 1 }
local index = if process.args[1] == "--" then 2 else 1
while process.args[index] do
	local name = string.match(process.args[index], "^%-%-(%w+)$")
	assert(name, "unknown argument " .. process.args[index])
	if name == "brief" then
		options.brief = true
	else
		index += 1
		options[name] = tonumber(process.args[index]) or process.args[index]
	end
	index += 1
end

local ok, err = xpcall(function()
	local Bot = require("./evening/Bot")
	local Steps = require("./evening/Steps")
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
	local names = Steps({}, t) -- only to know their order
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
	options.after = if options.first > 1 then names[options.first - 1].id else nil
	local bot = Bot.new(t, options)
	local text
	if options.players > 1 then
		text = Bot.crowd(
			Bot.together(bot, options.players, function(one)
				return { bot = one, rows = Bot.play(one, Steps(one, t), options) }
			end),
			options
		)
	else
		text = Bot.report(bot, Bot.play(bot, Steps(bot, t), options), options)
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
