--[[
	Runs in Studio, Edit mode: the game's own Critters on a plain ground, dressed by Stuffs. studio.py says how it gets there.

		Lab.start()                          light of the toon world by day, ground, Critters and Stuffs
		Lab.show(rows, options)              rows = { { line, form, stuff or nil, far?, at = CFrame, size? } }; prints what each one cost
		Lab.row(line, form, size?, stuffs?)  one family in a row, for a picture ("native" = as she was built)
		Lab.live(seconds)                    lets them breathe, wobble and flicker for so long
		Lab.clear()
]]
local Lab = { blocks = {} } -- where one step took longer than 40 ms
local Replicated = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local core = game:GetService("StarterPlayer").StarterPlayerScripts.Core

function Lab.light()
	for _, one in Lighting:GetChildren() do
		if not one:IsA("Sky") then
			one:Destroy()
		end
	end
	for key, value in
		{
			Ambient = Color3.new(0.56, 0.538, 0.56),
			OutdoorAmbient = Color3.new(0.687, 0.66, 0.687),
			Brightness = 0.84 * (Lab.sun or 1),
			ClockTime = Lab.clock or 14.2,
			GeographicLatitude = 25,
			ExposureCompensation = 0,
			ColorShift_Top = Color3.new(0.25, 0.236, 0.192),
			EnvironmentDiffuseScale = 0.25,
			EnvironmentSpecularScale = Lab.mirror or 0.044,
			ShadowSoftness = 0.3,
			GlobalShadows = true,
		}
	do
		(Lighting :: any)[key] = value
	end
	local function add(class: string, props)
		local one = Instance.new(class)
		for key, value in props do
			(one :: any)[key] = value
		end
		one.Parent = Lighting
	end
	add("Atmosphere", {
		Density = 0.06,
		Offset = 0,
		Color = Color3.new(0.737, 0.91, 1),
		Decay = Color3.new(0.36, 0.235, 0.055),
		Glare = 0,
		Haze = 0,
	})
	add("BloomEffect", { Intensity = 0.21, Size = 22, Threshold = 1.8 })
	add(
		"ColorCorrectionEffect",
		{ Contrast = 0.15, Saturation = 0.21, TintColor = Color3.new(1, 0.9957, 0.988) }
	)
end

function Lab.clear()
	for _, pet in Lab.pets or {} do
		if pet.on then
			pet.on:Destroy()
		end
		pet.pet:Destroy()
	end
	Lab.pets = {}
	for _, made in Lab.made or {} do
		made.Destroy()
	end
	Lab.made = {}
end

function Lab.start()
	Lab.clear()
	Lab.light()
	local old = workspace:FindFirstChild("LabGround")
	if old then
		old:Destroy()
	end
	if workspace:FindFirstChild("Ground") then
		workspace.Ground:Destroy()
	end
	local ground = Instance.new("Part")
	ground.Name, ground.Anchored, ground.Size, ground.CFrame =
		"LabGround", true, Vector3.new(400, 2, 400), CFrame.new(0, -1, 0)
	ground.Color, ground.Material = Lab.floor or Color3.fromRGB(152, 190, 150), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	Lab.Stuffs = require(script.Parent.Stuffs)
	if not Lab.Critters then
		local jobs = {}
		Lab.jobs = jobs
		local kernel = {
			Steps = {
				Add = function(_, fn)
					table.insert(jobs, fn)
					return { Disconnect = function() end }
				end,
			},
			Prefs = { Quality = 3, Motion = true, Effects = true },
			Core = {},
		}
		Lab.Critters = (require :: any)(core.Critters)
		Lab.Critters.Attach(kernel)
	end
	return "ready"
end

local time = 0
function Lab.tick(dt: number)
	time += dt
	for _, one in Lab.pets do
		if one.on then
			one.on:Step(time)
			one.pet:Place(one.at * one.on:Offset(time))
		end
	end
	for _, fn in Lab.jobs do
		fn(dt)
	end
end

function Lab.live(seconds: number)
	local till = os.clock() + seconds
	while os.clock() < till do
		Lab.tick(task.wait())
	end
end

