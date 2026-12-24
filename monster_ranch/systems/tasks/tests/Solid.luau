--[[
	Solid: walls, floors and roofs that hold, for specs and pictures. The engine's rays answer nothing without Studio, so mount would fall
	through every room of parts, and nobody would notice. Asks the boxes of client/Walls the same three questions as mount's client/Rooms.
		Solid.on(c)      after the client has started; c = the client harness
]]
local Solid = {}

local function boxes(workspace: any): { any }
	local list = {}
	for _, folder in workspace:GetChildren() do
		if folder.Name == "TaskWalls" then
			for _, part in folder:GetChildren() do
				if part.CanCollide then
					table.insert(list, part)
				end
			end
		end
	end
	return list
end

function Solid.on(c: any)
	local game = c.globals.game
	local workspace, V3 = c.globals.workspace, c.globals.Vector3
	local Rooms = c:require(game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Mount.Rooms)

	local function over(part: any, x: number, z: number): boolean
		local own = part.CFrame:PointToObjectSpace(V3.new(x, part.Position.Y, z))
		return math.abs(own.X) < part.Size.X / 2 and math.abs(own.Z) < part.Size.Z / 2
	end

	function Rooms.floor(x: number, z: number, top: number): number?
		local best = nil
		for _, part in boxes(workspace) do
			local y = part.Position.Y + part.Size.Y / 2
			if y <= top + 0.05 and y > top - 300 and y > (best or -math.huge) and over(part, x, z) then
				best = y
			end
		end
		return best
	end

	function Rooms.roof(x: number, z: number, low: number): number
		local best = math.huge
		for _, part in boxes(workspace) do
			local y = part.Position.Y - part.Size.Y / 2
			if y >= low and y < low + 160 and y < best and over(part, x, z) then
				best = y
			end
		end
		return best
	end

	function Rooms.push(x: number, z: number, r: number, low: number, high: number): (number, number, number)
		local most = 0
		for _, part in boxes(workspace) do
			local y, half = part.Position.Y, part.Size / 2
			if y - half.Y < high - 0.12 * (high - low) and y + half.Y > low + 0.12 * (high - low) then
				local own = part.CFrame:PointToObjectSpace(V3.new(x, y, z))
				local nx, nz = math.clamp(own.X, -half.X, half.X), math.clamp(own.Z, -half.Z, half.Z)
				local dx, dz = own.X - nx, own.Z - nz
				local d = math.sqrt(dx * dx + dz * dz)
				local far = 0
				if d == 0 then -- in the wall: out over the nearest side
					local sx, sz = half.X - math.abs(own.X), half.Z - math.abs(own.Z)
					if sx < sz then
						far = sx + r
						dx, dz = (if own.X < 0 then -1 else 1), 0
					else
						far = sz + r
						dx, dz = 0, (if own.Z < 0 then -1 else 1)
					end
					d = 1
				else
					far = r - d
				end
				if far > 1e-3 then
					local out = part.CFrame:VectorToWorldSpace(V3.new(dx / d, 0, dz / d)) * far
					x += out.X
					z += out.Z
					most = math.max(most, far)
				end
			end
		end
		return x, z, math.min(most, 60)
	end
end

return Solid
