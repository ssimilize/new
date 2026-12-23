--[[
	Foil Fair: a fair at night, blown up and full of light. What a pack is: core/client/World/README.md.

	The rule of this world: **the whole tower measures you.** It is a high striker, 600 studs high. Its puck races up beside the
	flyer, and when somebody breaks through the floor above, it hits the bell. And everything here is full of air: a balloon
	animal that gets a fright (somebody too near, or a cross balloon that was bumped into) lets go and shoots away like
	any balloon does.
]]

local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)

type Any = any

local TAU = 2 * math.pi
local V = Vector3.new
local MAST = 102 -- studs of one piece
local BELL = 594 -- where it hangs, and the puck's way
local LOW, HIGH = 36, 512
local FRIGHT = 74 -- studs; hop, and away it goes
local GONE, BACK = 2.6, 9 -- seconds in the air, until it dares to come home

local function colour(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end
local TONES = { 0xFFFFFF, 0xFF9AD6, 0x8FE6FF, 0xFFE07A }

local function tower(place: Any)
	place:Put("foil/foot", place:At(0, 0.5, 0), { shadow = false })
	for index = 0, 4 do
		place:Put(
			"foil/mast",
			place:At(0, 0, 0, index * MAST) * CFrame.Angles(0, -index * TAU / 3, 0),
			{ scale = 1.02, shadow = false }
		)
	end
	local names = { "foil/head_cat", "foil/head_bear", "foil/head_bunny" }
	for index = 1, 6 do
		local cframe = place:At(0.03 + index * 0.125, index * 0.382, 25)
		local thing, life = place:Put(names[index % 3 + 1], cframe, {
			scale = 1.15 + 0.12 * (index % 2),
			shadow = false,
			live = { breathe = 0.03, period = 2, far = 700 },
		})
		place:Watch(thing, { life = life, near = 420, turn = 4, hop = 5, tilt = 0.5 })
	end
	local data = place.Data
	data.puck = place:Put("foil/puck", place:At(0, 0, 0, LOW), { shadow = false })
	data.puckAt, data.puckYaw = LOW, 0
	data.bell = place:Put("foil/bell", place:At(0, 0, 0, BELL), { shadow = false })
	data.rang = -100
end

-- Somebody who only looks.
local function guest(place: Any, name: string, cframe: CFrame, scale: number, live: Any?)
	local thing, life =
		place:Put(name, cframe, { scale = scale, live = live or { breathe = 0.04, period = 2 } })
	place:Watch(thing, { life = life, near = 170, hop = 3 * scale, tilt = 0.35 })
	return thing
end
-- Somebody full of air.
local function loose(place: Any, name: string, cframe: CFrame, scale: number)
	local thing = place:Put(name, cframe, { scale = scale, shadow = false })
	table.insert(place.Data.loose, {
		thing = thing,
		home = cframe,
		seed = #place.Data.loose * 1.7,
		at = nil :: number?,
	})
end

local AIR = { "foil/dog", "foil/elephant", "foil/bunny", "foil/giraffe" }

local here: Any = nil -- the place somebody is in, for Bump

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(9)
	place.Data.loose = {}
	place:Own(function()
		if here == place then
			here = nil
		end
	end)
	for index = 1, count do
		local size = rng:Float(0.85, 1.2)
		local share, angle = 0.1 + (index - 0.5) / count * 0.82, index * 0.382 + 0.08
		local radius = rng:Float(104, 150)
		local cframe = place:At(share, angle, radius)
		local kind = index % 5
		if kind == 1 then
			place:Put("foil/isle_tent", cframe, { scale = size, live = { bob = 1.5, period = 9 } })
			guest(
				place,
				"foil/lion",
				cframe * CFrame.new(-11 * size, 0, 13 * size),
				size,
				{ hop = 1.6, period = 1 }
			)
		elseif kind == 2 then
			guest(place, "foil/popcorn", cframe, 1.1 * size, { hop = 2, period = 2 })
			place:Put(
				"foil/garland",
				cframe * CFrame.new(0, 38, 0),
				{ scale = 0.8, live = { swing = 4, period = 6 } }
			)
		elseif kind == 3 then
			place:Put(
				"foil/swing",
				cframe * CFrame.new(0, 14, 0),
				{ scale = size, live = { spin = 1, period = 8, far = 500 } }
			)
			place:Put(
				"foil/moth",
				cframe * CFrame.new(0, 40, 4),
				{ scale = 1.3, live = { drift = 9, bob = 3, period = 5 } }
			)
		elseif kind == 4 then
			guest(place, "foil/gallery", cframe, 0.9 * size)
		else
			for k = 0, 2 do
				local a = k / 3 * TAU
				place:Put(
					"foil/teacup",
					cframe * CFrame.new(math.cos(a) * 12, 3 * math.sin(a * 2), math.sin(a) * 12),
					{
						scale = 1.15,
						colour = colour(TONES[k + 2]),
						live = { spin = if k == 1 then -1 else 1, bob = 2, period = 4 },
					}
				)
			end
		end
		-- And beside it, on a string that is not very well tied, an animal.
		loose(
			place,
			AIR[index % 4 + 1],
			place:At(share + 0.05, angle + 0.055, rng:Float(150, 172))
				* CFrame.Angles(0, rng:Float(-0.5, 0.5), 0),
			rng:Float(1, 1.35)
		)
	end
	-- Under the tent roofs hang those with too many arms.
	for index = 1, place:Few(3) do
		guest(
			place,
			"foil/octopus",
			place:At(0.18 + index * 0.24, index * 0.31, 100),
			1.4,
			{ swing = 5, bob = 3, period = 6 }
		)
	end
end

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(11)
	for index = 1, count do
		local share, angle = 0.05 + (index - 0.5) / count * 0.9, index * 0.382 + 0.27
		local kind = index % 6
		local size = rng:Float(1.6, 2.3)
		local radius = 318 + 22 * size + rng:Float(0, 40)
		local cframe = place:At(share, angle, radius)
		if kind == 1 then
			place:Put(
				"foil/isle_tent",
				cframe,
				{ scale = size, shadow = false, live = { bob = 2, period = 13, far = 900 } }
			)
		elseif kind == 2 then
			guest(place, "foil/blimp", cframe, 1.5, { bob = 6, drift = 8, period = 20, far = 900 })
		elseif kind == 3 then
			place:Put(
				"foil/swing",
				cframe,
				{ scale = size, shadow = false, live = { spin = -1, period = 12, far = 900 } }
			)
		elseif kind == 4 then
			guest(place, "foil/heart", cframe, 1.7, { breathe = 0.08, period = 1, far = 900 })
		elseif kind == 5 then
			guest(
				place,
				"foil/goldfish",
				cframe * CFrame.new(0, 20, 0),
				2.4,
				{ swing = 6, period = 5, far = 900 }
			)
		else
			guest(place, "foil/popcorn", cframe, size, { hop = 3, period = 2, far = 900 })
		end
	end
	for index = 1, place:Few(8) do
		local inside = index % 3 == 0
		local cframe = place:At(
			0.04 + index * 0.115,
			index * 0.618,
			if inside then rng:Float(80, 140) else 330 + rng:Float(0, 70)
		)
		place:Put("foil/floss", cframe, {
			scale = if inside then rng:Float(0.7, 1) else rng:Float(1.5, 2.6),
			shadow = false,
			live = { drift = 6, bob = 2, breathe = 0.03, period = 16, far = 900 },
		})
	end
	-- Streets of lamps from booth to booth.
	for index = 1, place:Few(5) do
		place:Put(
			"foil/garland",
			place:At(0.08 + index * 0.14, index * 0.382 + 0.44, 322)
				* CFrame.Angles(0, rng:Float(-0.4, 0.4), 0),
			{ scale = 1.7, shadow = false, live = { swing = 3, period = 8, far = 900 } }
		)
	end
end

-- ─── What moves by itself ───────────────────────────────────────────────────────

local function strike(place: Any, dt: number)
	local data = place.Data
	if not data.puck then
		return
	end
	local eye = place:Eye()
	local over = eye.Y - place.Floor
	-- It always wants to be a little higher than the flyer.
	local wish = math.clamp(over + 34, LOW, HIGH)
	data.clock = (data.clock or 0) + dt
	if over > place.Height - 40 and over < place.Height + 120 and data.clock - data.rang > 6 then
		data.rang = data.clock
		place.Stage.Sound:Play("bell", { at = V(0, place.Floor + BELL, 0), pitch = 0.6, volume = 0.9 })
		place.Stage.Fx:Burst("stars", V(0, place.Floor + 534, 0), { size = 6, colour = colour(0xFFD35A) })
	end
	local since = data.clock - data.rang
	if since < 0.35 then
		wish = HIGH + 22
	end
	data.puckAt += (wish - data.puckAt) * (1 - math.exp(-9 * dt))
	local yaw = math.atan2(eye.X, eye.Z)
	data.puckYaw += ((yaw - data.puckYaw + math.pi) % TAU - math.pi) * (1 - math.exp(-6 * dt))
	local floor = CFrame.new(0, place.Floor, 0) * CFrame.Angles(0, data.puckYaw, 0)
	data.puck:PivotTo(floor * CFrame.new(0, data.puckAt, 0))
	local swing = if since < 6 then 0.34 * math.sin(since * 9) * math.exp(-since * 0.7) else 0
	data.bell:PivotTo(floor * CFrame.new(0, BELL, 0) * CFrame.Angles(swing, 0, swing * 0.4))
end

-- A balloon without a knot: up, sideways, round and round, smaller and smaller, never towards the one who flies.
local function flee(place: Any, one: Any, away: Vector3)
	one.at = place.Data.clock
	one.away = away
	local data = place.Data
	if data.clock - (data.squeak or -1) > 0.12 then
		data.squeak = data.clock
		place.Stage.Sound:Play(
			"squeak",
			{ at = one.home.Position, pitch = 0.9 + one.seed % 0.5, volume = 0.7 }
		)
	end
	place.Stage.Fx:Burst("smoke", one.home.Position, { size = 2 })
end

local function animals(place: Any, beat: number)
	local data = place.Data
	local eye = place:Eye()
	for _, one in data.loose or {} do
		local home = one.home
		if one.at then
			local since = data.clock - one.at
			if since < GONE then
				local wild = one.seed + since * (7 + 3 * math.sin(one.seed))
				local side = one.away:Cross(Vector3.yAxis)
				local at = home.Position
					+ one.away * (since * 34)
					+ Vector3.yAxis * (since * 26 + 9 * math.sin(wild * 1.3))
					+ side * (11 * math.sin(wild))
				one.thing:PivotTo(CFrame.new(at) * CFrame.Angles(wild * 1.7, wild, wild * 0.8))
				continue
			elseif since < BACK then
				-- Out of breath somewhere behind the tents.
				one.thing:PivotTo(home + one.away * 90 + V(0, 60 - 14 * since, 0))
				continue
			end
			one.at = nil
		end
		local way = eye - home.Position
		local far = way.Magnitude
		if far < 420 then
			local flat = V(way.X, 0, way.Z)
			local bob = math.sin((beat / 4 + one.seed) * TAU)
			local at = home.Position + V(0, 2.4 * bob, 0)
			one.thing:PivotTo(CFrame.lookAt(at, at - flat) * CFrame.Angles(0, 0, 0.1 * bob))
			if far < FRIGHT and flat.Magnitude > 1 then
				flee(place, one, -flat.Unit)
			end
		end
	end
end

local Pack = {
	Id = "foil",

	Floor = Ceiling.Build,
	Ceiling = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,
	FloorStep = Ceiling.Step,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
	end,

	Step = function(place: Any, beat: number, dt: number)
		local over = place:Eye().Y - place.Floor
		if over > 0 and over < place.Height then
			here = place
		end
		strike(place, dt)
		animals(place, beat)
	end,

	-- From far away: the striker with its bell, two roofs of merry-go-rounds.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 1 do
				place:Put("foil/canopy", place:At(0, index / 2 + 0.1, 190), { scale = 2.6, shadow = false })
			end
		else
			for index = 0, 1 do
				place:Put("foil/mast", place:At(0, 0, 0, index * 250), { scale = 2.5, shadow = false })
			end
			place:Put("foil/bell", place:At(0, 0, 0, BELL), { scale = 1.5, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "foil/star",
		ring = "foil/ring",
		glow = "foil/glow",
		hazard = "foil/balloon",
		nest = "foil/nest",
		cell = "foil/cell",
	},
}

-- Somebody has bumped into a cross balloon: that is catching. Everybody within 260 studs lets go.
function Pack.Bump()
	local place = here
	if not place then
		return
	end
	local eye = place:Eye()
	for _, one in place.Data.loose or {} do
		local way = one.home.Position - eye
		if not one.at and way.Magnitude < 260 then
			local flat = V(way.X, 0, way.Z)
			flee(place, one, if flat.Magnitude > 1 then flat.Unit else Vector3.xAxis)
		end
	end
end

return Pack
