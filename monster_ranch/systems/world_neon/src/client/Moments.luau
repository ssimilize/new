--[[
	Moments of Neon Stage. Everything follows the course clock (`since` = seconds until the flyer is there, negative before)
	and the beat. 22 studs around the way stay free.

		act 1 (0.22)  lights     a tunnel of light sticks as high as houses; the wave runs through it with the flyer
		act 2 (0.5)   choir      nine voices, one microphone; the flyer goes right over their heads
		act 3 (0.72)  high note  the singer comes along beside the flyer and holds one note; it goes up the way in rings
		roof (0.86)   the roof    a petal of the roof slides open just in time, up and on the way home
		home (0.5)    encore     a heart of light sticks as high as a house beats around the way, and the singer waves
]]

local Idol = require(script.Parent.Idol)
local Roof = require(script.Parent.Roof)

type Any = any

local TAU = 2 * math.pi

local Moments = {}
Moments.Calm = function(): boolean -- the same: reduced motion
	return false
end
Moments.Say = function(english: string): string -- init.luau puts the player's language here
	return english
end

local PINK = Color3.fromRGB(255, 60, 160)
local COLOURS = { "pink", "cyan", "gold" }

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Once per flight, when the clock passes `when`.
local function once(at: Any, key: string, since: number, when: number): boolean
	if since >= when and since < when + 0.5 and not at.data[key] then
		at.data[key] = true
		return true
	end
	return false
end

local function title(place: Any, at: Any, words: string, up: number, colour: Color3)
	place.Stage.Fx:Pop(
		Moments.Say(words),
		at.cframe * CFrame.new(0, up, 0),
		{ colour = colour, size = 1.3, life = 1.1 }
	)
end

-- ─── Act 1 ──────────────────────────────────────────────────────────────────────────

local ROWS, STICKS = 3, 7
local lights = {
	name = "lights",
	at = 0.22,
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 95)
		at.data.sticks = {}
		for row = 1, ROWS do
			for index = 1, STICKS do
				table.insert(at.data.sticks, {
					row = row,
					index = index,
					thing = place:Put(
						"neon/stick_" .. COLOURS[(row + index % 2) % 3 + 1],
						at.cframe,
						{ scale = 0.75, shadow = false }
					),
				})
			end
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		if once(at, "cheer", since, -0.7) then
			place.Stage.Sound:Play("cheer", { at = at.cframe.Position, volume = 0.7 })
		end
		for _, one in at.data.sticks do
			local z = (one.row - (ROWS + 1) / 2) * 40 -- behind the middle is +z: the flyer comes from there
			local a = one.index / STICKS * TAU + (one.row % 2) * TAU / STICKS / 2 + since * 0.25
			-- They lie flat until the flyer is near, stand up one row after the other and wave on.
			local up = soft((since + 1.5 - (ROWS - one.row) * 0.12) / 0.5)
			local wave = math.sin(beat * math.pi - one.row * 0.8) * 0.3
			one.thing:PivotTo(
				at.cframe
					* CFrame.new(0, 0, z)
					* CFrame.Angles(0, 0, a)
					* CFrame.new(0, 74, 0)
					* CFrame.Angles(math.pi - (1 - up) * 1.5, 0, wave * up)
			)
		end
	end,
}

-- ─── Act 2 ──────────────────────────────────────────────────────────────────────────

