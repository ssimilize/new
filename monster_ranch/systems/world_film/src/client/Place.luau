--[[
	Film City: an old cartoon that somebody has wound up again. Everything is ink and paper; only the player, the pets and
	the stars have a colour (Cel.AIR takes the grey filter off as long as somebody is in here).

	It is night, the lamps are on, and the city makes music. The tower: four houses on each other's heads, the palace, the baker,
	the watchman, the clock; they dance, a wave runs up through them on the beat, and when somebody comes near they throw their
	arms up. Around it streets that have come loose, behind the way houses on legs that march past, and search lights. All of it
	is wound on one reel (Reel.luau). Everything moves in the twelve drawings a second of the old film. The rule of the world:
	the film skips. Now and then by itself, and always when the flyer hits a torn frame: the picture stands, jumps, and scratches
	run through it.
]]

local Cel = require(game:GetService("ReplicatedStorage").Systems.WorldFilm.Cel)

local Moments = require(script.Parent.Moments)
local Reel = require(script.Parent.Reel)

type Any = any

local TAU = 2 * math.pi
local HOUSES = { "film/house_cinema", "film/house_baker", "film/house_night", "film/house_clock" }
-- Where its shoulders are, and what it does with its arms: rest, swing in radians, beats.
local ARMS = {
	{ 46, 34, 14, 0.5, 0.35, 2 }, -- the palace shows people in
	{ 44, 44, 4, -0.5, 0.5, 1 }, -- the baker kneads
	{ 40, 52, 4, 0.1, 0.25, 4 }, -- the watchman holds his tie
	{ 32, 44, 14, 0.7, 0.6, 1 }, -- the clock swings with every beat
}

-- The old film has twelve pictures a second.
local function drawn(x: number): number
	return math.floor(x * 6) / 6
end

local function tower(place: Any)
	local tall = (place.Height - 24) / #HOUSES
	local size = tall / 100
	place.Data.houses = {}
	for index, name in HOUSES do
		local home = place:At(0, index * 0.13, 0, 8 + (index - 1) * tall)
		local house = {
			home = home.Position,
			turn = index * 1.3,
			size = size * (1 + 0.04 * (index % 2)),
			up = 0,
			row = ARMS[index],
			arms = {},
		} :: Any
		house.thing = place:Put(name, home, { scale = house.size, shadow = false, stay = true })
		for side = 1, 2 do
			house.arms[side] = place:Put("film/arm", home, { scale = size, shadow = false, stay = true })
		end
		place.Data.houses[index] = house
	end
end

-- They dance, a quarter of a beat later from storey to storey, and turn to whoever flies here. Whoever comes near gets both arms.
local function dance(place: Any, beat: number, dt: number)
	local eye = place:Eye()
	local b = drawn(beat)
	for index, house in place.Data.houses or {} do
		local away = eye - house.home
		if math.abs(away.Y) > 1100 then
			continue
		end
		local late = b - index * 0.25
		local want = math.atan2(away.X, away.Z)
		local left = (want - house.turn + math.pi) % TAU - math.pi
		house.turn += left * math.min(1, dt * 3)
		local close = math.abs(away.Y - 60) < 190
		house.up += ((if close then 1 else 0) - house.up) * math.min(1, dt * 7)
		-- The feet stay where they are, the head goes left and right; on every beat a bend of the knees.
		local bend = math.abs(math.sin(late * math.pi))
		local base = CFrame.new(house.home + Vector3.yAxis * 3 * bend * (1 + house.up))
			* CFrame.Angles(0, house.turn + 0.1 * math.sin(late / 2 * TAU), 0)
			* CFrame.Angles(0, 0, 0.045 * math.sin(late / 2 * TAU))
		house.thing:PivotTo(base)
		local row, size = house.row, house.size
		for index2, arm in house.arms do
			local side = index2 * 2 - 3
			local swing = math.sin((late / row[6] + (if side > 0 then 0 else 0.5)) * TAU)
			local rest = row[4] + row[5] * swing
			local cheer = 1.05 + 0.22 * math.sin(late * TAU)
			arm:PivotTo(
				base
					* CFrame.new(row[1] * size * side, row[2] * size, row[3] * size)
					* CFrame.Angles(0, if side < 0 then math.pi else 0, 0)
					* CFrame.Angles(0, 0, rest + (cheer - rest) * house.up)
			)
		end
	end
end

