-- Lane stuff: what it made, held still long enough for a picture. One client.
--		python labs/play/play.py --lua stuffs 1 260
-- PlayStep says what stands there, and it stands for three seconds: nine cats near and at thirty metres by day and by night, a bath, thirty
-- wild ones before, in and after a weather, then the twelve powers and the nine stuffs of the ring, each at the clash and a moment later.
-- PlayOnly = "cats" | "bath" | "weather" | "powers" (an attribute of workspace, set before it starts) plays only that part.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local X, Z = 300, 300
local STUFFS = { "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" }
local HERD = {
	{ "staticat", 2, "ink", 3.4 },
	{ "mochibun", 1, "ink", 2 },
	{ "budling", 3, "ink", 5.5 },
	{ "staticat", 1, "jelly", 2 },
	{ "inklet", 2, "jelly", 3.4 },
	{ "mochibun", 2, "plush", 3.4 },
	{ "aurowl", 1, "plush", 2.4 },
	{ "budling", 1, "ink", 2 },
}
local HOLD = 3

local function wants(part: string): boolean
	local only = workspace:GetAttribute("PlayOnly")
	return only == nil or only == part
end

return {
	seconds = 260,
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
		system("Mount", "Put", player, X, 60, Z - 40, "lab")
		while workspace:GetAttribute("PlayWants") ~= "a wild one" do
			task.wait(0.1)
		end
		local key =
			system("Wild", "Spawn", { line = "budling", stuff = "ink", size = 2, x = X + 20, z = Z - 60 })
		workspace:SetAttribute("PlayWild", key or "none")
	end,

	client = function(stage)
		local player = Players.LocalPlayer
		local core = player.PlayerScripts.Core
		local Critters = require(core.Critters) :: any
		local Play = require(ReplicatedStorage.PlayLab.Play)
		stage.call("pref", { name = "Auto", value = false })
		stage.call("pref", { name = "Quality", value = 3 })
		task.wait(4)

		-- The lens is mine, and nothing of the screen is in the picture.
		local lens = nil
		RunService:BindToRenderStep("StuffsLens", Enum.RenderPriority.Last.Value, function()
			if lens then
				local camera = workspace.CurrentCamera
				camera.CFrame, camera.FieldOfView = lens[1], lens[2]
			end
		end)
		local function screens(on: boolean)
			for _, gui in player.PlayerGui:GetChildren() do
				if gui:IsA("ScreenGui") then
					gui.Enabled = on
				end
			end
		end
		screens(false)
		local rays = RaycastParams.new()
		rays.IgnoreWater = true
		local function floor(x: number, z: number): number
			rays.FilterDescendantsInstances = { player.Character, workspace:FindFirstChild("Critters") }
			local hit = workspace:Raycast(Vector3.new(x, 200, z), Vector3.new(0, -400, 0), rays)
			return if hit then hit.Position.Y else 0
		end
		local function step(name: string, seconds: number?)
			workspace:SetAttribute("PlayStep", name)
			task.wait(seconds or HOLD)
			workspace:SetAttribute("PlayStep", "-")
		end
		local function clear(pets)
			for _, pet in pets do
				pet:Destroy()
			end
			table.clear(pets)
		end
		local function ready(pets, seconds: number): number
			local since = os.clock()
			while os.clock() - since < seconds do
				local all = true
				for _, pet in pets do
					all = all and pet.mesh ~= nil and pet.worn == pet.dress
				end
				if all then
					break
				end
				task.wait(0.2)
			end
			return os.clock() - since
		end
		local y = floor(X, Z)

		local pets = {}
		if wants("cats") then
			for i, stuff in STUFFS do
				local back = i > 5
				local x = X + (if back then (i - 7.5) * 6.4 else (i - 3) * 6.4)
				local z = Z + (if back then 7 else 0)
				pets[i] = Critters.New({
					line = "staticat",
					form = 3,
					stuff = stuff,
					size = 5,
					still = true,
					detail = "full",
				})
				pets[i]:Place(
					CFrame.new(x, floor(x, z) + (if back then 2.2 else 0), z) * CFrame.Angles(0, 0.4, 0)
				)
			end
			local near = CFrame.lookAt(Vector3.new(X, y + 10, Z - 38), Vector3.new(X, y + 3.4, Z + 2))
			local far = CFrame.lookAt(Vector3.new(X, y + 14, Z - 104), Vector3.new(X, y + 4, Z))
			lens = { near, 46 }
			stage.note("nine bodies", string.format("%.1f s", ready(pets, 60)))
			for _, hour in { 11, 23 } do
				Play.Hour(hour)
				task.wait(3)
				lens = { near, 46 }
				step("nine near at " .. hour)
				lens = { far, 70 }
				task.wait(0.5)
				step("nine far at " .. hour)
			end
			Play.Hour(11)
			clear(pets)
		end

		if wants("bath") then
			local pet = Critters.New({
				line = "staticat",
				form = 3,
				stuff = "ink",
				size = 5,
				still = true,
				detail = "full",
			})
			pet:Place(CFrame.new(X, y, Z) * CFrame.Angles(0, 0.4, 0))
			lens = { CFrame.lookAt(Vector3.new(X + 1, y + 5, Z - 15), Vector3.new(X, y + 3, Z)), 40 }
			ready({ pet }, 30)
			for _, stuff in { "jelly", "plush", "foil" } do
				local handle = pet:Bathe(stuff, 1)
				workspace:SetAttribute("PlayStep", "bath " .. stuff)
				local since = os.clock()
				while not handle.Done and os.clock() - since < 15 do
					task.wait()
				end
				step("out of the bath: " .. stuff, 2)
			end
			pet:Destroy()
		end

		if wants("weather") then
			for i = 1, 30 do
				local row = HERD[i * 5 % #HERD + 1]
				local line, place = (i - 1) // 6, (i - 1) % 6
				local x, z = X + (place - 2.5) * (6 + line * 1.8) + line % 2 * 2, Z + line * 8
				pets[i] = Critters.New({
					line = row[1],
					form = row[2],
					stuff = row[3],
					size = row[4],
					own = false,
					still = true,
					role = "wild",
				})
				pets[i]:Place(CFrame.new(x, floor(x, z), z) * CFrame.Angles(0, math.sin(i * 2.3), 0))
			end
			lens = { CFrame.lookAt(Vector3.new(X, y + 9, Z - 24), Vector3.new(X, y + 2.5, Z + 9)), 56 }
			stage.note("thirty bodies", string.format("%.1f s", ready(pets, 60)))
			step("thirty as they are")
			for _, coat in { "golden", "aurora", "candy" } do
				Critters.Ahead(coat, 6)
				local stop = Play.Frames()
				local since, before = os.clock(), Critters.Stats()
				while os.clock() - since < 6 and Critters.Stats().painted < before.painted + #HERD do
					task.wait()
				end
				local painted = os.clock() - since
				for i, pet in pets do -- the front: from left to right in two seconds
					task.delay((pet.place.X - X + 24) / 48 * 2, function()
						pet:Coat(coat, true)
					end)
				end
				task.wait(1)
				workspace:SetAttribute("PlayStep", "front of " .. coat)
				task.wait(2)
				local frames, stats = stop(), Critters.Stats()
				stage.note(
					coat,
					string.format(
						"painted in %.2f s, %d pictures, %.1f MB; median %.1f ms, 95 %% %.1f, worst %.0f",
						painted,
						stats.painted,
						stats.coats,
						frames.ms or 0,
						frames.p95 or 0,
						frames.worst or 0
					)
				)
				step("thirty in " .. coat)
				for _, pet in pets do
					pet:Coat(nil, true)
				end
				task.wait(0.5)
			end
			stage.note("why a coat failed", tostring(Critters.World.skins.failed))
			clear(pets)
		end

		if wants("powers") then
			lens = nil
			workspace:SetAttribute("PlayWants", "a wild one")
			while not workspace:GetAttribute("PlayWild") do
				task.wait(0.1)
			end
			task.wait(2.5)
			stage.call("request", {
				action = "Ring.Challenge",
				payload = { key = workspace:GetAttribute("PlayWild") },
			})
			local systems = player.PlayerScripts.Systems
			local Ring = require(systems.Ring) :: any
			local since = os.clock()
			while not Ring:Show() and os.clock() - since < 8 do
				task.wait()
			end
			local real = Ring:Show()
			if not real then
				stage.note("powers", "no fight began")
				return
			end
			-- A picture of my own beside the fight: the real one ends when nobody answers.
			local Show, Spells = require(systems.Ring.Show) :: any, require(systems.Ring.Spells) :: any
			local Traits = require(systems.Ring.Traits) :: any
			local ctx, uid, row = real.ctx, real.uid, table.clone(real.row)
			Ring:Leave()
			task.wait(1)
			screens(false)
			local show = Show.new(ctx, uid, row)
			local me, magic = show.people[uid].fighter, show.magic
			show:_pop(show.people[uid], 1)
			local function go(seconds: number)
				while seconds > 0 do
					local dt = math.min(RunService.PreRender:Wait(), 1 / 20, seconds)
					seconds -= dt
					local eye = Vector3.new(0, show.lens.at.y, show.lens.at.z)
					show.lens:Step(dt)
					show.stand:Step(dt)
					me:Step(dt, eye)
					show.it:Step(dt, eye)
					show:_meeting(dt)
					magic:Step(dt)
				end
			end
			go(3)
			local function play(name: string, still: number, start, use)
				start()
				go(0.4)
				use()
				go(still + 0.03)
				step(name .. ": the clash", 1.6)
				go(0.3)
				step(name .. ": a moment later", 1.6)
				magic:Beat()
				go(1)
				magic:Beat()
				magic:Beat()
				magic:Clear()
				magic:Gone(show.it)
				magic:Gone(me)
				go(0.3)
			end
			local names = {}
			for name, one in Spells do
				if type(one) == "table" and one.still then
					table.insert(names, name)
				end
			end
			table.sort(names)
			for _, name in names do
				play(name, Spells[name].still[1], function()
					magic:Ready(me, name, show.it)
				end, function()
					magic:Use(name, me, show.it, { won = true })
				end)
			end
			for _, stuff in STUFFS do
				play(stuff, Traits.of[stuff].still[1], function() end, function()
					magic:Shows(stuff, me, show.it)
				end)
			end
			show:Destroy()
		end
		RunService:UnbindFromRenderStep("StuffsLens")
		screens(true)
		workspace:SetAttribute("PlayStep", "over")
	end,
}
