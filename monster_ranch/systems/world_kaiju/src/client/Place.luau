--[[
	Kaiju Bay: a film about monsters, up in the sky, and everybody plays along. A tower of flats without end, a railway winds
	around it, faces in its windows. Around it blocks of streets with a tunnel in their belly, pools with somebody giant in
	them, houses that hold on to their roofs; behind the way the largest of all, as high as a hill, in suits of cardboard.
	Helicopters with lamps between them. Scraps of paper and sparks all the way.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)

type Any = any

local STOREY = 50
local RISE, PIECES = 22, 12 -- a piece of the railway, and how many make a turn

local SCRAP, SPARK = Color3.fromRGB(246, 208, 150), Color3.fromRGB(255, 168, 70)

local INKLESS = 330 -- studs: from there on a line of ink on the tower is thinner than a point of the screen
local CAST = {
	{ body = "kaiju/cat", arm = "kaiju/cat_arm", face = "kaiju/face_happy" },
	{ body = "kaiju/duck", arm = "kaiju/duck_arm", face = "kaiju/face_beak" },
	{ body = "kaiju/bun", arm = "kaiju/bun_arm", face = "kaiju/face_gasp" },
}

local function tower(place: Any)
	local count = math.max(1, math.floor(place.Height / STOREY + 0.5))
	local scale = place.Height / count / STOREY
	for index = 0, count - 1 do
		local cframe = place:At(index / count, index / 16, 0)
		Far.Put(place, "kaiju/storey", cframe, { scale = scale, shadow = false, dim = INKLESS })
		place:Put(if index % 4 == 1 then "kaiju/window_face" else "kaiju/window", cframe, {
			scale = scale,
			shadow = false,
		})
	end
	local steps = math.floor(place.Height / RISE + 0.5)
	scale = place.Height / steps / 20 -- the recipe rises 20
	for index = 0, steps - 1 do
		Far.Put(place, "kaiju/rail", place:At(index / steps, index / PIECES, 66 * scale), {
			scale = scale,
			shadow = false,
			dim = INKLESS,
		})
	end
	place.Data.rail = { steps = steps, scale = scale }
	-- Two trains on it, one engine and two carriages each (Step drives them).
	place.Data.trains = {}
	for train = 1, place:Few(2) do
		local cars = {}
		for car = 1, 3 do
			cars[car] = place:Put(if car == 1 then "kaiju/loco" else "kaiju/wagon", place:At(0, 0, 66), {
				scale = 1.35,
				shadow = false,
			})
		end
		place.Data.trains[train] = { cars = cars, start = train * 0.47 }
	end
end

-- Somebody giant: sits, waves with one arm, and turns to whoever flies past (`look`, every frame).
local function giant(place: Any, who: number, cframe: CFrame, scale: number, side: number)
	local cast = CAST[(who - 1) % #CAST + 1]
	local pieces = {}
	local function put(name: string, offset: CFrame, live: Any)
		live.far = 900
		local thing, life =
			Far.Put(place, name, cframe * offset, { scale = scale, shadow = false, live = live })
		if life then
			table.insert(pieces, { thing = thing, offset = offset })
		end
	end
	put(cast.body, CFrame.identity, { breathe = 0.012, period = 4, phase = 0 })
	put(cast.face, CFrame.identity, { breathe = 0.012, period = 4, phase = 0 })
	for x = -1, 1, 2 do
		put(
			cast.arm,
			CFrame.new(x * 5.8 * scale, 9.6 * scale, 1.9 * scale)
				* CFrame.Angles(0, 0, -x * (if x == side then 0.35 else 0.95)),
			if x == side then { swing = 24, period = 2, phase = who * 0.3 } else { swing = 6, period = 4 }
		)
	end
	place.Data.giants = place.Data.giants or {}
	table.insert(
		place.Data.giants,
		{ home = cframe, pieces = pieces, turn = 0, near = 130 + 45 * scale, up = 0 }
	)
end

local function look(place: Any, eye: Vector3, dt: number)
	for _, one in place.Data.giants or {} do
		local to = one.home:PointToObjectSpace(eye)
		local seen = to.Magnitude < one.near
		if not seen and one.turn == 0 and one.up == 0 then
			one.seen = false
			continue
		end
		-- As far as a neck goes; and a start when they notice.
		local want = if seen then math.clamp(math.atan2(to.X, to.Z), -0.75, 0.75) else 0
		one.turn += (want - one.turn) * math.min(1, dt * 7)
		one.up = if seen and not one.seen then 1 else math.max(0, one.up - dt * 1.8)
		one.seen = seen
		if not seen and math.abs(one.turn) < 0.002 then
			one.turn = 0
		end
		local now = one.home
			* CFrame.new(0, 5 * math.sin(one.up * math.pi), 0)
			* CFrame.Angles(0, one.turn, 0)
		for _, piece in one.pieces do
			piece.thing.life:Move(now * piece.offset)
		end
	end
end

-- A helicopter: its blades turn by themselves, its lamp shines on something below.
local function copter(place: Any, cframe: CFrame, scale: number, lamp: boolean?)
	Far.Put(place, "kaiju/copter", cframe, {
		scale = scale,
		shadow = false,
		live = { sway = 5, period = 5, phase = scale, far = 600 },
	})
	Far.Put(place, "kaiju/rotor", cframe * CFrame.new(0, 6 * scale, 0), {
		scale = scale,
		shadow = false,
		live = { spin = 1, period = 0.5, phase = scale, far = 600 },
	})
	if lamp then
		Far.Put(
			place,
			"kaiju/beam",
			cframe * CFrame.new(0, -4 * scale, 2 * scale) * CFrame.Angles(-0.35, 0, 0),
			{
				scale = scale,
				shadow = false,
				live = { swing = 16, period = 8, phase = scale, far = 600 },
			}
		)
	end
end

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 62))
	for index = 1, count do
		local size = rng:Float(1.05, 1.4)
		local share = 0.07 + (index - 0.5) / count * 0.86
		local cframe = place:At(share, index * 0.382 + 0.1, rng:Float(116, 176 - 20 * size))
		local kind = index % 4
		if kind == 1 then
			Far.Put(
				place,
				"kaiju/block",
				cframe,
				{ scale = size * 0.92, live = { bob = 1.5, period = 8, far = 500 } }
			)
			copter(
				place,
				cframe * CFrame.new(-16 * size, 58 * size, 6 * size) * CFrame.Angles(0, 0.4, 0),
				size * 0.95,
				true
			)
		elseif kind == 2 then
			-- A pool, somebody giant in it, a ship between their feet.
			Far.Put(place, "kaiju/pool", cframe, { scale = size * 0.44, shadow = false })
			giant(
				place,
				index,
				cframe * CFrame.new(0, 1.4 * size, -4 * size),
				size * 1.42,
				if index % 8 == 2 then 1 else -1
			)
			Far.Put(
				place,
				"kaiju/ship",
				cframe * CFrame.new(11 * size, 5.4 * size, 12 * size) * CFrame.Angles(0, -0.9, 0),
				{
					scale = size * 0.75,
					shadow = false,
					live = { sway = 9, bob = 0.6, period = 3, far = 400 },
				}
			)
		elseif kind == 3 then
			-- Two houses who have had enough and are on their way.
			for side = -1, 1, 2 do
				local own = cframe
					* CFrame.new(side * 15 * size, side * 7 * size, -side * 5)
					* CFrame.Angles(0, -side * 0.3, side * 0.08)
				local live = { hop = 3.4, period = 1, phase = 0.25 + side * 0.25, far = 500 }
				Far.Put(place, "kaiju/house", own, { scale = size * 1.12, shadow = false, live = live })
				Far.Put(place, "kaiju/roof", own * CFrame.new(0, 13.6 * size * 1.12, 0), {
					scale = size * 1.12,
					shadow = false,
					live = { hop = 7, period = 1, phase = 0.25 + side * 0.25, far = 500 },
				})
			end
		else
			copter(place, cframe * CFrame.new(0, 14 * size, 0), size * 2, true)
			Far.Put(
				place,
				"kaiju/house",
				cframe * CFrame.new(0, -44 * size, 16 * size) * CFrame.Angles(0, 0.2, 0),
				{
					scale = size * 1.2,
					shadow = false,
					live = { hop = 3, period = 1, far = 500 },
				}
			)
		end
	end
