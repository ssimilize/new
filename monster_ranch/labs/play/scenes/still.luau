--[[
	One client that holds still (lane land): place, hour, weather and single values of the light are set from outside while it runs, to find a
	night by eye. It stands until the seconds are over or the attribute StillEnd is set.

	  workspace:SetAttribute("Still", json)      on the client (execute_luau, Client)
	    { place = "pond" } or { eye = {x, up, z}, look = {x, up, z}, fov }      up = studs over the ground
	    hour = 23      coat = "clear" | a weather      quality = 1..3
	    light = { shade = "7378B2", bright = 2, .. }      keys of a look (core/client/Stage/Looks), hex = a colour; {} = as it is written
	  workspace:GetAttribute("StillNow")         what is on the screen: goes up by one when everything asked for is there
]]
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local PLACES = { -- eye, look, field of view; the same four in every hour
	pond = { { -74, 8, 44 }, { 20, 3, -20 }, 66 },
	meadow = { { -60, 30, 230 }, { 60, 10, -60 }, 66 },
	village = { { -322, 9, -252 }, { -336, 9, -340 }, 66 },
	home = { { 117, 14, 470 }, { 117, 6, 552 }, 66 },
}

return {
	seconds = 900,
	hour = 12,
	server = function(stage)
		local Ground = require(ReplicatedStorage.Systems.Land.Ground) :: any
		local player = stage.players[1]
		local was
		while not workspace:GetAttribute("StillEnd") do
			local at = player:GetAttribute("StillAt") or workspace:GetAttribute("StillAt")
			if at and at ~= was then
				was = at
				stage.call("system", {
					system = "Mount",
					method = "Put",
					args = { player, at.X, Ground.Height(at.X, at.Z) + 1, at.Z, "still", at.Y },
				})
			end
			task.wait(0.1)
		end
	end,
	client = function(stage)
		local Ground = require(ReplicatedStorage.Systems.Land.Ground) :: any
		local camera = workspace.CurrentCamera
		local frame, fov
		RunService:BindToRenderStep("Still", Enum.RenderPriority.Last.Value, function()
			if frame then
				camera.CFrame, camera.FieldOfView = frame, fov
			end
		end)
		local said, count = nil, 0
		while not workspace:GetAttribute("StillEnd") do
			local now = workspace:GetAttribute("Still")
			if now and now ~= said then
				said = now
				local ask = HttpService:JSONDecode(now)
				local row = ask.place and PLACES[ask.place]
					or ask.eye and { ask.eye, ask.look, ask.fov or 66 }
				if row then
					local function point(p)
						return Vector3.new(p[1], Ground.Height(p[1], p[3]) + p[2], p[3])
					end
					frame, fov = CFrame.lookAt(point(row[1]), point(row[2])), row[3]
				end
				if ask.quality then
					stage.call("pref", { name = "Auto", value = false })
					stage.call("pref", { name = "Quality", value = ask.quality })
				end
				if ask.hour or ask.coat then
					stage.call(
						"system",
						{ system = "Land", method = "Ask", args = { ask.hour, ask.coat or "clear" } }
					)
				end
				if ask.light then
					local change = {}
					for key, value in ask.light do
						change[key] = if type(value) == "string" then Color3.fromHex(value) else value
					end
					stage.call(
						"layer",
						{ layer = "Stage", path = "Light.Push", args = { "still", change, 0.01 } }
					)
				end
				task.wait(0.8)
				count += 1
				workspace:SetAttribute("StillNow", count)
			end
			task.wait(0.05)
		end
		RunService:UnbindFromRenderStep("Still")
	end,
}
