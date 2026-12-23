--[[
	Ceiling: the sea of the film is a row of paddling pools. From below one sees their floors, fish printed on them, and the soles
	of the giant ones who stand in them and tread on the beat. The way goes through the middle of one; that one gives way like
	a bag of water, and the octopus who has slept in it wakes up. From above: the giant ones, up to their knees in it.
]]

type Any = any

local TAU = 2 * math.pi
local RINGS = { { radius = 262, count = 13 }, { radius = 134, count = 5 } }
local GAPS = { [4] = true, [8] = true, [11] = true } -- no pool here: a helicopter looks down
local GIANT = 2.3
local CAST = {
	{ body = "kaiju/duck", face = "kaiju/face_beak", arm = "kaiju/duck_arm" },
	{ body = "kaiju/cat", face = "kaiju/face_happy", arm = "kaiju/cat_arm" },
	{ body = "kaiju/bun", face = "kaiju/face_happy", arm = "kaiju/bun_arm" },
}

local CREAM = Color3.fromRGB(255, 241, 208)
local WATER = Color3.fromRGB(120, 236, 220)

local Ceiling = {}
Ceiling.Calm = function(): boolean -- init.luau: reduced motion, then nothing flashes
	return false
end

local function spot(place: Any, tile: Any): CFrame
	return place:At(0, tile.angle + (place.Data.turn or 0), tile.radius, tile.dy)
		* CFrame.Angles(0, tile.yaw, 0)
		* CFrame.Angles(tile.lean or 0, 0, 0)
end

-- Which tile of the outer ring is over this spot.
local function nearest(place: Any, at: Vector3): number?
	local best, least = nil, math.huge
	for index, tile in place.Data.tiles do
		local off = spot(place, tile).Position - at
		local far = off.X * off.X + off.Z * off.Z
		if tile.outer and far < least and far < 80 * 80 then
			best, least = index, far
		end
	end
	return best
end

local function take(place: Any, index: number)
	local tile: Any = table.remove(place.Data.tiles, index)
	place:Drop(tile.thing)
	for _, sole in tile.soles or {} do
		place:Drop(sole)
	end
	tile.soles = nil
end

local function lay(place: Any)
	local data, eye = place.Data, place:Eye()
	if data.dough or data.broken or not data.gate or not eye or place.Floor - eye.Y < 60 then
		return
	end
	local best = nearest(place, data.gate)
	if best then
		take(place, best)
	end
	local at = Vector3.new(data.gate.X, place.Floor, data.gate.Z)
	local along = Vector3.new(at.Z, 0, -at.X)
	data.dough = place:Dough(
		{ bag = "kaiju/pool_bag", asleep = "kaiju/pool_nap", awake = "kaiju/pool_wide" },
		CFrame.lookAt(at, at + along)
	)
end

function Ceiling.Build(place: Any)
	local tiles = {}
	place.Data.tiles = tiles
	for ring, row in RINGS do
		for index = 1, row.count do
			local gap = ring == 1 and GAPS[index]
			-- No two alike: each another size, height and lean.
			local size = if ring == 1
				then 0.8 + 0.4 * ((index * 0.618 + 0.3) % 1)
				else 0.86 + 0.1 * (index % 3)
			local tile: Any = {
				angle = (index - 1) / row.count,
				radius = row.radius + (if gap then 0 else 14 * math.sin(index * 2.6)),
				outer = ring == 1,
				size = size,
				dy = 8 * math.sin(index * 4.1) - (if gap then 24 else 0),
				yaw = if gap then 0 else index * 1.7,
				lean = if gap then 0.5 elseif ring == 1 then 0.08 * math.sin(index * 3.3) else 0,
			}
			tile.thing, tile.life =
				place:Put(if gap then "kaiju/copter" else "kaiju/pool", spot(place, tile), {
					scale = if gap then 3 else size,
					shadow = false,
					live = { bob = if gap then 5 else 1.5, period = if gap then 5 else 9, far = 1200 },
				})
			if ring == 2 and index <= #CAST then
				-- Somebody stands in it; the soles belong to them.
				local who = CAST[index]
				tile.cast = {
					body = place:Put(who.body, spot(place, tile), { scale = GIANT, shadow = false }),
					face = place:Put(who.face, spot(place, tile), { scale = GIANT, shadow = false }),
					arm = place:Put(who.arm, spot(place, tile), { scale = GIANT, shadow = false }),
				}
			end
			if not gap and ((ring == 1 and index % 3 == 0) or (ring == 2 and index <= #CAST)) then
				tile.soles = {}
				for side = 1, 2 do
					tile.soles[side] =
						place:Put("kaiju/sole", spot(place, tile), { scale = 1.05 * size, shadow = false })
				end
			end
			table.insert(tiles, tile)
		end
	end
end

-- Turns the rings a little, so that this spot lies in the middle of a pool.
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
			take(place, best)
		end
	end
	data.broken = true
	place:Put("kaiju/splash", CFrame.new(at) * CFrame.new(0, -16, 0), { scale = 1.25, shadow = false })
	local fx = place.Stage.Fx
	local size = if up then 5 else 2.5
	if not Ceiling.Calm() then
		fx:Burst("splash", cframe.Position, { colour = WATER, size = size })
		fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
	end
	fx:Burst("confetti", cframe.Position, { colour = CREAM, size = size * 0.7 })
end

function Ceiling.Step(place: Any, beat: number)
	lay(place)
	local data = place.Data
	if data.dough then
		data.dough:Step(beat)
	end
	local eye = place:Eye()
	if eye and math.abs(eye.Y - place.Floor) > 420 and not place.Still then
		return
	end
	for index, tile in data.tiles do
		if tile.soles or tile.cast then
			-- Left, right, left: one tread a beat, and the floor of the pool gives a little under it.
			local at = spot(place, tile)
			local tread = beat + index * 0.37
			local left, right =
				math.max(0, math.sin(tread * math.pi)), math.max(0, -math.sin(tread * math.pi))
			for side, sole in tile.soles or {} do
				local up = if side == 1 then left else right
				local x = if side == 1 then -1 else 1
				sole:PivotTo(
					at
						* CFrame.new(x * 15 * tile.size, (-4.6 + 1.1 * up) * tile.size, 0)
						* CFrame.Angles(-0.16 * up, x * 0.2, 0)
				)
			end
			if tile.cast then
				-- They face the way, sway from one foot to the other and wave.
				local out = CFrame.lookAt(at.Position, Vector3.new(at.X * 3, at.Y, at.Z * 3))
					* CFrame.Angles(0, math.pi, 0)
				local body = out
					* CFrame.new(0, 1.4 * math.abs(math.sin(tread * math.pi)), 0)
					* CFrame.Angles(0, 0, 0.07 * (left - right))
				tile.cast.body:PivotTo(body)
				tile.cast.face:PivotTo(body)
				tile.cast.arm:PivotTo(
					body
						* CFrame.new(5.8 * GIANT, 9.6 * GIANT, 2 * GIANT)
						* CFrame.Angles(0, 0, -0.5 + 0.35 * math.sin(tread * math.pi))
				)
			end
		end
	end
end

return Ceiling
