--[[
	Blossom Shrine: a feast at dusk, up in the sky. A pagoda without end, a stair of small red gates winds around it, cherry
	trees grow out of its walls. Around it gardens with lanterns under their rock, hot ponds in clouds in which somebody
	bathes, a cat as high as a house that waves everybody in; behind the way large gates that stand in water. Carps of cloth
	swim in the wind, cranes of paper fly. Petals all the way.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)

type Any = any

local TAU = 2 * math.pi
local STOREY = 50
local RISE, TREADS = 22, 12 -- a piece of the stair, and how many make a turn

local RED, BLUE, ROSE =
	Color3.fromRGB(244, 80, 60), Color3.fromRGB(70, 110, 232), Color3.fromRGB(246, 118, 172)
local BLOSSOM, PALE = Color3.fromRGB(255, 158, 196), Color3.fromRGB(255, 236, 244)

local INKLESS = 300 -- studs: from there on a line of ink on the tower is thinner than a point of the screen
local UP = CFrame.Angles(-math.pi / 2, 0, 0) -- a branch that stands is a tree

local function tower(place: Any)
	local count = math.max(1, math.floor(place.Height / STOREY + 0.5))
	local scale = place.Height / count / STOREY
	for index = 0, count - 1 do
		local cframe = place:At(index / count, index / 8, 0)
		Far.Put(place, "shrine/storey", cframe, { scale = scale, shadow = false, dim = INKLESS })
		Far.Put(place, if index % 4 == 1 then "shrine/window_moon" else "shrine/window", cframe, {
			scale = scale,
			shadow = false,
			dim = INKLESS,
		})
		if index % 3 == 1 then
			-- Always on the side away from the stair.
			local share = (index + 0.42) / count
			Far.Put(place, "shrine/branch", place:At(share, share * place.Height / RISE / TREADS + 0.5, 21), {
				scale = 1.15 + 0.1 * (index % 2),
				shadow = false,
				live = { sway = 1.5, period = 8, far = 500 },
				dim = INKLESS,
			})
		end
	end
	local steps = math.floor(place.Height / RISE + 0.5)
	scale = place.Height / steps / 20 -- the recipe rises 20
	for index = 0, steps - 1 do
		Far.Put(place, "shrine/stair", place:At(index / steps, index / TREADS, 66 * scale), {
			scale = scale,
			shadow = false,
			dim = INKLESS,
		})
	end
end

-- Somebody at the feast: looks at the flyer, hops when they notice.
local function guest(place: Any, name: string, cframe: CFrame, scale: number, live: Any?)
	local thing, life = Far.Put(place, "shrine/" .. name, cframe, {
		scale = scale,
		live = live or { sway = 4, breathe = 0.03, period = 2, phase = scale },
	})
	place:Watch(thing.instance, { life = life, near = 190, turn = 4, hop = 3 * scale, tilt = 0.25 })
	return thing
end

local function cat(place: Any, cframe: CFrame, scale: number)
	Far.Put(place, "shrine/cat", cframe, { scale = scale, live = { breathe = 0.015, period = 4, far = 700 } })
	Far.Put(place, "shrine/cat_arm", cframe * CFrame.new(-5.8 * scale, 10.4 * scale, 2.6 * scale), {
		scale = scale,
		-- Come in, come in: one wave a beat.
		live = { swing = 26, period = 1, phase = scale, far = 700 },
	})
end

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 60))
	for index = 1, count do
		local size = rng:Float(1.05, 1.5)
		local share = 0.07 + (index - 0.5) / count * 0.86
		local cframe = place:At(share, index * 0.382 + 0.1, rng:Float(112, 176 - 18 * size))
		local kind = index % 4
		if kind == 1 then
			Far.Put(
				place,
				"shrine/isle",
				cframe,
				{ scale = size, live = { bob = 1.5, period = 8, far = 500 } }
			)
			Far.Put(
				place,
				"shrine/branch",
				cframe * CFrame.new(8 * size, 0, -8 * size) * CFrame.Angles(0, 2, 0) * UP,
				{
					scale = size * 0.42,
					live = { bob = 1.5, period = 8, far = 500 },
				}
			)
			guest(place, "foxlet", cframe * CFrame.new(2.5 * size, 1.6 * size, 10 * size), size * 1.35)
		elseif kind == 2 then
			-- A hot pond in a cloud, and who sits in it.
			Far.Put(place, "shrine/pond", cframe, { scale = size * 0.42, shadow = false })
			if index % 8 == 2 then
				cat(place, cframe * CFrame.new(0, -1.4 * size, 0), size * 1.1)
			else
				guest(place, "drummer", cframe * CFrame.new(-6 * size, -2.4 * size, 3 * size), size * 1.5)
				guest(place, "foxlet", cframe * CFrame.new(8 * size, -1.6 * size, 5 * size), size * 1.2)
			end
		elseif kind == 3 then
			Far.Put(place, "shrine/isle_fall", cframe, { scale = size * 1.2, shadow = false })
			guest(
				place,
				"umbrella",
				cframe * CFrame.new(8.5 * size, 0.8, 4 * size),
				size * 1.1,
				{ hop = 3, period = 1, phase = index * 0.3 }
			)
		else
			-- A stage of one drum: whoever drums stands on it.
			Far.Put(place, "shrine/drum_small", cframe * UP, { scale = size * 4, shadow = false })
			guest(
				place,
				"drummer",
				cframe * CFrame.new(0, 6 * size, 0),
				size * 1.8,
				{ hop = 2, period = 1, phase = index * 0.5 }
			)
		end
		if index % 4 == 1 then
			Far.Put(place, "shrine/garland", cframe * CFrame.new(0, 24 * size, 6 * size), {
				scale = size * 0.9,
				shadow = false,
				live = { swing = 5, period = 6, far = 500 },
			})
		end
	end
