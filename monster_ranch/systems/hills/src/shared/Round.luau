--[[
	Round: at sunset the friend Hill of a land goes for a walk, as soon as somebody here has called and ridden it once (NUMBERS.md 22.21). It
	wears a cushion on its head, stops three times and lets down a basket past its own nose, for everybody; the last stop is at the border to
	the next land. All of it follows from the moment it got up: nothing is sent. Pure.

		Round.List, ById[land]                 { land, key, head = { y, z }, foot, way }
		Round.due(now) -> unix                 the sunset that is or was last
		Round.when(row, at, now) -> { act = "up" | "walk" | "stop" | "down" | "done", share, s, pace, leg, stop, about }
		Round.till(row, at) -> unix            it sleeps again
		Round.body(row, at, now, ground) -> x, y, z, turn          its feet; ground(x, z) -> studs
		Round.head(row, at, now, ground) -> CFrame | nil           the cushion: level, its front +z
		Round.basket(row, at, now, ground) -> CFrame | nil         the floor of the basket
		Round.HEAD, Round.BASKET               for Mount:Frames
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(script.Parent.Config)
local Form = require(script.Parent.Form)
local Forms = require(script.Parent.Forms) :: any
local Lie = require(script.Parent.Lie)

type Any = any
type Ground = (number, number) -> number

local Round = {
	HOUR = 18, -- the sky turns red
	LATE = 90, -- seconds after which it does not get up any more this evening
	UP = 6,
	DOWN = 8,
	PACE = 16,
	ABOUT = 3.5, -- to turn round after a stop
	EASE = 2.5, -- seconds until it goes at that pace
	STAY = 40, -- at each stop
	TURN = 10, -- the basket once down and up
	RIM = 21.6, -- the cushion
	WIDE = 8.6, -- the basket
	OUT = 29.5, -- from the middle of the one to the middle of the other
	List = {} :: { Any },
	ById = {} :: { [string]: Any },
}

-- From the middle of the land. A third number is a stop. head: how high and how far in front its crown is; foot: where the basket comes down.
local WAYS: { { Any } } = {
	{
		"toon",
		{ 147, 48 },
		104,
		{
			{ 365, -75 },
			{ 302, 110 },
			{ 265, 235 },
			{ 170, 345, 1 },
			{ 8, 352 },
			{ -125, 390, 1 },
			{ -150, 230 },
			{ -300, 110 },
			{ -390, 10 },
			{ -470, 0, 1 }, -- the gate to Plush
			{ -330, -150 },
			{ -100, -300 },
			{ 170, -255 },
			{ 285, -165 },
			{ 275, -40 },
			{ 365, -75 },
		},
	},
	{
		"plush",
		{ 150, 27 },
		106,
		{
			{ 536, 210 },
			{ 470, 180 },
			{ 410, 215 },
			{ 330, 268 },
			{ 200, 266 },
			{ 60, 262, 1 },
			{ -70, 268 },
			{ -260, 180 },
			{ -330, 20, 1 },
			{ -230, -180 },
			{ 0, -280 },
			{ 230, -230 },
			{ 370, -90 },
			{ 425, -5 },
			{ 490, 0, 1 }, -- the gate to Toon
			{ 488, 115 },
			{ 536, 210 },
		},
	},
	{
		"jelly",
		{ 148, 56 },
		126,
		{
			{ -205, -530 },
			{ -120, -420 },
			{ 0, -340 },
			{ 165, -286 },
			{ 300, -190 },
			{ 365, -20 },
			{ 345, 150 },
			{ 200, 290, 1 },
			{ 0, 330 },
			{ -165, 286 },
			{ -286, 165 },
			{ -330, 0, 1 },
			{ -286, -165 },
			{ -130, -290 },
			{ -10, -400 },
			{ 0, -480, 1 }, -- the gate to Toon
			{ -90, -560 },
			{ -205, -530 },
		},
	},
}

for _, one in WAYS do
	local land = Lands.ById[one[1]]
	local row: Any =
		{ land = one[1], head = { y = one[2][1], z = one[2][2] }, foot = one[3], way = {}, legs = {} }
	for _, hill in Config.Rows do
		if hill.land == row.land and hill.friend then
			row.key, row.hill = hill.key, hill
		end
	end
	local s, from, was = 0, 0, nil
	for i, p in one[4] do
		local x, z = land.x + p[1], land.z + p[2]
		if was then
			s += math.sqrt((x - was.x) ^ 2 + (z - was.z) ^ 2)
		end
		was = { x = x, z = z, s = s }
		row.way[i] = was
		if p[3] or i == #one[4] then
			table.insert(row.legs, {
				from = from,
				to = s,
				about = if from > 0 then Round.ABOUT else 0,
				long = (s - from) / Round.PACE + Round.EASE,
			})
			from = s
		end
	end
	row.length = s
	row.long = Round.UP + Round.DOWN + (#row.legs - 1) * Round.STAY
	for _, leg in row.legs do
		row.long += leg.long + leg.about
	end
	table.insert(Round.List, row)
	Round.ById[row.land] = row
end

function Round.due(now: number): number
	local first = Round.HOUR / 24 * Lands.DAY
	return math.floor((now - first) / Lands.DAY) * Lands.DAY + first
end

function Round.till(row: Any, at: number): number
	return at + row.long
end

function Round.when(row: Any, at: number, now: number): Any
	local t = now - at
	if t < Round.UP then
		return { act = "up", share = math.clamp(t / Round.UP, 0, 1), s = 0, pace = 0, leg = 1 }
	end
	t -= Round.UP
	for n, leg in row.legs do
		if t < leg.about then
			return { act = "walk", share = 0, s = leg.from, pace = 0, leg = n, about = t / leg.about }
		end
		t -= leg.about
		if t < leg.long then
			-- Off slowly, on at its pace, and slowly to a halt.
			local e, v = Round.EASE, Round.PACE
			local left = leg.long - t
			local s = if t < e
				then v * t * t / (2 * e)
				elseif left < e then leg.to - leg.from - v * left * left / (2 * e)
				else v * (t - e / 2)
			return {
				act = "walk",
				share = t / leg.long,
				s = leg.from + s,
				pace = v * math.min(1, t / e, left / e),
				leg = n,
			}
		end
		t -= leg.long
		if n < #row.legs then
			if t < Round.STAY then
				return { act = "stop", share = t / Round.STAY, s = leg.to, pace = 0, stop = n, leg = n }
			end
			t -= Round.STAY
		end
	end
	return {
		act = if t < Round.DOWN then "down" else "done",
		share = math.clamp(t / Round.DOWN, 0, 1),
		s = row.length,
		pace = 0,
		leg = #row.legs,
	}
end

local function on(row: Any, s: number): (number, number)
	s = math.clamp(s, 0, row.length)
	for i = 2, #row.way do
		local a, b = row.way[i - 1], row.way[i]
		if s <= b.s then
			local u = (s - a.s) / math.max(b.s - a.s, 1e-3)
			return a.x + (b.x - a.x) * u, a.z + (b.z - a.z) * u
		end
	end
	return row.way[#row.way].x, row.way[#row.way].z
end

local function wrap(a: number): number
	return (a + math.pi) % (2 * math.pi) - math.pi
end

local function ease(u: number): number
	return u * u * (3 - 2 * u)
end

local SOFT = 34
-- Where it looks: to what lies a little before it, up to its next stop.
local function heading(row: Any, leg: Any, s: number): number
	local ax, az = on(row, math.max(s - SOFT, leg.from))
	local bx, bz = on(row, math.min(s + SOFT, leg.to))
	return math.atan2(bx - ax, bz - az)
end

-- The corners are round: it is always in the middle of a stretch of its way. At both ends it is exactly in its bed.
function Round.body(row: Any, at: number, now: number, ground: Ground): (number, number, number, number, Any)
	local when = Round.when(row, at, now)
	local s, leg = when.s, row.legs[when.leg]
	local r = math.min(SOFT, s - leg.from, leg.to - s)
	local x, z = 0, 0
	for i = -2, 2 do
		local px, pz = on(row, s + r * i / 2)
		x, z = x + px / 5, z + pz / 5
	end
	local turn = heading(row, leg, s)
	if when.about then -- on the spot, after a stop
		local was = heading(row, row.legs[when.leg - 1], s)
		turn = was + wrap(turn - was) * ease(when.about)
	end
	local bed = math.rad(row.hill.turn)
	if when.act == "up" then
		turn = bed + wrap(turn - bed) * ease(math.clamp((when.share - 0.45) / 0.55, 0, 1))
	elseif when.act == "down" or when.act == "done" then
		turn += wrap(bed - turn) * ease(math.clamp(when.share / 0.55, 0, 1))
	end
	-- Not every little mound lifts something so large.
	local y = 0
	for _, d in { { 0, 0 }, { 40, 0 }, { -40, 0 }, { 0, 40 }, { 0, -40 } } do
		y += ground(x + d[1], z + d[2]) / 5
	end
	return x, y, z, turn, when
end

local function lying(row: Any, x: number, z: number): number
	local fx, fz = Lie.into(row.hill, x, z)
	return Form.feet(Forms[row.hill.form], fx, fz)
end

function Round.head(row: Any, at: number, now: number, ground: Ground): CFrame?
	local x, y, z, turn, when = Round.body(row, at, now, ground)
	if when.act == "done" or now < at then
		return nil
	end
	local hx, hz = x + math.sin(turn) * row.head.z, z + math.cos(turn) * row.head.z
	local high = row.head.y
	local up = if when.act == "up" then when.share elseif when.act == "down" then 1 - when.share else 1
	if up < 1 then
		local low = lying(row, hx, hz) + 2
		high = low + (high - low) * ease(up)
	end
	return CFrame.new(hx, y + high, hz) * CFrame.Angles(0, turn, 0)
end

-- 0 at the cushion, 1 on the ground. It waits at both ends for whoever gets in.
function Round.down(when: Any): number
	if when.act ~= "stop" then
		return 0
	end
	local t = when.share * Round.STAY % Round.TURN
	local go = Round.TURN * 0.32
	local rest = Round.TURN / 2 - go
	return if t < go
		then ease(t / go)
		elseif t < go + 2 * rest then 1
		else 1 - ease(math.clamp((t - go - 2 * rest) / go, 0, 1))
end

function Round.basket(row: Any, at: number, now: number, ground: Ground): CFrame?
	local head = Round.head(row, at, now, ground)
	if not head then
		return nil
	end
	local d = Round.down(Round.when(row, at, now))
	local out = Round.OUT + (row.foot - row.head.z - Round.OUT) * math.sin(d * math.pi / 2)
	local p = head * Vector3.new(0, 0, out)
	local y = p.Y + (ground(p.X, p.Z) + 0.5 - p.Y) * d
	return CFrame.new(p.X, y, p.Z) * head.Rotation
end

Round.HEAD = {
	half = 22,
	low = -8,
	high = 220,
	ground = function(x: number, z: number): number?
		return if x * x + z * z < Round.RIM ^ 2 then 0 else nil
	end,
}
Round.BASKET = {
	half = 9,
	low = -14, -- it goes up 73 studs a second: whoever is in it stays in it over a hitch of a fifth of a second
	high = 40,
	ground = function(x: number, z: number): number?
		return if x * x + z * z < Round.WIDE ^ 2 then 0 else nil
	end,
}

return Round
