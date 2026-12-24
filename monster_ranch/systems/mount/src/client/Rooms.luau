--[[
	Rooms: walls, floors and ceilings that somebody built of real parts (dreams, mouse holes, homes). The things of the lands
	are not here (Solids): they do not collide. Same questions, same answers as Solids, asked of the engine.
]]

local Workspace = game:GetService("Workspace")

local sqrt, min, max, huge, abs = math.sqrt, math.min, math.max, math.huge, math.abs

local Rooms = {}

local cast = RaycastParams.new()
cast.RespectCanCollide = true
cast.FilterType = Enum.RaycastFilterType.Exclude
local over = OverlapParams.new()
over.RespectCanCollide = true
over.FilterType = Enum.RaycastFilterType.Exclude
over.MaxParts = 24

-- Everybody's character is nobody's wall.
function Rooms.ignore(list: { Instance })
	cast.FilterDescendantsInstances = list
	over.FilterDescendantsInstances = list
end

local function ray(from: Vector3, way: Vector3): any
	local hit = Workspace:Raycast(from, way, cast)
	return if hit and hit.Instance and not hit.Instance:IsA("Terrain") then hit else nil
end

function Rooms.floor(x: number, z: number, top: number): number?
	local hit = ray(Vector3.new(x, top + 0.05, z), Vector3.new(0, -300, 0))
	return if hit then hit.Position.Y else nil
end

function Rooms.roof(x: number, z: number, low: number): number
	local hit = ray(Vector3.new(x, low, z), Vector3.new(0, 160, 0))
	return if hit then hit.Position.Y else huge
end

function Rooms.push(x: number, z: number, r: number, low: number, high: number): (number, number, number)
	local most = 0
	local mid = (low + high) / 2
	local reach = sqrt(r * r + (high - low) ^ 2 / 4)
	local parts = Workspace:GetPartBoundsInRadius(Vector3.new(x, mid, z), reach, over)
	for _, part in parts do
		if part:IsA("Terrain") then
			continue
		end
		for _, share in { 0.12, 0.5, 0.88 } do
			local at = Vector3.new(x, low + (high - low) * share, z)
			local near = part:GetClosestPointOnSurface(at)
			if abs(near.Y - at.Y) > 0.2 * (high - low) then
				continue
			end
			local dx, dz = x - near.X, z - near.Z
			local d = sqrt(dx * dx + dz * dz)
			local own = part.CFrame:PointToObjectSpace(at)
			local half = part.Size / 2
			local inside = abs(own.X) < half.X and abs(own.Y) < half.Y and abs(own.Z) < half.Z
			local far = if inside then d + r else r - d
			if far > 1e-3 and d > 1e-4 then
				local k = far / d * (if inside then -1 else 1)
				x += dx * k
				z += dz * k
				most = max(most, far)
			end
		end
	end
	return x, z, min(most, 60)
end

return Rooms