end

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 50))
	for index = 1, count do
		local share = 0.04 + (index - 0.5) / count * 0.88
		local size = rng:Float(2.3, 3.2)
		local cframe = place:At(share, index * 0.382 + 0.3, 330 + 12 * size + rng:Float(0, 50))
		local kind = index % 5
		if kind == 0 then
			-- The gate that stands in the water.
			Far.Put(place, "shrine/pond", cframe, { scale = 0.95, shadow = false })
			Far.Put(place, "shrine/gate", cframe * CFrame.new(0, -6, 0), { scale = 1.25, shadow = false })
		elseif kind == 1 then
			Far.Put(place, "shrine/isle", cframe, { scale = size, shadow = false })
			Far.Put(place, "shrine/branch", cframe * CFrame.new(8 * size, 0, -8 * size) * UP, {
				scale = size * 0.5,
				shadow = false,
			})
		elseif kind == 2 then
			Far.Put(place, "shrine/pond", cframe, { scale = 0.8, shadow = false })
			cat(place, cframe * CFrame.new(0, -4, 0), size * 1.05)
		elseif kind == 3 then
			Far.Put(place, "shrine/isle_fall", cframe, { scale = size * 1.2, shadow = false })
		else
			Far.Put(place, "shrine/pond", cframe, { scale = 0.85, shadow = false })
			for floor = 0, 1 do
				local at = cframe
					* CFrame.new(0, -3 + floor * 43, 0)
					* CFrame.Angles(0, floor * math.pi / 4, 0)
				Far.Put(place, "shrine/storey", at, { scale = 0.86 - 0.12 * floor, shadow = false })
				Far.Put(place, "shrine/window_moon", at, { scale = 0.86 - 0.12 * floor, shadow = false })
			end
		end
	end
end

-- Three carps on the wind, one under the other, and their tails, which follow a moment later (Step moves them).
local function air(place: Any)
	local rng = place.Rng
	place.Data.carps = {}
	for group = 1, place:Few(3) do
		local outer = group % 2 == 0
		local size = if outer then 2.7 else 1.6
		local home = place:At(0.12 + group * 0.23, group * 0.31 + 0.02, if outer then 335 else 158)
		for row, colour in { RED, BLUE, ROSE } do
			table.insert(place.Data.carps, {
				home = home * CFrame.new(row * 2 * size, -row * 9.6 * size, 0) * CFrame.Angles(0, 1.1, 0),
				scale = size,
				phase = group * 1.3 + row * 0.7,
				body = place:Put("shrine/carp", home, { scale = size, colour = colour, shadow = false }),
				tail = place:Put("shrine/carp_tail", home, { scale = size, colour = colour, shadow = false }),
			})
		end
	end
	for index = 1, place:Few(3) do
		local size = 4 + 0.8 * (index % 3)
		local cframe = place:At(0.08 + index * 0.24, index * 0.29 + 0.16, if index % 2 == 0 then 168 else 322)
			* CFrame.Angles(0, 0.9, 0)
		local phase = index * 0.37
		local live = { bob = 4, drift = 8, period = 8, phase = phase, far = 700 }
		place:Put("shrine/crane", cframe, { scale = size, shadow = false, live = live })
		for side = 0, 1 do
			place:Put(
				"shrine/crane_wing",
				cframe
					* CFrame.new((0.4 - side * 0.8) * size, 0.5 * size, 0)
					* CFrame.Angles(0, side * math.pi, 0)
					* CFrame.Angles(0, 0, 0.25),
				{ scale = size, shadow = false, live = { flap = 44, period = 2, phase = phase, far = 700 } }
			)
		end
	end
	-- Lanterns that somebody has let go.
	for index = 1, place:Few(7) do
		place:Put(
			"shrine/lamp",
			place:At(
				0.05 + (index - 0.5) / 7 * 0.9,
				index * 0.618,
				if index % 3 == 0 then 316 else rng:Float(80, 178)
			),
			{
				scale = rng:Float(1.4, 2.6),
				shadow = false,
				live = { bob = 5, drift = 5, period = 12, far = 600 },
			}
		)
	end
end

-- ─── Every frame ────────────────────────────────────────────────────────────────────

local ROOM = Vector3.new(96, 62, 56)
local AHEAD = 34 -- studs in front of the lens

