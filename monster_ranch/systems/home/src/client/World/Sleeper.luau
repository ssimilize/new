--[[
	Sleeper: Umble, the giant the ranch lies on, while he sleeps round it: his body and his faces are walk's (client/Giant), when he wakes and
	who strokes him is said here. Place holds one for each ranch at rest.

		local one = Sleeper.new(ctx, yard, edge)
		one:Step(dt, edge, gap, at)       gap = studs from the lens to the middle of the ranch; at = her feet
		one:Show(face, seconds, soft?)    a face of walk/shared/Umble. soft = only if he does not make one already
		one.At                            the eye beside the gate, front +z, 22 studs across (Sleeper.WIDE times the one of before)
		one.Head, one.Nose                the frame of his head; the tip of his nose
		one:Near(at) -> boolean           she stands against his face: a step from his walls
		one:Stroke()                      he hums, the lawn heaves, hearts as large as she is, and the eye goes back until his whole face is seen
		one.secret                        her first evening: nobody knows yet what lies there. He sleeps on whatever one does
		one:Lamps(lit, most)              the string over his brow: as many burn as the home has lights
		one:Destroy()
		Sleeper.sign(edge) -> spot        where the sign of the next step stands: on the way to the gate, his face across from it
		Sleeper.lamp(index, most)         in the frame of his head
	Far away he is two plain things, looked at twice a second.
	His walls (shared/Rest) are there for whoever is near, by the lens or by her feet. As soon as the lens is in him all of him is glass, as a
	sleeping Hill is for mount: his outline is a black sky from within.
]]

local replicated = game:GetService("ReplicatedStorage")
local Rest = require(replicated.Systems.Home.Rest)
local Stack = require(replicated.Systems.Home.Stack)
local See = require(replicated.Systems.Mount.Config)
local Pose = require(replicated.Systems.Walk.Pose)
local Umble = require(replicated.Systems.Walk.Umble)

local Sleeper = {}
Sleeper.__index = Sleeper
Sleeper.WIDE = 5

local V = Vector3.new
local NEAR = 185 -- studs: from further away nothing of him moves (Giant takes his plain things at 170)
local SOON = 330 -- his pieces are made before one is there
local LAZY = 0.5
local PEER, HOLD = 0.1, 0.4 -- seconds between two looks whether the lens is in him; so long he stays glass after that
local AIR = 2.5 -- studs round him: his fur and his outline are a little outside of his walls
local ANSWER = 2.3 -- seconds: so long one sees his face when he is stroked
local HEAVE = 1.3 -- studs his head goes up with the hum
local AWAY = 6 -- studs: whoever walks on has her own eye back at once
local STROKE = 17 -- studs from the ground under his nose
local STAR = 0.007 -- a lamp is never smaller than this share of the way to it
local LAMP = 2.4
local FACE = { x = 46, back = -24, front = 69 } -- in the frame of his head: his walls (Mount, 34 to each side, 54 ahead) hold her some ten studs off
local LIT, UNLIT = Color3.fromRGB(255, 226, 160), Color3.fromRGB(74, 66, 92)

function Sleeper.sign(edge: number): any
	return { x = 9.5, z = edge + 42, turn = 0 }
end

-- From ear to ear over his brows, hanging a little.
function Sleeper.lamp(index: number, most: number): Vector3
	local u = 2 * (index - 1) / (most - 1) - 1
	return V(22 * u, 33 - 6 * u * u, 28 - 13 * u * u)
end

-- Walk's own; where only a few systems run there is none, and he is only a place.
local function giant(): any
	local walk = script.Parent.Parent.Parent:FindFirstChild("Walk")
	return walk and require(walk:FindFirstChild("Giant")) :: any
end

