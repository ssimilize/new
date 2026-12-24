--[[
	Runs in Studio, Edit mode: the game's own Critters, stuffs and light, for sheets one looks at. build.py says how it gets there.

		local Sheet = require(game.ReplicatedStorage.Sheet)
		Sheet.start("toon" | "night" | any look of Stage/Looks)       ground, light, Critters
		Sheet.nine(line, form, { coat, far, size })                   one body in all nine stuffs, a row of five and one of four
		Sheet.families(stuff, form, from, to)                         36 families in one stuff, nine a row
		Sheet.far(line, form)                                         the nine at thirty metres
		Sheet.born(form)                                              the lines that were born in a stuff (below), and made of it here (above)
		Sheet.live(seconds)   Sheet.look(name)   Sheet.report()       lets them move; another light; what each one cost
		Sheet.clear()
]]

local Sheet: any = { pets = {}, jobs = {}, now = 0 }

local Replicated = game:GetService("ReplicatedStorage")
local core: any = game:GetService("StarterPlayer").StarterPlayerScripts.Core

local STUFFS = { "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" }

local steps = {
	Add = function(_, fn)
		table.insert(Sheet.jobs, fn)
		return {
			Disconnect = function() end,
			Go = function() end,
			Stop = function() end,
		}
	end,
}

function Sheet.start(look: string?)
	if not Sheet.Critters then
		local Cover = require(core.Cover) :: any
		Cover.Share = function()
			return 0.02 -- nobody plays here: a sheet may take most of a frame
		end
		local prefs = { Quality = 3, Motion = true, Effects = true }
		Sheet.Critters = require(core.Critters)
		Sheet.Critters.Attach({ Steps = steps, Prefs = prefs, Core = {} })
		local ok, light = pcall(function()
			local Light = require(core.Stage.Light) :: any
			return Light.new(steps, prefs, { Set = function() end }, { Beat = 0 })
		end)
		Sheet.light = if ok then light else nil
		Sheet.why = if ok then nil else light
		for _, one in workspace:GetChildren() do
			if one:IsA("BasePart") and one.Name ~= "Terrain" then
				one:Destroy()
			end
		end
		local ground = Instance.new("Part")
		ground.Name, ground.Anchored = "SheetGround", true
		ground.Size, ground.CFrame = Vector3.new(900, 2, 900), CFrame.new(0, -1, 0)
		ground.Color, ground.Material = Color3.fromRGB(134, 196, 92), Enum.Material.SmoothPlastic
		ground.Parent = workspace
	end
	Sheet.look(look or "toon")
	return Sheet.why or "ready"
end

function Sheet.look(name: string)
	if Sheet.light then
		local ok, why = pcall(function()
			Sheet.light:Look(name, 0)
		end)
		Sheet.why = if ok then nil else why
	end
	Sheet.live(0.1)
	return Sheet.why
end

function Sheet.live(seconds: number)
	local till = os.clock() + seconds
	while os.clock() < till do
		local dt = math.min(task.wait(), 0.1)
		Sheet.now += dt
		for _, fn in Sheet.jobs do
			local ok, why = pcall(fn, dt)
			if not ok then
				Sheet.why = why
			end
		end
	end
end

function Sheet.clear()
	for _, pet in Sheet.pets do
		pet:Destroy()
	end
	table.clear(Sheet.pets)
	for _, one in workspace:GetChildren() do
		if one.Name == "SheetShelf" then
			one:Destroy()
		end
	end
end

local function add(options: any, at: CFrame, shelf: Vector3?)
	options.still, options.quiet = true, true
	options.detail = options.detail or "full"
	local pet = Sheet.Critters.New(options)
	pet:Place(at)
	table.insert(Sheet.pets, pet)
	if shelf then
		local part = Instance.new("Part")
		part.Name, part.Anchored = "SheetShelf", true
		part.Size, part.CFrame = shelf, CFrame.new(at.Position - Vector3.new(0, shelf.Y / 2, 0))
		part.Color, part.Material = Color3.fromRGB(226, 216, 204), Enum.Material.SmoothPlastic
		part.Parent = workspace
	end
end

-- Waits until all of them wear what they were asked for. -> how many do
function Sheet.wait(seconds: number?): (number, number)
	local till, there = os.clock() + (seconds or 60), 0
	repeat
		Sheet.live(0.25)
		there = 0
		for _, pet in Sheet.pets do
			if pet.mesh and pet.light == (pet.detail == "light") and pet.worn == pet.dress then
				there += 1
			end
		end
	until there == #Sheet.pets or os.clock() > till
	Sheet.live(0.6)
	return there, #Sheet.pets
