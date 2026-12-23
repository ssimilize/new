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
	local best, nearest = nil, math.huge
	for index, tile in place.Data.tiles do
		local far = (spot(place, tile).Position - at).Magnitude
		if tile.outer and far < nearest then
			best, nearest = index, far
		end
	end
	if best then
		local tile = table.remove(place.Data.tiles, best) :: Any
		place:Drop(tile.thing)
		-- The head of the hole points where the flyer went.
		local look = Vector3.new(cframe.LookVector.X, 0, cframe.LookVector.Z)
		if look.Magnitude < 0.05 then
			look = Vector3.xAxis
		end
		place:Put("toon/ceil_hole", CFrame.lookAt(at, at + look), { shadow = false })
	end
	local fx = place.Stage.Fx
	fx:Burst("shatter", cframe.Position, { colour = Color3.new(1, 1, 1), size = if up then 5 else 2.5 })
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
end

return Ceiling
