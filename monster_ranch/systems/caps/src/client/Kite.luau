--[[
	Kite: a cap that hangs over its place on a thread. It flies up with a comet's tail, sways, and comes down when she is there.

	  local kite = Kite.new(ctx, row, foot, top, { flies = true, near = true, signs = { sign } })
	                                      foot = its place on the ground, top = height of what stands there; signs = shared/Signs: the picture under
	                                      it, on a disc; near = one that is found: low over its thing, only to be seen by whoever is close
	  kite:Step(dt) -> boolean            false: it is down and gone
	  kite:Foot(foot, top)                its thing has moved
	  kite:Down()                         she is there
	  kite:Destroy()

	What is farther from the eye than Rules.CLOSE is drawn at that distance, everything as much smaller as it is nearer: the picture is the same,
	and neither the haze nor the end of what the engine draws takes it away.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Rules = require(ReplicatedStorage.Systems.Caps.Rules)
local Cap = require(script.Parent.Cap)
local Wide = require(script.Parent.Wide)

local FLIES, FALLS = 2.4, 1.3 -- seconds
local PATIENT = 3 -- seconds it waits for its own pieces; then it flies with what there is
local SMALL = 11 -- studs it is tall when one stands under it
local OVER = 26 -- studs between what stands there and the cap
local LOW, SEEN = 7, 420 -- of one that is found: studs over its thing, and studs from which it is seen
-- What hangs under it, in heights of the cap: a pale disc with an ink line, and before it the picture, as wide as the cap. It is what she has to read.
local DISC, LINE, DROP, ROOM = 2, 0.1, 1.15, 2.2 -- how wide, its line, its middle under the cap, what it takes of the thread
local ONE = { { x = 0, y = 0, z = 0.5, wide = 1.5 } }
local TWO = { { x = -0.55, y = 0.5, z = 0.8, wide = 0.85 }, { x = 0.15, y = -0.15, z = 0.5, wide = 1.25 } } -- the weather above, the thing itself large
local INK = Color3.fromRGB(43, 29, 51)
local V3 = Vector3.new
local UP = Vector3.yAxis

local Kite = {}
Kite.__index = Kite

local function part(name: string, parent: Instance): any
	local it = Instance.new("Part")
	it.Name, it.Size, it.Transparency = name, Vector3.one, 1
	it.Anchored, it.CanCollide, it.CanQuery, it.CanTouch, it.CastShadow = true, false, false, false, false
	it.Parent = parent
	return it
end

local function hex(colour: number): Color3
	return Color3.fromHex(string.format("%06X", colour))
end

function Kite.new(ctx: any, row: any, foot: Vector3, top: number, options: any?): any
	local folder = Instance.new("Folder")
	folder.Name = "Cap"
	folder.Parent = workspace
	local knot = part("Thread", folder)
	knot.CFrame = CFrame.identity
	local a, b, thread = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
	a.Parent, b.Parent = knot, knot
	thread.Attachment0, thread.Attachment1 = a, b
	thread.FaceCamera, thread.Segments, thread.LightInfluence = true, 16, 0.4
	thread.Color = ColorSequence.new(Color3.fromRGB(255, 250, 235))
	thread.Transparency = NumberSequence.new(0.1)
	thread.Parent = knot
	local self = setmetatable({
		ctx = ctx,
		row = row,
		folder = folder,
		a = a,
		b = b,
		thread = thread,
		cap = Cap.new(row, folder),
		signs = {},
		near = options ~= nil and options.near == true,
		foot = foot,
		top = top,
		goal = foot,
		crest = top,
		time = 0,
		since = if options and options.flies then 0 else FLIES,
		falls = nil,
		waits = if options and options.flies then 0 else nil,
	}, Kite) :: any
	for n, sign in options and options.signs or {} do
		self.signs[n] = { thing = ctx:Get("Folk"):Thing(sign.name, folder, { colour = sign.colour }) }
	end
	if #self.signs > 0 then
		local function disc(name: string, colour: Color3): any
			local it = part(name, folder)
			it.Shape, it.Material, it.Color, it.Transparency =
				Enum.PartType.Cylinder, Enum.Material.SmoothPlastic, colour, 0
			return it
		end
		self.disc = disc("Disc", hex(row.cap[1]):Lerp(Color3.new(1, 1, 1), 0.85))
		self.line = disc("Line", INK)
		-- A small lamp before it: its colours are bright with the sun behind it, and at night it glows a little.
		self.lamp = part("Lamp", folder)
		local light = Instance.new("PointLight")
		light.Shadows, light.Brightness, light.Color = false, 1.1, Color3.fromRGB(255, 246, 228)
		light.Parent = self.lamp
		self.light = light
	end
	return self
end

-- True: it still waits on the ground for its pieces, and nobody sees it. Then the tail and the sound begin with the flight.
function Kite:_holds(dt: number): boolean
	if not self.waits then
		return false
	end
	self.waits += dt
	local names = Cap.names(self.row)
	for _, sign in self.signs do
		table.insert(names, sign.thing.name)
	end
	if self.waits < PATIENT and not self.ctx.World.Kit:Expect(names) then
		self.folder.Parent = nil
		return true
	end
	self.waits = nil
	self.folder.Parent = workspace
	self.tail = part("Tail", self.folder)
	-- Sparks at the cap and behind them a ribbon: from far away one sees the ribbon.
	local Fx, colour = self.ctx.Stage.Fx, hex(self.row.cap[1])
	local sparks = Fx:Loop("comet", self.tail, { size = 3, colour = colour })
	local ribbon = Fx:Trail(self.tail, { width = 4, life = 1.1, colour = colour })
	self.comet = {
		Stop = function()
			sparks:Stop()
			ribbon:Stop()
		end,
	}
	self.ctx.Stage.Sound:Play("rocket", { at = self.foot, volume = if self.near then 0.25 else 0.7 })
	return false
end

function Kite:Foot(foot: Vector3, top: number)
	self.goal, self.crest = foot, top -- it glides there
end

function Kite:Down()
	if not self.falls then
		self.falls = 0
		if self.waits then
			return
		end
		self.ctx.Stage.Sound:Play("whoosh", { at = self.foot, pitch = 1.3, volume = 0.6 })
	end
end

function Kite:_land(at: Vector3, size: number)
	if self.comet then
		self.comet:Stop()
		self.comet, self.tail = nil, nil -- the part stays with the kite: the ribbon has to fade
		self.ctx.Stage.Fx:Burst("sparkle", at, { size = size / 5 })
	end
end

function Kite:Step(dt: number): boolean
	if self.waits and self.falls then -- she was there before it could fly
		return false
	elseif self:_holds(dt) then
		return true
	end
	local camera = workspace.CurrentCamera
	local eye, high = camera.CFrame.Position, camera.ViewportSize.Y
	local glide = 1 - math.exp(-dt * 0.8)
	self.foot, self.top = self.foot:Lerp(self.goal, glide), self.top + (self.crest - self.top) * glide
	self.time += dt
	self.since += dt
	local rises = math.clamp(self.since / FLIES, 0, 1)
	if self.falls then
		self.falls += dt
		if self.falls >= FALLS then
			local Stage = self.ctx.Stage
			Stage.Fx:Burst("feathers", self.foot + UP * 4, { size = 2, colour = hex(self.row.cap[1]) })
			Stage.Sound:Play("poof", { at = self.foot })
			return false
		end
	end
	-- Nobody looks for it out of a dream, a mouse hole or a room under the ground.
	local flat = (self.foot - eye) * V3(1, 0, 1)
	local seen = flat.Magnitude < (if self.near then SEEN else 4200) and eye.Y > -100
	self.folder.Parent = if seen then workspace else nil
	if not seen then
		return true
	end

	local t = self.time
	local far = (V3(self.foot.X, self.top, self.foot.Z) - eye).Magnitude
	local tall = math.max(SMALL, Rules.tall(far, camera.FieldOfView, high))
	local over = (if self.near then LOW else OVER) + (if self.disc then ROOM * tall else 0)
	local y = math.max(self.top, self.foot.Y) + over
	if not self.near then
		y = math.max(y, eye.Y + Rules.lift(flat.Magnitude))
	end
	y += tall * 0.7
	local share, size = 1, 1
	if rises < 1 then
		share = Ease.outCubic(rises)
		size = 0.35 + 0.65 * math.min(1, rises * 1.6)
	end
	if self.falls then
		local down = self.falls / FALLS
		share *= 1 - down * down * (3 - 2 * down)
		size *= 1 - 0.75 * down
	end
	tall *= size
	-- It pulls at its thread like a kite: slowly to and fro, a little up and down; on its way up it turns once round.
	local side = if flat.Magnitude > 1 then flat.Unit:Cross(UP) else Vector3.xAxis
	local wind = 0.35 + 0.65 * math.noise(t * 0.21, 3.7) + 0.5
	local sway = side * (math.sin(t * 0.83) * 0.55 + 0.35 * wind) * tall
		+ UP * math.sin(t * 1.31) * 0.16 * tall
	local turn = (1 - share) * 2 * math.pi
	sway += (side * math.sin(turn) + flat.Unit * math.cos(turn)) * (1 - rises) * rises * 40
	local at = V3(self.foot.X, self.foot.Y + (y - self.foot.Y) * share, self.foot.Z) + sway * share

	-- All of it nearer and smaller, seen from the eye the same.
	local near = math.min(1, Rules.CLOSE / math.max(1, (at - eye).Magnitude))
	local function drawn(p: Vector3): Vector3
		return eye + (p - eye) * near
	end
	local scale = tall * near / Cap.HIGH
	local head, foot = drawn(at), drawn(self.foot)
	local back = V3(eye.X - head.X, 0, eye.Z - head.Z)
	local face = if back.Magnitude > 0.1 then back.Unit else Vector3.zAxis
	-- The front of the cap is +z and looks to her; it rolls against the wind and nods.
	local pose = CFrame.lookAlong(head, -face)
		* CFrame.Angles(
			0.14 * math.sin(t * 1.13) - 0.12,
			0.4 * math.sin(t * 0.47) + turn,
			0.17 * math.sin(t * 0.83 + 0.9) + 0.1
		)
	local breath = 1 + 0.035 * math.sin(t * 2.6)
	self.cap:At(pose * CFrame.new(-Cap.MIDDLE * scale), scale, V3(2 - breath, breath, 2 - breath))

	-- The thread leaves the ground upright and comes to the cap from below; the picture hangs on it.
	local knot = pose * V3(-Cap.MIDDLE.X * scale, (-Cap.MIDDLE.Y - 0.1) * scale, 0)
	local long = (knot - foot).Magnitude
	local pull = (UP + side * 0.5 * math.sin(t * 0.83 + 0.5)).Unit
	self.a.CFrame = CFrame.fromMatrix(foot, UP, face)
	self.b.CFrame = CFrame.fromMatrix(knot, pull, pull:Cross(face).Unit)
	local bend = math.min(long * 0.33, tall * near * 4)
	self.thread.CurveSize0, self.thread.CurveSize1 = bend, bend
	local width = math.max(0.12 * near, (knot - eye).Magnitude * 0.0022)
	self.thread.Width0, self.thread.Width1 = width, width
	local p1, p2 = foot + UP * bend, knot - pull * bend
	local function along(tails: number): Vector3 -- so many heights of the cap down the thread
		local back2 = math.min(0.9, tails * tall * near / math.max(long, 0.01))
		local u, v = 1 - back2, back2
		return foot * (v * v * v) + p1 * (3 * u * v * v) + p2 * (3 * u * u * v) + knot * (u * u * u)
	end
	if self.disc then
		local unit = tall * near
		local board = CFrame.lookAlong(along(DROP), -face)
			* CFrame.Angles(0, 0.12 * math.sin(t * 0.9), 0.07 * math.sin(t * 1.7))
		local flat90 = CFrame.Angles(0, math.pi / 2, 0) -- a cylinder lies along x
		self.disc.Size = V3(0.06, DISC, DISC) * unit
		self.line.Size = V3(0.05, DISC + 2 * LINE, DISC + 2 * LINE) * unit
		self.disc.CFrame = board * flat90
		self.line.CFrame = board * CFrame.new(0, 0, -0.05 * unit) * flat90
		self.lamp.CFrame = board * CFrame.new(0, 0.3 * unit, 2 * unit)
		self.light.Range = math.clamp(unit * 4, 4, 60)
		for n, sign in self.signs do
			if sign.rows ~= sign.thing.rows then -- its real form is here now
				sign.wide, sign.middle, sign.turn = Wide.of(sign.thing)
				sign.rows = sign.thing.rows
			end
			local spot = (if #self.signs > 1 then TWO else ONE)[n]
			local fits = spot.wide * unit / sign.wide
			sign.thing:At(
				board
					* CFrame.new(V3(spot.x, spot.y, spot.z) * unit)
					* CFrame.Angles(0, 0.3 * math.sin(t * 0.9 + n), 0.06 * math.sin(t * 1.9 - n * 0.8))
					* sign.turn
					* CFrame.new(-sign.middle * fits),
				math.max(fits, 0.0001)
			)
		end
	end
	if self.tail then
		self.tail.CFrame = CFrame.new(head - UP * tall * near * 0.4)
		if rises >= 1 then
			self:_land(head, tall * near)
		end
	end
	return true
end

function Kite:Destroy()
	if self.comet then
		self.comet:Stop()
	end
	self.cap:Destroy()
	for _, sign in self.signs do
		sign.thing:Destroy()
	end
	table.clear(self.signs)
	self.folder:Destroy()
end

return Kite
