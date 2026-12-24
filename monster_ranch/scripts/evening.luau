--[[
	The bot that plays the first evening (design/wild/BUILD.md 1) on the real servers of the new game, headless, with the
	actions a player has, and says for each step: reached, or stuck and at whose system.
		lune run scripts/evening                      one player, the whole table
		lune run scripts/evening -- --brief           only the table
		lune run scripts/evening -- --nonsense 60     before each step 60 seconds of a player who taps everything and walks off
		lune run scripts/evening -- --players 3       as many play side by side; the first one is watched
		lune run scripts/evening -- --out previews/reports/evening.md     --seed 1

	What a step needs from an earlier one that is stuck is given to the bot ("helped"), so that one stuck step does not hide
	the next. Every mark is the first thing that went wrong, with the refusal the player would have read.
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
	local bot = Bot.new(t, options)
	local rows = Bot.play(bot, Steps(bot, t), options)
	local text = Bot.report(bot, rows, options)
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
