--[[
	The diary of the bot: for each second of play how large she is and what she does. It answers risk R6 of design/PITCH.md, "wide is not
	samey": no size for more than half of the time, not the same trick three times in a row, always something new soon.

		local diary = Diary.new()
		diary:Does(what)                       what the step is about: ride, task bridge, build, work, walk home ...
		Diary.after(diary) -> diary            the next evening: empty, but it knows what was there before
		diary:Second(at, size, busy)           once a second; busy = fight, hold, film ... : what holds her counts more than the step
		diary:New(at, what, named?)            something she has never had: a step of the story, a friend, a heart, a kind of task. named = one
		                                       of many of a kind she knows, with a face or a picture of its own: a page of her book, a
		                                       sleeper, a champion, a Hill, a wonder. It is counted apart (Numbers().named)
		diary:Quiet(at) -> seconds             since something was new
		diary:Trick(at, verb)                  her hands have done this: fit, steer, look, fight, build .. (systems/story, shared/Pull.verb);
		                                       the same again within ONE seconds is still the same deed
		diary:Star(at, n, why?)                she got so many stars; why = the kind of a task, as Bag says it
		diary:Pay() -> { [activity] = { times, play, way, stars } }      seconds of it, seconds of the way there and of looking round
		                                       after it, and what it paid: NUMBERS.md 21.29, one table of pay (scripts/evening --pay)
		diary:Numbers() -> { seconds, sizes = { [0..3] = share }, tens = { count }, calm, calmAt, quiet = { { at, long } }, same, sameTrick, wide }
		                                       quiet = every stretch of more than QUIET seconds without anything new;
		                                       named = { calm, calmAt, quiet }: the same, when the named ones count as well
		diary:Report() -> { line }

	Pure: no clock and no server of its own (systems/story/tests/diary.spec.luau).
]]

local NAMES = { [0] = "kitten", [1] = "horse", [2] = "house", [3] = "hill" }
local HALF, SAME, ONE = 0.5, 3, 12
local QUIET = 120 -- NUMBERS.md 22.16
-- What lies between two things, and what is one thing under several names.
local WAY = { ride = true, ["looks round"] = true, arrives = true, film = true }
local ONE_NAME = {
	fight = "a wild one",
	hold = "a wild one",
	friend = "a wild one",
	leap = "a leap",
	["wake a hill"] = "a hill that turns over",
	["scratch a hill"] = "a hill that turns over",
	["pull its hearts"] = "a hill that turns over",
	["chase a hill"] = "a hill that turns over",
	["look for a hill"] = "a hill that turns over",
	["a feast"] = "a hill that turns over",
	["the Hollow"] = "a hill that turns over",
	["plays with a cloud"] = "clouds",
	["holds a cloud"] = "clouds",
	["wrings a cloud out"] = "clouds",
}

local Diary = {}
Diary.__index = Diary

function Diary.new(): any
	return setmetatable({ rows = {}, news = {}, had = {}, tricks = {}, stars = {}, doing = "arrives" }, Diary)
end

-- Everything it has written, as plain rows, and a diary that goes on from there.
function Diary:Save(): any
	return {
		rows = self.rows,
		news = self.news,
		tricks = self.tricks,
		stars = self.stars,
		known = self.known,
		had = self.had,
		doing = self.doing,
	}
end

function Diary.from(kept: any): any
	local self = Diary.new()
	self.rows, self.news, self.tricks, self.doing = kept.rows, kept.news, kept.tricks, kept.doing
	self.stars, self.known, self.had = kept.stars or {}, kept.known, kept.had or {}
	for _, new in self.news do
		self.had[new.what] = true
	end
	return self
end

-- The evening after that one: an empty diary that remembers what she knew already.
function Diary.after(old: any): any
	local self = Diary.new()
	self.known = {}
	for _, row in old.rows do
		self.known[row.doing] = true
	end
	self.had = table.clone(old.had)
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

function Diary:New(at: number, what: string, named: boolean?)
	if not self.had[what] then
		self.had[what] = true
		table.insert(self.news, { at = at, what = what, named = named })
	end
