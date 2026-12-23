--[[
	The floor of the Painted Forest, seen from below for three seconds: the backs of its pictures, and between them spilt paint that
	hangs through in fat drops with faces. The way always goes through a canvas.
]]

type Any = any

local TAU = 2 * math.pi
local RINGS = { { radius = 262, count = 14 }, { radius = 142, count = 7 } }

local Ceiling = {}

local function spot(place: Any, tile: Any): CFrame
	return place:At(0, tile.angle + (place.Data.turn or 0), tile.radius, tile.dy)
		* CFrame.Angles(tile.tilt, tile.yaw, 0)
end

function Ceiling.Build(place: Any)
	local tiles = {}
	place.Data.tiles = tiles
	for ring, row in RINGS do
		for index = 1, row.count do
			local paint = index % 2 == 0
			local tile: Any = {
				angle = (index - 1) / row.count,
				radius = row.radius,
				canvas = ring == 1 and not paint,
				dy = if paint then 3 else -4 + index % 3 * 3,
				-- Hung by somebody without a level.
				yaw = if paint then index * 1.3 else (index % 3 - 1) * 0.16,
				tilt = if paint then 0 else (index % 4 - 1.5) * 0.05,
			}
			tile.thing, tile.life =
				place:Put(if paint then "painted/puddle" else "painted/canvas", spot(place, tile), {
					shadow = false,
					scale = if paint then 1.12 else 1,
					live = if paint
						then { breathe = 0.05, period = 4, phase = index * 0.3, far = 1200 }
						else { swing = 1.6, period = 9, phase = index * 0.2, far = 1200 },
				})
			table.insert(tiles, tile)
		end
	end
end

-- Turns the rings a little, so that this spot lies in the middle of a canvas.
function Ceiling.Gate(place: Any, at: Vector3)
	local step = 2 / RINGS[1].count
	local angle = math.atan2(at.Z, at.X) / TAU
	place.Data.turn = (angle + step / 2) % step - step / 2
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
		if tile.canvas and far < nearest then
			best, nearest = index, far
		end
	end
	if best then
		local tile = table.remove(place.Data.tiles, best) :: Any
		place:Drop(tile.thing)
		place:Put("painted/canvas_torn", CFrame.new(at) * spot(place, tile).Rotation, { shadow = false })
	end
	local fx, colours = place.Stage.Fx, { 0xE4572E, 0x3E86D8, 0xF6C445 }
	for index, tone in colours do
		local a = index / 3 * TAU
		fx:Burst("paint", cframe.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * 20, {
			colour = Color3.fromHex(string.format("%06X", tone)),
			size = if up then 3 else 2.4,
		})
	end
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
	place.Stage.Sound:Play("rip", { at = cframe.Position, volume = 0.8 })
end

return Ceiling
