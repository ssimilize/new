--[[
	Ceiling: the ground of Neon Stage, seen from the world below: a dance floor of round lamps with hearts and stars in them,
	two rings, and between them spotlights with faces. They look for whoever climbs, and find them. The way always goes
	through the middle of a lamp; its rim stays, open to the next world.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

type Any = any

local TAU = 2 * math.pi
local RINGS = { { radius = 262, count = 12 }, { radius = 148, count = 7 } }
local WIDE = 1.3 -- scale of a lamp in the floor

local Ceiling = {}
Ceiling.Calm = function(): boolean -- init.luau: reduced motion, then nothing flashes
	return false
end

local function spot(place: Any, tile: Any): CFrame
	local at = place:At(0, tile.angle + (place.Data.turn or 0), tile.radius, tile.dy)
	-- Hearts and stars stand upright for whoever flies here, all of them the same way.
	return if tile.lamp or not place.Data.ahead
		then at
		else CFrame.new(at.Position) * CFrame.Angles(0, place.Data.ahead, 0)
end

function Ceiling.Build(place: Any)
	local tiles = {}
	place.Data.tiles = tiles
	for ring, row in RINGS do
		for index = 1, row.count do
			local lamp = if ring == 1 then index % 4 == 0 else index % 2 == 0
			local tile: Any = {
				angle = (index - 1) / row.count,
				radius = row.radius,
				outer = ring == 1,
				lamp = lamp,
				dy = if lamp then 6 else (index % 3 - 1) * 3,
				-- The way goes through one of these: a spotlight is never next to it.
				gate = ring == 1 and index % 4 == 2,
			}
			tile.name = if lamp
				then "neon/spot"
				elseif index % 2 == 0 then "neon/pad_star"
				else "neon/pad_heart"
			local life
			tile.thing, life = Far.Put(place, tile.name, spot(place, tile), {
				scale = if lamp then 1.7 else WIDE,
				shadow = false,
				live = if lamp
					then { swing = 7, period = 4, phase = index * 0.31, far = 1200 }
					else { breathe = 0.02, bob = 1.5, period = 2, phase = index * 0.14, far = 1200 },
			})
			if lamp then
				place:Watch(tile.thing.instance, { life = life, near = 420, turn = 4 })
			end
			table.insert(tiles, tile)
		end
	end
end

-- Turns the rings a little, so that this spot lies in the middle of a lamp.
function Ceiling.Gate(place: Any, at: Vector3)
	local angle = math.atan2(at.Z, at.X) / TAU
	local turn = math.huge
	for _, tile in place.Data.tiles do
		if tile.gate then
			local need = (angle - tile.angle + 0.5) % 1 - 0.5
			if math.abs(need) < math.abs(turn) then
				turn = need
			end
		end
	end
	-- The way runs round the tower and has it on its left.
	place.Data.ahead = math.atan2(math.sin(angle * TAU), -math.cos(angle * TAU))
	place.Data.turn = if math.abs(turn) < 3 / RINGS[1].count then turn else 0
	for _, tile in place.Data.tiles do
		-- Whoever woke up while the floor was built has another body by now: Carry knows it.
		Far.Carry(place, tile.thing, spot(place, tile))
	end
end

function Ceiling.Burst(place: Any, cframe: CFrame, up: boolean)
	local at = Vector3.new(cframe.Position.X, place.Floor, cframe.Position.Z)
	local best, nearest = nil, math.huge
	for index, tile in place.Data.tiles do
		local far = (spot(place, tile).Position - at).Magnitude
		if tile.gate and far < nearest then
			best, nearest = index, far
		end
	end
	if best then
		local tile = table.remove(place.Data.tiles, best) :: Any
		Far.Drop(place, tile.thing)
		place:Put("neon/pad_open", CFrame.new(at), {
			scale = WIDE,
			shadow = false,
			live = { spin = 1, period = 32, far = 1200 },
		})
	end
	local fx = place.Stage.Fx
	fx:Burst("shatter", cframe.Position, { colour = place.Colours.base, size = if up then 5 else 2.5 })
	if Ceiling.Calm() then
		return
	end
	fx:Burst("impact", cframe.Position, { colour = place.Colours.accent, size = 4 })
	fx:Wave(cframe.Position, { size = 6, normal = if up then Vector3.yAxis else -Vector3.yAxis })
end

return Ceiling
