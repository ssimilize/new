--[[
	Ceiling: the ground of the castles, seen from the world below: round gates of oak in rings of stone, a lion with a ring in his
	mouth on every second one, two circles of them, and between them flames in iron baskets who look at whoever climbs. The way
	always goes through the middle of a gate; its ring stays, open to the castle.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

type Any = any

local TAU = 2 * math.pi
local RINGS = { { radius = 262, count = 12 }, { radius = 148, count = 7 } }
local WIDE = 1.3 -- scale of a gate in the floor

local Ceiling = {}
Ceiling.Calm = function(): boolean -- init.luau: reduced motion, then nothing flashes
	return false
end

local function spot(place: Any, tile: Any): CFrame
	local at = place:At(0, tile.angle + (place.Data.turn or 0), tile.radius, tile.dy)
	-- Lions stand upright for whoever flies here, all of them the same way.
	return if tile.torch or not place.Data.ahead
		then at
		else CFrame.new(at.Position) * CFrame.Angles(0, place.Data.ahead, 0)
end

function Ceiling.Build(place: Any)
	local tiles = {}
	place.Data.tiles = tiles
	for ring, row in RINGS do
		for index = 1, row.count do
			local torch = if ring == 1 then index % 4 == 0 else index % 2 == 0
			local tile: Any = {
				angle = (index - 1) / row.count,
				radius = row.radius,
				torch = torch,
				dy = if torch then (if ring == 2 then -16 else -8) else (index % 3 - 1) * 3,
				-- The way goes through one of these: a flame is never next to it.
				gate = ring == 1 and index % 4 == 2,
			}
			tile.name = if torch
				then "castle/torch"
				elseif index % 2 == 0 then "castle/gate_lion"
				else "castle/gate_crest"
			local life
			tile.thing, life = Far.Put(place, tile.name, spot(place, tile), {
				scale = if not torch then WIDE elseif ring == 2 then 1.2 else 1.5,
				shadow = false,
				live = if torch
					then { breathe = 0.05, sway = 4, period = 4, phase = index * 0.31, far = 1200 }
					else { bob = 1.5, period = 4, phase = index * 0.14, far = 1200 },
			})
			if torch then
				place:Watch(tile.thing.instance, { life = life, near = 420, turn = 4 })
			end
			table.insert(tiles, tile)
		end
	end
end

-- Turns the circles a little, so that this spot lies in the middle of a gate.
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
		place:Put("castle/gate_open", CFrame.new(at), { scale = WIDE, shadow = false })
	end
	local fx = place.Stage.Fx
	-- Splinters of oak.
	fx:Burst(
		"shatter",
		cframe.Position,
		{ colour = Color3.fromRGB(196, 116, 68), size = if up then 5 else 2.5 }
	)
	if Ceiling.Calm() then
		return
	end
	fx:Burst("impact", cframe.Position, { colour = place.Colours.accent, size = 4 })
end

return Ceiling
