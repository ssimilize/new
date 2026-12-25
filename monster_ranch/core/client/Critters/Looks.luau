--[[
	Looks: what a coat and a mega do to a body. Colours (Skins), surface, a light and one live effect each: things that
	are seen from across the ranch and cost no upload. The effects are made of emitters, beams and a few small parts
	around the body, so they fit every body there is.

	RECIPES[look] = { skin, reflect, clear, light, build(kit) }; `kit` makes the pieces and gives them back at the end:
	  kit:Emit(props, box)      an emitter in the body's volume (box: how much of it)
	                            Sprite: one of Stage's little pictures; what glitters never gets larger on the screen than CAP
	  kit:Beam(props)           a ribbon with two ends to move
	  kit.step(dt, t)           set by the recipe: called with every pose
	critter.glow says how much of it she gets: 2 all, 1 the first emitter and that thin, 0 only her colours (World:_shine).
	All sizes are in body heights; kit.h is the height when it was made, kit:Seq(...) scales a size over life.
]]

local Looks = {}
Looks.__index = Looks

local Glow = require(game:GetService("ReplicatedStorage").Packages.Craft.Glow)
local Shapes = require(script.Parent.Shapes)

local v3, cf3 = Vector3.new, CFrame.new
local sin, cos, pi, max = math.sin, math.cos, math.pi, math.max
local TAU = 2 * pi
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()

local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local PUFF = "rbxasset://textures/particles/smoke_main.dds"

local function dark(colour: Color3, by: number): Color3
	return colour:Lerp(BLACK, by)
end
local function pale(colour: Color3, by: number): Color3
	return colour:Lerp(WHITE, by)
end

local function range(a: number, b: number?): NumberRange
	return NumberRange.new(a, b or a)
end