end

local function camera(from: Vector3, to: Vector3, fov: number)
	local eye = workspace.CurrentCamera
	eye.CameraType = Enum.CameraType.Scriptable
	eye.FieldOfView = fov
	eye.CFrame = CFrame.lookAt(from, to)
	eye.Focus = CFrame.new(to)
end

function Sheet.nine(line: string, form: number, options: any?)
	options = options or {}
	Sheet.clear()
	for i, stuff in STUFFS do
		local c, r = (i - 1) % 5, (i - 1) // 5
		local at = Vector3.new(c * 6.6 + r * 3.3, r * 6.6, -r * 5)
		add(
			{
				line = line,
				form = form,
				stuff = stuff,
				coat = options.coat,
				size = options.size or 5,
				detail = if options.far then "light" else "full",
			},
			CFrame.new(at) * CFrame.Angles(0, math.pi + (options.turn or 0.45), 0),
			if r > 0 then Vector3.new(6.4, 0.4, 5) else nil
		)
	end
	camera(Vector3.new(14.9, 8.2, 38), Vector3.new(14.9, 5.6, 0), 24)
	return Sheet.wait(90)
end

function Sheet.far(line: string, form: number)
	Sheet.clear()
	for i, stuff in STUFFS do
		add(
			{ line = line, form = form, stuff = stuff, size = 8, detail = "light" },
			CFrame.new((i - 5) * 12, 0, -((i % 2) * 8)) * CFrame.Angles(0, math.pi + 0.5 * ((i % 3) - 1), 0)
		)
	end
	camera(Vector3.new(0, 12, 107), Vector3.new(0, 5, 0), 60)
	return Sheet.wait(60)
end

function Sheet.born(form: number)
	Sheet.clear()
	local Stuffs = require(core.Critters.Stuffs) :: any
	local made = {
		{ "staticat", "ink" },
		{ "jellow", "jelly" },
		{ "boolet", "film" },
	}
	local lines = require(core.Critters.Kit.Lines) :: any
	local seen = { toon = true, jelly = true, film = true }
	local stuffOf = { clay = "clay", plush = "plush", foil = "foil", painted = "paint", fluff = "fluff" }
	for _, row in require(Replicated.Content.Lines).List do
		local kit = lines.get(row.id)
		if kit and not seen[kit.look] and stuffOf[kit.look] then
			seen[kit.look] = true
			table.insert(made, { row.id, stuffOf[kit.look] })
		end
	end
	for i, one in made do
		for r = 0, 1 do
			Stuffs.Always = r == 1
			add(
				{ line = one[1], form = form, stuff = one[2], size = 5 },
				CFrame.new(i * 7, r * 7, -r * 4) * CFrame.Angles(0, math.pi + 0.45, 0),
				if r > 0 then Vector3.new(7, 0.35, 5) else nil
			)
		end
	end
	Stuffs.Always = false
	camera(Vector3.new(28, 9, 62), Vector3.new(28, 6, 0), 30)
	return Sheet.wait(120)
end

function Sheet.families(stuff: string, form: number, from: number?, to: number?)
	Sheet.clear()
	local list = require(Replicated.Content.Lines).List
	local n = 0
	for i = from or 1, math.min(to or #list, #list) do
		local c, r = n % 9, n // 9
		n += 1
		add(
			{ line = list[i].id, form = form, stuff = stuff, size = 5 },
			CFrame.new(c * 7.2, r * 7.4, -r * 3) * CFrame.Angles(0, math.pi + 0.45, 0),
			if r > 0 then Vector3.new(7.2, 0.35, 5) else nil
		)
	end
	local rows = (n - 1) // 9
	camera(Vector3.new(28.8, 5 + rows * 3.7, 92), Vector3.new(28.8, 2.7 + rows * 3.7, 0), 20)
	return Sheet.wait(240)
end

function Sheet.report(): string
	local out, seen = {}, {}
	for key, one in Sheet.Critters.World.meshes.ready do
		if type(one) == "table" and one.seconds and not seen[one] then
			seen[one] = true
			table.insert(
				out,
				string.format(
					"%s: %d triangles, picture %d x %d, painted %.2f s of %.2f s, %.1f MB computed",
					key,
					one.triangles,
					one.side,
					#one.frames,
					one.painted or 0,
					one.seconds,
					(one.bytes or 0) / 1024 / 1024
				)
			)
		end
	end
	table.sort(out)
	return table.concat(out, "\n")
end

return Sheet
