--[[
	Piece: one thing of the decor, alive. Its parts stand where content/Decor.luau says; an act (Acts/<world>.luau) moves
	them with springs and short runs, so two things at once never fight and all of it comes back to rest by itself.

		local piece = Piece.new(stage, id, cframe, { ghost?, scale?, row?, act? })     stage: see Troupe
		piece:Resize(scale, now?)    it springs into another size; its act goes on
		piece:Touch(guest, how)      how = "touch" (walked into it) | "tap" (a finger; else touch) | "pet" | "giant"
		piece:Step(dt, beat, out)    out = { parts, places }: what moves this frame, for one BulkMoveTo
		piece:Move(cframe)           piece:Destroy()

	For acts, `name` is a part ("cap") or "all", the piece as a whole around the spot where it stands:
		p:Kick(name, channel, power)   channels: up (studs) tilt roll turn (degrees) fat (share: -0.5 is half as high)
		p:Goal(name, channel, value)   stays there until the next goal
		p:Shift(name, cframe?)         moved by hand, in the frame of the part; nil = back at its place
		p:Run(seconds, fn(share, t), done) -> stop       every frame for so long; math.huge = until stopped
		p:After(seconds, fn)           p:Busy(seconds)     p:Flat(share, seconds)
		p:Carry(x, y, z) -> CFrame    where something stands that this one carries, in the world
		p:Frame(name) -> CFrame        where it is now     p:Spot(x, y, z) -> Vector3   in the frame of the piece
		p:Burst(effect, where, options)   where: name, Vector3 of the piece's frame, or nil = its middle
		p:BurstAt(effect, position, options)     p:Shake(strength)     p:Star(far) -> Vector3?   somebody to look at
		p:Sound(name, pitch?, volume?)    p:Note(step)
		p:Loose(recipe, options) -> { At(cframe), Drop() }       another thing, gone with the piece
		p:Throw(recipe, { from, to, height, seconds, spin, scale, colour, stay, done })   in the world
		p:Glow(name, colour?)          tints a part; nil = as it was
		p:Say(text, options)           a word that pops up over it
		p.State                        a table for the act

	A piece may be larger or smaller than it was made (systems/home). An act does not know: it plays in the size the piece was
	made in, and everything it says is stretched around the spot where the piece stands. So positions from outside go through
	p:In(world) -> where that is for the act, and what it says through p:Out(position or cframe) -> world. p.Scale = how much.
]]

local replicated = game:GetService("ReplicatedStorage")
local Rig = require(script.Parent.Parent.Rig)
local Spring = require(replicated.Packages.Spring)

local Piece = {}
Piece.__index = Piece

local TAU = 2 * math.pi
-- swings a second, damping, and what one unit of a kick is
local CHANNELS: { [string]: { number } } = {
	up = { 2.2, 0.24, 1 },
	tilt = { 1.7, 0.2, math.rad(1) },
	roll = { 1.7, 0.2, math.rad(1) },
	turn = { 1.1, 0.3, math.rad(1) },
	fat = { 2.9, 0.2, 1 },
}

local function gather(part: any)
	local thing, list = part.thing, {}
	local pivot = thing:GetPivot():Inverse()
	local all = thing:GetDescendants()
	if thing:IsA("BasePart") then
		table.insert(all, 1, thing)
	end
	for _, one in all do
		if one:IsA("BasePart") then
			local offset = pivot * one.CFrame
			table.insert(list, {
				part = one,
				offset = offset,
				size = one.Size,
				straight = offset.RightVector.X > 0.999 and offset.UpVector.Y > 0.999,
			})
		end
	end
	part.list, part.stretch, part.grown, part.moved = list, nil, nil, true
end

local function limb(name: string, rest: CFrame): any
	return { name = name, rest = rest, springs = {}, awake = false }
end

