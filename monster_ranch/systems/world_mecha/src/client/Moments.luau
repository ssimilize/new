--[[
	Moments of the Robot Hangar. Everything follows the course clock (`since` = seconds until the flyer is there, negative before) and
	the beat. 22 studs around the way stay free.

		act 1 (0.24)  gate     three gates of armour around the way count down, marshals wave: 3 2 1, and their lamps turn green
		act 2 (0.5)   swarm    a swarm of rockets with trails of smoke chases the flyer. They are eggs: WAIT FOR US! They catch up, and hatch
		act 3 (0.78)  fist     the robot shoots up beside the way: COCK-A-DOODLE-DOO! His forearm leaves him as a rocket. It stops before
		              the flyer, very gently: FIST BUMP!
		home (0.5)    battery  his battery is empty; the eggs carry him home by the shoulders, asleep: LOW BATTERY...
]]

local Robot = require(script.Parent.Robot)

type Any = any

local TAU = 2 * math.pi
local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, 0, 40000)

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local GOLD, CORAL, MINT =
	Color3.fromRGB(255, 202, 64), Color3.fromRGB(255, 112, 72), Color3.fromRGB(150, 255, 226)

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Up to its place, a little too far, and back.
local function spring(x: number): number
	x = math.clamp(x, 0, 1)
	return 1 - (1 - x) ^ 3 * math.cos(x * 5)
end

-- The side of the way that looks away from the robot's tower.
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

