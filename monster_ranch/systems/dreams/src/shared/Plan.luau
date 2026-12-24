--[[
	Plan: a floor as a list of things to put down, in studs. Pure, so a spec can measure every hole and every wall against the numbers the
	solver believed. client/World/Floor makes instances of it.

	  Plan.room(room, place, seedless) -> { item }       right, up, ahead as in Make.inside; up = where its foot is
	  Plan.doors(place) -> { item }                      the hem with the four doors (frame: made.doors)
	  Plan.start(place) -> { item }                      the bare tile one lands on (frame: made.start)

	item = { shape = "block" | "tile" | "wall" | "ramp" | "water" | "piece", name? (a recipe, for piece), right, up, ahead,
	         wide, high, long, turn = degrees, tone = "floor" | "other" | "wall" | "edge" | "water", solid = boolean, role?, size? }
	role: what moves or is watched: toy plate pan gate nap folk guard paper boat wind shelter door; row, phase: for folk
	size of a piece = its height in studs; the client makes the recipe so high
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)
local Config = require(script.Parent.Config)
local Judge = require(script.Parent.Judge)
local Past = require(script.Parent.Past)

local BODY, ROOM = Config.BODY, Config.ROOM
local WIDE, LONG, THICK = ROOM.wide, ROOM.long, 10
local GATE = 16 -- how wide a gate and a door for a horse are

local Plan = {}

local function item(list: { any }, shape: string, right: number, up: number, ahead: number, more: any): any
	local one = {
		shape = shape,
		right = right,
		up = up,
		ahead = ahead,
		wide = more.wide or 1,
		high = more.high or 1,
		long = more.long or 1,
		turn = more.turn or 0,
		tone = more.tone or "floor",
		solid = more.solid ~= false,
	}
	for key, value in more do
		one[key] = value
	end
	table.insert(list, one)
	return one
end

-- Ground from one line of the room to another, its top at `top`: tiles in two colours, one deep block under them.
local function ground(list: { any }, from: number, to: number, top: number, left: number?, right: number?)
	local thick = THICK + math.max(top, 0) -- a ledge has no air under it
	local a, b = left or -WIDE / 2, right or WIDE / 2
	if to - from < 1 or b - a < 1 then
		return
	end
	local rows, cols =
		math.max(1, math.floor((to - from) / 42 + 0.5)), math.max(1, math.floor((b - a) / 40 + 0.5))
	local long, wide = (to - from) / rows, (b - a) / cols
	for row = 1, rows do
		for col = 1, cols do
			item(list, "tile", a + (col - 0.5) * wide, top - thick, from + (row - 0.5) * long, {
				wide = wide,
				high = thick,
				long = long,
				tone = if (row + col) % 2 == 0 then "floor" else "other",
				rim = if col == 1 and a <= -WIDE / 2
					then -1
					elseif col == cols and b >= WIDE / 2 then 1
					else nil,
			})
		end
	end
end

-- A wall across the room with one opening `wide` x `high` at `at`.
local function wall(list: { any }, ahead: number, high: number, thick: number, opening: any?, more: any?)
	local extra = more or {}
	local half = WIDE / 2 + 12
	local function piece(a: number, b: number, foot: number, top: number)
		if b - a > 0.5 and top - foot > 0.2 then
			local one = { wide = b - a, high = top - foot, long = thick, tone = "wall" }
			for key, value in extra do
				one[key] = value
			end
			item(list, "wall", (a + b) / 2, foot, ahead, one)
		end
	end
	if not opening then
		piece(-half, half, 0, high)
		return
	end
	local a, b = opening.at - opening.wide / 2, opening.at + opening.wide / 2
	piece(-half, a, 0, high)
	piece(b, half, 0, high)
	if opening.high < high then
		piece(a, b, opening.high, high)
		list[#list].over = true -- the lintel
	end
end

local function piece(
	list: { any },
	place: any,
	name: string,
	right: number,
	up: number,
	ahead: number,
	size: number,
	more: any?
): any
	local one: any = { name = place.world .. "/" .. name, size = size, solid = false }
	for key, value in more or {} do
		one[key] = value
	end
	return item(list, "piece", right, up, ahead, one)
end

-- What stands along both sides, so that no room looks like a plank: tall things outside, small ones at the rim.
local function dress(list: { any }, place: any, rng: any, free: ((number, number) -> boolean)?)
	for _, side in { -1, 1 } do
		for index = 0, 1 do
			local ahead = 30 + index * 84 + rng:Float(-12, 12)
			piece(
				list,
				place,
				rng:Pick(place.tall),
				side * rng:Float(92, 108),
				-6,
				ahead,
				rng:Float(44, 74),
				{
					turn = side * -90 + rng:Float(-24, 24),
					role = "tall",
					most = 46, -- wide: the way stays free
				}
			)
		end
		for _ = 1, 3 do
			local right, ahead = side * rng:Float(58, 74), rng:Float(12, LONG - 14)
			if free == nil or free(right, ahead) then
				piece(list, place, rng:Pick(place.near), right, 0, ahead, rng:Float(7, 15), {
					turn = rng:Float(0, 360),
					role = "near",
					most = 17,
				})
			end
		end
	end
end

-- What has come loose: big things of the place hang in the sky, some of them upside down, and drift by far below. Never at the height of a room.
local function drift(list: { any }, place: any, rng: any)
	for index = 1, 5 do
		local side = if index % 2 == 0 then 1 else -1
		local above = index <= 3
		local size = rng:Float(46, 96)
		piece(
			list,
			place,
			rng:Pick(place.far),
			side * rng:Float(150, 250),
			if above then rng:Float(70, 170) else rng:Float(-190, -110) - size,
			rng:Float(-10, LONG + 10),
			size,
			{
				turn = rng:Float(0, 360),
				tilt = if above and rng:Chance(0.6) then 180 + rng:Float(-16, 16) else rng:Float(-20, 20),
				phase = rng:Next(),
				role = "drift",
				most = 130,
			}
		)
	end
end

local function toy(list: { any }, room: any, right: number, up: number, ahead: number, more: any?)
	local one: any =
		{ role = "toy", size = BODY.high[room.toy.natural + 1], natural = room.toy.natural, top = false }
	for key, value in more or {} do
		one[key] = value
	end
	item(list, "toy", right, up, ahead, one)
end

-- A gate that something heavy holds open: the wall behind it, the leaf in it.
local function gate(list: { any }, high: number)
	wall(list, Judge.AT.gate, Config.WALL, 8, { at = 0, wide = GATE, high = high })
	item(
		list,
		"block",
		0,
		0,
		Judge.AT.gate,
		{ wide = GATE, high = high, long = 3, tone = "edge", role = "gate" }
	)
end

local BUILD: { [string]: (any, any, { any }, any) -> () } = {
	crack = function(room, place, list, rng)
		ground(list, 0, LONG, 0)
		local hole = rng:Pick({ -34, 0, 34 })
		wall(list, 92, room.high, 12, { at = hole, wide = 7, high = room.crack }, { role = "crackwall" })
		item(
			list,
			"mark",
			hole,
			0,
			92,
			{ wide = 7, high = room.crack, long = 12, solid = false, role = "hole" }
		)
		-- A mouse hole one sees from the door: a frame around it.
		for _, one in
			{
				{ hole - 4.4, 0, 1.8, room.crack },
				{ hole + 4.4, 0, 1.8, room.crack },
				{ hole, room.crack, 10.6, 1.8 },
			}
		do
			item(
				list,
				"block",
				one[1],
				one[2],
				85.4,
				{ wide = one[3], high = one[4], long = 1.4, tone = "edge", solid = false }
			)
		end
		dress(list, place, rng)
	end,
	gap = function(room, place, list, rng)
		local from = 72
		ground(list, 0, from, 0)
		ground(list, from + room.wide, LONG, 0)
		toy(list, room, 0, 0, from + room.wide / 2, { top = true })
		dress(list, place, rng, function(_, ahead)
			return ahead < from - 8 or ahead > from + room.wide + 8
		end)
	end,
	canyon = function(room, place, list, rng)
		local from = 50
		ground(list, 0, from, 0)
		ground(list, from + room.wide, LONG, 0)
		toy(list, room, 0, 0, from + room.wide / 2, { top = true })
		dress(list, place, rng, function(_, ahead)
			return ahead < from - 8 or ahead > from + room.wide + 8
		end)
	end,
	river = function(room, place, list, rng)
		local from = 56
		ground(list, 0, from, 0)
		ground(list, from, from + room.wide, -room.deep)
		ground(list, from + room.wide, LONG, 0)
		item(list, "water", 0, -1.4, from + room.wide / 2, {
			wide = WIDE,
			high = 0.8,
			long = room.wide,
			tone = "water",
			solid = false,
			role = "water",
		})
		for index = 0, 1 do
			piece(list, place, place.boat, 0, -1.4, from + 18 + index * 24, 6, {
				role = "boat",
				most = 18,
				phase = index * 0.5,
				solid = true,
			})
		end
		dress(list, place, rng, function(_, ahead)
			return ahead < from - 8 or ahead > from + room.wide + 8
		end)
	end,
	plate = function(room, place, list, rng)
		ground(list, 0, LONG, 0)
		local at = Judge.AT.plate
		item(list, "plate", at.right, 0, at.ahead, {
			wide = at.reach * 2,
			high = 1.4,
			long = at.reach * 2,
			tone = "edge",
			role = "plate",
			weight = room.weight,
		})
		toy(list, room, at.right, 1.4, at.ahead)
		gate(list, room.high)
		dress(list, place, rng, function(right)
			return right > 0
		end)
	end,
	ledge = function(room, place, list, rng)
		local from = 92
		ground(list, 0, from, 0)
		ground(list, from, LONG - 22, room.high)
		ground(list, LONG - 22, LONG, 0)
		item(list, "ramp", 0, 0, LONG - 11, { wide = WIDE, high = room.high, long = 22, tone = "other" })
		toy(list, room, rng:Pick({ -30, 0, 30 }), 0, from - 7, { bounce = true })
		dress(list, place, rng, function(_, ahead)
			return ahead < from - 10
		end)
	end,
	gust = function(room, place, list, rng)
		local side = rng:Pick({ -1, 1 })
		local groove, wide = side * 34, 7
		local from, to = 32, 140
		ground(list, 0, from, 0)
		ground(list, from, to, 0, -WIDE / 2, groove - wide / 2)
		ground(list, from, to, 0, groove + wide / 2, WIDE / 2)
		ground(list, from, to, -room.groove, groove - wide / 2, groove + wide / 2)
		ground(list, to, LONG, 0)
		-- Down into the groove and out of it on small ramps, so that a kitten needs no jump.
		item(
			list,
			"ramp",
			groove,
			-room.groove,
			from + 4,
			{ wide = wide, high = room.groove, long = 8, tone = "edge" }
		)
		item(
			list,
			"ramp",
			groove,
			-room.groove,
			to - 4,
			{ wide = wide, high = room.groove, long = 8, turn = 180, tone = "edge" }
		)
		item(list, "wind", 0, 0, (from + to) / 2, {
			wide = WIDE,
			high = 40,
			long = to - from - 14, -- one is down in the groove before it blows
			solid = false,
			role = "wind",
			groove = groove,
		})
		dress(list, place, rng, function(right)
			return math.abs(right - groove) > 14
		end)
	end,
	hush = function(room, place, list, rng)
		ground(list, 0, LONG, 0)
		local from, to = Judge.AT.hush[1], Judge.AT.hush[2]
		for index = 1, room.sleepers do
			local along = (index - 0.5) / room.sleepers
			piece(
				list,
				place,
				place.nap,
				rng:Float(-60, 60),
				0,
				from + 6 + along * (to - from - 12),
				rng:Float(5, 8),
				{
					turn = rng:Float(0, 360),
					role = "nap",
					phase = rng:Next(),
				}
			)
		end
		dress(list, place, rng, function(_, ahead)
			return ahead < from - 6 or ahead > to + 6
		end)
	end,
	march = function(room, place, list, rng)
		ground(list, 0, LONG, 0)
		local rows = room.rows
		for row = 1, rows do
			local ahead = 58 + (row - 0.5) * 62 / rows
			for index = 1, 6 do
				piece(list, place, place.folk[(index + row) % #place.folk + 1], 0, 0, ahead, 12, {
					role = "folk",
					row = row,
					phase = (index + (row % 2) * 0.5) / 6,
					way = if row % 2 == 0 then 1 else -1,
				})
			end
		end
		dress(list, place, rng, function(_, ahead)
			return ahead < 44 or ahead > 134
		end)
	end,
	guard = function(_room, place, list, rng)
		ground(list, 0, LONG, 0)
		piece(list, place, place.guard, 0, 0, Judge.AT.guard.ahead, 26, { role = "guard", turn = 180 })
		gate(list, 28)
		dress(list, place, rng)
	end,
	scale = function(room, place, list, rng)
		ground(list, 0, LONG, 0)
		local at = Judge.AT.plate
		for _, side in { 1, -1 } do
			item(list, "plate", at.right * side, 0, at.ahead, {
				wide = at.reach * 2,
				high = 1.4,
				long = at.reach * 2,
				tone = "edge",
				role = "pan",
				mine = side == 1,
				weight = room.weight,
			})
		end
		-- On the other pan sits somebody exactly as heavy as is asked.
		piece(
			list,
			place,
			place.guard,
			-at.right,
			1.4,
			at.ahead,
			BODY.high[room.weight + 1],
			{ role = "weight", turn = 180 }
		)
		toy(list, room, at.right, 1.4, at.ahead)
		gate(list, room.high)
		dress(list, place, rng, function(_, ahead)
			return ahead > 90
		end)
	end,
	maze = function(room, place, list, _rng)
		ground(list, 0, LONG, 0)
		local plan = Rng.new(room.plan)
		-- Four walls across, each open at another end for a horse, and a mouse hole in the middle of each.
		local side = plan:Pick({ -1, 1 })
		for index = 1, 4 do
			local ahead = 24 + index * 27
			local a, b = -WIDE / 2, WIDE / 2
			if side == 1 then
				b -= 24
			else
				a += 24
			end
			local hole = plan:Float(-36, 36)
			for _, part in
				{ { a, hole - 3.5, 0 }, { hole + 3.5, b, 0 }, { hole - 3.5, hole + 3.5, room.hole } }
			do
				item(list, "wall", (part[1] + part[2]) / 2, part[3], ahead, {
					wide = part[2] - part[1],
					high = room.high - part[3],
					long = 2,
					tone = if index % 2 == 0 then "wall" else "edge",
					role = "paper",
					row = index,
				})
			end
			side = -side
		end
		local rng = Rng.new(room.look)
		for _, one in { -1, 1 } do
			piece(list, place, rng:Pick(place.tall), one * 100, -6, rng:Float(20, 150), rng:Float(50, 74), {
				turn = one * -90,
				role = "tall",
				most = 46,
			})
		end
	end,
}

function Plan.room(room: any, place: any): { any }
	local list: { any } = {}
	BUILD[room.id](room, place, list, Rng.new(room.look))
	if room.shelter then
		item(list, "shelter", 40, 0, LONG * 0.55, {
			wide = 26,
			high = 44,
			long = 26,
			solid = false,
			tone = "edge",
			role = "shelter",
			kind = room.shelter,
		})
	end
	drift(list, place, Rng.new(Rng.seed(room.look, "drift")))
	-- The seam to the next room.
	local half = ROOM.wide / 2
	if room.bend == 0 then
		ground(list, LONG, LONG + ROOM.hem, 0)
	elseif room.bend then
		ground(list, LONG, LONG + 2 * half, 0)
	else
		ground(list, LONG, LONG + 4, 0)
	end
	return list
end

-- How wide and high the four doors are: whoever has the size fits, the next one does not; the handle hangs where only he reaches it.
Plan.DOORS = {}
for size = 0, 3 do
	Plan.DOORS[size + 1] = {
		size = size,
		at = (size - 1.5) * 38,
		wide = ({ 5, 12, 24, 30 })[size + 1],
		high = ({ 3, 11, 32, 64 })[size + 1],
		handle = BODY.high[size + 1] * 0.8,
	}
end

function Plan.doors(place: any): { any }
	local list: { any } = {}
	ground(list, 0, 96, 0)
	for _, door in Plan.DOORS do
		item(list, "door", door.at, 0, 78, {
			wide = door.wide,
			high = door.high,
			long = 5,
			tone = "edge",
			role = "door",
			size = door.size,
			handle = door.handle,
		})
	end
	local rng = Rng.new(#place.id * 77)
	for _, side in { -1, 1 } do
		piece(
			list,
			place,
			rng:Pick(place.tall),
			side * 96,
			-6,
			60,
			70,
			{ turn = side * -90, role = "tall", most = 44 }
		)
	end
	return list
end

-- What the third sleeper wants: a thing as big as the body it is waiting for, and before the last doors the place where it ends.
function Plan.wish(wish: any, size: number, side: number): any
	return {
		wide = 1,
		long = 1,
		shape = "piece",
		name = wish.thing,
		size = BODY.high[size + 1] * 0.8,
		most = BODY.high[size + 1] * 0.8, -- it turns at the rim of the way and must not sweep across it
		right = side * 62,
		up = 0,
		ahead = 20,
		turn = 0,
		solid = false,
		role = "wish",
	}
end

-- A thing from the land where a sleeper lived something once (Past).
function Plan.past(past: any, place: any): any
	return {
		wide = 1,
		long = 1,
		shape = "piece",
		name = place.world .. "/" .. place.near[1],
		size = 9,
		most = 15,
		right = past.side * Past.SIDE,
		up = 0,
		ahead = Past.AHEAD,
		turn = 0,
		solid = false,
		role = "past",
	}
end

function Plan.ending(wish: any): any
	return {
		wide = 1,
		long = 1,
		shape = "piece",
		name = wish.place,
		size = 22,
		most = 44,
		right = 0,
		up = 0,
		ahead = 40,
		turn = 0,
		solid = false,
		role = "end",
	}
end

function Plan.start(_place: any): { any }
	local list: { any } = {}
	ground(list, -40, 40, 0, -40, 40)
	return list
end

return Plan
