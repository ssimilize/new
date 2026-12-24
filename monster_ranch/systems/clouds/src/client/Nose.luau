--[[
	Nose: what a held cloud smells. Is there something near by that it could drink, and where? Asked twice a second, only for the one in my paws.

		Nose.find(ctx, at, now) -> Vector3 | nil      the place of the nearest one; `at` itself when it is the light of this hour

	A guess for its face, nothing more: what it drinks the server says.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Skies = require(ReplicatedStorage.Content.Skies)
local Lie = require(ReplicatedStorage.Systems.Hills.Lie)
local Shared = ReplicatedStorage.Systems.Clouds
local Config = require(Shared.Config)
local Sky = require(Shared.Sky)

local Nose = {}

local RINGS = { 0, Config.NOSE / 2, Config.NOSE }
local AROUND = 8

function Nose.find(ctx: any, at: Vector3, now: number): Vector3?
	local Land = ctx:Get("Land")
	if not Land then
		return nil
	end
	local hour, awake = Land:Hour(), ctx.Store:Get("global.Hills.awake")
	-- The light is everywhere, one only has to stand still in it.
	if Sky.source({ hour = hour, still = true }) then
		return at
	end
	local best: Vector3?, near = nil, Config.NOSE
	local land = Lands.at(at.X, at.Z)
	local middle, field = Lands.ById[land], Skies.BLOOMS[land]
	if middle and field then
		local spot = Vector3.new(middle.x + field.x, at.Y, middle.z + field.z)
		local far = math.max(0, ((spot - at) * Vector3.new(1, 0, 1)).Magnitude - field.r)
		if far < near then
			best, near = spot, far
		end
	end
	for _, r in RINGS do
		if r >= near then
			break
		end
		for n = 1, if r == 0 then 1 else AROUND do
			local a = n / AROUND * 2 * math.pi
			local x, z = at.X + math.cos(a) * r, at.Z + math.sin(a) * r
			if
				Sky.source({
					hour = hour,
					water = Land:Water(x, z) - Land:Floor(x, z) >= Config.DEEP,
					hill = Lie.top(awake, now, x, z) ~= nil,
				})
			then
				return Vector3.new(x, at.Y, z)
			end
		end
	end
	return best
end

return Nose
