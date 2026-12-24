--[[
	Moments of Pixel Land. Everything follows the course clock (`since` = seconds until the flyer is there, negative before) and the
	beat, but nothing glides: what belongs to the game moves in steps. 22 studs around the way stay free.

		act 1 (0.24)  snake    the snake of an old telephone runs in a square round the way, longer and longer, until it finds something to
		              bite: OUCH! MY TAIL!
		act 2 (0.5)   boss     FINAL BOSS! He rises with his bar of hearts, all teeth. Then he sees that somebody has really come: YOU CAME!
		              he cries for joy, and his slimes throw hearts
		act 3 (0.78)  thumb    from outside comes a thumb, soft and round and as long as a street, and presses the button: CLICK! Out of
		              every corner jump hearts
		home (0.5)    umbrella the boss sinks beside the flyer under his umbrella and waves: SAME TIME TOMORROW?
]]

local Boss = require(script.Parent.Boss)

type Any = any

local TAU = 2 * math.pi
local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -6000, 0)

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local GOLD, ROSE, GREEN =
	Color3.fromRGB(255, 214, 60), Color3.fromRGB(255, 130, 170), Color3.fromRGB(176, 250, 110)

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- The side of the way that looks away from the castle.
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

local SLOTS, LINK, THICK = 24, 17, 1.7 -- places round the square, how long one is, scale of a cube of the snake
local HALF = SLOTS * LINK / 8
local BITE = -0.46

-- Where slot `n` of the square is, and which way it runs there. The corners belong to the slot before them.
local function square(n: number): (number, number, number)
	local side = math.floor(n / (SLOTS / 4)) % 4
	local along = (n % (SLOTS / 4)) * LINK - HALF + LINK / 2
	if side == 0 then
		return along, -HALF, 0
	elseif side == 1 then
		return HALF, along, math.pi / 2
	elseif side == 2 then
		return -along, HALF, math.pi
	end
	return -HALF, -along, -math.pi / 2
end

