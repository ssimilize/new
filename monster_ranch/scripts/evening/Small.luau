--[[
	The small player: a quarter of an hour a day (design/wild/SIM.md). She does the same as everybody, step by step, but at bedtime she is
	gone in the middle of whatever it is, and comes back the next day to a new server. How many days until her first Hill, until the
	first she calls by herself, and does every one of her evenings hold something new?

		lune run scripts/evening -- --minutes 15 --days 10        two seconds a day and more; --out as always

	The day that counts is the one on which the hearts of Toon are enough and she calls its Hill: the 15th at the latest.
]]

local TRIES = 3 -- so many days for one step, then she forgets about it

local Small = {}

-- What she would do again and again and what somebody else has to be awake for: only as often as it comes.
local ENDS = { bed = true }

local function hours(options: any): any
	local own = table.clone(options)
	own.day, own.first, own.after, own.players = 2, 1, "small", 1
	own.away = 24 - options.minutes / 60
	return own
end

function Small.play(first: any, t: any, options: any): string
	local Bot, Steps, Day2 = require("./Bot"), require("./Steps"), require("./Day2")
	local later = hours(options)
	local Hills = t.Shared("Hills", "Config")
	local tried, done, gave, lines = {}, {}, {}, {}
	local out: any = { hill = nil, called = nil }
	local bot = first
	local quietest = 0
	for day = 1, options.days or 10 do
		if day > 1 then
			later.user = first.player.UserId
			bot = Bot.new(t, later)
		end
		local steps = Steps(bot, t)
		local second = {}
		for _, step in Day2(bot, t) do
			second[step.id] = step
		end
		local me, did = bot.player, {}
		local Story, Big, Bag = bot:Sys("Story"), bot:Sys("Big"), bot:Sys("Bag")
		local function hearts(): number
			return Story:Hearts(me, "toon")
		end
		local had = Bag:Count(me, "star")
		bot.bedtime = bot:Now() + options.minutes * 60
		-- -> done, or it was bedtime
		local function try(step: any): boolean
			bot.since, bot.from, bot.step = os.clock(), bot:Now(), step.id
			bot:Doing(step.does or step.id)
			local fine, problem = pcall(function()
				if step.before then
					step.before()
				end
				step.run()
			end)
			bot.since = nil
			local whole = bot:Now() >= bot.bedtime and bot:Now() - bot.from < options.minutes * 30
			if not fine and not whole then -- cut off by the night it goes on tomorrow, unless it was half the evening
				tried[step.id] = (tried[step.id] or 0) + 1
				gave[step.id] = string.format(
					"%s (%d s)",
					if type(problem) == "table"
						then `{problem.system}: {problem.why}`
						else string.sub(tostring(problem), 1, 160),
					bot:Now() - bot.from
				)
			end
			return fine
		end
		local function awake(): boolean
			return bot:Now() < bot.bedtime
		end
		if day > 1 and done.place then
			try({
				id = "morning",
				does = "a morning",
				run = function()
					bot:Wait(4)
					local site = bot:Sys("Home"):Site(me)
					if site and bot:Far(site.x, site.z) < 120 then
						bot:Try("Work.Fetch")
						bot:Try("Work.Woken")
					end
				end,
			})
		end
		local function calls(): boolean
			return hearts() >= Story:Needed(me, "toon") and not bot:Sys("Hills"):Friend(me, "toon")
		end
		local function call()
			if try(second.bolster) then
				out.called = day
				table.insert(did, "calls the Hill")
			elseif awake() then
				pcall(bot.hands.play, 60)
			end
		end
		for _, step in steps do
			while awake() and done.hill and calls() do
				call()
			end
			if awake() and not done[step.id] and not ENDS[step.id] and (tried[step.id] or 0) < TRIES then
				if try(step) then
					done[step.id] = day
					table.insert(did, step.id)
				elseif step.id == "hill" then
					done.free = nil -- nobody was up any more: she waits for the next one
				end
			end
		end
		while awake() do
			if calls() then
				call()
			else
				pcall(bot.hands.play, bot.bedtime - bot:Now(), calls)
			end
			pcall(bot.Wait, bot, 0.5)
		end
		bot.bedtime = nil
		local helped = 0
		for _ in bot.h:Section(me, "Hills").helped or {} do
			helped += 1
		end
		if helped > 0 and not out.hill then
			out.hill = day
		end
		local friends = 0
		for _ in bot.h:Section(me, "Friends").monsters do
			friends += 1
		end
		local n = bot.diary:Numbers()
		quietest = math.max(quietest, n.calm)
		local kinds = {}
		for _, row in bot.diary.rows do
			kinds[row.doing] = true
		end
		local count = 0
		for _ in kinds do
			count += 1
		end
		table.insert(
			lines,
			string.format(
				"| %d | %d of %d | %d | %d | %d | %d | %d:%02d, from %d:%02d | %d | %s |",
				day,
				hearts(),
				Story:Needed(me, "toon"),
				friends,
				Big:Pool(me),
				bot:Sys("Home"):Step(me),
				Bag:Count(me, "star") - had,
				n.calm // 60,
				n.calm % 60,
				n.calmAt // 60,
				n.calmAt % 60,
				count,
				table.concat(did, ", ")
			)
		)
		bot:_say(lines[#lines] .. "\n")
		bot:_keep(later, "small", {})
		if out.called and day > out.called then
			break
		end
	end
	local text = {
		string.format(
			"# The small player: %d minutes a day\n\nFirst Hill she has helped: day %s. First Hill she has called with the hearts of Toon: day %s (15 at the latest). Longest stretch without anything new: %d:%02d.\n",
			options.minutes,
			tostring(out.hill or "-"),
			tostring(out.called or `not in {#lines} days`),
			quietest // 60,
			quietest % 60
		),
		"| Day | Hearts of Toon | Friends | Lights | Home step | Stars today | Longest without anything new | Kinds of play | What of the first evening |",
		"|---|---|---|---|---|---|---|---|---|",
	}
	table.move(lines, 1, #lines, #text + 1, text)
	table.insert(text, "\nWhat did not go, and the last reason:\n")
	for id, why in gave do
		if not done[id] then
			table.insert(text, `- {id}: {why}`)
		end
	end
	for _, one in bot.shrugs or {} do
		table.insert(text, "- last day, in free play: " .. one)
	end
	return table.concat(text, "\n") .. "\n"
end

return Small
