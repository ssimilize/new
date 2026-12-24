--[[
	Moments of the Block Meadow: one story. Everything follows the course clock (`since` = seconds until the flyer is there, negative
	before) and the beat. 22 studs around the way stay free.

		act 1 (0.24)  cows     cows are stacked, of course, they are cubes. Two towers left and right, one more cow with every beat: MOO!
		              MOOO! On top of the last one lands a hen, very pleased
		act 2 (0.5)   round    a row of sheep, all of them cubes. The one in the middle is a little large: NOTHING ROUND HERE! He holds his
		              breath, and all eight corners come off: OOPS!
		act 3 (0.78)  roll     a ring of logs builds itself round the way, and he rolls in it, round and round the flyer: I CAN ROLL!
		home (0.5)    down     he rolls home beside the flyer, WHEEE!, and the others tumble after him, corner over corner
]]

local Sheep = require(script.Parent.Sheep)

type Any = any

local TAU = 2 * math.pi
local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, 0, 40000)

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local GOLD, ROSE, GREEN =
	Color3.fromRGB(255, 210, 90), Color3.fromRGB(255, 150, 170), Color3.fromRGB(190, 246, 120)

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Up to its place, a little too far, and back.
local function spring(x: number): number
	x = math.clamp(x, 0, 1)
	return 1 - (1 - x) ^ 3 * math.cos(x * 5)
end

-- The side of the way that looks away from the hill.
local function outer(cframe: CFrame): number
	return if cframe.RightVector:Dot(cframe.Position * Vector3.new(1, 0, 1)) > 0 then 1 else -1
end

-- Once per flight, when the clock passes `when`.
local function once(at: Any, key: string, since: number, when: number): boolean
	if since >= when and since < when + 0.5 and not at.data[key] then
		at.data[key] = true
		return true
	end
	return false
end

local function shout(place: Any, cframe: CFrame, words: string, colour: Color3, size: number?, life: number?)
	place.Stage.Fx:Pop(Moments.Say(words), cframe, { colour = colour, size = size or 1.3, life = life or 1 })
end

-- At `spot`, its front (+z) to `goal`, as upright as that allows.
local function toward(spot: Vector3, goal: Vector3): CFrame
	return CFrame.lookAt(spot, spot * 2 - goal)
end

-- Where the flyer is at second `t` of the climb, upright, the way ahead to -z. What shall stand before the free wall of the sky,
-- under the floor of the next world, hangs 25 to 40 degrees over this.
local function stage(way: Any, t: number, at: Any): CFrame
	local ahead = at.cframe.LookVector * Vector3.new(1, 0, 1)
	local spot = way:Up(t).Position
	return CFrame.lookAt(spot, spot + ahead)
end

-- ─── Act 1 ──────────────────────────────────────────────────────────────────────────

