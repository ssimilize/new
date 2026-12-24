-- The first evening and morning of the works (lane games, FILM.md film two, shots 6, 7, 8): the lantern, Mama slid from house to hill, good
-- night; the cake dark against the sun, she asleep on it, everybody runs; the line; out at a gallop. Then a round at the oven and the party
-- at the cake. One client. PlayStep changes when a new part begins: film from 1 on.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local thumb = require(script.Parent.thumb) :: any

return {
	seconds = 125,
	server = function(stage)
		local Rules = require(ReplicatedStorage.Systems.Home.Rules) :: any
		local player = stage.players[1]
		local function system(name: string, method: string, ...: any): any
			return stage.call("system", { system = name, method = method, args = { ... } })[1]
		end
		stage.call("set", { userId = player.UserId, path = { "Home", "step" }, value = 8 })
		system("Home", "Add", player, "work_oven", 20, -10)
		system("Home", "Add", player, "work_garden", -20, -12)
		system("Home", "Add", player, "work_mill", -4, -34)
		local crew = {}
		for place, line in { oven = "mama", garden = "budling", mill = "inklet" } do
			local id = if line == "mama"
				then system("Friends", "Lead", player)
				else system(
					"Friends",
					"Join",
					player,
					{ line = line, stuff = "ink", way = "giveBack", start = 1 }
				)
			crew[place] = { id = id, size = if line == "mama" then 2 else 1, since = 1, work = 0 }
		end
		stage.call("set", { userId = player.UserId, path = { "Work", "places" }, value = crew })
		stage.call("set", {
			userId = player.UserId,
			path = { "Work", "line" },
			value = { pinwheel = 1, leaves = 3, buns = 2, flower = 1 },
		})
		system("Work", "_night", player, 0) -- everybody goes to her place
		local at = Rules.frame(system("Home", "Site", player)) * Vector3.new(0, 0, 66)
		thumb.start(stage, at.X, at.Z, 0)
		-- The client says when it is night.
		local night = false
		script.Parent.Parent:WaitForChild("PlayReport").OnServerEvent:Connect(function(_, kind)
			night = night or kind == "night"
		end)
		while not night do
			task.wait(0.1)
		end
		system("Work", "_night", player, 9 * 3600)
		workspace:SetAttribute("PlayMorning", true)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		local Rules = require(ReplicatedStorage.Systems.Home.Rules) :: any
		local frame = Rules.frame(my.system("Home", "Mine"))
		local function hand(part: string, name: string, ...: any): any
			local answer = stage.call("system", {
				system = "Work",
				method = "_hand",
				args = { part, name, ... },
			})
			if not answer[1] then
				stage.note(part .. "." .. name, tostring(answer[2]))
			end
			return answer[1] and answer[2]
		end
		local function plays(what: string, on: boolean, most: number): boolean
			local till = os.clock() + most
			while os.clock() < till do
				if (my.system("Work", "_plays") == what) == on then
					return true
				end
				task.wait(0.05)
			end
			stage.note(what .. (if on then " never began" else " never ended"), true)
			return false
		end
		local function go(x: number, z: number, near: number, most: number)
			local at = frame * Vector3.new(x, 0, z)
			my.to(at.X, at.Z, near, most)
		end

		my.step("the lantern at the gate")
		my.stop(2)
		hand("Evening", "Open")
		my.stop(3.5)
		my.step("Mama from house to hill")
		hand("Evening", "Slide", "oven", 3)
		my.stop(4)
		hand("Evening", "Close", true)
		my.stop(2)

		my.step("morning")
		script.Parent.Parent.PlayReport:FireServer("night") -- an attribute set on this side never reaches the other
		if plays("morning", true, 8) then
			plays("morning", false, 25)
		end
		local cake
		for _, piece in stage.call("store", { path = "profile.Home.pieces" }) or {} do
			if piece.recipe == "made_cake" or piece.recipe == "made_party" then
				cake = piece
			end
		end
		stage.note(
			"what stands there",
			if cake then cake.recipe .. ", size " .. tostring(cake.size) else "nothing"
		)

		my.step("the line, and out")
		my.stop(2)
		my.size(1)
		go(0, 150, 10, 8)
		go(0, 80, 8, 7)

		my.step("a round at the garden")
		go(0, 20, 8, 6)
		go(-20, 0, 5, 5)
		my.stop(0.5)
		if hand("Rounds", "Start", "garden") then
			local down, till = false, os.clock() + 45
			while my.system("Work", "_plays") == "round" and os.clock() < till do
				local want = hand("Rounds", "Want")
				local press = type(want) == "table" and want.down == true
				if press ~= down then
					down = press
					hand("Rounds", if down then "Down" else "Up")
				end
				RunService.RenderStepped:Wait()
			end
			stage.note("the round took", string.format("%.0f s", 45 - (till - os.clock())))
		end

		if cake and cake.recipe == "made_party" then
			my.step("the party")
			go(cake.x + 6, cake.z + 34, 6, 8)
			hand("Party", "Light")
			my.stop(12)
		end
		my.done()
	end,
}
