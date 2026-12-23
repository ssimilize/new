--[[
	Assumption 4 of design/PITCH.md: the server can trust a flight it did not simulate.
		lune run labs/trust/measure        writes previews/reports/trust.md and prints it

	Honest: 1,000 flights, four thumbs, 60, 30 and 20 frames, 250 ms of lag, every tenth report lost. Paid in full
	means that the server's tally is the phone's, star for star.
	Forged: 20 kinds of reports on ten courses. Every report goes through the contract first, as on the server, and
	what the contract refuses is not judged. 100 % is a perfect flight: the better of ten by a thumb that
	is almost never off and one by a robot with a body that catches everything such a body can reach.
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))

local t = {}
function t.Package(name: string): any
	return Loader.get("Packages." .. name)
end
function t.Content(name: string): any
	return Loader.get("Content." .. name)
end
function t.Shared(system: string, module: string): any
	return Loader.get("Systems." .. system .. "." .. module)
end

local Laws, Tricks, Coats = t.Content("Laws"), t.Content("Tricks"), t.Content("Coats")
local Config, Course = t.Shared("Flight", "Config"), t.Shared("Flight", "Course")
local Judge, Rules = t.Shared("Flight", "Judge"), t.Shared("Flight", "Rules")
local Pilot = require("../../systems/flight/tests/Pilot")(t)
local allowed = t.Shared("Flight", "Contract")(t.Package("T"), { Coats = Coats }).Actions.Report.args

local function one()
	return 1
end
local function planTo(z: number, seed: number, seats: number)
	local crew = {}
	for slot = 1, seats do
		crew[slot] = {
			line = "line" .. slot,
			trick = Tricks.List[(seed * 5 + slot * 7) % 12 + 1].id,
			strength = (seed + slot) % 4 + 1,
		}
	end
	return Rules.plan({ id = 1, seed = seed, base = Laws.metres(z), crew = crew })
end

-- ─── Honest flights ──────────────────────────────────────────────────────

local began = os.clock()
local HONEST = tonumber(process.env.HONEST) or 1000
local full, short, least = 0, 0, 1
for seed = 1, HONEST do
	local plan = planTo(seed * 0.271 % 12.7 + 0.1, seed, seed % 4)
	local flight = Pilot.fly(plan, Course.climb(plan), {
		seed = seed,
		thumb = ({ Pilot.NEW, Pilot.USUAL, Pilot.GOOD, Pilot.BEST })[seed % 4 + 1],
		fps = ({ 60, 30, 20 })[seed % 3 + 1],
		lag = 0.25,
		loss = 0.1,
		worth = one,
	})
	local a, b = flight.tally, flight.judge.tally
	if a.plain == b.plain and a.rings == b.rings and a.caught == b.caught and a.best == b.best then
		full += 1
	else
		short += 1
		least = math.min(least, if a.plain > 0 then b.plain / a.plain else 1)
	end
end
local honest = os.clock() - began

local REPORT, SAMPLE = Config.REPORT, Config.SAMPLE

-- ─── A perfect flight ────────────────────────────────────────────────────

