--[[
	Ceiling: two rings of clouds as big as houses, the floor of the world above. The way always goes through the middle of
	one; that one then has a hole in the shape of a flyer.
]]

type Any = any

local TAU = 2 * math.pi
local RINGS = { { radius = 262, count = 14 }, { radius = 142, count = 7 } }

local Ceiling = {}

local function spot(place: Any, tile: Any): CFrame
	return place:At(0, tile.angle + (place.Data.turn or 0), tile.radius, tile.dy)
		* CFrame.Angles(0, tile.yaw, 0)
end

-- Which tile of the outer ring is over this spot.
local function nearest(place: Any, at: Vector3): number?
	local best, least = nil, math.huge
	for index, tile in place.Data.tiles do
		local off = spot(place, tile).Position - at
		local far = off.X * off.X + off.Z * off.Z
		if tile.outer and far < least then
			best, least = index, far
		end
	end
	return best
end

-- The tile in the way of somebody who comes from below is dough: it gives way, and at a new floor it is pushed up on the beat.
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
	-- The way goes round the tower: along here it leaves.
	local along = Vector3.new(at.Z, 0, -at.X)
	data.dough = place:Dough(
		{ bag = "toon/dough", asleep = "toon/dough_nap", awake = "toon/dough_wide" },
		CFrame.lookAt(at, at + along)
	)
end

function Ceiling.Build(place: Any)
	local tiles = {}
	place.Data.tiles = tiles
	for ring, row in RINGS do
		for index = 1, row.count do
			local nap = ring == 1 and index % 3 == 0
			local tile: Any = {
				angle = (index - 1) / row.count,
				radius = row.radius,
				outer = ring == 1,
				dy = (index % 3 - 1) * 5,
				yaw = if nap then 0 else index * 1.7,
			}
			tile.thing, tile.life =
				place:Put(if nap then "toon/ceil_nap" else "toon/ceil", spot(place, tile), {
					shadow = false,
					live = { bob = 1.5, period = 9, far = 1200 },
				})
			table.insert(tiles, tile)
		end
	end
end

-- Turns the rings a little, so that this spot lies in the middle of a cloud.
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
	-- The head of the hole points where the flyer went.
	local look = Vector3.new(cframe.LookVector.X, 0, cframe.LookVector.Z)
	if look.Magnitude < 0.05 then
		look = Vector3.xAxis
	end
	place:Put("toon/ceil_hole", CFrame.lookAt(at, at + look), { shadow = false })
	local fx = place.Stage.Fx
	fx:Burst("shatter", cframe.Position, { colour = Color3.new(1, 1, 1), size = if up then 5 else 2.5 })
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
end

function Ceiling.Step(place: Any, beat: number)
	lay(place)
	if place.Data.dough then
		place.Data.dough:Step(beat)
	end
end

return Ceiling
