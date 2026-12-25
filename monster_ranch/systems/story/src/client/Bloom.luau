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
		bloom.cord                0 to 1: how far the ten threads have grown out of the beds to the middle, where the cord of the land hangs
		                          (Hills.Cords; hills draws them, here run the lights at their tips). 0 until the tenth bed blooms, then
		                          three seconds; whoever stands near sees it happen
		bloom:Top() -> Vector3 | nil                  over the place where the cord hangs
		bloom:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Hearts = require(ReplicatedStorage.Content.Hearts)
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Thing = require(script.Parent.Minute.Thing)

local SEEN = 1500 -- studs from which nobody sees them any more
local SWAY = 420 -- and from which they do not move
local NEAR, TURNS = 90, 3 -- beyond so many studs a bed is moved only in every third frame, and never all in the same one
local FLIES = 1.5 -- seconds of a spark
local OPENS = 0.8
local GROWS = 3 -- seconds of the threads
local WATCH = 520 -- studs from the middle: from there on she looks up at it
local KNOT, SAG = 8, 0.09 -- how a thread of hills begins over its bed and hangs through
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
		tips = {},
		time = 0,
		frame = 0,
	}, Bloom) :: any
	self.cord = if self.shown >= Hearts.ENOUGH then 1 else 0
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

-- Where the cord hangs, and the height at which its ten threads meet; nil = this land has none.
function Bloom:Top(): Vector3?
	if self.top then
		return self.top
	end
	local Hills = ReplicatedStorage.Systems:FindFirstChild("Hills")
	local Cords = Hills and Hills:FindFirstChild("Cords")
	local row = Cords and (require(Cords) :: any).ById[self.land]
	local Land = self.ctx:Get("Land")
	if row and Land then
		local floor = math.max(Land:Height(row.x, row.z), Land:Water(row.x, row.z))
		self.top = Vector3.new(row.x, floor + (require(Cords) :: any).TOP, row.z)
	end
	return self.top
end

-- The tenth bed stands open: a light climbs out of each of them, and where the ten meet the cord comes down.
function Bloom:_grow(dt: number, from: Vector3?)
	local tenth = self.beds[#self.beds]
	if self.shown < Hearts.ENOUGH then
		self.cord = 0
		return
	elseif self.cord >= 1 or tenth.open < 1 and (tenth.wears or #self.sparks > 0) then
		return
	end
	local top = self:Top()
	if not top then
		self.cord = 1
		return
	end
	local Stage = self.ctx.Stage
	if #self.tips == 0 then
		for n, bed in self.beds do
			local part = Instance.new("Part")
			part.Shape, part.Size = Enum.PartType.Ball, Vector3.one * 2.4
			part.Material, part.Color = Enum.Material.Neon, Color3.fromHSV((n - 1) / #self.beds, 0.55, 1)
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
			part.CastShadow = false
			part.Position = bed.at.Position
			part.Parent = self.parent
			self.tips[n] = {
				part = part,
				trail = Stage.Fx:Trail(part, { width = 2, life = 0.9, colour = part.Color, glow = 1 }),
			}
		end
		Stage.Sound:Play("grow", { at = from or top })
		if from and (from - top).Magnitude < WATCH then
			local way = (from - top) * Vector3.new(1, 0, 1)
			local side = if way.Magnitude > 1 then way.Unit else Vector3.zAxis
			-- From behind her, a little higher; close under it she would only see its foot.
			local eye = Vector3.new(top.X, 0, top.Z) + side * math.max(way.Magnitude + 26, 190)
			eye += Vector3.new(0, from.Y + 24, 0)
			self.camera = Stage.Camera:Take({
				name = "Cord",
				priority = 20,
				blend = 0.7,
				fov = 62,
				subject = function()
					return top, 12, nil
				end,
				step = function()
					local climbs = 0.35 + 0.45 * self.cord
					return Stage.Camera.look(eye, Vector3.new(top.X, eye.Y + (top.Y - eye.Y) * climbs, top.Z)),
						62
				end,
			})
		end
	end
	self.cord = math.min(1, self.cord + dt / GROWS)
	local k = self.cord * self.cord * (3 - 2 * self.cord)
	for n, tip in self.tips do
		local start = self.beds[n].at.Position + Vector3.new(0, KNOT, 0)
		local hangs = SAG * (top - start).Magnitude * 4 * k * (1 - k)
		tip.part.Position = start:Lerp(top, k) - Vector3.new(0, hangs, 0)
	end
	if self.cord >= 1 then
		Stage.Fx:Burst("stars", top, { size = 9 })
		Stage.Fx:Burst("sparkle", top, { size = 8 })
		Stage.Sound:Play("chain", { n = 10, at = top })
		self:_clear(1.1)
	end
end

function Bloom:_clear(seconds: number)
	for _, tip in self.tips do
		tip.trail:Stop()
		tip.part:Destroy()
	end
	table.clear(self.tips)
	if self.camera then
		self.camera:Release(seconds)
		self.camera = nil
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
	self.frame += 1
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
	self:_grow(dt, from)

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
		-- A sway of two degrees in twenty pictures a second looks as in sixty.
		local turn = far < NEAR or (self.frame + n) % TURNS == 0
		if turn and (bed.stars or far < SWAY) then
			self:_stars(bed, bed.at, far < SWAY)
		end
		if turn and far < SWAY or rides or not still or not bed.stood then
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
	self:_clear(0)
	for _, bed in self.beds do
		self:_dress(bed, nil)
		self:_stars(bed, bed.at, false)
	end
end

return Bloom
