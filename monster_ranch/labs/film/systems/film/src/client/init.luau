--[[
	Film: directs one line of pets on the player's real ranch, for a recording in Studio (labs/film/README.md).

	Attributes of Workspace on the client:
	  Film       "<line> <clip>"   starts a clip: 1 the baby, 2 she becomes a teen, 3 she becomes an adult
	  FilmState  "ready", "runs" or "done"
	  FilmSays   what is played right now
	  FilmGo     true: the recording runs, she may begin (after 4 s she begins anyway)
	  FilmX, FilmZ, FilmTurn   where she stands beside the first look of the game, and how far the picture is turned
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Sky = require(ReplicatedStorage.Content.Sky)

local Film = { Name = "Film" }

local ctx
local V = Vector3.new

local KG = { 44, 300, 1200 } -- 2.6, 4.9 and 7.8 studs high
local SPAWN, LOOK = V(47, 0, 10), V(6, 0, -36) -- the first look of the game (systems/ranch, World/Ground)
local TRICK = 7 -- seconds a trick may take

local eye = { pet = nil :: any, wide = 1, lens = 42, at = nil :: Vector3?, turn = 0 }

local function say(text: string)
	Workspace:SetAttribute("FilmSays", text)
	print("[Film] " .. text)
end

-- How far she reaches from the place she stands on, with all that hangs on her: down, up, and to both sides of the picture.
local function reach(pet: any, right: Vector3): (number, number, number, number)
	local low, high, left, wide = 0, pet.height or 3, 0, 0
	local puppet = pet.puppet
	if not puppet then
		return low, high, left, wide
	end
	local base, most = pet.place.Position, 5 * high
	local function hold(place: Vector3)
		local off = place - base
		if off.Magnitude < most then
			local side = off:Dot(right)
			low, high = math.min(low, off.Y), math.max(high, off.Y)
			left, wide = math.min(left, side), math.max(wide, side)
		end
	end
	local lowest = math.huge
	for _, one in puppet.bones do
		local place = one.bone.TransformedWorldCFrame.Position
		lowest = math.min(lowest, place.Y - base.Y)
		hold(place)
	end
	for _, one in puppet.rigid do
		if one.part.Transparency < 1 then
			hold(one.part.Position + V(0, one.part.Size.Y / 2, 0))
		end
	end
	-- High in the air the ground may leave the picture a little.
	return if lowest < math.huge then math.max(low, lowest * 0.6) else low, high, left, wide
end

-- Nothing of the ranch may stand between her and the camera, and nothing may fly through it.
local FLIES = { ["toon/flutter"] = true, ["toon/drizzle"] = true }
local function clear(at: CFrame, away: number): () -> ()
	local gone = {}
	local ranch = Workspace:FindFirstChild("Ranch")
	for _, part in if ranch then ranch:GetDescendants() else {} do
		if part:IsA("BasePart") then
			local thing = part.Parent and part.Parent.Name or ""
			local off = at:PointToObjectSpace(part.Position)
			local size = part.Size
			local flies = FLIES[(string.gsub(thing, "%.%d+$", ""))]
			local near = off.Z < 2.5 and off.Z > -away - 4 and math.abs(off.X) < 4 - off.Z * 0.6
			if flies or (near and size.Y > 0.7 and math.max(size.X, size.Z) < 14) then
				gone[part], part.LocalTransparencyModifier = part.LocalTransparencyModifier, 1
			end
		end
	end
	return function()
		for part, old in gone do
			part.LocalTransparencyModifier = old
		end
	end
end

-- The player's hero stands beside her and looks at her.
local function stand(at: CFrame)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if root and humanoid then
		root.Anchored = false
		character:PivotTo(at * CFrame.new(0, humanoid.HipHeight + root.Size.Y / 2, 0))
		root.Anchored = true
	end
end

-- The hero steps out of the picture and the camera comes closer.
local function aside(at: CFrame)
	eye.wide = 0.8
	task.wait(0.35)
	stand(at * CFrame.new(9, 0, -14))
end

local function until_(handle: any, most: number)
	local till = os.clock() + most
	repeat
		task.wait(0.05)
	until handle.Done or os.clock() > till
	handle:Stop()
end

local function tricks(pet: any, only: { [string]: boolean }?)
	for _, name in pet:Tricks() do
		if not only or only[name] then
			say(name)
			until_(pet:Own(name), TRICK)
			task.wait(0.5)
		end
	end
end

local function evolve(pet: any, form: number)
	say("becomes " .. form)
	pet:Do("eat", { seconds = 1.6 })
	for i = 1, 2 do
		task.delay(i * 0.6, pet.Gulp, pet)
	end
	task.wait(1.7)
	local handle = pet:Evolve(form, { kg = KG[form], show = true })
	eye.wide = 1.25
	local till = os.clock() + 11
	repeat
		task.wait(0.05)
	until handle.Done or os.clock() > till
	eye.wide = 1
	pet:LookAt(Workspace.CurrentCamera.CFrame.Position)
	task.wait(1.6)
end

local CLIPS = {
	function(line: string, at: CFrame)
		local pet = ctx.Critters.New({ line = line, kg = KG[1], own = true, still = true, detail = "full" })
		pet:Place(at * CFrame.new(-8, 0, 7) * CFrame.Angles(0, math.rad(-50), 0))
		eye.pet = pet
		return pet,
			function()
				say("runs to you")
				until_(
					pet:WalkTo(at.Position, { speed = "run", face = (at * CFrame.new(0, 0, -20)).Position }),
					4
				)
				pet:Place(at)
				pet:LookAt((at * CFrame.new(3, 3, -2)).Position)
				until_(pet:Do("cheer", { seconds = 1.6 }), 2)
				say("is petted")
				pet:Do("pet", { seconds = 2.4 })
				ctx.Stage.Fx:Burst("hearts", (at * CFrame.new(0, 2.6, 0)).Position, { size = 0.7 })
				task.wait(2.6)
				pet:LookAt(nil)
				aside(at)
				tricks(pet)
				say("falls asleep")
				pet:Do("sleep")
				task.wait(3)
			end
	end,
	function(line: string, at: CFrame)
		local pet = ctx.Critters.New({ line = line, kg = KG[1], own = true, still = true, detail = "full" })
		pet:Place(at)
		eye.pet = pet
		return pet,
			function()
				evolve(pet, 2)
				say("trots and leaps")
				until_(pet:WalkTo((at * CFrame.new(-6, 0, 3)).Position), 3)
				until_(pet:Do("jump", { seconds = 1.2, crouch = 0.35, to = at.Position, height = 6, show = true }), 2)
				task.wait(0.8)
				pet:Place(at)
				aside(at)
				tricks(pet)
			end
	end,
	function(line: string, at: CFrame)
		local pet = ctx.Critters.New({ line = line, kg = KG[2], own = true, still = true, detail = "full" })
		pet:Place(at)
		eye.pet = pet
		return pet,
			function()
				evolve(pet, 3)
				tricks(pet)
				say("lies down beside you")
				pet:LookAt((at * CFrame.new(4.5, 2, -1)).Position)
				pet:Do("lie")
				task.wait(3)
			end
	end,
}

function Film.Play(line: string, clip: number)
	Workspace:SetAttribute("FilmState", "runs")
	local function number(name: string, usual: number): number
		local value = Workspace:GetAttribute(name)
		return if type(value) == "number" then value else usual
	end
	local first = CFrame.lookAt(SPAWN, LOOK) * CFrame.new(number("FilmX", -20), 0, number("FilmZ", -43))
	local at = Sky.plot(1) * first * CFrame.Angles(0, math.rad(number("FilmTurn", -12)) + math.pi, 0)
	local hidden = {}
	for _, gui in Players.LocalPlayer:WaitForChild("PlayerGui"):GetChildren() do
		if gui:IsA("LayerCollector") and gui.Enabled then
			hidden[gui], gui.Enabled = true, false
		end
	end
	local mole = ctx:Get("Ranch"):_parts().odd.things.mole
	mole.goal, mole.wait = 0, 1e9 -- he pops up beside whoever stands still
	eye.wide, eye.lens, eye.at = 1.15, 42, nil
	stand(at * CFrame.new(if clip == 3 then 5.4 else 3.4, 0, -0.8) * CFrame.Angles(0, math.rad(70), 0))
	ctx.UI.Hud:Only("Film", {})
	local pet, play = CLIPS[clip](line, at)
	local near = eye.wide
	local face = at.Rotation * CFrame.Angles(0, math.rad(16), 0)
	local back = clear(at * CFrame.Angles(0, math.rad(16), 0), 22)
	local far, up, side
	local film = ctx.Stage.Camera:Take({
		name = "Film",
		priority = 90,
		blend = 0,
		step = function(dt: number)
			local tall = pet.height or 3
			near += (eye.wide - near) * (1 - math.exp(-dt * 2.5))
			local hero = math.max(near - 0.8, 0) / 0.35 * 1.2 -- with the hero in the picture it looks a little higher
			local half = math.tan(math.rad(eye.lens / 2)) -- of the picture's height, for each stud of distance
			local size = Workspace.CurrentCamera.ViewportSize
			local broad = half * size.X / math.max(size.Y, 1)
			local low, high, left, right = reach(pet, -face.RightVector)
			-- The picture holds all of her with some air around: it steps back first, then it looks up or to the side.
			local wants = math.max(
				math.max(tall * 2.1, 5.6) * near * 1.15,
				(high - low + tall * 0.12) / 2 / 0.86 / half,
				(right - left + tall * 0.5) / 2 / 0.86 / broad
			)
			far = if far
				then far + (wants - far) * (1 - math.exp(-dt * (if wants > far then 7 else 1.6)))
				else wants
			local h, w = far * half * 0.86, far * broad * 0.8
			local y = math.clamp(tall * 0.46 + hero, math.min(high - h, low + h), math.max(high - h, low + h))
			y = if high > y + h then high - h else y
			local x = if right > w then right - w elseif left < -w then left + w else 0
			up = if up then up + (y - up) * (1 - math.exp(-dt * 6)) else y
			side = if side then side + (x - side) * (1 - math.exp(-dt * 5)) else x
			local goal = pet.place.Position + V(0, up, 0) - face.RightVector * side
			local now = eye.at or goal
			now = now:Lerp(goal, 1 - math.exp(-dt * 9))
			eye.at = now
			local from = now + face * V(0, tall * 0.22 + 0.5, -far)
			local floor = pet.place.Position.Y + 0.7
			return CFrame.lookAt(V(from.X, math.max(from.Y, floor), from.Z), now), eye.lens
		end,
	})
	local till = os.clock() + 25
	repeat -- her full body first
		task.wait(0.1)
	until pet.mesh and not pet.light or os.clock() > till
	task.wait(0.6)
	Workspace:SetAttribute("FilmState", "films")
	till = os.clock() + 4
	repeat
		task.wait(0.05)
	until Workspace:GetAttribute("FilmGo") or os.clock() > till
	Workspace:SetAttribute("FilmGo", nil)
	task.wait(0.3)
	local ok, problem = pcall(play)
	if not ok then
		warn("[Film] " .. tostring(problem))
	end
	Workspace:SetAttribute("FilmState", "done")
	task.wait(1)
	film:Release(0)
	back()
	pet:Destroy()
	for gui in hidden do
		gui.Enabled = true
	end
	ctx.UI.Hud:Only("Film", nil)
end

function Film.Init(context)
	ctx = context
end

function Film.Start()
	if not RunService:IsStudio() then
		return
	end
	task.spawn(function()
		task.wait(3)
		Workspace:SetAttribute("FilmState", "ready")
		while true do
			local order = Workspace:GetAttribute("Film")
			if type(order) == "string" and order ~= "" then
				Workspace:SetAttribute("Film", "")
				local line, clip = string.match(order, "^(%S+) (%d)$")
				if line then
					Film.Play(line, tonumber(clip) :: number)
				end
				Workspace:SetAttribute("FilmState", "ready")
			end
			task.wait(0.1)
		end
	end)
end

return Film
