--[[
	Magic: what one sees of the twelve powers and the nine stuffs in the ring. It decides nothing: Show tells it who has done what
	with which clash, the event of the server says so. How each looks is a row of Spells and Traits; here are the stage and the clock.

		Magic.new(ctx, stand, folder) -> magic
		magic:Ready(fighter, power | nil, it)        it goes with this beat: seen round its body until the clash
		magic:Use(power, me, it, { won, slid })      now, with the hit
		magic:Shows(stuff, me, it)                   its stuff did what it does
		magic:Duet(power, power, it)                 two friends in the same beat: one of the twelve wonders, over that one
		magic:Sprung(me, it)                         the echo of me has hit
		magic:Beat()                                 the next beat begins: what holds somebody counts down
		magic:Gone(fighter)                          another one stands there
		magic:Step(dt)      after the fighters have taken their step: it moves their bodies further
		magic:Count() -> parts, rims                 magic:Clear()

	Five things make a power big: one drawing as large as a third of the picture (Signs), both bodies that act (Act, Tint), the light
	of the whole world for half a second (one push at a time), a picture held for a tenth of a second at the best moment, and
	that nothing of it is left two seconds later. At most 36 drawings and two or three bodies' doubles at once; flashes: one.
	The wonders of two friends are drawn by the hand of system powers (without that system they are not seen).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Places = require(ReplicatedStorage.Systems.Ring.Places)
local Signs = require(script.Parent.Signs)
local Spells = require(script.Parent.Spells)
local Traits = require(script.Parent.Traits)

local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, max, clamp, pi = math.sin, math.max, math.clamp, math.pi
local UP = Vector3.yAxis
local FLAT = A(-pi / 2, 0, 0) -- a drawing that lies on the ground, its face up
local QUIET = 0.7 -- so long into the next beat one still sees what holds somebody; rows that say `stays` show it to the end
local KEEPS = { Bone = true, Motor6D = true, Weld = true, WeldConstraint = true } -- what holds a body together

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- As in systems/powers (Shows.COLOURS). None is gold: gold is Big.
local COLOURS: { [string]: Color3 } = {
	bolt = rgb(0xE9FF5A),
	updraft = rgb(0x9FF5CF),
	copy = rgb(0xFF6FD0),
	comet = rgb(0xFF8A2B),
	bubble = rgb(0x9BE4FF),
	float = rgb(0xC6A8FF),
	blackhole = rgb(0x8B3DFF),
	slam = rgb(0xFFE7BC),
	lasso = rgb(0xF4574E),
	cloud = rgb(0xA9C4EC),
	bloom = rgb(0x5FD45A),
	echo = rgb(0x2FD8C8),
}

-- Everything Spells and Traits draw with: fetched when a fight begins, a megabyte in all.
local NAMES = {
	"bolt burst rays glint star eyes whirl whirl_back leaf streak dust smoke cloud drop comet bubble bubble_skin pop balloon",
	"hole tuft crack shock rock rope loop flower petal wave ink splash pin lump yarn sheen splat film back seed fluff moon",
}

local Magic = {}
Magic.__index = Magic
Magic.LONG = 1.1
Magic.RIMS = 4

function Magic.new(ctx, stand, folder)
	local Powers = ctx:Get("Powers")
	local play = nil
	if Powers and Powers.Stage then
		play = Powers:Stage({
			kit = ctx.World.Kit,
			stage = ctx.Stage,
			parent = folder,
			height = function(x, z)
				return stand:_height(x, z)
			end,
		})
	end
	local signs = Signs.new(ctx.World.Kit, folder)
	signs:Fetch(string.split(table.concat(NAMES, " "), " "))
	return setmetatable({
		ctx = ctx,
		stand = stand,
		folder = folder,
		signs = signs,
		play = play,
		ready = {}, -- [fighter] = s
		uses = {}, -- s, with t from the hit
		holds = {}, -- [fighter] = { s }
		traps = {}, -- [fighter] = s: its echo hangs in the ring
		acts = {}, -- [fighter] = what is added to its pose in this frame
		rims = {}, -- [model] = { rim, on }
		spare = {}, -- rims nobody wears
		doubles = {}, -- [model] = true
		made = 0,
		lamp = nil, -- { handle, left, out }: the light that is pushed now
		t = 0,
		n = 0,
	}, Magic)
end

-- ─── The words Spells and Traits are written in ──────────────────────────────────────

-- True in the one frame in which it is `t` old.
function Magic:Past(s, t: number): boolean
	return s.was < t and s.t >= t
end

function Magic:Sign(s, key: string, name: string, base: Vector3, offset: Vector3, size: any, how: any?)
	local o = how or {}
	local see = 1 - (1 - (o.see or 0)) * (s.left or 1)
	if see > 0.98 then
		return
	end
	local turn = self.stand.base.Rotation
	local place = self.stand:World(base) + turn * offset
	if o.near then
		-- Along the line to the lens and smaller by as much: it is in front of a body, and the picture does not notice.
		local eye = workspace.CurrentCamera.CFrame
		local away = (place - eye.Position):Dot(eye.LookVector)
		if away > 0.1 then
			local share = clamp(1 - o.near / away, 0.35, 3)
			place = eye.Position + (place - eye.Position) * share
			size *= share
		end
	end
	local frame = C(place) * turn
	if o.flat then
		frame *= FLAT
	end
	if o.turn then
		frame *= A(0, 0, o.turn)
	end
	self.signs:Put(s.k .. key, name, frame, size, see, o.colour)
end

-- A ring of rope round somebody: its middle in the picture, how far it goes round.
function Magic:Loop(
	s,
	key,
	middle: Vector3,
	round: number,
	colour: Color3,
	x: number,
	z: number,
	turn: number,
	thick: number?
)
	local k = round / 5
	self.signs:Put(
		s.k .. key,
		"loop",
		C(self.stand:World(middle)) * self.stand.base.Rotation * A(x, turn, z),
		V(k, k * (thick or 1), k),
		1 - (s.left or 1),
		colour
	)
end

-- How far a place of the picture is from the lens.
function Magic:Away(point: Vector3): number
	local eye = workspace.CurrentCamera.CFrame
	return max(0.1, (self.stand:World(point) - eye.Position):Dot(eye.LookVector))
end

-- The place as far away as `like` that looks as if it were at `point`: from a kitten to a hill, in the picture.
function Magic:As(point: Vector3, like: Vector3): Vector3
	local eye = self.stand.base:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)
	eye -= V(0, self.stand:World(Vector3.zero).Y, 0)
	return eye + (point - eye) * (self:Away(like) / self:Away(point))
end

-- A rope through these places, in short twisted pieces; thick: at its far end. In the picture it is as thick everywhere.
function Magic:Rope(s, key: string, points: { Vector3 }, thick: number, colour: Color3)
	local eye = workspace.CurrentCamera.CFrame.Position
	local n = 0
	local share = thick / self:Away(points[#points])
	for i = 1, #points - 1 do
		local a, b = self.stand:World(points[i]), self.stand:World(points[i + 1])
		local near, far = self:Away(points[i]), self:Away(points[i + 1])
		local long = (self:As(points[i + 1], points[i]) - points[i]).Magnitude
		if long < 0.01 then
			continue
		end
		local pieces = clamp(math.ceil(long / (share * near * 3.4)), 1, 5)
		local was = a
		for p = 1, pieces do
			local u = p / pieces -- of the way in the picture; of the way in the world it is
			local now = a:Lerp(b, u * near / (u * near + (1 - u) * far))
			local middle, y = was:Lerp(now, 0.5), now - was
			local step = y.Magnitude
			y /= step
			local z = eye - middle
			z -= y * z:Dot(y)
			z = if z.Magnitude > 0.01 then z.Unit else Vector3.zAxis
			n += 1
			local wide = share * (middle - eye).Magnitude / 1.56
			local frame = CFrame.fromMatrix(middle, y:Cross(z), y, z)
			self.signs:Put(s.k .. key .. n, "rope", frame, V(wide, step / 4, wide), 1 - (s.left or 1), colour)
			was = now
		end
	end
end

-- How much of its own height is free above its head: a house fills the picture, a kitten can fly.
function Magic:Room(f): number
	local eye = workspace.CurrentCamera.CFrame
	local head = eye:PointToObjectSpace(self.stand:World(f.home + UP * f.tall))
	return max(0.04, (Places.WEDGE * -head.Z - head.Y) / f.tall)
end

-- So high it really goes when a row wants it so high: never out of the picture.
function Magic:Up(f, lift: number): number
	local room = self:Room(f) + 0.06
	return if lift <= 0 then lift else room * (1 - math.exp(-lift / room))
end

-- On top of whatever the clash does with it. lift, x: shares of its height; lean: in the picture, to the right; spin: round itself.
function Magic:Act(f, what: any)
	local a = self.acts[f]
	if not a then
		a = { lift = 0, x = 0, lean = 0, spin = 0, press = 1 }
		self.acts[f] = a
	end
	a.on = true
	a.lift += what.lift or 0
	a.x += what.x or 0
	a.lean += what.lean or 0
	a.spin += what.spin or 0
	a.press *= what.press or 1
end

function Magic:_moves()
	local turn = self.stand.base.Rotation
	for f, a in self.acts do
		if a.on then
			local body, h = f.body, f.tall
			body.press = clamp((body.press or 1) * a.press, 0.08, math.min(2.4, 1.1 + self:Room(f)))
			if a.lift ~= 0 or a.x ~= 0 or a.lean ~= 0 or a.spin ~= 0 then
				local place = body.place
				local middle = place.Position + UP * h * 0.45
				local rotation = turn * A(0, 0, -a.lean) * turn:Inverse() * place.Rotation * A(0, a.spin, 0)
				body:Place(
					C(middle + turn * V(a.x, self:Up(f, a.lift), 0) * h - rotation * V(0, h * 0.45, 0))
						* rotation
				)
			end
			a.on, a.lift, a.x, a.lean, a.spin, a.press = false, 0, 0, 0, 0, 1
		else
			self.acts[f] = nil
		end
	end
end

-- Its whole body in one colour (a rim: the engine draws it over whatever it is made of). who = a fighter or a double.
function Magic:Tint(who, colour: Color3, see: number, line: Color3?)
	local model = if self.doubles[who] then who else who.body.model
	local one = self.rims[model]
	if not one then
		if see > 0.97 and not line then
			return
		end
		one = table.remove(self.spare)
		if not one then
			if self.made >= Magic.RIMS then
				return
			end
			self.made += 1
			local rim = Instance.new("Highlight")
			rim.Name, rim.DepthMode = "Magic", Enum.HighlightDepthMode.Occluded
			rim.Parent = self.folder
			one = { rim = rim }
		end
		self.rims[model] = one
		one.rim.Adornee, one.rim.Enabled = model, true
	end
	one.on = true
	local rim = one.rim
	rim.FillColor, rim.OutlineColor = colour, line or colour
	rim.FillTransparency = clamp(see, 0, 1)
	rim.OutlineTransparency = if line then clamp(see * 1.6 - 0.6, 0, 1) else 1
end

function Magic:_colours()
	for model, one in self.rims do
		if one.on then
			one.on = false
		else
			self.rims[model] = nil
			one.rim.Enabled, one.rim.Adornee = false, nil
			table.insert(self.spare, one)
		end
	end
end

-- The same body once more, as it stands now.
function Magic:Double(s, f): any
	local ok, copy = pcall(function()
		return f.body.model:Clone()
	end)
	if not ok or not copy then
		return nil
	end
	for _, piece in copy:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.Anchored, piece.CastShadow, piece.CanCollide = true, false, false
		elseif not KEEPS[piece.ClassName] and piece.ClassName ~= "SurfaceAppearance" then
			piece:Destroy()
		end
	end
	copy.Parent = self.folder
	self.doubles[copy] = { pivot = copy:GetPivot():ToObjectSpace(f.body.place) }
	s.doubles = s.doubles or {}
	table.insert(s.doubles, copy)
	return copy
end

-- at: a place in the picture. seen: 0 = it has gone. other: it looks the other way.
function Magic:PutDouble(copy, f, place: Vector3, lean: number, seen: number, other: boolean?)
	local row = self.doubles[copy]
	if not row then
		return
	end
	local h = f.tall
	local turn = A(0, math.rad(if other then -f.turn else f.turn) + pi, 0)
	local frame = C(place) * C(0, h * 0.45, 0) * A(0, 0, -lean) * C(0, -h * 0.45, 0) * turn
	copy:PivotTo(self.stand:Frame(frame) * row.pivot:Inverse())
	if row.seen ~= seen then
		for _, piece in copy:GetDescendants() do
			if piece:IsA("BasePart") then
				row[piece] = row[piece] or piece.Transparency
				piece.Transparency = 1 - (1 - row[piece]) * seen
			end
		end
		row.seen = seen
	end
end

function Magic:_undo(s)
	for _, copy in s.doubles or {} do
		self.doubles[copy] = nil
		copy:Destroy()
	end
	s.doubles = nil
end

function Magic:Burst(name: string, at: Vector3, size: number, colour: Color3?)
	self.stand.stage.Fx:Burst(name, at, { size = size, colour = colour })
end

function Magic:Sound(name: string, at: Vector3, pitch: number?, volume: number?)
	self.stand.stage.Sound:Play(name, { at = at, pitch = pitch, volume = volume })
end

function Magic:Shake(much: number)
	self.stand.stage.Camera:Shake(much)
end

function Magic:Buzz(name: string)
	self.stand.stage.Buzz(name)
end

-- ─── The light ───────────────────────────────────────────────────────────────────────

function Magic:_light(row: any)
	local light = self.ctx.Stage.Light
	if not row.light or not light then
		return
	end
	self:_dark(0.2)
	local lit = row.lit or { 0.06, 0.45, 0.5 }
	self.lamp = { handle = light:Push("ring", row.light, lit[1]), left = lit[1] + lit[2], out = lit[3] }
end

function Magic:_dark(seconds: number?)
	if self.lamp then
		self.lamp.handle:Release(seconds or self.lamp.out)
		self.lamp = nil
	end
end

-- ─── What it does ────────────────────────────────────────────────────────────────────

function Magic:_new(row: any, power: string, me, it): any
	self.n += 1
	return {
		power = power,
		row = row,
		k = self.n .. ".",
		c = COLOURS[power] or Color3.new(1, 1, 1),
		me = me,
		it = it,
		t = 0,
		was = -1,
	}
end

function Magic:Ready(fighter, power: string?, it: any)
	local had = self.ready[fighter]
	if power and Spells[power] then
		if not had or had.power ~= power then
			if had then
				self:_undo(had)
			end
			self.ready[fighter] = self:_new(Spells[power], power, fighter, it)
			self.ctx.Stage.Sound:Play("ring.ready", { power = power, at = self.stand:World(fighter.at) })
		end
	elseif had then
		self:_undo(had)
		self.ready[fighter] = nil
		fighter.lift = 0
	end
end

function Magic:Use(power: string, me, it, told: any)
	self:Ready(me, nil)
	local row = Spells[power]
	if not row then
		return
	end
	local s = self:_new(if told.slid then Spells.slid else row, power, me, it)
	s.won, s.slid, s.pulls = told.won, told.slid, me.size >= it.size
	self.ctx.Stage.Sound:Play(
		"ring.power",
		{ power = power, body = me.size, slid = told.slid, at = self.stand:World(me.at) }
	)
	if not told.slid then
		self:_light(row)
		if row.on == "it" and not (power == "lasso" and not s.pulls) then
			self:_hold(power, it, me, row.beats or 1)
		end
	end
	table.insert(self.uses, s)
end

function Magic:Shows(stuff: string, me, it)
	local row = Traits.of[stuff]
	if row then
		self:_light(row)
		local place = self.stand:World(me.at)
		self.ctx.Stage.Sound:Play("ring.stuff", { stuff = stuff, body = me.size, at = place })
		table.insert(self.uses, self:_new(row, stuff, me, it))
	end
end

function Magic:Duet(one: string, other: string, it)
	local rows = ReplicatedStorage.Systems:FindFirstChild("Powers")
	local row = self.play and rows and require(rows.Meetings).of(one, other)
	if not row then
		return
	end
	local at = self.stand:World(it.home)
	self.play:Show({
		id = -1,
		power = row.gives,
		meet = row.id,
		size = clamp(it.size, 1, 2),
		stuff = "none",
		shape = "ring",
		x = at.X,
		z = at.Z,
		tx = at.X,
		tz = at.Z,
		reach = it.tall * 2,
		land = "toon",
		keys = {},
		user = 0,
		step = 1,
		from = false,
		last = 2.4,
	}, true)
end

function Magic:_hold(name: string, who, by, beats: number)
	local s = self:_new(Spells[name] or Traits.holds[name], name, who, by)
	s.beats = beats
	self.holds[who] = self.holds[who] or {}
	table.insert(self.holds[who], s)
end

-- The body it has now stays hanging there, a thin outline that still trembles.
function Magic:_trap(me, colour: Color3)
	self:_untrap(me)
	local ghost = me:Ghost(colour, 0.6)
	if ghost then
		self.traps[me] = {
			ghost = ghost,
			at = me.home:Lerp(me.at, 0.5) + V(0.35 * me.tall, 0, -0.2 * me.tall),
			turn = A(0, math.rad(me.turn) + pi, 0),
			t = 0,
		}
	end
end

function Magic:_untrap(me)
	local trap = self.traps[me]
	if trap then
		trap.ghost:Destroy()
		self.traps[me] = nil
	end
end

function Magic:Sprung(me, it)
	local middle = it.at + UP * it.tall * 0.5
	self:Burst("ring", middle, it.tall / 6, COLOURS.echo)
	self:Burst("smack", middle, it.tall / 8, COLOURS.echo)
	self:Sound("power.echo", it.at, 1.2)
	it.body:Squash(0.4)
	self:_untrap(me)
end

-- ─── The clock ───────────────────────────────────────────────────────────────────────

function Magic:Beat()
	for who, list in self.holds do
		for index = #list, 1, -1 do
			local s = list[index]
			if s.fresh then
				s.beats -= 1
			end
			s.fresh = true -- the beat in which it was hit does not count
			if s.beats <= 0 then
				table.remove(list, index)
				who.hint, who.lift = nil, 0
			end
		end
		if #list == 0 then
			self.holds[who] = nil
		end
	end
end

function Magic:Gone(fighter)
	self:Ready(fighter, nil)
	local rope = nil
	for _, s in self.holds[fighter] or {} do
		rope = if s.power == "lasso" then s else rope -- that one is what pulled the newcomer in
	end
	self.holds[fighter] = if rope then { rope } else nil
	fighter.hint, fighter.lift = nil, 0
end

function Magic:Step(dt: number)
	self.t += dt
	local function run(s, fn: string)
		s.was, s.t = if s.begun then s.t else -1, if s.begun then s.t + dt else 0
		s.begun = true
		if s.row[fn] then
			s.row[fn](self, s)
		end
	end
	for _, s in self.ready do
		run(s, "ready")
	end
	for _, list in self.holds do
		for _, s in list do
			if s.fresh and not s.row.stays then
				s.left = clamp((QUIET - s.t) / 0.25, 0, 1)
			end
			if s.fresh and s.left ~= 0 then
				run(s, "hold")
			end
		end
	end
	for index = #self.uses, 1, -1 do
		local s = self.uses[index]
		run(s, "use")
		local still = s.row.still
		if still and self:Past(s, still[1]) then
			self.stand.stage.Freeze(still[2])
		end
		if s.t > (s.row.long or Magic.LONG) then
			table.remove(self.uses, index)
			self:_undo(s)
		end
	end
	if self.lamp then
		self.lamp.left -= dt
		if self.lamp.left <= 0 then
			self:_dark()
		end
	end
	for _, trap in self.traps do
		trap.t += dt
		local shake = V(0.02 * sin(trap.t * 31), 0.02 * sin(trap.t * 23), 0) * (1 + sin(trap.t * 2))
		trap.ghost:PivotTo(self.stand:Frame(C(trap.at + shake) * trap.turn))
	end
	self:_moves()
	self:_colours()
	self.signs:Step()
	if self.play then
		self.play:Step(dt)
	end
end

function Magic:Count(): (number, number)
	local parts, rims = self.signs:Count(), 0
	for copy in self.doubles do
		for _, piece in copy:GetDescendants() do
			parts += if piece:IsA("BasePart") then 1 else 0
		end
	end
	for _ in self.rims do
		rims += 1
	end
	return parts, rims
end

function Magic:Clear()
	for _, s in self.uses do
		self:_undo(s)
	end
	for fighter, s in self.ready do
		self:_undo(s)
		fighter.lift = 0
	end
	for fighter in self.holds do
		fighter.lift = 0
	end
	self:_dark(0.2)
	for me in self.traps do
		self:_untrap(me)
	end
	table.clear(self.uses)
	table.clear(self.ready)
	table.clear(self.holds)
	table.clear(self.acts)
	self:_colours()
	self:_colours() -- the second time nobody has asked for them
	self.signs:Clear()
	if self.play then
		self.play:Clear()
	end
end

return Magic
