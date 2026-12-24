--[[
	Moments of the Lost Halls. Everything follows the course clock (`since` = seconds until the flyer is there, negative
	before) and the beat. 22 studs around the way stay free.

		act 1 (0.22)  doors      three doors in the air, one behind the other; each opens just before one flies through
		act 2 (0.47)  shadow     a wall, and on it the shadow of something with claws grows: WHO'S THERE?
		act 3 (0.7)   sock       the next corner, the same shadow, and out leans who throws it: a shy sock. ...HI?
		home (0.5)    pair       two socks lean together over the way: MY PAIR!
]]

type Any = any

local C, A = CFrame.new, CFrame.Angles

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local CREAM = Color3.fromRGB(255, 246, 218)
local AWAY = C(0, 0, 40000) -- where things wait that nobody may see yet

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

-- A fourth door, or closer ones, and the pale frames flash more than three times a second.
local DOORS, STEP = 3, 84
local LEAVES = { "water", "red", "water" }
local doors = {
	name = "doors",
	at = 0.22,
	build = function(place: Any, _: Any, at: Any)
		at.data.doors = {}
		for index = 1, DOORS do
			local frame = at.cframe * C(0, 0, ((DOORS + 1) / 2 - index) * STEP)
			place:Clear(frame.Position, 80)
			place:Put("halls/frame", frame, { shadow = false })
			local one = { frame = frame, leaves = {} }
			for side = -1, 1, 2 do
				one.leaves[side] = place:Put("halls/leaf_" .. LEAVES[index], frame, { shadow = false })
			end
			at.data.doors[index] = one
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if since > 4 or since < -8 then
			return
		end
		for index, one in at.data.doors do
			local when = -1.25 + index * 0.27
			if once(at, "open" .. index, since, when) then
				place.Stage.Sound:Note(index - 1, { volume = 0.55, grid = 0.25 })
				place.Stage.Sound:Play("creak", { at = one.frame.Position, volume = 0.35 })
			end
			-- Away from whoever comes, a little too far, and back.
			local open = spring((since - when) / 0.4) * 2.5
			for side, leaf in one.leaves do
				leaf:PivotTo(
					one.frame * C(side * 40, -4, 0) * A(0, (if side < 0 then 0 else math.pi) - side * open, 0)
				)
			end
		end
	end,
}

-- ─── Act 2 and 3: the wall, the shadow on it, and who throws it ─────────────────────

local SIZES = { 0.45, 0.8, 1.2 } -- a shadow grows in three jumps, as in a flicker book
local function wall(place: Any, at: Any, cframe: CFrame, scale: number)
	at.data.wall, at.data.scale = cframe, scale
	place:Put("halls/corner", cframe, { scale = scale, shadow = false })
	at.data.shadows = {}
	for index, size in SIZES do
		at.data.shadows[index] = place:Put("halls/shadow", AWAY, { scale = size * scale, shadow = false })
	end
end
local function cast(at: Any, stage: number, beat: number)
	for index, thing in at.data.shadows do
		if index > #SIZES then
			break
		end
		thing:PivotTo(
			if index == stage
				then at.data.wall * C(0, -57 * at.data.scale, 6.4 * at.data.scale) * A(
					0,
					0,
					math.sin(beat * math.pi) * 0.05
				)
				else AWAY
		)
	end
end

local shadow = {
	name = "shadow",
	at = 0.47,
	build = function(place: Any, _: Any, at: Any)
		local side = outer(at.cframe)
		at.data.side = side
		local there = at.cframe * C(side * 122, -4, -108) * A(0, -side * 0.55, 0)
		place:Clear(there.Position, 110)
		place:Clear((at.cframe * C(side * 70, -10, 0)).Position, 90)
		wall(place, at, there, 1.25)
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		cast(at, if since < -1.15 then 1 elseif since < -0.9 then 2 else 3, beat)
		if once(at, "who", since, -0.6) then
			-- Below it: above stands the name of the world.
			shout(place, at.data.wall * C(-at.data.side * 20, -96, 40), "WHO'S THERE?", CREAM, 1.3, 0.6)
			place.Stage.Sound:Play("thud", { at = at.cframe.Position, volume = 0.7 })
		end
	end,
}

