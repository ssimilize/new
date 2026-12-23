--!strict
--[[
	Climb: the way of the first flight, made by hand. A show that cannot fail: the first ten rings hang where a body flies
	that nobody steers, so the first Fever comes to everybody, in the sixth second. Then the line swings out and a thumb is
	worth something; every floor still opens in the middle. The last ten rings light a second Fever that carries through
	the peaks to the Moon. Registered in Flight.Scripts as "opening" on both sides (init.luau of client and server).

	Every star counts one, whatever the world: the counter must not promise millions and then pay 240. Caught without a
	miss it shows just that (tests/rules.spec.luau).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Laws = require(ReplicatedStorage.Content.Laws)
local Flight = ReplicatedStorage.Systems.Flight
local Course = require(Flight.Course)
local Phrases = require(Flight.Phrases)

local curves = Phrases.Curves
local STEP = 0.25
local CALM = 6 -- up to here a ring hangs on every beat
local FULL = 24 -- from this eighth on two stars on each
local END = 20.75 -- nothing hangs after it: a breath before the Moon

-- One for each world: how far the line swings out, in studs. In the last one it is a spiral that closes on the Moon.
local VERSES = {
	{ x = 0, y = 0 },
	{ x = 0, y = 0 },
	{ x = 2, y = 0.5 },
	{ x = -2.6, y = 1 },
	{ x = 3.4, y = -1.2 },
	{ x = -8, y = 3 },
	{ x = 10.5, y = -4 },
	{ x = 9.5, y = 2.8 },
}
local HOOP = { { 2.5, 0 }, { 0, 2.5 }, { -2.5, 0 }, { 0, -2.5 } }

local function tenths(value: number): number
	return math.floor(value * 10 + 0.5) / 10
end

return function(plan: any): Course.Course
	local seconds = plan.climb
	local marks = { { t = 0, place = 1 } }
	for _, floor in Laws.crossings(plan.top, seconds) do
		table.insert(marks, { t = floor.t, place = floor.place })
	end

	local function verseAt(t: number): (number, number)
		local index = 1
		while marks[index + 1] and marks[index + 1].t <= t + 1e-6 do
			index += 1
		end
		local from = marks[index].t
		local to = if marks[index + 1] then marks[index + 1].t else END
		return index, math.clamp((t - from) / (to - from), 0, 1)
	end
	local function lineAt(t: number): (number, number)
		local index, u = verseAt(t)
		local verse = VERSES[math.min(index, #VERSES)]
		if index >= #VERSES then
			local wide = math.min(1, u * 5) * (1 - u * u * u)
			return verse.x * wide * curves.sin(2 * u), verse.y * wide * (1 - curves.cos(2 * u))
		end
		return verse.x * curves.hop(u), verse.y * curves.hop(u)
	end

	local items: { Course.Item } = {}
	local function add(kind: string, t: number, x: number, y: number, place: number): any
		local item = {
			t = math.floor(t * 100 + 0.5) / 100,
			kind = kind,
			x = tenths(x),
			y = tenths(y),
			place = place,
			value = if kind == "star" then 1 else 0,
			line = true,
			born = #items + 1,
		}
		table.insert(items, item)
		return item
	end

	local gates: { [number]: number } = {}
	for index = 2, #marks do
		gates[math.floor(marks[index].t / STEP + 0.5)] = marks[index].place
	end
	local lastRing = 0
	for step = 4, math.floor(END / STEP) do
		local t = step * STEP
		local x, y = lineAt(t)
		local index = verseAt(t)
		local gate = gates[step]
		if gate then
			add("ring", t, 0, 0, gate).gate = gate
			for k, offset in HOOP do
				add("star", t + (k - 1) / 32, offset[1], offset[2], 1)
			end
			lastRing = t
			continue
		end
		if t - lastRing >= (if t <= CALM then 0.5 else 1) - 1e-6 and step >= 6 then
			add("ring", t, x, y, marks[math.min(index, #marks)].place)
			lastRing = t
		end
		add("star", t, x, y, 1)
		if step >= FULL then
			x, y = lineAt(t + STEP / 2)
			add("star", t + STEP / 2, x, y, 1)
		end
	end
	table.sort(items, function(a, b)
		if a.t ~= b.t then
			return a.t < b.t
		end
		return a.born < b.born
	end)

	local line = {}
	for j = 0, math.floor(seconds / STEP * 2 + 0.5) - 1 do
		local t = j * STEP / 2
		if t < 1 or t > END then
			line[j + 1] = { 0, 0 }
		else
			line[j + 1] = { lineAt(t) }
		end
	end
	return { seconds = seconds, items = items, line = line }
end
