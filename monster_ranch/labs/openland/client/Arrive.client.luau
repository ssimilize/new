-- Writes down when this client stands on solid ground for the first time.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { workspace.Terrain }
local started = DateTime.now().UnixTimestampMillis
while true do
	RunService.Heartbeat:Wait()
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and root and humanoid.FloorMaterial ~= Enum.Material.Air then
		if workspace:Raycast(root.Position, Vector3.new(0, -12, 0), params) then
			break
		end
	end
end
workspace:SetAttribute("OL_ClientStart", started)
workspace:SetAttribute("OL_ClientStand", DateTime.now().UnixTimestampMillis)
print("[OL] stands")