local EVERY = 0.24 -- seconds between two gates
local gate = {
	name = "gate",
	at = 0.24,
	build = function(place: Any, way: Any, at: Any)
		at.data.gates = {}
		for index = 1, 3 do
			local spot = way:Up(at.t + (index - 2) * EVERY)
			place:Clear(spot.Position, 96)
			local turn = spot * A(0, 0, (index - 2) * 0.2)
			place:Put("mecha/gate", turn, { scale = 1, shadow = false })
			local one: Any = { at = turn, crew = {} }
			one.red = place:Put("mecha/lamps_red", turn, { shadow = false, stay = true })
			one.green = place:Put("mecha/lamps_green", AWAY, { shadow = false, stay = true })
			for side = -1, 1, 2 do
				one.crew[side] =
					place:Put("mecha/marshal", AWAY, { scale = 1.5, shadow = false, stay = true })
			end
			at.data.gates[index] = one
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		for index, one in at.data.gates do
			local go = -0.86 + index * 0.17
			if once(at, "count" .. index, since, go) then
				shout(place, one.at * C(0, -34, 12), tostring(4 - index), GOLD, 1.7, 0.3)
				place.Stage.Sound:Note(index + 1, { volume = 0.5 })
			end
			one.red:PivotTo(if since < go then one.at else AWAY)
			one.green:PivotTo(if since < go then AWAY else one.at)
			for side = -1, 1, 2 do
				local hop = math.abs(math.sin(beat * TAU + index + side))
				one.crew[side]:PivotTo(
					one.at
						* C(side * 68, 1.8 + hop * 4, 4)
						* A(0, 0, side * 0.16 * math.sin(beat * TAU + index))
				)
			end
		end
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

local EGGS, PUFFS = 8, 5
local THERE = 0.02 -- when they hatch
local swarm = {
	name = "swarm",
	at = 0.5,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		for t = -0.9, 0.6, 0.25 do
			place:Clear(way:Up(at.t + t).Position, 100)
		end
		at.data.eggs = {}
		for index = 1, EGGS do
			local one: Any = { puffs = {} }
			one.egg = place:Put("mecha/egg", AWAY, { scale = 1.7, shadow = false, stay = true })
			one.chick = place:Put("mecha/hatched", AWAY, { scale = 1.7, shadow = false, stay = true })
			for k = 1, PUFFS do
				one.puffs[k] =
					place:Put("mecha/smoke", AWAY, { scale = 1 + k * 0.42, shadow = false, stay = true })
			end
			at.data.eggs[index] = one
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local way = at.data.way
		-- Where an egg is at a second: it comes from behind in a wide curl, and flies ahead of the flyer in a circle.
		local function spot(index: number, s: number): Vector3
			local late = (index % 3) * 0.07
			local u = soft((s + 1.15 - late) / 0.95)
			local a = index / EGGS * TAU + 2.6 * (1 - u) * (if index % 2 == 0 then 1 else -1) + 0.5 * s
			-- Hatched, they are blown out of the way.
			local wide = 118
				- 62 * u
				+ 16 * math.sin(s * 7 + index * 2) * (1 - u)
				+ 170 * math.max(0, s - THERE)
			return (way:Up(at.t + s) * C(math.cos(a) * wide, math.sin(a) * wide * 0.86, 74 - 152 * u)).Position
		end
		if once(at, "wait", since, -0.68) then
			local here = stage(way, at.t - 0.45, at)
			shout(place, here * C(outer(at.cframe) * 34, 128, -130), "WAIT FOR US!", CORAL, 1.25, 0.62)
			place.Stage.Sound:Play("rocket", { at = here.Position, volume = 0.6 })
		end
		local shown = since > -1.15 and since < 0.75
		local out = since >= THERE
		if once(at, "hatch", since, THERE) then
			for index = 1, EGGS, 3 do
				place.Stage.Fx:Burst(
					"shatter",
					spot(index, since),
					{ colour = Color3.fromRGB(255, 244, 226), size = 2.2 }
				)
			end
			place.Stage.Sound:Play("pop", { at = spot(1, since), volume = 0.8 })
			place.Stage.Sound:Play("cheer", { at = spot(1, since), volume = 0.6 })
		end
		local eye = place:Eye()
		for index, one in at.data.eggs do
			if not shown then
				one.egg:PivotTo(AWAY)
				one.chick:PivotTo(AWAY)
			else
				local now = spot(index, since)
				local ahead = spot(index, since + 0.04) - now
				local nose = CFrame.lookAt(now, now + ahead, now - eye) * A(-math.pi / 2, 0, 0)
				one.egg:PivotTo(if out then AWAY else nose)
				-- Out of the shell they look at the flyer and jump for joy, and stay behind.

				one.chick:PivotTo(
					if out
						then toward(now + Vector3.new(0, 10 * math.abs(math.sin(beat * TAU + index)), 0), eye) * A(
							0,
							0,
							0.3 * math.sin(beat * TAU * 2 + index)
						)
						else AWAY
				)
			end
			for k, puff in one.puffs do
				local then_ = math.min(since, THERE) - k * 0.055
				local age = since - then_
				if shown and then_ > -1.15 and age < 0.5 then
					puff:PivotTo(C(spot(index, then_)) * A(index, k + since, 0))
				else
					puff:PivotTo(AWAY)
				end
			end
		end
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local HIT = -0.06 -- when the fist is there
local fist = {
	name = "fist",
	at = 0.78,
	build = function(place: Any, way: Any, at: Any)
		local side = -outer(at.cframe) -- he comes from his tower
		at.data.side, at.data.way = side, way
		local here = stage(way, at.t - 0.4, at)
		at.data.here, at.data.goal = here, way:Up(at.t + HIT).Position
		for _, p in
			{
				{ 70, 100, -130 },
				{ 90, 0, -140 },
				{ 90, -110, -140 },
				{ 0, 120, -190 },
				{ 120, 180, -140 },
				{ 40, 60, -60 },
			}
		do
			place:Clear((here * C(side * p[1], p[2], p[3])).Position, 120)
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local side, here = at.data.side, at.data.here
		local share = soft((since + 1.2) / 0.3) * (1 - soft((since - 0.7) / 0.8))
		if share <= 0 then
			return
		end
		-- Up out of the depth on four flames, a little too high, and back.
		local rise = spring((since + 1.1) / 0.55)
		-- He keeps up with the flyer, so that one sees his face when it happens.
		local along = 62 * soft((since + 0.5) / 0.6)
		local spot = here * C(side * 78, 22 + along - 330 * (1 - rise) + 3 * math.sin(beat * math.pi), -150)
		local eye = place:Eye()
		local face = toward(spot.Position, Vector3.new(eye.X, spot.Position.Y - 20, eye.Z))
		local crow = since > -0.86 and since < -0.42
		local near = if side > 0 then 1 else 2 -- the arm next to the way
		-- The arm is lifted, and at -0.46 its lower half leaves.
		local aim = soft((since + 0.72) / 0.22)
		-- He leans over to whoever comes from below: from there one sees his face, not his chin.
		local below = math.clamp((spot.Position.Y + 40 - eye.Y) / 120, 0, 1)
		local pose: Any = {
			look = if since > HIT then "happy" else "awake",
			jaw = if crow then 0.6 + 0.4 * math.sin(beat * TAU * 4) else (if since > HIT then 0.8 else 0),
			jets = 0.75 + 0.35 * (1 - math.clamp(rise, 0, 1)) + 0.1 * math.sin(beat * TAU * 4),
			chest = A(-0.08, -side * 0.16 * aim, side * 0.05),
			head = A(if crow then -0.3 else 0.12 + 0.3 * below, -side * 0.2, side * 0.06),
			wings = 0.15 + 0.5 * aim,
			tail = -0.3,
			legs = { { lift = 0.5, bend = 0.8, toe = 0.4 }, { lift = 0.15, bend = 0.5, toe = 0.4 } },
		}
		local straight = { lift = 1.45 * aim, out = 0.25, bend = 0.25 * (1 - aim) }
		local other = { lift = -0.3, out = 0.55, bend = 1.1 }
		pose.left = if near == 1 then straight else other
		pose.right = if near == 2 then straight else other
		local hips = face * A(0.1 + 0.42 * below, 0, 0)
		local home = place.Data.robot -- moments are built before the place: on a slow phone he comes a little late
		if home and since > -0.46 and since < 0.75 then
			local from = hips * C(Robot.Reach(home.robot, pose, near))
			local t = math.clamp((since + 0.46) / (HIT + 0.46), 0, 1)
			local back = soft((since - 0.3) / 0.4)
			-- It stops where the knuckles do not reach the way, and high enough: the camera looks up.
			local goal = at.data.goal + here:VectorToWorldSpace(Vector3.new(side * 46, 62, -46))
			local go = (1 - (1 - t) ^ 2.4) * (1 - back)
			local where = from.Position:Lerp(goal, go) + Vector3.new(0, 16 * math.sin(go * math.pi), 0)
			-- Knuckles (-y) towards the flyer, the back of the hand up to the camera.
			local flyer = at.data.way:Up(at.t + math.min(since, HIT)).Position
			local down = -(flyer - where).Unit
			local x = down:Cross(here.ZVector).Unit
			pose.rocket = {
				near,
				CFrame.fromMatrix(where, x, down, x:Cross(down)) * A(0, 0, 0.05 * math.sin(beat * TAU * 6)),
			}
		end
		Robot.Lend(place, { hips = hips, pose = pose, share = share })
		if once(at, "crow", since, -0.84) then
			shout(place, here * C(-side * 74, 132, -130), "COCK-A-DOODLE-DOO!", GOLD, 1, 0.42)
			place.Stage.Sound:Play("fanfare", { at = spot.Position, volume = 0.6 })
		end
		if once(at, "bump", since, -0.36) then
			shout(place, here * C(-side * 62, 118, -112), "FIST BUMP!", CORAL, 1.5, 0.8)
		end
		if once(at, "hit", since, HIT) then
			place.Stage.Sound:Play("thud", { at = at.data.goal, volume = 0.8 })
			place.Stage.Fx:Burst(
				"shatter",
				at.data.goal + here:VectorToWorldSpace(Vector3.new(side * 28, 52, -34)),
				{ colour = GOLD, size = 2.4 }
			)
		end
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

local battery = {
	name = "battery",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		local side = outer(at.cframe)
		at.data.side = side
		for t = -1.2, 1.4, 0.2 do
			place:Clear((way:Down(at.t + t) * C(side * 92, 0, -100)).Position, 120)
		end
		at.data.eggs = {}
		for index = 1, 4 do
			at.data.eggs[index] = place:Put("mecha/egg", AWAY, { scale = 2.1, shadow = false, stay = true })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		local side = at.data.side
		local shown = since > -2.1 and since < 1.7
		if not shown then
			for _, egg in at.data.eggs do
				egg:PivotTo(AWAY)
			end
			return
		end
		local here = at.data.way:Down(at.t + math.clamp(since, -2.4, 1.8))
		if once(at, "low", since, -0.7) then
			shout(place, here * C(side * 26, 74, -130), "LOW BATTERY...", MINT, 1.2, 1)
		end
		local ahead = -150 + 330 * (1 - soft((since + 2) / 1.2)) - 260 * soft((since - 0.7) / 0.9)
		local swing = math.sin(beat * math.pi / 2)
		local hips = here * C(side * 104, -14 + 5 * swing, ahead) * A(-0.1, -side * 0.35, side * 0.1 * swing)
		local pose = {
			look = "low",
			chest = A(0.2, 0, 0.05 * swing),
			head = A(0.36 + 0.05 * swing, 0, 0.2),
			left = { lift = 0.5, out = 0.5 + 0.08 * swing, bend = 0.3 },
			right = { lift = 0.5, out = 0.5 - 0.08 * swing, bend = 0.3 },
			legs = { { lift = 0.5, bend = 0.7 }, { lift = 0.3 + 0.1 * swing, bend = 0.6 } },
			wings = -0.6,
		}
		local home = place.Data.robot
		if not home then
			return
		end
		Robot.Lend(place, { hips = hips, pose = pose, share = 1 })
		local s = home.robot.scale
		for index, egg in at.data.eggs do
			local x = if index % 2 == 0 then 1 else -1
			local bob = 2 * math.sin(beat * TAU + index * 1.7)
			-- Two under his arms, two under his soles.
			egg:PivotTo(
				hips
					* (if index <= 2
						then C(x * 25 * s, 9 * s + bob, 11 * s)
						else C(x * 11 * s, -62 * s + bob, 12 * s))
					* A(0, x * 0.3, -x * 0.12)
			)
		end
	end,
}

Moments.List = { gate, swarm, fist, battery }

return Moments
