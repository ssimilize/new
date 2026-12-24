--[[
	OpenLand (lab): puts the finished things and pets of the game on open ground and measures them.

	Attributes of Workspace on the client: OL_Order = a table as JSON; OL_Answer = what came out of it, also JSON.
	  { do = "scatter", count, radius, x, z }    clones of recipes by rule: which zone, no way, no water, no cliff
	  { do = "clear" }   { do = "pets", full = 8, light = 22, x, z }   { do = "unpets" }
	  { do = "quality", level = 1..3 }   { do = "look", id = "toon" }
	  { do = "camera", from = {x,y,z}, to = {x,y,z}, lens }   { do = "free" }
	  { do = "shell", tile, cell, sink }   { do = "unshell" }   { do = "stats" }
]]
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local lab = ReplicatedStorage:WaitForChild("OpenLand")
local Land = require(lab.Land)
local Shell = require(lab.Shell)

local OpenLand = { Name = "OpenLand" }
local V = Vector3.new
local ctx, land
local folder = Instance.new("Folder")
local pets, shell = {}, nil

-- { recipe, height in studs, share }
local THINGS = {
	{
		{ "toon/flowers", 5, 34 },
		{ "toon/snail", 3, 6 },
		{ "toon/sunflower", 11, 10 },
		{ "toon/bale", 7, 5 },
		{ "toon/molehill", 3, 8 },
		{ "toon/grove", 30, 12 },
		{ "toon/cottage", 26, 2 },
		{ "toon/sheep", 7, 5 },
		{ "toon/mill", 60, 0.4 },
	},
	{
		{ "plush/flowers", 6, 40 },
		{ "plush/tree", 26, 26 },
		{ "plush/spool", 10, 7 },
		{ "plush/pincushion", 9, 7 },
		{ "plush/yarn", 9, 6 },
		{ "plush/sheep", 7, 6 },
		{ "plush/hill", 40, 1 },
		{ "plush/lamp", 18, 4 },
	},
	{
		{ "clay/cactus", 14, 28 },
		{ "clay/tree", 24, 18 },
		{ "clay/hoodoo", 34, 14 },
		{ "clay/pots", 9, 14 },
		{ "clay/lump", 8, 14 },
		{ "clay/tortoise", 6, 5 },
		{ "clay/mesa", 80, 1 },
		{ "clay/llama", 10, 4 },
	},
}
local LINES = {
	"staticat",
	"mochibun",
	"inklet",
	"mossbun",
	"cindlet",
	"yetikit",
	"boolet",
	"bubblin",
	"aurowl",
	"wyrmlet",
}

local function tall(name: string): (number, number)
	local thing = ctx.World.Kit:Get(name)
	local cframe, size
	if thing:IsA("Model") then
		cframe, size = thing:GetBoundingBox()
	else
		cframe, size = thing.CFrame, thing.Size
	end
	local foot = (thing:GetPivot():Inverse() * cframe).Position.Y - size.Y / 2
	ctx.World.Kit:Drop(thing)
	return size.Y, foot
end

local ACTS = {}

function ACTS.scatter(o)
	local Kit = ctx.World.Kit
	local names = {}
	for _, zone in THINGS do
		for _, row in zone do
			table.insert(names, row[1])
		end
	end
	local all = Kit:Ready(names, 60)
	local heights, feet = {}, {}
	for _, name in names do
		heights[name], feet[name] = tall(name)
	end
	local rng = Random.new(5)
	local began, worst, made, tries, tris = os.clock(), 0, 0, 0, 0
	local kinds = {}
	folder.Parent = Workspace
	while made < o.count and tries < o.count * 12 do
		local slice = os.clock()
		while os.clock() - slice < 0.004 and made < o.count do
			tries += 1
			local a, r = rng:NextNumber(0, 6.283), math.sqrt(rng:NextNumber()) * o.radius
			local x, z = o.x + math.cos(a) * r, o.z + math.sin(a) * r
			local h = land.Height(x, z)
			local slope = math.max(
				math.abs(land.Height(x + 6, z) - land.Height(x - 6, z)),
				math.abs(land.Height(x, z + 6) - land.Height(x, z - 6))
			) / 12
			-- things stand in groups: where the noise is high there are many
			local group = math.noise(x / 90, z / 90, 3) + 0.55
			if h > 3 and slope < 0.55 and land.Path(x, z) < 0.05 and rng:NextNumber() < group then
				local zone = THINGS[land.Zone(x, z)]
				local sum = 0
				for _, row in zone do
					sum += row[3]
				end
				local pick, row = rng:NextNumber() * sum, zone[1]
				for _, one in zone do
					pick -= one[3]
					if pick <= 0 then
						row = one
						break
					end
				end
				local scale = row[2] / heights[row[1]] * rng:NextNumber(0.8, 1.25)
				Kit:Put(
					row[1],
					CFrame.new(x, h - feet[row[1]] * scale - 0.4, z)
						* CFrame.Angles(0, rng:NextNumber(0, 6.283), 0),
					{ parent = folder, scale = scale }
				)
				kinds[row[1]] = (kinds[row[1]] or 0) + 1
				made += 1
			end
		end
		worst = math.max(worst, os.clock() - slice)
		task.wait()
	end
	return {
		made = made,
		seconds = os.clock() - began,
		worstSlice = worst,
		ready = all,
		plain = Kit:Plain(),
		kinds = kinds,
		triangles = tris,
	}