function Piece.new(stage: any, id: string, cframe: CFrame, options: any?)
	local o = options or {}
	local row = o.row or Rig.Row(id)
	local scale = o.scale or 1
	local self = setmetatable({
		Id = id,
		Row = row,
		Size = row.size,
		At = cframe,
		Scale = scale,
		State = {},
		stage = stage,
		act = (not o.ghost and (o.act or stage.act(id))) or {},
		grown = Spring.new(scale, 1.9, 0.42),
		all = limb("all", CFrame.identity),
		parts = {},
		order = {},
		runs = {},
		loose = {},
		later = {},
		clock = 0,
		busy = 0,
		phase = (cframe.X * 0.37 + cframe.Z * 0.21) % 1,
		gone = false,
	}, Piece)
	local Kit = stage.ctx.World.Kit
	for _, one in row.parts do
		local name = one.as or one[1]
		local part: any = limb(name, Rig.Rest(one))
		part.scale = one[8] or 1
		part.colour = one.colour and Color3.fromHex(string.format("%06x", one.colour))
		part.made = scale
		part.thing = Kit:Put(Rig.Recipe(row, one), self:Out(cframe * part.rest), {
			parent = stage.folder,
			scale = part.scale * scale,
			colour = part.colour,
			shadow = if o.ghost then false else nil,
		})
		part.unwatch = Kit:Watch(part.thing, function(gone)
			if not gone then
				gather(part)
			end
		end)
		gather(part)
		self.parts[name] = part
		table.insert(self.order, part)
	end
	if self.act.start then
		self.act.start(self)
	end
	return self
end

-- ─── Its size ────────────────────────────────────────────────────────────────────────

function Piece:Out(where: any): any
	local s = self.Scale
	if s == 1 then
		return where
	end
	local origin = self.At.Position
	if typeof(where) == "CFrame" then
		return where.Rotation + (origin + (where.Position - origin) * s)
	end
	return origin + (where - origin) * s
end

function Piece:In(where: Vector3): Vector3
	local origin = self.At.Position
	return if self.Scale == 1 then where else origin + (where - origin) / self.Scale
end

function Piece:Resize(scale: number, now: boolean?)
	self.grown.Goal = scale
	if now then
		self.grown:Set(scale)
		self.Scale = scale
		self.all.moved = true
	else
		self.growing = true
	end
end

-- Large things sound deeper.
local function deep(self: any, pitch: number?): number?
	return if self.Scale == 1 then pitch else (pitch or 1) * math.clamp(self.Scale ^ -0.22, 0.45, 1.6)
end

-- ─── For acts ────────────────────────────────────────────────────────────────────────

local function find(self: any, name: string): any
	return if name == "all" then self.all else assert(self.parts[name], self.Id .. " has no part " .. name)
end

local function channel(self: any, name: string, kind: string): (any, number)
	local part, row = find(self, name), CHANNELS[kind]
	local spring = part.springs[kind]
	if not spring then
		spring = Spring.new(0, row[1], row[2])
		part.springs[kind] = spring
	end
	part.awake = true
	return spring, row[3]
end

function Piece:Kick(name: string, kind: string, power: number)
	local spring, unit = channel(self, name, kind)
	-- The power is how far it swings out, not a speed.
	spring:Kick(power * unit * spring.Speed * TAU * 1.25 * self.stage.much())
end

function Piece:Goal(name: string, kind: string, value: number)
	local spring, unit = channel(self, name, kind)
	spring.Goal = value * unit
end

function Piece:Shift(name: string, cframe: CFrame?)
	local part = find(self, name)
	part.shift, part.moved = cframe, true
end

function Piece:Run(seconds: number, fn: (number, number, number) -> (), done: (() -> ())?): () -> ()
	local run = { seconds = seconds, t = 0, fn = fn, done = done }
	table.insert(self.runs, run)
	return function()
		run.over = true
	end
end

function Piece:After(seconds: number, fn: () -> ())
	table.insert(self.later, { at = self.clock + seconds, fn = fn })
end

function Piece:Busy(seconds: number)
	self.busy = math.max(self.busy, self.clock + seconds)
end

function Piece:Spot(x: number, y: number, z: number): Vector3
	return (self.At * CFrame.new(x, y, z)).Position
end

