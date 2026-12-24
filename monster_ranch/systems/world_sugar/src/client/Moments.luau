--[[
	Moments of the Sugar Kingdom. Everything follows the course clock (`since` = seconds until the flyer is there, negative before) and
	the beat. 22 studs around the way stay free.

		act 1 (0.24)  march     the guard marches over a rainbow of icing, all to the left, past a captain who points right: THE OTHER LEFT!
		act 2 (0.5)   king      the king rises before the flyer, very stern: BOW DOWN! And wobbles. And cannot help it: HIHIHI!
		              His cherry flies off, faster than anybody
		act 3 (0.78)  cherry    a cake as high as a house has no cherry and is close to tears. Then one falls from the sky: CHERRY ON TOP!
		home (0.5)    slide     chocolate falls beside the way, in it the guard in a boat of waffle: WHEEE!
]]

local King = require(script.Parent.King)

type Any = any

local TAU = 2 * math.pi
local C, A, rad = CFrame.new, CFrame.Angles, math.rad
local AWAY = C(0, 0, 40000)

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local GOLD, ROSE, CREAM =
	Color3.fromRGB(255, 214, 92), Color3.fromRGB(255, 120, 158), Color3.fromRGB(255, 246, 228)

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Up to its place, a little too far, and back.
local function spring(x: number): number
	x = math.clamp(x, 0, 1)
	return 1 - (1 - x) ^ 3 * math.cos(x * 5)
end

-- The side of the way that looks away from the king's tower.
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

