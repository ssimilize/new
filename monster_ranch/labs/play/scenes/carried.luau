-- He gets up with my ranch and carries me to Plush Hills, at the weakest quality (lane hills). One client. What a frame costs before, while he
-- rises and while he walks, and whether I stay where I stand on his back.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

return {
	seconds = 100,
	hour = 16,
	server = function(stage)
		local player = stage.players[1]
		pcall(
			stage.call,
			"call",
			{ userId = player.UserId, action = "Story.Seen", payload = { step = "mama" } }
		)
		task.wait(8)
		local site = stage.call("system", { system = "Home", method = "Site", args = { player } })[1]
		stage.call(
			"system",
			{ system = "Mount", method = "Put", args = { player, site.x, 60, site.z + 20, "lab" } }
		)
		task.wait(20)
		workspace:SetAttribute("PlayStep", "home")
		task.wait(12)
		stage.call("system", { system = "Walk", method = "Show", args = { player, "plush" } })
		workspace:SetAttribute("PlayStep", "rises")
		task.wait(14)
		workspace:SetAttribute("PlayStep", "walks")
		task.wait(38)
		workspace:SetAttribute("PlayStep", "end")
	end,
	client = function(stage)
		stage.call("pref", { name = "Auto", value = false })
		stage.call("pref", { name = "Quality", value = 1 })
		local Rules = require(ReplicatedStorage.Systems.Walk.Walk) :: any
		local rows: { [string]: any } = {}
		local root = (Players.LocalPlayer.Character or Players.LocalPlayer.CharacterAdded:Wait()):WaitForChild(
			"HumanoidRootPart"
		)
		local last, lowest = nil, math.huge
		local job = RunService.Heartbeat:Connect(function(dt)
			local step = workspace:GetAttribute("PlayStep") or "start"
			local row = rows[step]
			if not row then
				row = { n = 0, sum = 0, worst = 0, slow = 0, jerk = 0 }
				rows[step] = row
			end
			row.n += 1
			row.sum += dt * 1000
			row.worst = math.max(row.worst, dt * 1000)
			row.slow += if dt > 1 / 30 then 1 else 0
			local at = root.Position
			if last then
				row.jerk = math.max(row.jerk, (at - last).Magnitude)
			end
			if step == "walks" then
				lowest = math.min(lowest, at.Y)
			end
			last = at
		end)
		repeat
			task.wait(0.5)
		until workspace:GetAttribute("PlayStep") == "end"
		job:Disconnect()
		for step, row in rows do
			stage.note(
				step,
				string.format(
					"%.1f ms a frame, worst %.0f, %d of %d over 33 ms, farthest step %.1f studs",
					row.sum / row.n,
					row.worst,
					row.slow,
					row.n,
					row.jerk
				)
			)
		end
		stage.note(
			"lowest while he walks",
			string.format("%.1f studs, his back is %d over the ground", lowest, Rules.DECK)
		)
	end,
}