-- { time, value, time, value, ... } times `by`
local function curve(list: { number }, by: number?): NumberSequence
	local keys = table.create(#list // 2)
	for i = 1, #list, 2 do
		table.insert(keys, NumberSequenceKeypoint.new(list[i], list[i + 1] * (by or 1)))
	end
	return NumberSequence.new(keys)
end

local function colours(...): ColorSequence
	local list = { ... }
	if #list == 1 then
		return ColorSequence.new(list[1])
	end
	local keys = {}
	for i, colour in list do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#list - 1), colour))
	end
	return ColorSequence.new(keys)
end

local CAP, CLOSE = 0.055, 3 -- a glitter is no larger than this share of how far it is, and nearer than so many studs there is none
local WANDER, SWEEP = 4.6, 1.5 -- seconds from one sheen to the next, and how long it takes over her body

local FADE = { 0, 0, 0.7, 0.1, 1, 1 }

local RECIPES = {}

-- A small bolt jumps from place to place over her, now and then several at once.
RECIPES.sparks = {
	light = 1.6,
	skin = function(c, g)
		return {
			strength = 0.82,
			middle = 0.5,
			stops = {
				{ 0, dark(c, 0.86) },
				{ 0.24, Color3.fromRGB(214, 150, 14) },
				{ 0.45, c },
				{ 1, pale(g, 0.4) },
			},
		}
	end,
	build = function(kit)
		kit:Emit({
			Texture = SPARK,
			Rate = 9,
			Lifetime = range(0.12, 0.3),
			Speed = range(0.5, 2),
			Size = kit:Seq({ 0, 0.02, 0.3, 0.13, 1, 0 }),
			Color = colours(WHITE, kit.glow),
			LightEmission = 1,
			RotSpeed = range(-300, 300),
		}, 1)
		local bolts = {}
		for i = 1, 3 do
			bolts[i] = kit:Beam({
				FaceCamera = true,
				LightEmission = 1,
				Segments = 6,
				Color = colours(WHITE, kit.glow, WHITE),
			})
			bolts[i].life = 0
		end
		kit.step = function(dt)
			for _, bolt in bolts do
				bolt.life -= dt
				if bolt.life <= 0 then
					local on = kit.rng:Next() < 0.55
					bolt.beam.Enabled = on
					bolt.life = if on then 0.05 + kit.rng:Next() * 0.09 else 0.06 + kit.rng:Next() * 0.4
					if on then
						local from = kit:Skin(kit.rng:Next(), kit.rng:Next(), 1.02)
						local to = from:Lerp(kit:Skin(kit.rng:Next(), kit.rng:Next(), 1.05), 0.6)
						bolt.a.Position, bolt.b.Position = from, to
						local width = kit.h * (0.02 + 0.035 * kit.rng:Next())
						bolt.beam.Width0, bolt.beam.Width1 = width, width * 0.3
						bolt.beam.CurveSize0 = (kit.rng:Next() - 0.5) * kit.h * 1.1
						bolt.beam.CurveSize1 = (kit.rng:Next() - 0.5) * kit.h * 1.1
					end
				end
			end
		end
	end,
}

RECIPES.snow = {
	light = 0.7,
	reflect = 0.12,
	skin = function(c, g)
		return {
			strength = 0.8,
			middle = 0.68,
			stops = {
				{ 0, Color3.fromRGB(38, 66, 120) },
				{ 0.35, Color3.fromRGB(104, 168, 224) },
				{ 0.7, c },
				{ 1, g },
			},
		}
	end,
	build = function(kit)
		kit:Emit({ -- flakes that come off her and sink
			Texture = SPARK,
			Rate = 11,
			Lifetime = range(1.2, 2.2),
			Speed = range(0.1, 0.5),
			Acceleration = v3(0, -0.55 * kit.h, 0),
			Drag = 1.5,
			Size = kit:Seq({ 0, 0, 0.15, 0.085, 0.8, 0.06, 1, 0 }),
			Color = colours(WHITE, kit.colour),
			LightEmission = 0.5,
			RotSpeed = range(-90, 90),
		}, 1.1)
		kit:Emit({ -- cold breath
			Texture = PUFF,
			Rate = 2.5,
			Lifetime = range(1.4, 2),
			Speed = range(0.1, 0.4),
			Size = kit:Seq({ 0, 0.15, 1, 0.5 }),
			Transparency = curve({ 0, 1, 0.3, 0.86, 1, 1 }),
			Color = colours(WHITE),
			LightEmission = 0.4,
		}, 0.8)
	end,
}

RECIPES.hue = {
	light = 1.2,
	turning = true,
	skin = function()
		return {
			strength = 0.84,
			middle = 0.55,
			stops = {
				{ 0, Color3.fromRGB(70, 30, 110) },
				{ 0.22, Color3.fromRGB(150, 70, 230) },
				{ 0.36, Color3.fromRGB(60, 150, 255) },
				{ 0.5, Color3.fromRGB(60, 220, 150) },
				{ 0.64, Color3.fromRGB(255, 226, 70) },
				{ 0.8, Color3.fromRGB(255, 130, 90) },
				{ 1, Color3.fromRGB(255, 160, 215) },
			},
		}
	end,
	build = function(kit)
		local bows = {}
		local tones = { 0, 0.09, 0.16, 0.36, 0.55, 0.78 }
		for i, tone in tones do -- a rainbow over her back, six bands wide
			bows[i] = kit:Beam({
				FaceCamera = true,
				Segments = 14,
				LightEmission = 0.75,
				Transparency = curve({ 0, 1, 0.18, 0.3, 0.82, 0.3, 1, 1 }),
				Color = colours(Color3.fromHSV(tone, 0.75, 1)),
			})
		end
		kit:Emit({
			Texture = SPARK,
			Rate = 7,
			Lifetime = range(0.6, 1.2),
			Speed = range(0.2, 0.8),
			Size = kit:Seq({ 0, 0, 0.3, 0.11, 1, 0 }),
			LightEmission = 0.9,
			Color = colours(WHITE, kit.glow, kit.colour),
		}, 1.1)
		kit.step = function(_, t)
			for i, bow in bows do
				local r = kit.h * (0.86 - i * 0.055) + kit.size.X * 0.14
				local y = kit.h * (0.12 + 0.03 * sin(t * 1.2))
				local z = kit.size.Z * 0.2
				bow.a.CFrame = cf3(-r, y, z) * CFrame.Angles(0, 0, pi / 2)
				bow.b.CFrame = cf3(r, y, z) * CFrame.Angles(0, 0, -pi / 2)
				bow.beam.CurveSize0, bow.beam.CurveSize1 = r * 1.33, r * 1.33
				bow.beam.Width0, bow.beam.Width1 = kit.h * 0.056, kit.h * 0.056
			end
		end
	end,
}

-- The rarest thing one meets of an evening: her own pattern in three golds, dark in the folds, pale on the belly.
RECIPES.metal = {
	light = 2.2,
	sheen = true,
	reflect = 0.1, -- on smooth plastic: the material Metal turns her brown, and more of it washes the pattern out
	skin = function()
		return {
			strength = 0.94,
			middle = 0.56,
			hue = true,
			stops = {
				{ 0, Color3.fromRGB(150, 76, 6) },
				{ 0.2, Color3.fromRGB(202, 110, 8) },
				{ 0.4, Color3.fromRGB(226, 140, 14) },
				{ 0.56, Color3.fromRGB(246, 176, 34) },
				{ 0.72, Color3.fromRGB(255, 210, 88) },
				{ 0.88, Color3.fromRGB(255, 226, 128) },
				{ 1, Color3.fromRGB(255, 240, 188) },
			},
		}
	end,
	build = function(kit)
		kit:Emit({ -- a glint here and there
			Sprite = "glint",
			Rate = 5,
			Lifetime = range(0.4, 0.8),
			Speed = range(0, 0.05),
			Size = kit:Seq({ 0, 0, 0.5, 0.13, 1, 0 }),
			Color = colours(WHITE, kit.glow),
			LightEmission = 1,
			RotSpeed = range(-30, 30),
			LockedToPart = true,
		}, 1.1)
	end,
}

RECIPES.smoke = {
	light = 1.4,
	skin = function(c, g)
		return {
			strength = 0.9,
			middle = 0.47,
			stops = {
				{ 0, dark(c, 0.55) },
				{ 0.45, c },
				{ 0.72, Color3.fromRGB(78, 52, 130) },
				{ 0.92, g },
				{ 1, pale(g, 0.5) },
			},
		}
	end,
	build = function(kit)
		kit:Emit({
			Texture = PUFF,
			Rate = 13,
			Lifetime = range(0.9, 1.6),
			Speed = range(0.2, 0.7),
			Acceleration = v3(0, 0.8 * kit.h, 0),
			Drag = 1,
			Size = kit:Seq({ 0, 0.22, 0.5, 0.42, 1, 0.12 }),
			Transparency = curve({ 0, 1, 0.2, 0.45, 1, 1 }),
			Color = colours(Color3.fromRGB(74, 46, 130), Color3.fromRGB(20, 14, 34)),
			LightEmission = 0,
			LightInfluence = 0.3,
			RotSpeed = range(-40, 40),
		}, 0.85)
		kit:Emit({
			Texture = SPARK,
			Rate = 5,
			Lifetime = range(0.7, 1.2),
			Speed = range(0.2, 0.6),
			Acceleration = v3(0, 0.9 * kit.h, 0),
			Size = kit:Seq({ 0, 0.09, 1, 0 }),
			Color = colours(kit.glow),
			LightEmission = 1,
		}, 0.9)
	end,
}

RECIPES.sugar = {
	light = 0.6,
	reflect = 0.08,
	skin = function(c, g)
		return {
			strength = 0.82,
			middle = 0.57,
			stops = {
				{ 0, Color3.fromRGB(150, 36, 96) },
				{ 0.32, Color3.fromRGB(240, 96, 160) },
				{ 0.55, c },
				{ 0.74, pale(c, 0.72) },
				{ 0.88, g },
				{ 1, WHITE },
			},
		}
	end,
	build = function(kit)
		local tones = {
			Color3.fromRGB(120, 235, 200),
			Color3.fromRGB(255, 226, 96),
			Color3.fromRGB(255, 110, 170),
			Color3.fromRGB(120, 190, 255),
		}
		-- Sprinkles: they lie on her back and hop when she does.
		kit:Shards(12, 0.05, nil, Enum.Material.SmoothPlastic, function(i, t, at)
			local u, w = (i * 0.618) % 1, (i * 0.317) % 1
			local spot = kit:Skin(0.5 + (u - 0.5) * 0.5, 0.6 + 0.36 * w, 1.01)
			local up = max(0, sin(t * 2.4 + i * 1.7)) ^ 6 * 0.12 * kit.h
			return cf3(spot + v3(0, up, 0)) * CFrame.Angles(i, i * 2.1 + up * 9, i * 1.3) * at
		end, v3(0.42, 0.42, 1.3), tones)
		kit:Emit({
			Texture = SPARK,
			Rate = 5,
			Lifetime = range(0.5, 0.9),
			Speed = range(0.1, 0.4),
			Size = kit:Seq({ 0, 0, 0.3, 0.09, 1, 0 }),
			Color = colours(WHITE, pale(kit.colour, 0.4)),
			LightEmission = 0.7,
		}, 1.05)
	end,
}

-- A tail of fire that hangs behind her and stretches when she runs or falls.
RECIPES.trail = {
	light = 1.4,
	skin = function(c, g)
		return {
			strength = 0.86,
			middle = 0.6,
			stops = {
				{ 0, Color3.fromRGB(10, 14, 60) },
				{ 0.38, dark(c, 0.35) },
				{ 0.62, c },
				{ 0.84, Color3.fromRGB(128, 170, 255) },
				{ 1, g },
			},
		}
	end,
	build = function(kit)
		local tails = {}
		for i = 1, 3 do
			tails[i] = kit:Beam({
				FaceCamera = true,
				Segments = 12,
				LightEmission = 1,
				Transparency = curve({ 0, 0.25, 0.6, 0.55, 1, 1 }),
				Color = if i == 2
					then colours(kit.glow, kit.glow, kit.colour)
					else colours(kit.glow, kit.colour, kit.colour),
			})
			tails[i].at = v3(0, 0, 0)
		end
		kit:Emit({
			Texture = SPARK,
			Rate = 16,
			Lifetime = range(0.5, 1),
			Speed = range(0.2, 1),
			Size = kit:Seq({ 0, 0.15, 1, 0 }),
			Color = colours(WHITE, kit.glow, kit.colour),
			LightEmission = 1,
		}, 0.6)
		kit.step = function(dt, t)
			local force = kit.force
			for i, tail in tails do
				local side = i - 2
				local goal = v3(
					side * 0.18 + force.X * 0.5,
					0.3 + force.Y * 0.6 + 0.08 * sin(t * 3 + i),
					0.75 + max(0, force.Z) * 0.75
				)
				tail.at += (goal - tail.at) * (1 - math.exp(-dt * 7))
				local from =
					v3(side * kit.size.X * 0.16, kit.h * (0.55 + 0.06 * (1 - side * side)), kit.size.Z * 0.22)
				local to = from + tail.at * kit.h * (if side == 0 then 1.25 else 0.95)
				tail.a.CFrame = CFrame.lookAt(from, to) * CFrame.Angles(0, pi / 2, 0)
				tail.b.CFrame = CFrame.lookAt(to, to + (to - from))
					* CFrame.Angles(0.25 * sin(t * 4 + i), pi / 2, 0)
				tail.beam.CurveSize0, tail.beam.CurveSize1 = kit.h * 0.4, kit.h * 0.35 * sin(t * 4 + i * 2)
				tail.beam.Width0 = kit.h * (if side == 0 then 0.34 else 0.2)
				tail.beam.Width1 = 0
			end
		end
	end,
}

RECIPES.ribbons = {
	light = 1.3,
	turning = true,
	skin = function(c, g)
		return {
			strength = 0.84,
			middle = 0.52,
			stops = {
				{ 0, Color3.fromRGB(18, 24, 74) },
				{ 0.24, Color3.fromRGB(40, 120, 160) },
				{ 0.46, c },
				{ 0.8, g },
				{ 1, pale(g, 0.6) },
			},
		}
	end,
	build = function(kit)
		-- The curtains themselves are Wear.COATS.ribbons.
		kit:Emit({
			Texture = SPARK,
			Rate = 6,
			Lifetime = range(1, 1.8),
			Speed = range(0.1, 0.4),
			Acceleration = v3(0, 0.35 * kit.h, 0),
			Size = kit:Seq({ 0, 0, 0.3, 0.09, 1, 0 }),
			Color = colours(kit.colour, kit.glow),
			LightEmission = 1,
		}, 1.15)
	end,
}

RECIPES.embers = {
	light = 1.8,
	flicker = true,
	skin = function(c, g)
		return { -- coal with fire in the cracks: the hollows are the bright part
			strength = 0.92,
			eyes = 0.1,
			stops = {
				{ 0, pale(g, 0.3) },
				{ 0.24, g },
				{ 0.34, c },
				{ 0.46, Color3.fromRGB(92, 24, 18) },
				{ 0.66, Color3.fromRGB(58, 34, 34) },
				{ 0.88, Color3.fromRGB(110, 72, 62) },
				{ 1, g },
			},
		}
	end,
	build = function(kit)
		kit:Emit({
			Texture = SPARK,
			Rate = 16,
			Lifetime = range(0.8, 1.7),
			Speed = range(0.3, 1),
			Acceleration = v3(0, 1.1 * kit.h, 0),
			Drag = 0.8,
			Size = kit:Seq({ 0, 0.1, 0.6, 0.07, 1, 0 }),
			Color = colours(pale(kit.glow, 0.4), kit.glow, kit.colour),
			LightEmission = 1,
			SpreadAngle = Vector2.new(35, 35),
		}, 0.9)
		kit:Emit({
			Texture = PUFF,
			Rate = 3,
			Lifetime = range(1.2, 1.8),
			Speed = range(0.2, 0.5),
			Acceleration = v3(0, 0.7 * kit.h, 0),
			Size = kit:Seq({ 0, 0.12, 1, 0.42 }),
			Transparency = curve({ 0, 1, 0.3, 0.75, 1, 1 }),
			Color = colours(Color3.fromRGB(60, 44, 44)),
		}, 0.5)
	end,
}

RECIPES.glass = {
	light = 1,
	reflect = 0.3,
	clear = 0.28,
	turning = true,
	skin = function(c, g)
		return {
			strength = 0.86,
			stops = {
				{ 0, Color3.fromRGB(94, 84, 190) },
				{ 0.35, Color3.fromRGB(130, 200, 255) },
				{ 0.55, c },
				{ 0.75, g },
				{ 0.9, Color3.fromRGB(255, 240, 170) },
				{ 1, WHITE },
			},
		}
	end,
	build = function(kit)
		kit:Emit({ -- splinters of light in all colours
			Sprite = "glint",
			Rate = 7,
			Lifetime = range(0.6, 1.1),
			Speed = range(0.05, 0.2),
			Size = kit:Seq({ 0, 0, 0.4, 0.15, 1, 0 }),
			Color = colours(
				Color3.fromRGB(255, 150, 200),
				Color3.fromRGB(255, 225, 130),
				Color3.fromRGB(140, 240, 190),
				Color3.fromRGB(130, 200, 255),
				Color3.fromRGB(200, 150, 255)
			),
			LightEmission = 0.9,
			RotSpeed = range(-40, 40),
		}, 1.2)
		kit:Emit({
			Texture = SPARK,
			Rate = 6,
			Lifetime = range(0.3, 0.6),
			Speed = range(0, 0.2),
			Size = kit:Seq({ 0, 0, 0.5, 0.2, 1, 0 }),
			Color = colours(WHITE),
			LightEmission = 1,
			RotSpeed = range(60, 160),
		}, 1.05)
	end,
}
Looks.RECIPES = RECIPES

-- ─── The kit a recipe builds with ────────────────────────────────────────────────────

local Kit = {}
Kit.__index = Kit

function Kit:Seq(list: { number }): NumberSequence
	return curve(list, self.h)
end

-- A point on an egg around the body: u around (0.5 = above the middle), w from front to back, r how far out.
function Kit:Skin(u: number, w: number, r: number): Vector3
	local around, along = (u - 0.5) * TAU, (w - 0.5) * pi
	local size = self.size
	return v3(
		sin(around) * cos(along) * size.X * 0.42 * r,
		size.Y * 0.5 + cos(around) * cos(along) * size.Y * 0.44 * r,
		sin(along) * size.Z * 0.42 * r
	)
end

-- small: one thin glitter and nothing else, for those who are not among the nearest.
function Kit:Emit(props, box: number)
	if self.small and #self.emitters > 0 then
		return
	end
	local part = self.volume
	if not part or box ~= 1 then
		part = Instance.new("Part")
		part.Name = "Volume"
		part.Transparency = 1
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
		part.Size = v3(self.size.X * 0.85, self.size.Y * 0.85, self.size.Z * 0.8) * box
		part.Parent = self.folder
		table.insert(self.volumes, part)
		if box == 1 then
			self.volume = part
		end
	end
	local emitter = Instance.new("ParticleEmitter")
	emitter.Shape = Enum.ParticleEmitterShape.Sphere
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	emitter.Transparency = curve(FADE)
	emitter.LightInfluence = 0
	for key, value in props do
		if key ~= "Sprite" then
			(emitter :: any)[key] = value
		end
	end
	if props.Sprite then
		local stage = self.critter.world:Stage()
		emitter.Texture = SPARK
		if stage and stage.Fx then
			stage.Fx:Sprite(emitter, props.Sprite)
		end
	end
	if props.Sprite or props.Texture == SPARK then
		local peak = 0
		for _, key in emitter.Size.Keypoints do
			peak = max(peak, key.Value)
		end
		table.insert(self.glitter, { emitter = emitter, size = emitter.Size, peak = peak, share = 1 })
	end
	local speed = emitter.Speed
	emitter.Speed = range(speed.Min * self.h, speed.Max * self.h)
	emitter.Rate = emitter.Rate * self.thin
	emitter.Parent = part
	table.insert(self.emitters, emitter)
end

function Kit:Beam(props): any
	if self.small then
		return {} -- nothing moves it then
	end
	if not self.origin then -- where she stands: the ends of all ribbons are measured from here
		local origin = Instance.new("Part")
		origin.Name = "Origin"
		origin.Transparency = 1
		origin.Anchored = true
		origin.CanCollide, origin.CanTouch, origin.CanQuery, origin.CastShadow = false, false, false, false
		origin.Size = v3(0.05, 0.05, 0.05)
		origin.Parent = self.folder
		self.origin = origin
	end
	local one =
		{ a = Instance.new("Attachment"), b = Instance.new("Attachment"), beam = Instance.new("Beam") }
	one.a.Name, one.b.Name = "RibbonA", "RibbonB"
	one.a.Parent, one.b.Parent = self.origin, self.origin
	local beam = one.beam
	beam.LightInfluence = 0
	beam.Attachment0, beam.Attachment1 = one.a, one.b
	for key, value in props do
		beam[key] = value
	end
	beam.Parent = self.folder
	return one
end

-- count small parts that `where(i, t, IDENTITY)` puts around her.
function Kit:Shards(
	count: number,
	size: number,
	colour: Color3?,
	material,
	where,
	form: Vector3?,
	tones: { Color3 }?
)
	if self.small then
		return
	end
	local parts = {}
	for i = 1, count do
		local part = Instance.new("Part")
		part.Name = "Bit"
		local round = Instance.new("SpecialMesh") -- no corners: up close a block is only a block
		round.MeshType = Enum.MeshType.Sphere
		round.Parent = part
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
		part.Material = material
		local own = if tones then tones[(i - 1) % #tones + 1] else colour or WHITE
		part.Color = if material == Enum.Material.Neon then Glow.colour(own, true) else own
		part.Size = (form or v3(0.55, 1.9, 0.55)) * size * self.h
		part.Parent = self.folder
		parts[i] = part
	end
	table.insert(self.shards, { parts = parts, where = where })
end

-- ─── On a critter ────────────────────────────────────────────────────────────────────

function Looks.new(critter)
	return setmetatable({ critter = critter, coat = nil, kits = {}, backs = {}, level = "full" }, Looks)
end

function Looks:Coat(coat)
	self.coat = coat
	self:_clear()
end

-- The colour of a patch of her skin in this coat (eyelids).
function Looks:Tint(colour: Color3): Color3
	if not self.painted or not self.look then
		return colour
	end
	local light = colour.R * 0.3 + colour.G * 0.55 + colour.B * 0.15
	local stops = self.look.stops
	for s = 2, #stops do
		if light <= stops[s][1] then
			local a, b = stops[s - 1], stops[s]
			return colour:Lerp(a[2]:Lerp(b[2], (light - a[1]) / (b[1] - a[1])), self.look.strength)
		end
	end
	return colour
end

local function megaSkin(colour: Color3, glow: Color3)
	-- Her own colours, deeper; only what was nearly white glows (colour and glow mixed half and half turn to mud).
	return {
		strength = 0.5,
		stops = {
			{ 0, dark(colour, 0.8) },
			{ 0.42, colour },
			{ 0.7, pale(colour, 0.35) },
			{ 0.82, pale(glow, 0.5) },
			{ 1, pale(glow, 0.7) },
		},
	}
end

-- What a coat does to the colours of a body (Kept.ramp).
function Looks.skin(coat: any): any
	local recipe = RECIPES[coat.look]
	return recipe and recipe.skin(coat.colour, coat.glow)
end

function Looks:_back()
	for _, back in self.backs do
		back()
	end
	table.clear(self.backs)
end

-- Dresses the mesh; called whenever there is a new one or the coat has changed. The colours she has stay until the new ones are
-- painted; painted ahead (Critters.Ahead) they are there at once.
function Looks:Paint()
	local critter = self.critter
	local mesh = critter.mesh
	if not mesh then
		return
	end
	local puppet, rig = critter.puppet, critter.rig
	local coat = self.coat
	local recipe = coat and RECIPES[coat.look]
	local look = recipe and Looks.skin(coat)
	local had = self.backs
	self.backs, self.painted, self.look = {}, false, look
	if puppet then
		if not critter.worn then -- a stuff keeps its own shine, and cloth has none in any weather
			mesh.Reflectance = if recipe
					and recipe.reflect
					and mesh.Material ~= Shapes.CLOTH
				then recipe.reflect
				else 0
		end
		self.clear = if critter.worn then 0 else recipe and recipe.clear or 0
		mesh.Transparency = if critter.hidden then 1 else self.clear
		local done = {}
		for _, one in puppet.parts do
			local from = one.from
			if done[from] then
				continue
			end
			done[from] = true
			if not look then
				puppet:Paint(from)
				continue
			end
			local kept = critter.world.meshes:Kept(from)
			if kept then
				local function put(frames, ramp)
					if critter.mesh == mesh and self.coat == coat then
						self.painted = true
						puppet:Paint(from, frames, ramp)
					end
				end
				table.insert(self.backs, critter.world.skins:Over(from.key, kept, coat.id, look, put))
			end
		end
	else
		mesh.TextureID = "rbxassetid://" .. rig.body.texture
		mesh.Reflectance = recipe and recipe.reflect or 0
		mesh.Material = recipe and recipe.material or Enum.Material.SmoothPlastic
		self.clear = recipe and recipe.clear or 0
		mesh.Transparency = if critter.hidden then 1 else self.clear
		local name = coat and coat.id
		if not look and critter.form == 4 then -- the workshop's megas have a body of their own
			name, look = "mega", megaSkin(critter.row.colour, critter.row.glow)
			self.look = look
		end
		if look then
			local function put(content)
				if critter.mesh == mesh and self.look == look then
					self.painted = true
					(mesh :: any).TextureContent = content
				end
			end
			table.insert(self.backs, critter.world.skins:Get(rig.form, name, look, put))
		end
	end
	for _, back in had do -- only now: what stays the same is not let go of and asked for again
		back()
	end
end

function Looks:_clear()
	for _, kit in self.kits do
		kit.folder:Destroy()
	end
	table.clear(self.kits)
	if self.light then
		self.light:Destroy()
		self.light = nil
	end
	if self.spot then
		self.spot:Destroy()
		self.spot = nil
	end
end

function Looks:_build(recipe, colour: Color3, glow: Color3)
	local critter = self.critter
	local folder = Instance.new("Folder")
	folder.Name = "Look"
	folder.Parent = critter.model
	local size = critter.rig.size * critter.body.k
	local kit = setmetatable({
		critter = critter,
		folder = folder,
		h = critter.height,
		size = size,
		reach = max(size.X, size.Z * 0.8, size.Y * 0.8),
		colour = colour,
		glow = glow,
		rng = critter.world.rng,
		small = critter.glow < 2,
		thin = critter.world:Thin() * (if critter.glow < 2 then 0.4 else 1),
		volumes = {},
		emitters = {},
		glitter = {},
		shards = {},
		force = Vector3.zero,
	}, Kit)
	recipe.build(kit)
	if kit.small then
		kit.step = nil
	end
	self.kits[#self.kits + 1] = kit
	if recipe.light and not kit.small then
		local light = Instance.new("PointLight")
		light.Color = glow
		light.Brightness = recipe.light
		light.Range = math.clamp(critter.height * 1.9, 6, 60)
		light.Shadows = false
		if recipe.sheen then -- it has a place of its own to wander about
			local spot = Instance.new("Attachment")
			spot.Name = "Sheen"
			spot.Parent = critter:Anchor("back").Parent
			light.Range = math.clamp(critter.height * 1.1, 4, 40)
			light.Parent = spot
			self.spot = spot
		else
			light.Parent = critter:Anchor("back")
		end
		self.light = light
		self.recipe = recipe
	end
end

function Looks:Level(level: string)
	self.level = level
	self:_clear()
	local critter = self.critter
	if level == "off" or critter.gone or critter.hidden then
		return
	end
	self.height = critter.height
	local coat = self.coat
	if coat and critter.glow > 0 then
		self:_build(RECIPES[coat.look], coat.colour, coat.glow)
	end
end

-- A giant's glitter before the lens of a kitten would be as large as a tree.
function Looks:_glitter()
	local critter = self.critter
	if critter.portrait then
		return
	end
	local eye = critter.place:PointToObjectSpace(critter.world.eye)
	for _, kit in self.kits do
		local far = (eye - v3(0, kit.h * 0.5, 0)).Magnitude - kit.reach * 0.5
		for _, one in kit.glitter do
			local on = far > CLOSE
			if one.emitter.Enabled ~= on then
				one.emitter.Enabled = on
			end
			local share = math.min(1, CAP * max(far, CLOSE) / max(one.peak, 1e-3))
			if on and math.abs(share / one.share - 1) > 0.2 then
				one.share = share
				local keys = {}
				for i, key in one.size.Keypoints do
					keys[i] = NumberSequenceKeypoint.new(key.Time, key.Value * share)
				end
				one.emitter.Size = NumberSequence.new(keys)
			end
		end
	end
end

-- Light that wanders over her every few seconds, from the hip over the back to the cheek.
function Looks:_sheen(kit: any, t: number)
	local u = (t % WANDER) / SWEEP
	local light = self.light
	if u >= 1 then
		light.Brightness = 0
		return
	end
	light.Brightness = self.recipe.light * sin(pi * u)
	local at = v3((u - 0.5) * 1.5 * kit.size.X, kit.h * (0.35 + 0.75 * u), -kit.size.Z * (0.35 + 0.35 * u))
	self.spot.Position = self.critter.hitLocal:PointToObjectSpace(at)
end

function Looks:Step(dt: number)
	if #self.kits == 0 then
		return
	end
	local critter = self.critter
	local b = critter.body
	-- Grown a lot: the effect is made again at the new size.
	if math.abs(critter.height / self.height - 1) > 0.2 then
		self:Level(self.level)
	end
	local t = b.t
	local body = b.ro * b.k
	for _, kit in self.kits do
		kit.force = b.force
		local base = cf3(body)
		for _, volume in kit.volumes do
			critter:_put(volume, base * cf3(critter.rig.centre * b.k))
		end
		for _, shard in kit.shards do
			for i, part in shard.parts do
				critter:_put(part, base * shard.where(i, t, CFrame.identity))
			end
		end
		if kit.origin then
			critter:_put(kit.origin, base)
		end
		if kit.step then
			kit.step(dt, t)
		end
	end
	self.look4 = (self.look4 or 0) - dt
	if self.look4 <= 0 then
		self.look4 = 0.25
		self:_glitter()
	end
	local light, recipe = self.light, self.recipe
	if light and recipe.sheen then
		self:_sheen(self.kits[1], t)
	elseif light and recipe.flicker then
		light.Brightness = recipe.light * (0.8 + 0.25 * sin(t * 11) + 0.15 * sin(t * 17.3))
	elseif light and recipe.turning then
		light.Color = Color3.fromHSV((t * 0.06) % 1, 0.45, 1)
	end
end

-- While she is a ball of light nothing of this shows.
function Looks:Hide(hidden: boolean)
	local critter = self.critter
	if critter.puppet then
		critter.puppet:Hide(hidden, self.clear)
	elseif critter.mesh then
		critter.mesh.Transparency = if hidden then 1 else self.clear or 0
	end
	self:Level(self.level)
end

function Looks:Destroy()
	self:_clear()
	self:_back()
end

return Looks
