--[[
	Film: directs one line of pets on the player's real ranch, for a recording in Studio (labs/film/README.md).

	Attributes of Workspace on the client:
	  Film       "<line> <clip>"   starts a clip: 1 the baby, 2 she becomes a teen, 3 she becomes an adult; 4, 5 and 6 go on
	             with the tricks of the three for which there was no time left (a recording ends at 30 s)
	             "row mochibun:1 inklet:1 / mochibun:2"   many pets for one picture, a row for each stroke, the first in front;
	             FilmState is "row" when all have their full bodies, FilmGo = true ends it
	  FilmState  "ready", "runs" or "done"
	  FilmSays   what is played right now
	  FilmLeft   how many tricks of this form have not been shown yet
	  FilmGo     true: the recording runs, she may begin (after 4 s she begins anyway)
	  FilmLook   "moon" or "moon 3": the light and sky of that place (Stage/Looks.luau), of the Deep Sky zone 3; "" the ranch's
	  FilmX, FilmZ, FilmTurn   where she stands beside the first look of the game, and how far the picture is turned (by
	             itself so that the sun is on her face)
]]

local Lighting = game:GetService("Lighting")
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
local TRICK = 8 -- seconds a trick may take
local ROOM = 26 -- seconds of a clip

local eye = { pet = nil :: any, wide = 1, lens = 42, at = nil :: Vector3?, turn = 0 }

local function say(text: string)
	Workspace:SetAttribute("FilmSays", text)
	print("[Film] " .. text)
end

-- How far ears and tips reach above the highest bone while she stands.
local air = { name = "", till = 0, above = 0 }
local function above(pet: any): number
	if air.name ~= pet.name or os.clock() > air.till then
		local top, bone = -math.huge, -math.huge
		for _, part in pet.model:GetDescendants() do
			if part:IsA("MeshPart") and part.Transparency < 1 then
				top = math.max(top, part.Position.Y + part.Size.Y / 2)
			end
		end
		for _, one in pet.puppet.bones do
			bone = math.max(bone, one.bone.WorldPosition.Y) -- without what she does right now
		end
		air.name, air.till = pet.name, os.clock() + 1
		air.above = math.clamp(top - bone, 0, 0.6 * pet.height)
	end
	return air.above
end

-- How far she reaches from the place she stands on, with all that hangs on her: down, up, and to both sides of the picture.
local function reach(pet: any, right: Vector3): (number, number, number, number)
	local tall = pet.height or 3
	local puppet = pet.puppet
	if not puppet or not puppet.bones[1] then
		return 0, tall, 0, 0
	end
	local base = pet.place.Position
	local heart = puppet.bones[1].bone.TransformedWorldCFrame.Position
	for _, one in puppet.bones do
		if one.bone.Name == "hips" then
			heart = one.bone.TransformedWorldCFrame.Position
		end
	end
	if (heart - base).Magnitude > 3 * tall then
		return 0, tall, 0, 0 -- gone through a hole: the picture waits for her where she was
	end
	local low, high, left, wide, lowest = 0, 0, 0, 0, math.huge
	local function hold(place: Vector3)
		if (place - heart).Magnitude < 1.6 * tall then
			local off = place - base
			local side = off:Dot(right)
			low, high = math.min(low, off.Y), math.max(high, off.Y)
			left, wide = math.min(left, side), math.max(wide, side)
			lowest = math.min(lowest, off.Y)
		end
	end
	for _, one in puppet.bones do
		hold(one.bone.TransformedWorldCFrame.Position)
	end
	high += above(pet)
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

