--[[
	Moments of the Dragon Castles. Everything follows the course clock (`since` = seconds until the flyer is there, negative
	before) and the beat. 22 studs around the way stay free.

		act 1 (0.25)   guard     pairs of knights on their towers cross their lances over the way: HALT! Then they see who it is
		act 2 (0.5)  roar      the dragon leaves his castle and opens his wings before the moon: ROOOAR! It wakes her up
		act 3 (0.77)  fire      he breathes fire at the castle wall, and only toasts the knights' marshmallows: TOASTY!
		home (0.5)    race      he overtakes the flyer, a knight on his back, and looks round: RACE YOU!
]]

local Dragon = require(script.Parent.Dragon)
local Guard = require(script.Parent.Guard)
local Moon = require(script.Parent.Moon)

type Any = any

local TAU = 2 * math.pi
local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, 0, 40000)

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local GOLD, FIRE = Color3.fromRGB(255, 205, 78), Color3.fromRGB(255, 96, 78)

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

-- At `spot`, its front (+z) to `goal`.
local function toward(spot: Vector3, goal: Vector3): CFrame
	return CFrame.lookAt(spot, spot * 2 - goal)
end

-- Where the flyer is at second `t` of the climb, upright, the way ahead to -z. The camera looks up steeply: what shall stand
-- before the free sky, under the floor of the next world, hangs 25 to 40 degrees over this.
local function stage(way: Any, t: number, at: Any): CFrame
	local ahead = at.cframe.LookVector * Vector3.new(1, 0, 1)
	local spot = way:Up(t).Position
	return CFrame.lookAt(spot, spot + ahead)
end

-- ─── Act 1 ──────────────────────────────────────────────────────────────────────────