function Lab.show(rows, options)
	options = options or {}
	local out = {}
	local camera = workspace.CurrentCamera
	for i, row in rows do
		local line, form, stuff, far = row[1], row[2], row[3], row[4]
		local pet = Lab.Critters.New({
			line = line,
			form = form,
			size = row.size or 5,
			still = true,
			quiet = true,
			detail = if far then "light" else "full",
		})
		local at = row.at or CFrame.new((i - 1) * 7, 0, 0) * CFrame.Angles(0, math.pi + 0.45, 0)
		pet:Place(at)
		table.insert(Lab.pets, { pet = pet, at = at, row = row })
	end
	for _ = 1, 400 do
		Lab.tick(task.wait())
		local all = true
		for _, one in Lab.pets do
			all = all and one.pet.mesh ~= nil and one.pet.light == (one.row[4] == true)
		end
		if all then
			break
		end
	end
	for _, one in Lab.pets do
		local row = one.row
		if row[3] and not one.on then
			local work, longest, since = 0, 0, os.clock()
			local function rest()
				local now = os.clock()
				if now - since > 0.04 then
					local where = debug.info(2, "s") .. ":" .. debug.info(2, "l")
					Lab.blocks[where] = math.max(Lab.blocks[where] or 0, now - since)
				end
				if now - since > 0.012 then
					work += now - since
					longest = math.max(longest, now - since)
					task.wait()
					since = os.clock()
				end
			end
			local began = os.clock()
			local ok, made = pcall(Lab.Stuffs.make, row[1], tostring(row[2]), row[3], row[4] == true, rest)
			work += os.clock() - since
			if ok then
				table.insert(Lab.made, made)
				one.on = Lab.Stuffs.wear(one.pet, made)
				one.made = made
				table.insert(
					out,
					string.format(
						"%s/%d %s%s: work %.2f s in %.2f s, longest %.0f ms, %d tri, %d corners, %d x %d, %d parts",
						row[1],
						row[2],
						row[3],
						if row[4] then " far" else "",
						work,
						os.clock() - began,
						longest * 1000,
						made.triangles,
						made.corners,
						made.side,
						#made.frames,
						#made.parts
					)
				)
			else
				table.insert(out, "FAILED " .. row[1] .. " " .. row[3] .. ": " .. tostring(made))
			end
		end
	end
	Lab.live(options.live or 0.6)
	Lab.awake()
	return table.concat(out, "\n")
end

-- Nobody sleeps or blinks in a picture.
function Lab.awake()
	for _, one in Lab.pets do
		one.pet.blinkAt = -9
	end
	Lab.tick(1 / 60)
end

-- What the player feels while one is made the way the game makes it: 3 ms of every frame. "staticat/3" -> a line of numbers
function Lab.smooth(form: string, name: string, far: boolean?): string
	local stuffs = Lab.Stuffs.new()
	local frames = {}
	local tick = game:GetService("RunService").Heartbeat:Connect(function(dt)
		table.insert(frames, dt)
	end)
	task.wait(0.3)
	table.sort(frames)
	local before = frames[#frames] or 0
	table.clear(frames)
	local began, made = os.clock(), nil
	stuffs:Get(form, name, function(template)
		made = template
	end, far)
	while not made and not stuffs.failed and os.clock() - began < 60 do
		task.wait()
	end
	local took = os.clock() - began
	tick:Disconnect()
	table.sort(frames)
	local line = string.format(
		"%s %s%s: there after %.1f s, frames %d, middle %.0f ms, slowest %.0f, %.0f, %.0f ms (quiet %.0f) %s",
		form,
		name,
		if far then " far" else "",
		took,
		#frames,
		frames[#frames // 2 + 1] * 1000,
		frames[#frames] * 1000,
		(frames[#frames - 1] or 0) * 1000,
		(frames[#frames - 2] or 0) * 1000,
		before * 1000,
		tostring(stuffs.failed or "")
	)
	if made then
		line ..= string.format(" %d tri, picture %d", made.triangles, made.side)
	end
	stuffs:Destroy()
	return line
end

function Lab.look(from: Vector3, to: Vector3, fov: number?)
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = fov or 40
	camera.CFrame = CFrame.lookAt(from, to)
end

-- One family in a row, all of them looking at the lens: the pictures in shots/ are made of these.
function Lab.row(line: string, form: number, size: number?, list: { string }?, wide: number?)
	Lab.clear()
	local names, step = list or Lab.Stuffs.List, wide or 5.5
	local middle = (#names - 1) / 2 * step
	Lab.look(Vector3.new(middle, 6, 38), Vector3.new(middle, 3.1, 0), 40)
	local rows = {}
	for i, name in names do
		local x = (i - 1) * step
		table.insert(rows, {
			line,
			form,
			if name ~= "native" then name else nil,
			size = size,
			at = CFrame.new(x, 0, 0) * CFrame.Angles(0, math.pi + 0.25 - (x - middle) * 0.012, 0),
		})
	end
	local out = Lab.show(rows, { live = 0.1 })
	for _, one in Lab.pets do
		one.pet:LookAt(Vector3.new(middle + (one.at.Position.X - middle) * 0.6, 4.2, 30))
	end
	Lab.live(2.5)
	Lab.awake()
	return out
end

return Lab