function Sleeper.new(ctx: any, yard: any, edge: number): any
	local self = setmetatable({
		ctx = ctx,
		yard = yard,
		edge = edge,
		wait = 0,
		At = yard.plot,
		Head = yard.plot,
		Nose = yard.plot.Position,
		lamps = {},
		solid = {},
		glass = {},
		peer = 0,
		hold = 0,
		high = {},
		heave = 0,
		secret = false,
		clock = 0,
		till = 0,
	}, Sleeper) :: any
	local Giant = giant()
	if Giant then
		self.names = Giant.Names(true)
		self.body = Giant.new(ctx, function(x: number, z: number): number
			return self:_ground(x, z) + self.heave
		end)
	end
	self:_lie(0, math.huge)
	return self
end

-- The ground under him does not move: asked once for each place.
function Sleeper:_ground(x: number, z: number): number
	local key = math.floor(x * 4 + 0.5) * 65536 + math.floor(z * 4 + 0.5)
	local y = self.high[key]
	if not y then
		local Land = self.ctx:Get("Land")
		y = if Land and Land.Height then Land:Height(x, z) else self.yard.plot.Y
		self.high[key] = y
	end
	return y
end

function Sleeper:_lie(dt: number, gap: number)
	local plot = self.yard.plot
	if self.body then
		self.body:Rest(dt, self.ctx:Now(), plot, self.edge, gap)
		self.Head = self.body.head
	else
		local rest = Pose.rest(self.edge, 0, function(x, z)
			local there = plot * V(x, 0, z)
			return self:_ground(there.X, there.Z) - plot.Y
		end) :: any
		self.Head = plot * rest.head
	end
	local eye = Umble.EYE
	self.At = self.Head
		* CFrame.new(eye.x, eye.y, eye.z)
		* CFrame.Angles(0, math.rad(eye.turn), 0)
		* CFrame.new(0, 0, eye.r)
	self.Nose = (self.Head * CFrame.new(0, 3, 54)).Position
end

function Sleeper:Show(face: string, seconds: number, soft: boolean?)
	if soft and self.till > self.clock then
		return
	end
	self.till = self.clock + seconds
	self.face = face
	if self.body then
		self.body:Face(face, seconds)
	end
end

-- What face he makes just now; nil: he sleeps.
function Sleeper:Face(): string?
	return if self.till > self.clock then self.face else nil
end

function Sleeper:Near(at: Vector3): boolean
	local there = self.Head:PointToObjectSpace(V(at.X, self.Head.Y, at.Z))
	return math.abs(there.X) < FACE.x and there.Z > FACE.back and there.Z < FACE.front
end

-- She has walked against him: a cheek, a paw. One eye, to see who that is.
function Sleeper:Touch()
	local Stage = self.ctx.Stage
	Stage.Sound:Play("purr", { at = self.Nose, pitch = 0.5 })
	if self.secret then
		Stage.Fx:Burst("zzz", self.Nose, { size = 3 }) -- he sleeps on: what is under the lids comes later
	else
		self:Show("peek", 3, true)
	end
end

function Sleeper:Stroke()
	if self.clock < (self.again or 0) then
		return
	end
	self.again = self.clock + 1.2
	self:_answer()
	if self.secret then
		self:Touch() -- he sleeps on, but one has felt him
		return
	end
	self:Show("happy", 3)
	self.ctx.Stage.Sound:Play("purr", { at = self.Nose, pitch = 0.42 })
end

-- As a mountain answers. She stands under his nose and would see nothing of it: so the eye goes back, unless she walks on.
function Sleeper:_answer()
	local Stage, me = self.ctx.Stage, self.yard.me()
	self.began = self.clock
	Stage.Sound:Play("giant.look", { at = self.Nose })
	Stage.Ground:Jolt(me or self.Nose, 1)
	Stage.Camera:Shake(0.3, self.Nose)
	Stage.Buzz("heavy")
	Stage.Fx:Burst("hearts", self.Nose, { size = 6 })
	if not me then
		return
	end
	local tall = self.yard:_tall()
	Stage.Fx:Burst("hearts", me + V(0, tall, 0), { size = math.clamp(tall * 0.8, 3, 12) })
	if self.film or self.yard.quiet then
		return
	end
	local out = ((self.Nose - self.Head.Position) * V(1, 0, 1)).Unit
	local eye = self.Nose + out * 66 + V(-out.Z, 0, out.X) * 12
	eye = V(eye.X, math.max(self.Nose.Y + 14, self:_ground(eye.X, eye.Z) + 8), eye.Z)
	local pose = CFrame.lookAt(eye, self.Nose + V(0, 7, 0))
	self.stood = me
	self.film = Stage.Camera:Take({
		name = "Home.Nose",
		priority = 8,
		blend = 0.45,
		step = function()
			return pose, 55
		end,
	})
