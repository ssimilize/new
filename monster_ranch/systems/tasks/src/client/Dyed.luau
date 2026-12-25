--[[
	Dyed, client (rules: shared/Dyed): over the place that this sunrise has dyed hangs a small cloud with the three colours of its weather,
	and what falls out of it falls on this one place. It is seen over half the land; whoever stands below has that weather (Land:Over).

		Dyed.Init(ctx, shelf, places)      places = { [task] = place as it lies today }
		Dyed.list() -> { { id, land, x, z, coat } }
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Skies = require(ReplicatedStorage.Content.Skies)
local Rules = require(ReplicatedStorage.Systems.Tasks.Dyed)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local HIGH, SCALE = 46, 0.85 -- studs over the ground, the cloud of clouds is 28 to the side
local SEE, GONE = 640, 700
local COMES = 6 -- seconds until it has grown there
local STOREYS = 3
local WHITE = Color3.new(1, 1, 1)
-- what falls (Stage/Effects); thin: it is one place, and one plays in it
local FALLS: { [string]: any } = {
	thunder = { "rain", 1.2, 0xCFE4FF },
	frost = { "snow", 3, 0xFFFFFF },
	rainbow = { "rain", 0.7, 0xD8F0FF },
	golden = { "fireflies", 3, 0xFFD23F },
	shadow = { "fireflies", 2, 0xB78BFF },
	candy = { "petals", 3, 0xFF8AC8 },
	comet = { "fireflies", 3, 0x7FE0FF },
	aurora = { "fireflies", 3, 0x6BFFC4 },
	ember = { "embers", 2, 0xFF7A3C },
	prism = { "petals", 2, 0xB78BFF },
}

local Dyed = {}

local ctx: any
local shelf: any
local places: { [string]: any }
local list: { any } = {}
local shown: { [string]: any } = {} -- [land] = { id, coat, storeys, host, fx, age }

function Dyed.list(): { any }
	return list
end

local function reckon()
	local day = Rules.sun(shelf.Now())
	table.clear(list)
	for _, land in Lands.List do
		local today = Lands.open(land.id) and Rules.at(land.id, day)
		local place = today and places[today.id]
		if place then
			table.insert(list, { id = place.id, land = land.id, x = place.x, z = place.z, coat = today.coat })
		end
	end
end

local function hide(land: string)
	local one = shown[land]
	shown[land] = nil
	one.fx:Stop()
	one.host:Destroy()
	for _, storey in one.storeys do
		shelf.Kit:Drop(storey)
	end
end

local function show(row: any)
	local base = CF(row.x, shelf.Ground(row.x, row.z) + HIGH, row.z)
	local sky = Skies.ByCoat[row.coat]
	local one: any = { row = row, base = base, storeys = {}, age = 0 }
	local body = if shelf.Kit:Has(row.land .. "/sky_1") then row.land else "toon"
	for n = 1, STOREYS do
		one.storeys[n] = shelf.Kit:Put(`{body}/sky_{n}`, base, {
			colour = if sky then sky.dye[n]:Lerp(WHITE, 0.15) else WHITE,
			shadow = false,
			scale = SCALE,
		})
	end
	local host = Instance.new("Part")
	host.Name, host.Transparency, host.Anchored = "TaskSky", 1, true
	host.CanCollide, host.CanQuery, host.CanTouch, host.CastShadow = false, false, false, false
	host.Size = V(Rules.R * 1.3, HIGH * 0.8, Rules.R * 1.3)
	host.CFrame = base * CF(0, -HIGH * 0.5, 0)
	host.Parent = workspace
	one.host = host
	local fall = FALLS[row.coat]
	one.fx = ctx.Stage.Fx:Loop(fall[1], host, {
		count = fall[2] * (if ctx.Prefs.Motion() then 1 else 0.4),
		colour = Color3.fromRGB(fall[3] // 65536, fall[3] // 256 % 256, fall[3] % 256),
	})
	shown[row.land] = one
end

local function look()
	reckon()
	local at = shelf.Mount:Place().Position
	local near = {}
	for _, row in list do
		local far = math.sqrt((row.x - at.X) ^ 2 + (row.z - at.Z) ^ 2)
		local one = shown[row.land]
		local same = one and one.row.id == row.id and one.row.x == row.x and one.row.coat == row.coat
		if same and far < GONE then
			near[row.land] = true
		elseif not one and far < SEE then
			show(row)
			near[row.land] = true
		end
	end
	for land in shown do
		if not near[land] then
			hide(land)
		end
	end
end

function Dyed.Init(context: any, theirs: any, all: { [string]: any })
	ctx, shelf, places = context, theirs, all
	local Land = ctx:Get("Land")
	if not Land.Over then
		return -- nobody would have the weather it shows
	end
	Land:Over("Tasks", function(x: number, z: number): string?
		return Rules.over(list, x, z)
	end)
	local wait = 0
	ctx:OnStep(function(dt: number)
		wait -= dt
		if wait <= 0 then
			wait = 1
			look()
		end
		for _, one in shown do
			one.age += dt
			local u = math.min(1, one.age / COMES)
			local rise = (1 - (1 - u) ^ 3 - 1) * 14 -- it comes down out of the sky
			local frame = one.base
				* CF(0, 1.6 * math.sin(one.age * 0.5) - rise, 0)
				* TURN(0, 0.25 * math.sin(one.age * 0.13), 0)
			for _, storey in one.storeys do
				storey:PivotTo(frame)
			end
		end
	end, { name = "Dyed" })
	ctx.Bin:Add(function()
		for land in shown do
			hide(land)
		end
	end)
end

return Dyed
