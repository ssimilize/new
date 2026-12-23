--[[
	FixedCFrame: the engine's CFrame library for code that runs in Lune.

	Lune 0.10.5 builds CFrame.lookAt, CFrame.lookAlong and CFrame.new(from, to) wrongly: a camera that looks along -Z
	comes out turned by half a circle, and one that looks down looks up. These three are made here from the axes;
	everything else is Lune's own. RobloxMock.spec checks both; delete this file when Lune has it right.
]]

local roblox = require("@lune/roblox")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local function along(at, direction, up)
	local look = direction.Unit
	if look ~= look or direction.Magnitude < 1e-12 then
		return CFrame.new(at)
	end
	local right = look:Cross(up or Vector3.yAxis)
	if right.Magnitude < 1e-6 then -- straight up or down
		right = if math.abs(look.X) < 0.9 then Vector3.xAxis else Vector3.zAxis
		right = (right - look * right:Dot(look))
	end
	right = right.Unit
	return CFrame.fromMatrix(at, right, right:Cross(look), -look)
end

local FixedCFrame = {}

function FixedCFrame.lookAt(at, target, up)
	return along(at, target - at, up)
end

function FixedCFrame.lookAlong(at, direction, up)
	return along(at, direction, up)
end

function FixedCFrame.new(...)
	local first, second = ...
	if select("#", ...) == 2 and typeof(first) == "Vector3" and typeof(second) == "Vector3" then
		return along(first, second - first)
	end
	return CFrame.new(...)
end

return setmetatable(FixedCFrame, { __index = CFrame })