local COWS, COW = 5, 2.1 -- in a tower; how large they are
local TALL = 15.6 * COW -- from back to back
local cows = {
	name = "cows",
	at = 0.24,
	build = function(place: Any, way: Any, at: Any)
		local here = stage(way, at.t - 0.42, at)
		at.data.here = here
		at.data.towers = {}
		for side = -1, 1, 2 do
			local foot = here * C(side * 78, 18, -166) * A(0, -side * 0.34, 0)
			for y = 0, 160, 40 do
				place:Clear((foot * C(0, y, 0)).Position, 80)
			end
			local tower: Any = { foot = foot, list = {} }
			place:Put("meadow/isle", foot * C(0, -12, 0), { scale = 1.5, shadow = false })
			for index = 1, COWS do
				tower.list[index] =
					place:Put("meadow/cow", AWAY, { scale = COW, shadow = false, stay = true })
			end
			at.data.towers[side] = tower
		end
		at.data.hen = place:Put("meadow/hen", AWAY, { scale = 3.2, shadow = false, stay = true })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local here = at.data.here
		for index, row in
			{
				{ -0.58, "MOO!", -1, 1.3 },
				{ -0.36, "MOOO!", 1, 1.6 },
			} :: { any }
		do
			if once(at, "moo" .. index, since, row[1]) then
				shout(place, here * C(row[3] * 34, 92 + index * 26, -120), row[2], GOLD, row[4], 0.3)
				place.Stage.Sound:Note(index * 2 - 1, { volume = 0.5 })
				place.Stage.Sound:Play("thud", { at = here.Position, volume = 0.5 })
			end
		end
		for side, tower in at.data.towers do
			-- The whole tower leans to and fro, more the higher one looks.
			local lean = 0.05 * math.sin(beat * math.pi + side)
			local at_ = tower.foot
			for index, cow in tower.list do
				local come = -1.15 + index * 0.13 + (if side > 0 then 0.06 else 0)
				local drop = soft((since - come) / 0.16)
				local squash = math.max(0, 1 - math.abs(since - come - 0.2) / 0.08)
				local spot = at_ * C(0, 260 * (1 - drop) - 2 * squash, 0) * A(0, (index % 3 - 1) * 0.22, 0)
				cow:PivotTo(if since > come then spot else AWAY)
				at_ = at_ * A(0, 0, lean) * C(0, TALL, 0)
			end
			if side > 0 then
				local come = -0.34
				local drop = soft((since - come) / 0.14)
				local hop = 5 * math.abs(math.sin(beat * TAU))
				at.data.hen:PivotTo(if since > come then at_ * C(0, 200 * (1 - drop) + hop, 6) else AWAY)
			end
		end
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

local POP = -0.36
local round = {
	name = "round",
	at = 0.5,
	build = function(place: Any, way: Any, at: Any)
		local side = outer(at.cframe)
		at.data.side = side
		local here = stage(way, at.t - 0.45, at)
		at.data.here = here
		for _, p in
			{ { 40, 80, -200 }, { 130, 60, -200 }, { -70, 60, -200 }, { 40, 170, -210 }, { 60, 0, -230 } }
		do
			place:Clear((here * C(side * p[1], p[2], p[3])).Position, 125)
		end
		at.data.home = here * C(side * 60, 84, -152)
		at.data.clouds, at.data.lambs = {}, {}
		for index = 1, 4 do
			at.data.clouds[index] =
				place:Put("meadow/cloud", AWAY, { scale = 2.3, shadow = false, stay = true })
			at.data.lambs[index] =
				place:Put("meadow/lamb", AWAY, { scale = 3.3, shadow = false, stay = true })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data, side, here = at.data, at.data.side, at.data.here
		local share = soft((since + 1.15) / 0.35) * (1 - soft((since - 0.7) / 0.6))
		if once(at, "nothing", since, -0.72) then
			shout(place, here * C(-side * 40, 122, -140), "NOTHING ROUND HERE!", ROSE, 1.02, 0.4)
			place.Stage.Sound:Play("creak", { at = data.home.Position, volume = 0.6 })
		end
		if once(at, "oops", since, POP) then
			shout(place, here * C(-side * 48, 176, -150), "OOPS!", GOLD, 1.7, 0.8)
			place.Stage.Sound:Play("pop", { at = data.home.Position, volume = 0.9 })
			place.Stage.Fx:Burst("shatter", data.home.Position, { colour = GOLD, size = 4 })
		end
		if share <= 0 then
			for index, cloud in data.clouds do
				cloud:PivotTo(AWAY)
				data.lambs[index]:PivotTo(AWAY)
			end
			return
		end
		local rise = spring((since + 1.15) / 0.45)
		local eye = place:Eye()
		-- He goes up a little with the flyer: one shall see his face when it happens, not only his feet.
		local home = data.home + Vector3.new(0, 46 * soft((since + 0.5) / 0.6), 0)
		local middle = home:Lerp(toward(home.Position, eye), 0.6) * C(0, -200 * (1 - rise), 0)
		-- He swells, because he holds his breath; then it is out, and he shakes.
		local breath = soft((since + 0.8) / 0.4) * (if since < POP then 1 else 0)
		local flown = math.max(0, since - POP) * 2.4
		local shake = if since < POP then 0.035 * breath * math.sin(beat * TAU * 8) else 0
		Sheep.Lend(place, {
			at = middle * A(0, 0, shake),
			share = share,
			look = "shy",
			corners = if flown > 2.4 then false else flown,
			squash = 1 + 0.07 * breath,
		})
		for index, lamb in data.lambs do
			-- Two on either side of him, on clouds. When it happens, they all look at him.
			local s = if index % 2 == 0 then 1 else -1
			local out = if index > 2 then 1 else 0
			local hop = if since > POP then 5 * math.abs(math.sin(beat * TAU + index)) else 0
			local spot = middle * C(s * (74 + out * 46), -46 + out * 8, -6 - out * 14)
			data.clouds[index]:PivotTo(spot * C(0, -32, 0))
			lamb:PivotTo(
				spot
					* C(0, hop, 0)
					* A(0, if since > POP then -s * 1.1 * soft((since - POP) / 0.15) else 0, 0)
			)
		end
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local LOGS, WIDE = 30, 116 -- the ring of logs, its radius
local roll = {
	name = "roll",
	at = 0.78,
	build = function(place: Any, way: Any, at: Any)
		local here = way:Up(at.t)
		at.data.way = way
		at.data.stage = stage(way, at.t - 0.42, at)
		place:Clear(here.Position, 175)
		at.data.logs = {}
		for index = 1, LOGS do
			at.data.logs[index] = place:Put("meadow/log", AWAY, { scale = 1.12, shadow = false, stay = true })
		end
		at.data.start = -outer(at.cframe)
	end,
	step = function(place: Any, at: Any, since: number)
		if since > 4 or since < -8 then
			return
		end
		local data = at.data
		-- The ring goes ahead of the flyer for a moment, so that one is not through it before one has seen him.
		local here = data.way:Up(at.t + 0.35 * soft((since + 0.6) / 0.75))
		-- One log after the other flies in from outside.
		for index, log in data.logs do
			local a = (index - 1) / LOGS * TAU - math.pi / 2
			local come = soft((since + 1.35 - index * 0.016) / 0.2)
			local spot = here * A(0, 0, a + math.pi / 2)
			log:PivotTo(
				if come > 0 then spot * C(0, -WIDE - 180 * (1 - come), 0) * A(0, 0, (1 - come) * 2) else AWAY
			)
		end
		local share = soft((since + 1.1) / 0.25) * (1 - soft((since - 0.75) / 0.7))
		if once(at, "roll", since, -0.56) then
			shout(place, data.stage * C(0, 170, -72), "I CAN ROLL!", GREEN, 1.35, 0.9)
			place.Stage.Sound:Play("whoosh", { at = here.Position, volume = 0.6 })
			place.Stage.Sound:Play("cheer", { at = here.Position, volume = 0.6 })
		end
		if share <= 0 then
			return
		end
		-- He rolls on the inside of it, through the lowest part: there the lens has him in full. How far he turns about
		-- himself is what a wheel in a ring does, and on the lowest point his face stands upright.
		local home = place.Data.sheep
		if not home then
			return -- moments are built before the place: on a slow phone he comes a little late
		end
		local radius = Sheep.RADIUS * home.sheep.scale
		local track = WIDE - 7 - radius
		local go = data.start * 2 * (since + 0.2)
		local spot = (here * A(0, 0, go) * C(0, -track, 0)).Position
		-- His face to whoever comes; it turns like a wheel.
		local middle = (here.Rotation + spot):Lerp(toward(spot, place:Eye()), 0.8)
			* A(0, 0, -go * track / radius)
		Sheep.Lend(place, {
			at = middle,
			share = share,
			look = "joy",
			corners = false,
			squash = 1,
		})
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

local down = {
	name = "down",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		local side = outer(at.cframe)
		at.data.side = side
		for t = -1.2, 1.4, 0.2 do
			place:Clear((way:Down(at.t + t) * C(side * 84, 0, -110)).Position, 120)
		end
		at.data.lambs = {}
		for index = 1, 4 do
			at.data.lambs[index] =
				place:Put("meadow/lamb", AWAY, { scale = 2.2, shadow = false, stay = true })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		local data, side = at.data, at.data.side
		local shown = since > -2.1 and since < 1.7
		if not shown then
			for _, lamb in data.lambs do
				lamb:PivotTo(AWAY)
			end
			return
		end
		local here = data.way:Down(at.t + math.clamp(since, -2.4, 1.8))
		local share = soft((since + 2.1) / 0.3) * (1 - soft((since - 1.2) / 0.5))
		if once(at, "whee", since, -0.75) then
			shout(place, here * C(side * 26, 62, -140), "WHEEE!", GREEN, 1.6, 1.1)
			place.Stage.Sound:Play("whoosh", { at = here.Position, volume = 0.6 })
		end
		local ahead = 330 * (1 - soft((since + 2) / 1.2)) - 260 * soft((since - 0.7) / 0.9)
		local jump = math.abs(math.sin(beat * TAU))
		Sheep.Lend(place, {
			at = here
				* C(side * 86, -8 + 14 * jump, -132 + ahead)
				* A(0, -side * 0.25, 0)
				* A(0, 0, -side * beat * TAU * 0.5),
			share = share,
			look = "joy",
			corners = false,
			squash = 0.94 + 0.08 * jump,
		})
		-- The others do it as cubes do: a quarter of a turn, bump, a quarter of a turn, bump.
		for index, lamb in data.lambs do
			local n = beat * 2 + index * 0.27
			local quarter = math.floor(n) + soft((n % 1) * 1.6)
			local lift = 7 * math.sin(math.clamp((n % 1) * 1.6, 0, 1) * math.pi)
			lamb:PivotTo(
				here
					* C(side * (52 + index * 26), 44 - index % 2 * 16 + lift, -96 + ahead + index * 12)
					* A(0, -side * 0.25, 0)
					* A(0, 0, -side * quarter * math.pi / 2)
					* C(0, -16, 0)
			)
		end
	end,
}

Moments.List = { cows, round, roll, down }

return Moments
