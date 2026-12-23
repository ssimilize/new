--[[
	Ceiling: two rings of goo that hangs through, the floor of Jelly Lagoon. The way always goes through the middle of a
	pool; that one then has a hole in the shape of a flyer, and everything around it wobbles for two bars. On its upper side
	bears bathe: only those who dive see them.
]]

type Any = any

local TAU = 2 * math.pi
local RINGS = { { radius = 262, count = 14 }, { radius = 142, count = 7 } }
local TINTS = { Color3.fromRGB(255, 96, 170), Color3.fromRGB(255, 178, 190), Color3.fromRGB(196, 120, 255) }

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
			local nap = ring == 1 and index % 4 == 2
			local tile: Any = {
				colour = if nap then Color3.fromRGB(150, 110, 255) else TINTS[(index + ring) % 3 + 1],
				angle = (index - 1) / row.count,
				radius = row.radius,
				outer = ring == 1,
				dy = (index % 3 - 1) * 5,
				yaw = if nap then 0 else index * 1.7,
				phase = index * 0.21,
			}
			tile.thing, tile.life =
				place:Put(if nap then "jelly/ceil_nap" else "jelly/ceil", spot(place, tile), {
					colour = if nap then nil else tile.colour,
					shadow = false,
					live = { bob = 2, breathe = 0.02, period = 4, far = 1200 },
				})
			table.insert(tiles, tile)
		end
	end
	for index = 1, place:Few(7) do
		local cframe = place:At(0, index / 7 + 0.03, 205 + 34 * (index % 2), 6)
		place:Put(
			if index % 2 == 0 then "jelly/cherry" else "jelly/bear_glad",
			cframe * CFrame.Angles(-1.3, 0, 0),
			{
				scale = if index % 2 == 0 then 2.4 else 5,
				colour = if index % 2 == 0 then nil else Color3.fromHSV(index / 7, 0.5, 1),
				shadow = false,
				live = { bob = 3, sway = 6, period = 8, far = 500 },
			}
		)
	end
end

function Ceiling.Gate(place: Any, at: Vector3)
	local step = 1 / RINGS[1].count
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
	local hole = TINTS[1]
	local best, nearest = nil, math.huge
	for index, tile in place.Data.tiles do
		local far = (spot(place, tile).Position - at).Magnitude
		if tile.outer and far < nearest then
			best, nearest = index, far
		end
	end
	if best then
		local tile = table.remove(place.Data.tiles, best) :: Any
		hole = tile.colour
		place:Drop(tile.thing)
		local look = Vector3.new(cframe.LookVector.X, 0, cframe.LookVector.Z)
		if look.Magnitude < 0.05 then
			look = Vector3.xAxis
		end
		place:Put("jelly/ceil_hole", CFrame.lookAt(at, at + look), { colour = hole, shadow = false })
	end
	-- The blow runs outwards through the goo.
	place.Data.blow = { at = at, left = 4 }
	local fx = place.Stage.Fx
	local colour = place.Colours.second
	fx:Burst("splash", cframe.Position, { colour = colour, size = if up then 6 else 3 })
	fx:Burst("bubbles", cframe.Position, { size = if up then 4 else 2 })
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
end

-- After a burst: every pool swings up and down, later and weaker the farther it is.
function Ceiling.Step(place: Any, _: number, dt: number)
	local blow = place.Data.blow
	if not blow then
		return
	end
	blow.left -= dt
	local since = 4 - blow.left
	for _, tile in place.Data.tiles do
		local cframe = spot(place, tile)
		local far = (cframe.Position - blow.at).Magnitude
		local t = since - far / 420
		local lift = if t > 0 and blow.left > 0
			then 26 * math.exp(-t * 1.6) * math.sin(t * TAU) * math.exp(-far / 330)
			else 0
		tile.life:Move(cframe + Vector3.new(0, lift, 0))
	end
	if blow.left <= 0 then
		place.Data.blow = nil
	end
end

return Ceiling