local BIG, HUGE = 4.7, 6.4 -- socks of a hundred studs and more
local sock = {
	name = "sock",
	at = 0.7,
	build = function(place: Any, _: Any, at: Any)
		local side = outer(at.cframe)
		at.data.side = side
		local there = at.cframe * C(side * 142, -14, -140) * A(0, -side * 0.45, 0)
		for _, p in { { 142, -14, -140 }, { 90, -20, -80 }, { 100, -50, 0 } } do
			place:Clear((at.cframe * C(side * p[1], p[2], p[3])).Position, 130)
		end
		wall(place, at, there, 1.35)
		at.data.mild = place:Put(if side > 0 then "halls/mild_right" else "halls/mild_left", AWAY, {
			scale = HUGE * 0.74,
			shadow = false,
		})
		at.data.sock = place:Put(if side > 0 then "halls/sock_right" else "halls/sock_left", AWAY, {
			scale = HUGE,
			shadow = false,
		})
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		-- The moment it has been seen, the monster on the wall shrinks to what it always was.
		local known = since > -0.4
		cast(at, if known then 0 elseif since > -0.5 then 1 elseif since > -0.6 then 2 else 3, beat)
		at.data.mild:PivotTo(
			if known
				then at.data.wall * C(-at.data.side * 6, -74, 8.8) * A(0, 0, math.sin(beat * math.pi) * 0.05)
				else AWAY
		)
		-- Out from behind the edge of the wall that is next to the way, bent, as somebody who asks whether he may.
		local side, out = at.data.side, spring((since + 0.95) / 0.5)
		at.data.sock:PivotTo(
			at.data.wall
				* C(-side * (12 + 34 * out), -84 + math.abs(math.sin(beat * math.pi)) * 2, -20 + 50 * out)
				* A(0, side * 0.12, side * (0.2 * out + math.sin(beat * math.pi) * 0.03))
		)
		if once(at, "hi", since, -0.55) then
			shout(place, at.data.wall * C(-side * 60, -52, 86), "...HI?", CREAM, 1.3, 0.95)
			place.Stage.Sound:Play("squeak", { at = at.data.wall.Position, volume = 0.9 })
		end
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

local HEARTS = 7
local pair = {
	name = "pair",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		place:Clear(at.cframe.Position, 130)
		-- Nothing far hangs beside the lens on the last stretch.
		for t = 0.25, 1.25, 0.25 do
			local here = way:Down(at.t + t)
			place:Clear((here * C(outer(here) * 150, 0, -20)).Position, 105)
		end
		at.data.socks = {}
		for side = -1, 1, 2 do
			place:Clear((at.cframe * C(side * 90, -20, 0)).Position, 90)
			at.data.socks[side] =
				place:Put(if side > 0 then "halls/glad_right" else "halls/glad_left", at.cframe, {
					scale = BIG,
					shadow = false,
				})
		end
		at.data.hearts = {}
		for index = 1, HEARTS do
			at.data.hearts[index] =
				place:Put("halls/heart", AWAY, { scale = 1.5 + index % 3 * 0.6, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		-- They run up to each other, and lean their heads together.
		local come, lean = soft((since + 2.1) / 0.9), spring((since + 1.25) / 0.6)
		for side, thing in at.data.socks do
			thing:PivotTo(
				at.cframe
					* C(side * (84 + 130 * (1 - come)), -27 + math.abs(math.sin(beat * math.pi)) * 2, 0)
					* A(0, 0, side * (0.1 + 0.64 * lean + math.sin(beat * math.pi) * 0.015))
			)
		end
		if once(at, "title", since, -0.95) then
			shout(place, at.cframe * C(0, 126, 0), "MY PAIR!", CREAM)
			place.Stage.Sound:Play("heart", { at = at.cframe.Position, volume = 0.8 })
		end
		if once(at, "through", since, 0) then
			place.Stage.Sound:Play("cheer", { at = at.cframe.Position, volume = 0.8 })
		end
		for index, thing in at.data.hearts do
			local up = since + 0.95 - index * 0.06
			local x = (index - (HEARTS + 1) / 2) * 15
			thing:PivotTo(
				if up <= 0
					then AWAY
					else at.cframe * C(
						x * (0.4 + 0.6 * spring(up / 0.5)),
						62 + 34 * spring(up / 0.7) - math.abs(x) * 0.45,
						12
					) * A(0, math.sin(beat * math.pi + index) * 0.4, -x * 0.006)
			)
		end
	end,
}

Moments.List = { doors, shadow, sock, pair }

return Moments
