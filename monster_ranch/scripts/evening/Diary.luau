--[[
	The diary of the bot: for each second of play how large she is and what she does. It answers risk R6 of design/PITCH.md, "wide is not
	samey": no size for more than half of the time, not the same trick three times in a row, always something new soon.

		local diary = Diary.new()
		diary:Does(what)                       what the step is about: ride, task bridge, build, work, walk home ...
		diary:Second(at, size, busy)           once a second; busy = fight, hold, film ... : what holds her counts more than the step
		diary:New(at, what)                    something she has never had: a step of the story, a friend, a heart, a kind of task
		diary:Trick(at, verb)                  her hands have done this: fit, steer, look, fight, build .. (systems/story, shared/Pull.verb);
		                                       the same again within ONE seconds is still the same deed
		diary:Numbers() -> { seconds, sizes = { [0..3] = share }, tens = { count }, calm, calmAt, same, sameTrick, wide }
		diary:Report() -> { line }

	Pure: no clock and no server of its own (systems/story/tests/diary.spec.luau).
]]

local NAMES = { [0] = "kitten", [1] = "horse", [2] = "house", [3] = "hill" }
local HALF, SAME, ONE = 0.5, 3, 12

local Diary = {}
Diary.__index = Diary

function Diary.new(): any
	return setmetatable({ rows = {}, news = {}, had = {}, tricks = {}, doing = "arrives" }, Diary)
end

-- Everything it has written, as plain rows, and a diary that goes on from there.
function Diary:Save(): any
	return { rows = self.rows, news = self.news, tricks = self.tricks, doing = self.doing }
end

function Diary.from(kept: any): any
	local self = Diary.new()
	self.rows, self.news, self.tricks, self.doing = kept.rows, kept.news, kept.tricks, kept.doing
	for _, new in self.news do
		self.had[new.what] = true
	end
	return self
end

function Diary:Does(what: string)
	self.doing = what
end

function Diary:Second(at: number, size: number, busy: string?)
	local doing = busy or self.doing
	table.insert(self.rows, { at = at, size = size, doing = doing })
	self:New(at, doing)
end

function Diary:New(at: number, what: string)
	if not self.had[what] then
		self.had[what] = true
		table.insert(self.news, { at = at, what = what })
	end
end

function Diary:Trick(at: number, verb: string)
	local last = self.tricks[#self.tricks]
	if last and last.how == verb and at - last.at < ONE then
		last.at = at
	else
		table.insert(self.tricks, { at = at, how = verb })
	end
end

function Diary:Numbers(): any
	local rows = self.rows
	local out: any =
		{ seconds = #rows, sizes = { [0] = 0, [1] = 0, [2] = 0, [3] = 0 }, tens = {}, calm = 0, calmAt = 0 }
	local seen = {}
	for _, row in rows do
		out.sizes[row.size] += 1 / #rows
		local ten = row.at // 600 + 1
		seen[ten] = seen[ten] or {}
		seen[ten][row.doing] = true
	end
	for ten = 1, if #rows > 0 then rows[#rows].at // 600 + 1 else 0 do
		local count = 0
		for _ in seen[ten] or {} do
			count += 1
		end
		out.tens[ten] = count
	end
	-- The longest stretch from one new thing to the next, or to the end.
	local last = if rows[1] then rows[1].at else 0
	local function stretch(till: number)
		if till - last > out.calm then
			out.calm, out.calmAt = till - last, last
		end
		last = till
	end
	for _, new in self.news do
		stretch(new.at)
	end
	stretch(if #rows > 0 then rows[#rows].at else 0)
	out.same, out.sameTrick = 0, "-"
	local run, before = 0, nil
	for _, trick in self.tricks do
		run = if trick.how == before then run + 1 else 1
		before = trick.how
		if run > out.same then
			out.same, out.sameTrick = run, trick.how
		end
	end
	out.wide = #rows > 0 and out.same < SAME
	for _, share in out.sizes do
		out.wide = out.wide and share <= HALF
	end
	return out
end

local function clock(seconds: number): string
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

function Diary:Report(): { string }
	local n = self:Numbers()
	local lines = {
		string.format(
			"## The diary: %s of play, %s\n",
			clock(n.seconds),
			if n.wide then "wide" else "NOT WIDE YET"
		),
	}
	local sizes = {}
	for size = 0, 3 do
		local share = n.sizes[size]
		table.insert(
			sizes,
			string.format(
				"%s %d %%%s",
				NAMES[size],
				math.floor(share * 100 + 0.5),
				if share > HALF then " (over half)" else ""
			)
		)
	end
	table.insert(lines, "- Time in each size: " .. table.concat(sizes, ", "))
	table.insert(lines, "- Different activities in each ten minutes: " .. table.concat(n.tens, ", "))
	table.insert(
		lines,
		string.format(
			"- Longest stretch without anything new: %s, from %s on",
			clock(n.calm),
			clock(n.calmAt)
		)
	)
	table.insert(
		lines,
		string.format(
			"- The same trick in a row: %d times (%s)%s",
			n.same,
			n.sameTrick,
			if n.same >= SAME then " (too often)" else ""
		)
	)
	table.insert(lines, "\n| Minute | Sizes | What she does (seconds) | New |\n|---|---|---|---|")
	local minutes, most = {}, 0
	local function minute(at: number): any
		local m = at // 60
		most = math.max(most, m)
		minutes[m] = minutes[m] or { sizes = {}, does = {}, order = {}, news = {} }
		return minutes[m]
	end
	for _, row in self.rows do
		local m = minute(row.at)
		m.sizes[row.size] = true
		if not m.does[row.doing] then
			m.does[row.doing] = 0
			table.insert(m.order, row.doing)
		end
		m.does[row.doing] += 1
	end
	for _, new in self.news do
		table.insert(minute(new.at).news, new.what)
	end
	for m = 0, most do
		local one = minutes[m]
		if one then
			local size, does = {}, {}
			for s = 0, 3 do
				if one.sizes[s] then
					table.insert(size, NAMES[s])
				end
			end
			for _, what in one.order do
				table.insert(does, what .. " " .. one.does[what])
			end
			table.insert(
				lines,
				string.format(
					"| %d | %s | %s | %s |",
					m,
					table.concat(size, ", "),
					table.concat(does, ", "),
					table.concat(one.news, ", ")
				)
			)
		end
	end
	return lines
end

return Diary
