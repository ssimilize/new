-- Everybody walks about, turns, and changes size every few seconds: what a normal minute costs.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

return {
	seconds = 40,
	client = function(stage)
		local player = Players.LocalPlayer
		local module = player.PlayerScripts:FindFirstChild("PlayerModule")
		if module then
			(require :: any)(module):GetControls():Disable() -- it would stop her in every frame
		end
		local rng = Random.new(stage.index)
		local way, till, sizes = Vector3.zero, 0, 0
		local began = os.clock()
		while os.clock() - began < stage.seconds do
			if os.clock() > till then
				till = os.clock() + rng:NextNumber(3, 7)
				local angle = rng:NextNumber(0, math.pi * 2)
				way = Vector3.new(math.cos(angle), 0, math.sin(angle))
				local lead = stage.call("system", { system = "Mount", method = "Lead" })
				if lead and lead[1] then
					local answer = stage.call(
						"request",
						{ action = "Big.Size", payload = { key = lead[1], size = rng:NextInteger(0, 2) } }
					)
					sizes += if answer and answer[1] then 1 else 0
				end
			end
			player:Move(way, false)
			RunService.RenderStepped:Wait()
		end
		stage.note("sizes changed", sizes)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		stage.note("ended at", root and tostring(root.Position) or "nowhere")
	end,
}