end

function Sleeper:_hums(at: Vector3?)
	local t = if self.began then self.clock - self.began else math.huge
	self.heave = if t < 1.8 then HEAVE * math.sin(math.pi * t / 0.9) ^ 2 * (1 - t / 1.8) else 0
	if self.film and (t > ANSWER or not at or ((at - self.stood) * V(1, 0, 1)).Magnitude > AWAY) then
		self.film:Release(0.5)
		self.film = nil
	end
end

-- He is asleep and his mouth is no way in; whoever looks for one there on her first days hears where doors are.
function Sleeper:_mouth(near: boolean)
	local Hud, yard = self.ctx:Get("Hud"), self.yard
	local wants = near and yard.own and not yard.asked
	if wants then
		for _, spot in yard.want do
			if spot.size >= 1 and Stack.hollow(spot.recipe) then
				wants = false -- she has a door of her own
				break
			end
		end
	end
	if wants == (self.way ~= nil) then
		return
	elseif self.way then
		self.way()
		self.way = nil
		return
	end
	self.way = Hud:Offer("home.mouth", {
		icon = "home",
		at = function()
			return self.Nose - V(0, 6, 0)
		end,
		x = self.Nose.X,
		z = self.Nose.Z,
		reach = STROKE,
		order = 7.5, -- before the heart, once
		fn = function()
			yard.asked = true
			self:_answer()
			self.ctx.UI.Toast({
				Text = "No door here: he is asleep. A house you build has one.",
				Icon = "home",
			})
			self:_mouth(false)
		end,
	})
end

-- Whoever stands under his nose may stroke it, on any ranch.
function Sleeper:_offer(at: Vector3?)
	local Hud = self.ctx:Get("Hud")
	local near = at ~= nil and ((self.Nose - at) * V(1, 0, 1)).Magnitude < STROKE * 1.5
	if Hud then
		self:_mouth(near)
	end
	if not Hud or near == (self.offer ~= nil) then
		return
	elseif self.offer then
		self.offer()
		self.offer = nil
		return
	end
	self.offer = Hud:Offer("home.nose", {
		icon = "heart",
		at = function()
			return self.Nose
		end,
		x = self.Nose.X,
		z = self.Nose.Z,
		reach = STROKE,
		order = 7,
		fn = function()
			self:Stroke()
		end,
	})
end

-- One does not walk through him.
function Sleeper:_firm(near: boolean)
	local Mount = self.ctx:Get("Mount")
	if not Mount or not Mount.Solid or not self.body then
		return
	end
	local mark = if near then string.format("%s %.1f", self.body.wears or "", self.edge) else ""
	if self.firm == mark then
		return
	end
	self.firm = mark
	for key in self.solid do
		Mount:Solid(key, nil)
	end
	table.clear(self.solid)
	if not near then
		self.walls = nil
		return
	end
	local plot = self.yard.plot
	self.walls = Rest.walls(self.edge, function(x, z)
		local there = plot * V(x, 0, z)
		return self:_ground(there.X, there.Z) - plot.Y
	end)
	for _, one in self.walls do
		local key = string.format("umble_%s_%s", self.yard.site and self.yard.site.id or "", one.id)
		local drawn = self.body.things[one.piece]
		Mount:Solid(
			key,
			one.recipe,
			plot * CFrame.new(one.foot) * CFrame.Angles(0, one.yaw, 0),
			1,
			drawn and drawn.thing
		)
		self.solid[key] = true
	end