local FOLK = { "cat", "bulldog", "frog", "teapot", "postbox", "flower", "alarm", "phone" }
local STUFF = { "lamp", "gramophone", "hydrant" }

-- Somebody at home. Upside down or not: they look at the flyer.
local function guest(place: Any, name: string, cframe: CFrame, scale: number)
	local thing, life = place:Put("film/" .. name, cframe, {
		scale = scale,
		shadow = false,
		live = { sway = 7, breathe = 0.05, period = 2, phase = scale, poses = 12 },
	})
	place:Watch(thing, { life = life, near = 200, hop = 3 * scale, tilt = 0.3 })
end

-- One street for each hundred and twenty studs, on the side the one below it is not.
local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 120))
	for index = 1, count do
		local size = rng:Float(1.5, 1.9)
		local cframe = place:At(
			0.12 + (index - 0.5) / count * 0.78,
			index * 0.382 + 0.2,
			rng:Float(112, 176 - 18 * size)
		)
		place:Put("film/street", cframe, {
			scale = size,
			shadow = false,
			live = { bob = 1.5, sway = 2, period = 8, poses = 12, far = 700 },
		})
		place:Put("film/hut", cframe * CFrame.new(-8 * size, 0, -4 * size), {
			scale = size * 1.4,
			shadow = false,
			live = { sway = 5, breathe = 0.04, period = 2, poses = 12 },
		})
		guest(place, FOLK[(index + 5) % #FOLK + 1], cframe * CFrame.new(4 * size, 0.2, 5 * size), size * 2)
		place:Put("film/" .. STUFF[index % #STUFF + 1], cframe * CFrame.new(-6 * size, 0.2, 9 * size), {
			scale = size * 1.4,
			shadow = false,
			live = { sway = 3, period = 4, poses = 12 },
		})
	end
end

local AWAY = CFrame.new(0, 0, 40000) -- aside, not below: who falls looks down, and what lies far below is still drawn
local BEAM = 2.6 -- times the recipe: 5 wide at the lamp, 30 after 160 studs
local function wide(far: number): number
	return BEAM * 5 + far * 25 / 160
end

-- Far out: search lights that look for somebody, steam, ducks on their way home, and the march of the houses.
local function far(place: Any)
	local data = place.Data
	data.lights = {}
	for index = 1, place:Few(3) do
		local home = place:At(0.02 + index * 0.24, index * 0.382 + 0.1, 372)
		data.lights[index] = {
			home = home,
			phase = index * 1.7,
			lamp = place:Put("film/searchlight", home, { scale = 9, shadow = false, stay = true }),
			beam = place:Put("film/beam", home, { scale = BEAM, shadow = false, stay = true }),
		}
		place:Put("film/steam", home * CFrame.new(0, -4, 0), {
			scale = 3.6,
			shadow = false,
			live = { breathe = 0.04, period = 16, poses = 12, far = 900 },
		})
	end
	data.march = {}
	for index = 1, place:Few(4) do
		data.march[index] = {
			at = index,
			thing = place:Put(
				if index % 2 == 0 then "film/block_bowler" else "film/block_chimney",
				place:At(0.2 * index, 0, 378),
				{ scale = 4.4, shadow = false, stay = true }
			),
		}
	end
	for index = 1, place:Few(3) do
		local cframe = place:At(0.12 + index * 0.22, index * 0.29 + 0.05, if index % 2 == 0 then 165 else 318)
		local thing, life = place:Put("film/duck", cframe, {
			scale = 3,
			shadow = false,
			live = { bob = 7, drift = 9, sway = 10, period = 8, poses = 12, far = 900 },
		})
		place:Watch(thing, { life = life, near = 260, turn = 2 })
	end
end

local function lively(place: Any, beat: number, dt: number)
	dance(place, beat, dt)
	local b = drawn(beat)
	local eye = place:Eye()
	local data = place.Data
	local mark = data.mark or eye.Y
	if math.abs(eye.Y - mark) > 12 or not data.mark then
		data.falls, data.mark = eye.Y < mark, eye.Y
	end
	for _, one in data.lights or {} do
		-- They sweep, and hold still on whoever comes near.
		local away = eye - one.home.Position
		local sweep = CFrame.new(one.home.Position + Vector3.yAxis * 50)
			* CFrame.Angles(0, one.phase + 0.7 * math.sin(b / 16 * TAU + one.phase), 0)
			* CFrame.Angles(-0.7 + 0.35 * math.sin(b / 12 * TAU + one.phase * 2), 0, 0)
		local from = sweep.Position
		if away.Magnitude < 420 and away.Magnitude > 140 then
			-- They point past whoever flies there, on the side where that one does not look: under who climbs, over who
			-- falls. A cone across the whole picture is a grey wall with a hard edge.
			local past = (wide(away.Magnitude) + 150) * (if data.falls then 1 else -1)
			sweep = CFrame.lookAt(from, from - (eye + Vector3.yAxis * past - from))
		end
		-- From inside a cone one sees its open end as a hard edge across the picture: then it is off.
		local seen = sweep:PointToObjectSpace(eye)
		local inside = seen.Z > 0
			and seen.Z < BEAM * 160
			and math.sqrt(seen.X ^ 2 + seen.Y ^ 2) < wide(seen.Z) + 10
		one.beam:PivotTo(if inside then AWAY else sweep)
	end
	-- One step a beat, left and right; the whole street goes round in ninety-six beats.
	local step = math.floor(beat) + math.clamp(beat % 1 / 0.4, 0, 1)
	for _, one in data.march or {} do
		local tread = math.abs(math.sin(beat * math.pi))
		one.thing:PivotTo(
			place:At(0.06 + 0.21 * one.at, one.at * 0.29 + step / 96, 378)
				* CFrame.new(0, 26 + 7 * tread, 0)
				* CFrame.Angles(0, 0, 0.09 * math.sin((step + one.at) * math.pi))
		)
	end
end

-- ─── The film skips ─────────────────────────────────────────────────────────────────

local Film = { bump = 0, last = 0 }

-- Is the flyer (the camera) between the floor and the ceiling of this place?
local function inside(place: Any): boolean
	local y = place:Eye().Y
	return y > place.Floor - 4 and y < place.Top
end

local function step(place: Any, beat: number, dt: number)
	local data = place.Data
	local on = inside(place)
	if on ~= (data.air ~= nil) then
		if on then
			data.air = place.Stage.Light:Push("film.colour", Cel.AIR, 0.25)
		else
			data.air:Release(0.25)
			data.air = nil
		end
	end
	if not data.owned then
		data.owned = true
		place:Own(function()
			if data.air then
				data.air:Release(0.25)
				data.air = nil
			end
			data.owned = nil
		end)
	end
	lively(place, beat, dt)
	if not on then
		return
	end
	-- By itself: a blink of the lamp every eighth beat. After a hit: the picture burns.
	local turn = math.floor(beat / 8)
	if turn ~= Film.last then
		Film.last = turn
		place.Stage.Fx:Flash(Color3.fromRGB(244, 239, 226), 0.12, 0.16)
	end
	if Film.bump > 0 then
		Film.bump = 0
		place.Stage.Freeze(0.09)
		place.Stage.Fx:Flash(Color3.fromRGB(255, 214, 140), 0.3, 0.55)
		place.Stage.Sound:Play("rip", { volume = 0.9 })
		local burnt = place.Stage.Light:Push(
			"film.burn",
			{ exposure = 1.1, grain = 1, contrast = 0.6, vignette = 0.8 },
			0.02
		)
		burnt:Release(0.55)
	end
end

return {
	Id = "film",

	Floor = Reel.Build,
	Gate = Reel.Gate,
	Burst = Reel.Burst,
	FloorStep = Reel.Step,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
	end,
	Step = step,

	-- From far away: the reel and its two eyes, the four houses. At most 12 parts, both together.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			place:Put("film/reel", place:At(0, 0, 0), { scale = 2.6, shadow = false })
			for side = -1, 1, 2 do
				place:Put("film/eyeball", place:At(0, side * 0.2, 213) * CFrame.Angles(-math.pi / 2, 0, 0), {
					scale = 2.6,
					shadow = false,
				})
			end
			return
		end
		local tall = (place.Height - 24) / #HOUSES
		for index, name in HOUSES do
			place:Put(
				name,
				place:At(0, index * 0.13, 0, 8 + (index - 1) * tall),
				{ scale = tall / 100, shadow = false }
			)
		end
	end,

	Moments = Moments.List,

	-- The flyer touched a torn frame (init.luau hears it).
	Bump = function()
		Film.bump = 1
	end,

	Items = {
		star = "film/star",
		ring = "film/ring",
		glow = "film/glow",
		hazard = "film/skip",
		nest = "film/nest",
		cell = "film/cell",
	},
}
