--!native
--[[
	Kit: what an aura, a trail or an awakening is built from. Everything made with it goes when the effect ends, and it keeps
	the budget of the piece by itself: fewer particles for heroes of others and at low quality.

		kit.hero .colours .stage .time .strength (0..1.5: an effect turns itself up and down with it) .own
		kit:Mesh(key, make) -> MeshPart       make(w) puts shapes into a worker of Wear; made once for these colours. Yields
		kit:Spray(place, row) -> { Rate(self, share), Burst(self, count), share = what the budget gave }
		                                      place: a part of the kit; row as in Stage/Effects: sprite, rate, life, speed, size,
		                                      see, colour (0xRRGGBB or { from, to }), from, room, glow, drag, gravity, turn
		                                      and picture (of kit:Picture), behind = studs behind the figure, stretch = tall (Squash),
		                                      upright, bright
		kit:Picture(key, row) -> content      a small see-through picture, painted once for these colours. Yields. row =
		                                      { side, draw = function(b, Brush) in white on black, -1..1, tone = colour or
		                                      function(u, v) -> r, g, b, soft = function(u, v, much) -> how much one sees }
		kit:Floor(picture, wide) -> Part      a picture that lies on the ground, in its own colours whatever the light
		kit:Point(cframe?) -> Part            an invisible place that may be moved
		kit:Trail(part, { width, life, colour, tip })      kit:Light(part, { range, strength, colour })
		kit:Facing(place) -> CFrame           there, turned to whoever looks: flat stars are stars from everywhere
		kit:Put(part, cframe, size?)          moves a part of the kit this frame (all of them go in one call)
		kit:Spots(name) -> { spot }           places on her clothes and hair that a piece has named (Wear: w:Spot)
		kit:Where(spot, more?) -> Vector3     where one is now; more = a step from there, in the axes of the piece
		kit:Feel() -> speed, fall, lift       how fast she goes over the ground and down, studs a second; 0..1 awakening
		An effect never hears of the hero's size (hero:Size): kit.hero is her as if she were of size 1, and what the kit moves,
		sprays and lights is made smaller around her feet on its way out.
		kit.shy = true                        nothing of it comes before the lens: what gets near makes itself small and is gone
		                                      (Worn: auras, steps, trails; an awakening may wipe the picture if it wants to)
		kit:Idle() -> boolean                 she just stands there: no dance, no pose, no scene. For what is sleepy or bored
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Wear = require(ReplicatedStorage.Packages.Wear)
local Fill = require(ReplicatedStorage.Packages.Wear.Fill)

type Any = any

local Kit = {}
Kit.__index = Kit

local Brush = Wear.Brush
local color3 = Wear.Shape.Colour.color3
local known: { [string]: MeshPart } = {}
local painted: { [string]: any } = {}
local LENS = { near = 2, wide = 0.6, most = 4, soft = 0.6 } -- studs from the lens; more for whoever is large; share in which it shrinks
local AWAY = CFrame.new(0, -4000, 0)
local LIVING = { own = 150, far = 40 } -- particles at the same time, all of one effect together

local function flow(list: any): NumberSequence
	if type(list) == "number" then
		return NumberSequence.new(list)
	end
	local keys = {}
	for i, key in list do
		keys[i] = NumberSequenceKeypoint.new(key[1], key[2])
	end
	return NumberSequence.new(keys)
end

local FADE = { { 0, 1 }, { 0.12, 0 }, { 0.65, 0.1 }, { 1, 1 } }

-- The hero as an effect sees her: all of her, at size 1.
local function plain(hero: Any): Any
	if rawget(hero, "Whole") then
		return hero
	end
	return setmetatable({ Whole = hero }, {
		__index = function(_, key)
			if key == "CFrames" then
				return hero._joints
			elseif key == "_k" then
				return 1
			end
			return hero[key]
		end,
		__newindex = function(_, key, value)
			hero[key] = value
		end,
	})
end

local function times(list: NumberSequence, k: number): NumberSequence
	local keys = {}
	for i, key in list.Keypoints do
		keys[i] = NumberSequenceKeypoint.new(key.Time, key.Value * k, key.Envelope * k)
	end
	return NumberSequence.new(keys)
end

function Kit.new(hero: Any, colours: Any, budget: Any?): Any
	hero = plain(hero)
	local folder = Instance.new("Folder")
	folder.Name = "Effect"
	folder.Parent = hero.Model
	local most = if hero.Own then LIVING.own else LIVING.far
	return setmetatable({
		hero = hero,
		stage = hero.Stage,
		colours = colours,
		own = hero.Own,
		time = 0,
		strength = 1,
		mix = Wear.Shape.Colour.mix,
		_folder = folder,
		_left = math.min(most, budget and budget.particles or most),
		_parts = {},
		_frames = {},
		_sprays = {},
		_trails = {},
		_sizes = {}, -- what was made here -> how large it is at size 1
		_drawn = {}, -- what draws a line behind it: never put away, or the line goes through the whole land
		_shrunk = {}, -- what is smaller than it was meant, because it is near the lens
		_k = 1,
	}, Kit)
end

function Kit:Mesh(key: string, make: (Any) -> ()): MeshPart
	local c = self.colours
	local name = string.format("%s %x %x %x", key, c.glow or 0, c.accent or 0, c.metal or 0)
	local first = known[name]
	if not first then
		local w = Wear.new(c)
		w.inked = false
		make(w)
		local groups = w:Finish().groups
		assert(#groups == 1, "Kit: " .. key .. " must have one finish, or be made as two meshes")
		first = Fill.part(groups[1], function() end)
		known[name] = first
	end
	local part = first:Clone()
	part.CFrame = CFrame.new(0, -500, 0)
	part.Parent = self._folder
	return part
end

local SQUARE = { left = -1, top = 1, wide = 2 }

function Kit:Picture(key: string, row: any): any
	local c = self.colours
	local name = string.format("%s %x %x %x", key, c.glow or 0, c.accent or 0, c.metal or 0)
	while painted[name] == false do
		task.wait(0)
	end
	if painted[name] then
		return painted[name]
	end
	painted[name] = false
	local began = os.clock()
	local function rest()
		if os.clock() - began > 0.003 then
			task.wait(0)
			began = os.clock()
		end
	end
	local side = row.side
	local b = Brush.new(side, SQUARE, 0x000000)
	row.draw(b, Brush)
	rest()
	local pixels, tone, soft = b.pixels, row.tone, row.soft
	local r, g, l = 255, 255, 255
	if type(tone) == "number" then
		r, g, l = tone // 65536, tone // 256 % 256, tone % 256
	end
	for y = 0, side - 1 do
		local v = 1 - (y + 0.5) / side * 2
		for x = 0, side - 1 do
			local at = (y * side + x) * 4
			local much = buffer.readu8(pixels, at) / 255
			local u = (x + 0.5) / side * 2 - 1
			if soft then
				much = soft(u, v, much)
			end
			if type(tone) == "function" then
				r, g, l = tone(u, v, much)
			end
			buffer.writeu8(pixels, at, r)
			buffer.writeu8(pixels, at + 1, g)
			buffer.writeu8(pixels, at + 2, l)
			buffer.writeu8(pixels, at + 3, math.clamp(much, 0, 1) * 255)
		end
		rest()
	end
	local fine, content = pcall(Fill.picture, pixels, side, rest)
	painted[name] = if fine then content else nil
	return painted[name]
end

function Kit:Floor(content: any, wide: number): Part
	local part = self:Point(CFrame.new(0, -500, 0))
	part.Name, part.Size = "Floor", Vector3.new(wide, 0.05, wide)
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(256, 256)
	gui.LightInfluence, gui.Brightness = 0, 1
	gui.ClipsDescendants, gui.MaxDistance = true, 220
	local label = Instance.new("ImageLabel")
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	if content then
		(label :: any).ImageContent = content
	end
	label.Parent, gui.Parent = gui, part
	return part
end

function Kit:Point(cframe: CFrame?): Part
	local part = Instance.new("Part")
	part.Name = "Point"
	part.Size, part.Transparency = Vector3.one * 0.1, 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CastShadow = false
	part.CFrame = cframe or CFrame.new()
	part.Parent = self._folder
	return part
end

function Kit:Put(part: BasePart, cframe: CFrame, size: Vector3?)
	local n = #self._parts + 1
	self._parts[n], self._frames[n] = part, cframe
	if size then
		self._sizes[part] = size
		part.Size = size * self._k
	end
end

-- Everything in the folder as large as she is now. What an effect made keeps in mind how large it was meant.
function Kit:_scale()
	local k = self.hero.Whole._k
	if k == self._k and k == 1 then
		return
	end
	self._k = k
	local sizes = self._sizes
	for _, one in self._folder:GetDescendants() do
		if one:IsA("BasePart") then
			sizes[one] = sizes[one] or one.Size
			one.Size = sizes[one] * k
		elseif one:IsA("Attachment") then
			sizes[one] = sizes[one] or one.Position
			one.Position = sizes[one] * k
		elseif one:IsA("PointLight") then
			sizes[one] = sizes[one] or one.Range
			one.Range = sizes[one] * k
		elseif one:IsA("ParticleEmitter") then
			local was = sizes[one] or { size = one.Size, speed = one.Speed, pull = one.Acceleration }
			sizes[one] = was
			one.Size = times(was.size, k)
			one.Speed = NumberRange.new(was.speed.Min * k, was.speed.Max * k)
			one.Acceleration = was.pull * k
		end
	end
end

function Kit:Facing(place: Vector3): CFrame
	local camera = Workspace.CurrentCamera
	local eye = camera and self.hero:_unit(camera.CFrame.Position) or place + Vector3.zAxis
	return if (eye - place).Magnitude > 0.01 then CFrame.lookAt(place, eye) else CFrame.new(place)
end

function Kit:Spots(name: string): { Any }
	local template = self.hero._template
	self._of = template -- the look these places belong to
	return template and template.spots[name] or {}
end

function Kit:Frame(spot: Any): CFrame
	local hero = self.hero
	-- She may have changed since: what still fades stays where it was on her head, its bone is gone.
	local warp = if self._of == nil or self._of == hero._template then hero._sway.warps[spot.bone] else nil
	local joint = if spot.bone <= #hero.CFrames then spot.bone else Wear.Figure.INDEX.neck
	return (warp or Wear.Figure.warp(hero.CFrames, CFrame.identity, joint)) * CFrame.new(spot.at)
end

function Kit:Where(spot: Any, more: Vector3?): Vector3
	local frame = self:Frame(spot)
	return if more then frame * more else frame.Position
end

function Kit:Feel(): (number, number, number)
	local alive = self.hero._alive
	return alive.speed, alive.fall, self.hero.Lift or 0
end

function Kit:Idle(): boolean
	local doing = self.hero.Doing
	return doing == nil or doing == "stand"
end

local SHAPES = Enum.ParticleEmitterShape

function Kit:Spray(place: BasePart, row: Any): Any
	local emitter = Instance.new("ParticleEmitter")
	if row.picture then
		(emitter :: any).TextureContent = row.picture
	elseif self.stage then
		self.stage.Fx:Sprite(emitter, row.sprite)
	end
	local life = row.life or { 0.5, 1 }
	-- What is living at once is what counts: rate times life, or one burst.
	local want = math.max((row.rate or 0) * (life[1] + life[2]) / 2, row.n or 0)
	local got = math.min(want, self._left)
	self._left -= got
	local share = if want > 0 then got / want else 1
	local colour = row.colour or self.colours.glow
	emitter.Color = if type(colour) == "table"
		then ColorSequence.new(color3(colour[1]), color3(colour[2]))
		else ColorSequence.new(color3(colour))
	emitter.Size, emitter.Transparency = flow(row.size or 1), flow(row.see or FADE)
	emitter.Lifetime = NumberRange.new(life[1], life[2])
	local speed = row.speed or { 0, 0 }
	emitter.Speed = NumberRange.new(speed[1], speed[2])
	local glow = row.glow or 0.8
	emitter.LightEmission, emitter.LightInfluence, emitter.Brightness = glow, 0.5 * (1 - glow), 1 + glow * 0.6
	if row.bright then
		emitter.Brightness = row.bright
	end
	if row.stretch then
		emitter.Squash = flow(row.stretch)
	end
	emitter.ZOffset = -(row.behind or 0)
	emitter.Drag = row.drag or 0
	emitter.Acceleration = Vector3.new(0, -(row.gravity or 0), 0)
	local turn = row.turn or 0
	emitter.RotSpeed = NumberRange.new(-turn, turn)
	emitter.Rotation = if turn > 0 then NumberRange.new(0, 360) else NumberRange.new(-12, 12)
	if row.aim then
		emitter.Orientation, emitter.Rotation = Enum.ParticleOrientation.VelocityParallel, NumberRange.new(0)
	end
	if row.upright then
		emitter.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
	end
	local from = row.from or "point"
	if from == "ring" or from == "column" then
		emitter.Shape, emitter.ShapeStyle = SHAPES.Cylinder, Enum.ParticleEmitterShapeStyle.Surface
	elseif from == "ball" or from == "in" then
		emitter.Shape = SHAPES.Sphere
		if from == "in" then
			emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
			emitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
		end
	else
		emitter.Shape = SHAPES.Box
		local spread = row.spread or (if from == "up" then 14 else 180)
		emitter.SpreadAngle = Vector2.new(spread, spread)
	end
	emitter.LockedToPart = row.ride == true
	emitter.Rate = (row.rate or 0) * share
	emitter.Enabled = (row.rate or 0) > 0
	emitter.Parent = place
	local handle = { emitter = emitter, rate = emitter.Rate, life = life[2], share = share }
	table.insert(self._sprays, handle)
	function handle.Rate(_, much: number)
		emitter.Rate = handle.rate * much
	end
	function handle.Burst(_, count: number)
		emitter:Emit(math.ceil(count * share))
	end
	return handle
end

function Kit:Trail(part: BasePart, row: Any): Trail
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	local half = (row.width or 0.4) / 2
	a.Position, b.Position = Vector3.new(0, half, 0), Vector3.new(0, -half, 0)
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = a, b
	trail.Color = ColorSequence.new(color3(row.colour), color3(row.tip or row.colour))
	trail.Transparency = flow({ { 0, 0.05 }, { 0.5, 0.35 }, { 1, 1 } })
	trail.WidthScale = flow({ { 0, 1 }, { 1, 0.05 } })
	trail.Lifetime = row.life or 0.5
	trail.LightEmission, trail.LightInfluence = 0.8, 0
	trail.FaceCamera, trail.MinLength = true, 0.05
	a.Parent, b.Parent, trail.Parent = part, part, part
	table.insert(self._trails, trail)
	self._drawn[part] = true
	return trail
end

function Kit:Light(part: BasePart, row: Any): PointLight
	local light = Instance.new("PointLight")
	light.Range, light.Brightness = row.range or 10, row.strength or 1
	light.Color, light.Shadows = color3(row.colour or self.colours.glow), false
	light.Parent = part
	return light
end

-- A shirt on a clothes-line, seen from behind and from a stud away, is a black picture (fight film of 24 Dec).
function Kit:_lens()
	local camera = Workspace.CurrentCamera
	if not camera or not self._folder:IsDescendantOf(Workspace) then
		return -- in a portrait the lens is another one, and far enough
	end
	local eye, k = camera.CFrame.Position, self._k
	local sizes, shrunk = self._sizes, self._shrunk
	for i, frame in self._frames do
		local part = self._parts[i]
		local size = sizes[part]
		if not size then
			size = part.Size / k
			sizes[part] = size
		end
		local full = size * k
		local to = eye - frame.Position
		local room = math.min(LENS.near + LENS.wide * math.max(full.X, full.Y, full.Z), LENS.most)
		local share = 1
		if to.Magnitude < full.Magnitude / 2 + room * (1 + LENS.soft) then
			local at = frame:VectorToObjectSpace(to)
			local far = Vector3.new(
				math.max(math.abs(at.X) - full.X / 2, 0),
				math.max(math.abs(at.Y) - full.Y / 2, 0),
				math.max(math.abs(at.Z) - full.Z / 2, 0)
			).Magnitude
			share = math.clamp((far - room) / (room * LENS.soft), 0, 1)
		end
		if share < 0.02 then
			if not self._drawn[part] then
				self._frames[i] = AWAY
			end
		elseif share < 1 then
			part.Size = full * share
			shrunk[part] = true
		elseif shrunk[part] then
			part.Size = full
			shrunk[part] = nil
		end
	end
end

function Kit:_flush()
	if #self._parts > 0 then
		local hero, k = self.hero.Whole, self._k
		if k ~= 1 then
			local about = hero._about
			for i, frame in self._frames do
				self._frames[i] = frame.Rotation + about + (frame.Position - about) * k
			end
		end
		if self.shy then
			self:_lens()
		end
		Workspace:BulkMoveTo(self._parts, self._frames, Enum.BulkMoveMode.FireCFrameChanged)
		self._parts, self._put = self._put or {}, self._parts
		self._frames, self._where = self._where or {}, self._frames
		table.clear(self._parts)
		table.clear(self._frames)
	end
end

-- Between two steps what is around her goes along with her (Hero:Along).
function Kit:Along(by: CFrame)
	local parts, frames = self._put, {}
	if parts and #parts > 0 then
		for i, frame in self._where do
			frames[i] = by * frame
		end
		Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- Nothing new comes; what is in the air may fade.
function Kit:Stop(): number
	local last = 0
	for _, spray in self._sprays do
		spray.emitter.Enabled = false
		last = math.max(last, spray.life)
	end
	for _, trail in self._trails do
		trail.Enabled = false
		last = math.max(last, trail.Lifetime)
	end
	return last
end

function Kit:Destroy()
	self._folder:Destroy()
end

return Kit
