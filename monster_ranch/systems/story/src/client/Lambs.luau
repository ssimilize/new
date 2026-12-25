--[[
	Lambs: twelve sheep as small as snowflakes, and how the whole land falls asleep over counting them (server/Fluff, lands/fluff.md 6).
	They sit in the fur of the cat, three and three. Only a kitten hears them bleat; when the cat breathes out the fur opens and one sees
	them, when she breathes in it closes. Then somebody has to roll over in his sleep, and at last they jump the fence, one on every beat.

		local lambs = Lambs.new(ctx, parent, Story, spark)       spark = the light on her shoulder (client/Spark)
		lambs:Step(dt, feet, tall, hour)
		lambs:Count(first)           over the fence they go; first = with the lights, and afterwards everybody sleeps
		lambs:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Hands = require(script.Parent.Hands)
local Thing = require(script.Parent.Minute.Thing)

local C = Config.FLUFF
local V = Vector3.new
local LAND, SEEN = "fluff", 760
local TAU = 2 * math.pi
local SMALL, LARGE = 0.26, 1.75 -- of the recipe: a snowflake, and a sheep as they stand about here
local SHEEP = "fluff/decor_sheep"
local EVENING = 19
local JUMP = 0.9 -- seconds in the air over the fence
local ORDER = { "ruff", "back", "hip", "tail" }

local Lambs = {}
Lambs.__index = Lambs

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Lambs.new(ctx: any, parent: Instance, Story: any, spark: any): any
	return setmetatable({
		ctx = ctx,
		parent = parent,
		Story = Story,
		spark = spark,
		hands = Hands.new(ctx),
		things = {},
		floors = {},
		time = 0,
		carries = nil, -- which three are on her back: session.Story.lambs
		count = nil, -- { t, first }
	}, Lambs)
end

function Lambs:_put(name: string, recipe: string): any
	local thing = self.things[name]
	if not thing then
		thing = Thing.new(self.ctx.World.Kit, recipe, self.parent, { shadow = true })
		self.things[name] = thing
	end
	return thing
end

function Lambs:_drop(name: string)
	if self.things[name] then
		self.things[name]:Destroy()
		self.things[name] = nil
	end
end

-- Where feet stand at a place: on the cat, not under her. Asked again until she is there.
function Lambs:_floor(id: string): Vector3
	local known = self.floors[id]
	if known and self.time < known.till then
		return known.at
	end
	local at = C.PLACES[id]
	local Land, Mount = self.ctx:Get("Land"), self.ctx:Get("Mount")
	local y = Land:Height(at.x, at.z)
	local solids = Mount and Mount:Solids()
	local top = solids and solids:Floor(at.x, at.z, y + 400, 2)
	local row = { at = V(at.x, math.max(y, top or y), at.z), till = self.time + 3 }
	self.floors[id] = row
	return row.at
end

-- 0 = breathed in, the fur is shut; 1 = out, it lies open.
function Lambs:_open(): number
	return 0.5 - 0.5 * math.cos(self.time / C.BREATH * TAU)
end

local function seat(n: number): (number, number) -- the n-th of twelve in the pen
	local a = n / 12 * TAU
	local r = if n % 2 == 0 then 8 else 14
	return math.cos(a) * r, math.sin(a) * r
end

function Lambs:_grazes(n: number): Vector3 -- and where it stands after the fence
	local fence, pen = C.PLACES.fence, C.PLACES.pen
	local way = V(fence.x - pen.x, 0, fence.z - pen.z).Unit
	local side = V(-way.Z, 0, way.X)
	local at = V(fence.x, 0, fence.z) + way * (24 + 11 * (n % 4)) + side * (((n * 5) % 12 - 5.5) * 5)
	return V(at.X, self.ctx:Get("Land"):Height(at.X, at.Z), at.Z)
end

-- ─── In the fur, on her back, in the pen ─────────────────────────────────────────────

function Lambs:_three(spot: string, feet: Vector3?, tall: number, near: boolean)
	local first = C.SPOTS[spot] * 3 - 3
	local open, t = self:_open(), self.time
	for i = 1, 3 do
		local n = first + i
		local lamb = self:_put("lamb" .. n, SHEEP)
		if self.carries == spot and feet then
			local hop = math.abs(math.sin(t * 6 + i * 1.3)) * 0.15 * tall * 0.3
			lamb:At(
				CFrame.new(feet + V(0, tall * 0.94 + hop, 0))
					* CFrame.Angles(0, i / 3 * TAU + 0.4 * math.sin(t + i), 0)
					* CFrame.new(0, 0, 0.35 + tall * 0.05),
				SMALL
			)
		else
			local a = i / 3 * TAU + first
			local floor = self:_floor(spot)
			lamb:At(
				CFrame.new(floor + V(math.cos(a) * 3.2, -2 + 2.6 * open, math.sin(a) * 3.2))
					* CFrame.Angles(0, a * 2 + 0.3 * math.sin(t * 2 + i), 0),
				SMALL
			)
		end
	end
	if near and self.carries ~= spot and open > 0.5 and not self.opened then
		local at = self:_floor(spot)
		local Mount = self.ctx:Get("Mount")
		local ears = if Mount and Mount:Size() == 0 then 1 else 0.2 -- the larger one is the less one hears of them
		self.ctx.Stage.Sound:Play("honk", { at = at, pitch = 2.7, volume = 0.5 * ears })
		self.ctx.Stage.Fx:Burst("feathers", at + V(0, 1, 0), { size = 0.7 })
	end
end

function Lambs:_penned(spot: string, scale: number)
	local pen, Land = C.PLACES.pen, self.ctx:Get("Land")
	for i = 1, 3 do
		local n = C.SPOTS[spot] * 3 - 3 + i
		local x, z = seat(n)
		x, z = pen.x + x, pen.z + z
		self:_put("lamb" .. n, SHEEP):At(
			CFrame.new(x, Land:Height(x, z) + math.abs(math.sin(self.time * 3 + n)) * 0.25, z)
				* CFrame.Angles(0, n * 2.4 + 0.4 * math.sin(self.time * 0.6 + n), 0),
			scale
		)
	end
end

-- ─── Who sleeps on the bag ───────────────────────────────────────────────────────────

function Lambs:_sleeper(step: number, dt: number)
	local at, t = self:_floor("bag"), self.time
	local breath = math.sin(t * TAU / C.BREATH * 2)
	local full = if step >= 3 then 0.35 else 1
	self:_put("sack", "folk/sack"):At(CFrame.new(at) * CFrame.Angles(0, 0.6, 0), 1.5, V(1, full, 1))
	-- With one breath he rolls down on the side where it is softer.
	self.rolled = math.clamp(
		(self.rolled or (if step >= 2 then 1 else 0)) + (if step >= 2 then dt / 1.4 else -dt),
		0,
		1
	)
	local k = smooth(self.rolled)
	local lies = CFrame.new(at + V(13 * k, 8.4 * (1 - k) + 2.2 * k + 0.25 * breath, 3 * k))
		* CFrame.Angles(0, 0.9, 0)
		* CFrame.Angles(math.rad(-84), k * TAU, 0)
	self:_put("man", "folk/nib"):At(lies, 1, V(1 + 0.03 * breath, 1, 1 + 0.05 * breath))
	self:_put("man_head", "folk/nib_head")
		:At(lies * CFrame.new(0, 3.1, 0) * CFrame.Angles(0.1 * breath, 0, 0.2), 1)
	if t > (self.snores or 0) then
		self.snores = t + C.BREATH / 2
		local from = lies.Position + V(0, 4, 0)
		self.ctx.Stage.Fx:Burst("zzz", from, { size = 1.4 })
		self.ctx.Stage.Sound:Play("snore", { at = from, pitch = 1.1 })
	end
end

-- The Big of twelve sheep around her: a small sky.
function Lambs:_lights(feet: Vector3, tall: number, gone: number)
	for n = 1, 12 do
		if n <= gone then
			self:_drop("light" .. n)
		else
			local a = n / 12 * TAU + self.time * 0.8
			local r = 3 + tall * 0.7
			self:_put("light" .. n, "toon/most_drop"):At(
				CFrame.new(
					feet
						+ V(
							math.cos(a) * r,
							tall * 0.7 + 1.5 + math.sin(self.time * 2 + n * 1.7) * 0.8,
							math.sin(a) * r
						)
				),
				0.34
			)
		end
	end
end

-- ─── Counted ─────────────────────────────────────────────────────────────────────────

function Lambs:Count(first: boolean)
	if not self.count then
		self.count = { t = -0.6, first = first, over = 0 }
	end
end

function Lambs:_counts(dt: number, feet: Vector3?, tall: number)
	local count, Stage, Land = self.count, self.ctx.Stage, self.ctx:Get("Land")
	count.t += dt
	local pen, fence = C.PLACES.pen, C.PLACES.fence
	local rail = V(fence.x, Land:Height(fence.x, fence.z) + 13, fence.z)
	for n = 1, 12 do
		local t = count.t - (n - 1) * C.COUNT
		local lamb = self:_put("lamb" .. n, SHEEP)
		local x, z = seat(n)
		local from = V(pen.x + x, Land:Height(pen.x + x, pen.z + z), pen.z + z)
		local scale = if count.first then SMALL + (LARGE - SMALL) * smooth(t / 0.18 + 1) else LARGE
		if t < 0 then
			lamb:At(CFrame.new(from) * CFrame.Angles(0, n * 2.4, 0), scale)
		else
			local to = self:_grazes(n)
			local k = math.min(1, t / JUMP)
			-- A bow through the point over the rail.
			local at = from:Lerp(rail, k):Lerp(rail:Lerp(to, k), k) + V(0, math.sin(k * math.pi) * 12, 0)
			local way = to - from
			lamb:At(
				CFrame.lookAlong(at, -V(way.X, 0, way.Z).Unit)
					* CFrame.Angles(math.rad(30 * math.cos(k * math.pi)) * (1 - k), 0, 0),
				scale
			)
		end
		if t >= 0 and count.over < n then
			count.over = n
			Stage.Sound:Play("bell", {
				at = rail,
				pitch = 0.6 * 2 ^ (({ 0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 28 })[n] / 12),
				volume = 0.7,
			})
			Stage.Fx:Burst(if count.first then "stars" else "feathers", from + V(0, 3, 0), { size = 1.6 })
		end
	end
	if count.first and feet then
		self:_lights(feet, tall, count.over)
	end
	local over = 12 * C.COUNT + JUMP
	if count.t >= over and count.first and not self.night then
		-- The twelfth. The whole land yawns.
		self.night = Stage.Light:Push("dark", nil, 2.5)
		local cat = C.PLACES.back
		Stage.Sound:Play("yawn", { at = V(cat.x, 60, cat.z), pitch = 0.5 })
		if feet then
			Stage.Fx:Burst("zzz", feet + V(0, tall + 2, 0), { size = 2 })
		end
	end
	if count.t >= over + (if count.first then C.SLEEP else 0) then
		if self.night then
			self.night:Release(4)
			self.night = nil
			self.spark:Glow()
			Stage.Sound:Play("ready", {})
		end
		self.count = nil
	end
end

-- ─── What is asked ───────────────────────────────────────────────────────────────────

function Lambs:_prompts(step: number, done: any)
	local open = self:_open() > 0.35
	local function ask(
		id: string,
		on: boolean,
		place: string,
		icon: string,
		size: number?,
		after: ((boolean) -> ())?
	)
		local at = C.PLACES[place]
		self.hands:Offer("fluff_" .. id, on and self.count == nil, function()
			return {
				icon = icon,
				x = at.x,
				z = at.z,
				up = self:_floor(place).Y - self.ctx:Get("Land"):Height(at.x, at.z) + 5,
				reach = at.r - 2,
				order = 3,
				fn = function()
					self.hands:Do(id, size, after)
				end,
			}
		end)
	end
	for _, spot in ORDER do
		ask(spot, step == 0 and not done[spot] and not self.carries and open, spot, "hand", 0, function(ok)
			if ok then
				self.ctx.Stage.Sound:Play("giggle", { at = self:_floor(spot), pitch = 1.6 })
			end
		end)
	end
	ask("pen", step == 0 and self.carries ~= nil, "pen", "home", nil, function(ok)
		if ok then
			self.ctx.Stage.Sound:Play("cheer", { volume = 0.5 })
		end
	end)
	ask("pillow", step == 1, "bag", "moon", 2)
	ask("bag", step == 2, "bag", "hand", 0)
	ask("count", step == 3, "pen", "note", nil)
end

function Lambs:_clear()
	for name in table.clone(self.things) do
		self:_drop(name)
	end
	table.clear(self.floors)
	self.hands:Clear()
	self.carries, self.rolled, self.step = nil, nil, nil
	if self.night then
		self.night:Release(1)
		self.night = nil
	end
	self.count = nil
end

function Lambs:Step(dt: number, feet: Vector3?, tall: number, hour: number)
	self.time += dt
	local fence = C.PLACES.fence
	local eye = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position or Vector3.zero
	local near = V(eye.X - fence.x, 0, eye.Z - fence.z).Magnitude < SEEN and self.Story:Did("friend")
	if not near then
		if self.near then
			self:_clear()
		end
		self.near = false
		return
	end
	self.near = true
	self.carries = self.ctx.Store:Get("session.Story.lambs")
	local land = self.Story:Land(LAND)
	local step, done = land.step, land.done or {}
	if self.step and self.step < 4 and step >= 4 then
		self:Count(true)
	end
	self.step = step
	if step >= 4 and self.hour and self.hour < EVENING and hour >= EVENING then
		self:Count(false) -- every evening, and everybody counts aloud
	end
	self.hour = hour
	if self.count then
		self:_counts(dt, feet, tall)
	elseif step >= 4 then
		for n = 1, 12 do
			local at = self:_grazes(n)
			self:_put("lamb" .. n, SHEEP)
				:At(CFrame.new(at) * CFrame.Angles(0.06 * math.sin(self.time + n), n * 2.1, 0), LARGE)
		end
	else
		for _, spot in ORDER do
			if done[spot] then
				self:_penned(spot, SMALL)
			else
				self:_three(spot, feet, tall, true)
			end
		end
		if step == 3 and feet then
			self:_lights(feet, tall, 0)
		end
	end
	if step ~= 3 and not self.count and self.things.light1 then
		for n = 1, 12 do
			self:_drop("light" .. n)
		end
	end
	self.opened = self:_open() > 0.5
	self:_sleeper(step, dt)
	self:_prompts(step, done)
end

function Lambs:Destroy()
	self:_clear()
end

return Lambs