end

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 58))
	for index = 1, count do
		local share = 0.03 + (index - 0.5) / count * 0.86
		local size = rng:Float(2.2, 3)
		local cframe = place:At(share, index * 0.382 + 0.3, 346 + 10 * size + rng:Float(0, 44))
		local kind = index % 3
		if kind == 1 then
			-- As high as a hill, a block of streets for a stool.
			giant(place, index, cframe * CFrame.new(0, 2, 0), size * 1.85, if index % 2 == 0 then 1 else -1)
			Far.Put(
				place,
				"kaiju/pool",
				cframe * CFrame.new(0, -8, 0),
				{ scale = size * 0.5, shadow = false }
			)
		elseif kind == 2 then
			Far.Put(place, "kaiju/block", cframe, { scale = size * 0.95, shadow = false })
		else
			-- A tower of rubber that nobody has sneezed at yet.
			local at = cframe * CFrame.new(0, -44, 0)
			for floor = 1, 4 do
				at = at * CFrame.Angles(0, 0, 0.05 * math.sin(floor * 2 + index))
				Far.Put(
					place,
					if floor == 4 then "kaiju/floor_top" else "kaiju/floor",
					at,
					{ scale = 1.7, shadow = false }
				)
				at = at * CFrame.new(0, 16.4 * 1.7, 0)
			end
		end
	end
