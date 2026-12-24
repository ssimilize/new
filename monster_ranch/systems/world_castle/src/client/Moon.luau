--[[
	Moon: full, and a thing of this world, not of its painted sky: so she stands behind the dragon from every ranch. She keeps her
	distance from the eye like a real one, rises when somebody comes through the floor, and sleeps. A roar wakes her up.

		Moon.Build(place)      Moon.Aim(place, direction)      Moon.Wake(place, seconds)      Moon.Step(place, dt)
]]

type Any = any

local FAR, WIDE = 1150, 5 -- studs from the eye; scale: 100 across times this
local AWAY = CFrame.new(0, -6000, 0)

local Moon = {}

function Moon.Build(place: Any)
	local data: Any = { wake = 0, aim = place.Data.aim or Vector3.new(0.5, 0.62, -0.6).Unit }
	for _, name in { "moon", "moon_asleep", "moon_awake" } do
		data[name] = place:Put("castle/" .. name, AWAY, { scale = WIDE, shadow = false, stay = true })
	end
	place.Data.moon = data
end

function Moon.Aim(place: Any, direction: Vector3)
	place.Data.aim = direction.Unit
	if place.Data.moon then
		place.Data.moon.aim = direction.Unit
	end
end

function Moon.Wake(place: Any, seconds: number)
	if place.Data.moon then
		place.Data.moon.wake = seconds
	end
end

function Moon.Step(place: Any, dt: number)
	local data = place.Data.moon
	if not data then
		return
	end
	local eye = place:Eye()
	data.wake -= dt
	-- She belongs to the sky of this world only.
	local inside = math.min(eye.Y - place.Floor, place.Floor + place.Height + 60 - eye.Y)
	local up = math.clamp(inside / 90, 0, 1)
	if up <= 0 then
		for _, name in { "moon", "moon_asleep", "moon_awake" } do
			data[name]:PivotTo(AWAY)
		end
		return
	end
	local spot = eye + data.aim * FAR - Vector3.new(0, (1 - up * up * (3 - 2 * up)) * 900, 0)
	-- Her front is +z: to the eye.
	local face = CFrame.lookAt(spot, spot + (spot - eye))
	data.moon:PivotTo(face)
	face *= CFrame.new(0, 0, 12)
	data.moon_asleep:PivotTo(if data.wake > 0 then AWAY else face)
	data.moon_awake:PivotTo(if data.wake > 0 then face else AWAY)
end

return Moon
