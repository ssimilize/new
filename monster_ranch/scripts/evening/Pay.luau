--[[
	One table of pay (design/wild/NUMBERS.md 21.29): what a minute of each kind of play pays, measured by the bot, with the way there.

		Pay.keep(bot, seed)      a whole evening of one player is over: its numbers into build/evening/pay/<seed>.json
		Pay.report(path) -> text      all of them together: <path>.md to read, <path>.json for the simulation (design/fathom/economy.json)

	The bot walks straight and never hesitates, so a person takes longer; what counts is one kind against another. Whatever pays less than
	half or more than double the middle is marked.
]]

local fs = require("@lune/fs")
local serde = require("@lune/serde")

local WHERE = "build/evening/pay"
local FEW = 2 -- times a kind must have been played before it is judged

local Pay = {}

function Pay.keep(bot: any, seed: number)
	if not fs.isDir(WHERE) then
		fs.writeDir(WHERE)
	end
	local rows = bot.diary.rows
	fs.writeFile(
		WHERE .. "/" .. seed .. ".json",
		serde.encode("json", { seconds = #rows, kinds = bot.diary:Pay() })
	)
end

function Pay.report(path: string): string
	local all: { [string]: any }, runs, seconds, sum = {}, 0, 0, 0
	for _, name in if fs.isDir(WHERE) then fs.readDir(WHERE) else {} do
		local run = serde.decode("json", fs.readFile(WHERE .. "/" .. name))
		runs += 1
		seconds += run.seconds
		for kind, row in run.kinds do
			local one = all[kind] or { kind = kind, times = 0, play = 0, way = 0, stars = 0 }
			all[kind] = one
			for _, key in { "times", "play", "way", "stars" } do
				one[key] += row[key]
			end
			sum += row.stars
		end
	end
	local list, paid = {}, {}
	for _, one in all do
		one.minute = one.stars / math.max(1, one.play + one.way) * 60
		table.insert(list, one)
		if one.stars > 0 and one.times >= FEW then
			table.insert(paid, one.minute)
		end
	end
	table.sort(list, function(a, b)
		return a.minute > b.minute
	end)
	table.sort(paid)
	local middle = paid[(#paid + 1) // 2] or 0
	local lines = {
		"# What a minute of each kind of play pays\n",
		string.format(
			"`lune run scripts/evening -- --pay`: %d evenings of the bot, %.0f minutes, %.0f stars a minute over all, the middle kind %.0f. "
				.. "With the way there and the look round before it. A person takes longer than the bot; one kind against another is what counts.\n",
			runs,
			seconds / 60,
			sum / math.max(1, seconds) * 60,
			middle
		),
		"| Kind of play | Times | Seconds each | Way | Stars each | Stars a minute | |\n|---|---|---|---|---|---|---|",
	}
	for _, one in list do
		local mark = if one.stars == 0
			then "pays no stars"
			elseif one.times < FEW then "seen once"
			elseif one.minute > middle * 2 then "**over double**"
			elseif one.minute < middle / 2 then "**under half**"
			else ""
		table.insert(
			lines,
			string.format(
				"| %s | %d | %.0f | %.0f | %.0f | %.0f | %s |",
				one.kind,
				one.times,
				one.play / one.times,
				one.way / one.times,
				one.stars / one.times,
				one.minute,
				mark
			)
		)
	end
	local text = table.concat(lines, "\n") .. "\n"
	fs.writeFile(path .. ".md", text)
	fs.writeFile(
		path .. ".json",
		serde.encode("json", { runs = runs, seconds = seconds, middle = middle, kinds = list }, true)
	)
	return text
end

return Pay