end

function Diary:Quiet(at: number): number
	local last = self.news[#self.news]
	return at - (if last then last.at else 0)
end

function Diary:Trick(at: number, verb: string)
	local last = self.tricks[#self.tricks]
	if last and last.how == verb and at - last.at < ONE then
		last.at = at
	else
		table.insert(self.tricks, { at = at, how = verb })
	end
end

function Diary:Star(at: number, n: number, why: string?)
	table.insert(self.stars, { at = at, n = n, why = why })
end

function Diary:Pay(): any
	local out: any = {}
	local now: string?, way, next_ = nil, 0, 1
	local function paid(till: number)
		while self.stars[next_] and self.stars[next_].at < till do
			local star = self.stars[next_]
			local whose = out["task " .. tostring(star.why)] or now and out[now]
			if whose then
				whose.stars += star.n
			end
			next_ += 1
		end
	end
	local between = false
	for _, row in self.rows do
		paid(row.at)
		local what = ONE_NAME[row.doing] or row.doing
		if WAY[row.doing] then
			way += 1
			between = true
			continue
		elseif what ~= now or between then
			if what ~= now or way > 2 then
				out[what] = out[what] or { times = 0, play = 0, way = 0, stars = 0 }
				out[what].times += 1
			end
			now = what
		end
		out[what].play += 1
		out[what].way += way
		way, between = 0, false
	end
	paid(math.huge)
	return out
end

function Diary:Numbers(): any
	local rows = self.rows
	local out: any = {
		seconds = #rows,
		sizes = { [0] = 0, [1] = 0, [2] = 0, [3] = 0 },
		tens = {},
		calm = 0,
		calmAt = 0,
		quiet = {},
	}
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
	out.named = { calm = 0, calmAt = 0, quiet = {} }
	for _, to in { out, out.named } do
		local last = if rows[1] then rows[1].at else 0
		local function stretch(till: number)
			if till - last > to.calm then
				to.calm, to.calmAt = till - last, last
			end
			if till - last > QUIET then
				table.insert(to.quiet, { at = last, long = till - last })
			end
			last = till
		end
		for _, new in self.news do
			if to == out.named or not new.named then
				stretch(new.at)
			end
		end
		stretch(if #rows > 0 then rows[#rows].at else 0)
	end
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

-- What she did from second to second: "a camp 0:41, ride 0:12, ..".
function Diary:Between(from: number, to: number): string
	local list: { any } = {}
	for _, row in self.rows do
		if row.at >= from and row.at < to then
			local last = list[#list]
			if last and last.doing == row.doing then
				last.n += 1
			else
				table.insert(list, { doing = row.doing, n = 1 })
			end
		end
	end
	local out = {}
	for _, one in list do
		table.insert(out, string.format("%s %d:%02d", one.doing, one.n // 60, one.n % 60))
	end
	return table.concat(out, ", ")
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
	if self.known then
		local fresh, seen = {}, {}
		for _, row in self.rows do
			if not self.known[row.doing] and not seen[row.doing] then
				seen[row.doing] = true
				table.insert(fresh, row.doing)
			end
		end
		table.insert(
			lines,
			string.format("- Never on the evening before: %d (%s)", #fresh, table.concat(fresh, ", "))
		)
	end
	table.insert(
		lines,
		string.format(
			"- Longest stretch without anything new: %s, from %s on",
			clock(n.calm),
			clock(n.calmAt)
		)
	)
	local function gaps(list: { any }): string
		local quiet = {}
		for _, one in list do
			table.insert(quiet, clock(one.long) .. " from " .. clock(one.at))
		end
		return table.concat(quiet, ", ")
	end
	table.insert(lines, string.format("- Longer than two minutes: %d times (%s)", #n.quiet, gaps(n.quiet)))
	table.insert(
		lines,
		string.format(
			"- The same, when a new page of her book, a sleeper, a champion or a Hill she has never met counts as well: %s at most, %d times (%s)",
			clock(n.named.calm),
			#n.named.quiet,
			gaps(n.named.quiet)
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
