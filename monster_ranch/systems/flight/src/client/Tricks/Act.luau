--!native
--[[
	Act: the hands of one trick show. A line file (Tricks/<line>.luau) gets it as `s` and says only what is seen.

	What is known
	  s.t         seconds since she stands at her spot (below 0: still leaping)
	  s.k         strength 1 to 4: baby, teen, adult, mega        s:By(a, b, c, d) -> the one for this strength
	  s.tall      her height in studs                              s.side   -1 left of the way, 1 right of it
	  s.glow s.light s.deep s.main                                 her colours (Line.glow, paler, darker; Line.colour)
	  s.use       the use of the Tally: id, amount, duet, window
	Where: the picture is composed on the screen, so it is the same on every way and for every weight.
	  s:On(x, y, depth?) -> CFrame   x, y in screen heights from the middle, x to her side; turned to the camera (+z to it)
	  s:Her(x, y, z?) -> CFrame      around her middle, in her heights: x away from the way, y up, z to the camera
	  s:Eyes(out, up?) -> CFrame     before her eyes, turned as she is, for glasses: that far in front, that much higher
	  s:Head(up?) -> CFrame          the top of her head
	  s:Mouth()  s:Child()  s:Twin() her mouth; the middle of the flyer; where a twin of an Echo is (positions)
	  s.eye                          the camera
	  s:Line(seconds) -> Vector3     where the ring line is so many seconds ahead
	  s:Way(studs, x?, y?) -> CFrame the window so far ahead, seen from the flyer
	When
	  s:Ramp(a, b)  0 before second a, 1 after b, soft between       s:Hump(a, b)  0, 1 in the middle, 0
What she does: fields, every frame as you like
	  s.x s.y     her middle on the screen (s.home: x at first)     s.yaw s.pitch s.roll   degrees; 0 = she looks at you
	  s.lift      in her heights                                    s.grow   factor of her size on the screen
	  s:Do(act, options) { quiet = true }: without a word of hers  s:Mood(name)   (never "jump": that one leaps through the world and stays behind)
	   s:Squash(amount)  s:Look(position)
	Things: made when first put, they pop up and shrink away by themselves
	  s:Put(key, name, cframe, scale?, colour?)    a recipe of the kit ("flight/anvil")
	  s:Toy(key, name, cframe, heights, colour?)   the same for "flight/<name>" of Kit/Toys.luau, sized in her heights
	  s:Drop(key)
	                                               whatever lies over the way ahead for a moment slides aside by itself
	  s:Rope(key, points, thick, colour)           light through points
	  s:Bolt(key, from, to, wild, thick, colour, pieces?)    s:Hoop(key, cframe, radius, thick, colour, pieces?)
	Effects
	  s:Past(second) -> true in the one frame in which s.t goes past it; s:Every(seconds) -> true each so many
	  s:Burst(name, where, size?, colour?)   s:Loop(key, name, size?, colour?, on?)   on: a part, or "her" "child"
	  s:Sky(strength?)                       light behind everything: only for adults and megas
	  s:Sound(name, pitch?, volume?)   only what her own sound (Stage/Jokes.luau) does not have    s:Kick(degrees)  s:Shake(power)  s:Edge(strength)
]]

local Workspace = game:GetService("Workspace")

local Course = require(game:GetService("ReplicatedStorage").Systems.Flight.Course)

local Act = {}
Act.__index = Act

local sin, cos, min, max, clamp, pi, rad =
	math.sin, math.cos, math.min, math.max, math.clamp, math.pi, math.rad
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local AWAY = CFrame.new(0, -5000, 0)
local POP, SHRINK = 0.2, 0.16 -- seconds a thing needs to come and to go
local SHARE = { 0.32, 0.4, 0.5, 0.66 } -- of the screen's height that she fills, by strength
local WIDTH = { 0.46, 0.58, 0.7, 0.86 } -- at most so wide, in screen heights: a long lizard is not a tall rabbit
local RIM = 0.86 -- the edge of a 16:9 screen, in heights from the middle
local CORRIDOR = 0.15 -- half of the screen that stays free for the way, in screen heights
local PITCH = { 1.3, 1.1, 0.92, 0.74 } -- small ones sound high
-- A thing of a show that lies over the way this many seconds ahead, for so long, slides aside this fast (share a second).
local AHEAD, OVER, ASIDE = 0.6, 0.15, 14
local BROAD = 1.8 -- studs from the middle of a thing of the kit to its edge, at scale 1

-- What of her acts is a word of hers (Stage/Voices.luau).
local SAYS = { jump = "effort", cheer = "happy", yawn = "yawn", sneeze = "sneeze" }

