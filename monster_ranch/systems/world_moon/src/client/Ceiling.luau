--[[
	Ceiling: the floor of the Moon, two rings of biscuits with moon dust on top. From below one sees crust, chocolate, bats
	and the legs of hares who fell in; the same hares look out on top. The way always goes through the middle of one
	biscuit, that one is bitten then.
]]
local Flag = require(script.Parent.Flag)

type Any = any

local TAU = 2 * math.pi
local RINGS = { { radius = 258, count = 11, scale = 1 }, { radius = 122, count = 5, scale = 0.96 } }

-- What stands on a tile or hangs from it: { recipe, x, y, z, scale, live, upside down? }
local DEEP = -15.4
local RIDERS: { { Any } } = {
	{ { "moon/stuck", -24, 1.6, -16, 2.7, { sway = 5, period = 2 } } },
	{
		{ "moon/mole", 20, 0.4, 14, 1.9, { breathe = 0.04, period = 3 } },
		{ "moon/bat", 26, DEEP, 30, 2.2, { swing = 9, period = 5 } },
	},
	{ { "moon/lamp", -20, 1.4, 22, 1.7 }, { "moon/bat", -30, DEEP, -20, 1.8, { swing = 9, period = 4 } } },
}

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
			local tile: Any = {
				angle = (index - 1) / row.count,
				radius = row.radius,
				outer = ring == 1,
				dy = (index % 3 - 1) * 5 - (ring - 1) * 3,
				yaw = index * 1.7,
				things = {},
			}
			local cframe = spot(place, tile)
			local thing, life = place:Put(
				"moon/tile",
				cframe,
				{ scale = row.scale, shadow = false, live = { bob = 1.5, period = 12, far = 1200 } }
			)
			table.insert(tile.things, { thing = thing, life = life, offset = CFrame.identity })
			for _, rider in RIDERS[(index + ring) % (#RIDERS + 1) + 1] or {} do
				local offset = CFrame.new(rider[2], rider[3], rider[4]) * CFrame.Angles(0, index * 2.1, 0)
				thing, life = place:Put(
					rider[1],
					cframe * offset,
					{ scale = rider[5], shadow = false, live = rider[6] }
				)
				table.insert(tile.things, { thing = thing, life = life, offset = offset })
			end
			table.insert(tiles, tile)
		end
	end
end

local function carry(place: Any, tile: Any)
	local cframe = spot(place, tile)
	for _, row in tile.things do
		local to = cframe * row.offset
		if row.life then
			row.life:Move(to)
			if row.thing:IsA("Model") then
				row.thing.WorldPivot = to
			end
		else
			row.thing:PivotTo(to)
		end
	end
end

-- Turns the rings a little, so that this spot lies in the middle of a biscuit. Beside it the flag goes up.
function Ceiling.Gate(place: Any, at: Vector3)
	local step = 1 / RINGS[1].count
	local angle = math.atan2(at.Z, at.X) / TAU
	place.Data.turn = (angle + step / 2) % step - step / 2
	for _, tile in place.Data.tiles do
		carry(place, tile)
	end
	Flag.Raise(place, place:At(0, angle, RINGS[1].radius - 88, 1.4))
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
		for _, row in tile.things do
			place:Drop(row.thing)
		end
		place:Put("moon/tile_bite", CFrame.new(at) * CFrame.Angles(0, tile.yaw, 0), { shadow = false })
	end
	local fx = place.Stage.Fx
	fx:Burst(
		"shatter",
		cframe.Position,
		{ colour = Color3.fromRGB(233, 162, 76), size = if up then 5 else 2.5 }
	)
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
end

return Ceiling
