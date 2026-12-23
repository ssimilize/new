--[[
	Plain: what a place looks like as long as its world has no pack, and what every place looks like from afar. Its things
	are recipes named <world>/plain_tower, plain_floor, plain_isle and plain_thing (systems/worlds/src/shared/Kit/plain.luau); without
	them nothing stands.
]]

type Any = any

local Plain = {}

local FLOOR = { { radius = 262, count = 11, scale = 1 }, { radius = 128, count = 6, scale = 0.86 } }

local function has(place: Any, thing: string): string?
	local name = place.Id .. "/plain_" .. thing
	return if place.Kit:Has(name) then name else nil
end

function Plain.Floor(place: Any)
	local tile = has(place, "floor")
	if not tile then
		return
	end
	for ring, row in FLOOR do
		place:Around(row.radius, row.count, function(cframe, index)
			local turn = CFrame.Angles(0, index * 2.4, 0)
			place:Put(tile, cframe * CFrame.new(0, (index % 3 - 1) * 5 - ring * 3, 0) * turn, {
				scale = row.scale * (0.94 + 0.05 * (index % 3)),
				live = { bob = 1.6, period = 12, far = 900 },
			})
		end)
	end
end

function Plain.Build(place: Any)
	local rng = place.Rng
	local tower, isle, thing = has(place, "tower"), has(place, "isle"), has(place, "thing")
	if tower then
		local count = math.ceil(place.Height / 100)
		for index = 0, count - 1 do
			place:Put(
				tower,
				place:At(index / count, index * 0.31, 0),
				{ scale = place.Height / count / 100, shadow = false }
			)
		end
	end
	if not isle then
		return
	end
	local count = place:Few(26)
	for index = 1, count do
		local near = index % 2 == 0
		local share = (index - 0.5) / count * 0.92 + 0.03
		local size = if near then rng:Float(0.7, 1.5) else rng:Float(1.5, 3.1)
		local radius = if near then rng:Float(100, 160) else rng:Float(325, 415)
		local cframe = place:At(share, index * 0.382 + rng:Float(-0.04, 0.04), radius)
			* CFrame.Angles(0, rng:Float(0, 6), 0)
		place:Put(isle, cframe, { scale = size, live = { bob = 0.8 * size, period = 8 + index % 5 } })
		if thing then
			for k = 1, if near then 2 else 1 do
				local a = k * 2.6 + index
				local at = CFrame.new(
					math.cos(a) * 8 * size * (k - 1 + 0.4),
					0.6 * size,
					math.sin(a) * 8 * size * (k - 1 + 0.4)
				)
				place:Put(thing, cframe * at * CFrame.Angles(0, a, 0), {
					scale = size * (if k == 1 then 0.9 else 0.55),
					live = { sway = 4, period = 4 },
				})
			end
		end
	end
end

-- The floor breaks: the tile that is hit jumps aside and comes back.
function Plain.Burst(place: Any, cframe: CFrame, up: boolean)
	local stage = place.Stage
	if stage and stage.Fx then
		stage.Fx:Burst("shatter", cframe.Position, { colour = place.Colours.base, size = 4 })
		stage.Fx:Wave(cframe.Position, { size = 4, normal = if up then Vector3.yAxis else -Vector3.yAxis })
	end
end

-- ─── From afar ──────────────────────────────────────────────────────────────────

-- Twelve parts at most, half for its floor and half for the rest, already half lost in the haze.
function Plain.Outline(place: Any, what: string)
	local tile, tower, isle = has(place, "floor"), has(place, "tower"), has(place, "isle")
	if what == "floor" then
		if tile then
			place:Around(215, 6, function(cframe, index)
				place:Put(tile, cframe * CFrame.Angles(0, index * 2, 0), { scale = 1.45, shadow = false })
			end)
		end
		return
	end
	if tower then
		for index = 0, 1 do
			place:Put(
				tower,
				place:At(index / 2, 0.2 * index, 0),
				{ scale = place.Height / 200, shadow = false }
			)
		end
	end
	if isle then
		for index = 1, 4 do
			local cframe = place:At(index / 5, index * 0.27, 360)
			place:Put(isle, cframe, { scale = 3.2, shadow = false })
		end
	end
end

return Plain