local function whole(self: any): CFrame
	local s = self.all.springs
	local at = self.At
	if self.all.shift then
		at *= self.all.shift
	end
	if s.up then
		at *= CFrame.new(0, s.up.Position, 0)
	end
	if self.hop then
		at *= self.hop
	end
	if s.turn or s.tilt or s.roll then
		at *= CFrame.Angles(0, if s.turn then s.turn.Position else 0, 0) * CFrame.Angles(
			if s.tilt then s.tilt.Position else 0,
			0,
			if s.roll then s.roll.Position else 0
		)
	end
	return at
end

-- The ground shook: up and crooked for a moment (Stage.Ground).
function Piece:Hop(rise: number, tilt: CFrame)
	self.hop = if rise > 0 then CFrame.new(0, rise, 0) * tilt else nil
	self.all.moved = true
end

-- Where something stands that is carried: studs from the foot, in the size this piece was made in. It rides along on every
-- hop, tilt and squash.
function Piece:Carry(x: number, y: number, z: number): CFrame
	local fat = self.all.springs.fat
	local high = if fat then 1 + math.max(-0.92, fat.Position) else 1
	return self:Out(whole(self) * CFrame.new(x, y * high, z))
end

function Piece:Frame(name: string): CFrame
	if name == "all" then
		return whole(self)
	end
	local part = find(self, name)
	return whole(self) * part.rest * (part.shift or CFrame.identity)
end

local function place(self: any, where: any): Vector3
	if where == nil then
		return self:Spot(0, self.Size * 0.6, 0)
	elseif type(where) == "string" then
		return self:Frame(where).Position
	end
	return (self.At * CFrame.new(where)).Position
end

function Piece:Burst(effect: string, where: any?, options: any?)
	if self.stage.near(self) then
		local o = options or {}
		if self.Scale ~= 1 then
			o = table.clone(o)
			o.size = (o.size or 1) * self.Scale
		end
		self.stage.ctx.Stage.Fx:Burst(effect, self:Out(place(self, where)), o)
	end
end

-- `at` anywhere, not in the frame of the piece.
function Piece:BurstAt(effect: string, at: Vector3, options: any?)
	self:Burst(effect, self.At:PointToObjectSpace(at), options)
end

-- Who is near and looked at: where, or nil.
function Piece:Star(far: number): Vector3?
	local star = self.stage.star(self, far * self.Scale)
	return star and self:In(star)
end

function Piece:Shake(strength: number)
	self.stage.ctx.Stage.Camera:Shake(math.min(1, strength * math.sqrt(self.Scale)), self.At.Position)
end

function Piece:Sound(name: string, pitch: number?, volume: number?)
	if self.stage.near(self) then
		self.stage.ctx.Stage.Sound:Play(
			name,
			{ at = self:Out(place(self, nil)), pitch = deep(self, pitch), volume = volume }
		)
	end
end

function Piece:Note(step: number)
	if self.stage.near(self) then
		self.stage.ctx.Stage.Sound:Note(step, { volume = 0.7 })
	end
end

function Piece:Loose(recipe: string, options: any?): any
	local Kit = self.stage.ctx.World.Kit
	local o = options or {}
	if not Kit:Has(recipe) then -- somebody else's thing that is not there (yet): the show goes on without it
		return { At = function() end, Drop = function() end }
	end
	local thing = Kit:Put(recipe, self:Out(o.at or self.At), {
		parent = self.stage.folder,
		scale = (o.scale or 1) * self.Scale,
		colour = o.colour,
		shadow = false,
	})
	local loose: any = { thing = thing }
	self.loose[loose] = true
	function loose.At(_, cframe: CFrame)
		if self.loose[loose] then
			thing:PivotTo(self:Out(cframe))
		end
	end
	function loose.Drop()
		if self.loose[loose] then
			self.loose[loose] = nil
			Kit:Drop(thing)
		end
	end
	return loose
end