end

function ACTS.clear()
	for _, thing in folder:GetChildren() do
		ctx.World.Kit:Drop(thing)
	end
	return { left = #folder:GetChildren() }
end

function ACTS.unpets()
	for _, one in pets do
		one.pet:Destroy()
	end
	table.clear(pets)
	return {}
end

local function onGround(x: number, z: number): Vector3
	return V(x, land.Height(x, z), z)
end

function ACTS.pets(o)
	ACTS.unpets()
	local side = o.spread or 5
	for i = 1, o.full + o.light do
		local near = i <= o.full
		local a = i * 2.4
		local r = if near then 5 + 3.2 * i else 30 + 5 * (i - o.full)
		local x, z = o.x + math.cos(a) * r * side / 5, o.z + math.sin(a) * r * side / 5
		local pet = ctx.Critters.New({
			line = LINES[(i - 1) % #LINES + 1],
			form = (i - 1) % 3 + 1,
			size = 3 + (i % 4) * 1.6,
			own = near,
			detail = if near then "full" else "light",
			quiet = not near,
		})
		pet:Place(CFrame.new(onGround(x, z)))
		table.insert(pets, { pet = pet, x = x, z = z, wait = i * 0.13 })
	end
	local till = os.clock() + 60
	local ready
	repeat
		task.wait(0.2)
		ready = 0
		for _, one in pets do
			ready += if one.pet.mesh then 1 else 0
		end
	until ready == #pets or os.clock() > till
	return { pets = #pets, ready = ready, seconds = 60 - (till - os.clock()), stats = ctx.Critters.Stats() }
end

function ACTS.quality(o)
	ctx.Prefs.Auto(false)
	ctx.Prefs.Quality(o.level)
	return { level = ctx.Prefs.Quality() }
end

function ACTS.look(o)
	ctx.Stage.Light:Look(o.id, 0)
	return {}
end

function ACTS.camera(o)
	local camera = Workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = o.lens or 60
	camera.CFrame = CFrame.lookAt(V(unpack(o.from)), V(unpack(o.to)))
	return {}
end

function ACTS.free()
	Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	return {}
end

function ACTS.shell(o)
	local report
	shell, report = Shell.build(land, o)
	return report
end

function ACTS.unshell()
	if shell then
		shell:Destroy()
		shell = nil
	end
	return {}
end

function ACTS.stats()
	local out = {
		critters = ctx.Critters.Stats(),
		jobs = {},
		plain = ctx.World.Kit:Plain(),
		things = #folder:GetChildren(),
	}
	for i, job in ctx:StepCosts() do
		if i <= 6 then
			table.insert(
				out.jobs,
				string.format("%s %.2f ms, peak %.1f", job.name, job.averageMs, job.peakMs)
			)
		end
	end
	return out
end

function OpenLand.Init(context)
	ctx = context
	land = Land.new(Workspace:GetAttribute("OL_Size") or 2048, Workspace:GetAttribute("OL_Seed") or 7)
	folder.Name = "OpenLandThings"
	-- Short walks over the hills: a pet goes straight, so a new goal every few studs keeps her feet on the ground.
	ctx:OnStep(function(dt: number)
		for _, one in pets do
			one.wait -= dt
			if one.wait <= 0 then
				one.wait = 1.2 + math.random() * 0.8
				local at = one.pet.place.Position
				local a = math.random() * 6.283
				if (V(at.X, 0, at.Z) - V(one.x, 0, one.z)).Magnitude > 14 then
					a = math.atan2(one.z - at.Z, one.x - at.X)
				end
				one.pet:WalkTo(onGround(at.X + math.cos(a) * 6, at.Z + math.sin(a) * 6))
			end
		end
	end, { name = "OpenLand" })
end

function OpenLand.Start()
	task.spawn(function()
		while true do
			local order = Workspace:GetAttribute("OL_Order")
			if type(order) == "string" and order ~= "" then
				Workspace:SetAttribute("OL_Order", "")
				local o = HttpService:JSONDecode(order)
				local ok, answer = pcall(ACTS[o["do"]], o)
				Workspace:SetAttribute(
					"OL_Answer",
					HttpService:JSONEncode({ ok = ok, answer = if ok then answer else tostring(answer) })
				)
			end
			task.wait(0.05)
		end
	end)
end

return OpenLand
