--[[
	Moments of the Toy Room. Everything follows the course clock (`since` = seconds until the flyer is there, negative before) and the
	beat. 22 studs around the way stay free.

		act 1 (0.24)  train     a wooden train loops the loop around the way: CHOO CHOO! It wakes the kitten
		act 2 (0.5)   book      a picture book falls open, a sea stands up in it, and over its edge two huge eyes look: ONCE UPON A TIME...
		act 3 (0.77)  boop      she has grown all the way up here; her pupils get wide, her paw comes: BOOP!
		home (0.5)    hush      she sleeps again. Teddy and robot fly along on paper planes, a paw before their mouths: SHHH!
]]

local Kitten = require(script.Parent.Kitten)
local Riders = require(script.Parent.Riders)

type Any = any

local TAU = 2 * math.pi
local C, A, rad = CFrame.new, CFrame.Angles, math.rad
local AWAY = C(0, 0, 40000)

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local GOLD, RED, CREAM =
	Color3.fromRGB(255, 206, 58), Color3.fromRGB(255, 104, 84), Color3.fromRGB(255, 243, 218)
local SUNNY, MINT = Color3.fromRGB(255, 226, 128), Color3.fromRGB(150, 236, 210) -- the paper of the two gliders

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Up to its place, a little too far, and back.
local function spring(x: number): number
	x = math.clamp(x, 0, 1)
	return 1 - (1 - x) ^ 3 * math.cos(x * 5)
end

-- The side of the way that looks away from the kitten.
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

-- At `spot`, its front (+z) to `goal`.
local function toward(spot: Vector3, goal: Vector3): CFrame
	return CFrame.lookAt(spot, spot * 2 - goal)
end

-- Where the flyer is at second `t` of the climb, upright, the way ahead to -z. The camera looks up steeply: what shall stand
-- before the free wall, under the floor of the next world, hangs 25 to 40 degrees over this.
local function stage(way: Any, t: number, at: Any): CFrame
	local ahead = at.cframe.LookVector * Vector3.new(1, 0, 1)
	local spot = way:Up(t).Position
	return CFrame.lookAt(spot, spot + ahead)
end

-- ─── Act 1 ──────────────────────────────────────────────────────────────────────────

