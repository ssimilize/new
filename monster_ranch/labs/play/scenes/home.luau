-- The first morning at home (lane home, FILM.md film two, shots 1, 2, 5, 12): out of the pocket, through the four sizes, in through the
-- door, a tower, night. With a second client the other ranch is one of giants, and each walks over to the other at the end.
-- { hour = 18.2 }: the short one for the first gate, at that hour: the house as a house, in through the door and out again.
-- PlayStep changes when a picture is worth taking. The notes say how long an answer took, what the room costs and what is still there.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local COTTAGE = "toon/cottage"
local VILLAGE = {
	{ "toon_fountain", -28, 22, 0, 1 },
	{ "toon_snail", 26, -10, 6, 1 },
	{ "toon/sheep", 8, 26, 1, 1 },
	{ "toon/sunflower", -24, -20, 0, 1 },
	{ "toon/sunflower", -12, -26, 2, 1 },
	{ "toon/sunflower", 2, -22, 4, 1 },
}
local GIANTS = {
	{ "toon/sunflower", -18, -14, 0, 3 },
	{ "plush_bed", 20, 10, 6, 2 },
	{ "toon/sheep", -20, 22, 1, 2 },
}

return {
	seconds = 110,
	server = function(stage)
		local Rules = require(ReplicatedStorage.Systems.Home.Rules) :: any
		local function system(name: string, method: string, ...: any): any
			local answer = stage.call("system", { system = name, method = method, args = { ... } })
			return answer and answer[1]
		end
		table.sort(stage.players, function(a, b)
			return a.Name < b.Name
		end)
		for index, player in stage.players do
			-- The film lets go of her first, or it would put her back to where the evening begins (bus 4: a home nobody was at).
			pcall(
				stage.call,
				"call",
				{ userId = player.UserId, action = "Story.Seen", payload = { step = "mama" } }
			)
			for _ = 1, 80 do
				if not system("Mount", "Busy", player) then
					break
				end
				task.wait(0.1)
			end
			stage.call("set", { userId = player.UserId, path = { "Home", "step" }, value = 8 })
			for _, reason in { "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film" } do
				system("Big", "Grant", player, reason)
			end
			system("Bag", "Add", player, "thing", COTTAGE, 2, "lab")
			system("Bag", "Add", player, "thing", "toon_bouncer", 1, "lab")
			system("Bag", "Add", player, "thing", "toon/sheep", 3, "lab")
			system("Bag", "Add", player, "star", "all", 5000, "lab")
			for _, one in if index == 1 then VILLAGE else GIANTS do
				local slot = system("Home", "Add", player, one[1], one[2], one[3], one[4])
				if slot then
					system("Big", "SetSize", player, Rules.key(player.UserId, slot), one[5])
				end
			end
			local site = system("Home", "Site", player)
			local at = Rules.frame(site) * Vector3.new(0, 0, 34)
			-- Her phone ends the film later than the server and sets her where that ends: sent home until she stays there.
			local stays = 0
			for _ = 1, 60 do
				-- Her own body, which the phone moves: the server alone believes it at once.
				local root = player.Character and player.Character.PrimaryPart
				local off = root and (root.Position - at) * Vector3.new(1, 0, 1)
				if off and off.Magnitude < 40 then
					stays += 0.5
					if stays >= 3 then
						break
					end
				else
					stays = 0
					system("Mount", "Put", player, at.X, 60, at.Z, "lab")
				end
				task.wait(0.5)
			end
		end
		workspace:SetAttribute("PlayHome", true)
	end,
	client = function(stage)
		local Rules = require(ReplicatedStorage.Systems.Home.Rules) :: any
		local player = Players.LocalPlayer
		local module = player.PlayerScripts:FindFirstChild("PlayerModule")
		if module then
			(require :: any)(module):GetControls():Disable()
		end
		while not workspace:GetAttribute("PlayHome") do
			task.wait()
		end
		task.wait(5)
		local function system(name: string, method: string, ...: any): any
			local answer = stage.call("system", { system = name, method = method, args = { ... } })
			return answer and answer[1]
		end
		local function hand(name: string, ...: any)
			if not system("Home", "_hand", name, ...) then
				stage.note("not building at " .. name, true)
			end
		end
		local function picture(name: string)
			if stage.index == 1 then
				workspace:SetAttribute("PlayStep", name)
			end
			task.wait(1.5)
		end
		local function pieces(): any
			return stage.call("store", { path = "profile.Home.pieces" }) or {}
		end
		local function slotOf(recipe: string, size: number?): string?
			for slot, piece in pieces() do
				if piece.recipe == recipe and (not size or piece.size == size) then
					return slot
				end
			end
			return nil
		end
		local function push(to: Vector3, seconds: number)
			local till = os.clock() + seconds
			while os.clock() < till do
				local root = player.Character and player.Character.PrimaryPart
				local way = if root then (to - root.Position) * Vector3.new(1, 0, 1) else Vector3.zero
				if way.Magnitude < 1.5 then
					break
				end
				player:Move(way.Unit, false)
				RunService.RenderStepped:Wait()
			end
			player:Move(Vector3.zero, false)
		end
		-- How long the frames are while something happens.
		local function cost(name: string, fn: () -> ())
			local list = {}
			local link = RunService.RenderStepped:Connect(function(dt)
				table.insert(list, dt * 1000)
			end)
			fn()
			link:Disconnect()
			table.sort(list)
			stage.note(
				name,
				string.format(
					"median %.1f ms, worst %.0f ms, %d frames",
					list[math.ceil(#list / 2)] or 0,
					list[#list] or 0,
					#list
				)
			)
		end

		local mine = system("Home", "Mine")
		if not mine then
			stage.note("no home", true)
			return
		end
		local frame = Rules.frame(mine)
		local hour = workspace:GetAttribute("PlayHour")
		hour = if hour >= 17 then hour else nil -- by day it is the long one
		if hour then
			system("Land", "Ask", hour)
			task.wait(5) -- until the camera of the bus runs
		end
		picture("home by day")

		-- Shot 1: out of the pocket, four sizes.
		system("Home", "Build")
		task.wait(0.8)
		local went = os.clock()
		hand("Take", COTTAGE)
		while not slotOf(COTTAGE) and os.clock() - went < 5 do
			task.wait()
		end
		local slot = slotOf(COTTAGE)
		stage.note("set down after", string.format("%.0f ms, %s", (os.clock() - went) * 1000, tostring(slot)))
		task.wait(1)
		picture("a teacup")
		for size = if hour then 2 else 1, if hour then 2 else 3 do
			cost("to size " .. size, function()
				hand("Size", size)
				task.wait(1.6)
			end)
			picture("size " .. size)
		end
		if not hour then
			hand("Size", 2)
			task.wait(1.6)
		end

		-- Shot 5: a tower.
		hand("Choose", nil)
		local house = slot and pieces()[slot]
		if slot and house and not hour then
			for _, recipe in { "toon_bouncer", "toon/sheep" } do
				local answer = stage.call("request", {
					action = "Home.Place",
					payload = { recipe = recipe, x = 0, z = 0, turn = 0, on = slot, at = "top" },
				})
				stage.note(
					recipe .. " on top",
					tostring(answer and answer[1]) .. " " .. tostring(answer and answer[2])
				)
				task.wait(1.3)
			end
			local answer = stage.call("request", {
				action = "Home.Place",
				payload = { recipe = "toon/sheep", x = 0, z = 0, turn = 0, on = slot, at = "shelf", n = 2 },
			})
			stage.note(
				"a sheep inside",
				tostring(answer and answer[1]) .. " " .. tostring(answer and answer[2])
			)
			task.wait(1)
			picture("a tower")
		end
		hand("Close")
		task.wait(1)

		-- Shot 2: in through the door, which looks where the house is turned to.
		if house then
			local door = frame
				* CFrame.new(house.x, 0, house.z)
				* CFrame.Angles(0, (house.turn or 0) * math.pi / 4, 0)
			push(door * Vector3.new(0, 0, 30), 8)
			task.wait(if hour then 5 else 0) -- its room is on the way; who pushes meanwhile slides along the front
			picture("before the door")
			cost("in through the door", function()
				push(door.Position, 8)
				task.wait(1)
			end)
			picture("in the room")
			task.wait(if hour then 5 else 0)
			push(door * Vector3.new(0, 0, 32), 6)
			picture("out again")
		end

		if hour then
			task.wait(3)
			picture("over")
			task.wait(10) -- a film that is still running is lost when the play ends
			return
		end

		-- The other one's home, when there is one.
		for id, row in stage.call("store", { path = "global.Home.sites" }) or {} do
			if row and row.user ~= player.UserId then
				for _, site in (require(ReplicatedStorage.Content.Lands) :: any).SITES do
					if site.id == id then
						push(Rules.frame(site) * Vector3.new(0, 0, 40), 14)
					end
				end
				picture("at the neighbour's")
			end
		end

		-- Shot 12, the half that is ours: home at night.
		system("Land", "Ask", 22)
		task.wait(3)
		picture("night")
		local list = pieces()
		local n = 0
		for _ in list do
			n += 1
		end
		stage.note("pieces at the end", n)
	end,
}
