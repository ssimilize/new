--!strict
--[[
	Walk: where the one underneath is, from his row and the time alone. The server never sends a position; every phone and the server ask here.

	A row (global.Walk.walks.u<user>):  { path = "s20>b_foil_1", at = unix, set = { { t, pace } } }
		set   from t seconds after he set off on he goes at this pace, in studs a second; 0 = he stands. The first is { RISE, PACE }.
		      (CONTRACTS.md had { s, pace }; from s alone nobody knows how long he stood.)

		Walk.row(path, at) -> row
		Walk.pace(row, now, pace)                 from now on this fast; the server alone calls it
		Walk.when(row, now) -> { act = "rise" | "walk" | "lie" | "done", share = 0..1 of rising or lying, s, pace }
		Walk.till(row) -> unix | nil              when he lies in his new bed, if nothing changes; nil = he stands
		Walk.pose(row, now, ground) -> CFrame     the deck, 64 studs above the ground when he is up; ground(x, z) -> studs
		Walk.feet(row, now, ground) -> { { x, y, z, up } }      four; up = 0 on the ground to 1
]]

local Line = require(script.Parent.Line)

export type Row = { path: string, at: number, set: { { number } } }
export type When = { act: string, share: number, s: number, pace: number }
type Ground = (number, number) -> number

local Walk = {
	RISE = 8, -- getting up
	LIE = 10, -- once round like a dog, and down
	PACE = 12,
	HUM = 18, -- when half of those on board hum
	DECK = 64,
	STRIDE = 30,
	SWING = 0.25, -- the share of a stride a foot is in the air
	WIDE = 34, -- from the middle to a foot
	LONG = 44,
}

function Walk.row(path: string, at: number): Row
	return { path = path, at = at, set = { { Walk.RISE, Walk.PACE } } }
end

function Walk.pace(row: Row, now: number, pace: number)
	local t = math.max(now - row.at, Walk.RISE)
	local last = row.set[#row.set]
	if last[2] == pace then
		return
	elseif t - last[1] < 1e-3 then
		last[2] = pace
	else
		table.insert(row.set, { t, pace })
	end
end

-- How far he is after t seconds, his pace then, and when he arrived if he has.
local function walked(row: Row, t: number, length: number): (number, number, number?)
	local s, pace = 0, 0
	for i, one in row.set do
		if t <= one[1] then
			break
		end
		local next = row.set[i + 1]
		local till = if next then math.min(next[1], t) else t
		pace = one[2]
		local more = pace * (till - one[1])
		if s + more >= length then
			return length, pace, one[1] + (length - s) / pace
		end
		s += more
	end
	return s, pace, nil
end

function Walk.when(row: Row, now: number): When
	local way = Line.of(row.path)
	assert(way, "Walk: there is no way " .. row.path)
	local t = now - row.at
	if t < Walk.RISE then
		return { act = "rise", share = math.clamp(t / Walk.RISE, 0, 1), s = 0, pace = 0 }
	end
	local s, pace, there = walked(row, t, way.length)
	if there then
		local share = (t - there) / Walk.LIE
		return { act = if share < 1 then "lie" else "done", share = math.clamp(share, 0, 1), s = s, pace = 0 }
	end
	return { act = "walk", share = 1, s = s, pace = pace }
end

function Walk.till(row: Row): number?
	local way = Line.of(row.path)
	assert(way, "Walk: there is no way " .. row.path)
	local last = row.set[#row.set]
	local s, _, there = walked(row, last[1], way.length)
	if there then
		return row.at + there + Walk.LIE
	elseif last[2] <= 0 then
		return nil
	end
	return row.at + last[1] + (way.length - s) / last[2] + Walk.LIE
end

local function ease(t: number): number
	return t * t * (3 - 2 * t)
end

-- The ground under him, smoothed: he steps over ditches and does not nod at every stone.
local function level(way: any, s: number, ground: Ground): number
	local sum = 0
	local reach = math.min(30, s, way.length - s)
	for i = -2, 2 do
		local x, z = Line.at(way, s + reach * i / 2)
		sum += ground(x, z) / 5
	end
	return sum
end

local function body(way: any, s: number, ground: Ground): (number, number, number, number)
	local x, z, turn = Line.smooth(way, s)
	return x, level(way, s, ground), z, turn
end

function Walk.pose(row: Row, now: number, ground: Ground): CFrame
	local when = Walk.when(row, now)
	local way = Line.of(row.path) :: any
	local x, y, z, turn = body(way, when.s, ground)
	local up = 1
	if when.act == "rise" then
		up = ease(when.share)
	elseif when.act == "lie" or when.act == "done" then
		-- Once round while he is still up, and he ends looking the way he will leave. (Three times, as the page says, would throw those on
		-- deck about at 100 studs a second.)
		local round = ease(math.min(when.share / 0.7, 1))
		local off = (Line.out(way.to) - turn + math.pi) % (2 * math.pi) - math.pi
		turn += (off + 2 * math.pi * (if off < 0 then -1 else 1)) * round
		up = 1 - ease(math.clamp((when.share - 0.6) / 0.4, 0, 1))
	end
	return CFrame.new(x, y + Walk.DECK * up, z) * CFrame.Angles(0, turn, 0)
end

-- Front left, hind right, front right, hind left: one after the other, so that three always stand.
local FEET = { { -1, -1, 0 }, { 1, 1, 0.25 }, { 1, -1, 0.5 }, { -1, 1, 0.75 } }

function Walk.feet(row: Row, now: number, ground: Ground): { { number } }
	local when = Walk.when(row, now)
	local way = Line.of(row.path) :: any
	local out = {}
	for i, foot in FEET do
		-- A foot stands where the body will be above it in the middle of its stride.
		local function stand(n: number): (number, number)
			local x, z, turn = Line.smooth(way, math.clamp((n + foot[3] + 0.5) * Walk.STRIDE, 0, way.length))
			local c, s = math.cos(turn), math.sin(turn)
			local u, v = foot[1] * Walk.WIDE, foot[2] * Walk.LONG
			return x + u * c + v * s, z - u * s + v * c
		end
		local c = when.s / Walk.STRIDE - foot[3]
		local n = math.floor(c)
		local swing = math.clamp((c - n - (1 - Walk.SWING)) / Walk.SWING, 0, 1)
		local x, z = stand(n)
		if swing > 0 then
			local nx, nz = stand(n + 1)
			local t = ease(swing)
			x, z = x + (nx - x) * t, z + (nz - z) * t
		end
		out[i] = { x, ground(x, z), z, math.sin(swing * math.pi) }
	end
	return out
end

return Walk