local snake = {
	name = "snake",
	at = 0.24,
	build = function(place: Any, way: Any, at: Any)
		place:Clear(at.cframe.Position, 110)
		at.data.here = way:Up(at.t) * A(0, 0, 0.12)
		at.data.links = {}
		local options = { scale = THICK, shadow = false, stay = true }
		for index = 1, SLOTS - 2 do
			at.data.links[index] = place:Put("pixel/snake_link", AWAY, options)
		end
		at.data.head =
			place:Put("pixel/snake_head", AWAY, { scale = THICK * 1.35, shadow = false, stay = true })
		at.data.ouch =
			place:Put("pixel/snake_ouch", AWAY, { scale = THICK * 1.35, shadow = false, stay = true })
		at.data.tail = place:Put("pixel/snake_tail", AWAY, options)
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data, here = at.data, at.data.here
		-- A step every 0.075 s, until it bites.
		local step = math.floor((math.min(since, BITE) - BITE) / 0.075)
		local grown = math.clamp(SLOTS - 2 + math.ceil(step / 2), 5, SLOTS - 2)
		local hurt = since >= BITE
		if once(at, "bitten", since, BITE) then
			shout(place, here * C(0, 30, 24), "OUCH! MY TAIL!", GREEN, 1.15, 0.44)
			place.Stage.Sound:Play("squeak", { at = here.Position, volume = 0.7 })
			place.Stage.Sound:Play("toggle", { at = here.Position, volume = 0.6 })
		end
		local function lay(thing: any, slot: number, up: number)
			local x, y, turn = square(slot % SLOTS)
			-- Its +z runs along the square, its comb looks inside.
			thing:PivotTo(here * C(x, y, up) * A(0, 0, turn) * A(0, math.pi / 2, 0))
		end
		-- Hurt, one link after the other jumps towards the flyer: the pain runs all the way round.
		local pain = math.floor((since - BITE) / 0.03)
		for index, link in data.links do
			if index > grown then
				link:PivotTo(AWAY)
			else
				lay(link, step - index, if hurt and pain >= index and pain < index + 4 then 8 else 0)
			end
		end
		lay(data.tail, step - grown - 1, 0)
		local x, y, turn = square(step % SLOTS)
		local head = here * C(x, y, 8) * A(0, 0, turn)
		if hurt then
			data.head:PivotTo(AWAY)
			data.ouch:PivotTo(
				toward(head.Position, place:Eye()) * C(0, if math.floor(beat * 8) % 2 == 0 then 0 else 3, 0)
			)
		else
			-- One sees where it runs, and its face.
			local ahead = head.Position + head.RightVector * 60
			data.head:PivotTo(toward(head.Position, ahead:Lerp(place:Eye(), 0.45)))
			data.ouch:PivotTo(AWAY)
		end
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

local JOY = -0.42
local boss = {
	name = "boss",
	at = 0.5,
	build = function(place: Any, way: Any, at: Any)
		local side = outer(at.cframe)
		at.data.side, at.data.way = side, way
		local here = stage(way, at.t - 0.45, at)
		at.data.here = here
		for _, p in
			{ { 40, 90, -200 }, { 120, 60, -200 }, { -80, 60, -200 }, { 40, 190, -210 }, { 60, 10, -240 } }
		do
			place:Clear((here * C(side * p[1], p[2], p[3])).Position, 130)
		end
		at.data.home = here * C(side * 66, 62, -166)
		-- He stands on a cloud, or on what a sprite calls a cloud.
		at.data.cloud = place:Put("pixel/cloud", AWAY, { scale = 4.2, shadow = false, stay = true })
		at.data.bar = place:Put("pixel/hearts", AWAY, { scale = 2.3, shadow = false, stay = true })
		at.data.slimes = {}
		for index = 1, 4 do
			at.data.slimes[index] = {
				up = place:Put("pixel/slime", AWAY, { scale = 2.1, shadow = false, stay = true }),
				down = place:Put("pixel/slime_flat", AWAY, { scale = 2.1, shadow = false, stay = true }),
			}
		end
		at.data.hearts = {}
		for index = 1, 8 do
			at.data.hearts[index] =
				place:Put("pixel/heart", AWAY, { scale = 1.6 + index % 3 * 0.5, shadow = false, stay = true })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data, side, here = at.data, at.data.side, at.data.here
		local share = soft((since + 1.15) / 0.35) * (1 - soft((since - 0.7) / 0.6))
		if once(at, "boss", since, -0.74) then
			shout(place, here * C(-side * 52, 116, -140), "FINAL BOSS!", GOLD, 1.2, 0.34)
			place.Stage.Sound:Play("thud", { at = data.home.Position, volume = 0.8 })
		end
		if once(at, "joy", since, JOY) then
			shout(place, here * C(-side * 50, 170, -150), "YOU CAME!", ROSE, 1.5, 0.9)
			place.Stage.Sound:Play("cheer", { at = data.home.Position, volume = 0.7 })
			place.Stage.Sound:Play("heart", { at = data.home.Position, volume = 0.7 })
		end
		if share <= 0 then
			data.cloud:PivotTo(AWAY)
			data.bar:PivotTo(AWAY)
			for _, one in data.slimes do
				one.up:PivotTo(AWAY)
				one.down:PivotTo(AWAY)
			end
			for _, heart in data.hearts do
				heart:PivotTo(AWAY)
			end
			return
		end
		local eye = place:Eye()
		-- He rises in ten steps.
		local rise = Boss.Grid(soft((since + 1.15) / 0.3), 10)
		local foot = data.home:Lerp(toward(data.home.Position, eye), 0.6) * C(0, -220 * (1 - rise), 0)
		local joy = since >= JOY
		local frame = math.floor(beat * 8)
		local up = frame % 4 < 2
		Boss.Lend(place, {
			foot = foot,
			share = share,
			look = if joy then "joy" else "mean",
			hop = if joy and up then 6 else 0,
			nod = if joy or up then 0 else 1,
			-- First claws, then arms in the air.
			left = if joy then { 27, if up then 31 else 27 } else { 27, 15, 10 },
			right = if joy then { 27, if up then 27 else 31 } else { 27, 15, 10 },
		})
		data.cloud:PivotTo(foot * C(0, -72, 0))
		-- Gone before anybody flies past him: it hangs where the way comes closest.
		data.bar:PivotTo(
			if since < 0.2
				then foot * C(0, if joy then 128 else 116, 2) * A(0, 0, if joy and up then 0.05 else 0)
				else AWAY
		)
		for index, one in data.slimes do
			local s = if index % 2 == 0 then 1 else -1
			local jump = (frame + index) % 4
			local spot = foot * C(s * (72 + (index // 3) * 30), -12 + (if jump < 2 then 10 else 0), 14)
			one.up:PivotTo(if jump < 2 then spot else AWAY)
			one.down:PivotTo(if jump < 2 then AWAY else spot)
		end
		-- The hearts fly far, but none through the flyer: whichever comes near is pushed aside.
		local flyer = data.way:Up(at.t + since).Position
		for index, heart in data.hearts do
			local u = Boss.Grid(math.clamp((since - JOY - index * 0.03) / 0.7, 0, 1), 14)
			local a = (index - 4.5) * 0.36
			if u > 0 and u < 1 then
				local spot = foot
					* C(math.sin(a) * 150 * u, 60 + math.cos(a) * 120 * u - 70 * u * u, 30 + 20 * u)
				local off = spot.Position - flyer
				heart:PivotTo(
					if off.Magnitude < 52 then spot - spot.Position + flyer + off.Unit * 52 else spot
				)
			else
				heart:PivotTo(AWAY)
			end
		end
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local PRESS = -0.42
local thumb = {
	name = "thumb",
	at = 0.78,
	build = function(place: Any, way: Any, at: Any)
		local side = outer(at.cframe)
		at.data.side, at.data.way = side, way
		local here = stage(way, at.t - 0.42, at)
		at.data.here = here
		for _, p in
			{ { 60, 60, -160 }, { 150, 90, -150 }, { 60, 150, -160 }, { 220, 150, -150 }, { 50, -20, -170 } }
		do
			place:Clear((here * C(side * p[1], p[2], p[3])).Position, 120)
		end
		-- The pad leans towards whoever comes, so that one sees the button go down.
		at.data.pad = here * C(side * 84, 52, -164) * A(0.62, -side * 0.12, side * 0.1)
		place:Put("pixel/pad", at.data.pad, { scale = 1.7, shadow = false })
		at.data.button = place:Put("pixel/button", at.data.pad, { scale = 1.7, shadow = false, stay = true })
		at.data.thumb = place:Put("pixel/thumb", AWAY, { scale = 2.1, shadow = false, stay = true })
		at.data.hearts = {}
		for index = 1, 10 do
			at.data.hearts[index] = place:Put(
				if index % 2 == 0 then "pixel/heart" else "pixel/cell",
				AWAY,
				{ scale = 2, shadow = false, stay = true }
			)
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data, side = at.data, at.data.side
		-- It comes from outside of the picture and does not move in steps: it is not from here.
		local come = soft((since + 1.3) / 0.62) * (1 - soft((since - 0.75) / 0.7))
		local down = soft((since - PRESS + 0.12) / 0.12) * (1 - soft((since - PRESS - 0.34) / 0.2))
		data.button:PivotTo(data.pad * C(0, -5 * down, 0))
		if come > 0 then
			local high = 26 + 30 * (1 - down) + 2 * math.sin(beat * math.pi)
			data.thumb:PivotTo(
				data.pad
					* C(side * 260 * (1 - come), high + 150 * (1 - come), 0)
					* A(0, side * math.pi / 2, 0)
					* A(-0.3, 0, 0)
					* C(0, 14, 34)
			)
		else
			data.thumb:PivotTo(AWAY)
		end
		if once(at, "click", since, PRESS) then
			shout(place, data.here * C(-side * 48, 128, -120), "CLICK!", GOLD, 1.9, 0.8)
			place.Stage.Sound:Play("toggle", { at = data.pad.Position, volume = 0.9 })
			place.Stage.Sound:Play("bounce", { at = data.pad.Position, volume = 0.7 })
		end
		-- What the button does: hearts and dots jump out of every corner round the way.
		for index, heart in data.hearts do
			local u = Boss.Grid(math.clamp((since - PRESS - 0.05) / 0.9, 0, 1), 18)
			local a = index / #data.hearts * TAU
			if u > 0 and u < 1 then
				local wide = 56 + 32 * u
				local spot = data.way:Up(at.t + 0.02 + index % 3 * 0.06)
				heart:PivotTo(
					toward(
						(spot * C(math.cos(a) * wide, math.sin(a) * wide + 60 * u * (0.8 - u), 0)).Position,
						place:Eye()
					)
				)
			else
				heart:PivotTo(AWAY)
			end
		end
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

local umbrella = {
	name = "umbrella",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		local side = outer(at.cframe)
		at.data.side = side
		for t = -1.2, 1.4, 0.2 do
			place:Clear((way:Down(at.t + t) * C(side * 92, 0, -110)).Position, 125)
		end
		at.data.slimes = {}
		for index = 1, 3 do
			at.data.slimes[index] =
				place:Put("pixel/slime", AWAY, { scale = 1.7, shadow = false, stay = true })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		local data, side = at.data, at.data.side
		local shown = since > -2.1 and since < 1.7
		if not shown then
			for _, slime in data.slimes do
				slime:PivotTo(AWAY)
			end
			return
		end
		local here = data.way:Down(at.t + math.clamp(since, -2.4, 1.8))
		local share = soft((since + 2.1) / 0.3) * (1 - soft((since - 1.2) / 0.5))
		if once(at, "tomorrow", since, -0.75) then
			shout(place, here * C(side * 22, 66, -140), "SAME TIME TOMORROW?", ROSE, 1.05, 1.2)
			place.Stage.Sound:Play("heart", { at = here.Position, volume = 0.6 })
		end
		local ahead = 330 * (1 - soft((since + 2) / 1.2)) - 260 * soft((since - 0.7) / 0.9)
		local frame = math.floor(beat * 8)
		local sway = ({ 0, 3, 6, 3, 0, -3, -6, -3 })[frame % 8 + 1]
		local foot = here * C(side * 88 + sway, -44, -128 + ahead) * A(0, -side * 0.2, 0)
		Boss.Lend(place, {
			foot = foot,
			share = share,
			look = if since > -0.8 then "joy" else "shut",
			umbrella = true,
			-- One claw holds the umbrella, one waves.
			right = { 24, 24, 5 },
			left = { 27, if frame % 2 == 0 then 22 else 26, 8, if frame % 2 == 0 then 0.3 else -0.2 },
		})
		for index, slime in data.slimes do
			local hop = if (frame + index) % 4 < 2 then 0 else 4
			slime:PivotTo(
				here
					* C(side * (58 + index * 34), -66 - index % 2 * 12 + hop, -110 + ahead - index * 14)
					* A(0, -side * 0.2, 0)
			)
		end
	end,
}

Moments.List = { snake, boss, thumb, umbrella }

return Moments
