--[[
	Many evenings of one player (design/wild/SIM.md): the small one with a quarter of an hour a day, the regular one with 52 minutes. She
	does the same as everybody, the steps of the first evening, then those of the second, then whatever pulls; at bedtime she is gone in
	the middle of it, and comes back the next day to a new server. How many days until her first Hill, until the first she calls by
	herself, and does every one of her evenings hold something new? "New" is what she has not had on any evening before.

		lune run scripts/evening -- --minutes 15 --days 10        ten seconds a day and more; --out as always
		lune run scripts/evening -- --minutes 52 --days 7         evening seven (DAY7.md 5), a minute a day
		                                                          each day leaves its end in build/evening/small-*.json
		lune run scripts/evening -- --minutes 52 --days 7 --evening 7      only from this one on, with what the run before has left

		lune run scripts/evening -- --minutes 52 --days 4 --evening 4 --stay plush        this one evening only in one land, which she does
		                                                          not leave: never two minutes without anything new, and three things of
		                                                          different kinds within 480 studs after every end (BUILD.md 6, 9)

	The day that counts is the one on which the hearts of Toon are enough and she calls its Hill: the 15th at the latest.
]]

local TRIES = 3 -- so many days for one step, then she forgets about it

local Small = {}

-- The ends of the two pages, and the mornings, which come every day.
local ENDS = { bed = true, night = true, gate = true, sleepers = true }

local function hours(options: any): any
	local own = table.clone(options)
	own.day, own.first, own.after, own.players = 2, 1, nil, 1
	own.away = 24 - options.minutes / 60
	return own
end

