--[[
	Aim: what a finger means on the grass. All places in the frame of the plot.
		Aim.ground(plot, at) -> Vector3?      the grass under it; over the horizon: far away in that direction
		Aim.ray(plot, at) -> from, way        Aim.pet(plot, at, bodies) -> line?      whose body lies under it, the nearest
]]

local Aim = {}
local FLAT = Vector3.new(1, 0, 1)

function Aim.ray(plot: CFrame, at: Vector2): (Vector3, Vector3)
	local ray = workspace.CurrentCamera:ScreenPointToRay(at.X, at.Y)
	return plot:PointToObjectSpace(ray.Origin), plot:VectorToObjectSpace(ray.Direction).Unit
end

function Aim.ground(plot: CFrame, at: Vector2): Vector3
	local from, way = Aim.ray(plot, at)
	local far = if way.Y < -0.02 then math.min(140, -from.Y / way.Y) else 140
	return (from + way * far) * FLAT
end

function Aim.pet(plot: CFrame, at: Vector2, bodies: { [string]: any }): string?
	local from, way = Aim.ray(plot, at)
	local best, found = math.huge, nil
	for line, body in bodies do
		local middle = plot:PointToObjectSpace(body.place.Position) + Vector3.new(0, body.height * 0.5, 0)
		local along = (middle - from):Dot(way)
		local off = (from + way * along - middle).Magnitude
		if along > 0 and along < best and off < math.max(1.8, body.height * 0.62) then
			best, found = along, line
		end
	end
	return found
end

return Aim