Act.SHARE = SHARE

function Act.new(tricks: any, use: any, friend: any, line: any, side: number, tall: number)
	local self = setmetatable({
		use = use,
		friend = friend,
		line = line,
		critter = friend.critter,
		k = use.strength,
		tall = tall,
		side = side,
		glow = line.glow,
		light = line.glow:Lerp(WHITE, 0.55),
		deep = line.glow:Lerp(BLACK, 0.4),
		main = line.colour,
		t = -1,
		was = -1,
		life = 0, -- seconds since the button
		dt = 0,
		x = 0,
		y = 0,
		yaw = -24,
		pitch = 0,
		roll = 0,
		lift = 0,
		grow = 1,
		_t = tricks,
		_props = {},
		_order = {},
		_loops = {},
		_owner = "show",
	}, Act)
	-- How wide and deep she is, in her heights, seen half from the side.
	local _, size = friend.critter:Bounds()
	local long = clamp(size.Z / size.Y, 0.5, 3)
	local wide = clamp(size.X / size.Y, 0.5, 3) * 0.9 + long * 0.35
	self.share = min(SHARE[use.strength], WIDTH[use.strength] / wide)
	self.long = long
	local half = self.share * wide * 0.5
	self.home = min(CORRIDOR + half, RIM - half * 0.85)
	self.x = self.home
	self.eye = tricks.eye
	return self
end