function Small.play(first: any, t: any, options: any): string
	local Bot, Steps, Day2 = require("./Bot"), require("./Steps"), require("./Day2")
	local later = hours(options)
	local tried, done, gave, lines, days = {}, {}, {}, {}, {}
	local out: any = { hill = nil, called = nil }
	local bot = first
	local quietest, seldom = 0, 0
	local start = options.evening or 1
	for day = start, options.days or 10 do
		-- She began on the day of --release, and plays every day: what opens later comes when it comes.
		t.Content("Opening").pretend(options.release + day - 1)
		if day > 1 then
			later.user, later.after = first.player.UserId, "small" .. day - 1
			bot = Bot.new(t, later)
		end
		if day == start and day > 1 then
			tried, done, gave, out = table.unpack(bot.handed)
		end
		local steps = Steps(bot, t)
		local second = {}
		for _, step in Day2(bot, t) do
			second[step.id] = step
			table.insert(steps, step)
		end
		bot.follows = options.follow == true
		local me, did = bot.player, {}
		local Story, Big, Bag = bot:Sys("Story"), bot:Sys("Big"), bot:Sys("Bag")
		local function hearts(): number
			return Story:Hearts(me, "toon")
		end
		local had = Bag:Count(me, "star")
		bot.bedtime = bot:Now() + options.minutes * 60
		bot.looks, bot.eyes = options.looks, options.eyes
		-- -> done, or it was bedtime
		local function try(step: any): boolean
			bot.since, bot.from, bot.step = os.clock(), bot:Now(), step.id
			for _, list in bot.heard do
				table.clear(list)
			end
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
					local site = bot:Site()
					if site and bot:Far(site.x, site.z) < 120 then
						bot:Try("Work.Fetch")
						bot:Try("Work.Woken")
					end
				end,
			})
		end
		if options.follow then -- she knows no page: only what the film and the hand show her, then the light
			bot.steps = {}
			local own = {}
			for _, step in steps do
				if #own > 0 and own[#own].id == "touch" then
					if t.Shared("Story", "Config").ById[step.id] then
						bot.steps[step.id] = step
					end
				else
					table.insert(own, step)
				end
			end
			steps = if day == 1 then own else {}
		end
		if options.stay then
			local land = bot.Lands.ById[options.stay]
			steps, bot.stays = {}, options.stay
			local spot = bot:Sys("Land"):Spots(options.stay, "bath")[1] or land
			bot:Sys("Mount"):Put(me, spot.x, bot:Sys("Land"):Height(spot.x, spot.z), spot.z, "stay")
			pcall(bot.Wait, bot, 2)
		end
		local function calls(): boolean
			return not options.stay
				and hearts() >= Story:Needed(me, "toon")
				and not bot:Sys("Hills"):Friend(me, "toon")
		end
		local function call()
			if try(second.bolster) then
				out.called, done.bolster = day, day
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
		quietest, seldom = math.max(quietest, n.calm), math.max(seldom, n.named.calm)
		local kinds = {}
		for _, row in bot.diary.rows do
			kinds[row.doing] = true
		end
		local count = 0
		for _ in kinds do
			count += 1
		end
		-- Nothing had been new for a minute: what the light showed her then, and what she did instead.
		local light, order = {}, {}
		for _, one in bot.calls or {} do
			local row = light[one.what]
			if not row then
				row = { n = 0, took = {} }
				light[one.what] = row
				table.insert(order, one.what)
			end
			row.n += 1
			if one.took and not table.find(row.took, one.took) then
				table.insert(row.took, one.took)
			end
		end
		table.sort(order, function(a, b)
			return if light[a].n ~= light[b].n then light[a].n > light[b].n else a < b
		end)
		for index, what in order do
			local row = light[what]
			order[index] = string.format(
				"%s %dx (%s)",
				what,
				row.n,
				table.concat(row.took, ", ", 1, math.min(4, #row.took))
			)
		end
		local quiet, fresh, had2, dull = {}, {}, {}, ""
		if bot.vain then
			dull = "\n\nTried in vain: " .. table.concat(bot.vain, "; ", 1, math.min(14, #bot.vain)) .. "."
		end
		dull ..= "\n\n" .. bot.gotUp(bot) .. "\n\n" .. bot.fought(bot)
		-- Which caps flew, which one hangs there still, and whom she has never met: why it is quiet when it is.
		if bot.h:System("Caps") then
			local rose, never, caps = {}, {}, bot.h:Section(me, "Caps")
			for _, one in bot.rose or {} do
				table.insert(
					rose,
					string.format("%d:%02d %s (%s)", one.at // 60, one.at % 60, one.id, one.land)
				)
			end
			for _, row in t.Content("Firsts").List do
				if row.built and not caps.been[row.id] and not caps.woken[row.id] then
					table.insert(never, row.id)
				end
			end
			local up = bot.h:System("Caps"):Up(me)
			dull ..= string.format(
				"\n\nCaps that flew: %s. Hanging at the end: %s. Lasting things used up: %d. Never met: %s.",
				if #rose > 0 then table.concat(rose, ", ") else "none",
				if up then up.id .. " in " .. up.land else "none",
				if type(caps.stood) == "table" then caps.stood.n else 0,
				if #never > 0 then table.concat(never, ", ") else "nobody"
			)
		end
		if bot.led then
			dull ..= require("./Led").report(bot.led)
		end
		if #order > 0 then
			dull ..= "\n\nThe light, when nothing had been new for a minute, and in brackets what she did: " .. table.concat(
				order,
				"; "
			) .. "."
		end
		for _, one in n.quiet do
			if one.long > 240 then
				dull ..= string.format(
					"\n\nFrom %d:%02d on: %s.",
					one.at // 60,
					one.at % 60,
					bot.diary:Between(one.at, one.at + one.long)
				)
			end
			table.insert(
				quiet,
				string.format(
					"%d:%02d from %d:%02d",
					one.long // 60,
					one.long % 60,
					one.at // 60,
					one.at % 60
				)
			)
		end
		for _, new in bot.diary.news do
			if not had2[new.what] then
				had2[new.what] = true
				table.insert(
					fresh,
					string.format(
						if new.named then "%d:%02d _%s_" else "%d:%02d %s",
						new.at // 60,
						new.at % 60,
						new.what
					)
				)
			end
		end
		table.insert(
			days,
			string.format(
				"\n### Evening %d\n\nKinds of play in each ten minutes: %s. Longer than two minutes without anything new: %s. When somebody new of a known kind (in italics) counts as well: %d times, %d:%02d at most.\n\nNew: %s.%s",
				day,
				table.concat(n.tens, ", "),
				if #quiet > 0 then table.concat(quiet, "; ") else "never",
				#n.named.quiet,
				n.named.calm // 60,
				n.named.calm % 60,
				table.concat(fresh, "; "),
				dull
			)
		)
		local lands, pages = {}, 0
		for _, land in bot.Lands.List do
			local all = Story:Hearts(me, land.id)
			if all > 0 then
				table.insert(lands, land.id .. " " .. all)
			end
		end
		for _, page in bot.h:Section(me, "Friends").book or {} do
			pages += if page then 1 else 0
		end
		table.insert(
			lines,
			string.format(
				"| %d | %s (needs %d); %d pages | %d | %d | %d | %d | %d:%02d, from %d:%02d | %d:%02d | %d | %s |",
				day,
				table.concat(lands, ", "),
				Story:Needed(me, "toon"),
				pages,
				friends,
				Big:Pool(me),
				bot:Sys("Home"):Step(me),
				Bag:Count(me, "star") - had,
				n.calm // 60,
				n.calm % 60,
				n.calmAt // 60,
				n.calmAt % 60,
				n.named.calm // 60,
				n.named.calm % 60,
				count,
				table.concat(did, ", ")
			)
		)
		bot:_say(lines[#lines] .. "\n")
		if options.stay then
			local few, least = {}, math.huge
			for _, one in bot.thin or {} do
				least = math.min(least, one.n)
				if one.n < 3 then
					table.insert(few, string.format("%d at %d:%02d", one.n, one.at // 60, one.at % 60))
				end
			end
			table.insert(
				days,
				string.format(
					"\nOnly in %s. Things of different kinds near by after %d ends: never fewer than %d. Fewer than three: %s.",
					options.stay,
					#(bot.thin or {}),
					least,
					if #few > 0 then table.concat(few, "; ") else "never"
				)
			)
			break -- what this evening leaves is nobody's save
		end
		bot:_keep(later, "small" .. day, { tried, done, gave, out })
		if options.minutes < 30 and out.called and day > out.called then
			break
		end
	end
	local text = {
		string.format(
			"# The small player: %d minutes a day\n\nFirst Hill she has helped: day %s. First Hill she has called with the hearts of Toon: day %s (15 at the latest). Longest stretch without a new kind of thing: %d:%02d; without anybody or anything she has never met: %d:%02d.\n",
			options.minutes,
			tostring(out.hill or "-"),
			tostring(out.called or `not in {#lines} days`),
			quietest // 60,
			quietest % 60,
			seldom // 60,
			seldom % 60
		),
		"| Day | Hearts | Friends | Lights | Home step | Stars today | Longest without a new kind of thing | Longest without anybody or anything new | Kinds of play | Steps of the two pages |",
		"|---|---|---|---|---|---|---|---|---|---|",
	}
	table.move(lines, 1, #lines, #text + 1, text)
	table.insert(text, Bot.broke(t))
	table.move(days, 1, #days, #text + 1, text)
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