local VOICES = 9
local COATS = {
	Color3.fromRGB(255, 176, 218),
	Color3.fromRGB(160, 232, 255),
	Color3.fromRGB(255, 232, 150),
	Color3.fromRGB(208, 184, 255),
	Color3.fromRGB(176, 255, 214),
}
local choir = {
	name = "choir",
	at = 0.5,
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 100)
		-- A flying stage under the way, turned like the way itself: who climbs sees all of them from the front.
		at.data.home = at.cframe * CFrame.new(0, -56, -34)
		place:Clear(at.data.home.Position, 60)
		place:Put("neon/record", at.data.home, { scale = 1.6, shadow = false })
		at.data.mic = place:Put("neon/mic", at.data.home, { scale = 0.4, shadow = false })
		at.data.voices = {}
		for index = 1, VOICES do
			at.data.voices[index] = place:Put("neon/voice", at.data.home, {
				scale = 3,
				shadow = false,
				colour = COATS[index % #COATS + 1],
			})
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 4 or since < -8 then
			return
		end
		for index = 0, 7 do
			if once(at, "note" .. index, since, -1.2 + index * 0.25) then
				place.Stage.Sound:Note(index, { volume = 0.6, grid = 0.25 })
			end
		end
		local home = at.data.home
		at.data.mic:PivotTo(
			home
				* CFrame.new(0, -12, 36)
				* CFrame.Angles(math.sin(beat * math.pi) * 0.1, 0, math.cos(beat * math.pi) * 0.1)
		)
		for index, thing in at.data.voices do
			-- Four in front, five behind on their toes, the microphone before them all. They push: every beat another
			-- one leans in.
			local turn = (index - 1) / VOICES * TAU
			local lead = math.max(0, math.cos(turn - beat * 0.5 * math.pi)) ^ 3
			local front = index <= 4
			local a = if front then (index - 2.5) * 0.52 else (index - 7) * 0.5
			local r = (if front then 19 else 5) + 5 * lead
			local step = if front then 0 else 11
			local hop = math.abs(math.sin(beat * math.pi + index)) * (1.5 + 4 * lead)
			thing:PivotTo(
				home
					* CFrame.new(math.sin(a) * (if front then 34 else 42), hop + step, r)
					* CFrame.Angles(0, 0, math.sin(beat * math.pi + index) * 0.12)
			)
		end
	end,
}

-- ─── Act 3 ──────────────────────────────────────────────────────────────────────────

local RINGS = 5
local HEADROOM = 84 -- studs from her feet to the roof over her ears
local note = {
	name = "high note",
	at = 0.72,
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 100)
		-- On the outer side of the way there is more room.
		local right = at.cframe.RightVector
		local out = at.cframe.Position * Vector3.new(1, 0, 1)
		at.data.side = if right:Dot(out) > 0 then 1 else -1
		for ahead = -40, 260, 60 do
			place:Clear((at.cframe * CFrame.new(at.data.side * 100, -20, -ahead)).Position, 165)
		end
		at.data.rings = {}
		for index = 1, RINGS do
			at.data.rings[index] =
				place:Put("neon/wave", at.cframe, { scale = 0.61 + 0.02 * index, shadow = false })
		end
	end,
	step = function(place: Any, at: Any, since: number)
		if since > 4 or since < -8 then
			return
		end
		if once(at, "title", since, -0.8) then
			title(place, at, "HIGHER!", 26, PINK)
			place.Stage.Sound:Play("rocket", { at = at.cframe.Position, volume = 0.5 })
		end
		if once(at, "top", since, 0) then
			place.Stage.Camera:Kick({ fov = 4 })
			if not Moments.Calm() then
				place.Stage.Fx:Wave(at.cframe.Position, { size = 6, normal = at.cframe.LookVector })
			end
		end
		-- She leaves her tower, flies ahead of the flyer for a while, half as fast as they are, and goes back.
		local share = soft((since + 2) / 0.9) * (1 - soft((since - 1) / 1.5))
		local ahead = 62 + math.clamp(since + 0.6, 0, 1.6) * 90
		-- She stays under the roof: there she waves, and the flyer goes on.
		local there = at.cframe * CFrame.new(at.data.side * 104, -62, -ahead)
		local high = Roof.Under(place, (there.Position * Vector3.new(1, 0, 1)).Magnitude) - HEADROOM
		Idol.Lend(place, there + Vector3.new(0, math.min(0, high - there.Y), 0), share)
		for index, thing in at.data.rings do
			-- One after the other from her mouth up the way.
			local t = ((since * 0.9 + index / RINGS) % 1)
			local shown = if since > -1.6 and since < 1.4 then 0 else 4000
			thing:PivotTo(at.cframe * CFrame.new(0, -shown, 20 - 160 * t) * CFrame.Angles(0, 0, index))
		end
	end,
}

