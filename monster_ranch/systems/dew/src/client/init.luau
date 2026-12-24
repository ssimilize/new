--[[
	Dew, client: drops in the grass around what one has not done yet today. They glitter by turns; done, they fly up and are gone.

	  Dew:Drops(thing, kind, wide?) -> stop      thing = instance | Vector3 on the ground | () -> one of them (asked again when it is gone)
	                                             wide = half its width in studs. stop() before the thing is given back
	  Dew:Fresh(kind) -> boolean
	Only the three nearest are laid out, and none beyond SEE studs from their rim.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Ease = require(ReplicatedStorage.Packages.Ease)
local Rng = require(ReplicatedStorage.Packages.Rng)

local MOST, DROPS = 3, 9
local SEE, GONE = 110, 140 -- studs from the rim
local SHOWER = 0.55 -- seconds

local WATER, LIGHT = Color3.fromRGB(150, 219, 255), Color3.new(1, 1, 1)

local Dew = { Name = "Dew", Dependencies = {}, OptionalDependencies = { "Mount", "Land" } }

local ctx: any
local hung: { any } = {} -- { thing, kind, wide, drops = nil | { drop }, dry = nil | time }
local spare: { any } = {}
local folder: any
local clock = 0

function Dew:Fresh(kind: string): boolean
	local save = ctx.Store:Get("profile.Dew")
	return save ~= nil and (save.day ~= Calendar.day(ctx:Now()) or save.kinds[kind] == nil)
end

local function ball(colour: Color3, clear: number): any
	local part = Instance.new("Part")
	part.Shape, part.Material, part.Color = Enum.PartType.Ball, Enum.Material.SmoothPlastic, colour
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.Transparency = clear
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return part
end

-- A drop: water, and the light in it.
local function take(): any
	local drop = table.remove(spare)
	if not drop then
		drop = { water = ball(WATER, 0.2), light = ball(LIGHT, 0) }
	end
	drop.water.Parent, drop.light.Parent = folder, folder
	return drop
end

local function give(drop: any)
	drop.water.Parent, drop.light.Parent = nil, nil
	table.insert(spare, drop)
end

local function set(drop: any, at: Vector3, size: number)
	drop.water.Size, drop.light.Size = Vector3.one * size, Vector3.one * size * 0.36
	drop.water.CFrame = CFrame.new(at)
	drop.light.CFrame = CFrame.new(at + Vector3.new(-0.2, 0.3, 0.2) * size)
end

local function ground(x: number, y: number, z: number): number
	local Land = ctx:Get("Land")
	local height = Land and Land.Height and Land:Height(x, z)
	-- On a roof, in a room, at home on a floor: whatever is far from the open ground stands on something else.
	return if height and math.abs(height - y) < 6 then height else y
end

-- Where it stands and half its width.
local function measure(row: any): (Vector3?, number)
	local thing = row.thing
	if type(thing) == "function" then
		thing = thing()
	end
	if thing == nil then
		return nil, 0
	elseif typeof(thing) == "Vector3" then
		return thing, row.wide or 5
	elseif not thing.Parent then
		return nil, 0
	end
	local frame, size
	if thing:IsA("Model") then
		frame, size = thing:GetBoundingBox()
	else
		frame, size = thing.CFrame, thing.Size
	end
	local at = thing:GetPivot().Position
	return Vector3.new(frame.Position.X, at.Y, frame.Position.Z), row.wide or math.max(size.X, size.Z) / 2
end

local function lay(row: any, at: Vector3, wide: number)
	local rng = Rng.new(Rng.seed(row.kind, math.floor(at.X), math.floor(at.Z)))
	row.at, row.half, row.drops = at, wide, {}
	local size = math.clamp(wide * 0.13, 0.35, 2.6)
	for n = 1, DROPS do
		local a = (n + (rng:Next() - 0.5) * 0.7) / DROPS * 2 * math.pi
		local far = wide * (1.02 + 0.22 * rng:Next()) + size * 0.6
		local x, z = at.X + math.sin(a) * far, at.Z + math.cos(a) * far
		local own = size * (0.6 + 0.7 * rng:Next())
		local drop = take()
		drop.at, drop.size, drop.shift =
			Vector3.new(x, ground(x, at.Y, z) + own * 0.42, z), own, n / DROPS * 7
		set(drop, drop.at, own)
		table.insert(row.drops, drop)
	end
end

local function lift(row: any)
	for _, drop in row.drops or {} do
		give(drop)
	end
	row.drops, row.dry = nil, nil
end

-- It has just been done: up they go.
local function shake(row: any)
	row.dry = clock
	ctx.Stage.Fx:Burst(
		"splash",
		row.at + Vector3.new(0, 0.5, 0),
		{ colour = WATER, size = math.clamp(row.half * 0.3, 0.8, 4) }
	)
	ctx.Stage.Fx:Burst(
		"sparkle",
		row.at + Vector3.new(0, row.half * 0.6, 0),
		{ size = math.clamp(row.half * 0.3, 1, 4) }
	)
	ctx.Stage.Sound:Play("splash", { at = row.at, pitch = 1.5, volume = 0.5 })
end

local function look()
	local Mount = ctx:Get("Mount")
	local me = if Mount and Mount.Place
		then Mount:Place().Position
		else game:GetService("Workspace").CurrentCamera.CFrame.Position
	local near = {}
	for _, row in hung do
		if row.dry then
			continue
		end
		local fresh = Dew:Fresh(row.kind)
		local at, wide = nil, 0
		if fresh then
			at, wide = measure(row)
		end
		local far = if at then ((at - me) * Vector3.new(1, 0, 1)).Magnitude - wide else math.huge
		if
			row.drops
			and not fresh
			and far == math.huge
			and row.at
			and (row.at - me).Magnitude < SEE + row.half
		then
			shake(row)
		elseif
			row.drops and (far > GONE or not at or ((at - row.at) * Vector3.new(1, 0, 1)).Magnitude > 1.5)
		then
			lift(row)
		end
		if at and far < (if row.drops then GONE else SEE) then
			table.insert(near, { row = row, far = far, at = at, wide = wide })
		end
	end
	table.sort(near, function(a, b)
		return a.far < b.far
	end)
	for n = #near, 1, -1 do -- the far ones first: what they give back the near ones take
		if n > MOST and near[n].row.drops then
			lift(near[n].row)
		end
	end
	for n = 1, math.min(MOST, #near) do
		if not near[n].row.drops then
			lay(near[n].row, near[n].at, near[n].wide)
		end
	end
end

function Dew:Drops(thing: any, kind: string, wide: number?): () -> ()
	local row = { thing = thing, kind = kind, wide = wide }
	table.insert(hung, row)
	return function()
		local n = table.find(hung, row)
		if n then
			table.remove(hung, n)
			lift(row)
		end
	end
end

function Dew.Init(context)
	ctx = context
	table.clear(hung)
	folder = Instance.new("Folder")
	folder.Name = "Dew"
	folder.Parent = game:GetService("Workspace")
	ctx.Bin:Add(folder)
	ctx.Bin:Add(function()
		for _, row in hung do
			lift(row)
		end
		table.clear(hung)
		for _, drop in spare do
			drop.water:Destroy()
			drop.light:Destroy()
		end
		table.clear(spare)
	end)
	local wait = 0
	ctx:OnStep(function(real: number)
		if #hung == 0 then
			return
		end
		clock += real * ctx.Stage.Time()
		wait -= real
		if wait <= 0 then
			wait = 0.3
			look()
		end
		for _, row in hung do
			if row.dry then
				local t = (clock - row.dry) / SHOWER
				if t >= 1 then
					lift(row)
					continue
				end
				for n, drop in row.drops do
					local out = (drop.at - row.at) * Vector3.new(1, 0, 1)
					local up = Ease.outCubic(math.min(1, t * 1.15)) * row.half * (0.5 + n % 3 * 0.25)
					set(drop, drop.at + out * 0.35 * t + Vector3.new(0, up, 0), drop.size * (1 - t * t))
				end
			elseif row.drops then
				for _, drop in row.drops do -- by turns each of them winks
					local wink = math.max(0, math.sin(clock * 2.1 + drop.shift)) ^ 12
					drop.light.Size = Vector3.one * drop.size * (0.36 + 0.5 * wink)
				end
			end
		end
	end, { name = "Drops" })
end

return Dew
