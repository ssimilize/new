--[[
	Moments of the Temple of the Winds. Everything follows the course clock (`since` = seconds until the flyer is there, negative
	before) and the beat. 22 studs around the way stay free.

		act 1 (0.22)  columns    pair after pair of columns shoots up out of the clouds, a gable closes the row
		act 2 (0.5)   game       three statues at a board; they cheat until the flyer is near: FREEZE!
		act 3 (0.74)  thunder    the dark cloud comes down beside the way: WHO DARES? It opens: a hamster. ME!
		home (0.5)    wreath     leaves of gold fly together to a winner's wreath, two ponies gallop along
]]

local God = require(script.Parent.God)
local Ponies = require(script.Parent.Ponies)
local Statues = require(script.Parent.Statues)

type Any = any

local TAU = 2 * math.pi
local C, A = CFrame.new, CFrame.Angles

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local GOLD, STORM = Color3.fromRGB(255, 194, 46), Color3.fromRGB(122, 108, 255)

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Up to its place, a little too far, and back.
local function spring(x: number): number
	x = math.clamp(x, 0, 1)
	return 1 - (1 - x) ^ 3 * math.cos(x * 5)
end

-- The side of the way that looks away from the tower: there is more room.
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

-- ─── Act 1 ──────────────────────────────────────────────────────────────────────────

