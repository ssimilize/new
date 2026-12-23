--[[
	Ceiling: the ground of Film City, seen from the world below: two rings of film reels as big as squares, and paper moons
	between them that wake up when somebody comes. The way always goes through the middle of a reel; that one is torn then,
	and its film hangs down in ribbons. From above, on the dive, the same reels turn like records.
]]

type Any = any

local TAU = 2 * math.pi
local RINGS = { { radius = 262, count = 14 }, { radius = 142, count = 7 } }
local TURN = 48 -- beats until a reel has turned once

local Ceiling = {}

local function spot(place: Any, tile: Any): CFrame
	return place:At(0, tile.angle + (place.Data.turn or 0), tile.radius, tile.dy)
end

function Ceiling.Build(place: Any)
	local tiles = {}
	place.Data.tiles = tiles
	for ring, row in RINGS do
		for index = 1, row.count do
			-- The first tile of the outer ring is the one of the way: always a reel.
			local moon = if ring == 1 then index % 3 == 0 else index % 2 == 0
			local tile: Any = {
				angle = (index - 1) / row.count,
				radius = row.radius,
				outer = ring == 1,
				moon = moon,
				dy = if moon then -4 else (index % 3 - 1) * 5,
			}
			local cframe = spot(place, tile)
			tile.thing, tile.life = place:Put(if moon then "film/moon_nap" else "film/reel", cframe, {
				scale = if moon then 1.35 else 1.62,
				shadow = false,
				live = if moon
					then { breathe = 0.02, bob = 2, period = 8, poses = 12, far = 1200 }
					else {
						spin = if index % 2 == 0 then 1 else -1,
						period = TURN,
						poses = 12,
						far = 1200,
					},
			})
			if moon then
				place:Watch(tile.thing, {
					life = tile.life,
					near = 230,
					turn = 0.01, -- it only opens its eyes
					seen = function(on)
						place:Swap(tile.thing, if on then "film/moon" else "film/moon_nap")
					end,
				})
			end
			table.insert(tiles, tile)
		end
	end
	place.Data.tiles = tiles
end

-- Turns the rings a little, so that this spot lies in the middle of a reel.
function Ceiling.Gate(place: Any, at: Vector3)
	local count = RINGS[1].count
	local angle = math.atan2(at.Z, at.X) / TAU
	-- Of the reels (not the moons) take the one that needs the smallest turn.
	local turn = math.huge
	for _, tile in place.Data.tiles do
		if tile.outer and not tile.moon then
			local need = (angle - tile.angle + 0.5) % 1 - 0.5
			if math.abs(need) < math.abs(turn) then
				turn = need
			end
		end
	end
	place.Data.turn = if math.abs(turn) < 2 / count then turn else 0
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
		if tile.outer and not tile.moon and far < nearest then
			best, nearest = index, far
		end
	end
	if best then
		local tile = table.remove(place.Data.tiles, best) :: Any
		place:Drop(tile.thing)
		place:Put(
			"film/reel_torn",
			CFrame.new(at),
			{ scale = 1.62, shadow = false, live = { spin = 1, period = 24, far = 1200 } }
		)
	end
	local fx = place.Stage.Fx
	fx:Burst(
		"shatter",
		cframe.Position,
		{ colour = Color3.fromRGB(28, 28, 31), size = if up then 5 else 2.5 }
	)
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
end

return Ceiling
