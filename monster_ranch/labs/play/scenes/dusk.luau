-- King Pudding comes to Toon Meadows (lane hills). One client who stands before him: a picture at every PlayStep, and what a frame costs.
local RunService = game:GetService("RunService")

return {
	seconds = 100,
	hour = 18.5,
	server = function(stage)
		local player = stage.players[1]
		pcall(
			stage.call,
			"call",
			{ userId = player.UserId, action = "Story.Seen", payload = { step = "mama" } }
		)
		task.wait(8)
		local see = stage.call("system", { system = "Dusk", method = "Come", args = { "toon" } })[1]
		stage.call(
			"system",
			{
				system = "Mount",
				method = "Put",
				args = { player, see.x - see.fx * 170, 30, see.z - see.fz * 170, "lab" },
			}
		)
		task.wait(20)
		workspace:SetAttribute("PlayStep", "comes")
		task.wait(32)
		workspace:SetAttribute("PlayStep", "wish")
		task.wait(30)
		workspace:SetAttribute("PlayStep", "end")
	end,
	client = function(stage)
		stage.call("pref", { name = "Auto", value = false })
		stage.call("pref", { name = "Quality", value = 1 })
		local rows: { [string]: any } = {}
		local job = RunService.Heartbeat:Connect(function(dt)
			local step = workspace:GetAttribute("PlayStep") or "start"
			local row = rows[step] or { n = 0, sum = 0, worst = 0 }
			rows[step] = row
			row.n += 1
			row.sum += dt * 1000
			row.worst = math.max(row.worst, dt * 1000)
		end)
		repeat
			task.wait(0.5)
		until workspace:GetAttribute("PlayStep") == "end"
		job:Disconnect()
		for step, row in rows do
			stage.note(step, string.format("%.1f ms a frame, worst %.0f", row.sum / row.n, row.worst))
		end
	end,
}