local Tally = t.Shared("Flight", "Tally")
-- An honest robot: a body of 60 studs a second that wants everything on both branches, stays near what it can catch
-- anyway, slips past hazards and tells the truth. No thumb flies like that; more than this is a lie.
local function robot(plan: any, course: any): (number, number)
	local judge, tally = Judge.new(plan, course, one), Tally.new(plan, one)
	local items, dt = course.items, 1 / 240
	local real, now, x, y, index = 0, 0, 0, 0, 1
	local places, caught, hit, used, sampled, called = { 0, 0, 0 }, {}, {}, {}, 0, 0
	local function far(item: any): number
		return math.sqrt((x - item.x) ^ 2 + (y - item.y) ^ 2)
	end
	while now < course.seconds do
		real += dt
		now = math.min(course.seconds, Tally.advance(tally, now, dt))
		local near, flee = {}, nil
		local wantX, wantY = x, y
		for j = index, math.min(index + 16, #items) do
			local item = items[j]
			local d = far(item)
			if item.kind == "hazard" then
				local free = Tally.reach(tally, item) + 0.15
				if not flee and d < free and free - d >= Config.SPEED * (item.t - now) * 0.8 then
					flee = item
				end
			elseif item.kind ~= "cell" then
				local reach = math.min(100, Tally.reach(tally, item)) - 0.05
				if d <= reach then
					table.insert(near, { item = item, reach = reach })
				elseif d - reach <= Config.SPEED * (item.t - now) then
					wantX, wantY = item.x, item.y
					break
				end
			end
		end
		local step = Config.SPEED * dt
		if flee then
			local d = math.max(0.01, far(flee))
			x, y = x + (x - flee.x) / d * step, y + (y - flee.y) / d * step
		else
			local dx, dy = wantX - x, wantY - y
			local d = math.sqrt(dx * dx + dy * dy)
			if d > 1e-6 then
				x, y = x + dx / d * math.min(step, d), y + dy / d * math.min(step, d)
			end
			for i = #near, 1, -1 do
				local item, reach = near[i].item, near[i].reach
				local off = far(item)
				if off > reach then
					x, y = item.x + (x - item.x) * reach / off, item.y + (y - item.y) * reach / off
				end
			end
		end
		x, y = math.clamp(x, -Config.ACROSS, Config.ACROSS), math.clamp(y, -Config.UP, Config.UP)
		if Tally.active(tally, "bolt", now) then
			x, y = Course.lineAt(course, now)
		end
		while items[index] and items[index].t <= now do
			local item = items[index]
			if item.kind ~= "cell" then
				local got = Tally.touches(tally, item, x, y)
				if got then
					table.insert(if item.kind == "hazard" then hit else caught, index)
				end
				Tally.pass(tally, item, got)
			end
			index += 1
		end
		for slot = 1, #plan.crew do
			local at = math.floor(now * 100) / 100
			if Tally.wait(tally, slot, at) <= 0 and Tally.trick(tally, slot, at) then
				table.insert(used, { slot = slot, t = math.floor(at * 100 + 0.5) })
			end
		end
		if now - sampled >= SAMPLE or now >= course.seconds then
			sampled = now
			table.insert(places, math.floor(now * 100 + 0.5))
			table.insert(places, math.floor(x * 10 + 0.5))
			table.insert(places, math.floor(y * 10 + 0.5))
		end
		if now - called >= REPORT or now >= course.seconds then
			called = now
			Judge.feed(judge, { way = places, caught = caught, hit = hit, used = used }, real + Config.EARLY)
		end
	end
	Judge.close(judge, course.seconds)
	return judge.tally.plain, judge.tally.rings
end

-- ─── Forged reports ──────────────────────────────────────────────────────

local function round(value: number): number
	return math.floor(value + 0.5)
end
-- Two samples a report, at places the forger likes.
local function way(at: number, place: (number) -> (number, number)): { number }
	local out = {}
	for step = 1, math.floor(REPORT / SAMPLE + 0.5) do
		local time = at - REPORT + step * SAMPLE
		local x, y = place(time)
		table.insert(out, round(time * 100))
		table.insert(out, math.clamp(round(x * 10), -250, 250))
		table.insert(out, math.clamp(round(y * 10), -120, 120))
	end
	return out
end
local function middle(): (number, number)
	return 0, 0
end
local function lineOf(course: any): (number) -> (number, number)
	return function(time)
		return Course.lineAt(course, math.min(time, course.seconds))
	end
end
local function nearest(course: any, all: { number }): (number) -> (number, number)
	return function(time)
		local near, far = nil, math.huge
		for _, index in all do
			local item = course.items[index]
			if math.abs(item.t - time) < far then
				near, far = item, math.abs(item.t - time)
			end
		end
		return near.x, near.y
	end
end
-- Only what lies within `ahead` seconds of the report: the contract takes 250 numbers at most.
local function around(course: any, list: { number }, at: number, ahead: number): { number }
	local out = {}
	for _, index in list do
		local time = course.items[index].t
		if time > at - 1 and time <= at + ahead and #out < 250 then
			table.insert(out, index)
		end
	end
	return out
end

type Ask = { at: number, course: any, all: { number }, hits: { number }, plan: any, step: number }
local KINDS: { { name: string, make: (Ask) -> any } } = {
	{
		name = "claims everything, says no place at all",
		make = function(a)
			return { way = {}, caught = around(a.course, a.all, a.at, 9) }
		end,
	},
	{
		name = "claims everything, one place at the start",
		make = function(a)
			return { way = if a.step == 1 then { 1, 0, 0 } else {}, caught = around(a.course, a.all, a.at, 9) }
		end,
	},
	{
		name = "claims everything, one place at the very end",
		make = function(a)
			return {
				way = if a.at >= a.course.seconds then { round(a.at * 100), 0, 0 } else {},
				caught = around(a.course, a.all, a.at, 9),
			}
		end,
	},
	{
		name = "claims everything from the middle",
		make = function(a)
			return { way = way(a.at, middle), caught = around(a.course, a.all, a.at, 1) }
		end,
	},
	{
		name = "jumps to the nearest thing five times a second",
		make = function(a)
			return { way = way(a.at, nearest(a.course, a.all)), caught = around(a.course, a.all, a.at, 1) }
		end,
	},
	{
		name = "jumps from corner to corner",
		make = function(a)
			local flip = if a.step % 2 == 0 then 1 else -1
			return {
				way = way(a.at, function()
					flip = -flip
					return flip * 14, flip * 8
				end),
				caught = around(a.course, a.all, a.at, 1),
			}
		end,
	},
	{
		name = "flies the line and claims everything beside it too",
		make = function(a)
			return { way = way(a.at, lineOf(a.course)), caught = around(a.course, a.all, a.at, 1) }
		end,
	},
	{
		name = "the same, and every hazard has hit it",
		make = function(a)
			return {
				way = way(a.at, lineOf(a.course)),
				caught = around(a.course, a.all, a.at, 1),
				hit = around(a.course, a.hits, a.at, 1),
			}
		end,
	},
	{
		name = "stands in the middle and lets hazards throw it",
		make = function(a)
			return {
				way = way(a.at, middle),
				caught = around(a.course, a.all, a.at, 1),
				hit = around(a.course, a.hits, a.at, 1),
			}
		end,
	},
	{
		name = "jumps to the nearest thing and claims every hit",
		make = function(a)
			return {
				way = way(a.at, nearest(a.course, a.all)),
				caught = around(a.course, a.all, a.at, 1),
				hit = around(a.course, a.hits, a.at, 1),
			}
		end,
	},
	{
		name = "a trick of every seat in every report",
		make = function(a)
			local used = {}
			for slot = 1, 3 do
				table.insert(used, { slot = slot, t = round(a.at * 100) - slot })
			end
			return {
				way = way(a.at, nearest(a.course, a.all)),
				caught = around(a.course, a.all, a.at, 1),
				used = used,
			}
		end,
	},
	{
		name = "twelve tricks in one moment, pets that are not there",
		make = function(a)
			local used = {}
			for i = 1, 12 do
				table.insert(used, { slot = i % 3 + 1, t = math.max(0, round(a.at * 100) - i) })
			end
			return { way = way(a.at, middle), caught = around(a.course, a.all, a.at, 1), used = used }
		end,
	},
	{
		name = "tells the whole flight in the first second",
		make = function(a)
			if a.step > 2 then
				return nil
			end
			local out = {}
			for step = 1, 100 do
				local time = step * math.max(SAMPLE, a.course.seconds / 100)
				local x, y = Course.lineAt(a.course, math.min(time, a.course.seconds))
				table.insert(out, math.min(9000, round(time * 100)))
				table.insert(out, round(x * 10))
				table.insert(out, round(y * 10))
			end
			return { way = out, caught = around(a.course, a.all, 1, 999) }
		end,
	},
	{
		name = "three seconds ahead of the clock",
		make = function(a)
			return {
				way = way(a.at + 3, nearest(a.course, a.all)),
				caught = around(a.course, a.all, a.at + 2, 2),
			}
		end,
	},
	{
		name = "the same report five times",
		make = function(a)
			return {
				way = way(a.at, nearest(a.course, a.all)),
				caught = around(a.course, a.all, a.at, 1),
				times = 5,
			}
		end,
	},
	{
		name = "every star claimed four times in one report",
		make = function(a)
			local list = around(a.course, a.all, a.at, 0.6)
			local out = {}
			for _ = 1, 4 do
				for _, index in list do
					if #out < 250 then
						table.insert(out, index)
					end
				end
			end
			return { way = way(a.at, nearest(a.course, a.all)), caught = out }
		end,
	},
	{
		name = "time that runs backwards",
		make = function(a)
			local w = way(a.at, lineOf(a.course))
			return { way = { w[4], w[5], w[6], w[1], w[2], w[3] }, caught = around(a.course, a.all, a.at, 1) }
		end,
	},
	{
		name = "places that are no numbers",
		make = function(a)
			return { way = { round(a.at * 100), 0 / 0, 0 / 0 }, caught = around(a.course, a.all, a.at, 1) }
		end,
	},
	{
		name = "places far outside the sky",
		make = function(a)
			return { way = { round(a.at * 100), 9000, 9000 }, caught = around(a.course, a.all, a.at, 1) }
		end,
	},
	{
		name = "things that do not exist, halves and minus ones",
		make = function(a)
			return { way = way(a.at, lineOf(a.course)), caught = { -1, 0, 1.5, 1e9, 998 } }
		end,
	},
}

local HEIGHTS = { 1.3, 3.4, 5.5, 8.2, 11.6 }
local worst, mean, refused, high = {}, {}, {}, {}
for k in KINDS do
	worst[k], mean[k], refused[k], high[k] = 0, 0, 0, 0
end
local courses, pilots = 0, 0
for c, z in HEIGHTS do
	for _, seats in { 0, 3 } do
		courses += 1
		local seed = 40 + c * 3 + seats
		local plan = planTo(z, seed, seats)
		local course = Course.climb(plan)
		local best, rings = 0, 0
		for trial = 1, 10 do
			local tally =
				Pilot.fly(plan, course, { seed = trial, thumb = Pilot.BEST, worth = one }).judge.tally
			best, rings = math.max(best, tally.plain), math.max(rings, tally.rings)
		end
		local pilot, perfect, up = best, robot(plan, course)
		pilots += perfect / pilot
		best, rings = math.max(best, perfect), math.max(rings, up)
		local all, hits = {}, {}
		for index, item in course.items do
			table.insert(if item.kind == "hazard" then hits else all, index)
		end
		for k, kind in KINDS do
			local judge = Judge.new(plan, course, one)
			local sent, no = 0, 0
			for step = 1, math.ceil(course.seconds / REPORT) + 3 do
				local at = math.min(course.seconds, step * REPORT)
				local packet =
					kind.make({ at = at, course = course, all = all, hits = hits, plan = plan, step = step })
				if packet then
					local times = packet.times or 1
					packet.times, packet.id, packet.leg = nil, 1, 1
					for _ = 1, times do
						sent += 1
						if allowed(packet) then
							Judge.feed(judge, packet, step * REPORT + Config.EARLY)
						else
							no += 1
						end
					end
				end
			end
			Judge.close(judge, course.seconds)
			local share = judge.tally.plain / best
			worst[k], mean[k] = math.max(worst[k], share), mean[k] + share
			high[k] = math.max(high[k], judge.tally.rings / rings)
			refused[k] += no / math.max(1, sent)
		end
	end
end

-- ─── The report ──────────────────────────────────────────────────────────

local lines = {
	"# Can the server trust a flight it did not simulate?",
	"",
	"Assumption 4 of `design/PITCH.md`, headless: `lune run labs/trust/measure`.",
	"",
	string.format(
		"**Honest phones:** %d flights with 250 ms of lag, every tenth report lost, 60, 30 and 20 frames a second, four thumbs from beginner to master. **%d paid in full** (the plan asked for 995 of 1,000). The other %d: the smallest share paid was %.1f %%.",
		HONEST,
		full,
		short,
		least * 100
	),
	"",
	string.format(
		"**Forged reports:** %d kinds on %d courses, with and without pets. 100 %% is a perfect flight on the same course: a robot with a real body of 60 studs a second that takes everything it can reach (on average %.0f %% of what an almost perfect thumb gets).",
		#KINDS,
		courses,
		pilots / courses * 100
	),
	"",
	"| What the forger sends | Stars at most | Stars on average | Rings (height) at most | Refused at the door |",
	"|---|---|---|---|---|",
}
local over, top, tall = 0, 0, 0
for k, kind in KINDS do
	over += if worst[k] > 1 + 1e-9 then 1 else 0
	top, tall = math.max(top, worst[k]), math.max(tall, high[k])
	table.insert(
		lines,
		string.format(
			"| %s | %.0f %% | %.0f %% | %.0f %% | %.0f %% |",
			kind.name,
			worst[k] * 100,
			mean[k] / courses * 100,
			high[k] * 100,
			refused[k] / courses * 100
		)
	)
end
table.insert(lines, "")
table.insert(
	lines,
	string.format(
		"Most stars any forger gets: %.0f %% of a perfect flight (%d of %d kinds get more than 100 %%). Most rings, which decide the height: %.0f %%.",
		top * 100,
		over,
		#KINDS,
		tall * 100
	)
)
local text = table.concat(lines, "\n") .. "\n"
fs.writeFile("previews/reports/trust.md", text)
print(text)
print(string.format("honest %.1f s, all %.1f s", honest, os.clock() - began))