local PAIRS, STEP = 2, 74
local guard = {
	name = "guard",
	at = 0.25,
	build = function(place: Any, _: Any, at: Any)
		at.data.posts = {}
		for index = 1, PAIRS do
			local high = (index - 1.5) * STEP - 40
			place:Clear((at.cframe * C(0, high, -84)).Position, 100)
			for side = -1, 1, 2 do
				table.insert(at.data.posts, {
					index = index,
					side = side,
					high = high,
					post = place:Put("castle/post", at.cframe, { scale = 1.5, shadow = false }),
					guard = Guard.New(place, if (index + side) % 4 < 2 then "cat" else "bunny", 3, 3, 3.4),
				})
			end
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		for index = 1, PAIRS do
			if once(at, "cross" .. index, since, -0.76 + index * 0.1) then
				place.Stage.Sound:Note(index, { volume = 0.5, grid = 0.25 })
				place.Stage.Sound:Play("clunk", { at = at.cframe.Position, volume = 0.45 })
			end
		end
		if once(at, "halt", since, -0.58) then
			shout(place, at.cframe * C(0, -56, -70), "HALT!", GOLD, 1.4, 0.6)
		end
		for _, one in at.data.posts do
			local side, own = one.side, one.index
			local up = spring((since + 1.3 - own * 0.1) / 0.4)
			local stand = at.cframe * C(side * 70, one.high - 150 * (1 - up), -84 - own * 6)
			one.post:PivotTo(stand)
			-- They stand at the edge and lean over to whoever comes; the lances cross, and go up again for a greeting.
			local closed = soft((since + 0.8 - own * 0.08) / 0.14)
				* (1 - soft((since + 0.42 - own * 0.08) / 0.16))
			local glad = soft((since + 0.4 - own * 0.08) / 0.16)
			Guard.Pose(
				one.guard,
				stand * C(-side * 7, 1, 11) * A(0.28, -side * 0.34, 0),
				A(0.1, 0, side * (0.12 + closed * 0.98)),
				glad * math.abs(math.sin(beat * TAU)) * 1.6
			)
		end
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

local roar = {
	name = "roar",
	at = 0.5,
	build = function(place: Any, way: Any, at: Any)
		local side = outer(at.cframe)
		at.data.side = side
		-- Upright in the air, his chest to the flyer, and the moon behind him.
		local here = stage(way, at.t - 0.45, at)
		at.data.here = here
		at.data.body = here * C(side * 74, 104, -205) * A(0, -side * 0.2, 0) * A(-1.12, 0, 0)
		at.data.spot = (here * C(side * 52, 160, -146)).Position
		for _, p in
			{ { 40, 0, -150 }, { 90, 40, -230 }, { 130, 90, -300 }, { 60, 60, -330 }, { 180, 60, -210 } }
		do
			place:Clear((here * C(side * p[1], p[2] + 60, p[3])).Position, 130)
		end
		-- She stands behind his neck for whoever is half a second below.
		Moon.Aim(place, here:VectorToWorldSpace(Vector3.new(side * 0.42, 0.72, -1)))
	end,
	step = function(place: Any, at: Any, since: number)
		if since > 4 or since < -8 then
			return
		end
		if once(at, "roar", since, -0.56) then
			shout(place, at.data.here * C(-at.data.side * 46, 104, -120), "ROOOAR!", FIRE, 1.7, 0.6)
			place.Stage.Sound:Play("thunder", { at = at.data.spot, volume = 0.7 })
			Moon.Wake(place, 1.6)
		end
		-- Not before the guards are through with her: behind their towers one saw half a dragon.
		local share = soft((since + 1.2) / 0.5) * (1 - soft((since - 1.4) / 1))
		if share > 0 then
			local open = soft((since + 0.64) / 0.12) * (1 - soft((since + 0.06) / 0.2))
			local shake = math.sin(since * 38) * 0.03 * open
			Dragon.Lend(place, {
				body = at.data.body,
				head = toward(at.data.spot, place:Eye()) * A(-0.12 * open, 0, shake),
				share = share,
				open = open,
				angry = open,
				flap = 0.55,
			})
		end
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local GUARDS, PUFFS = 3, 16
local JETS = { 0.9, 1.25, 1.7 } -- the stream of fire, piece by piece, 64 studs long at 1
local fire = {
	name = "fire",
	at = 0.77,
	build = function(place: Any, way: Any, at: Any)
		local side = outer(at.cframe)
		at.data.side = side
		local here = stage(way, at.t - 0.42, at)
		at.data.here = here
		place:Clear(at.cframe.Position, 110)
		for _, p in
			{ { -20, -40, -150 }, { -110, -40, -150 }, { 90, 0, -150 }, { 170, -20, -150 }, { 60, 30, -260 } }
		do
			place:Clear((here * C(side * p[1], p[2] + 126, p[3] + 10)).Position, 120)
		end
		at.data.wall = here * C(-side * 46, 98, -140) * A(0, side * 0.12, 0) * A(0.16, 0, 0)
		place:Put("castle/wall", at.data.wall, { scale = 1.15, shadow = false })
		at.data.guards = {}
		for index = 1, GUARDS do
			at.data.guards[index] = Guard.New(place, if index % 2 == 0 then "cat" else "bunny", 3.3, 3.2, 8.2) -- they are what one shall see
		end
		at.data.puffs = {}
		for index = 1, PUFFS do
			-- They grow on their way: every one of them only flies as far as the next.
			local hot = index % 2 == 0
			local size = (if hot then 1 else 1.5) + (if hot then 2.4 else 3.6) * (index / PUFFS) ^ 0.7
			at.data.puffs[index] = {
				hot = hot,
				thing = place:Put(
					if hot then "castle/flame_hot" else "castle/flame",
					AWAY,
					{ scale = size, shadow = false }
				),
			}
		end
		-- He hangs in the air beside the wall and blows along it.
		at.data.body = here * C(side * 170, 104, -180) * A(0, -side * 1.1, 0) * A(-0.75, 0, 0)
		at.data.spot = (here * C(side * 100, 163, -138)).Position
		at.data.goal = (here * C(-side * 170, 165, -144)).Position
		at.data.jets = {}
		for index, size in JETS do
			at.data.jets[index] = place:Put("castle/jet", AWAY, { scale = size, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local side = at.data.side
		local breath = soft((since + 0.66) / 0.24) * (1 - soft((since - 0.02) / 0.25))
		if once(at, "breath", since, -0.66) then
			place.Stage.Sound:Play("rocket", { at = at.data.spot, volume = 0.6 })
		end
		if once(at, "toasty", since, -0.3) then
			shout(place, at.data.wall * C(-side * 6, -24, 20), "TOASTY!", GOLD, 1.5, 0.9)
			place.Stage.Sound:Play("cheer", { at = at.data.wall.Position, volume = 0.7 })
		end
		local head = toward(at.data.spot, at.data.goal) * A(0, side * 0.3, 0)
		local share = soft((since + 1.05) / 0.42) * (1 - soft((since - 0.9) / 1.2))
		if share > 0 then
			Dragon.Lend(place, {
				body = at.data.body,
				head = head,
				share = share,
				open = breath * 0.85,
				angry = breath * 0.5,
				flap = 0.7,
			})
		end
		local mouth, goal = (head * C(0, -4, 40)).Position, at.data.goal
		-- The stream turns about itself, every piece a little slower than the one before.
		local along, reach = CFrame.lookAt(mouth, mouth * 2 - goal), 0
		for index, thing in at.data.jets do
			local shown = breath * 1.25 > index / #JETS
			thing:PivotTo(
				if shown then along * C(0, 0, reach) * A(0, 0, beat * (13 - index * 2) + index) else AWAY
			)
			reach += 58 * JETS[index]
		end
		for index, puff in at.data.puffs do
			local t = (index - 1 + (beat * 6) % 1) / PUFFS
			if t < breath then
				-- The hot ones run in the middle, the red ones around them and a little behind.
				local wide = if puff.hot then 2 + 5 * t else 4 + 15 * t
				local turn = index * 2.4 + beat * 3
				local spot = mouth:Lerp(goal, t) + Vector3.new(0, math.sin(turn) * wide * 0.7 + t * 10, 0)
				spot += at.cframe.ZVector * (if puff.hot then 9 else -8 + math.cos(turn) * wide * 0.3)
				puff.thing:PivotTo(C(spot) * A(turn, turn * 0.7, 0))
			else
				puff.thing:PivotTo(AWAY)
			end
		end
		for index, one in at.data.guards do
			-- The one next to the dragon first.
			local x = side * (43 - (index - 1) * 52)
			local when = -0.42 + index * 0.06
			Guard.Toast(one, since > when)
			local glad = soft((since - when) / 0.15)
			local afraid = breath * (1 - glad)
			Guard.Pose(
				one,
				at.data.wall
					* C(x, 0, 3)
					* A(
						0.2,
						side * 0.14 * (index - 2.5),
						side * 0.16 * afraid + glad * 0.12 * math.sin(beat * TAU + index)
					),
				A(0.05, 0, side * 0.1 * afraid),
				glad * math.abs(math.sin(beat * TAU + index * 0.4)) * 2
			)
		end
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

local race = {
	name = "race",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		local side = outer(at.cframe)
		at.data.side = side
		for t = -1.2, 1.4, 0.2 do
			place:Clear((way:Down(at.t + t) * C(side * 84, -20, -60)).Position, 120)
		end
		at.data.rider = Guard.New(place, "cat", 2.4, 1.8, 2.4)
	end,
	step = function(place: Any, at: Any, since: number)
		if since > 3 or since < -8 then
			return
		end
		local side = at.data.side
		local t = math.clamp(since, -2.4, 1.8)
		local here = at.data.way:Down(at.t + t)
		-- From behind, past the flyer, and away.
		local ahead = -104 + 280 * (1 - soft((since + 2) / 1.3)) - 420 * soft((since - 0.5) / 1.4)
		local body = here * C(side * 116, -34, ahead) * A(0, math.pi, 0) * A(-0.1, 0, side * 0.5)
		if once(at, "race", since, -0.7) then
			shout(place, here * C(side * 66, 62, -130), "RACE YOU!", GOLD, 1.3, 1)
			place.Stage.Sound:Play("whoosh", { at = body.Position, volume = 0.7 })
		end
		local share = soft((since + 2.3) / 0.7) * (1 - soft((since - 1.2) / 0.8))
		if share <= 0 then
			Guard.Pose(at.data.rider, AWAY, C())
			return
		end
		-- He looks round at the flyer, mouth open: he laughs.
		local look = soft((since + 1.1) / 0.4) * (1 - soft((since - 0.3) / 0.4))
		local neck = (body * C(0, 40, 88)):Lerp(here * C(side * 60, 20, ahead - 62), look)
		local head = neck:Lerp(toward(neck.Position, (here * C(0, 6, 22)).Position), look)
		Dragon.Lend(place, {
			body = body,
			head = head,
			share = share,
			open = 0.45 * look,
			angry = 0,
			flap = 0.5,
			-- The wing beside the flyer is folded, or it would sweep through the picture.
			tuck = if side > 0 then { 0.85, 0 } else { 0, 0.85 },
		})
		Guard.Pose(at.data.rider, if share > 0.98 then body * C(0, 25, 12) else AWAY, A(-0.5, 0, 0.3))
	end,
}

Moments.List = { guard, roar, fire, race }

return Moments
