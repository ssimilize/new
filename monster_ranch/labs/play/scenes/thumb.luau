-- Not a scene: one thumb for scenes that ride (ride, road, giant). It steers from where she really is, frame by frame, so the same way is
-- ridden on a slow and on a fast PC. Try a way headless first: lune run labs/body/route <name>
--   thumb.start(stage, x, z, yaw, who?)    server: twelve lights, and she stands there; who = the second player, the third ..
--   local my = thumb.new(stage)            client: waits until she does
--   my.to(x, z, near, most, each?)   my.stop(seconds)   my.size(n)   my.hop(seconds)   my.place() -> Vector3   my.system(name, method, ..)
--   my.law(stuff)                          she is made of it from now on
--   my.step(name)                          the next part: PlayStep and PlayPart say so, a note says how the last one ran
--   my.done()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local thumb = {}

function thumb.start(stage: any, x: number, z: number, yaw: number, who: number?)
	local player = stage.players[who or 1]
	if not player then
		return
	end
	for _, reason in
		{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon", "step_3" }
	do
		stage.call("system", { system = "Big", method = "Grant", args = { player, reason } })
	end
	-- The first minute is a film with a cat, a rider and a camera of its own: it would lie over the whole ride (bus 2 filmed that).
	pcall(stage.call, "call", { userId = player.UserId, action = "Story.Seen", payload = { step = "mama" } })
	local function busy(): string?
		return stage.call("system", { system = "Mount", method = "Busy", args = { player } })[1]
	end
	local till = os.clock() + 8
	while busy() and os.clock() < till do
		task.wait(0.2)
	end
	-- Still held (bus 3: the whole ride stood still, for the server had her): a scene that rides needs her more than whoever has her.
	local why = busy()
	if why then
		stage.note("was held by", why)
		stage.call("system", { system = "Mount", method = "Give", args = { player, why } })
	end
	stage.call("system", { system = "Mount", method = "Put", args = { player, x, 30, z, "lab", yaw } })
	-- my.law(stuff): as if she came out of a bath of it
	script.Parent.Parent:WaitForChild("PlayReport").OnServerEvent:Connect(function(from, kind, stuff)
		if kind == "law" and from == player then
			stage.call("system", { system = "Mount", method = "Dip", args = { player, stuff } })
		end
	end)
	workspace:SetAttribute("PlayRide" .. (who or 1), true)
end

function thumb.new(stage: any): any
	local player = Players.LocalPlayer
	local module = player.PlayerScripts:FindFirstChild("PlayerModule")
	if module then
		(require :: any)(module):GetControls():Disable() -- it would stop her in every frame
	end
	while not workspace:GetAttribute("PlayRide" .. stage.index) do
		task.wait()
	end
	task.wait(4)
	local my = {}
	function my.system(name: string, method: string, ...: any): any
		local answer = stage.call("system", { system = name, method = method, args = { ... } })
		return answer and answer[1]
	end
	function my.place(): Vector3
		return my.system("Mount", "Place").Position
	end
	-- Whoever has her on this side (the film of the first minute) may take a moment to put his things away, then he lets go.
	local till = os.clock() + 8
	while my.system("Mount", "Busy") and os.clock() < till do
		task.wait(0.2)
	end
	local why = my.system("Mount", "Busy")
	if why then
		stage.note("was held here by", why)
		my.system("Mount", "Give", why)
	end
	local human = (player.Character or player.CharacterAdded:Wait()):WaitForChild("Humanoid") :: Humanoid
	local jump = 0 -- until then the button is held
	local link = RunService.RenderStepped:Connect(function()
		human.Jump = os.clock() < jump
	end)
	function my.hop(seconds: number)
		jump = os.clock() + seconds
	end
	-- The thumb points there until she is there, or the time is up; `each` may press jump or change on the way.
	-- Whoever does not get two studs further in three seconds is held or stuck: then the film ends at once, and says why.
	function my.to(x: number, z: number, near: number, most: number, each: ((number) -> ())?): boolean
		local began = os.clock()
		local was, since = my.place(), began
		while os.clock() - began < most do
			local at = my.place()
			if (at - was).Magnitude > 2 then
				was, since = at, os.clock()
			elseif os.clock() - since > 3 then
				local why = string.format(
					"%s, at %s on the way to %d, %d",
					tostring(my.system("Mount", "Busy")),
					tostring(at),
					x,
					z
				)
				stage.note("she does not move, busy", why)
				error("she does not move: busy " .. why)
			end
			local way = Vector3.new(x - at.X, 0, z - at.Z)
			if way.Magnitude < near then
				return true
			end
			player:Move(way.Unit, false)
			if each then
				each(os.clock() - began)
			end
			RunService.RenderStepped:Wait()
		end
		return false
	end
	function my.stop(seconds: number)
		player:Move(Vector3.zero, false)
		task.wait(seconds)
	end
	function my.size(n: number)
		my.system("Big", "Tap", n)
	end
	-- From now on she is made of this (nine laws, content/Stuffs); waits until this side knows it.
	function my.law(stuff: string)
		script.Parent.Parent.PlayReport:FireServer("law", stuff)
		local till = os.clock() + 2
		while my.system("Mount", "Stuff") ~= stuff and os.clock() < till do
			task.wait()
		end
	end
	-- Jumps at these seconds of a way.
	function my.hops(at: { number }, long: number): (number) -> ()
		local next = 1
		return function(t: number)
			if at[next] and t > at[next] then
				next += 1
				my.hop(long)
			end
		end
	end
	local part, began, frames, worst, last = 0, os.clock(), 0, 0, ""
	local watch = RunService.RenderStepped:Connect(function(dt)
		frames += 1
		worst = math.max(worst, dt * 1000)
	end)
	function my.step(name: string)
		if part > 0 then
			local took = os.clock() - began
			stage.note(
				part .. " " .. last,
				string.format("%.1f s, %.0f frames a second, longest %.0f ms", took, frames / took, worst)
			)
		end
		part, began, frames, worst, last = part + 1, os.clock(), 0, 0, name
		workspace:SetAttribute("PlayStep", part)
		workspace:SetAttribute("PlayPart", name)
		local held = my.system("Mount", "Busy")
		if held then
			stage.note(part .. " busy", held)
		end
	end
	function my.done()
		my.step("end")
		watch:Disconnect()
		link:Disconnect()
		stage.note("ended at", tostring(my.place()))
	end
	return my
end

return thumb