local shown: { [string]: number } = {} -- [form] = so many of her tricks have been filmed
local function tricks(pet: any, till: number)
	local list = pet:Tricks()
	for index = (shown[pet.name] or 0) + 1, #list do
		if os.clock() > till - TRICK then
			break -- the next clip goes on here
		end
		say(list[index])
		until_(pet:Own(list[index]), TRICK)
		shown[pet.name] = index
		task.wait(0.5)
	end
	Workspace:SetAttribute("FilmLeft", #list - (shown[pet.name] or 0))
end

local function evolve(pet: any, form: number)
	ctx.Critters.Preload(pet.line, form) -- as in the game, where she is fetched while the last one still eats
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
			function(till: number)
				shown[pet.name] = nil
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
				tricks(pet, till)
			end
	end,
	function(line: string, at: CFrame)
		local pet = ctx.Critters.New({ line = line, kg = KG[1], own = true, still = true, detail = "full" })
		pet:Place(at)
		eye.pet = pet
		return pet,
			function(till: number)
				evolve(pet, 2)
				shown[pet.name] = nil
				say("trots and leaps")
				until_(pet:WalkTo((at * CFrame.new(-6, 0, 3)).Position), 3)
				until_(
					pet:Do(
						"jump",
						{ seconds = 1.2, crouch = 0.35, to = at.Position, height = 6, show = true }
					),
					2
				)
				task.wait(0.8)
				pet:Place(at)
				aside(at)
				tricks(pet, till)
			end
	end,
	function(line: string, at: CFrame)
		local pet = ctx.Critters.New({ line = line, kg = KG[2], own = true, still = true, detail = "full" })
		pet:Place(at)
		eye.pet = pet
		return pet,
			function(till: number)
				evolve(pet, 3)
				shown[pet.name] = nil
				tricks(pet, till)
			end
	end,
}
for form = 1, 3 do
	CLIPS[form + 3] = function(line: string, at: CFrame)
		local pet = ctx.Critters.New({
			line = line,
			form = form,
			kg = KG[form],
			own = true,
			still = true,
			detail = "full",
		})
		pet:Place(at)
		eye.pet, eye.wide = pet, if form == 3 then 1.05 else 0.85
		return pet,
			function(till: number)
				tricks(pet, till - 4)
				say("rests beside you")
				eye.wide = 1.1
				stand(
					at
						* CFrame.new(if form == 3 then 5.4 else 3.4, 0, -0.8)
						* CFrame.Angles(0, math.rad(70), 0)
				)
				pet:LookAt((at * CFrame.new(4, 2.5, -1)).Position)
				pet:Do(if form == 1 then "sleep" else "lie")
				task.wait(3.6)
			end
	end
end

-- Where the film plays: the round open grass of the plot, turned so that the sun is on her face.
local function spot(): CFrame
	local function number(name: string, usual: number): number
		local value = Workspace:GetAttribute(name)
		return if type(value) == "number" then value else usual
	end
	local first = CFrame.lookAt(SPAWN, LOOK) * CFrame.new(number("FilmX", -20), 0, number("FilmZ", -43))
	return Sky.plot(1)
		* first
		* CFrame.Angles(
			0,
			math.rad(number("FilmTurn", if Lighting.ClockTime < 13 then -12 else 150)) + math.pi,
			0
		)
end

-- Nothing but the world in the picture. Returns what brings the buttons back.
local function alone(): () -> ()
	local hidden = {}
	for _, gui in Players.LocalPlayer:WaitForChild("PlayerGui"):GetChildren() do
		if gui:IsA("LayerCollector") and gui.Enabled then
			hidden[gui], gui.Enabled = true, false
		end
	end
	local mole = ctx:Get("Ranch"):_parts().odd.things.mole
	mole.goal, mole.wait = 0, 1e9 -- he pops up beside whoever stands still
	return function()
		for gui in hidden do
			gui.Enabled = true
		end
	end
end

local TALL = { 2.6, 4.2, 6, 8 } -- studs, by row

