-- Two friends on one body (lane body): he comes to her as a horse, asks and climbs up behind her on a house; they gallop; he puts one of
-- his lights into her hand; she is a hill with him on her head; she is small again and he comes down beside her; then both put their
-- lights into one thing, and it is as large as neither could make it alone. Two clients; film the first one from PlayStep 1 on, then the
-- second. Both go by the clock of the server. The notes say how long each answer took and how evenly each sees the other move.
local RunService = game:GetService("RunService")
local thumb = require(script.Parent.thumb) :: any

local X, Z = -445, 330 -- the west road, as in beside

return {
	seconds = 64,
	server = function(stage)
		thumb.start(stage, X, Z, 0)
		thumb.start(stage, X + 26, Z - 20, 1, 2)
		task.wait(5)
		workspace:SetAttribute("PlayFriends", workspace:GetServerTimeNow())
	end,
	client = function(stage)
		if stage.index > 2 then
			return
		end
		local my = thumb.new(stage)
		local her = stage.index == 1
		my.size(if her then 2 else 1)
		while not workspace:GetAttribute("PlayFriends") do
			task.wait()
		end
		local began = workspace:GetAttribute("PlayFriends") :: number
		local function at(second: number)
			task.wait(math.max(0, began + second - workspace:GetServerTimeNow()))
		end
		local other
		for _, one in game:GetService("Players"):GetPlayers() do
			if one ~= game:GetService("Players").LocalPlayer then
				other = one
			end
		end
		if not other then
			stage.note("alone", true)
			return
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
		local worst, last = 0, nil
		local watch = RunService.RenderStepped:Connect(function(dt)
			local seen = my.system("Mount", "Seen", other.UserId)
			if seen then
				if last then
					worst = math.max(worst, (seen.at - last).Magnitude - seen.speed * dt)
				end
				last = seen.at
			end
		end)
		local function smooth(name: string)
			stage.note("the other one " .. name, string.format("largest jump %.2f studs", worst))
			worst = 0
		end

		at(3)
		my.step("he comes to her")
		if not her then
			my.to(X + 9, Z - 4, 3, 2)
			my.stop(0)
		end
		at(5.5)
		my.step("he climbs up behind her")
		if her then
			at(6.6)
			ask("she says yes", "Mount.Lift", { user = other.UserId })
		else
			ask("he asks to climb up", "Mount.Climb", { user = other.UserId })
		end
		at(9.5)
		worst = 0
		my.step("off they go")
		if her then
			my.to(X, 190, 10, 7)
			my.stop(0)
		end
		at(17)
		smooth("while they ride")
		my.step("one of his for her")
		if not her then
			my.system("Big", "Lend", other.UserId, 1)
		end
		at(20)
		my.step("a hill, and he on her head")
		if her then
			my.size(3)
			at(22)
			my.to(X, 60, 16, 5)
			my.stop(0)
		end
		at(28.5)
		smooth("on a hill")
		my.step("small again")
		if her then
			my.size(0)
		end
		at(32)
		my.step("the lights of both in one thing")
		if not her then
			stage.call("request", { action = "Mount.Off", payload = {} })
		end
		task.wait(1)
		-- the nearest thing that is a horse by nature, for both the same: she looks from where the server has her
		local place = if her then my.place() else (last or my.place())
		local best, near = nil, 160
		for _, thing in my.system("Land", "Things", place.X, place.Z, 160) or {} do
			local far = (Vector3.new(thing.x, 0, thing.z) - Vector3.new(place.X, 0, place.Z)).Magnitude
			if thing.natural == 1 and far < near then
				best, near = thing, far
			end
		end
		stage.note(
			"the thing",
			best and string.format("%s %s, %.0f studs away", best.key, best.recipe, near) or "none"
		)
		if best then
			my.to(best.x + (if her then 9 else -9), best.z + 14, 4, 6)
			my.stop(0)
			at(if her then 42 else 45)
			my.system("Big", "Wish", best.key, if her then 2 else 3)
		end
		at(50)
		my.step("both look at it")
		at(54)
		watch:Disconnect()
		my.done()
	end,
}