local ARC, PIECES = 76, 22 -- radius of the hoop, and its pieces
local GUARDS, STEP = 9, 40 -- degrees from one to the next
local march = {
	name = "march",
	at = 0.24,
	build = function(place: Any, way: Any, at: Any)
		place:Clear(at.cframe.Position, 125)
		-- A whole rainbow, closed to a hoop, and they march inside of it. It looks at the camera, which looks up at 45 degrees.
		at.data.arc = stage(way, at.t, at) * A(rad(44), 0, 0)
		for i = 1, PIECES do
			local a = i / PIECES * TAU
			-- Its upper side to the middle, its length along the arc.
			place:Put(
				"sugar/rainbow",
				at.data.arc * A(0, 0, a) * C(ARC, 0, 0) * A(0, 0, math.pi / 2) * A(0, math.pi / 2, 0),
				{ scale = TAU * (ARC + 4) / PIECES / 20, shadow = false }
			)
		end
		at.data.guards = {}
		for index = 1, GUARDS do
			at.data.guards[index] =
				place:Put("sugar/guard", AWAY, { scale = 1.12, shadow = false, stay = true })
		end
		at.data.captain = place:Put("sugar/captain", AWAY, { scale = 2, shadow = false, stay = true })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local arc = at.data.arc
		if once(at, "left", since, -0.7) then
			shout(place, arc * C(0, -34, 0), "THE OTHER LEFT!", GOLD, 1.1, 0.62)
			place.Stage.Sound:Play("toggle", { at = arc.Position, volume = 0.6 })
		end
		-- Four steps a beat; with every step they rock to the other side.
		local pace = beat * TAU * 2
		for index, guard in at.data.guards do
			-- The last one goes the other way, of course.
			local wrong = index == GUARDS
			local degrees = index * STEP + since * (if wrong then -40 else 34) - 12
			local step = math.sin(pace + index * 0.4)
			guard:PivotTo(
				arc
					* A(0, 0, rad(degrees))
					* C(ARC - 2 - 2.4 * math.abs(step), 0, if wrong then 10 else 0)
					* A(0, 0, math.pi / 2)
					* A(0, if wrong then -0.6 else 0.6, 0.13 * step)
			)
		end
		-- He stands before them all and points the other way.
		local jump = math.abs(math.sin(beat * TAU))
		at.data.captain:PivotTo(
			arc
				* A(0, 0, rad(148))
				* C(ARC - 10 - 5 * jump, 0, 30)
				* A(0, 0, math.pi / 2)
				* A(0, 0.3, -0.12 * jump)
		)
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

local king = {
	name = "king",
	at = 0.5,
	build = function(place: Any, way: Any, at: Any)
		local side = outer(at.cframe)
		at.data.side = side
		local here = stage(way, at.t - 0.45, at)
		at.data.here = here
		for _, p in
			{ { 20, 90, -200 }, { 110, 60, -200 }, { -80, 60, -200 }, { 20, 190, -210 }, { 60, 10, -240 } }
		do
			place:Clear((here * C(side * p[1], p[2], p[3])).Position, 130)
		end
		-- His carpet is a cloud of whipped cream.
		at.data.cream = {}
		for index = 1, 9 do
			at.data.cream[index] = place:Put(
				"sugar/dollop",
				AWAY,
				{ scale = 5.5 + (index * 7) % 4, shadow = false, stay = true }
			)
		end
		at.data.home = here * C(side * 40, 58, -192)
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local side = at.data.side
		local share = soft((since + 1.15) / 0.4) * (1 - soft((since - 0.7) / 0.8))
		if once(at, "bow", since, -0.82) then
			shout(place, at.data.here * C(-side * 50, 112, -130), "BOW DOWN!", ROSE, 1.15, 0.42)
			place.Stage.Sound:Play("thud", { at = at.data.home.Position, volume = 0.7 })
		end
		if once(at, "laugh", since, -0.3) then
			shout(place, at.data.here * C(-side * 46, 176, -150), "HIHIHI!", GOLD, 1.3, 0.8)
			place.Stage.Sound:Play("wobble", { at = at.data.home.Position, volume = 0.8 })
		end
		if share <= 0 then
			for _, one in at.data.cream do
				one:PivotTo(AWAY)
			end
			return
		end
		local eye = place:Eye()
		local foot = toward(at.data.home.Position, eye)
		-- He looks at the flyer, but he does not lie on his back.
		-- As long as the flyer is below, he leans over the edge of his plate.
		local below = math.clamp((at.data.home.Position.Y - eye.Y) / 60, 0, 1)
		foot = at.data.home:Lerp(foot, 0.5 + 0.38 * below)
		local laugh = since > -0.36
		King.Lend(place, {
			foot = foot,
			share = share,
			look = if laugh then "laugh" else "stern",
			wobble = 0.15 + 0.85 * soft((since + 0.5) / 0.14),
			hop = 1.4 * math.abs(math.sin(math.clamp((since + 0.34) / 0.5, 0, 1) * math.pi)),
			cherry = since < -0.2,
		})
		local rise = spring((since + 1.1) / 0.5)
		for index, one in at.data.cream do
			local a = index / #at.data.cream * TAU + 0.3
			one:PivotTo(
				foot
					* C(
						math.cos(a) * 104,
						-22 - 90 * (1 - rise) + 5 * math.sin(beat * math.pi + index),
						math.sin(a) * 60
					)
					* A(0, a, 0)
			)
		end
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local LAND = -0.34 -- when the cherry is there
local cherry = {
	name = "cherry",
	at = 0.78,
	build = function(place: Any, way: Any, at: Any)
		local side = -outer(at.cframe)
		at.data.side = side
		local here = stage(way, at.t - 0.4, at)
		at.data.here = here
		for _, p in
			{ { 30, 90, -160 }, { 100, 60, -150 }, { -60, 60, -160 }, { 30, 190, -170 }, { 40, 0, -170 } }
		do
			place:Clear((here * C(side * p[1], p[2], p[3])).Position, 120)
		end
		local foot = here * C(side * 44, 70, -168) * A(rad(20), -side * 0.16, 0)
		at.data.foot = foot
		local function put(name: string, cframe: CFrame, scale: number): any
			local thing, life = place:Put(
				"sugar/" .. name,
				cframe,
				{ scale = scale, shadow = false, stay = true, live = { far = 3000 } }
			)
			return { thing = thing, life = life }
		end
		at.data.storey = put("tier", foot * C(0, -62, 0), 2.9)
		at.data.cake = put("cake", foot, 2.3)
		at.data.sad = put("cake_sad", foot, 2.3)
		at.data.happy = put("cake_happy", AWAY, 2.3)
		at.data.cherry = put("cherry", AWAY, 5.4) -- the crown of the whole story: as large as a house
		at.data.drops = {}
		for index = 1, 8 do
			at.data.drops[index] = place:Put(
				"sugar/dollop",
				AWAY,
				{ scale = 0.9 + (index % 3) * 0.4, shadow = false, stay = true }
			)
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data = at.data
		local foot = data.foot
		-- Pressed flat when it lands, then it swings out.
		local after = since - LAND
		local squash = 1 + 0.02 * math.sin(beat * TAU)
		if after > 0 then
			squash = 1 - 0.3 * math.exp(-4.5 * after) * math.cos(after * 17)
		end
		local wide = 1 / math.sqrt(squash)
		local size = Vector3.new(wide, squash, wide)
		local function move(one: any, cframe: CFrame, by: Vector3?)
			if one.life then
				one.life:Move(cframe)
				one.life:Stretch(by or Vector3.one)
			else
				one.thing:PivotTo(cframe)
			end
		end
		move(data.cake, foot, size)
		move(data.sad, if after < 0 then foot else AWAY, size)
		move(data.happy, if after >= 0 then foot else AWAY, size)
		-- The cherry comes over the flyer's shoulder in a high curve, and lands in the cream.
		local seat = foot * C(0, 37 * 2.3 * squash, 0)
		local t = math.clamp((since - LAND + 0.75) / 0.75, 0, 1)
		if since < LAND - 0.75 then
			move(data.cherry, AWAY)
		elseif t < 1 then
			local from = (data.here * C(-data.side * 96, 40, -96)).Position
			local spot = from:Lerp(seat.Position, t) + Vector3.new(0, 86 * math.sin(t * math.pi) ^ 0.9, 0)
			move(data.cherry, seat.Rotation * A(0, 0, (1 - t) * 5) + spot)
		else
			move(data.cherry, seat * A(0, 0, 0.1 * math.exp(-3 * after) * math.sin(after * 20)))
		end
		if once(at, "top", since, LAND) then
			shout(place, foot * C(-data.side * 20, 37 * 2.3 + 84, 6), "CHERRY ON TOP!", CREAM, 1.2, 0.9)
			place.Stage.Sound:Play("splat", { at = seat.Position, volume = 0.8 })
			place.Stage.Sound:Play("cheer", { at = seat.Position, volume = 0.6 })
		end
		for index, drop in data.drops do
			local a = index / #data.drops * TAU
			if after > 0 and after < 0.7 then
				local out = 12 + 92 * after
				drop:PivotTo(
					seat
						* C(math.cos(a) * out, 8 + 62 * after - 150 * after * after, math.sin(a) * out)
						* A(after * 6 + index, a, 0)
				)
			else
				drop:PivotTo(AWAY)
			end
		end
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

local LONG = 1.7 -- scale of the fall
local slide = {
	name = "slide",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		local side = outer(at.cframe)
		at.data.side = side
		for t = -1.2, 1.4, 0.2 do
			place:Clear((way:Down(at.t + t) * C(side * 88, 0, -40)).Position, 100)
		end
		-- The river falls along the way, its front to the flyer.
		at.data.falls = {}
		local step = 88 * LONG
		local first = way:Down(at.t - 0.9).Position
		local last = way:Down(at.t + 0.9).Position
		local whole = (last - first).Magnitude
		for i = 0, math.ceil(whole / step) do
			local here = way:Down(at.t - 0.9 + 1.8 * math.min(1, i * step / whole))
			-- Up (+y) against the way of the flight.
			at.data.falls[i + 1] = place:Put(
				"sugar/fall",
				here * C(side * 95, -14, 0) * A(rad(-90), 0, 0) * A(0, -side * rad(68), 0),
				{ scale = LONG, shadow = false }
			)
		end
		at.data.boats = {}
		for index, kind in { "captain", "guard" } do
			at.data.boats[index] = {
				boat = place:Put("sugar/boat", AWAY, { scale = 2.2, shadow = false, stay = true }),
				rider = place:Put(
					"sugar/" .. kind,
					AWAY,
					{ scale = if kind == "guard" then 1.25 else 2, shadow = false, stay = true }
				),
				late = (index - 1) * 74,
			}
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		local side = at.data.side
		local here = at.data.way:Down(at.t + math.clamp(since, -2.4, 1.8))
		if once(at, "whee", since, -0.7) then
			shout(place, here * C(side * 40, 52, -130), "WHEEE!", GOLD, 1.35, 1)
			place.Stage.Sound:Play("splash", { at = here.Position, volume = 0.7 })
		end
		for index, one in at.data.boats do
			-- From behind, beside the flyer, and ahead of them at the end.
			local ahead = -62
				+ 260 * (1 - soft((since + 2) / 1.2))
				- 240 * soft((since - 0.6) / 0.9)
				+ one.late
			local sway = math.sin(beat * math.pi + index) * 6
			-- The keel to the river, the bow down.
			local boat = here * C(side * 79, -8 + sway, ahead) * A(0, math.pi, 0) * A(0, 0, -side * rad(68))
			local shown = since > -2 and since < 1.7
			one.boat:PivotTo(if shown then boat * A(0.1 * math.sin(beat * TAU), 0, 0) else AWAY)
			one.rider:PivotTo(if shown
				-- At the stern, looking back at whoever comes down beside him.
				then boat * C(0, 2, -14) * A(-0.35, math.pi - side * 0.3, 0.1 * math.sin(beat * TAU * 2))
				else AWAY)
		end
	end,
}

Moments.List = { march, king, cherry, slide }

return Moments
