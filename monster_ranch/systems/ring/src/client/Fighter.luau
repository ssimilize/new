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
		fighter:Ghost(colour, see, was?) -> model | nil    its outline as it is now (or `was`), for whoever takes it: place and destroy it
		fighter.keeps = true                       its body of now is kept in fighter.before when it pops
		fighter:Stars(count)                       how many circle its head        fighter:Lights(count) how many lights circle it
		fighter:Step(dt, eye)                      fighter:Destroy()
		fighter.body, .size, .tall (studs right now), .at      fighter:Head(), fighter:Mouth()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Places = require(ReplicatedStorage.Systems.Ring.Places)
local Track = require(script.Parent.Track)

local at = Track.at
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local rad, pi, sin, cos = math.rad, math.pi, math.sin, math.cos
local AWAY = CFrame.new(0, -9000, 0)
local GOLD = Color3.fromRGB(255, 200, 60)
local KEEPS = { Bone = true, Motor6D = true, Weld = true, WeldConstraint = true } -- what holds a body together
local SKIN = 0.18 -- seconds the old outline hangs in the air

local Fighter = {}
Fighter.__index = Fighter
Fighter.POP = 0.16
Fighter.SETTLE = 0.44

function Fighter.new(ctx, stand, options)
	local self = setmetatable({
		ctx = ctx,
		stand = stand,
		own = options.own,
		folder = options.folder,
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
	return self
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
	self.body:Place(self.stand:Frame(C(self.at)))
	if self.rival then
		self:Watch(self.rival)
	end
	if before then
		before:Destroy()
	end
	self:Want(self.want or self.size)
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
		return self.stand:World(rival.at + V(0, rival.tall * 0.75, 0))
	end)
end

-- Is the body it wants there, and not an egg?
function Fighter:Ready(): boolean
	return self.body.mesh ~= nil
end

-- Another form for the same critter, in one frame (as systems/mount does it until the core has a word for it).
local function form(critter: any, wanted: number)
	if critter.form == wanted then
		return
	elseif critter.Pop then
		critter:Pop(wanted)
		return
	end
	critter:_drop()
	critter:_wearForm(wanted)
	critter.hitK = nil
	critter:_scale()
	critter.wear:Dress()
	critter:_fetch()
end

function Fighter:Set(size: number, home: Vector3, turn: number)
	self.size, self.home, self.turn, self.at = size, home, turn, home
	self.tall = Places.studs(size)
	self.pop, self.pose = nil, nil
	form(self.body, size + 1)
	self.body:Resize(self.tall, 0)
end

function Fighter:Act(name: string, seconds: number?)
	return self.body:Do(name, { seconds = seconds })
end

function Fighter:Ghost(colour: Color3, see: number, was: any?): any
	local model = was or self.body.model
	local ok, copy = pcall(function()
		return model:Clone()
	end)
	if not ok or not copy then
		return nil
	end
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
	form(self.body, pop.to + 1)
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
		self.body:Resize(h1, 0)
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
	self.tall = tall
	self.body:Resize(tall, 0)
	local go = at(t, { 0.05, 0, "both", 0.22, 1 })
	-- She pops while they already run at each other: then she lands in the clash.
	local home, turn = self.home, self.turn
	if self.pose then
		home, turn = self.pose.at, self.pose.turn
	end
	local place = pop.start:Lerp(home, go)
	return {
		at = V(place.X, math.max(0, place.Y * (1 - go)) + hop, place.Z),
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
		local thing = self.ctx.World.Kit:Put("toon/ring_star", AWAY, { parent = self.folder, shadow = false })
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
	while #self.lights < count do
		local orb = Instance.new("Part")
		orb.Name, orb.Shape, orb.Material = "Light", Enum.PartType.Ball, Enum.Material.Neon
		orb.Color = GOLD
		orb.Anchored, orb.CanCollide, orb.CanQuery, orb.CanTouch, orb.CastShadow =
			true, false, false, false, false
		orb.Parent = self.folder
		table.insert(self.lights, orb)
	end
	for i, orb in self.lights do
		if i > count then
			orb.CFrame = AWAY
		end
	end
end

-- The top of its head, and its mouth, in the picture's space.
function Fighter:Head(): Vector3
	return self.stand:Local((self.body.place * self.body:Local("head")).Position)
end

-- As high as its face reaches, however it is stretched, thrown and turned just now (ears may leave the picture).
function Fighter:Brow(): Vector3
	return self.stand:Local((self.body.place * C(0, (self.body.press or 1) * self.tall * 0.84, 0)).Position)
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
		or { at = self.home, turn = self.turn }
	local body, stand = self.body, self.stand
	local tall = self.tall * (pose.tall or 1)
	if pose.tall or self.wasTall then
		body:Resize(tall, 0)
		self.wasTall = pose.tall
	end
	self.at = pose.at
	local place = pose.at + V(0, if self.pose then 0 else self.lift or 0, 0)
	body.press = pose.press or self.hint and self.hint + 0.03 * sin(self.t * 11) or 1
	if pose.run then
		body.speed = pose.run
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
	if (pose.pitch or 0) ~= 0 or (pose.roll or 0) ~= 0 then
		local mid = tall * (pose.mid or 0.45)
		tilt = C(0, mid, 0) * A(rad(pose.pitch or 0), 0, rad(pose.roll or 0)) * C(0, -mid, 0)
	end
	body:Place(stand:Frame(C(place) * A(0, rad(pose.turn) + pi, 0) * tilt))
	body.now = true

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
	for i = 1, self.lightCount do
		local a = -self.t * 1.3 + i / self.lightCount * 2 * pi
		local r = tall * 0.62 + away * 0.02
		local size = away * 0.02
		local orb = self.lights[i]
		orb.Size = V(size, size, size)
		orb.CFrame = stand:Frame(
			C(pose.at + V(cos(a) * r, tall * 0.42 + 0.06 * tall * sin(self.t * 2.6 + i * 2), sin(a) * r))
		)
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
	self.body:Destroy()
	for _, one in self.stars do
		self.ctx.World.Kit:Drop(one.thing)
	end
	for _, orb in self.lights do
		orb:Destroy()
	end
	for _, skin in self.skins do
		skin.model:Destroy()
	end
	table.clear(self.stars)
	table.clear(self.lights)
	table.clear(self.skins)
end

return Fighter
