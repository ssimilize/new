--[[
	Fighter: one monster of the picture, in whatever body it has now, with its stars and its lights. All places are those of
	the picture (Stand).

		Fighter.new(ctx, stand, { line, stuff, coat, own, folder }) -> fighter
		fighter:Wear({ line, stuff, coat })        another one of the team stands here now
		fighter:Want(size)                         fetches these bodies before they are needed: 0 to size
		fighter:Set(size, home, turn)              is that size there, at once
		fighter:Pop(size, home, turn)              big's pop: 60 ms squash, too tall at 160, settled at 340; down leaves a golden skin
		fighter.pose = { at, turn, pitch, roll, spin, press, mid } | nil      a clash moves it (Clashes); nil = at home
		fighter:Act(name, seconds)                 an act of its body      fighter:Jolt()      a hiccup
		fighter.hint = 0.7 | nil                   pressed flat (or stretched) as long as it stands at home: it gives itself away
		fighter.lift = studs                       it hangs so high over its place (nil, 0 = it stands)
		fighter.eager = 0 to 1 | nil               it dances on its toes like a boxer until they run; fighter.toes = the step it is at, in beats
		fighter.near = 0.3 | nil                   it stands so much nearer to the lens than its place
		fighter:Ghost(colour, see, was?) -> model | nil    its outline as it is now (or `was`), for whoever takes it: place and destroy it
		fighter.keeps = true                       its body of now is kept in fighter.before when it pops
		fighter:Stars(count)                       how many circle its head        fighter:Lights(count) how many lights circle it
				fighter:Step(dt, eye)                      fighter:Destroy()
		fighter.body, .size, .tall (studs right now), .at      fighter:Head(), fighter:Mouth(), fighter:Brow() (a little above its eyes), fighter:Mark(name)

	tall is the top of its head, whatever its family (Places.head), and at is where its face is: its body may be larger and stand back.
	Under it lies a patch of light: golden mine, blue the other one; a friend's is a cream-coloured hoop, so that nobody has to tell
	gold from cream.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Mark = require(script.Parent.Mark)
local Places = require(ReplicatedStorage.Systems.Ring.Places)
local Track = require(script.Parent.Track)

local at = Track.at
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local rad, pi, sin, cos = math.rad, math.pi, math.sin, math.cos
local AWAY = CFrame.new(0, -9000, 0)
local GOLD = Color3.fromRGB(255, 200, 60)
local KEEPS = { Bone = true, Motor6D = true, Weld = true, WeldConstraint = true } -- what holds a body together
local SKIN = 0.18 -- seconds the old outline hangs in the air
local NEAREST = 0.8 -- of the way from the lens to it: nearer than that none of its lights comes
local TOES = { 0.1, 0.06, 0.032, 0.013 } -- how high it dances, of its height: a kitten hops, a hill only sways
local TOP = 0.93 -- of the half picture: so high reaches a head at most while it grows
local PATCH = {
	own = Color3.fromRGB(255, 196, 40),
	friend = Color3.fromRGB(255, 236, 178),
	foe = Color3.fromRGB(70, 150, 255),
}
local POOL, CLEAR = 1.05, 0.12 -- the patch: how wide (half), of its height, and how clear in its middle. It melts into the grass

local Fighter = {}
Fighter.__index = Fighter
Fighter.POP = 0.16
Fighter.SETTLE = 0.44

function Fighter.new(ctx, stand, options)
	local self = setmetatable({
		dance = 0,
		ctx = ctx,
		stand = stand,
		own = options.own,
		patch = options.patch or if options.own then "own" else "foe",
		folder = options.folder,
		ribbon = options.ribbon,
		size = 0,
		home = Vector3.zero,
		turn = 0,
		at = Vector3.zero,
		tall = 2,
		pose = nil :: any,
		pop = nil :: any,
		t = 0,
		stars = {},
		lights = {},
		starCount = 0,
		lightCount = 0,
		skins = {},
	}, Fighter) :: any
	self:Wear(options)
	self:_light()
	return self
end

-- A soft pool, no disc with an edge: in the bright sun of the engine flat neon was a yellow hole in the meadow (bus 3).
-- It says who is who, and where the smallest one stands in rain and dusk.
function Fighter:_light()
	local plate, pool = Instance.new("Part"), Instance.new("Decal")
	plate.Name, plate.Transparency = "Patch", 1
	plate.Anchored, plate.CanCollide, plate.CanQuery, plate.CanTouch, plate.CastShadow =
		true, false, false, false, false
	plate.CFrame = AWAY
	pool.Face, pool.Color3, pool.Transparency = Enum.NormalId.Top, PATCH[self.patch], CLEAR
	self.stand.stage.Fx:Sprite(pool, if self.patch == "friend" then "wave" else "glow")
	pool.Parent = plate
	plate.Parent = self.folder
	self.plate = plate
end

-- It lies on the ground as the ground is, below whoever jumps, and gets smaller when they are high up.
function Fighter:_shine(at_: Vector3)
	local stand, tall = self.stand, self.tall
	local wide = tall * math.clamp(1 - at_.Y / (tall * 4), 0.4, 1)
	local flat = V(at_.X, 0, at_.Z)
	if self.lit and (self.lit - flat).Magnitude < 0.01 * tall and self.litWide == wide then
		return
	end
	self.lit, self.litWide = flat, wide
	local r = wide * 0.5
	local east = stand:World(flat + V(r, 0, 0)) - stand:World(flat - V(r, 0, 0))
	local south = stand:World(flat + V(0, 0, r)) - stand:World(flat - V(0, 0, r))
	local middle, up = stand:World(flat), south:Cross(east).Unit
	self.plate.Size = V(2 * POOL * wide, 0.05, 2 * POOL * wide)
	self.plate.CFrame = CFrame.fromMatrix(middle + up * (0.012 * wide), east.Unit, up)
end

-- Another body, another head.
function Fighter:_measure()
	local rig = self.body.rig
	if rig ~= self.rig then
		self.rig = rig
		self.face = Places.head(rig.kit and rig.kit.data, rig.kit and rig.kit.leg)
	end
	return self.face
end

-- tall: so high shall the top of its head be.
function Fighter:_resize(tall: number)
	self.body:Resize(tall * self:_measure().fit, 0)
end

function Fighter:Wear(row)
	local before = self.body
	self.line, self.stuff, self.coat = row.line, row.stuff, row.coat or nil
	self.body = self.ctx.Critters.New({
		line = self.line,
		form = self.size + 1,
		size = Places.studs(self.size),
		stuff = self.stuff,
		coat = self.coat,
		still = true,
		own = true, -- both are what one looks at: full bodies first
		quiet = true,
		detail = "full",
	})
	self:_resize(self.tall)
	self.body:Place(self.stand:Frame(C(self.at)))
	if self.rival then
		self:Watch(self.rival)
	end
	self:_badge() -- off the old body before that goes
	if before then
		before:Destroy()
	end
	self:Want(self.want or self.size)
end

-- Who is who: a ribbon round the neck, or what the meadow has left in the fur of a wild one (Mark).
function Fighter:_badge()
	if self.unbadge then
		self.unbadge()
		self.unbadge = nil
	end
	if self.ribbon then
		self.body:Dress({ scarf = self.ribbon })
	else
		self.unbadge = Mark.wild(self.ctx, self.body, self.stuff)
	end
end

function Fighter:Want(size: number)
	self.want, self.again = size, 25
	for form = 1, size + 1 do
		self.ctx.Critters.Preload(self.line, form, self.stuff)
	end
end

function Fighter:Watch(rival)
	self.rival = rival
	self.body:LookAt(function()
		local pose = self.pose
		return self.stand:World(
			Places.gaze(
				self.at + V(0, self.tall * 0.75, 0),
				rival.at + V(0, rival.tall * 0.75, 0),
				pose and pose.turn or self.turn
			)
		)
	end)
end

-- Is the body it wants there, and not an egg?
function Fighter:Ready(): boolean
	return self.body.mesh ~= nil
end

function Fighter:Set(size: number, home: Vector3, turn: number)
	self.size, self.home, self.turn, self.at = size, home, turn, home
	self.tall = Places.studs(size)
	self.pop, self.pose = nil, nil
	self.body:Pop(size + 1)
	self:_resize(self.tall)
end

function Fighter:Act(name: string, seconds: number?)
	return self.body:Do(name, { seconds = seconds })
end

-- A copy does not have the pose of its bones: it stood there torn to pieces, a hat above the picture and a leg beside it (bus 6).
local function pose(from: any, to: any)
	for _, bone in from:GetChildren() do
		local twin = if bone:IsA("Bone")
				or bone:IsA("BasePart")
				or bone:IsA("Model")
			then to:FindFirstChild(bone.Name)
			else nil
		if twin then
			if bone:IsA("Bone") then
				twin.Transform = bone.Transform
			end
			pose(bone, twin)
		end
	end
end

local BURNS = 0.55 -- neon shines twice as bright as its colour: so much of it is that colour (design/engine-facts.md)

function Fighter:Ghost(colour: Color3, see: number, was: any?): any
	local model = was or self.body.model
	local ok, copy = pcall(function()
		return model:Clone()
	end)
	if not ok or not copy then
		return nil
	end
	pose(model, copy)
	colour = Color3.new(colour.R * BURNS, colour.G * BURNS, colour.B * BURNS)
	for _, piece in copy:GetDescendants() do
		-- What nobody sees on the body, its root and its sleeping effects, is not in its outline either.
		if piece:IsA("BasePart") and piece.Transparency < 0.9 then
			piece.Material, piece.Color, piece.Transparency = Enum.Material.Neon, colour, see
			piece.Anchored, piece.CastShadow = true, false
			if piece:IsA("MeshPart") then
				piece.TextureID = ""
			end
		elseif not KEEPS[piece.ClassName] then
			piece:Destroy()
		end
	end
	copy.Parent = self.folder
	return copy
end

-- The old outline, thin and golden, for 180 ms; then it is dust.
function Fighter:_skin()
	local copy = self:Ghost(GOLD, 0.55)
	if copy then
		table.insert(self.skins, { model = copy, t = 0, at = self.at, tall = self.tall })
	end
end

function Fighter:_keep()
	if self.before then
		self.before:Destroy()
		self.before = nil
	end
	if self.keeps then
		self.before = self:Ghost(GOLD, 0.55)
		if self.before then
			self.before.Parent = nil
		end
	end
end

function Fighter:Pop(size: number, home: Vector3, turn: number)
	local was = self.size
	self.pop = {
		t = 0,
		from = was,
		to = size,
		start = self.at,
		tall = self.tall,
		turn = self.turn,
		up = size > was,
		landed = false,
	}
	self.body:Stop()
	self.pose, self.hint = nil, nil
	self.size, self.home, self.turn = size, home, turn
	if size == was then
		self.pop.same = true
		return
	end
	self:_keep()
	if size < was then
		self:_skin()
		self:_swap()
	end
end

function Fighter:_swap()
	local pop = self.pop
	pop.swapped = true
	self.body:Pop(pop.to + 1) -- while the new one is still made it wears the old one, at the height told here
	self.ctx.Stage.Moment(
		"size",
		self.stand:World(pop.start),
		{ body = pop.to, was = pop.from, stuff = self.stuff, line = self.line }
	)
end

function Fighter:_popping(dt: number): any
	local pop, stage = self.pop, self.stand.stage
	pop.t += dt
	local t = pop.t
	local h0, h1 = pop.tall, Places.studs(pop.to)
	if pop.same then -- it stays as it is: a hop on the spot
		if t >= 0.3 then
			self.pop = nil
			return nil
		end
		local u = t / 0.3
		return {
			at = pop.start:Lerp(self.home, u) + V(0, 0.18 * h1 * Track.arc(u), 0),
			turn = self.turn,
			press = at(t, { 0, 0.85, 0.12, 1.12, 0.26, 0.9, 0.3, 1 }),
		}
	end
	if t >= 0.06 and not pop.swapped then
		self:_swap()
	end
	if t >= 0.22 and not pop.landed then
		pop.landed = true
		if pop.up then
			stage.Fx:Burst("land", self.home, { size = h1 / 8 })
			stage.Fx:Wave(self.home, { size = h1 / 9 })
			stage.Camera:Shake(0.05 + 0.13 * pop.to, self.home)
			stage.Camera:Kick({ fov = 1 + pop.to })
		else
			stage.Fx:Burst("dust", self.home, { size = 0.5 + h1 / 10 })
		end
	end
	if t >= Fighter.SETTLE then
		self.pop = nil
		self.tall = h1
		self:_resize(h1)
		return nil
	end
	local tall, press, hop
	if pop.up then
		tall = if t < 0.06
			then h0
			else at(t, { 0.06, h0 * 1.1, "out", 0.16, h1 * 1.15, 0.27, h1 * 0.98, 0.34, h1 })
		press = if t < 0.06
			then at(t, { 0, 1, "out", 0.06, 0.82 })
			else at(
				t,
				{ 0.06, 0.9, "out", 0.14, 1.12, "in", 0.23, 0.98, "out", 0.28, 0.86, 0.36, 1.05, 0.44, 1 }
			)
		hop = 0.12 * h1 * Track.arc((t - 0.06) / 0.17)
	else
		-- Out of the skin falls somebody very small, and bounces once more.
		tall = h1
		press = at(t, { 0, 1.35, 0.17, 1.2, "out", 0.22, 0.55, 0.29, 1.2, 0.37, 0.88, 0.44, 1 })
		hop = at(t, { 0, h0 * 0.28, "in", 0.18, 0 }) + 0.45 * h1 * Track.arc((t - 0.22) / 0.14)
	end
	local go = at(t, { 0.05, 0, "both", 0.22, 1 })
	-- She pops while they already run at each other: then she lands in the clash.
	local home, turn = self.home, self.turn
	if self.pose then
		home, turn = self.pose.at, self.pose.turn
	end
	local place = pop.start:Lerp(home, go)
	local y = math.max(0, place.Y * (1 - go)) + hop
	if self.lens and not self.pose then
		-- It grows as fast as it gets away from the lens, and never out of the picture: one sees the whole of it from the first moment.
		local roof = Places.roof(self.lens, -place.Z, TOP)
		if pop.up and tall * press > roof then
			tall = math.max(h0, roof / press)
		end
		y = math.min(y, math.max(0, roof - tall * press))
	end
	self.tall = tall
	self:_resize(tall)
	return {
		at = V(place.X, y, place.Z),
		turn = pop.turn + (turn - pop.turn) * go,
		press = press,
	}
end

-- Hic: it leaves the ground for a moment, all four feet at once, and does not know why.
function Fighter:Jolt()
	self.jolt = 0
end

function Fighter:Stars(count: number)
	if count > self.starCount then
		self.ctx.Stage.Moment("ring.star", self.body.place * self.body:Local("head"), { count = count })
	end
	self.starCount = count
	while #self.stars < count do
		local thing = self.ctx.World.Kit:Put(
			"toon/ring_star",
			self.body.place * self.body:Local("head"),
			{ parent = self.folder, shadow = false }
		)
		table.insert(self.stars, { thing = thing, born = self.t })
	end
	for i, one in self.stars do
		if i > count then
			one.thing:PivotTo(AWAY)
		elseif i == count then
			one.born = self.t
		end
	end
end

function Fighter:Lights(count: number)
	self.lightCount = count
	local Big = self.ctx:Get("Big") -- THE LIGHT is drawn by it, everywhere the same
	while #self.lights < count do
		local light = Big and Big.Glow and Big:Glow(1)
		if not light then
			break -- too many are out in the land: these are only for the eye
		end
		table.insert(self.lights, light)
	end
	while #self.lights > count do
		table.remove(self.lights):Stop()
	end
end

-- The top of its head, and its mouth, in the picture's space.
function Fighter:Head(): Vector3
	return self.stand:Local((self.body.place * self.body:Local("head")).Position)
end

-- The top of its head where it will stand when its pop is over: the lens goes there before the body does. nil when it does not grow.
function Fighter:Crown(): Vector3?
	local pop = self.pop
	return if pop and pop.up and not self.pose then self.home + V(0, Places.studs(pop.to), 0) else nil
end

-- As high as its eyes reach, however it is stretched, thrown and turned just now (ears and crowns may leave the picture).
function Fighter:Brow(): Vector3
	local face, tall = self:_measure(), self.tall
	return self.stand:Local(
		(self.body.place * C(
			0,
			(self.body.press or 1) * tall * (face.eyes + 0.05),
			-(face.back + face.ahead) * tall
		)).Position
	)
end

-- A place on it, from where it stands (at), looking along -z.
function Fighter:Mark(name: string): Vector3
	return self.body:Local(name).Position + V(0, 0, self:_measure().back * self.tall)
end

function Fighter:Mouth(): Vector3
	return self.stand:Local((self.body.place * self.body:Local("mouth")).Position)
end

function Fighter:Step(dt: number, eye: Vector3)
	self.t += dt
	self.again -= dt
	if self.again <= 0 then
		self:Want(self.want)
	end
	local pose = (if self.pop then self:_popping(dt) else nil)
		or self.pose
		or { at = self.home * (1 - (self.near or 0)), turn = self.turn }
	local body, stand = self.body, self.stand
	local tall = self.tall * (pose.tall or 1)
	if pose.tall or self.wasTall or body.rig ~= self.rig then
		self:_resize(tall)
		self.wasTall = pose.tall
	end
	self.at = pose.at
	local place = pose.at + V(0, if self.pose then 0 else self.lift or 0, 0)
	body.press = pose.press or self.hint and self.hint + 0.03 * sin(self.t * 11) or 1
	if pose.run then
		body.speed = pose.run
	end
	local lean = 0
	local eager = if self.pose or self.pop or self.hint or self.lift then 0 else self.eager or 0
	self.dance += (eager - self.dance) * (1 - math.exp(-dt * 8))
	if self.dance > 0.01 and not self.pose and not self.pop then
		local up = math.abs(sin(pi * (self.toes or 0)))
		place += V(0, TOES[self.size + 1] * tall * self.dance * up, 0)
		body.press *= 1 - 0.075 * self.dance * (1 - up) ^ 2 + 0.02 * self.dance * up
		lean = -3.5 * self.dance
	end
	if self.jolt then
		self.jolt += dt
		body.press *= at(self.jolt, { 0, 1, "out", 0.05, 0.8, 0.13, 1.2, "in", 0.27, 0.86, 0.36, 1 })
		place += V(0, 0.13 * tall * Track.arc((self.jolt - 0.05) / 0.22), 0)
		if self.jolt > 0.4 then
			self.jolt = nil
		end
	end
	local tilt = CFrame.identity
	local pitch = (pose.pitch or 0) + lean
	if pitch ~= 0 or (pose.roll or 0) ~= 0 then
		local mid = tall * (if lean ~= 0 then 0 else pose.mid or 0.45)
		tilt = C(0, mid, 0) * A(rad(pitch), 0, rad(pose.roll or 0)) * C(0, -mid, 0)
	end
	body:Place(stand:Frame(C(place) * A(0, rad(pose.turn) + pi, 0) * tilt * C(0, 0, self.face.back * tall)))
	body.now = true
	self:_shine(place)

	local away = (eye - pose.at).Magnitude
	if self.starCount > 0 then
		local head = self:Head()
		for i = 1, self.starCount do
			local one = self.stars[i]
			local a = self.t * 3.4 + i / self.starCount * 2 * pi
			local r = math.max(0.36 * tall, away * 0.05)
			local size = away * 0.026 * at(self.t - one.born, { 0, 0.1, "back", 0.25, 1 })
			local star = head + V(cos(a) * r, away * 0.03 + 0.012 * away * sin(self.t * 6 + i), sin(a) * r)
			one.thing:PivotTo(
				stand:Frame(C(star) * A(0, 0.7 * sin(self.t * 3 + i), rad(12) * cos(self.t * 5 + i)))
			)
			if math.abs((one.scale or 0) - size) > 0.02 * size then
				one.scale = size
				if one.thing:IsA("Model") then
					one.thing:ScaleTo(math.max(0.05, size))
				else
					one.first = one.first or one.thing.Size
					one.thing.Size = one.first * math.max(0.05, size)
				end
			end
		end
	end
	for i, light in self.lights do
		local a = -self.t * 1.3 + i / self.lightCount * 2 * pi
		local r = tall * 0.62 + away * 0.02
		local spot = pose.at
			+ V(cos(a) * r, tall * 0.42 + 0.06 * tall * sin(self.t * 2.6 + i * 2), sin(a) * r)
		-- One that comes round in front keeps away from the lens, on the same line of sight: else it is a sun as large as a head.
		local way = spot - eye
		local far = math.max(way.Magnitude, away * NEAREST)
		light:Put(stand:World(eye + way.Unit * far), math.min(far, away) * 0.02)
	end
	for i = #self.skins, 1, -1 do
		local skin = self.skins[i]
		skin.t += dt
		if skin.t >= SKIN then
			stand.stage.Fx:Burst(
				"poof",
				skin.at + V(0, skin.tall * 0.4, 0),
				{ size = skin.tall / 9, colour = GOLD }
			)
			skin.model:Destroy()
			table.remove(self.skins, i)
		end
	end
end

function Fighter:Destroy()
	self.keeps = nil
	self:_keep()
	if self.unbadge then
		self.unbadge()
	end
	self.body:Destroy()
	self.plate:Destroy()
	for _, one in self.stars do
		self.ctx.World.Kit:Drop(one.thing)
	end
	for _, light in self.lights do
		light:Stop()
	end

	for _, skin in self.skins do
		skin.model:Destroy()
	end
	table.clear(self.stars)
	table.clear(self.lights)
	table.clear(self.skins)
end

return Fighter