function Piece:Throw(recipe: string, o: any): any
	local loose = self:Loose(recipe, { scale = o.scale, colour = o.colour, at = CFrame.new(o.from) })
	local seconds, high, spin = o.seconds or 1, o.height or 6, o.spin or 1
	local to = o.to
	local way = (to - o.from) * Vector3.new(1, 0, 1)
	local turn = if way.Magnitude > 0.1 then CFrame.lookAt(Vector3.zero, way).Rotation else CFrame.identity
	self:Run(seconds, function(share)
		local at = o.from:Lerp(to, share) + Vector3.new(0, 4 * high * share * (1 - share), 0)
		loose:At(CFrame.new(at) * turn * CFrame.Angles(-share * spin * TAU, 0, 0))
	end, function()
		if o.done then
			o.done(loose)
		end
		if o.stay then
			self:After(o.stay, loose.Drop)
		else
			loose.Drop()
		end
	end)
	return loose
end

function Piece:Glow(name: string, colour: Color3?)
	local part = find(self, name)
	for _, one in part.list do
		one.own = one.own or one.part.Color
		one.part.Color = colour or one.own
	end
end

function Piece:Say(text: string, options: any?)
	if self.stage.near(self) then
		self.stage.say(text, self:Out(self:Spot(0, self.Size * 1.3 + 2, 0)), options)
	end
end

-- Pressed flat by something heavy; then it pops up again, higher than it was.
function Piece:Flat(share: number?, seconds: number?)
	self:Goal("all", "fat", -(share or 0.8))
	self:Burst("dust", Vector3.new(0, 0.3, 0), { size = self.Size / 3 })
	self:After(seconds or 0.7, function()
		self:Goal("all", "fat", 0)
		self:Kick("all", "fat", 0.35)
		self:Sound("bounce", 0.8)
	end)
end

-- ─── Touched ─────────────────────────────────────────────────────────────────────────

local HOW = { touch = "touch", tap = "tap", pet = "pet", giant = "giant" }

function Piece:Touch(guest: any, how: string): boolean
	guest.piece = self
	local act = self.act
	local first = self.order[1].name
	if self.busy > self.clock and how ~= "giant" then
		self:Kick(first, "fat", -0.05) -- it noticed, and is busy
		return false
	end
	local fn = act[HOW[how]]
	if how == "giant" then
		if fn then
			fn(self, guest)
		else
			self:Flat()
			self:Sound("squeak", 0.7)
		end
	else
		self:Kick(first, "fat", -0.09)
		fn = fn or act.touch
		if fn then
			fn(self, guest)
		end
	end
	self.stage.played(self, how)
	return true
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

local function settle(part: any, dt: number)
	local awake = false
	for _, spring in part.springs do
		spring:Step(dt)
		if spring:Asleep() then
			spring:Set(spring.Goal)
		else
			awake = true
		end
	end
	part.awake, part.moved = awake, true
end

local function idle(row: any, phase: number, beat: number, much: number): (CFrame, number)
	local round = beat / (row.period or 4) + (row.phase or phase)
	local wave = math.sin(round * TAU)
	local x, y, rx, ry, rz = 0, 0, 0, 0, 0
	if row.bob then
		y += row.bob * wave * much
	end
	if row.sway then
		rz += math.rad(row.sway) * wave * much
		rx += math.rad(row.sway) * 0.45 * math.sin(round * TAU * 0.62 + 1.3) * much
	end
	if row.nod then
		rx += math.rad(row.nod) * wave * much
	end
	if row.swing then
		rz += math.rad(row.swing) * wave * much
	end
	if row.spin then
		ry = (round * row.spin % 1) * TAU
	end
	if row.roll then
		rz += (round * row.roll % 1) * TAU
	end
	if row.hop and much == 1 then
		local t = beat / (row.period or 4) % 1
		y += row.hop * 4 * t * (1 - t)
	end
	return CFrame.new(x, y, 0) * CFrame.Angles(rx, ry, rz), (row.breathe or 0) * wave * much
end