end

local function air(place: Any)
	for index = 1, place:Few(3) do
		local outer = index % 2 == 0
		copter(
			place,
			place:At(0.1 + index * 0.25, index * 0.31 + 0.22, if outer then 326 else 164)
				* CFrame.Angles(0, 0.7, 0),
			if outer then 3.4 else 1.9,
			outer
		)
	end
end

-- ─── Every frame ────────────────────────────────────────────────────────────────────

local ROOM = Vector3.new(96, 62, 56)
local AHEAD = 34 -- studs in front of the lens

-- Scraps of cardboard and sparks fly with the lens and against it.
local function weather(place: Any, on: boolean)
	local data = place.Data
	if on and not data.scraps then
		local room = Instance.new("Part")
		room.Name = "Scraps"
		room.Anchored, room.CanCollide, room.CanQuery, room.CanTouch = true, false, false, false
		room.CastShadow, room.Transparency, room.Size = false, 1, ROOM
		room.Parent = place.Folder
		local fx = place.Stage.Fx
		data.scraps = {
			room = room,
			loops = {
				fx:Loop("petals", room, { colour = SCRAP, size = 4.2, count = 6, ride = true }),
				fx:Loop("embers", room, { colour = SPARK, size = 2.6, count = 7, ride = true }),
			},
		}
		if not data.owned then
			data.owned = true
			place:Own(function()
				weather(place, false)
				data.owned = nil
			end)
		end
	elseif not on and data.scraps then
		for _, loop in data.scraps.loops do
			loop:Stop()
		end
		data.scraps.room:Destroy()
		data.scraps = nil
	end
end

local function blow(place: Any, eye: Vector3, dt: number)
	local scraps = place.Data.scraps
	local lens = workspace.CurrentCamera.CFrame
	scraps.room.CFrame = lens * CFrame.new(0, 0, -AHEAD)
	local speed = if scraps.eye and dt > 0 then (eye - scraps.eye).Magnitude / dt else 0
	scraps.eye = eye
	local wind = lens:VectorToWorldSpace(Vector3.new(8, -6, math.clamp(speed * 0.16, 4, 34)))
	if not scraps.wind or (scraps.wind - wind).Magnitude > 6 then
		scraps.wind = wind
		for _, loop in scraps.loops do
			loop:Stream(wind)
		end
	end