function Act:Ramp(a: number, b: number): number
	local u = clamp((self.t - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end

function Act:Hump(a: number, b: number): number
	return sin(clamp((self.t - a) / (b - a), 0, 1) * pi)
end

function Act:By(...: any): any
	return (select(self.k, ...))
end

-- ─── Where ───────────────────────────────────────────────────────────────────────────

-- Studs that one screen height measures so far from the eye.
function Act:Height(depth: number): number
	return 2 * depth * self._t.tan
end

function Act:Depth(): number
	-- Her chest comes nearer than her middle: without the second half she would be twice as large in front.
	return self.tall / (self.share * self.grow * 2 * self._t.tan) + self.long * self.tall * 0.35
end

function Act:On(x: number, y: number, depth: number?): CFrame
	local far = depth or self:Depth()
	local high = self:Height(far)
	return self._t.eye * CFrame.new(x * self.side * high, y * high, -far)
end

-- Around her middle, in her heights. The axes are those of the screen, so a thing "beside her" is beside her.
function Act:Her(x: number, y: number, z: number?): CFrame
	local tall = self.tall
	return self:On(self.x, self.y) * CFrame.new(x * self.side * tall, (y + self.lift) * tall, (z or 0) * tall)
end

function Act:Mouth(): Vector3
	return self.critter:Anchor("mouth").WorldPosition
end

function Act:Eyes(out: number, up: number?): CFrame
	local eyes = self.critter:Anchor("eyes").WorldPosition
	local turned = self:Place().Rotation * CFrame.Angles(0, pi, 0)
	return CFrame.new(eyes) * turned * CFrame.new(0, (up or 0) * self.tall, out * self.tall)
end

-- On top of her head, so many of her heights higher, turned to the camera.
function Act:Head(up: number?): CFrame
	return CFrame.new(self.critter:Anchor("head").WorldPosition)
		* self.eye.Rotation
		* CFrame.new(0, (up or 0) * self.tall, 0)
end

function Act:Child(): Vector3
	return self._t.flyer.Middle().Position
end

function Act:Twin(): Vector3
	local scene = self._t.scene
	return scene.frame * Vector3.new(-scene.leg.X, scene.leg.Y, 0)
end

function Act:Line(seconds: number): Vector3
	local scene = self._t.scene
	local leg = scene.leg
	local at = min(scene.now + seconds, leg.Finish)
	local x, y = Course.lineAt(leg.Course, at)
	return (scene.at(scene.now, (at - scene.now) * self._t.approach) * self._t.items.fold(
		x,
		y,
		self._t.items.Bend
	)).Position
end

function Act:Way(studs: number, x: number?, y: number?): CFrame
	local scene = self._t.scene
	return scene.at(scene.now, studs) * CFrame.new(scene.leg.X + (x or 0), scene.leg.Y + (y or 0), 0)
end

-- ─── Her ─────────────────────────────────────────────────────────────────────────────

function Act:Do(name: string, options: any?)
	self.critter:Do(name, options)
	local says = SAYS[name]
	if says and not (options and options.quiet) then -- the crew is quiet: what she says is heard here
		self._t.stage.Sound:Voice(self.line.id, says, { kg = self._t.kg(self.line.id), volume = 0.8 })
	end
end

function Act:Mood(name: string)
	self.critter:Mood(name)
end

function Act:Squash(amount: number)
	self.critter:Squash(amount)
end

function Act:Look(at: any)
	self.critter:LookAt(at)
end

-- Where her feet are for the fields as they stand.
function Act:Place(): CFrame
	local tall = self.tall
	return self:On(self.x, self.y)
		* CFrame.new(0, self.lift * tall, 0)
		* CFrame.Angles(0, pi + rad(self.yaw) * self.side, rad(self.roll) * self.side)
		* CFrame.Angles(rad(self.pitch), 0, 0)
		* CFrame.new(0, -tall / 2, 0)
end

-- ─── Things ──────────────────────────────────────────────────────────────────────────

-- Show, gift and finale each have their own names: the sun of the show is not the sun of the gift.
function Act:_entry(name: string, build: () -> any): any
	local key = self._owner .. "/" .. name
	local entry = self._props[key]
	if not entry then
		entry = build()
		if not entry then
			return nil
		end
		entry.age = 0
		self._props[key] = entry
	end
	entry.owner = self._owner
	entry.fresh = true
	return entry
end

-- One must see where one flies, and the way is another one in every flight: what covers it moves to the nearer side.
function Act:_aside(entry: any, cframe: CFrame, scale: number): CFrame
	local eye, two = self._t.eye, 2 * self._t.tan
	local spot = eye:PointToObjectSpace(cframe.Position)
	local far = -spot.Z
	if far <= 1 then
		return cframe
	end
	if self._seen ~= self.life then -- where the way is on the screen, once a frame
		local way = eye:PointToObjectSpace(self:Line(AHEAD))
		self._seen = self.life
		self._wayX, self._wayY = way.X / (-way.Z * two), way.Y / (-way.Z * two)
	end
	local high = far * two
	local reach, shift = scale * BROAD / high, entry.shift or 0
	local x, y = spot.X / high - self._wayX, spot.Y / high - self._wayY
	local free = if math.abs(y) < reach then math.sqrt(reach * reach - y * y) else 0
	if free > 0 and math.abs(x + shift) < free then
		entry.over = (entry.over or 0) + self.dt
		if entry.over > OVER then
			entry.goal = (if x + shift < 0 then -free else free) - x
		end
	end
	if entry.goal then
		shift += (entry.goal - shift) * min(1, self.dt * ASIDE)
		entry.shift = shift
		return cframe + eye.RightVector * (shift * high)
	end
	return cframe
end

local function popped(age: number): number
	local u = min(1, age / POP)
	return max(0.03, 1 - (1 - u) ^ 2 * cos(u * 7))
end

function Act:Put(key: string, name: string, cframe: CFrame, scale: number?, colour: Color3?)
	local things = self._t.things
	local entry = self:_entry(key, function()
		local thing = things:Take(name, name, colour, 12)
		return thing and { thing = thing }
	end)
	if entry then
		if self._owner == "show" then
			cframe = self:_aside(entry, cframe, scale or 1)
		end
		entry.at, entry.scale = cframe, scale or 1
		things:Move(entry.thing, cframe, entry.scale * popped(entry.age))
	end
end

function Act:Toy(key: string, name: string, cframe: CFrame, heights: number, colour: Color3?)
	self:Put(key, "flight/" .. name, cframe, heights * self.tall / 4, colour)
end

function Act:Drop(name: string)
	self:_drop(self._owner .. "/" .. name)
end

function Act:_drop(key: string)
	local entry = self._props[key]
	if entry then
		self._props[key] = nil
		if entry.streaks then
			self._t:Return(entry.streaks)
		else
			entry.left = SHRINK
			table.insert(self._t.leaving, entry)
		end
	end
end

function Act:Rope(key: string, points: { Vector3 }, thick: number, colour: Color3)
	local entry = self:_entry(key, function()
		return { streaks = {} }
	end)
	self._t:Draw(entry.streaks, points, thick, colour)
end

-- Jumps twenty times a second, as lightning does.
function Act:Bolt(
	key: string,
	from: Vector3,
	to: Vector3,
	wild: number,
	thick: number,
	colour: Color3,
	pieces: number?
)
	local count = pieces or 5
	local entry = self:_entry(key, function()
		return { streaks = {}, seed = math.random() * 99 }
	end)
	local tick = math.floor(self.life * 22)
	local eye = self._t.eye
	local points = table.create(count + 1)
	for index = 0, count do
		local u = index / count
		local off = wild * sin(u * pi) ^ 0.5
		local a = math.noise(tick * 3.7, index * 5.3, entry.seed)
		local b = math.noise(tick * 3.7, index * 5.3, entry.seed + 40)
		points[index + 1] = from:Lerp(to, u) + eye.RightVector * (a * 2 * off) + eye.UpVector * (b * 2 * off)
	end
	self._t:Draw(entry.streaks, points, thick * (if tick % 3 == 0 then 0.6 else 1), colour)
end

function Act:Hoop(key: string, cframe: CFrame, radius: number, thick: number, colour: Color3, pieces: number?)
	local count = pieces or 10
	local points = table.create(count + 1)
	for index = 0, count do
		local a = index / count * 2 * pi
		points[index + 1] = cframe * Vector3.new(cos(a) * radius, sin(a) * radius, 0)
	end
	self:Rope(key, points, thick, colour)
end

-- ─── Effects ─────────────────────────────────────────────────────────────────────────

function Act:Past(second: number): boolean
	return self.was < second and self.t >= second
end

function Act:Every(seconds: number): boolean
	return math.floor(self.life / seconds) ~= math.floor((self.life - self.dt) / seconds)
end

local function place(where: any): any
	return if typeof(where) == "CFrame" then where.Position else where
end

function Act:Burst(name: string, where: any, size: number?, colour: Color3?, count: number?)
	self._t.stage.Fx:Burst(name, place(where), {
		size = (size or 1) * self:By(0.85, 1, 1.1, 1.25),
		colour = colour or self.glow,
		count = count,
	})
end

function Act:Loop(key: string, name: string, size: number?, colour: Color3?, on: any?)
	if not self._loops[key] then
		local host = on
		if on == nil or on == "child" then
			host = self._t.flyer.Folder:FindFirstChild("Scarf")
		elseif on == "her" then
			host = self.critter:Anchor("back")
		end
		if not host then
			return
		end
		local options = { size = size or 1, colour = colour or self.glow }
		self._loops[key] = { loop = self._t.stage.Fx:Loop(name, host, options), owner = self._owner }
	end
end

function Act:Unloop(key: string)
	local entry = self._loops[key]
	if entry then
		entry.loop:Stop()
		self._loops[key] = nil
	end
end

-- Rays and a wave far behind everything: they fill the sky and cover nothing.
function Act:Sky(strength: number?, colour: Color3?)
	if self.k < 3 then
		return
	end
	local far = self:On(self.x, 0.05, 230)
	self._t.stage.Fx:Burst("skyburst", far.Position, {
		size = (if self.k == 4 then 1.5 else 0.8) * (strength or 1),
		colour = colour or self.glow,
	})
	if self.k == 4 then
		self._t.stage.Fx:Flash(colour or self.light, 0.1, 0.25)
		self:Shake(0.5)
	end
end

function Act:Sound(name: string, pitch: number?, volume: number?)
	self._t.stage.Sound:Play(name, { pitch = (pitch or 1) * PITCH[self.k], volume = volume or 0.9 })
end

-- The sound of her own trick, one for the whole show; a baby's may end in another way.
function Act:Own(name: string)
	self._t.stage.Sound:Play(name, { pitch = PITCH[self.k], volume = 0.9, baby = self.k == 1 })
end

function Act:Kick(degrees: number)
	self._t.stage.Camera:Kick({ fov = degrees * self:By(0.5, 0.8, 1, 1.3) })
end

function Act:Shake(power: number)
	self._t.stage.Camera:Shake(min(0.8, power * self:By(0.4, 0.7, 1, 1.4)))
end

function Act:Edge(strength: number, colour: Color3?)
	self._t.stage.Fx:Edge(colour or self.glow, strength)
	self._edged = strength > 0
end

-- ─── For the engine ──────────────────────────────────────────────────────────────────

function Act:_age(dt: number)
	for _, entry in self._props do
		entry.age += dt
	end
end

-- The things of one half go, its fires and sounds stay on; not those whose name begins with `but`.
function Act:_clear(owner: string, but: string)
	local spared = owner .. "/" .. but
	for key, entry in self._props do
		if entry.owner == owner and string.sub(key, 1, #spared) ~= spared then
			self:_drop(key)
		end
	end
end

-- Everything one half (show or gift) has put out goes; all of it without a name.
function Act:_release(owner: string?)
	for key, entry in self._props do
		if not owner or entry.owner == owner then
			self:_drop(key)
		end
	end
	for key, entry in self._loops do
		if not owner or entry.owner == owner then
			entry.loop:Stop()
			self._loops[key] = nil
		end
	end
	if self._edged and owner ~= "show" then
		self._t.stage.Fx:Edge(self.glow, 0)
		self._edged = false
	end
end

Act.AWAY = AWAY
Act.Camera = function(): Camera
	return Workspace.CurrentCamera
end

return Act
