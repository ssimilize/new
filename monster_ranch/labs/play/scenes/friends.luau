-- Two friends (lane body): the first becomes a house, the second asks and climbs up behind, they ride, one lends a light, the front one
-- gets small with somebody on her back. The notes say what each of them saw of the other and how long every answer took.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local function push(player, way: Vector3, seconds: number)
	local till = os.clock() + seconds
	while os.clock() < till do
		player:Move(way, false)
		RunService.RenderStepped:Wait()
	end
	player:Move(Vector3.zero, false)
end

return {
	seconds = 60,
	server = function(stage)
		for i, player in stage.players do
			for _, reason in
				{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
			do
				stage.call("system", { system = "Big", method = "Grant", args = { player, reason } })
			end
			stage.call(
				"system",
				{ system = "Mount", method = "Put", args = { player, 180 + i * 10, 20, 60, "lab" } }
			)
		end
		workspace:SetAttribute("PlayFriends", true)
	end,
	client = function(stage)
		local player = Players.LocalPlayer
		local module = player.PlayerScripts:FindFirstChild("PlayerModule")
		if module then
			(require :: any)(module):GetControls():Disable()
		end
		while not workspace:GetAttribute("PlayFriends") do
			task.wait()
		end
		task.wait(3)
		local other
		for _, one in Players:GetPlayers() do
			if one ~= player then
				other = one
			end
		end
		if not other then
			stage.note("alone", true)
			return
		end
		local function mount(method: string, ...: any): any
			local answer = stage.call("system", { system = "Mount", method = method, args = { ... } })
			return answer and answer[1]
		end
		local function ask(name: string, action: string, payload: any)
			local went = os.clock()
			local answer = stage.call("request", { action = action, payload = payload })
			stage.note(
				name,
				string.format(
					"%s %s, %.0f ms",
					tostring(answer and answer[1]),
					tostring(answer and answer[2]),
					(os.clock() - went) * 1000
				)
			)
		end
		-- How the other one moves here: the largest jump between two frames, against what her speed explains.
		local worst, frames, last = 0, 0, nil
		local watch = RunService.RenderStepped:Connect(function(dt)
			local seen = mount("Seen", other.UserId)
			if seen then
				if last then
					worst = math.max(worst, (seen.at - last).Magnitude - seen.speed * dt)
				end
				last = seen.at
				frames += 1
			end
		end)
		local first = stage.index == 1
		if first then
			ask("a house", "Big.Size", { key = mount("Lead"), size = 2 })
		end
		task.wait(3)
		stage.note("sees the other", string.format("%s, worst jump %.2f studs", tostring(last), worst))
		workspace:SetAttribute("PlayStep", 1)
		if not first then
			ask("asks to climb up", "Mount.Climb", { user = other.UserId })
		end
		task.wait(1.5)
		if first then
			ask("says yes", "Mount.Lift", { user = other.UserId })
		end
		task.wait(3)
		worst = 0
		workspace:SetAttribute("PlayStep", 2)
		if first then
			push(player, Vector3.new(0.4, 0, -1).Unit, 10)
		else
			task.wait(10)
		end
		stage.note(
			"while riding",
			string.format("%s, worst jump %.2f studs in %d frames", tostring(last), worst, frames)
		)
		if not first then
			ask("lends a light", "Big.Lend", { user = other.UserId, n = 1 })
		end
		task.wait(3)
		workspace:SetAttribute("PlayStep", 3)
		if first then
			ask("small again", "Big.Size", { key = mount("Lead"), size = 0 })
		end
		task.wait(4)
		workspace:SetAttribute("PlayStep", 4)
		stage.note(
			"at the end",
			string.format("I am at %s, the other at %s", tostring(mount("Place").Position), tostring(last))
		)
		watch:Disconnect()
	end,
}
