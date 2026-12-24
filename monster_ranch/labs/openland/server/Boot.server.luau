--[[
	Attributes of Workspace, set while editing:  OL_Size (studs), OL_Mode "slice" | "fast" | "saved", OL_Seed.
	What it found is in the attributes OL_Report and OL_Stand.
]]
local Players = game:GetService("Players")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")

local lab = game:GetService("ReplicatedStorage"):WaitForChild("OpenLand")
local Land = require(lab.Land)
local Writer = require(lab.Writer)

local function now(): number
	return DateTime.now().UnixTimestampMillis
end
workspace:SetAttribute("OL_Boot", now())

local size = workspace:GetAttribute("OL_Size") or 2048
local seed = workspace:GetAttribute("OL_Seed") or 7
local mode = workspace:GetAttribute("OL_Mode") or "slice"
local land = Land.new(size, seed)

local function stand(player: Player)
	player.CharacterAdded:Once(function(character)
		task.wait()
		character:PivotTo(CFrame.new(0, land.Height(0, 0) + 8, 0))
	end)
	player:LoadCharacterAsync()
end
local open = false
local function enter()
	open = true
	workspace:SetAttribute("OL_Open", now())
	for _, player in Players:GetPlayers() do
		task.spawn(stand, player)
	end
end
Players.PlayerAdded:Connect(function(player)
	if open then
		stand(player)
	end
end)

local before = Stats:GetTotalMemoryUsageMb()
local tag = Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.TerrainVoxels)
if mode == "saved" then
	enter()
else
	Writer.slots(workspace.Terrain)
	local report = Writer.world(workspace.Terrain, land, {
		budget = if mode == "slice" then 0.008 else nil,
		near = enter,
	})
	report.mode, report.size = mode, size
	report.before, report.after = before, Stats:GetTotalMemoryUsageMb()
	report.voxelsBefore, report.voxelsAfter =
		tag, Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.TerrainVoxels)
	report.done = now()
	workspace:SetAttribute("OL_Report", HttpService:JSONEncode(report))
	print("[OL] " .. HttpService:JSONEncode(report))
end
