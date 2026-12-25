--[[
	Place: she, and what is around her on the square: blanket, cloud, snow, the ice under her that becomes flowers, the hand that gives her a light,
	the hum that rises. Her growing is Grow, what is on her head is Top; both are loaded when they begin.

		local place = Place.new(ctx)
		place:Step(see, now, dt)      place:Fact(fact)      place:Glow()  my hand on her      place:Destroy()
		place.kitten, place.foot
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Bin = require(ReplicatedStorage.Packages.Bin)
local Config = require(ReplicatedStorage.Systems.Warm.Config)
local Fur = require(ReplicatedStorage.Systems.Warm.Fur) :: any
local Ride = require(ReplicatedStorage.Systems.Warm.Ride) :: any
local Kitten = require(script.Parent.Kitten) :: any

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local sin, cos, clamp, max, exp = math.sin, math.cos, math.clamp, math.max, math.exp
local FLOWERS = 22
local PETALS = {
	Color3.fromRGB(255, 150, 190),
	Color3.fromRGB(255, 214, 120),
	Color3.fromRGB(255, 246, 236),
	Color3.fromRGB(196, 160, 255),
}
local GREY, ROSE = Color3.fromRGB(150, 158, 186), Color3.fromRGB(255, 206, 220)
local WORDS = { heart = "Give a light", hand = "Go with her", cloud = "Up to her", stroke = "Stroke her" }
local HAND = 46 -- studs from which the hand appears

local Place = {}
Place.__index = Place

function Place.new(ctx: any): any
	local self = setmetatable({
		ctx = ctx,
		bin = Bin.new(),
		made = false,
		warm = 0,
		pop = 0,
		speed = 0,
		glad = 0,
		hum = 0,
		mew = 4,
		flakes = 0,
		sent = -9,
		strokes = 0,
		ear = 0,
		show = 0,
		clock = 0,
		flowers = {},
	}, Place)
	self:_fingers()
	-- Her head is ground, as long as she is up there.
	local ground, room = self:Ground(), Ride.ROOM
	ctx:Get("Mount"):Frames("warm_head", function(now)
		local see = self.see
		return if see and see.phase == "up" then Ride.head(see, now, ground) else nil
	end, { half = room.half, low = room.low, high = room.high, ground = Ride.back })
	return self
end

local NAMES = Kitten.Names()
for _, name in { "warm/cloud", "warm/frost", "warm/flower" } do
	table.insert(NAMES, name)
end

function Place:Ground(): (number, number) -> number
	local Land = self.ctx:Get("Land")
	return function(x, z)
		return Land:Floor(x, z)
	end
end

function Place:_make()
	if self.made then
		return true
	elseif not self.ctx.World.Kit:Expect(NAMES) then
		return false
	end
	local Kit = self.ctx.World.Kit
	self.made = true
	self.kitten = Kitten.new(self.ctx)
	self.cloud = Kit:Put("warm/cloud", C(), { shadow = false, colour = Color3.new(1, 1, 1) })
	self.frost = Kit:Put("warm/frost", C(), { shadow = false })
	return true
end

-- ─── My hand ────────────────────────────────────────────────────────────────────────

-- What a hand on her does now, as the picture on the button. As long as she can be reached there is one, and every press is answered:
-- "heart" gives a light, "hand" goes with her, "cloud" lifts up who comes late, "stroke" is only for her and for you.
function Place:_may(): string?
	local see, ctx = self.see, self.ctx
	if not see or ctx:Get("Mount"):Busy() or see.phase == "rise" or see.phase == "down" then
		return nil
	elseif see.phase == "call" then
		return if ctx:Now() - self.sent > 6 then "hand" else "stroke"
	elseif see.phase == "up" then -- whoever comes late lays a hand on her paw and is lifted up
		local late = see.since + Config.UP - self.clock > 9
		return if late and not self:_above() and ctx:Now() - self.sent > 2 then "cloud" else nil
	elseif see.phase ~= "cold" and see.phase ~= "soon" then
		return "stroke" -- she sleeps
	elseif ctx:Now() - self.sent < 1.5 or ctx:Now() < (ctx.Store:Get("session.Warm.free") or 0) then
		return "stroke" -- that hand has given already
	elseif see.phase == "soon" and ctx:Get("Big"):Free() < 1 then
		return "stroke" -- she is warm: nobody gets smaller for her now
	end
	return "heart"
end

function Place:_near(): boolean
	local at = self.ctx:Get("Mount"):Place().Position
	local see = self.see
	if see and see.phase == "up" then
		return (V(at.X, 0, at.Z) - V(see.x, 0, see.z)).Magnitude < Config.HANDS - 5
	end
	return see ~= nil and (V(at.X, 0, at.Z) - V(see.x, 0, see.z)).Magnitude < Config.REACH + self:_tall() / 2
end

function Place:_tall(): number
	local seen = self.ctx:Get("Mount"):Seen(self.ctx.Player.UserId)
	return if seen then seen.tall else 2
end

-- The answer to every touch, at once and as large as whoever touches: warmth runs out from the hand, she jumps, an ear turns, she purrs. And
-- round about the buds show themselves that are not open yet: so much is still missing.
function Place:_stroke()
	local Stage, see = self.ctx.Stage, self.see
	local tall = self:_tall()
	local much = max(1, tall / 7)
	local asleep = see.phase == "nap" or see.phase == "sleepy"
	self.strokes += 1
	self.ear, self.show = 1, 4
	self.speed += 1.7
	self.glad = if asleep then 0 else max(self.glad, 1.6)
	Stage.Sound:Play("purr", { at = self.chest, pitch = (if asleep then 0.85 else 1.05) + 0.3 * self.warm })
	if not asleep then
		Stage.Sound:Note(math.floor(self.warm * 11), { volume = 0.5 })
	end
	Stage.Buzz("light")
	if self.clock - (self.burst or 0) < 0.2 then
		return -- a very quick finger: the sound and the jump are enough
	end
	self.burst = self.clock
	local colour = Fur.colour(max(self.warm, 0.42))
	Stage.Fx:Wave(self.foot.Position + V(0, 0.5, 0), { size = 0.5 + 0.09 * tall, colour = colour })
	Stage.Fx:Burst("hearts", self.chest + V(0, 2.5, 0), { size = 0.8 + 0.3 * much })
	if tall > 7 then -- she is hidden behind him: over his head one sees it
		Stage.Fx:Burst("hearts", self.foot.Position + V(0, tall * 1.1, 0), { size = 0.7 * much })
	end
	if asleep then
		Stage.Fx:Burst("zzz", self.chest + V(0, 3, 0), { size = 0.8 + 0.2 * much })
	end
end

-- All her lights are in her own body: she gives of that. She gets one size smaller, and what comes free flies to the kitten.
function Place:_ofMine(): boolean
	local Big, key = self.ctx:Get("Big"), self.ctx:Get("Mount"):Lead()
	local size = key and Big:Size(key) or 0
	return key ~= nil and size > 0 and Big:Wish(key, size - 1) and Big:Free() >= 1
end

function Place:Glow(): boolean
	local ctx = self.ctx
	local may = self:_may()
	if not may or not self:_near() or not self.chest then
		return false
	end
	self:_stroke()
	if may == "stroke" then
		return true
	elseif may == "cloud" then
		self.sent = ctx:Now()
		task.spawn(function()
			ctx.Net:Request("Up", {})
		end)
		return true
	elseif may == "heart" and ctx:Get("Big"):Free() < 1 and not self:_ofMine() then
		ctx:Get("Big"):Lights():Try(ctx.Player.UserId, self.chest, 1) -- it goes there, shakes its head and comes home
		ctx.Stage.Sound:Play("size.no")
		return true
	end
	self.sent = ctx:Now()
	-- at once: the light flies, she looks up; the server only has to say no
	self:_light(ctx.Player.UserId)
	task.spawn(function()
		for _ = 1, 3 do
			local ok, why = ctx.Net:Request("Glow", {})
			if ok or why ~= "light" then
				return
			end
			task.wait(0.3) -- she is still getting smaller there
		end
	end)
	return true
end

function Place:_light(user: number?)
	local ctx = self.ctx
	local from: any = user
	if not user then -- out of a window of the land
		local a = math.random() * 6.283
		local x, z = self.see.x + cos(a) * 95, self.see.z + sin(a) * 95
		from = V(x, self:Ground()(x, z) + 9, z)
	end
	ctx:Get("Big"):Lights():Fly({
		from = from,
		to = function()
			return self.chest
		end,
		count = 1,
		tall = 3,
		each = function()
			self:_took()
		end,
	})
end

-- The light I gave comes home by itself, across the meadow; the glow has stayed with her.
function Place:_home(now: number)
	local back = self.ctx.Store:Get("session.Warm.back")
	if back and back > now then
		self.home = back
	elseif self.home then
		self.home = nil
		self.ctx
			:Get("Big")
			:Lights()
			:Fly({ from = self.chest, to = self.ctx.Player.UserId, count = 1, tall = 3 })
		self.ctx.Stage.Sound:Play("light", { pitch = 1.3, volume = 0.6 })
	end
end

function Place:_took()
	if not self.kitten then
		return
	end
	local Stage, see = self.ctx.Stage, self.see
	self.speed += 2.6
	self.glad = 2.6
	local step = (see and see.glows + see.folk or 0) % 12
	Stage.Sound:Note(step, { volume = 0.7 })
	Stage.Sound:Play("purr", { at = self.chest, pitch = 1 + 0.4 * self.warm })
	Stage.Fx:Burst("hearts", self.chest + V(0, 2.5, 0), { size = 0.9 })
	Stage.Fx:Burst("sparkle", self.chest, { size = 1.2, colour = Color3.fromRGB(255, 220, 130) })
end

-- A finger that slides up on her, a tap, the key that makes larger: all of them are a light.
function Place:_fingers()
	local Big = self.ctx:Get("Big")
	local hold: any = nil
	local function on(input: any): boolean
		local camera = Workspace.CurrentCamera
		if not camera or not self.chest or not self:_near() or not self:_may() then
			return false
		end
		local inset = game:GetService("GuiService"):GetGuiInset()
		local ray = camera:ViewportPointToRay(input.Position.X + inset.X, input.Position.Y + inset.Y)
		local to = self.chest - ray.Origin
		local along = to:Dot(ray.Direction)
		return along > 0 and (to - ray.Direction * along).Magnitude < 3.4
	end
	Big:Fingers("warm", function(input: any, by: number?): boolean
		if input == nil then
			local gives = by == 1
				and self:_near()
				and self:_may() == "heart"
				and self.ctx:Get("Big"):Free() >= 1
			return gives and self:Glow() -- else the key does what it always does: it makes larger
		elseif on(input) then
			hold = { input = input, y = input.Position.Y }
			return true
		end
		return false
	end)
	local function let(input: any)
		if hold and (input == hold.input or input.UserInputType == Enum.UserInputType.MouseButton1) then
			local up = hold.y - input.Position.Y
			hold = nil
			if up > -12 then
				self:Glow()
			end
		end
	end
	self.bin:Add(UserInputService.InputEnded:Connect(let))
	self.bin:Add(function()
		Big:Fingers("warm", nil)
	end)
end

function Place:_offer()
	local Hud = self.ctx:Get("Hud")
	if not Hud then
		return
	end
	local want = if self:_near() then self:_may() else nil
	if want ~= self.offered then
		self.offered = want
		if self.unoffer then
			self.unoffer()
			self.unoffer = nil
		end
		if want then
			self.unoffer = Hud:Offer("warm", {
				icon = want,
				x = self.see.x,
				z = self.see.z,
				up = 7,
				reach = if want == "cloud" then Config.HANDS - 5 else HAND + self:_tall() / 2,
				text = WORDS[want],
				order = 5,
				fn = function()
					self:Glow()
				end,
			})
		end
	end
end

-- ─── Every frame ────────────────────────────────────────────────────────────────────

function Place:Fact(fact: any)
	if fact.what == "glow" then
		if fact.user ~= self.ctx.Player.UserId then
			self:_light(fact.user)
		end
	elseif fact.what == "folk" then
		self:_light(nil)
	elseif fact.what == "caught" and self.top then
		self.top:Caught(fact)
	end
end

function Place:_look(): Vector3?
	-- whoever is nearest: me, when I am near
	local Mount = self.ctx:Get("Mount")
	local mine = Mount:Place()
	if mine and (mine.Position - self.foot.Position).Magnitude < 60 then
		return mine.Position + V(0, self:_tall() * 0.9, 0)
	end
	return nil
end

function Place:_garden(now: number, dt: number)
	local see, warm, Kit = self.see, self.warm, self.ctx.World.Kit
	local ground = self:Ground()
	local small = see.phase ~= "rise" and see.phase ~= "up" and see.phase ~= "down"
	-- ice, as wide as she is cold
	local wide = (1 - clamp(warm / 0.55, 0, 1)) * (if small then 1 else 0)
	self.ice = (self.ice or wide) + (wide - (self.ice or wide)) * (1 - exp(-1.5 * dt))
	local at = V(see.x, ground(see.x, see.z), see.z)
	self:_scale(self.frost, C(at + V(0, 0.04, 0)), 1.95 * max(self.ice, 0.001))
	-- flowers, from her paws outwards
	local want = math.floor(clamp((warm - 0.12) / 0.8, 0, 1) * FLOWERS)
	-- touched, she shows what is missing: the buds that are not open yet, grey and small
	local open = want
	self.show = max(0, self.show - dt)
	if small and self.show > 0 then
		want = FLOWERS
		if see.phase == "soon" and see.call then -- warm, but a giant is about: the ring is a clock, the last bud opens when she gets up
			open = math.max(
				1,
				math.floor(clamp((now - see.since) / max(see.call - see.since, 1), 0, 1) * FLOWERS)
			)
		end
	end
	local seen = 1 + self:_tall() / 16 * clamp(self.show, 0, 1)
	while #self.flowers < want do
		local n = #self.flowers + 1
		local a, r = n * 2.399963 + 0.6, 5.2 + 1.75 * math.sqrt(n)
		local x, z = see.x + cos(a) * r, see.z + sin(a) * r
		local one = Kit:Put("warm/flower", C(), { colour = PETALS[n % #PETALS + 1], shadow = false })
		self.flowers[n] = {
			thing = one,
			n = n,
			petal = PETALS[n % #PETALS + 1],
			at = V(x, ground(x, z), z),
			size = 0,
			turn = a,
		}
	end
	while #self.flowers > want do
		Kit:Drop(table.remove(self.flowers).thing)
	end
	for _, one in self.flowers do
		local bud = one.n > open
		if bud ~= one.bud then
			one.bud = bud
			for _, row in self:_parts(one.thing) do
				row.part.Color = if bud then GREY else one.petal
			end
		end
		if one.size < 0.999 or self.show > 0 or (one.n + math.floor(now * 60)) % 4 == 0 then
			one.size += (1 - one.size) * (1 - exp(-5 * dt))
			local u = one.size * (1 + 0.35 * sin(one.size * math.pi))
			self:_scale(
				one.thing,
				C(one.at) * A(0.12 * sin(now * 1.3 + one.n), one.turn, 0.1 * sin(now * 1.1 + one.n * 2)),
				(1.3 + 0.5 * (one.n % 3)) * u * seen * (if bud then 0.6 else 1) + 0.001
			)
		end
	end
	-- her cloud: grey and heavy, then white, then rose, and at last it is only a wisp and goes
	local left = clamp((1 - warm) / 0.25, 0, 1) * (if small and see.phase ~= "nap" then 1 else 0)
	self.puff = (self.puff or left) + (left - (self.puff or left)) * (1 - exp(-1.2 * dt))
	-- From far away it is a large one high over her: who comes down the road sees that it snows there, on one spot.
	local eye = Workspace.CurrentCamera.CFrame.Position
	local far = clamp(((eye - at).Magnitude - 60) / 130, 0, 1)
	if self:_near() then -- a house that stands before her hides her: her cloud climbs over it
		far = max(far, clamp((self:_tall() - 7) / 20, 0, 1))
	end
	self.high = (self.high or far) + (far - (self.high or far)) * (1 - exp(-3 * dt))
	far = self.high
	local cloud = at + V(sin(now * 0.4) * 0.7, 12.5 + 0.4 * sin(now * 0.9) + 21 * far, cos(now * 0.33) * 0.5)
	self:_scale(
		self.cloud,
		C(cloud) * A(0, see.r + math.pi, 0),
		(1.35 + 3 * far) * max(self.puff, 0.001) * (1 + 0.03 * sin(now * 1.7))
	)
	local colour = GREY:Lerp(ROSE, clamp(warm / 0.6, 0, 1))
	if colour ~= self.cloudColour then
		self.cloudColour = colour
		for _, part in self:_parts(self.cloud) do
			part.part.Color = colour
		end
	end
	self.flakes -= dt
	if small and self.flakes <= 0 and warm < 0.5 then
		self.flakes = 0.5 + warm * 2
		self.ctx.Stage.Fx:Burst("snow", cloud - V(0, 1.6, 0), { size = 1.1 + 2.6 * far, ground = at.Y })
	end
end

function Place:_parts(instance: any): { any }
	self.read = self.read or setmetatable({}, { __mode = "k" })
	local list = self.read[instance]
	if not list then
		list = {}
		local back = instance:GetPivot():Inverse()
		local all = instance:GetDescendants()
		table.insert(all, instance)
		for _, part in all do
			if part:IsA("BasePart") then
				table.insert(list, { part = part, size = part.Size, offset = back * part.CFrame })
			end
		end
		self.read[instance] = list
	end
	return list
end

function Place:_scale(instance: any, frame: CFrame, scale: number)
	for _, row in self:_parts(instance) do
		row.part.Size = row.size * scale
		row.part.CFrame = frame * (row.offset.Rotation + row.offset.Position * scale)
	end
end

function Place:Step(see: any, now: number, dt: number)
	self.see, self.clock = see, now
	local ground = self:Ground()
	local foot = Ride.foot(see, now, ground)
	local size = Ride.size(see, now)
	self.foot, self.size = foot, size
	self.chest = foot * V(0, size * 0.42, size * 0.16)
	if not self:_make() then
		return
	end
	self.warm += (see.warm - self.warm) * (1 - exp(-2.2 * dt))
	self:_offer()
	self:_home(now)

	-- a spring: every light makes her jump a little
	for _ = 1, 2 do
		self.speed += (-self.pop * 170 - self.speed * 8) * math.min(dt, 0.05) / 2
		self.pop = clamp(self.pop + self.speed * math.min(dt, 0.05) / 2, -0.16, 0.22)
	end
	self.glad = max(0, self.glad - dt)
	self.ear = max(0, self.ear - dt / 1.1)
	local phase, t = see.phase, now - see.since
	local mood = if self.glad > 0 then "glad" elseif self.warm < 0.45 then "cold" else "calm"
	local how: any = {
		foot = foot,
		studs = size,
		now = now,
		warm = self.warm,
		mood = mood,
		shiver = clamp(1 - self.warm / 0.42, 0, 1),
		blanket = 1,
		look = self:_look(),
		pop = self.pop,
		ear = self.ear,
	}
	local Land = self.ctx:Get("Land")
	local dark = if Land.Dark then Land:Dark() else 0
	how.shine = Fur.light(self.warm, dark)
	local Sound = self.ctx.Stage.Sound
	if phase == "call" then
		-- She sits up, waves with one paw and mews for everybody.
		local beat = t % 3.2
		how.mood = if beat < 1.1 then "glad" else "proud"
		how.hand, how.held = 1, Ride.soft(t / 0.6)
		how.reach = foot * V(-size * 0.3 - size * 0.08 * sin(now * 7), size * 0.86, size * 0.2)
		how.look = nil
		how.pop = self.pop + 0.05 * sin(math.min(beat, 1.1) / 1.1 * math.pi)
		if self.beat ~= t // 3.2 then
			self.beat = t // 3.2
			Sound:Play("squeak", { at = self.chest, pitch = 1.25 })
			Sound:Note(self.beat % 12, { volume = 0.6 })
			self.ctx.Stage.Fx:Wave(
				foot.Position + V(0, 0.4, 0),
				{ size = 1.6, colour = Color3.fromRGB(255, 220, 130) }
			)
		end
	elseif phase == "rise" or phase == "up" or phase == "down" then
		self.grow = self.grow or require(script.Parent.Grow).new(self.ctx, self)
		self.grow:Kitten(how, see, now, t)
	elseif phase == "nap" or phase == "sleepy" then
		how.mood = if t < 1.6 then "yawn" else "sleep"
	else
		if phase == "soon" and self.show > 0 and self.show < 3 then
			how.look = foot * V(size * 0.5, size * 9, size * 5) -- up there she wants to go
		end
		self.mew -= dt
		if self.mew <= 0 and self.warm < 0.5 then
			self.mew = 7 + 3 * math.random()
			Sound:Play("squeak", { at = self.chest, pitch = 1.45, volume = 0.5 })
		end
	end
	self.kitten:Pose(how)
	self:_garden(now, dt)
	if self.grow then
		self.grow:Step(see, now, dt)
		if phase ~= "rise" and phase ~= "up" and phase ~= "down" then
			self.grow:Destroy()
			self.grow = nil
		end
	end
	-- on her head
	local up = (phase == "up" or phase == "rise" and t > 9 or phase == "down" and t < 5)
	if up and self:_above() then
		self.top = self.top or require(script.Parent.Top).new(self.ctx, self)
		self.top:Step(see, now, dt)
	elseif self.top then
		self.top:Destroy()
		self.top = nil
	end
	-- the hum: higher with every light
	self.hum -= dt
	if self.hum <= 0 and self.warm > 0.08 and size < 10 then
		self.hum = 2.6
		Sound:Play(
			"purr",
			{ at = self.chest, pitch = 0.75 + 0.75 * self.warm, volume = 0.25 + 0.5 * self.warm }
		)
	end
end

function Place:_above(): boolean
	local eye = Workspace.CurrentCamera.CFrame.Position
	return eye.Y > 170 and ((eye - self.foot.Position) * V(1, 0, 1)).Magnitude < 700
end

function Place:Destroy()
	self.ctx:Get("Mount"):Frames("warm_head", nil)
	self.bin:Destroy()
	if self.unoffer then
		self.unoffer()
	end
	for _, key in { "grow", "top" } do
		if self[key] then
			self[key]:Destroy()
			self[key] = nil
		end
	end
	if self.made then
		local Kit = self.ctx.World.Kit
		self.kitten:Destroy()
		local list = { self.cloud, self.frost }
		for _, one in self.flowers do
			table.insert(list, one.thing)
		end
		for _, thing in list do
			for _, row in self:_parts(thing) do
				row.part.Size = row.size
				row.part.Color = if thing == self.cloud then Color3.new(1, 1, 1) else row.part.Color
			end
			Kit:Drop(thing)
		end
		self.made = false
	end
end

return Place