end

local function clear(thing: Instance, much: number)
	if thing:IsA("BasePart") then
		thing.LocalTransparencyModifier = much
	end
	for _, part in thing:GetDescendants() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = much
		end
	end
end

-- The lens in the middle of him: all of him is glass, his eyes and his lamps as well.
function Sleeper:_peer(dt: number)
	self.peer -= dt
	self.hold -= dt
	if self.peer > 0 or not self.body then
		return
	end
	self.peer = PEER
	local camera = workspace.CurrentCamera
	if self.walls and camera then
		local eye = self.yard.plot:PointToObjectSpace(camera.CFrame.Position)
		if Rest.within(self.walls, eye.X, eye.Y, eye.Z, AIR) then
			self.hold = HOLD
		end
	end
	local now: { [Instance]: boolean } = {}
	if self.hold > 0 then
		for _, one in self.body.things do
			now[one.thing] = true
		end
		for _, lamp in self.lamps do
			now[lamp] = true
		end
	end
	for thing in self.glass do
		if not now[thing] then
			clear(thing, 0) -- the Kit hands the same meshes out again
		end
	end
	for thing in now do
		clear(thing, See.GLASS)
	end
	self.glass = now
end

function Sleeper:Lamps(lit: number, most: number)
	local camera = workspace.CurrentCamera
	for index = 1, most do
		local lamp = self.lamps[index]
		if not lamp then
			lamp = Instance.new("Part")
			lamp.Name, lamp.Shape = "HomeCollarLamp", Enum.PartType.Ball
			lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch, lamp.CastShadow =
				true, false, false, false, false
			lamp.Parent = self.yard.folder
			self.lamps[index] = lamp
		end
		local on = index <= lit
		lamp.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
		lamp.Color = if on then LIT else UNLIT
		local place = (self.Head * CFrame.new(Sleeper.lamp(index, most))).Position
		local wide = if on and camera
			then math.max(LAMP, (camera.CFrame.Position - place).Magnitude * STAR)
			else LAMP
		if math.abs(lamp.Size.X - wide) > wide * 0.05 then
			lamp.Size = Vector3.one * wide
		end
		lamp.CFrame = CFrame.new(place)
	end
end

function Sleeper:Step(dt: number, edge: number, gap: number, at: Vector3?)
	self.clock += dt
	self.wait -= dt
	if self.names and not self.expected and gap < SOON then
		self.expected = true
		self.ctx.World.Kit:Expect(self.names, 30)
	end
	self:_hums(at)
	local grows = math.abs(edge - self.edge) > 0.01
	if grows then -- the ranch has grown: he makes room
		self.edge += (edge - self.edge) * math.min(1, dt * 4)
		if math.abs(edge - self.edge) < 0.05 then
			self.edge = edge
			table.clear(self.high)
		end
	end
	if gap < NEAR or grows or self.wait <= 0 then
		self:_lie(dt, gap)
		for index, lamp in self.lamps do
			lamp.CFrame = CFrame.new((self.Head * CFrame.new(Sleeper.lamp(index, #self.lamps))).Position)
		end
	end
	if self.wait <= 0 then
		self.wait = LAZY
		self:_offer(at)
		self:_firm(math.min(gap, if at then self.yard:Far(at) else gap) < NEAR)
	end
	self:_peer(dt)
end

function Sleeper:Destroy()
	self:_firm(false)
	for thing in self.glass do
		clear(thing, 0)
	end
	table.clear(self.glass)
	if self.film then
		self.film:Release(0.3)
		self.film = nil
	end
	self:_mouth(false)
	if self.offer then
		self.offer()
		self.offer = nil
	end
	for _, lamp in self.lamps do
		lamp:Destroy()
	end
	table.clear(self.lamps)
	if self.body then
		self.body:Destroy()
		self.body = nil
	end
end

return Sleeper
