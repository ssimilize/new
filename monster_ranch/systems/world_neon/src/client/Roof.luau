--[[
	Roof: the lid of Neon Stage. The world over this one brings its own floor, and by day a quilt would hang over the night; so
	the stage has a roof like a stadium: twelve dark petals with stars and signs under them. The way always goes through the
	middle of petal 0. On a climb and on a dive a moment holds that petal and slides it open in time (Moments).
]]

type Any = any

local TAU = 2 * math.pi
local PETALS = 12
local UNDER = 112 -- studs below the top of this world, in the middle: what hangs from the next floor stays above it
local PIVOT = 200 -- studs from the middle to the origin of a petal, as in Kit/roof
local HANG = 12 -- studs the rim is lower than the middle, as in Kit/roof
local LOW = HANG * (PIVOT / 300) ^ 2 -- how much lower it is there

local Roof = {}

local function spot(place: Any, index: number): CFrame
	local angle = (place.Data.roofTurn or 0) + index / PETALS * TAU
	return CFrame.new(0, place.Top - UNDER, 0) * CFrame.Angles(0, angle, 0) * CFrame.new(0, -LOW, PIVOT)
end

-- Signs hang under the petals beside the gap and look at whoever comes: { petal, name, from the middle, below, scale }.
local SIGNS = {
	{ 1.5, "sign_la", 196, 40, 1.15 },
	{ -1.6, "sign_wow", 190, 44, 1.15 },
	{ 3.4, "sign_mark", 176, 40, 1.2 },
	{ -3.7, "sign_la", 176, 44, 1 },
	{ 6, "sign_mark", 150, 34, 1.3 },
}
local function hang(place: Any, row: Any): CFrame
	local angle = (place.Data.roofTurn or 0) + row[1] / PETALS * TAU
	local at = Vector3.new(math.sin(angle) * row[3], place.Top - UNDER - row[4], math.cos(angle) * row[3])
	local gate = place.Data.roofTurn or 0
	local eye = Vector3.new(math.sin(gate) * 215, place.Floor + place.Height * 0.52, math.cos(gate) * 215)
	-- A sign tilts, but it still hangs: half as much as it would have to.
	local flat = Vector3.new(eye.X, (eye.Y + at.Y) / 2, eye.Z)
	return CFrame.lookAt(at, at - (flat - at))
end

function Roof.Build(place: Any)
	local roof: Any = { petals = {}, signs = {} }
	place.Data.roof = roof
	for index = 0, PETALS - 1 do
		if index > 0 or not place.Data.roofTurn then
			roof.petals[index] = place:Put("neon/roof", spot(place, index), { shadow = false, stay = true })
		end
	end
	for index = 1, place:Few(#SIGNS) do
		local row = SIGNS[index]
		roof.signs[index] =
			place:Put("neon/" .. row[2], hang(place, row), { scale = row[5], shadow = false, stay = true })
	end
	place:Own(function()
		if place.Data.roof == roof then
			place.Data.roof = nil
		end
	end)
end

-- How high somebody may fly who stays under the roof at this distance from the middle.
function Roof.Under(place: Any, r: number): number
	return place.Top - UNDER - HANG * (r / 300) ^ 2
end

-- The way goes through here: the roof turns, and petal 0 belongs to the moment that asks.
function Roof.Gate(place: Any, at: Vector3)
	place.Data.roofTurn = math.atan2(at.X, at.Z)
	local roof = place.Data.roof
	if roof then
		if roof.petals[0] then
			place:Drop(roof.petals[0])
			roof.petals[0] = nil
		end
		for index, thing in roof.petals do
			thing:PivotTo(spot(place, index))
		end
		for index, thing in roof.signs do
			thing:PivotTo(hang(place, SIGNS[index]))
		end
	end
end

-- Petal 0, share 0 = closed, 1 = slid over its neighbour.
function Roof.Petal(place: Any, share: number): CFrame
	return spot(place, share * 1.02) * CFrame.new(0, 7 * math.min(1, share * 4), 0)
end

-- Where the way goes through the roof: seconds on it, and the spot. nil = it never gets there.
function Roof.Crossing(place: Any, way: Any, down: boolean): (number?, Vector3?)
	local from = if down then way:Falling(place.Place + 1) or 0 else way:Crossing(place.Place)
	local till = if down then way:Falling(place.Place) else way:Crossing(place.Place + 1) or way.Climb
	for t = from or 0, till or 0, 1 / 60 do
		local at = (if down then way:Down(t) else way:Up(t)).Position
		local r = math.sqrt(at.X * at.X + at.Z * at.Z)
		local y = Roof.Under(place, r)
		if (down and at.Y <= y) or (not down and at.Y >= y) then
			return t, at
		end
	end
	return nil
end

return Roof
