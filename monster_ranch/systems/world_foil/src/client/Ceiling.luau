--[[
	The floor of Foil Fair, seen from below for three seconds: all balloons that anybody ever let go, pressed against the
	bottom of the sky, and between them the roofs of merry-go-rounds with their riders. The way always goes through a crowd of
	balloons; they pop.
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
			local ride = index % 2 == 0
			-- Large and small by turns, the small ones higher: a town of roofs, not a pattern.
			local large = index % 4 == 0
			local tile: Any = {
				angle = (index - 1) / row.count,
				radius = row.radius,
				crowd = ring == 1 and not ride,
				size = if not ride then 1.04 elseif large then 1.28 else 0.78,
				dy = if ride then (if large then -9 else 5) else (index % 3 - 1) * 6,
				yaw = if ride then index * 0.7 else index % 3 * 0.35 - 0.35,
			}
			tile.thing, tile.life =
				place:Put(if ride then "foil/canopy" else "foil/lost", spot(place, tile), {
					shadow = false,
					scale = tile.size,
					live = if ride
						then { spin = if index % 4 == 0 then 1 else -1, period = 24, far = 1200 }
						else { bob = 2, sway = 1.5, period = 8, far = 1200 },
				})
			table.insert(tiles, tile)
			if ride and ring == 1 then
				-- One rider; the others are at supper.
				tile.riders = {}
				for k = 1, 1 do
					local rider = place:Put("foil/bunny", spot(place, tile), { shadow = false, scale = 1.7 })
					table.insert(
						tile.riders,
						{ thing = rider, a = k / 2 * TAU, sense = if index % 4 == 0 then 1 else -1 }
					)
				end
			end
		end
	end
end

-- Turns the rings a little, so that this spot lies in the middle of a crowd.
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

-- The riders go round and up and down, on the beat.
function Ceiling.Step(place: Any, beat: number)
	for index, tile in place.Data.tiles or {} do
		if tile.riders then
			local middle = spot(place, tile).Position
			for _, rider in tile.riders do
				local a = rider.a + index + rider.sense * -beat / 24 * TAU
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local at = middle
					+ out * 40 * tile.size
					+ Vector3.new(0, 2 + 5 * math.sin(beat * math.pi / 2 + rider.a * 1.5), 0)
				local ahead = Vector3.new(-out.Z, 0, out.X) * -rider.sense
				rider.thing:PivotTo(CFrame.lookAt(at, at - ahead))
			end
		end
	end
end

function Ceiling.Burst(place: Any, cframe: CFrame, up: boolean)
	local at = Vector3.new(cframe.Position.X, place.Floor, cframe.Position.Z)
	local best, nearest = nil, math.huge
	for index, tile in place.Data.tiles do
		local far = (spot(place, tile).Position - at).Magnitude
		if tile.crowd and far < nearest then
			best, nearest = index, far
		end
	end
	if best then
		local tile = table.remove(place.Data.tiles, best) :: Any
		place:Drop(tile.thing)
		place:Put(
			"foil/lost_hole",
			CFrame.new(at) * CFrame.Angles(0, tile.yaw, 0),
			{ shadow = false, scale = 1.04 }
		)
	end
	local fx, colours = place.Stage.Fx, { 0xFF4FA8, 0xA9C6FF, 0xFFC537 }
	for index, colour in colours do
		local a = index / 3 * TAU
		fx:Burst("confetti", cframe.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * 24, {
			colour = Color3.fromHex(string.format("%06X", colour)),
			size = if up then 4 else 2.5,
		})
	end
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
end

return Ceiling
