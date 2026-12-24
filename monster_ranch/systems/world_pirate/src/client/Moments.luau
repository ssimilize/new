--[[
	Moments of the Pirate Sky. Everything follows the course clock (`since` = seconds until the flyer is there, negative before) and the
	beat. 22 studs around the way stay free.

		act 1 (0.24)  pillows   two ships fire at each other, right across the way: PILLOW FIGHT! It snows feathers
		act 2 (0.5)   spout     the way goes up through a waterspout. In it, round and round, sharks in swimming rings: WE CAN'T SWIM!
		              and a capybara in his tub whom nothing can disturb
		act 3 (0.78)  hug       arms as thick as trees come from everywhere and close round the flyer. An eye opens. HUG!
		home (0.5)    treasure  the treasure chest has had enough and runs; captain and sailor row after it: COME BACK, TREASURE!
]]

local Kraken = require(script.Parent.Kraken)

type Any = any

local TAU = 2 * math.pi
local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, 0, 40000)

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local GOLD, AQUA = Color3.fromRGB(255, 208, 74), Color3.fromRGB(120, 240, 236)

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Up to its place, a little too far, and back.
local function spring(x: number): number
	x = math.clamp(x, 0, 1)
	return 1 - (1 - x) ^ 3 * math.cos(x * 5)
end

-- The side of the way that looks away from the kraken.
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