local RAILS, LOOP, GAUGE = 18, 76, 1.3
local CARS = {
	{ gap = 0 },
	{ gap = 27, rider = "teddy" },
	{ gap = 50, rider = "robot" },
	{ gap = 73, rider = "teddy" },
}
local train = {
	name = "train",
	at = 0.24,
	build = function(place: Any, way: Any, at: Any)
		place:Clear(at.cframe.Position, 120)
		-- The loop looks at the camera, which looks up at 45 degrees.
		at.data.loop = stage(way, at.t, at) * A(rad(46), 0, 0)
		for i = 1, RAILS do
			local a = i / RAILS * TAU
			-- Its upper side to the middle of the loop.
			local spot = at.data.loop * A(0, 0, a) * C(0, -LOOP, 0) * A(0, math.pi / 2, 0)
			place:Put("toys/rail", spot, { scale = LOOP * TAU / RAILS / 20, shadow = false })
		end
		at.data.cars = {}
		for index, car in CARS do
			at.data.cars[index] = {
				gap = car.gap * GAUGE / LOOP,
				thing = place:Put(
					if index == 1 then "toys/engine" else "toys/wagon",
					AWAY,
					{ scale = GAUGE, shadow = false }
				),
				rider = if car.rider then Riders.New(place, car.rider, GAUGE * 0.8) else nil,
			}
		end
		at.data.smoke = {}
		for index = 1, 4 do
			at.data.smoke[index] =
				place:Put("toys/puff", AWAY, { scale = 0.6 + index * 0.25, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		if once(at, "choo", since, -0.62) then
			shout(place, at.data.loop * C(0, -34, 14), "CHOO CHOO!", GOLD, 1.3, 0.6)
			place.Stage.Sound:Note(3, { volume = 0.5 })
			place.Stage.Sound:Note(5, { volume = 0.5 })
		end
		-- It wakes her.
		Kitten.Wake(place, since > -0.6)
		-- One round in a second and a half; when the flyer is there, the engine comes down on the outer side.
		local turn = since / 1.5 * TAU + math.pi * 0.62
		for index, car in at.data.cars do
			local a = turn - car.gap
			local spot = at.data.loop * A(0, 0, a) * C(0, -LOOP, 0) * A(0, math.pi / 2, 0)
			spot *= C(0, 0.7 * math.abs(math.sin(beat * TAU + index)), 0)
			car.thing:PivotTo(spot)
			if car.rider then
				Riders.Pose(car.rider, spot * C(0, 5 * GAUGE, 0), 24 + 30 * math.sin(beat * TAU + index))
			end
		end
		for index, puff in at.data.smoke do
			local a = turn + 0.12 - index * 0.2
			puff:PivotTo(
				at.data.loop
					* A(0, 0, a)
					* C(0, -LOOP + (23 + index) * GAUGE, -4 * index)
					* A(0, 0, beat + index)
			)
		end
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

local BOOK = 1.15
-- What stands up in it: name, where on the pages (x, z), how high, when (after it is open), what it does.
local SEA = {
	{ "pop_sun", 52, -44, 44, 0.02 },
	{ "pop_wave", 0, -30, 0, 0.05 },
	{ "pop_ship", -56, -12, 5, 0.1 },
	{ "pop_wave2", 8, 4, 0, 0.12 },
	{ "pop_whale", 6, 22, 12, 0.16 },
	{ "pop_wave", -6, 44, 0, 0.2 },
}
local book = {
	name = "book",
	at = 0.5,
	build = function(place: Any, way: Any, at: Any)
		local side = outer(at.cframe)
		at.data.side = side
		local here = stage(way, at.t - 0.45, at)
		at.data.here = here
		-- It stands open before the flyer, leaning back; the pages look at the camera from below their edge.
		at.data.book = here * C(side * 18, 98, -190) * A(rad(40), -side * 0.14, 0)
		for _, p in
			{ { 0, 90, -150 }, { 80, 90, -200 }, { -80, 90, -200 }, { 0, 180, -220 }, { 60, 40, -260 } }
		do
			place:Clear((here * C(side * p[1], p[2], p[3])).Position, 130)
		end
		at.data.left = place:Put("toys/book_left", AWAY, { scale = BOOK, shadow = false })
		at.data.right = place:Put("toys/book_right", AWAY, { scale = BOOK, shadow = false })
		at.data.sea = {}
		for index, one in SEA do
			at.data.sea[index] = place:Put("toys/" .. one[1], AWAY, { scale = BOOK, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		if once(at, "once", since, -0.72) then
			shout(
				place,
				at.data.here * C(at.data.side * 84, 200, -120), -- over the free wall: the book and her eyes stay free
				"ONCE UPON A TIME...",
				CREAM,
				1.05,
				0.8
			)
			place.Stage.Sound:Play("page", { at = at.data.book.Position, volume = 0.6 })
		end
		local open = soft((since + 1.25) / 0.5)
		-- Closed, both halves lie on each other; it opens like a gate.
		local spine = at.data.book
		at.data.left:PivotTo(spine * A(0, 0, -(1 - open) * 1.5))
		at.data.right:PivotTo(spine * A(0, 0, (1 - open) * 1.5))
		for index, one in SEA do
			local up = spring((since + 0.86 - one[5]) / 0.4)
			local thing = at.data.sea[index]
			if up <= 0.02 then
				thing:PivotTo(AWAY)
				continue
			end
			-- Cards rise out of the page like a tent, then rock on the water.
			local rock = math.sin(beat * math.pi + index) * 4
			local x = one[2] + (if one[1] == "pop_ship" then rock else rock * (index % 2 * 2 - 1) * 0.6)
			local jump = if one[1] == "pop_whale" then math.sin(beat * math.pi) * 5 else 0
			thing:PivotTo(
				spine
					* C(x * BOOK, (2 + one[4] + jump) * BOOK, one[3] * BOOK)
					* A(-(1 - up) * 1.45, 0, if one[1] == "pop_ship" then rock * 0.02 else 0)
			)
		end
		-- And behind it somebody else wants to hear the story.
		local peek = soft((since + 0.95) / 0.4) * (1 - soft((since - 0.35) / 0.4))
		if peek > 0 then
			local spot = (spine * C(-at.data.side * 18, 52 + 32 * spring((since + 0.8) / 0.5), -148)).Position
			-- Both paws on the edge of it.
			local function hold(x: number): CFrame
				return spine * C(-at.data.side * 18 + x, 13, -132) * A(rad(14), 0, 0)
			end
			Kitten.Lend(place, {
				head = toward(spot, place:Eye()) * A(0, 0, at.data.side * 0.1),
				share = peek,
				look = if since > -0.42 then "big" else "slit",
				left = hold(-58),
				right = hold(58),
				reach = peek,
			})
		end
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local boop = {
	name = "boop",
	at = 0.78,
	build = function(place: Any, way: Any, at: Any)
		local side = -outer(at.cframe) -- she comes from the middle of the room
		at.data.side = side
		local here = stage(way, at.t - 0.35, at)
		at.data.here, at.data.goal = here, way:Up(at.t).Position
		for _, p in
			{ { 60, 100, -160 }, { 120, 40, -140 }, { 0, 120, -200 }, { 140, 120, -120 }, { 60, 0, -60 } }
		do
			place:Clear((here * C(side * p[1], p[2], p[3])).Position, 110)
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if since > 4 or since < -8 then
			return
		end
		local side, here = at.data.side, at.data.here
		local share = soft((since + 1.05) / 0.45) * (1 - soft((since - 0.7) / 0.8))
		if share <= 0 then
			return
		end
		-- She gets longer while the flyer goes by, so that one sees her face when it happens.
		local rise = 74 * soft((since + 0.42) / 0.62)
		local spot = (here * C(side * 70, 128 + rise, -170)).Position
		-- The paw: lifted beside her head, held back, then all at once.
		local reach = soft((since + 0.72) / 0.3)
		local hit = soft((since + 0.2) / 0.16) * (1 - soft((since - 0.12) / 0.3))
		local far = 112 - 48 * hit
		local toes = at.data.goal
			+ here:VectorToWorldSpace(Vector3.new(side * far, 8 - 18 * hit, -26 - 14 * hit))
		-- Toes to the flyer, beans to the camera.
		local ahead = here:VectorToWorldSpace(Vector3.new(-side * 1, 0.1, 0.12)).Unit
		local beans = here:VectorToWorldSpace(Vector3.new(0, -0.5, 1))
		local up = -(beans - ahead * beans:Dot(ahead)).Unit
		local paw = CFrame.fromMatrix(toes, up:Cross(ahead), up, ahead)
		local lent: Any = {
			head = toward(spot, place:Eye()) * A(0, 0, -side * 0.14 * (1 - hit)),
			share = share,
			reach = reach * share,
			look = "big",
			meow = since > -0.5 and since < 0.4,
		}
		lent[if side > 0 then "right" else "left"] = paw
		Kitten.Lend(place, lent)
		if once(at, "boop", since, -0.1) then
			local touch = at.data.goal + here:VectorToWorldSpace(Vector3.new(side * 26, 0, -40))
			place.Stage.Fx:Burst("smack", touch, { size = 7, colour = GOLD })
			shout(place, C(touch) * here.Rotation * C(-side * 62, 34, -40), "BOOP!", RED, 1.7, 0.8)
			place.Stage.Sound:Play("squeak", { at = at.data.goal, volume = 0.8 })
		end
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

local hush = {
	name = "hush",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		at.data.side = outer(at.cframe)
		Kitten.Wake(place, false)
		for t = -1.2, 1.4, 0.2 do
			for side = -1, 1, 2 do
				place:Clear((way:Down(at.t + t) * C(side * 60, 0, -40)).Position, 90)
			end
		end
		at.data.zeds = {}
		for index = 1, 3 do
			at.data.zeds[index] =
				place:Put("toys/zed", AWAY, { scale = 1.3 + index * 0.5, shadow = false, stay = true })
		end
		at.data.crews = {}
		for index, kind in { "teddy", "robot" } do
			at.data.crews[index] = {
				side = if index == 1 then -1 else 1,
				plane = place:Put("toys/glider", AWAY, {
					scale = 3.6,
					shadow = false,
					stay = true,
					colour = if index == 1 then SUNNY else MINT,
				}),
				rider = Riders.New(place, kind, 2.6),
			}
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		Kitten.Wake(place, false)
		local t = math.clamp(since, -2.4, 1.8)
		local here = at.data.way:Down(at.t + t)
		if once(at, "hush", since, -0.75) then
			shout(place, here * C(0, 40, -110), "SHHH!", CREAM, 1.2, 1)
		end
		-- She sleeps, her face to the ceiling, and dreams aloud. That is why.
		Kitten.Lend(place, { up = soft((since + 2.2) / 0.6) * (1 - soft((since - 1) / 0.6)), look = "shut" })
		local eye, bed = place:Eye(), place.Data.kitten and place.Data.kitten.head
		for index, zed in at.data.zeds do
			local t = (beat / 4 + index / 3) % 1
			zed:PivotTo(
				if bed
						and since > -1.6
						and since < 1.4
					then toward(bed.Position + Vector3.new(0, 40 + 110 * t, 0), eye) * C(
						22 * math.sin(t * 5 + index),
						26 + 26 * t,
						0
					) * A(0, 0, 0.3 * math.sin(beat + index * 2))
					else AWAY
			)
		end
		for index, crew in at.data.crews do
			-- They come from behind, fly beside the flyer for a while, and stay back.
			local ahead = -74
				+ 220 * (1 - soft((since + 2 - index * 0.12) / 1.1))
				+ 240 * soft((since - 0.7) / 0.9)
			local bob = math.sin(beat * math.pi / 2 + index) * 3
			local plane = here
				* C(crew.side * (64 + 6 * math.sin(beat * math.pi / 2 + index * 2)), -8 + bob, ahead)
				* A(0, math.pi, 0)
				* A(0, 0, crew.side * (0.2 + 0.16 * math.cos(beat * math.pi / 2 + index * 2)))
			crew.plane:PivotTo(plane)
			-- He sits behind the mouse and turns round to the flyer.
			Riders.Pose(
				crew.rider,
				plane * C(0, 3, -22) * A(0, math.pi - crew.side * 0.5, 0),
				if since > -1.1 then "hush" else 40
			)
		end
	end,
}

Moments.List = { train, book, boop, hush }

return Moments
