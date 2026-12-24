--[[
	Moments of the Midnight Sea: one night. Everything follows the course clock (`since` = seconds until the flyer is there, negative
	before) and the beat. 22 studs around the way stay free.

		act 1 (0.24)  shoal    a shark as long as a ship: SHARK!!! It bursts into a hundred small fish and becomes a laughing face: JUST US!
		act 2 (0.5)   light    a light in the dark, so pretty, and two eyes. Behind them are teeth as long as people, and their owner is
		              more frightened than anybody: AAAAH!
		act 3 (0.78)  night    his lamp goes out: IT'S DARK!! Jellyfish switch themselves on around the way, one after the other, until it is
		              bright: WE GLOW FOR YOU!
		home (0.5)    guide    now he is brave. He swims ahead with his lamp, the shoal is an arrow: I'LL LIGHT THE WAY!
]]

local Angler = require(script.Parent.Angler)

type Any = any

local TAU = 2 * math.pi
local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, 0, 40000)

local Moments = {}
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local GOLD, AQUA, PINK =
	Color3.fromRGB(255, 220, 120), Color3.fromRGB(140, 255, 232), Color3.fromRGB(255, 170, 222)

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Up to its place, a little too far, and back.
local function spring(x: number): number
	x = math.clamp(x, 0, 1)
	return 1 - (1 - x) ^ 3 * math.cos(x * 5)
end

-- The side of the way that looks away from the anglerfish's bed.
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

-- A thing with a life is moved by it, and can be stretched.
local function put(place: Any, name: string, scale: number): any
	local thing, life =
		place:Put(name, AWAY, { scale = scale, shadow = false, stay = true, live = { far = 3000 } })
	return { thing = thing, life = life }
end
local function move(one: any, cframe: CFrame, size: number?)
	if one.life then
		one.life:Move(cframe)
		one.life:Stretch(Vector3.one * (size or 1))
	else
		one.thing:PivotTo(cframe)
	end
end

-- ─── Act 1 ──────────────────────────────────────────────────────────────────────────