local PILLOWS, FEATHERS = 12, 18
local pillows = {
	name = "pillows",
	at = 0.24,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		local here = stage(way, at.t - 0.42, at)
		at.data.ships, at.data.crew = {}, {}
		for side = -1, 1, 2 do
			local spot = here * C(side * 116, 74, -170)
			place:Clear(spot.Position, 150)
			-- Their broadsides to each other, and a little to whoever comes.
			local ship = spot * A(0, side * 0.62 + (if side > 0 then math.pi else 0), 0) * A(0, 0, side * 0.1)
			at.data.ships[side] = ship
			place:Put(
				"pirate/ship",
				ship,
				{ scale = 1.05, shadow = false, live = { bob = 4, sway = 3, period = 4, far = 1200 } }
			)
			at.data.crew[side] =
				place:Put("pirate/sailor", AWAY, { scale = 1.5, shadow = false, stay = true })
		end
		at.data.pillows, at.data.feathers = {}, {}
		for index = 1, PILLOWS do
			at.data.pillows[index] =
				place:Put("pirate/pillow", AWAY, { scale = 1.8, shadow = false, stay = true })
		end
		for index = 1, FEATHERS do
			at.data.feathers[index] = place:Put(
				"pirate/feather",
				AWAY,
				{ scale = 1.5 + index % 3 * 0.4, shadow = false, stay = true }
			)
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data, way = at.data, at.data.way
		if once(at, "fire", since, -0.62) then
			shout(place, way:Up(at.t - 0.1) * C(0, -36, -20), "PILLOW FIGHT!", GOLD, 1.2, 0.62)
			place.Stage.Sound:Play("thud", { at = data.ships[1].Position, volume = 0.7 })
			place.Stage.Sound:Play("pop", { at = data.ships[-1].Position, volume = 0.7 })
		end
		for side = -1, 1, 2 do
			local jump = 5 * math.abs(math.sin(beat * TAU + side))
			data.crew[side]:PivotTo(data.ships[side] * C(0, 8 + jump, 0) * A(0, -side * math.pi / 2, 0))
		end
		-- A pillow crosses the way where the flyer will be in half a second.
		for index, pillow in data.pillows do
			local side = if index % 2 == 0 then 1 else -1
			local fired = -0.86 + index * 0.075
			local u = (since - fired) / 0.62
			if u > 0 and u < 1 then
				local from = (data.ships[side] * C(-side * 20, 2, (index % 3 - 1) * 14)).Position
				local to = (data.ships[-side] * C(side * 20, 6, (index % 4 - 2) * 9)).Position
				local through = way:Up(at.t + fired + 0.84) * C(0, (index % 3 - 1) * 34, 0)
				-- A curve through three points.
				local spot = from * ((1 - u) * (1 - 2 * u))
					+ through.Position * (4 * u * (1 - u))
					+ to * (u * (2 * u - 1))
				pillow:PivotTo(toward(spot, place:Eye()) * A(0, 0, (u * 5 + index) * -side))
			else
				pillow:PivotTo(AWAY)
			end
		end
		for index, feather in data.feathers do
			local t = at.t - 0.24 + index * 0.04
			local a = index * 2.4 + since * 1.6
			if since > -0.4 and since < 1.2 then
				local wide = 42 + index % 4 * 8
				feather:PivotTo(
					way:Up(t)
						* C(math.cos(a) * wide, math.sin(a) * wide - 8 * (since + 0.2), 0)
						* A(since * 3 + index, a, 0.5 * math.sin(since * 6 + index))
				)
			else
				feather:PivotTo(AWAY)
			end
		end
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

local ROUND = { "shark", "shark", "shark", "bather", "shark", "shark" }
local spout = {
	name = "spout",
	at = 0.5,
	build = function(place: Any, way: Any, at: Any)
		at.data.way, at.data.water, at.data.who = way, {}, {}
		for t = -0.4, 0.4, 0.2 do
			place:Clear(way:Up(at.t + t).Position, 100)
		end
		for index = 1, 3 do -- it ends below the kraken: nothing before his face
			local spot = way:Up(at.t + (index - 2.5) * 0.36)
			at.data.water[index] = {
				at = spot * A(-math.pi / 2, 0, 0),
				thing = place:Put(
					"pirate/spout",
					spot,
					{ scale = 0.94 + index * 0.06, shadow = false, stay = true }
				),
			}
		end
		for index, name in ROUND do
			at.data.who[index] = place:Put(
				"pirate/" .. name,
				AWAY,
				{ scale = if name == "bather" then 1.6 else 1.45, shadow = false, stay = true }
			)
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data = at.data
		-- It turns all the time, and faster for whoever is in it.
		for index, one in data.water do
			one.thing:PivotTo(one.at * A(0, -beat * 1.1 + index * 0.9, 0))
		end
		if once(at, "swim", since, -0.66) then
			shout(place, data.way:Up(at.t - 0.12) * C(0, -34, -20), "WE CAN'T SWIM!", AQUA, 1.2, 0.7)
			place.Stage.Sound:Play("splash", { at = at.cframe.Position, volume = 0.8 })
		end
		local eye = place:Eye()
		for index, who in data.who do
			local a = index / #ROUND * TAU - since * 2.6
			local t = at.t - 0.12 + index % 3 * 0.12
			local spot = (data.way:Up(t) * C(math.cos(a) * 47, math.sin(a) * 47, 0)).Position
			local calm = ROUND[index] == "bather"
			who:PivotTo(
				toward(spot, eye)
					* C(0, -12, 0)
					* A(
						0,
						0,
						if calm
							then 0.06 * math.sin(beat * math.pi)
							else 0.5 * math.sin(beat * TAU * 1.5 + index)
					)
			)
		end
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local LOOPS = { 0.35, 1.5, 2.7, 3.9 } -- angles round the way, from the kraken's side on
local hug = {
	name = "hug",
	at = 0.78,
	build = function(place: Any, way: Any, at: Any)
		local side = outer(at.cframe)
		at.data.way, at.data.side = way, side
		local here = stage(way, at.t - 0.42, at)
		local middle = way:Up(at.t).Position
		at.data.middle, at.data.here = middle, here
		local spot = middle + here:VectorToWorldSpace(Vector3.new(side * 92, 46, -100)) -- ahead: one sees his face till the end
		at.data.spot = spot
		for _, dy in { -120, -40, 50, 120 } do
			place:Clear(spot + Vector3.new(0, dy, 0), 130)
		end
		place:Clear(middle, 120)
		place:Clear(middle - here:VectorToWorldSpace(Vector3.new(side * 80, 0, 0)), 90)
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data, side = at.data, at.data.side
		local share = soft((since + 1.95) / 0.35) * (1 - soft((since - 0.75) / 0.8))
		if share <= 0 then
			return
		end
		local eye = place:Eye()
		local rise = spring((since + 1.15) / 0.5)
		-- From outside and from above, long before anybody is there: out of the depth he came right through the picture.
		local spot = data.spot
			+ data.here:VectorToWorldSpace(
				Vector3.new(side * 170 * (1 - rise), 70 * (1 - rise), -40 * (1 - rise))
			)
			+ Vector3.new(0, 3 * math.sin(beat * math.pi), 0)
		local face = toward(spot, Vector3.new(eye.X, spot.Y - 24, eye.Z))
		local close = soft((since + 0.6) / 0.4)
		local happy = since > -0.4
		-- Four arms round the way, from both sides, one behind the other.
		local arms = {}
		for index = 1, 4 do
			local ring = data.way:Up(at.t + (index - 3.3) * 0.075)
			local turn = if index % 2 == 0 then 1 else -1
			local wide = 150 - 100 * close + 3 * math.sin(beat * TAU + index)
			local points = { spot }
			for k, angle in LOOPS do
				local gone = angle * turn * (0.45 + 0.55 * close)
				local a = if side > 0 then gone else math.pi - gone
				points[k + 1] = (ring * C(math.cos(a) * wide, math.sin(a) * wide, 0)).Position
			end
			arms[({ 1, 2, 7, 8 })[index]] = { points = points, inner = ring.Position }
		end
		Kraken.Lend(place, {
			body = face * A(0.34, 0, side * 0.06), -- he bends over to whoever comes from below
			look = if happy then "happy" else "big",
			mouth = if happy then "open" else "smile",
			squash = 1 + (if happy then 0.07 * math.sin(beat * TAU * 2) else 0),
			arms = arms,
			share = share,
		})
		if once(at, "up", since, -1) then
			place.Stage.Sound:Play("creak", { at = spot, volume = 0.7 })
		end
		if once(at, "hug", since, -0.42) then
			shout(place, data.here * C(-side * 50, 128, -110), "HUG!", AQUA, 1.9, 0.9)
			place.Stage.Sound:Play("squeak", { at = spot, volume = 0.8 })
			place.Stage.Sound:Play("heart", { at = spot, volume = 0.7 })
		end
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

local treasure = {
	name = "treasure",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		local side = outer(at.cframe)
		at.data.side = side
		for t = -1.2, 1.4, 0.2 do
			place:Clear((way:Down(at.t + t) * C(side * 70, 0, -80)).Position, 100)
		end
		at.data.chest = place:Put("pirate/chest", AWAY, { scale = 2.2, shadow = false, stay = true })
		at.data.boat = place:Put("pirate/boat", AWAY, { scale = 2.4, shadow = false, stay = true })
		at.data.captain = place:Put("pirate/captain", AWAY, { scale = 1.7, shadow = false, stay = true })
		at.data.sailor = place:Put("pirate/sailor", AWAY, { scale = 1.7, shadow = false, stay = true })
		at.data.coins = {}
		for index = 1, 8 do
			at.data.coins[index] =
				place:Put("pirate/cell", AWAY, { scale = 1.4, shadow = false, stay = true })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		local data, side = at.data, at.data.side
		local shown = since > -2.1 and since < 1.7
		if not shown then
			for _, one in { data.chest, data.boat, data.captain, data.sailor } do
				one:PivotTo(AWAY)
			end
			for _, coin in data.coins do
				coin:PivotTo(AWAY)
			end
			return
		end
		local here = data.way:Down(at.t + math.clamp(since, -2.4, 1.8))
		if once(at, "back", since, -0.75) then
			shout(place, here * C(side * 20, 62, -130), "COME BACK, TREASURE!", GOLD, 1.1, 1.1)
			place.Stage.Sound:Play("whoosh", { at = here.Position, volume = 0.6 })
		end
		local ahead = 330 * (1 - soft((since + 2) / 1.2)) - 260 * soft((since - 0.7) / 0.9)
		-- It runs with large steps, its face back to them who come after it.
		local step = beat * TAU * 2
		local chest = here
			* C(side * 62, 12 + 7 * math.abs(math.sin(step / 2)), -128 + ahead)
			* A(0, side * 0.5, 0.2 * math.sin(step / 2))
		data.chest:PivotTo(chest)
		for index, coin in data.coins do
			local u = (index / 8 + beat * 0.5) % 1
			coin:PivotTo(
				chest
					* C(6 * math.sin(index * 2.1), 32 + 26 * u - 40 * u * u, 10 + 66 * u)
					* A(u * 6, index, 0)
			)
		end
		local boat = here
			* C(side * 66, -26 + 4 * math.sin(beat * math.pi), -46 + ahead)
			* A(0, math.pi - side * 0.4, 0)
			* A(0.12 * math.sin(beat * TAU), 0, 0)
		data.boat:PivotTo(boat)
		data.captain:PivotTo(boat * C(0, 5, 14) * A(0, math.pi + side * 0.5, 0.1 * math.sin(beat * TAU)))
		data.sailor:PivotTo(boat * C(0, 5, -12) * A(-0.2 * math.sin(beat * TAU), math.pi + side * 0.5, 0))
	end,
}

Moments.List = { pillows, spout, hug, treasure }

return Moments
