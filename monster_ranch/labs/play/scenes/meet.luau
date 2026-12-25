-- A meeting as a player has it (wish of the lead for the first gate): on the lawn where every story begins a Mochibun grazes. She rides up from 26
-- studs away, it lifts its head, she challenges it, paw to paw; its light passes over to her; it sits in her hands, gets its light back, and comes
-- along. Its family knows her by one heart already, so that it all fits into one film. Real rules, only the thumbs are told: every clash is tapped
-- 0.45 s after the wild one has changed, the stroking counts as well done. One client; film from PlayRide1 on, about 45 seconds.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local thumb = require(script.Parent.thumb) :: any

local X, Z = 0, 60
local LINE = "mochibun"
local THUMB = 0.45 -- seconds
local STROKES = 6 -- seconds it is stroked

return {
	seconds = 95,
	server = function(stage)
		local player = stage.players[1]
		local function system(name: string, method: string, ...: any): any
			local answer = stage.call("system", { system = name, method = method, args = { ... } })
			return answer and answer[1]
		end
		system("Friends", "Trust", player, LINE, 1)
		thumb.start(stage, X, Z, 0)
		local function wild(size: number, x: number, z: number): any
			local key = system(
				"Wild",
				"Spawn",
				{ line = LINE, stuff = "ink", size = size, x = X + x, z = Z + z, r = math.pi / 2, life = 300 }
			)
			if key then
				system("Wild", "Tell", key, "graze", 40)
			end
			return key
		end
		local key = wild(1, 3, -34)
		workspace:SetAttribute("PlayWild", key)
		script.Parent.Parent:WaitForChild("PlayReport").OnServerEvent:Connect(function(_, kind)
			if kind == "look" then -- it has heard her
				system("Wild", "Face", key, X, Z - 14)
				system("Wild", "Tell", key, "look", 6)
			end
		end)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local Big = require(ReplicatedStorage.Content.Big) :: any
		local id = "u" .. Players.LocalPlayer.UserId
		local report = script.Parent.Parent.PlayReport
		local my = thumb.new(stage)
		my.size(1)
		my.stop(6) -- until the camera of the bus runs
		my.step("she sees it")
		my.stop(1.2)
		my.to(X, Z - 8, 2, 4)
		report:FireServer("look")
		my.step("it has heard her")
		my.stop(1.4)
		my.to(X, Z - 18, 2, 4)
		my.stop(1)
		my.step("challenge")
		stage.call(
			"request",
			{ action = "Ring.Challenge", payload = { key = workspace:GetAttribute("PlayWild") } }
		)
		local began, beat, seen, tapped = os.clock(), 0, nil, false
		while os.clock() - began < 40 do
			RunService.RenderStepped:Wait()
			local row = my.system("Ring", "Fight")
			if not row then
				if beat > 0 or os.clock() - began > 6 then
					break
				end
				continue
			end
			if row.beat ~= beat then
				beat, seen, tapped = row.beat, nil, false
			end
			if row.foe.turn == row.beat and not seen then
				seen = os.clock()
			end
			if seen and not tapped and os.clock() - seen > THUMB then
				tapped = true
				local side = row.sides[id]
				local size, value = nil, -9
				for body = 0, 3 do
					local worth = Big.clash(body, row.foe.body)
					if bit32.band(side.may, 2 ^ body) ~= 0 and worth > value then
						size, value = body, worth
					end
				end
				if size then
					my.system("Big", "Tap", size)
				end
			end
		end
		stage.note("clashes", string.format("%d in %.1f s", beat, os.clock() - began))
		my.step("in her hands")
		my.stop(3 + STROKES)
		for _, one in { { "Hold.Done", { share = 90 } }, { "Hold.Give", { back = true } } } do
			local answer = stage.call("request", { action = one[1], payload = one[2] })
			local got = answer and answer[2]
			stage.note(
				one[1],
				if type(got) == "table"
					then string.format(
						"%s hearts of %s, joined %s",
						tostring(got.hearts),
						tostring(got.need),
						tostring(got.joined)
					)
					else tostring(answer and answer[1]) .. " " .. tostring(got)
			)
			my.stop(2.6)
		end
		my.step("it is with her")
		my.stop(2)
		pcall(my.to, X + 6, Z - 60, 4, 6)
		my.stop(1)
		my.step("over")
		my.stop(10) -- a film that is still running is lost when the play ends
		my.done()
	end,
}
