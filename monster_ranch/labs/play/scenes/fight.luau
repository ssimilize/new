-- Two whole fights as a player has them (lane ring): a wild house from the bow to the lights in her hand and the little one in her hands, then an
-- old hill. Nobody touches the screen: every beat is tapped through the ladder of Big as a thumb would, 0.45 s after the wild one has changed.
-- PlayStep changes when a picture is worth taking: `house 3 seen`, `house 3 tapped`, `house 3 clash`. The notes: frames while it is fought, beats, who won.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local THUMB = 0.45 -- seconds
local FIGHTS = {
	{ name = "house", line = "budling", stuff = "ink", size = 2, x = 300, z = 300 },
	{ name = "hill", line = "gravitoad", stuff = "ink", size = 3, x = 300, z = 380 },
}

local function step(name: string)
	workspace:SetAttribute("PlayStep", name)
end

return {
	seconds = 150,
	server = function(stage)
		local player = stage.players[1]
		local function system(name: string, method: string, ...: any): any
			local answer = stage.call("system", { system = name, method = method, args = { ... } })
			return answer and answer[1]
		end
		pcall(
			stage.call,
			"call",
			{ userId = player.UserId, action = "Story.Seen", payload = { step = "mama" } }
		)
		for _, reason in { "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film" } do
			system("Big", "Grant", player, reason)
		end
		for index, one in FIGHTS do
			system("Mount", "Put", player, one.x, 60, one.z, "lab")
			task.wait(4)
			local key = system("Wild", "Spawn", {
				line = one.line,
				stuff = one.stuff,
				size = one.size,
				x = one.x + 14 + one.size * 12,
				z = one.z,
			})
			if not key then
				warn("[fight] no room for a wild " .. one.name)
				continue
			end
			workspace:SetAttribute("PlayWild", key)
			workspace:SetAttribute("PlayFight", index)
			local till = os.clock() + 62
			while os.clock() < till and workspace:GetAttribute("PlayFought") ~= index do
				task.wait(0.1)
			end
		end
	end,
	client = function(stage)
		local Big = require(ReplicatedStorage.Content.Big) :: any
		local id = "u" .. Players.LocalPlayer.UserId
		local function system(name: string, method: string, ...: any): any
			local answer = stage.call("system", { system = name, method = method, args = { ... } })
			return answer and answer[1]
		end
		local function best(row): number?
			local side = row.sides[id]
			local size, value = nil, -9
			for body = 0, 3 do
				local worth = Big.clash(body, row.foe.body)
				if bit32.band(side.may, 2 ^ body) ~= 0 and worth > value then
					size, value = body, worth
				end
			end
			return size
		end
		for index, one in FIGHTS do
			while workspace:GetAttribute("PlayFight") ~= index do
				task.wait(0.1)
			end
			task.wait(2.5) -- it has arrived and looks
			stage.call("request", {
				action = "Ring.Challenge",
				payload = { key = workspace:GetAttribute("PlayWild") },
			})
			local frames, beat, seen, tapped, beats = {}, 0, nil, false, 0
			local began = os.clock()
			step(one.name .. " begins")
			while os.clock() - began < 50 do
				table.insert(frames, RunService.RenderStepped:Wait() * 1000)
				local row = system("Ring", "Fight")
				if not row then
					if beats > 0 or os.clock() - began > 6 then
						break
					end
					continue
				end
				if row.beat ~= beat then
					if beat > 0 then
						step(one.name .. " " .. beat .. " clash")
					end
					beat, seen, tapped, beats = row.beat, nil, false, beats + 1
				end
				if row.foe.turn == row.beat and not seen then
					seen = os.clock()
					step(one.name .. " " .. beat .. " seen")
				end
				if seen and not tapped and os.clock() - seen > THUMB then
					tapped = true
					local size = best(row)
					if size then
						system("Big", "Tap", size)
						step(one.name .. " " .. beat .. " tapped")
					end
				end
			end
			table.sort(frames)
			stage.note(
				one.name,
				string.format(
					"%d beats in %.1f s; frames median %.1f ms, 95 of 100 under %.1f, worst %.0f",
					beats,
					os.clock() - began,
					frames[math.ceil(#frames / 2)] or 0,
					frames[math.ceil(#frames * 0.95)] or 0,
					frames[#frames] or 0
				)
			)
			step(one.name .. " over")
			task.wait(3)
			step(one.name .. " in her hands")
			task.wait(if index == 1 then 22 else 6) -- it is held, or hops down by itself when nobody does
			workspace:SetAttribute("PlayFought", index)
		end
		step("over")
	end,
}
