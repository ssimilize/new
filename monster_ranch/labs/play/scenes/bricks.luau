-- The bricks (lane tools, FILM.md film two, shots 3 and 4): four from kitten to hill, then forty round a curve with a large one at the end.
-- Nobody helps: the player walks into the first brick and lets go of the stick, and the picture runs along with the row.
-- PlayStep changes when a picture is worth taking. The notes say how long the frames are while it falls and what it costs in things.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BRICK = "home_brick"
local FOUR = { { -34, 2, 0 }, { -32, 2, 1 }, { -26, 2, 2 }, { -6, 2, 3 } }

return {
	seconds = 75,
	server = function(stage)
		local Rules = require(ReplicatedStorage.Systems.Home.Rules) :: any
		local function system(name: string, method: string, ...: any): any
			local answer = stage.call("system", { system = name, method = method, args = { ... } })
			return answer and answer[1]
		end
		local player = stage.players[1]
		stage.call("set", { userId = player.UserId, path = { "Home", "step" }, value = 8 })
		for _, reason in { "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film" } do
			system("Big", "Grant", player, reason)
		end
		local function put(x: number, z: number, turn: number, size: number)
			local slot = system("Home", "Add", player, BRICK, x, z, turn)
			if slot and size ~= 1 then
				local key = Rules.key(player.UserId, slot)
				if system("Big", "SetSize", player, key, size) ~= true then
					stage.note("no light for size " .. size, true)
				end
			end
		end
		for _, one in FOUR do
			put(one[1], one[2], 2, one[3])
		end
		for index = 1, 40 do
			local a = index / 40 * math.pi * 1.5
			put(
				math.round(math.cos(a) * 34),
				math.round(math.sin(a) * 34) + 60,
				math.round(-a / math.pi * 4) % 8,
				if index == 40 then 2 else 1
			)
		end
		local at = Rules.frame(system("Home", "Site", player)) * Vector3.new(-46, 0, 12)
		system("Mount", "Put", player, at.X, 60, at.Z, "lab")
		workspace:SetAttribute("PlayBricks", true)
	end,
	client = function(stage)
		local Rules = require(ReplicatedStorage.Systems.Home.Rules) :: any
		local player = Players.LocalPlayer
		local module = player.PlayerScripts:FindFirstChild("PlayerModule")
		if module then
			(require :: any)(module):GetControls():Disable()
		end
		while not workspace:GetAttribute("PlayBricks") do
			task.wait()
		end
		task.wait(5)
		local function system(name: string, method: string, ...: any): any
			local answer = stage.call("system", { system = name, method = method, args = { ... } })
			return answer and answer[1]
		end
		local frame = Rules.frame(system("Home", "Mine"))
		local function playing(): boolean
			return system("Chain", "Playing", player.UserId) == true
		end
		-- Walks there until something begins to fall, and lets go.
		local function touch(x: number, z: number): boolean
			local to, till = frame * Vector3.new(x, 0, z), os.clock() + 8
			while os.clock() < till and not playing() do
				local root = player.Character and player.Character.PrimaryPart
				local way = if root then (to - root.Position) * Vector3.new(1, 0, 1) else Vector3.zero
				if way.Magnitude < 0.5 then
					break
				end
				player:Move(way.Unit * 0.6, false)
				RunService.RenderStepped:Wait()
			end
			player:Move(Vector3.zero, false)
			return playing()
		end
		local function row(name: string, x: number, z: number)
			workspace:SetAttribute("PlayStep", name)
			local before = #workspace:GetDescendants()
			if not touch(x, z) then
				stage.note(name .. ": it does not answer", true)
				return
			end
			local list, most, began = {}, 0, os.clock()
			while playing() and os.clock() - began < 25 do
				table.insert(list, RunService.RenderStepped:Wait() * 1000)
				if #list % 30 == 0 then
					most = math.max(most, #workspace:GetDescendants())
				end
			end
			table.sort(list)
			stage.note(
				name,
				string.format(
					"%.1f s, frames median %.1f ms, worst %.0f ms, things at most +%d",
					os.clock() - began,
					list[math.ceil(#list / 2)] or 0,
					list[#list] or 0,
					most - before
				)
			)
		end
		row("four bricks", FOUR[1][1], FOUR[1][2])
		task.wait(2)
		local a = math.pi * 1.5 / 40
		row("forty round a curve", math.cos(a) * 34, math.sin(a) * 34 + 60)
		task.wait(2)
		row("four again", FOUR[1][1], FOUR[1][2])
		workspace:SetAttribute("PlayStep", "over")
	end,
}
