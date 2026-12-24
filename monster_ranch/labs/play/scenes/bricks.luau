-- The bricks (lane tools, FILM.md film two, shots 3 and 4): four from kitten to hill, then thirty round a curve with a large one at the end.
-- Nobody helps: the player walks into the first brick and lets go of the stick, and the picture runs along with the row.
-- PlayStep changes when a picture is worth taking. The notes say how long the frames are while it falls and what it costs in things.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BRICK = "home_brick"
-- Where the grid of a home lets them stand; both rows fall to the end (checked with Rules.near and Chain.run).
local FOUR = { { -10, 10, 0 }, { -12, 12, 1 }, { -24, 12, 2 }, { -44, 8, 3 } }
-- stylua: ignore
local ROW = { { 14, -12, 2 }, { 18, -14, 2 }, { 22, -14, 2 }, { 26, -14, 2 }, { 26, -10, 2 }, { 30, -14, 2 }, { 30, -10, 2 }, { 34, -12, 1 }, { 34, -8, 1 }, { 38, -8, 1 }, { 38, -4, 1 }, { 42, -4, 1 }, { 42, 0, 1 }, { 42, 4, 0 }, { 46, 4, 0 }, { 44, 8, 0 }, { 44, 12, 0 }, { 44, 16, 0 }, { 40, 16, 0 }, { 42, 20, 0 }, { 40, 24, 7 }, { 36, 24, 7 }, { 38, 28, 7 }, { 34, 28, 7 }, { 34, 32, 7 }, { 30, 32, 7 }, { 30, 36, 6 }, { 26, 34, 6 }, { 22, 34, 6 }, { 22, 42, 6 } }

return {
	seconds = 75,
	server = function(stage)
		local Rules = require(ReplicatedStorage.Systems.Home.Rules) :: any
		local function system(name: string, method: string, ...: any): any
			local answer = stage.call("system", { system = name, method = method, args = { ... } })
			return answer and answer[1]
		end
		local player = stage.players[1]
		stage.call("set", { userId = player.UserId, path = { "Home", "step" }, value = 10 })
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
		for index, one in ROW do
			put(one[1], one[2], one[3], if index == #ROW then 2 else 1)
		end
		local at = Rules.frame(system("Home", "Site", player)) * Vector3.new(0, 0, 2)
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
		row("thirty round a curve", ROW[1][1], ROW[1][2])
		task.wait(2)
		row("four again", FOUR[1][1], FOUR[1][2])
		workspace:SetAttribute("PlayStep", "over")
	end,
}