-- ─── The way home ───────────────────────────────────────────────────────────────────

local HEART = 24
local function heart(t: number): (number, number)
	local a = t * TAU
	local x = 16 * math.sin(a) ^ 3
	local y = 13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)
	return x, y + 3.4
end
local encore = {
	name = "encore",
	at = 0.5,
	down = true,
	build = function(place: Any, _: Any, at: Any)
		place:Clear(at.cframe.Position, 130)
		local right = at.cframe.RightVector
		at.data.side = if right:Dot(at.cframe.Position * Vector3.new(1, 0, 1)) > 0 then 1 else -1
		place:Clear((at.cframe * CFrame.new(at.data.side * 120, 0, -80)).Position, 120)
		at.data.sticks = {}
		for index = 1, HEART do
			at.data.sticks[index] = place:Put(
				"neon/stick_" .. COLOURS[index % 2 * 2 + 1],
				at.cframe,
				{ scale = 0.8, shadow = false }
			)
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -8 then
			return
		end
		if once(at, "title", since, -0.9) then
			title(place, at, "ENCORE!", 46, PINK)
			place.Stage.Sound:Play("cheer", { at = at.cframe.Position, volume = 0.8 })
		end
		if once(at, "through", since, 0) then
			if not Moments.Calm() then
				place.Stage.Fx:Wave(at.cframe.Position, { size = 7, normal = at.cframe.LookVector })
			end
			place.Stage.Sound:Play("heart", { at = at.cframe.Position, volume = 0.7 })
		end
		-- It beats, and it only becomes a heart when somebody comes: before that the sticks turn in a ring.
		local form = soft((since + 1.9) / 0.6)
		local size = 6 * (1 + 0.07 * math.max(0, math.cos(beat * TAU)))
		local function spot(t: number): Vector3
			local x, y = heart(t)
			local a = t * TAU + beat * 0.2
			return Vector3.new(math.sin(a) * 15, math.cos(a) * 15, 0):Lerp(Vector3.new(x, y, 0), form) * size
		end
		for index, thing in at.data.sticks do
			local t = (index - 0.5) / HEART
			local from, to = spot(t - 0.5 / HEART), spot(t + 0.5 / HEART)
			local along = to - from
			-- A stick stands on its foot at 0 and shows up.
			thing:PivotTo(at.cframe * CFrame.new(from) * CFrame.Angles(0, 0, math.atan2(-along.X, along.Y)))
		end
		local share = soft((since + 2.2) / 0.8) * (1 - soft((since - 0.6) / 1.2))
		Idol.Lend(place, at.cframe * CFrame.new(at.data.side * 146, -60, -70), share)
	end,
}

-- ─── The roof ───────────────────────────────────────────────────────────────────────

local function roof(down: boolean): any
	return {
		name = "roof",
		at = 0.86,
		down = down,
		build = function(place: Any, way: Any, at: Any)
			local t, spot = Roof.Crossing(place, way, down)
			if not t or not spot then
				return
			end
			at.data.off = t - at.t
			Roof.Gate(place, spot)
			at.data.petal = place:Put("neon/roof", Roof.Petal(place, 0), { shadow = false })
		end,
		step = function(place: Any, at: Any, since: number)
			local petal = at.data.petal
			if not petal then
				return
			end
			local left = since - at.data.off
			local wait = if down then -0.75 else -0.6
			if once(at, "open", left, wait) then
				place.Stage.Sound:Play("rocket", { at = at.cframe.Position, volume = 0.35 })
			end
			petal:PivotTo(Roof.Petal(place, soft((left - wait) / 0.4)))
		end,
	}
end

Moments.List = {}
for index, one in { lights, choir, note, encore, roof(false), roof(true) } do
	Moments.List[index] = one
end

return Moments