local BREAK = -0.24
local shoal = {
	name = "shoal",
	at = 0.24,
	build = function(place: Any, way: Any, at: Any)
		local here = stage(way, at.t - 0.42, at)
		at.data.here = here
		for x = -160, 80, 60 do
			place:Clear((here * C(x, 96, -170)).Position, 95)
		end
		place:Clear((here * C(0, 170, -160)).Position, 95)
		at.data.shark = put(place, "deep/shoal_shark", 2.3)
		at.data.smile = put(place, "deep/shoal_smile", 2.7)
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data, here = at.data, at.data.here
		if once(at, "alarm", since, -0.54) then
			shout(place, here * C(30, 142, -140), "SHARK!!!", GOLD, 1.9, 0.28)
			place.Stage.Sound:Play("whoosh", { at = here.Position, volume = 0.8 })
		end
		if once(at, "us", since, BREAK + 0.06) then
			shout(place, here * C(-52, 176, -128), "JUST US!", AQUA, 1.5, 0.75)
			place.Stage.Sound:Play("bounce", { at = here.Position, volume = 0.8 })
			place.Stage.Fx:Burst("shatter", (here * C(0, 100, -160)).Position, { colour = AQUA, size = 4 })
		end
		local eye = place:Eye()
		-- The shark swims right across the way and snaps at the air, then it cannot keep a straight face.
		local x = -150 * (1 - soft((since + 0.85) / 0.55))
		local spot = (here * C(x, 100 + 5 * math.sin(beat * TAU), -172)).Position
		local apart = math.clamp((since - BREAK) / 0.09, 0, 1)
		move(
			data.shark,
			if since > -1.3 and apart < 1
				then toward(spot, eye) * A(0, 0, 0.09 * math.sin(beat * TAU * 1.5))
				else AWAY,
			1 + 0.8 * apart
		)
		-- They keep up with the flyer for a moment.
		local after = since - BREAK
		local up = 118 + 170 * math.clamp(after, 0, 0.7) + 260 * math.max(0, after - 0.7)
		local whole = spring((after - 0.05) / 0.2)
		move(
			data.smile,
			if after > 0.05 and after < 1.6
				then toward((here * C(6, up, -166)).Position, eye) * A(0, 0, 0.16 * math.sin(beat * TAU))
				else AWAY,
			1.9 - 0.9 * whole
		)
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

local CLICK = -0.46
local light = {
	name = "light",
	at = 0.5,
	build = function(place: Any, way: Any, at: Any)
		local side = outer(at.cframe)
		at.data.side = side
		local here = stage(way, at.t - 0.45, at)
		at.data.here = here
		for _, p in
			{ { 40, 90, -180 }, { 110, 70, -180 }, { -60, 70, -180 }, { 40, 170, -190 }, { 50, 0, -200 } }
		do
			place:Clear((here * C(side * p[1], p[2], p[3])).Position, 115)
		end
		at.data.home = here * C(side * 44, 96, -168)
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data, side, here = at.data, at.data.side, at.data.here
		if once(at, "pretty", since, -0.8) then
			place.Stage.Sound:Play("heart", { at = data.home.Position, volume = 0.6 })
		end
		if once(at, "scream", since, CLICK) then
			shout(place, here * C(-side * 52, 164, -140), "AAAAH!", GOLD, 1.9, 0.9)
			place.Stage.Sound:Play("squeak", { at = data.home.Position, volume = 1 })
			place.Stage.Fx:Burst("impact", (data.home * C(0, 0, 40)).Position, { colour = GOLD, size = 4 })
		end
		local share = soft((since + 1.15) / 0.2) * (1 - soft((since - 0.7) / 0.6))
		if share <= 0 then
			return
		end
		local eye = place:Eye()
		local dark = since < CLICK
		local after = math.max(0, since - CLICK)
		-- The lamp comes nearer, swinging, as if somebody carried it through a corridor.
		local near = 40 * (1 - soft((since + 1.1) / 0.6))
		Angler.Lend(place, {
			at = toward(data.home.Position, eye) * C(0, 3 * math.sin(beat * math.pi), -near),
			share = share,
			dark = dark,
			look = "scared",
			swing = if dark
				then 0.3 * math.sin(beat * math.pi)
				else 0.4 * math.sin(after * 17) * math.max(0, 1 - after),
			jaw = if dark then 0 else spring(after / 0.16) * (1 - 0.7 * soft((after - 0.55) / 0.4)),
			flap = if dark then 0 else 0.7 + 0.3 * math.sin(beat * TAU * 3),
			shiver = if dark then 0 else 1,
		})
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local LIT, STEP = -0.56, 0.026 -- the first jellyfish, seconds until the next
local RINGS, EACH = 3, 6
local night = {
	name = "night",
	at = 0.78,
	build = function(place: Any, way: Any, at: Any)
		local side = -outer(at.cframe)
		at.data.side = side
		local here = stage(way, at.t - 0.42, at)
		at.data.here = here
		for _, p in
			{ { 60, 80, -170 }, { 120, 60, -160 }, { -60, 50, -150 }, { 60, 160, -180 }, { 50, 0, -180 } }
		do
			place:Clear((here * C(side * p[1], p[2], p[3])).Position, 105)
		end
		at.data.home = here * C(side * 66, 86, -168)
		at.data.jellies = {}
		for ring = 1, RINGS do
			local middle = way:Up(at.t - 0.12 + ring * 0.17)
			place:Clear(middle.Position, 74)
			for index = 1, EACH do
				local a = (index - 1) / EACH * TAU + ring * 0.5
				local spot = (middle * C(math.cos(a) * 54, math.sin(a) * 54, 0)).Position
				table.insert(at.data.jellies, {
					at = spot,
					off = place:Put("deep/jelly_off", C(spot), { scale = 1.8, shadow = false, stay = true }),
					on = place:Put("deep/jelly", AWAY, { scale = 1.8, shadow = false, stay = true }),
				})
			end
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		local data, side, here = at.data, at.data.side, at.data.here
		if once(at, "dark", since, -0.76) then
			shout(place, here * C(-side * 16, 122, -130), "IT'S DARK!!", PINK, 1.35, 0.4)
			place.Stage.Sound:Play("toggle", { at = data.home.Position, volume = 0.9 })
		end
		if once(at, "glow", since, -0.34) then
			shout(place, here * C(-side * 34, 172, -140), "WE GLOW FOR YOU!", AQUA, 1.25, 0.9)
		end
		local eye = place:Eye()
		for index, one in data.jellies do
			local lit = since > LIT + index * STEP
			if index % 3 == 1 and once(at, "note" .. index, since, LIT + index * STEP) then
				place.Stage.Sound:Note(index // 3 + 1, { volume = 0.45 })
			end
			-- Lit, they swim: the bell goes up and down on the beat.
			local hop = if lit then 3 * math.sin(beat * TAU + index) else 0
			local away = one.at + Vector3.new(0, hop, 0)
			local face = toward(away, Vector3.new(eye.X, away.Y, eye.Z))
			one.on:PivotTo(if lit then face else AWAY)
			one.off:PivotTo(if lit then AWAY else face)
		end
		local share = soft((since + 1.15) / 0.3) * (1 - soft((since - 0.7) / 0.7))
		if share <= 0 then
			return
		end
		local bright = since > -0.3
		local after = math.max(0, since + 0.3)
		Angler.Lend(place, {
			at = toward(data.home.Position, eye)
				* C(0, if bright then 9 * math.abs(math.sin(after * 8)) else 0, 0),
			share = share,
			look = if bright then "glad" else "scared",
			lamp = if bright then "on" else "off",
			jaw = if bright
				then 0.4 + 0.2 * math.sin(beat * TAU)
				else 0.12 * math.abs(math.sin(beat * TAU * 3)),
			swing = 0.12 * math.sin(beat * TAU),
			flap = if bright then 0.6 + 0.4 * math.sin(beat * TAU * 2) else 0.5,
			shiver = if bright then 0 else 1,
		})
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

local guide = {
	name = "guide",
	at = 0.5,
	down = true,
	build = function(place: Any, way: Any, at: Any)
		at.data.way = way
		local side = outer(at.cframe)
		at.data.side = side
		for t = -1.2, 1.4, 0.2 do
			place:Clear((way:Down(at.t + t) * C(side * 76, 0, -110)).Position, 110)
		end
		at.data.arrow = put(place, "deep/shoal_arrow", 2)
		-- His night lights come along, two on each side.
		at.data.lights = {}
		for index = 1, 4 do
			at.data.lights[index] =
				place:Put("deep/jelly", AWAY, { scale = 1.5, shadow = false, stay = true })
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		local data, side = at.data, at.data.side
		if since < -2.1 or since > 1.7 then
			move(data.arrow, AWAY)
			for _, light in data.lights do
				light:PivotTo(AWAY)
			end
			return
		end
		local here = data.way:Down(at.t + math.clamp(since, -2.4, 1.8))
		local share = soft((since + 2.1) / 0.3) * (1 - soft((since - 1.2) / 0.5))
		if once(at, "brave", since, -0.75) then
			shout(place, here * C(side * 20, 58, -140), "I'LL LIGHT THE WAY!", GOLD, 1.05, 1.2)
			place.Stage.Sound:Play("fanfare", { at = here.Position, volume = 0.5 })
		end
		local ahead = 300 * (1 - soft((since + 2) / 1.2)) - 260 * soft((since - 0.7) / 0.9)
		local sway = math.sin(beat * math.pi)
		-- He swims beside the flyer and looks back at them, proud; upright in the picture, his lamp towards the middle.
		local spot = here * C(side * 66, -16 + 5 * sway, -112 + ahead)
		Angler.Lend(place, {
			at = spot * A(0.05, -side * 0.5, 0.08 * sway),
			share = share,
			look = "glad",
			jaw = 0.3 + 0.15 * math.sin(beat * TAU),
			swing = 0.1 * sway,
			flap = 0.4 + 0.5 * math.sin(beat * TAU * 1.5),
		})
		for index, light in data.lights do
			local s = if index % 2 == 0 then 1 else -1
			local spot = here
				* C(
					s * (48 + index * 4),
					-34 - index * 6 + 5 * math.sin(beat * TAU + index),
					-96 - index * 14 + ahead
				)
			light:PivotTo(spot * A(-0.2, 0, 0.12 * s))
		end
		-- The arrow lies like a sign on a road, its tip away from the flyer.
		move(
			data.arrow,
			here * C(-side * 38, 46 + 3 * sway, -150 + ahead * 0.6) * A(0.8, 0, 0),
			1 + 0.06 * math.sin(beat * TAU)
		)
	end,
}

Moments.List = { shoal, light, night, guide }

return Moments
