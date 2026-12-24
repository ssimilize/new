--[[
	Bloom: the hearts of a land as something that grows there. In Toon each heart lets one of ten beds on the dog bloom, in Plush it fills
	one of ten cushions, in Jelly it lights one of ten lamps on the lagoon (recipes <land>/bed_1 to bed_10, places Config.BEDS); what is
	not whole yet is <land>/bed_bud, the fuller the bigger. A new piece flies there from the player as a spark of gold, so one sees what
	one did.

	A heart whose silver piece is sewn as well has a ring of silver stars that turns round it.
	Once a week the dog of Toon gets up (Land:Hound): what grows on his back goes with him.

		local bloom = Bloom.new(ctx, parent, land, hearts, silver)
			hearts() -> 0..10 with their fraction      silver(n) -> is the n-th silver piece sewn
		bloom:Step(dt, from)      from = where the player stands
		bloom:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Thing = require(script.Parent.Minute.Thing)

local SEEN = 1500 -- studs from which nobody sees them any more
local SWAY = 420 -- and from which they do not move
local FLIES = 1.5 -- seconds of a spark
local OPENS = 0.8
local BURST = { toon = "petals", plush = "feathers", jelly = "bubbles" }

local Bloom = {}
Bloom.__index = Bloom

function Bloom.new(
	ctx: any,
	parent: Instance,
	land: string,
	hearts: () -> number,
	silver: ((number) -> boolean)?
): any
	local self = setmetatable({
		ctx = ctx,
		parent = parent,
		land = land,
		hearts = hearts,
		silver = silver or function(): boolean
			return false
		end,
		shown = hearts(), -- what stands there now
		beds = {},
		sparks = {},
		time = 0,
	}, Bloom) :: any
	local Land = ctx:Get("Land")
	for n, row in Config.BEDS[land] or {} do
		local function high(x: number, z: number): number
			return Land:Height(row.x + x, row.z + z)
		end
		-- As the ground lies there, but never more than it can grow on.
		local up = Vector3.new(high(-6, 0) - high(6, 0), 24, high(0, -6) - high(0, 6)).Unit
		local middle = Config.HOUND
		local out = if row.yaw
			then Vector3.new(math.sin(row.yaw), 0, math.cos(row.yaw))
			else Vector3.new(row.x - middle.x, 0, row.z - middle.z).Unit
		if row.swims then
			self.beds[n] = {
				at = CFrame.lookAlong(Vector3.new(row.x, 0, row.z), -out),
				row = row,
				n = n,
				open = 0,
			}
			continue
		end
		local right = up:Cross(out).Unit
		self.beds[n] = {
			at = CFrame.fromMatrix(
				Vector3.new(row.x, high(0, 0) - (row.sink or 0.6), row.z),
				right,
				up,
				right:Cross(up)
			),
			n = n,
			open = 0, -- 1 = it blooms
		}
		self.beds[n].lies = self.beds[n].at -- at = where it is now
	end
	return self
end

local function pop(k: number): number
	return 1 + 2.2 * (k - 1) ^ 3 + 1.2 * (k - 1) ^ 2
end

function Bloom:_dress(bed: any, wants: string?)
	if bed.wears == wants then
		return
	end
	if bed.thing then
		bed.thing:Destroy()
		bed.thing = nil
	end
	bed.wears = wants
	if wants then
		bed.thing = Thing.new(self.ctx.World.Kit, wants, self.parent, { shadow = true })
	end
end

-- The ring of stars. Its places are written every frame, so only where one is near enough to see it turn.
function Bloom:_stars(bed: any, at: CFrame, near: boolean)
	local wants = near and bed.open >= 1 and self.silver(bed.n)
	if not wants then
		if bed.stars then
			bed.stars:Destroy()
			bed.stars = nil
		end
		return
	end
	bed.stars = bed.stars or Thing.new(self.ctx.World.Kit, self.land .. "/bed_silver", self.parent)
	local time = self.time + bed.n
	bed.stars:At(
		at * CFrame.new(0, 14 + math.sin(time * 0.9), 0) * CFrame.Angles(0.14, time * 0.5, 0),
		if bed.n == 10 then 1.4 else 1
	)
end

function Bloom:_burst(bed: any)
	local Fx, Sound = self.ctx.Stage.Fx, self.ctx.Stage.Sound
	local top = (bed.at * CFrame.new(0, 14, 0)).Position
	Fx:Burst(BURST[self.land] or "petals", top, { size = 7 })
	Fx:Burst("hearts", top, { size = 5 })
	Fx:Burst("sparkle", top, { size = 6 })
	Sound:Play("chain", { n = bed.n, at = top })
	Sound:Play("grow", { at = top })
end

function Bloom:_spark(from: Vector3, bed: any)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.one * 1.6
	part.Material = Enum.Material.Neon
	part.Color = Color3.fromRGB(255, 210, 63)
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.CastShadow = false
	part.Position = from
	part.Parent = self.parent
	table.insert(self.sparks, {
		part = part,
		from = from,
		to = (bed.at * CFrame.new(0, 8, 0)).Position,
		k = 0,
		bed = bed,
		trail = self.ctx.Stage.Fx:Trail(part, { width = 1.4, life = 0.7, colour = part.Color, glow = 1 }),
	})
end

function Bloom:_fly(dt: number)
	for i = #self.sparks, 1, -1 do
		local spark = self.sparks[i]
		spark.k = math.min(1, spark.k + dt / FLIES)
		local k = spark.k * spark.k * (3 - 2 * spark.k)
		local high = math.clamp((spark.to - spark.from).Magnitude * 0.3, 20, 110)
		spark.part.Position = spark.from:Lerp(spark.to, k) + Vector3.new(0, 4 * k * (1 - k) * high, 0)
		if spark.k >= 1 then
			spark.trail:Stop()
			spark.part:Destroy()
			table.remove(self.sparks, i)
			self.shown = math.max(self.shown, spark.hearts)
			spark.bed.nod = 1
			self.ctx.Stage.Fx:Burst("sparkle", spark.to, { size = 4 })
		end
	end
end

-- true: the dog moves under them, or has just lain down.
function Bloom:_ride(): boolean
	local Land = self.land == "toon" and self.ctx:Get("Land")
	local back = if Land and Land.Hound then Land:Hound() else CFrame.identity
	if back == (self.back or CFrame.identity) then
		return false
	end
	self.back = back
	for _, bed in self.beds do
		bed.at = back * bed.lies
	end
	return true
end

function Bloom:Step(dt: number, from: Vector3?)
	self.time += dt
	local rides = self:_ride()
	local hearts = self.hearts()
	local due = self.shown
	for _, spark in self.sparks do
		due = math.max(due, spark.hearts)
	end
	if hearts > due + 1e-3 then
		local bed = self.beds[math.clamp(math.ceil(hearts - 1e-3), 1, #self.beds)]
		if bed and from then
			self:_spark(from + Vector3.new(0, 4, 0), bed)
			self.sparks[#self.sparks].hearts = hearts
		else
			self.shown = hearts
		end
	elseif hearts < self.shown then
		self.shown = hearts -- another save
	end
	self:_fly(dt)

	local camera = Workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	for n, bed in self.beds do
		local far = (eye - bed.at.Position).Magnitude
		if far > SEEN then
			self:_dress(bed, nil)
			self:_stars(bed, bed.at, false)
			continue
		end
		local full = math.clamp(self.shown - (n - 1), 0, 1)
		local blooms = full > 1 - 1e-3
		if blooms and bed.wears == self.land .. "/bed_bud" then
			self:_burst(bed)
			bed.open = 0
		elseif blooms and not bed.wears then
			bed.open = 1
		end
		self:_dress(bed, self.land .. (if blooms then "/bed_" .. n else "/bed_bud"))
		local still = bed.open >= 1 and not bed.nod
		bed.open = if blooms then math.min(1, bed.open + dt / OPENS) else 0
		bed.nod = if bed.nod and bed.nod > dt then bed.nod - dt else nil
		local size = if blooms then math.max(0.05, pop(bed.open)) else 0.5 + 0.45 * full
		local squash = if bed.nod then 0.12 * math.sin(bed.nod * 20) * bed.nod else 0
		if bed.stars or far < SWAY then
			self:_stars(bed, bed.at, far < SWAY)
		end
		if far < SWAY or rides or not still or not bed.stood then
			bed.stood = true
			local wind = math.rad(1.6) * math.sin(self.time * 1.3 + n * 1.7)
			local at = bed.at
			if bed.row then -- it swims: up and down, and with the tide
				local water = self.ctx:Get("Land"):Water(bed.row.x, bed.row.z)
				at += Vector3.new(0, water + 0.5 * math.sin(self.time * 1.1 + n * 2.3), 0)
				wind *= 2
			end
			bed.thing:At(
				at * CFrame.Angles(wind, 0, wind * 0.6),
				size,
				if squash ~= 0 then Vector3.new(1 - squash, 1 + squash, 1 - squash) else nil
			)
		end
	end
end

function Bloom:Destroy()
	for _, spark in self.sparks do
		spark.trail:Stop()
		spark.part:Destroy()
	end
	table.clear(self.sparks)
	for _, bed in self.beds do
		self:_dress(bed, nil)
		self:_stars(bed, bed.at, false)
	end
end

return Bloom
