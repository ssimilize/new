--[[
	Acts: what the server does for a measurement. Call it from the command bar or execute_luau on the server.
		Acts.fly(player, land, speed, seconds, high)      carries the player over the land along a big loop
		Acts.crater(land, cx, cz, way, back)               way "once" | "slices" | "rise": swaps 256 x 128 x 256 studs
]]
local RunService = game:GetService("RunService")
local Writer = require(script.Parent.Writer)

local Acts = {}

-- A round course that keeps 300 studs from the rim.
function Acts.at(land: any, way: number): (number, number)
	local r = land.size / 2 - 300
	local side = 2 * r
	local along = way % (4 * side)
	local k = along // side
	local t = along % side
	if k == 0 then
		return -r + t, -r
	elseif k == 1 then
		return r, -r + t
	elseif k == 2 then
		return r - t, r
	end
	return -r, r - t
end

function Acts.fly(player: any, land: any, speed: number, seconds: number, high: number, from: number?): number
	local character = player.Character
	local root = character.HumanoidRootPart
	root.Anchored = true
	local way = from or 0
	local x, z = Acts.at(land, way)
	character:PivotTo(CFrame.new(x, land.Height(x, z) + high, z))
	pcall(function()
		player:RequestStreamAroundAsync(Vector3.new(x, 0, z), 10)
	end)
	task.wait(4)
	local y = land.Height(x, z) + high
	local till = os.clock() + seconds
	while os.clock() < till do
		local dt = RunService.Heartbeat:Wait()
		way += speed * dt
		local nx, nz = Acts.at(land, way)
		y += (land.Height(nx, nz) + high - y) * (1 - math.exp(-dt * 2))
		local goal = Vector3.new(nx, y, nz)
		local ax, az = Acts.at(land, way + 60)
		character:PivotTo(CFrame.lookAt(goal, Vector3.new(ax, y, az)))
	end
	return way
end

-- The land with a hole of 100 studs radius in the middle of the region; share 0..1 = how much of it is there.
local function holed(land: any, cx: number, cz: number, share: number): any
	local copy = table.clone(land)
	copy.Height = function(x: number, z: number): number
		local d = math.sqrt((x - cx) ^ 2 + (z - cz) ^ 2) / 100
		local h = land.Height(x, z)
		if d >= 1.2 then
			return h
		end
		local bowl = if d < 1 then -58 * (1 - d * d) + 14 * d * d else 14 * (1 - (d - 1) / 0.2)
		return h + bowl * share
	end
	return copy
end

function Acts.crater(land: any, cx: number, cz: number, way: string, back: boolean?): any
	local chunks = {}
	for x = cx - 128, cx + 127, 128 do
		for z = cz - 128, cz + 127, 128 do
			table.insert(chunks, { x, z })
		end
	end
	local terrain = workspace.Terrain
	local spent, worst = 0, 0
	local began = os.clock()
	local function put(share: number, list: any)
		local t = Writer.region(terrain, holed(land, cx, cz, share), list)
		spent += t
		worst = math.max(worst, t)
	end
	local goal = if back then 0 else 1
	if way == "once" then
		put(goal, chunks)
	elseif way == "slices" then
		for _, one in chunks do
			put(goal, { one })
			task.wait()
		end
	else -- "rise": twelve steps, one chunk a frame
		for step = 1, 12 do
			for _, one in chunks do
				put(math.abs(1 - goal - step / 12), { one })
				task.wait()
			end
		end
	end
	return { seconds = os.clock() - began, work = spent, worst = worst }
end

return Acts
