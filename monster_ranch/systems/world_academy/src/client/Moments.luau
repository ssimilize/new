--[[
	Moments of the Star Academy: one lesson. Everything follows the course clock (`since` = seconds until the flyer is there, negative
	before) and the beat. 22 studs around the way stay free.

		act 1 (0.24)  books    a flock of books crosses the way in the shape of an arrow, wings rustling. On a flight of stairs stands
		              the librarian, a very small mouse, and is louder than all of them: SHHH!
		act 2 (0.5)   owl      the professor sleeps standing, ZZZ..., his bubble grows and grows, bursts, WHO?! and his head turns round
		              once and a half
		act 3 (0.78)  spell    three pupils practise on him: HOCUS POCUS! He is a teapot now. OH NO!
		home (0.5)    broom    he flies home on a broom that is much too small, asleep again; the pupils push: DON'T WAKE HIM!
]]

local Owl = require(script.Parent.Owl)

type Any = any

local TAU = 2 * math.pi
local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -6000, 0)

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local GOLD, LILAC, GREEN =
	Color3.fromRGB(255, 212, 96), Color3.fromRGB(214, 170, 255), Color3.fromRGB(160, 246, 190)

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Up to its place, a little too far, and back.
local function spring(x: number): number
	x = math.clamp(x, 0, 1)
	return 1 - (1 - x) ^ 3 * math.cos(x * 5)
end

-- The side of the way that looks away from the professor's books.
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

