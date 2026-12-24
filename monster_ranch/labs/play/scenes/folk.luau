--# selene: allow(mixed_table)
-- The stories of lane folk in one go, one client: an egg hatches in the lagoon, Nib's sack, the six champions of Plush and Jelly and the two
-- Muchlings, the goose with her tub, the stowaway in the bath. PlayStep changes when a picture is worth taking; the notes say what did not happen.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	seconds = 175,
	server = function(stage)
		local Lands = require(ReplicatedStorage.Content.Lands) :: any
		local HomeRules = require(ReplicatedStorage.Systems.Home.Rules) :: any
		local StowRules = require(ReplicatedStorage.Systems.Stowaway.Rules) :: any
		local player = stage.players[1]
		local id = player.UserId
		local function system(name: string, method: string, ...: any): any
			local answer = stage.call("system", { system = name, method = method, args = { ... } })
			return answer and answer[1]
		end
		local function set(path: { string }, value: any)
			stage.call("set", { userId = id, path = path, value = value })
		end
		local function act(action: string, payload: any): any
			local ok, answer = pcall(stage.call, "call", { userId = id, action = action, payload = payload })
			if not ok then
				stage.note(action, tostring(answer))
			end
			return answer
		end
		local function step(name: string, seconds: number)
			workspace:SetAttribute("PlayStep", name)
			task.wait(seconds)
		end
		local function put(x: number, z: number, r: number?)
			system("Mount", "Put", player, x, 60, z, "lab", r)
		end
		pcall(stage.call, "call", { userId = id, action = "Story.Seen", payload = { step = "mama" } })
		for _, reason in { "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film" } do
			system("Big", "Grant", player, reason)
		end
		local lead = system("Mount", "Lead", player)

		-- The egg: carried, ready in the lagoon, it opens by itself when nobody taps.
		local lagoon = Lands.ById.jelly
		local egg = system("Nests", "Give", player, { line = "jellow", way = "gift" })
		set({ "Nests", "eggs", egg, "warm", "jelly" }, 4800)
		act("Nests.Carry", { egg = egg })
		put(lagoon.x - 340, lagoon.z + 300)
		step("egg on the back", 14)
		workspace:SetAttribute("PlayOpen", egg)
		step("hatching", 14)

		-- The folk of the lagoon, of the hills of plush.
		for _, who in { "moo", "custard", "octavio", "drip", "hold", "darn", "thimble", "tuck" } do
			local answer = stage.call("system", { system = "Folk", method = "Where", args = { who } })
			local x, z = answer and answer[1], answer and answer[2]
			if x then
				put(x + 9, z + 9, math.pi * 0.25)
				step(who, 6)
			else
				stage.note(who .. " is nowhere", true)
			end
		end

		-- A sack that Nib has left, three knots.
		local toon = Lands.ById.toon
		local x, z = toon.x + 380, toon.z - 150
		put(x + 7, z + 7)
		set({ "Folk", "sack" }, {
			who = "nib",
			line = "bubblin",
			stuff = "ink",
			legend = false,
			knots = { 1, 2, 3 },
			step = 1,
			x = x,
			z = z,
			home = false,
		})
		step("sack", 4)
		for knot = 0, 2 do
			system("Big", "SetSize", player, lead, knot)
			for _ = 1, 40 do
				local answer = act("Folk.Untie", {})
				if answer and (answer.step or answer.id) then
					break
				end
				task.wait(0.4)
			end
			step("knot " .. knot + 1, 1.2)
		end
		step("out of the sack", 4)
		system("Big", "SetSize", player, lead, 0)

		-- The goose at the gate.
		local site = system("Home", "Site", player)
		if site then
			local slot = system("Home", "Add", player, "toon_fountain", 12, -4, 0)
			system("Big", "SetSize", player, HomeRules.key(id, slot), 0)
			local at = HomeRules.frame(site) * Vector3.new(0, 0, 30)
			put(at.X, at.Z)
			system("Village", "Call", player)
			step("goose", 9)
			system("Big", "SetSize", player, HomeRules.key(id, slot), 1)
			step("the tub fits", 14)
		else
			stage.note("no home", true)
		end

		-- The stowaway: a hill at the shore, three sizes down.
		put(lagoon.x, lagoon.z)
		system("Big", "SetSize", player, lead, 3)
		task.wait(3)
		stage.note("she itches", system("Stowaway", "Itch", player))
		step("stowaway", 6)
		local Land = require(ReplicatedStorage.Systems.Land.Ground) :: any
		local wx, wz = StowRules.water(lagoon.x, lagoon.z, Land.Floor)
		if wx then
			put(wx, wz)
			step("in the water", 5)
			for size = 2, 0, -1 do
				for _ = 1, 160 do
					local row = system("Stowaway", "Now", player)
					if not row or StowRules.dry(StowRules.at(row, workspace:GetServerTimeNow())) then
						break
					end
					task.wait(0.05)
				end
				system("Big", "SetSize", player, lead, size)
				step("bath " .. size, 2.6)
			end
			step("found", 6)
		else
			stage.note("no water", true)
		end
		workspace:SetAttribute("PlayStep", "end")
	end,
	client = function(stage)
		stage.call("pref", { name = "Auto", value = false })
		stage.call("pref", { name = "Quality", value = 3 })
		local player = Players.LocalPlayer
		while not workspace:GetAttribute("PlayOpen") do
			task.wait()
		end
		stage.call(
			"system",
			{ system = "Nests", method = "Open", args = { workspace:GetAttribute("PlayOpen") } }
		)
		local camera = workspace.CurrentCamera
		for _ = 1, 6 do
			task.wait(1)
			local root = player.Character and player.Character.PrimaryPart
			stage.note(
				string.format("camera %.0f", os.clock()),
				string.format(
					"%s, %.1f studs from her",
					camera.CameraType.Name,
					if root then (camera.CFrame.Position - root.Position).Magnitude else -1
				)
			)
		end
	end,
}
