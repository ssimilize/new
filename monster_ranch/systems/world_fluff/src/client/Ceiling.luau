--[[
	Ceiling: the ground of Fluff Peaks, seen from Film City below: two rings of pillows with sleeping faces, and cats that
	lie on nothing at all with their paws to the flyer. A cat wakes up when somebody comes near. The way always goes
	through the middle of a pillow; it bursts, and its stuffing looks out of the hole.
]]

type Any = any

local TAU = 2 * math.pi
local RINGS = { { radius = 262, count = 14 }, { radius = 142, count = 7 } }
local BREATH = 8 -- beats: the whole world breathes together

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
			local cat = if ring == 1 then index % 3 == 0 else index % 2 == 0
			local tile: Any = {
				angle = (index - 1) / row.count,
				radius = row.radius,
				outer = ring == 1,
				cat = cat,
				dy = if cat then -2 else (index % 3 - 1) * 4,
				-- The faces are upright for somebody who comes up along the way.
				yaw = if cat then index * 2.4 else math.pi / 2 + (index % 3 - 1) * 0.3,
			}
			tile.thing, tile.life =
				place:Put(if cat then "fluff/cat_nap" else "fluff/floor_pillow", spot(place, tile), {
					scale = if cat then 1.45 else 1.66,
					shadow = false,
					live = { breathe = 0.025, bob = 1.5, period = BREATH, phase = 0, far = 1200 },
				})
			if cat then
				place:Watch(tile.thing, {
					life = tile.life,
					near = 210,
					turn = 0.01, -- it only looks
					seen = function(on)
						place:Swap(tile.thing, if on then "fluff/cat_awake" else "fluff/cat_nap")
					end,
				})
			end
			table.insert(tiles, tile)
		end
	end
end

-- Turns the rings a little, so that this spot lies in the middle of a pillow.
function Ceiling.Gate(place: Any, at: Vector3)
	local angle = math.atan2(at.Z, at.X) / TAU
	local turn = math.huge
	for _, tile in place.Data.tiles do
		if tile.outer and not tile.cat then
			local need = (angle - tile.angle + 0.5) % 1 - 0.5
			if math.abs(need) < math.abs(turn) then
				turn = need
			end
		end
	end
	place.Data.turn = if math.abs(turn) < 1 then turn else 0
	for _, tile in place.Data.tiles do
		local cframe = spot(place, tile)
		tile.life:Move(cframe)
		if tile.thing:IsA("Model") then
			tile.thing.WorldPivot = cframe
		end
	end
end

function Ceiling.Burst(place: Any, cframe: CFrame, up: boolean)
	local at = Vector3.new(cframe.Position.X, place.Floor, cframe.Position.Z)
	local best, nearest = nil, math.huge
	for index, tile in place.Data.tiles do
		local far = (spot(place, tile).Position - at).Magnitude
		if tile.outer and not tile.cat and far < nearest then
			best, nearest = index, far
		end
	end
	if best then
		local tile = table.remove(place.Data.tiles, best) :: Any
		place:Drop(tile.thing)
		place:Put("fluff/floor_torn", CFrame.new(at), {
			scale = 1.66,
			shadow = false,
			live = { breathe = 0.05, period = 2, far = 1200 },
		})
	end
	local fx = place.Stage.Fx
	fx:Burst("feathers", cframe.Position, { size = if up then 7 else 4 })
	fx:Burst("poof", cframe.Position, { size = if up then 5 else 3 })
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
end

return Ceiling