local FLOCK = 9
local books = {
	name = "books",
	at = 0.24,
	build = function(place: Any, way: Any, at: Any)
		local side = outer(at.cframe)
		at.data.side = side
		local here = stage(way, at.t - 0.42, at)
		at.data.here = here
		for x = -120, 120, 60 do
			place:Clear((here * C(x, 90, -165)).Position, 90)
		end
		at.data.books = {}
		for index = 1, FLOCK do
			local options = { scale = 2.1, shadow = false, stay = true }
			at.data.books[index] = {
				left = place:Put("academy/book_left", AWAY, options),
				right = place:Put("academy/book_right", AWAY, options),
			}
		end
		-- The stairs she stands on.
		at.data.top = here * C(side * 66, 30, -128) * A(0, -side * 0.5, 0)
		place:Clear(at.data.top.Position, 70)
		place:Put("academy/shelf", at.data.top * C(0, -62, 0), { scale = 2, shadow = false })
		at.data.mouse =
			place:Put("academy/librarian", at.data.top, { scale = 3.4, shadow = false, stay = true })
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data, side, here = at.data, at.data.side, at.data.here
		if once(at, "shh", since, -0.56) then
			shout(place, here * C(-side * 6, 104, -120), "SHHH!", LILAC, 2.4, 0.66)
			place.Stage.Sound:Play("whoosh", { at = data.top.Position, volume = 0.9 })
		end
		local shh = since > -0.56 and since < 0.1
		local eye = place:Eye()
		-- She stamps her foot, and grows with rage.
		local stamp = if shh then math.abs(math.sin(beat * TAU * 2)) else 0
		data.mouse:PivotTo(
			toward(data.top.Position, Vector3.new(eye.X, data.top.Position.Y, eye.Z))
				* C(0, 3 * stamp, 0)
				* A(if shh then 0.2 else -0.05, 0, 0.08 * math.sin(beat * TAU))
		)
		-- They fly from one side to the other above the way. When she shouts, they close at once and fall a little.
		for index, book in data.books do
			local row = index // 2
			local wing = if index % 2 == 0 then 1 else -1
			local u = (since + 1.25) / 1.5
			local x = side * (230 - 330 * u + row * 30)
			local fall = if since > -0.5 then 90 * (since + 0.5) ^ 2 else 0
			local spot = here
				* C(x, 92 + row * wing * 15 + 7 * math.sin(beat * TAU + index) - fall, -168 - row * 4)
				* A(0, side * math.pi / 2, 0)
				* A(0.25, 0, 0)
			local flap = if since > -0.5
				then 1.45 * soft((since + 0.5) / 0.08)
				else 0.35 + 0.65 * math.sin(beat * TAU * 3 + index * 1.7)
			local gone = u < 0 or since > 0.9
			book.left:PivotTo(if gone then AWAY else spot * A(0, 0, -flap))
			book.right:PivotTo(if gone then AWAY else spot * A(0, 0, flap))
		end
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

local WAKE = -0.44
local owl = {
	name = "owl",
	at = 0.5,
	build = function(place: Any, way: Any, at: Any)
		local side = outer(at.cframe)
		at.data.side = side
		local here = stage(way, at.t - 0.45, at)
		at.data.here = here
		for _, p in
			{ { 40, 90, -200 }, { 120, 60, -200 }, { -70, 60, -200 }, { 40, 180, -210 }, { 60, 0, -230 } }
		do
			place:Clear((here * C(side * p[1], p[2], p[3])).Position, 125)
		end
		at.data.home = here * C(side * 48, 58, -148)
		at.data.cloud = {}
		for index = 1, 3 do
			at.data.cloud[index] =
				place:Put("academy/cloud", AWAY, { scale = 2.6, shadow = false, stay = true })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data, side, here = at.data, at.data.side, at.data.here
		local share = soft((since + 1.15) / 0.35) * (1 - soft((since - 0.7) / 0.6))
		if once(at, "zzz", since, -0.88) then
			shout(place, here * C(-side * 46, 118, -140), "ZZZ...", GREEN, 1.4, 0.4)
			place.Stage.Sound:Play("purr", { at = data.home.Position, volume = 0.6 })
		end
		if once(at, "who", since, WAKE) then
			shout(place, here * C(-side * 48, 172, -150), "WHO?!", GOLD, 1.9, 0.9)
			place.Stage.Sound:Play("pop", { at = data.home.Position, volume = 0.9 })
			place.Stage.Fx:Burst(
				"shatter",
				(data.home * C(0, 60, 40)).Position,
				{ colour = Color3.fromRGB(190, 246, 246), size = 3 }
			)
		end
		if share <= 0 then
			for _, cloud in data.cloud do
				cloud:PivotTo(AWAY)
			end
			return
		end
		local eye = place:Eye()
		local rise = spring((since + 1.15) / 0.45)
		local foot = data.home:Lerp(toward(data.home.Position, eye), 0.55) * C(0, -200 * (1 - rise), 0)
		local awake = since >= WAKE
		local after = math.max(0, since - WAKE)
		-- Once and a half round, fast at first; then he looks at the flyer again.
		local turn = if awake then TAU * 2 * (1 - (1 - math.clamp(after / 0.7, 0, 1)) ^ 2.4) else 0
		Owl.Lend(place, {
			foot = foot,
			share = share,
			look = if awake then "wide" else "sleep",
			turn = turn,
			nod = if awake then 0 else 1,
			bubble = if awake then 0 else 0.5 + 2.2 * soft((since + 1) / 0.56),
			wings = if awake then 0.75 + 0.2 * math.sin(beat * TAU * 2) else 0,
			hat = if awake then math.sin(math.clamp(after / 0.45, 0, 1) * math.pi) else 0,
		})
		for index, cloud in data.cloud do
			cloud:PivotTo(
				foot
					* C(
						(index - 2) * 58,
						-34 + 3 * math.sin(beat * math.pi + index),
						6 - math.abs(index - 2) * 14
					)
			)
		end
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local POOF = -0.36
local spell = {
	name = "spell",
	at = 0.78,
	build = function(place: Any, way: Any, at: Any)
		local side = -outer(at.cframe)
		at.data.side = side
		local here = stage(way, at.t - 0.42, at)
		at.data.here = here
		for _, p in
			{
				{ 60, 80, -180 },
				{ 130, 60, -170 },
				{ -70, 40, -150 },
				{ 60, 170, -190 },
				{ 60, 0, -190 },
				{ -90, 100, -150 },
			}
		do
			place:Clear((here * C(side * p[1], p[2], p[3])).Position, 115)
		end
		at.data.home = here * C(side * 58, 52, -146)
		at.data.pupils, at.data.sparks = {}, {}
		for index = 1, 3 do
			local spot = here * C(-side * (58 + index % 2 * 22), 22 + index * 26, -118 - index * 12)
			at.data.pupils[index] = {
				at = spot,
				thing = place:Put(
					if index == 2 then "academy/pupil_two" else "academy/pupil",
					AWAY,
					{ scale = 2.2, shadow = false, stay = true }
				),
				cloud = place:Put(
					"academy/cloud",
					spot * C(0, -16, 0),
					{ scale = 0.95, shadow = false, stay = true }
				),
			}
		end
		for index = 1, 12 do
			at.data.sparks[index] = place:Put(
				"academy/cell",
				AWAY,
				{ scale = 1.6 + index % 3 * 0.5, shadow = false, stay = true }
			)
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data, side, here = at.data, at.data.side, at.data.here
		if once(at, "hocus", since, -0.8) then
			shout(place, here * C(-side * 20, 128, -130), "HOCUS POCUS!", LILAC, 1.15, 0.42)
			place.Stage.Sound:Play("rocket", { at = here.Position, volume = 0.5 })
		end
		if once(at, "poof", since, POOF) then
			shout(place, here * C(-side * 30, 168, -150), "OH NO!", GOLD, 1.6, 0.8)
			place.Stage.Sound:Play("pop", { at = data.home.Position, volume = 0.9 })
			place.Stage.Sound:Play("clunk", { at = data.home.Position, volume = 0.7 })
			place.Stage.Fx:Burst("shatter", (data.home * C(0, 40, 30)).Position, { colour = LILAC, size = 5 })
		end
		local eye = place:Eye()
		for index, one in data.pupils do
			-- Wands up, then paws to the cheeks: they jump.
			local hop = if since > POOF then 7 * math.abs(math.sin(beat * TAU * 1.5 + index)) else 0
			local cast = soft((since + 0.72) / 0.14) * (if since < POOF + 0.2 then 1 else 0)
			local face = toward(one.at.Position, eye):Lerp(toward(one.at.Position, data.home.Position), 0.45)
			one.thing:PivotTo(C(0, hop, 0) * face * A(0.25 * cast, 0, 0))
		end
		-- The spell flies in a bow from the wands to him.
		for index, spark in data.sparks do
			local from = data.pupils[index % 3 + 1].at * C(12, 26, 8)
			local u = (since + 0.7 - index * 0.014) / 0.32
			if u > 0 and u < 1 then
				local to = (data.home * C(0, 50, 20)).Position
				local spot = from.Position:Lerp(to, u) + Vector3.new(0, 34 * math.sin(u * math.pi), 0)
				spark:PivotTo(C(spot) * A(since * 9, index, since * 7))
			elseif since > POOF and since < POOF + 0.7 then
				-- And falls off him again.
				local v = (since - POOF) / 0.7
				local a = index / #data.sparks * TAU
				spark:PivotTo(
					data.home
						* C(math.cos(a) * 90 * v ^ 0.6, 50 + math.sin(a) * 70 * v ^ 0.6 - 60 * v * v, 40)
						* A(v * 6, index, v * 4)
				)
			else
				spark:PivotTo(AWAY)
			end
		end
		local share = soft((since + 1.15) / 0.3) * (1 - soft((since - 0.7) / 0.7))
		if share <= 0 then
			return
		end
		local foot = data.home:Lerp(toward(data.home.Position, eye), 0.55)
		local pot = since > POOF
		local after = math.max(0, since - POOF)
		Owl.Lend(place, {
			foot = foot * C(
				0,
				if pot then 12 * math.abs(math.sin(after * 9)) * math.max(0, 1 - after * 1.6) else 0,
				0
			),
			share = share,
			look = "wide",
			teapot = pot,
			tilt = if pot then 0.16 * math.sin(after * 14) * math.max(0, 1 - after) else 0,
			wings = 0.4,
			turn = 0.2 * math.sin(beat * TAU),
		})
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

local broom = {
	name = "broom",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		local side = outer(at.cframe)
		at.data.side = side
		for t = -1.2, 1.4, 0.2 do
			place:Clear((way:Down(at.t + t) * C(side * 84, 0, -100)).Position, 120)
		end
		at.data.broom = place:Put("academy/broom", AWAY, { scale = 3.2, shadow = false, stay = true })
		at.data.pupils = {
			place:Put("academy/pupil", AWAY, { scale = 1.8, shadow = false, stay = true }),
			place:Put("academy/pupil_two", AWAY, { scale = 1.8, shadow = false, stay = true }),
		}
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		local data, side = at.data, at.data.side
		local shown = since > -2.1 and since < 1.7
		if not shown then
			data.broom:PivotTo(AWAY)
			for _, pupil in data.pupils do
				pupil:PivotTo(AWAY)
			end
			return
		end
		local here = data.way:Down(at.t + math.clamp(since, -2.4, 1.8))
		local share = soft((since + 2.1) / 0.3) * (1 - soft((since - 1.2) / 0.5))
		if once(at, "wake", since, -0.75) then
			shout(place, here * C(side * 24, 66, -140), "DON'T WAKE HIM!", GREEN, 1.05, 1.2)
			place.Stage.Sound:Play("purr", { at = here.Position, volume = 0.6 })
		end
		local ahead = 330 * (1 - soft((since + 2) / 1.2)) - 260 * soft((since - 0.7) / 0.9)
		local sway = math.sin(beat * math.pi)
		-- He sits across the broom like on a bench, his face to the flyer; it bends in the middle.
		local seat = here * C(side * 88, -30 + 5 * sway, -128 + ahead) * A(0, -side * 0.3, 0.07 * sway)
		local breath = 0.5 - 0.5 * math.cos(beat * math.pi)
		Owl.Lend(place, {
			foot = seat,
			share = share,
			look = "sleep",
			nod = 0.7 + 0.3 * breath,
			bubble = 0.4 + 0.9 * breath,
		})
		data.broom:PivotTo(seat * C(-side * 6, 1, 14) * A(0, side * math.pi / 2, 0))
		for index, pupil in data.pupils do
			local hold = seat
				* C(side * (if index == 1 then -58 else 62), -20 + 4 * math.sin(beat * TAU + index), 26)
			pupil:PivotTo(hold * A(0, 0, 0.2 * math.sin(beat * TAU + index * 2)))
		end
	end,
}

Moments.List = { books, owl, spell, broom }

return Moments