function Film.Row(text: string)
	Workspace:SetAttribute("FilmState", "runs")
	local at, back = spot(), alone()
	ctx.UI.Hud:Only("Film", {})
	stand(at * CFrame.new(0, 0, 40))
	local pets, wide, deep, high = {}, 0, 0, 0
	for r, row in string.split(text, "/") do
		local names = {}
		for line, form in string.gmatch(row, "(%w+):(%d)") do
			table.insert(names, { line = line, form = tonumber(form) :: number })
		end
		local tall = TALL[math.min(r, #TALL)]
		for i, one in names do
			local pet = ctx.Critters.New({
				line = one.line,
				form = one.form,
				size = tall,
				own = true,
				still = true,
				detail = "full",
			})
			local x = (i - (#names + 1) / 2) * tall * 1.02
			pet:Place(at * CFrame.new(x, 0, deep) * CFrame.Angles(0, -x * 0.018, 0))
			table.insert(pets, pet)
		end
		wide, high = math.max(wide, #names * tall * 1.02), math.max(high, tall)
		deep += tall * 1.05
	end
	local uncover = clear(at, 30)
	local film = ctx.Stage.Camera:Take({
		name = "Film",
		priority = 90,
		blend = 0,
		step = function()
			local size = Workspace.CurrentCamera.ViewportSize
			local broad = math.tan(math.rad(18)) * size.X / math.max(size.Y, 1)
			local far = wide / 2 / 0.95 / broad
			local goal = at * V(0, high * 0.62, deep * 0.4)
			return CFrame.lookAt(at * V(0, high * 0.62 + far * 0.15, deep * 0.4 - far), goal), 36
		end,
	})
	local till = os.clock() + 45
	repeat
		task.wait(0.2)
		local ready = true
		for _, pet in pets do
			ready = ready and pet.mesh ~= nil and not pet.light
		end
	until ready or os.clock() > till
	for _, pet in pets do
		pet:LookAt(Workspace.CurrentCamera.CFrame.Position)
	end
	task.wait(1)
	Workspace:SetAttribute("FilmState", "row")
	till = os.clock() + 240
	repeat
		task.wait(0.1)
	until Workspace:GetAttribute("FilmGo") or os.clock() > till
	Workspace:SetAttribute("FilmGo", nil)
	film:Release(0)
	uncover()
	for _, pet in pets do
		pet:Destroy()
	end
	back()
	ctx.UI.Hud:Only("Film", nil)
end

function Film.Play(line: string, clip: number)
	Workspace:SetAttribute("FilmState", "runs")
	local at, show = spot(), alone()
	eye.wide, eye.lens, eye.at = 1.15, 42, nil
	stand(
		at
			* (if clip > 3 then CFrame.new(9, 0, -14) else CFrame.new(if clip == 3 then 5.4 else 3.4, 0, -0.8))
			* CFrame.Angles(0, math.rad(70), 0)
	)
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
			local usual = math.max(tall * 2.1, 5.6) * near * 1.15
			local wants = math.max(
				usual,
				(high - low + tall * 0.16) / 2 / 0.86 / half,
				(right - left + tall * 0.5) / 2 / 0.86 / broad
			)
			wants = math.min(wants, usual * 2)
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
	local ok, problem = pcall(play, os.clock() + ROOM)
	if not ok then
		warn("[Film] " .. tostring(problem))
	end
	Workspace:SetAttribute("FilmState", "done")
	task.wait(1)
	film:Release(0)
	back()
	pet:Destroy()
	show()
	ctx.UI.Hud:Only("Film", nil)
end

function Film.Init(context)
	ctx = context
end

function Film.Start()
	if not RunService:IsStudio() then
		return
	end
	local home
	Workspace:GetAttributeChangedSignal("FilmLook"):Connect(function()
		local light = ctx.Stage.Light
		home = home or light.Now and light.Now.id
		local id, zone = string.match(tostring(Workspace:GetAttribute("FilmLook")), "^(%S+)%s*(%d*)$")
		light:Look(
			if not id then home or "toon" elseif zone ~= "" then light.deep(id, tonumber(zone)) else id,
			0.5
		)
	end)
	task.spawn(function()
		task.wait(3)
		Workspace:SetAttribute("FilmState", "ready")
		while true do
			local order = Workspace:GetAttribute("Film")
			if type(order) == "string" and order ~= "" then
				Workspace:SetAttribute("Film", "")
				local line, clip = string.match(order, "^(%S+) (%d)$")
				local row = string.match(order, "^row (.+)$")
				if row then
					Film.Row(row)
				elseif line then
					Film.Play(line, tonumber(clip) :: number)
				end
				Workspace:SetAttribute("FilmState", "ready")
			end
			task.wait(0.1)
		end
	end)
end

return Film