end

-- Where the rails are after so many turns around the tower: the piece `index` lies around index / PIECES.
local function onRail(place: Any, turns: number): Vector3
	local rail = place.Data.rail
	return place:At((turns * PIECES + 0.5) / rail.steps, turns, 66 * rail.scale, 1.4 * rail.scale).Position
end

local function step(place: Any, beat: number, dt: number)
	if place.Still then
		return
	end
	local eye = place:Eye()
	Far.Step(place, dt)
	weather(place, eye.Y > place.Floor - 4 and eye.Y < place.Top)
	if place.Data.scraps then
		blow(place, eye, dt)
	end
	look(place, eye, dt)
	local rail = place.Data.rail
	if rail then
		local all = (rail.steps - 1) / PIECES -- turns from the foot to the top
		for _, train in place.Data.trains do
			local ahead = (beat / 90 + train.start) % 1 * all
			for index, car in train.cars do
				local turns = math.max(0.05, ahead - (index - 1) * 0.052)
				local here, there = onRail(place, turns), onRail(place, turns + 0.02)
				car:PivotTo(CFrame.lookAt(here, there) * CFrame.Angles(0, math.pi, 0))
			end
		end
	end
end

return {
	Id = "kaiju",

	Floor = Ceiling.Build,
	Ceiling = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,
	FloorStep = function(place: Any, beat: number)
		if place.Data.tiles then
			Ceiling.Step(place, beat)
		end
	end,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
		air(place)
	end,
	Step = step,

	-- From far away: storeys, two of the giant ones, pools. At most 12 parts, both together.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 1 do
				place:Put("kaiju/pool", place:At(0, index / 2 + 0.1, 200), { scale = 2.2, shadow = false })
			end
		else
			for index = 0, 2 do
				place:Put(
					"kaiju/storey",
					place:At(index / 3, index / 8, 0),
					{ scale = place.Height / 3 / STOREY, shadow = false }
				)
			end
			place:Put("kaiju/cat", place:At(0.35, 0.2, 340), { scale = 7, shadow = false })
			place:Put("kaiju/duck", place:At(0.6, 0.65, 340), { scale = 7, shadow = false })
		end
	end,

	-- For the Tower screen: the lowest 300 studs, seen from +x.
	Picture = function(place: Any)
		local at = place:At(0, 0, 0)
		local function put(
			name: string,
			x: number,
			y: number,
			z: number,
			scale: number,
			turn: number,
			roll: number?
		)
			place:Put(
				name,
				at * CFrame.new(x, y, z) * CFrame.Angles(0, turn, roll or 0),
				{ scale = scale, shadow = false }
			)
		end
		for index = 0, 2 do
			put("kaiju/storey", -38, index * 82 + 10, 0, 1.64, 0.25)
			put(
				if index == 1 then "kaiju/window_face" else "kaiju/window",
				-38,
				index * 82 + 10,
				0,
				1.64,
				0.25
			)
		end
		put("kaiju/pool", 92, 18, 10, 0.95, 0)
		put("kaiju/cat", 92, 22, 10, 5.4, -0.25)
		put("kaiju/face_happy", 92, 22, 10, 5.4, -0.25)
		put("kaiju/cat_arm", 92 - 32, 22 + 50, 10 + 4, 5.4, -0.25, 0.5)
		put("kaiju/copter", 30, 200, 60, 3.2, -0.5)
	end,

	Moments = Moments.List,

	Items = {
		star = "kaiju/star",
		ring = "kaiju/ring",
		glow = "kaiju/glow",
		hazard = "kaiju/hazard",
		-- What a floor puts in the way to bounce off is a ball of the beach here.
		hazards = { wall = "kaiju/ball" },
		nest = "kaiju/nest",
		cell = "kaiju/cell",
	},
}