-- Pale columns before a blue sky: a fifth pair, or closer ones, and the picture flashes more than three times a second.
local PAIRS, STEP = 4, 56
local columns = {
	name = "columns",
	at = 0.22,
	build = function(place: Any, _: Any, at: Any)
		for index = 0, PAIRS - 1 do
			place:Clear((at.cframe * C(0, -10, (index - 1.5) * -STEP)).Position, 80)
		end
		at.data.pillars = {}
		for index = 1, PAIRS do
			for side = -1, 1, 2 do
				table.insert(at.data.pillars, {
					index = index,
					side = side,
					thing = place:Put("temple/pillar", at.cframe, { scale = 1, shadow = false }),
					foot = place:Put("temple/puff", at.cframe, { scale = 1.9, shadow = false }),
				})
			end
		end
		at.data.gable = place:Put("temple/gable", at.cframe, { shadow = false })
		-- A wind with full cheeks blows at whoever comes.
		local inner = -outer(at.cframe)
		local spot = at.cframe * C(inner * 92, -58, -104) * A(0, -inner * 0.45, inner * 0.1)
		place:Clear(spot.Position, 60)
		place:Put("temple/wind", spot, {
			scale = 2,
			shadow = false,
			live = { bob = 4, breathe = 0.05, period = 2, far = 500 },
		})
	end,
	step = function(place: Any, at: Any, since: number)
		if since > 4 or since < -8 then
			return
		end
		for index = 1, PAIRS do
			if once(at, "rise" .. index, since, -1.25 + index * 0.2) then
				place.Stage.Sound:Note(index - 1, { volume = 0.55, grid = 0.25 })
			end
		end
		for _, one in at.data.pillars do
			local up = spring((since + 1.4 - one.index * 0.2) / 0.45)
			local stand = (
				at.cframe
				* C(one.side * 46, -62 - 110 * (1 - up), (2.5 - one.index) * STEP)
				* A(0, 0, one.side * -0.02)
			)
			one.thing:PivotTo(stand)
			one.foot:PivotTo(stand * C(0, 5, 0)) -- it stands on its own cloud
		end
		-- The gable comes from above and sits down on the last pair.
		local down = spring((since + 0.75) / 0.5)
		at.data.gable:PivotTo(at.cframe * C(0, 28 + 120 * (1 - down), (2.5 - PAIRS) * STEP))
		if once(at, "sits", since, -0.5) then
			place.Stage.Sound:Play("thud", { at = at.cframe.Position, volume = 0.5 })
		end
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

local function turn(x: number, y: number, z: number): CFrame
	return A(math.rad(x), math.rad(y), math.rad(z))
end

-- Where they sit, and how each of them is caught.
local PLAYERS = {
	{ kind = "cat", angle = -68, left = turn(0, 0, -16), right = turn(-86, 0, -14), lean = 9 }, -- a paw over the board
	{ kind = "bear", angle = 0, left = turn(-155, 0, -26), right = turn(-155, 0, 26), lean = 0 }, -- "it was not me"
	{ kind = "bunny", angle = 68, left = turn(-30, 0, 60), right = turn(-168, 0, -26), lean = -7 }, -- a piece behind the ear
}
local FROZEN = -0.7
local game_ = {
	name = "game",
	at = 0.5,
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 100)
		-- Under the way and turned like it: who climbs looks right into their faces.
		local home = at.cframe * C(0, -66, -42)
		at.data.home = home
		place:Clear(home.Position, 70)
		place:Put("temple/board", home, { scale = 2.3, shadow = false })
		-- The temple they should be guarding: large, on the inner side, its front to the flyer.
		local inner = -outer(at.cframe)
		local temple = at.cframe * C(inner * 186, -122, -176) * A(0, -inner * 0.5, 0)
		for _, z in { -70, 0, 70 } do
			place:Clear((temple * C(0, 40, z)).Position, 100)
		end
		place:Put("temple/long", temple, { scale = 1.6, shadow = false })
		at.data.statues = {}
		for index, row in PLAYERS do
			at.data.statues[index] = Statues.New(place, row.kind, home, 3)
		end
		at.data.loot = place:Put("temple/star", home, { scale = 2.6, shadow = false })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		if once(at, "freeze", since, FROZEN) then
			-- Below them: above stands the name of the world.
			shout(place, at.data.home * C(0, -34, 40), "FREEZE!", GOLD, 1.3, 0.55)
			place.Stage.Sound:Play("clunk", { at = at.cframe.Position, volume = 0.7 })
		end
		local caught = since > FROZEN and since < 0.8
		local eye = place:Eye()
		for index, statue in at.data.statues do
			local row = PLAYERS[index]
			local a = math.rad(row.angle)
			local seat = at.data.home * C(math.sin(a) * 37, 0, -math.cos(a) * 30 + 6) * A(0, -a * 0.55, 0)
			if caught then
				Statues.Pose(statue, seat * turn(0, 0, row.lean), row.left, row.right, eye)
			else
				-- Wild: arms everywhere, everybody grabs at once.
				local swing = math.sin(beat * TAU + index * 2)
				local other = math.cos(beat * TAU * 0.75 + index)
				Statues.Pose(
					statue,
					seat * C(0, math.abs(swing) * 4, 0) * A(0.12 * other, 0.35 * swing, 0.16 * other),
					turn(-80 + 70 * swing, 0, -20),
					turn(-80 - 70 * other, 0, 20),
					nil
				)
			end
		end
		-- The star they fight about: it flies from one to the other, and hangs over the board when all are of stone.
		local t = beat * 0.75
		local from, to = math.floor(t) % 3 + 1, (math.floor(t) + 1) % 3 + 1
		local a, b = math.rad(PLAYERS[from].angle), math.rad(PLAYERS[to].angle)
		local share = t % 1
		local x = math.sin(a) * 24 * (1 - share) + math.sin(b) * 24 * share
		at.data.loot:PivotTo(
			at.data.home
				* (if caught then C(0, 27, 0) else C(x, 34 + 14 * math.sin(share * math.pi), 2))
				* A(0, 0, if caught then 0.3 else t * TAU)
		)
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local thunder = {
	name = "thunder",
	at = 0.74,
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 100)
		at.data.side = outer(at.cframe)
		at.data.there = at.cframe * C(at.data.side * 96, -4, -112)
		-- Nothing large may stand before him, from far or from near.
		for _, p in { { 100, 0, -120 }, { 150, -40, 0 }, { 190, -60, -120 }, { 110, -60, 60 } } do
			place:Clear((at.cframe * C(at.data.side * p[1], p[2], p[3])).Position, 150)
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if since > 4 or since < -8 then
			return
		end
		local side, there = at.data.side, at.data.there
		if once(at, "roar", since, -1.05) then
			shout(place, there * C(-side * 10, 74, 40), "WHO DARES?", STORM, 1.5, 0.55)
			place.Stage.Sound:Play("thunder", { at = there.Position, volume = 0.6 })
		end
		if once(at, "me", since, -0.36) then
			shout(place, there * C(-side * 26, 40, 30), "ME!", GOLD, 0.9, 0.9)
			place.Stage.Sound:Play("squeak", { at = there.Position, volume = 0.9 })
		end
		local share = soft((since + 2.7) / 0.8) * (1 - soft((since - 0.45) / 1.1))
		if share > 0 then
			local open = soft((since + 0.56) / 0.26) * (1 - soft((since - 1.2) / 0.4))
			local face = there * A(0, -side * 0.25, 0)
			God.Lend(place, {
				at = face,
				share = share,
				open = open,
				sunk = open * math.clamp(since + 0.4, 0, 1) * 420,
				god = if open > 0 then face * C(-side * 14, -34, 26) else nil,
			})
		end
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

local LEAVES, WIDE = 24, 84
local wreath = {
	name = "wreath",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		place:Clear(at.cframe.Position, 120)
		-- No far temple hangs beside the lens on the last stretch.
		for t = 0.25, 1.25, 0.25 do
			local here = way:Down(at.t + t)
			place:Clear((here * C(outer(here) * 150, 0, -20)).Position, 105)
		end
		at.data.leaves = {}
		for index = 1, LEAVES do
			at.data.leaves[index] = place:Put("temple/leaf", at.cframe, { scale = 1.15, shadow = false })
		end
		at.data.ponies = {}
		for side = -1, 1, 2 do
			table.insert(at.data.ponies, { side = side, pony = Ponies.New(place, 2.6) })
			for ahead = -160, 160, 80 do
				place:Clear((at.cframe * C(side * 78, -10, -ahead)).Position, 62)
			end
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		if once(at, "title", since, -0.95) then
			shout(place, at.cframe * C(0, 84, 0), "CHAMPION!", GOLD)
			place.Stage.Sound:Play("fanfare", { at = at.cframe.Position, volume = 0.7 })
		end
		if once(at, "through", since, 0) then
			place.Stage.Sound:Play("cheer", { at = at.cframe.Position, volume = 0.8 })
		end
		for index, thing in at.data.leaves do
			-- Two rows that climb from the foot to the top, open there like the wreath of a winner.
			local side = if index % 2 == 0 then 1 else -1
			local step = (index - 1) // 4
			local inner = (index - 1) % 4 >= 2
			local a = -math.pi / 2 + side * (0.2 + step / (LEAVES / 4) * 2.75)
			local form = soft((since + 2 - step * 0.09) / 0.55)
			local r = WIDE + (1 - form) * 90
			-- Along the ring, spread to both sides of it.
			local along = a + (if side > 0 then 0 else math.pi) + (if inner then 0.62 else -0.62) * side
			thing:PivotTo(
				at.cframe
					* A(0, 0, (1 - form) * 2.2 * side + math.sin(beat * math.pi) * 0.02)
					* C(math.cos(a) * r, math.sin(a) * r, (1 - form) * -60 + (if inner then 3 else 0))
					* A(0, 0, along)
			)
		end
		local t = math.clamp(since, -2.2, 1.6)
		local here = at.data.way:Down(at.t + t)
		local come = soft((since + 2.2) / 0.7) * (1 - soft((since - 0.7) / 0.9))
		for _, one in at.data.ponies do
			-- Beside the flyer and a little ahead, they look where the way goes.
			Ponies.Step(
				one.pony,
				here * C(one.side * (78 + 160 * (1 - come)), 6, -62) * A(0, math.pi + one.side * 0.12, 0),
				beat + one.side * 0.2
			)
		end
	end,
}

Moments.List = { columns, game_, thunder, wreath }

return Moments
