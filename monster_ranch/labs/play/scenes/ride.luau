-- One thumb, 60 seconds, all four sizes (lane body): a kitten on the west road of Toon Meadows, a horse at a gallop, a house, a hill that
-- runs to the lake and stands still; then as a house from leaf to leaf up the beanstalk, and down again as a kitten in the air who is a
-- house before the ground comes. One client. To be filmed from "PlayStep" 1 on; the notes say how long each part took and how smooth.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local STALK = Vector3.new(-380, 0, -85)

return {
	seconds = 80,
	server = function(stage)
		local player = stage.players[1]
		for _, reason in
			{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
		do
			stage.call("system", { system = "Big", method = "Grant", args = { player, reason } })
		end
		stage.call("system", { system = "Mount", method = "Put", args = { player, -445, 20, 330, "lab", 0 } })
		workspace:SetAttribute("PlayRide", true)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local player = Players.LocalPlayer
		local module = player.PlayerScripts:FindFirstChild("PlayerModule")
		if module then
			(require :: any)(module):GetControls():Disable() -- it would stop her in every frame
		end
		while not workspace:GetAttribute("PlayRide") do
			task.wait()
		end
		task.wait(4)
		local function system(name: string, method: string, ...: any): any
			local answer = stage.call("system", { system = name, method = method, args = { ... } })
			return answer and answer[1]
		end
		local function place(): Vector3
			return system("Mount", "Place").Position
		end
		local human = (player.Character or player.CharacterAdded:Wait()):WaitForChild("Humanoid") :: Humanoid
		local jump = 0 -- until then the button is held
		local link = RunService.RenderStepped:Connect(function()
			human.Jump = os.clock() < jump
		end)
		local function hop(seconds: number)
			jump = os.clock() + seconds
		end
		-- The thumb points there until she is there; `each` may press jump or change on the way.
		local function to(x: number, z: number, near: number, most: number, each: ((number) -> ())?)
			local began = os.clock()
			while os.clock() - began < most do
				local at = place()
				local way = Vector3.new(x - at.X, 0, z - at.Z)
				if way.Magnitude < near then
					break
				end
				player:Move(way.Unit, false)
				if each then
					each(os.clock() - began)
				end
				RunService.RenderStepped:Wait()
			end
		end
		local function stop(seconds: number)
			player:Move(Vector3.zero, false)
			task.wait(seconds)
		end
		local function size(n: number)
			system("Big", "Tap", n)
		end
		local part, began, frames, worst = 0, os.clock(), 0, 0
		local watch = RunService.RenderStepped:Connect(function(dt)
			frames += 1
			worst = math.max(worst, dt * 1000)
		end)
		local function step(name: string)
			if part > 0 then
				stage.note(
					"part " .. part,
					string.format(
						"%.1f s, %.0f frames a second, longest %.0f ms",
						os.clock() - began,
						frames / (os.clock() - began),
						worst
					)
				)
			end
			part, began, frames, worst = part + 1, os.clock(), 0, 0
			workspace:SetAttribute("PlayStep", part)
			workspace:SetAttribute("PlayPart", name)
		end

		step("kitten")
		size(0)
		local hopped = 0
		to(-445, 245, 6, 6, function(t)
			if t > 1.2 and hopped == 0 or t > 2.6 and hopped == 1 then
				hopped += 1
				hop(0.25)
			end
		end)
		step("horse")
		size(1)
		hopped = 0
		to(-442, 150, 10, 7, function(t)
			if t > 1.2 and hopped == 0 then
				hopped = 1
				hop(0.3)
			end
		end)
		-- in a curve through the herd that lives there, and over one of them
		to(-385, 105, 10, 7, function(t)
			if t > 0.9 and hopped == 1 then
				hopped = 2
				hop(0.3)
			end
		end)
		to(-425, 20, 10, 7)
		step("house")
		size(2)
		to(-445, -20, 10, 5)
		step("hill")
		size(3)
		to(-250, 60, 20, 6)
		stop(3)
		-- Up the beanstalk: a hill jumps beside it and is a kitten at the top, 150 studs high, who comes down on the third leaf.
		to(-398, -18, 7, 8)
		step("beanstalk")
		stop(0.6)
		local Things = require(game:GetService("ReplicatedStorage").Systems.Land.Things) :: any
		local leaves = {}
		for _, row in Things.of("toon") do
			if row.recipe == "toon/leaf" and (Vector3.new(row.x, 0, row.z) - STALK).Magnitude < 40 then
				table.insert(leaves, Things.place(row, 1).Position)
			end
		end
		table.sort(leaves, function(a, b)
			return a.Y < b.Y
		end)
		-- until the way up is over
		local function rises()
			local high = place().Y
			local still = 0
			while still < 2 do
				RunService.RenderStepped:Wait()
				local now = place().Y
				still = if now > high + 0.05 then 0 else still + 1
				high = math.max(high, now)
			end
		end
		hop(0.8)
		task.wait(0.15)
		rises()
		size(0)
		task.wait(0.25)
		local high = place().Y
		local leaf = leaves[3]
		-- the middle of a leaf lies further out from the stem than where it is fastened
		local out = Vector3.new(leaf.X - STALK.X, 0, leaf.Z - STALK.Z).Unit * 14
		to(leaf.X + out.X, leaf.Z + out.Z, 1.5, 3.5)
		stage.note(
			"how high",
			string.format("%.0f, and stands at %.0f on the leaf at %.0f", high, place().Y, leaf.Y)
		)
		stop(1.2)
		size(2) -- a house on a leaf ..
		stop(1.6)
		step("down")
		size(0) -- .. that is suddenly light: the leaf throws her
		local grown = false
		to(-300, 20, 10, 9, function(t)
			local at = place()
			if t > 0.8 and not grown and at.Y < (system("Land", "Height", at.X, at.Z) or 0) + 50 then
				grown = true
				size(2)
			end
		end)
		stop(2)
		step("end")
		watch:Disconnect()
		link:Disconnect()
		stage.note("ended at", tostring(place()))
	end,
}
