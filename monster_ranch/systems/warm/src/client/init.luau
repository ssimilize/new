--[[
	Warm, client: the small cold kitten on the square. Only what one sees from afar is here: her pin, her little cloud, the star that stands over a
	land for a day. Everything else (Place) is loaded when somebody comes near, or when she is as large as a hill.

	API
	  Warm:Now() -> see | nil      Warm:Place() -> place | nil      scenes and specs
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Warm.Config)

local Warm =
	{ Name = "Warm", Dependencies = { "Big", "Land", "Mount" }, OptionalDependencies = { "Hud", "Folk" } }

local NEAR, FAR, KEEP = 500, 700, 60 -- studs, studs, seconds
local GREAT = { call = true, rise = true, up = true, down = true }
local SEEN = 3400 -- studs from which one sees her when she is larger than the clouds

local ctx: any
local place: any = nil
local gone = 0
local mark: any, marked = nil, nil
local sign: any = nil
local star: any = nil

function Warm:Now(): any
	return ctx.Store:Get("global.Warm.now") or nil
end

function Warm:Place(): any
	return place
end

local function drop(thing: any): nil
	if thing then
		for _, one in thing do
			ctx.World.Kit:Drop(one)
		end
	end
	return nil
end

-- A star with as many points as hands have warmed her.
local function shine(now: number)
	local row = ctx.Store:Get("global.Warm.star")
	if star and (not row or star.till ~= row.till) then
		star.list = drop(star.list)
		star = nil
	end
	if not row or now >= row.till then
		return
	end
	local Kit = ctx.World.Kit
	if not star then
		if not Kit:Expect({ "warm/ray", "warm/core" }) then
			return
		end
		star = { till = row.till, n = math.clamp(row.points, 1, 24), list = {} }
		for i = 0, star.n do
			star.list[i + 1] = Kit:Put(
				if i == 0 then "warm/core" else "warm/ray",
				CFrame.identity,
				{ scale = 5, shadow = false }
			)
		end
	end
	local at = Vector3.new(row.x, 620, row.z)
	local eye = workspace.CurrentCamera.CFrame.Position
	local face = CFrame.lookAt(at, Vector3.new(eye.X, at.Y - 60, eye.Z) + Vector3.new(0, 0, 0.1))
	for i, one in star.list do
		if i == 1 then
			one:PivotTo(face)
		else
			one:PivotTo(face * CFrame.Angles(0, 0, (i - 1) / star.n * 2 * math.pi + now * 0.05))
		end
	end
end

local function step(dt: number)
	local see, now = Warm:Now(), ctx:Now()
	shine(now)
	local eye = workspace.CurrentCamera.CFrame.Position
	local far = if see then ((eye - Vector3.new(see.x, eye.Y, see.z)) :: Vector3).Magnitude else math.huge
	-- the pin
	local shown = see and see.phase ~= "nap" and see.phase ~= "sleepy" and see.at .. see.phase or nil
	if marked ~= shown then
		marked = shown
		if mark then
			mark()
			mark = nil
		end
		local Hud = ctx:Get("Hud")
		if shown and Hud then
			mark = Hud:Mark("warm", {
				icon = if GREAT[see.phase] then "star" else "heart",
				x = see.x,
				z = see.z,
				up = if see.phase == "up" then 120 else 13,
				till = see.till + Config.UP,
				order = if see.phase == "call" then 6 else 3,
				when = "now",
			})
		end
	end
	-- the rest of her
	if see and (far < NEAR or GREAT[see.phase] and far < SEEN) then
		if not place then
			place = require(script.Place).new(ctx)
		end
		gone = 0
	elseif place and (not see or far > FAR and not GREAT[see.phase]) then
		gone += dt
		if gone > KEEP or not see then
			place:Destroy()
			place = nil
		end
	end
	if place and see then
		sign = drop(sign)
		place:Step(see, now, dt)
	elseif see and far < 1500 then
		if not sign and ctx.World.Kit:Expect({ "warm/cloud" }) then
			sign = { ctx.World.Kit:Put("warm/cloud", CFrame.identity, { scale = 4.35, shadow = false }) }
		end
		if sign then
			local y = math.max(ctx:Get("Land"):Height(see.x, see.z), 0) + 33.5 + 0.5 * math.sin(now)
			sign[1]:PivotTo(CFrame.new(see.x, y, see.z) * CFrame.Angles(0, see.r + math.pi, 0))
		end
	else
		sign = drop(sign)
	end
end

function Warm.Init(context)
	ctx = context
	ctx.Net:On("Fact", function(fact)
		if place then
			place:Fact(fact)
		end
	end)
	ctx.Net:On("Thanks", function(said)
		if said.why == "trip" then
			ctx.UI.Toast({ Text = "Thank you for your light.", Icon = "star" })
		end
	end)
end

function Warm.Start()
	ctx.Store:WhenReady(function()
		ctx:OnStep(step, { name = "Warm" })
		ctx.Bin:Add(function()
			if place then
				place:Destroy()
				place = nil
			end
			sign = drop(sign)
			if star then
				star.list = drop(star.list)
				star = nil
			end
		end)
	end)
end

return Warm