function Piece:Step(dt: number, beat: number, parts: { any }, places: { any })
	self.clock += dt
	-- What was meant for later.
	local index = 1
	while index <= #self.later do
		local one = self.later[index]
		if one.at <= self.clock then
			table.remove(self.later, index)
			one.fn()
			if self.gone then
				return
			end
		else
			index += 1
		end
	end
	for at = #self.runs, 1, -1 do
		local run = self.runs[at]
		if run and not run.over then
			run.t += dt
			local share = math.min(1, run.t / run.seconds)
			run.fn(share, run.t, dt)
			if share >= 1 and not run.over then
				run.over = true
				if run.done then
					run.done()
				end
			end
		end
		if self.gone then
			return
		end
	end
	for at = #self.runs, 1, -1 do
		if self.runs[at].over then
			table.remove(self.runs, at)
		end
	end
	if self.act.step then
		self.act.step(self, dt, beat)
	end
	self:_draw(dt, beat, parts, places)
end

function Piece:_draw(dt: number, beat: number, parts: { any }, places: { any })
	local all = self.all
	if self.growing then
		local grown = self.grown
		self.Scale = math.max(0.02, grown:Step(dt))
		if grown:Asleep(0.002) then
			self.Scale, self.growing = grown.Goal, false
		end
		all.moved = true
	end
	if all.awake then
		settle(all, dt)
	end
	local moved = all.moved
	all.moved = false
	local base = whole(self)
	local fat = if all.springs.fat then math.max(-0.92, all.springs.fat.Position) else 0
	local rows, much = self.act.idle, self.stage.much()
	for _, part in self.order do
		if part.awake then
			settle(part, dt)
		end
		local row = rows and rows[part.name]
		if not (row or moved or part.moved) then
			continue
		end
		part.moved = false
		local s = part.springs
		local own = if s.fat then math.max(-0.92, s.fat.Position) else 0
		local rest = part.rest
		local high = 1 + fat
		local wide = 1 / math.sqrt(math.max(0.25, high))
		if fat ~= 0 then
			rest = rest.Rotation + rest.Position * Vector3.new(wide, high, wide)
		end
		local at = base * rest * (part.shift or CFrame.identity)
		if s.up then
			at *= CFrame.new(0, s.up.Position, 0)
		end
		if s.turn or s.tilt or s.roll then
			at *= CFrame.Angles(0, if s.turn then s.turn.Position else 0, 0) * CFrame.Angles(
				if s.tilt then s.tilt.Position else 0,
				0,
				if s.roll then s.roll.Position else 0
			)
		end
		if row then
			local more, grown = idle(row, self.phase, beat, much)
			at *= more
			own += grown
		end
		local tall = high * (1 + own)
		local broad = wide / math.sqrt(math.max(0.25, 1 + own))
		local stretch = Vector3.new(broad, tall, broad)
		local sized = part.stretch == nil and stretch ~= Vector3.one
			or part.stretch ~= nil and (stretch - part.stretch).Magnitude > 0.004
		if sized then
			part.stretch = stretch
		end
		local now = part.stretch or Vector3.one
		local grown = self.Scale / part.made -- since the kit gave it
		if grown ~= (part.grown or 1) then
			part.grown, sized = grown, true
		end
		now *= grown
		at = self:Out(at)
		for _, one in part.list do
			if sized then
				one.part.Size = one.size * (if one.straight then now else Vector3.one * grown)
			end
			table.insert(parts, one.part)
			table.insert(places, at * (one.offset.Rotation + one.offset.Position * now))
		end
	end
end

function Piece:Move(cframe: CFrame)
	self.At = cframe
	self.all.moved = true
	self.all.awake = true
end

-- Something of it moves right now, so it must be stepped even when nobody looks.
function Piece:Playing(): boolean
	return #self.runs > 0 or #self.later > 0 or self.growing == true
end

function Piece:Destroy()
	if self.gone then
		return
	end
	self.gone = true
	if self.act.stop then
		self.act.stop(self)
	end
	local Kit = self.stage.ctx.World.Kit
	for _, part in self.order do
		part.unwatch()
		Kit:Drop(part.thing)
	end
	for loose in table.clone(self.loose) do
		loose.Drop()
	end
	self.runs, self.later = {}, {}
end

return Piece