-- The storm of blossoms flies with the lens and against it: at two hundred studs a second one that stood in the air would
-- be gone before anybody saw it.
local function weather(place: Any, on: boolean)
	local data = place.Data
	if on and not data.petals then
		local room = Instance.new("Part")
		room.Name = "Petals"
		room.Anchored, room.CanCollide, room.CanQuery, room.CanTouch = true, false, false, false
		room.CastShadow, room.Transparency, room.Size = false, 1, ROOM
		room.Parent = place.Folder
		local fx = place.Stage.Fx
		data.petals = {
			room = room,
			loops = {
				fx:Loop("petals", room, { colour = BLOSSOM, size = 5.5, count = 7, ride = true }),
				fx:Loop("petals", room, { colour = PALE, size = 3.6, count = 6, ride = true }),
			},
		}
		if not data.owned then
			data.owned = true
			place:Own(function()
				weather(place, false)
				data.owned = nil
			end)
		end
	elseif not on and data.petals then
		for _, loop in data.petals.loops do
			loop:Stop()
		end
		data.petals.room:Destroy()
		data.petals = nil
	end
end

local function blow(place: Any, eye: Vector3, dt: number)
	local data = place.Data
	local petals = data.petals
	local lens = workspace.CurrentCamera.CFrame
	petals.room.CFrame = lens * CFrame.new(0, 0, -AHEAD)
	local speed = if petals.eye and dt > 0 then (eye - petals.eye).Magnitude / dt else 0
	petals.eye = eye
	-- Past the lens, always a little across: a gust, not a tunnel.
	local wind = lens:VectorToWorldSpace(Vector3.new(-9, -5, math.clamp(speed * 0.16, 4, 34)))
	if not petals.wind or (petals.wind - wind).Magnitude > 6 then
		petals.wind = wind
		for _, loop in petals.loops do
			loop:Stream(wind)
		end
	end
end

local function step(place: Any, beat: number, dt: number)
	if place.Still then
		return
	end
	local eye = place:Eye()
	Far.Step(place, dt)
	local inside = eye.Y > place.Floor - 4 and eye.Y < place.Top
	weather(place, inside)
	if place.Data.petals then
		blow(place, eye, dt)
	end
	for _, carp in place.Data.carps or {} do
		if (carp.home.Position - eye).Magnitude < 460 then
			-- A wave runs from its mouth to its tail.
			local swing = beat * 1.5 + carp.phase
			local body = carp.home
				* CFrame.new(0, 1.2 * math.sin(swing * 0.7), 0)
				* CFrame.Angles(
					0.06 * math.sin(swing * 0.6),
					0.13 * math.sin(swing),
					0.05 * math.sin(swing * 0.8)
				)
			carp.body:PivotTo(body)
			carp.tail:PivotTo(
				body
					* CFrame.new(-1.45 * carp.scale, 0, -10.2 * carp.scale)
					* CFrame.Angles(0, 0.42 * math.sin(swing - 1.1), 0)
			)
		end
	end
end

return {
	Id = "shrine",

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

	-- From far away: storeys, two gates in the water, ponds. At most 12 parts, both together.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 1 do
				place:Put("shrine/pond", place:At(0, index / 2 + 0.1, 200), { scale = 2.2, shadow = false })
			end
		else
			for index = 0, 2 do
				place:Put(
					"shrine/storey",
					place:At(index / 3, index / 8, 0),
					{ scale = place.Height / 3 / STOREY, shadow = false }
				)
			end
			place:Put("shrine/gate", place:At(0.4, 0.2, 330), { scale = 2.4, shadow = false })
		end
	end,

	-- For the Tower screen: the lowest 300 studs, seen from +x.
	Picture = function(place: Any)
		local at = place:At(0, 0, 0)
		local function put(name: string, x: number, y: number, z: number, scale: number, turn: number)
			place:Put(
				name,
				at * CFrame.new(x, y, z) * CFrame.Angles(0, turn, 0),
				{ scale = scale, shadow = false }
			)
		end
		for index = 0, 2 do
			put("shrine/storey", -36, index * 82 + 14, 0, 1.64, index * TAU / 8 + 0.2)
			put(
				if index % 2 == 0 then "shrine/window" else "shrine/window_moon",
				-36,
				index * 82 + 14,
				0,
				1.64,
				index * TAU / 8 + 0.2
			)
		end
		put("shrine/cat", 96, 26, 30, 5, -0.2)
		put("shrine/cat_arm", 96 - 28, 26 + 52, 30 + 18, 5, -0.2)
		put("shrine/branch", 10, 150, 20, 1.5, 1)
		put("shrine/pond", 96, 26, 10, 0.9, 0)
	end,

	Moments = Moments.List,

	Items = {
		star = "shrine/star",
		ring = "shrine/ring",
		glow = "shrine/glow",
		hazard = "shrine/hazard",
		-- What a floor puts in the way to bounce off is a drum here.
		hazards = { wall = "shrine/drum_small" },
		nest = "shrine/nest",
		cell = "shrine/cell",
	},
}
