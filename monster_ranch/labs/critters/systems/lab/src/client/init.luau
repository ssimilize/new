--[[
	Lab: plays every state of a pet from the workshop by itself, with its name on the screen, and writes what it costs into
	the output ("[Lab] ..."). How to start and what to look at: labs/critters/README.md.

	Attributes of Workspace, read at the start of every round:
	  LabPart    "forms" (each form through its day), "sizes", "crowd"; empty = one after the other
	  LabLine    a line; empty = every line that has a body
	  LabForm    1 to 4; empty = all
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Lines = require(ReplicatedStorage.Content.Lines)

local Lab = { Name = "Lab" }

local ctx, Critters, Shapes
local caption: TextLabel
local frames = { worst = 0, sum = 0, count = 0 }

local function say(text: string, ...: any)
	text = string.format(text, ...)
	print("[Lab] " .. text)
	caption.Text = text
end

local function measure(): (number, number)
	local worst, average = frames.worst * 1000, frames.sum / math.max(frames.count, 1) * 1000
	frames.worst, frames.sum, frames.count = 0, 0, 0
	return worst, average
end

local function look(from: Vector3, at: Vector3, lens: number?)
	local camera = Workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = lens or 40
	camera.CFrame = CFrame.lookAt(from, at)
end

-- The player stands at `place` as a measure.
local function stand(place: CFrame)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		root.Anchored = true
		character:PivotTo(place * CFrame.new(0, 3, 0))
	end
end

local function lines(): { string }
	local wanted, list = Workspace:GetAttribute("LabLine"), {}
	for _, row in Lines.List do
		if Shapes.has(row.id) and (not wanted or wanted == "" or wanted == row.id) then
			table.insert(list, row.id)
		end
	end
	return list
end

local FRONT = CFrame.Angles(0, math.pi + 0.45, 0)

local function form(line: string, number: number)
	measure()
	local bytes, began = Shapes.Fetched, os.clock()
	local pet = Critters.New({ line = line, form = number, size = 6, own = true, still = true })
	pet:Place(FRONT)
	look(Vector3.new(0, 6, 27), Vector3.new(0, 4, 0))
	stand(CFrame.new(-7, 0, 0) * CFrame.Angles(0, math.pi, 0))
	local first
	repeat
		task.wait(0.05)
		if pet.mesh and not first then
			first = os.clock() - began
		end
	until (pet.mesh and not pet.light) or os.clock() - began > 20
	local worst = measure()
	say(
		"%s %d: light copy after %.2f s, full after %.2f s, %d KB sent, slowest frame %.0f ms, bake keeps bones: %s, live meshes: %d",
		line,
		number,
		first or -1,
		os.clock() - began,
		(Shapes.Fetched - bytes) // 1000,
		worst,
		tostring(Shapes.Bakes),
		Shapes.Live
	)
	task.wait(3)
	local function show(name: string, seconds: number, fn: () -> any)
		say("%s %d: %s", line, number, name)
		local handle = fn()
		task.wait(seconds)
		if type(handle) == "table" and handle.Stop then
			handle:Stop()
		end
	end
	show("looks at you", 2.5, function()
		pet:LookAt(Workspace.CurrentCamera.CFrame.Position)
	end)
	show("looks at somebody in the sky", 2.5, function()
		pet:LookAt(Vector3.new(20, 40, 10))
	end)
	pet:LookAt(nil)
	show("walks", 3, function()
		pet:WalkTo(Vector3.new(7, 0, 1))
	end)
	show("runs", 2.5, function()
		pet:WalkTo(Vector3.new(-4, 0, 0), { speed = "run" })
	end)
	show("leaps and lands", 3, function()
		pet:Do("jump", { seconds = 1.4, crouch = 0.4, to = Vector3.new(3, 0, 1), height = 7, show = true })
	end)
	pet:Place(FRONT)
	show("eats", 3, function()
		for i = 1, 3 do
			task.delay(i * 0.7, pet.Gulp, pet)
		end
		return pet:Do("eat", { from = Vector3.new(0, 5, 9) })
	end)
	for _, act in { "pet", "cheer", "sit", "yawn", "sleep", "bump" } do
		show(act, if act == "sleep" then 5 else 2.4, function()
			return pet:Do(act)
		end)
		task.wait(0.8)
	end
	show("scarf and crown", 3, function()
		pet:Dress({ scarf = true, hat = "crown" })
	end)
	pet:Dress({})
	for _, coat in { "golden", "frost" } do
		show("coat " .. coat, 3.5, function()
			pet:Coat(coat)
		end)
	end
	pet:Coat(nil)
	for _, name in pet:Tricks() do
		local handle = pet:Own(name)
		say("%s %d: her own move %s", line, number, name)
		local till = os.clock() + 9
		repeat
			task.wait(0.1)
		until handle.Done or os.clock() > till
		handle:Stop()
		task.wait(1)
	end
	worst = measure()
	say("%s %d: slowest frame of her whole day %.0f ms", line, number, worst)
	if number < 4 then
		show("evolves", 8.5, function()
			return pet:Evolve(number + 1, { show = true })
		end)
		say("%s %d: slowest frame while she evolved %.0f ms", line, number, (measure()))
		task.wait(1.5)
	end
	pet:Destroy()
	task.wait(0.5)
end

local SIZES = { 20, 200, 1000, 10000, 100000 }

local function sizes(line: string)
	local pets, x = {}, 0
	for i, kg in SIZES do
		local pet = Critters.New({ line = line, kg = kg, own = true, still = true })
		x += pet.height * 0.55 + 3
		pet:Place(CFrame.new(x, 0, 0) * CFrame.Angles(0, math.pi + 0.3, 0))
		x += pet.height * 0.55
		pets[i] = pet
	end
	stand(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0))
	say("%s from 20 kg to 100 t beside you", line)
	look(Vector3.new(x * 0.45, 9, x * 0.95 + 20), Vector3.new(x * 0.5, 9, 0), 50)
	task.wait(7)
	local giant = pets[#pets]
	local feet = giant.place.Position
	say("%s: 100 t looks down at you", line)
	stand(CFrame.new(feet + Vector3.new(0, 0, 26)))
	giant:LookAt(feet + Vector3.new(0, 3, 26))
	look(feet + Vector3.new(9, 4, 44), feet + Vector3.new(0, giant.height * 0.5, 0), 65)
	task.wait(6)
	for _, pet in pets do
		pet:Destroy()
	end
end

local function crowd(all: { string })
	for quality = 1, 3 do
		Critters.World.kernel.Prefs = setmetatable({ Quality = quality }, { __index = ctx.Prefs })
		local pets = {}
		local function add(options, x: number, z: number)
			options.line = all[#pets % #all + 1]
			local pet = Critters.New(options)
			pet:Place(CFrame.new(x, 0, z) * CFrame.Angles(0, math.pi, 0))
			table.insert(pets, pet)
		end
		for i = 0, 19 do
			add({ form = i % 3 + 1, size = 2.5 + i % 4, own = true }, i % 7 * 5 - 15, -(i // 7) * 6)
		end
		for i = 0, 11 do
			add({ form = i % 3 + 1, size = 3 }, i % 6 * 6 - 15, -40 - i // 6 * 6)
		end
		for i = 1, 6 do
			add({ form = 4, size = 22 }, i * 24 - 84, -120)
		end
		stand(CFrame.new(0, 0, 8))
		look(Vector3.new(0, 11, 36), Vector3.new(0, 4, -20), 55)
		say("crowd of 38, quality %d: they load", quality)
		task.wait(12)
		measure()
		Critters.Stats()
		for _ = 1, 5 do
			for i, pet in pets do
				if i % 3 == 0 and pet.form < 4 then
					pet:WalkTo(pet.place.Position + Vector3.new(math.random(-6, 6), 0, math.random(-4, 4)))
				end
			end
			task.wait(2)
		end
		local worst, average = measure()
		local stats = Critters.Stats()
		local cost = "?"
		for _, job in ctx:StepCosts() do
			if string.find(job.name, "Critters", 1, true) then
				cost = string.format("%.2f ms, at most %.2f", job.averageMs, job.peakMs)
			end
		end
		say(
			"crowd of 38, quality %d: frame %.1f ms, slowest %.0f; pets alone %s; %d full, %d light, %d hidden, live meshes %d",
			quality,
			average,
			worst,
			cost,
			stats.full,
			stats.light,
			stats.off,
			Shapes.Live
		)
		task.wait(3)
		for _, pet in pets do
			pet:Destroy()
		end
		task.wait(1)
	end
	Critters.World.kernel.Prefs = ctx.Prefs
end

-- fast: for specs
function Lab.Round()
	local part, only = Workspace:GetAttribute("LabPart"), Workspace:GetAttribute("LabForm")
	local all = lines()
	if #all == 0 then
		say("there is no line with a body")
		return
	end
	local function wants(name: string): boolean
		return part == nil or part == "" or part == name
	end
	if wants("forms") then
		for _, line in all do
			for number = 1, 4 do
				if not only or only == number then
					form(line, number)
				end
			end
		end
	end
	if wants("sizes") then
		for _, line in all do
			sizes(line)
		end
	end
	if wants("crowd") then
		crowd(all)
	end
	say("round done: %d MB sent in all", Shapes.Fetched // 1000000)
end

function Lab.Init(context)
	ctx, Critters = context, context.Critters
	Shapes = require(script.Parent.Parent.Core.Critters.Shapes)
	local gui = Instance.new("ScreenGui")
	gui.Name = "Lab"
	gui.ResetOnSpawn = false
	caption = Instance.new("TextLabel")
	caption.Size, caption.Position = UDim2.new(1, -40, 0, 48), UDim2.new(0, 20, 1, -64)
	caption.BackgroundTransparency, caption.BackgroundColor3 = 0.35, Color3.new(0, 0, 0)
	caption.TextColor3, caption.TextWrapped, caption.TextSize = Color3.new(1, 1, 1), true, 18
	caption.Font = Enum.Font.GothamMedium
	caption.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	ctx.Bin:Add(gui)
	ctx:OnStep(function(dt: number)
		frames.worst, frames.sum, frames.count = math.max(frames.worst, dt), frames.sum + dt, frames.count + 1
	end, { name = "Lab" })
end

function Lab.Start()
	if not RunService:IsStudio() then
		return
	end
	task.spawn(function()
		task.wait(3)
		while true do
			Lab.Round()
			task.wait(4)
		end
	end)
end

return Lab
