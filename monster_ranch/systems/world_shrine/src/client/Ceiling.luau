--[[
	Ceiling: the floor of the feast is water. Two rings of ponds that clouds carry, lanterns float on them, koi swim under
	them, half in the air. The way always goes through the middle of one; that one gives way like a bag of water, and the
	catfish at its bottom wakes up.
]]

type Any = any

local TAU = 2 * math.pi
local RINGS = { { radius = 262, count = 14 }, { radius = 134, count = 5 } }
local KOI = 4
local GAPS = { [4] = true, [8] = true, [12] = true } -- no pond here: somebody with an umbrella looks down

local BLOSSOM = Color3.fromRGB(255, 158, 196)
local WATER = Color3.fromRGB(150, 232, 255)

local Ceiling = {}
Ceiling.Calm = function(): boolean -- init.luau: reduced motion, then nothing flashes
	return false
end

local function spot(place: Any, tile: Any): CFrame
	return place:At(0, tile.angle + (place.Data.turn or 0), tile.radius, tile.dy)
		* CFrame.Angles(0, tile.yaw, 0)
		* CFrame.Angles(tile.lean or 0, 0, 0)
end

-- Which tile of the outer ring is over this spot.
local function nearest(place: Any, at: Vector3): number?
	local best, least = nil, math.huge
	for index, tile in place.Data.tiles do
		local off = spot(place, tile).Position - at
		local far = off.X * off.X + off.Z * off.Z
		if tile.outer and far < least and far < 80 * 80 then
			best, least = index, far
		end
	end
	return best
end

local function lay(place: Any)
	local data, eye = place.Data, place:Eye()
	if data.dough or data.broken or not data.gate or not eye or place.Floor - eye.Y < 60 then
		return
	end
	local best = nearest(place, data.gate)
	if best then
		place:Drop((table.remove(data.tiles, best) :: Any).thing)
	end
	local at = Vector3.new(data.gate.X, place.Floor, data.gate.Z)
	local along = Vector3.new(at.Z, 0, -at.X)
	data.dough = place:Dough(
		{ bag = "shrine/pond_bag", asleep = "shrine/pond_nap", awake = "shrine/pond_wide" },
		CFrame.lookAt(at, at + along)
	)
end

function Ceiling.Build(place: Any)
	local tiles = {}
	place.Data.tiles = tiles
	for ring, row in RINGS do
		for index = 1, row.count do
			local gap = ring == 1 and GAPS[index]
			-- No two alike: each another size, height and lean, or they are coasters.
			local size = 0.66 + 0.56 * ((index * 0.618 + ring * 0.3) % 1)
			local tile: Any = {
				angle = (index - 1) / row.count,
				radius = row.radius + (if gap then 0 else 16 * math.sin(index * 2.6)),
				outer = ring == 1,
				dy = 9 * math.sin(index * 4.1) - (if gap then 16 else 0),
				yaw = index * 1.7,
				lean = if gap then 0 else 0.1 * math.sin(index * 3.3),
			}
			tile.thing, tile.life =
				place:Put(if gap then "shrine/umbrella" else "shrine/pond", spot(place, tile), {
					scale = if gap then 3.6 else size,
					shadow = false,
					live = { bob = if gap then 5 else 1.5, period = if gap then 5 else 9, far = 1200 },
				})
			table.insert(tiles, tile)
		end
	end
	place.Data.koi = {}
	for index = 1, KOI do
		-- Each swims its own round under the ponds, back and forth between water and air.
		table.insert(place.Data.koi, {
			angle = index / KOI + 0.06,
			phase = index * 1.9,
			way = if index % 2 == 0 then 1 else -1,
			thing = place:Put(
				"shrine/koi",
				place:At(0, index / KOI, 230, -14),
				{ scale = 1.3, shadow = false }
			),
		})
	end
end

-- Turns the rings a little, so that this spot lies in the middle of a pond.
function Ceiling.Gate(place: Any, at: Vector3)
	local step = 1 / RINGS[1].count
	local angle = math.atan2(at.Z, at.X) / TAU
	place.Data.gate, place.Data.broken = at, false
	place.Data.turn = (angle + step / 2) % step - step / 2
	for _, tile in place.Data.tiles do
		tile.life:Move(spot(place, tile))
		if tile.thing:IsA("Model") then
			tile.thing.WorldPivot = spot(place, tile)
		end
	end
end

function Ceiling.Burst(place: Any, cframe: CFrame, up: boolean)
	local at = Vector3.new(cframe.Position.X, place.Floor, cframe.Position.Z)
	local data = place.Data
	if data.dough then
		data.dough:Break()
		data.dough = nil
	else
		local best = nearest(place, at)
		if best then
			place:Drop((table.remove(data.tiles, best) :: Any).thing)
		end
	end
	data.broken = true
	place:Put("shrine/splash", CFrame.new(at) * CFrame.new(0, -16, 0), { scale = 1.25, shadow = false })
	local fx = place.Stage.Fx
	local size = if up then 5 else 2.5
	if not Ceiling.Calm() then
		fx:Burst("splash", cframe.Position, { colour = WATER, size = size })
		fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
	end
	fx:Burst("petals", cframe.Position, { colour = BLOSSOM, size = size })
end

function Ceiling.Step(place: Any, beat: number)
	lay(place)
	local data = place.Data
	if data.dough then
		data.dough:Step(beat)
	end
	local eye = place:Eye()
	if not eye or math.abs(eye.Y - place.Floor) > 420 then
		return
	end
	for _, koi in data.koi or {} do
		local round = beat / 14 * koi.way + koi.phase
		local ring = place:At(0, koi.angle, 214, -15 + 5 * math.sin(round * 2.3))
		koi.thing:PivotTo(
			ring
				* CFrame.Angles(0, round, 0)
				* CFrame.new(-34 * koi.way, 0, 0)
				* CFrame.Angles(-0.2 * math.cos(round * 2.3), if koi.way > 0 then 0 else math.pi, 0)
				* CFrame.Angles(0, 0.16 * math.sin(beat * 2.2 + koi.phase), 0)
		)
	end
end

return Ceiling
