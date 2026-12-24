--[[
	Place: what a world pack gets to build with. One for each place that stands; everything made through it is taken
	down with the layer in which it was made.

		place.Place, .Zone       its number (1 to 9 worlds, above them the Deep Sky), zone 0 for a world
		place.Id, .World         "toon", its row of content/Worlds       place.Colours    base second third accent ink
		place.Tint               Color3 of a zone, nil in a world: Put uses it by itself
		place.Floor, .Top, .Height   studs over the ranch, and what lies between
		place.Rng                always the same row of numbers for this place
		place.Quality            1 weak phone, 2, 3                       place.Data       a table for the pack
		place.Gate               where the way goes through its floor, when somebody is coming
		place.Eye()              where the watcher is, about: camera and a little ahead
		place.Still              true in a picture (Stack:Picture): nothing moves there
		place.Folder, .Kit, .Life, .Stage, .Critters

		place:At(share, angle, radius, dy?) -> CFrame   share 0 to 1 of the height, angle in turns (0 to 1) around the tower. Its front
		                         (+z) looks to the way: outwards inside of it, inwards outside
		place:Around(radius, count, fn)   fn(cframe at the floor, index, angle in turns)
		place:Put(name, cframe, { scale, colour, shadow, live, hop }) -> thing    a Kit thing; live = movements of World.Life;
		                         above 100 studs it throws no shadow unless shadow = true; hop = true: it stands on the
		                         grass and jumps when a giant lands (Stage.Ground)
		place:Dough({ bag, asleep, awake }, cframe)   the piece of a floor that gives way to a head: Dough.luau
		place:Few(count)         fewer on weak phones                     place:Breathe()  between two steps of long work; Put does it
		place:Own(fn)            runs when this layer goes
		place:Say(at, since, when, sound, { at, pitch, volume })   a sound once, as `since` of the moment `at` comes to `when`;
		                         from its middle unless told where. Call it in every step
		place:Drop(thing)        earlier than its layer           place:Swap(thing, name)   another recipe in its place
		place:Moves(thing)       the handle of its movements (after a Swap)
		place:Carry(thing, cframe)   it lives somewhere else now, with its movements, also after a Swap
		place:Clear(at, radius)  makes room: takes away what the body put there, or will put there later; Put with
		                         { stay = true } is never taken away
		place:Watch(thing, { near, turn, hop, seen })   it turns its front to the flyer within `near` studs, at `turn` a second
		                         (6), and jumps `hop` studs when it notices; seen(on) tells the pack
]]

local Content = game:GetService("ReplicatedStorage").Content

local Laws = require(Content.Laws)
local Sky = require(Content.Sky)
local SkyRules = require(Content.SkyRules)

local Dough = require(script.Parent.Dough)

type Any = any

local TAU = 2 * math.pi
local DARK = 100 -- studs over the ranch: what floats higher throws no shadow unless it asks for one

local Place = {}
Place.__index = Place

-- A zone of the Deep Sky is a known world under a sky rule: everything in it wears the colour of the rule.
function Place.tint(number: number): Color3?
	local rule = SkyRules.ofZone(Laws.zone(number))
	return if rule then rule.tint else nil
end

function Place.new(stack: Any, number: number, world: Any): Any
	local kernel = stack._kernel
	local floor, top = Laws.floorStuds(number), Laws.floorStuds(number + 1)
	local folder = Instance.new("Folder")
	folder.Name = string.format("%d %s", number, world.id)
	folder.Parent = stack._folder
	return setmetatable({
		_stack = stack,
		_layer = nil :: Any,
		_watchers = {},
		Place = number,
		Zone = Laws.zone(number),
		Id = world.id,
		World = world,
		Colours = world.colours,
		Tint = Place.tint(number),
		Floor = floor,
		Top = top,
		Height = top - floor,
		Origin = CFrame.new(0, floor, 0),
		Rng = nil :: Any, -- each layer brings its own
		Quality = kernel.Prefs.Quality(),
		Data = {},
		Folder = folder,
		Kit = stack._world.Kit,
		Life = stack._world.Life,
		Stage = kernel.Core.Stage,
		Critters = kernel.Core.Critters,
	}, Place)
end

function Place:Eye(): Vector3
	return self._stack.Eye
end

function Place:At(share: number, angle: number, radius: number, dy: number?): CFrame
	local a = angle * TAU
	local turn = math.pi / 2 - a + (if radius > Sky.RING then math.pi else 0)
	return CFrame.new(
		math.cos(a) * radius,
		self.Floor + share * self.Height + (dy or 0),
		math.sin(a) * radius
	) * CFrame.Angles(0, turn, 0)
end

function Place:Around(radius: number, count: number, fn: (CFrame, number, number) -> ())
	for index = 1, count do
		local angle = (index - 1) / count
		fn(self:At(0, angle, radius), index, angle)
	end
end

function Place:Few(count: number): number
	return if self.Quality >= 2 then count else math.ceil(count * 0.6)
end

function Place:Breathe()
	self._stack:_breathe()
end

function Place:Own(fn: () -> ())
	table.insert(self._layer.things, { gone = fn })
end

-- Going back in time (a new way) arms it again; whoever comes too late does not hear it.
function Place:Say(at: Any, since: number, when: number, name: string, options: Any?)
	local said = at.data.said
	if not said then
		said = {}
		at.data.said = said
	end
	local own = said[name]
	if not own then
		own = {}
		said[name] = own
	end
	local was = own[when]
	own[when] = since
	if not was or was >= when or since < when or since >= when + 0.5 or self.Still then
		return
	end
	local o = options or {}
	self.Stage.Sound:Play(name, { at = o.at or at.cframe.Position, pitch = o.pitch, volume = o.volume })
end

local function multiply(a: Color3?, b: Color3?): Color3?
	if a and b then
		return Color3.new(a.R * b.R, a.G * b.G, a.B * b.B)
	end
	return a or b
end

local function parts(instance: Any): number
	return if instance:IsA("BasePart") then 1 else #instance:GetChildren()
end

function Place:Put(name: string, cframe: CFrame, options: Any): Any
	local o = options or {}
	local shadow = o.shadow
	if shadow == nil and cframe.Position.Y > DARK then
		shadow = false
	end
	local dress = {
		scale = o.scale,
		colour = multiply(o.colour, if o.plain then nil else self.Tint),
		shadow = shadow,
		parent = self.Folder,
	}
	local thing = self.Kit:Put(name, cframe, dress)
	local record: Any = {
		instance = thing,
		options = dress,
		live = o.live,
		stay = o.stay,
		parts = function()
			return parts(thing)
		end,
	}
	if o.live and not self.Still then
		record.life = self.Life:Add(thing, o.live)
	end
	if o.hop and not self.Still then
		local life = record.life
		local jumps: any = if life
			then function(rise: number, tilt: CFrame)
				life:Move((cframe + Vector3.new(0, rise, 0)) * tilt)
			end
			else thing
		record.hop = self.Stage.Ground:Add(jumps, cframe.Position)
	end
	table.insert(self._layer.things, record)
	self:Breathe()
	return thing, record.life
end

-- Gives one thing back before its layer goes.
function Place:Drop(thing: Any)
	for _, row in { self._stack._rows[self.Place] } do
		for _, layer in row.layers do
			for index, record in layer.things do
				if record.instance == thing then
					table.remove(layer.things, index)
					self:_away(record)
					return
				end
			end
		end
	end
end

-- Whose thing is this? The one that has it now; only then the one that had it at first. (What a Swap gave back is on the shelf of the
-- kit and may stand for somebody else by now.)
function Place:_record(thing: Any): Any
	local first
	for _, layer in self._stack._rows[self.Place].layers do
		for _, record in layer.things do
			if record.instance then
				if record.instance == thing then
					return record
				elseif record.first == thing then
					first = first or record
				end
			end
		end
	end
	return first
end

-- Another thing in the place of this one: it keeps its movements, and who watched goes on watching.
function Place:Swap(thing: Any, name: string): Any
	local record = self:_record(thing)
	return if record then self:_change(record, name) else thing
end

function Place:_change(record: Any, name: string): Any
	local at = record.instance
	if at.Name == name then
		return at
	end
	-- Where it lives, not where it is drawn: moved while it rested, it would wake up at its old place.
	local home = if record.life then record.life:Home() else at:GetPivot()
	local new = self.Kit:Put(name, home, record.options)
	local watcher = self._watchers[at]
	if record.life then
		record.life:Stop()
		record.life = self.Life:Add(new, record.live)
	end
	if watcher then
		self._watchers[at] = nil
		watcher.thing, watcher.life = new, record.life
		self._watchers[new] = watcher
	end
	self.Kit:Drop(at)
	record.instance, record.first = new, record.first or at
	record.parts = function()
		return parts(new)
	end
	return new
end

function Place:Dough(names: any, cframe: CFrame): Any
	return Dough.new(self, names, cframe)
end

function Place:Moves(thing: Any): Any
	for _, layer in self._stack._rows[self.Place].layers do
		for _, record in layer.things do
			if record.instance == thing then
				return record.life
			end
		end
	end
	return nil
end

-- Another place for something that moves by itself, also after a Swap: `thing` may be what Put gave at first.
function Place:Carry(thing: Any, cframe: CFrame)
	local record = self:_record(thing)
	if record then
		local now = record.instance
		if record.life then
			record.life:Move(cframe)
		end
		-- Who watches turns around its own home, in every frame.
		local watcher = self._watchers[now]
		if watcher then
			watcher.home = cframe
		end
		-- Life moves the parts; the pivot of a model has to be told.
		if not record.life then
			now:PivotTo(cframe)
		elseif now:IsA("Model") then
			now.WorldPivot = cframe
		end
	end
end

-- Takes away what stands within `radius` of a spot, for something bigger that comes there.
function Place:Clear(at: Vector3, radius: number)
	local mine = self._layer
	if mine and mine.kind == "moments" then
		-- On most flights the body is built after the moments: then it makes this room itself (Place:_room).
		mine.rooms = mine.rooms or {}
		table.insert(mine.rooms, { at, radius })
	end
	self:_empty(at, radius)
end

function Place:_room()
	local moments = self._stack._rows[self.Place].layers.moments
	for _, room in moments and moments.rooms or {} do
		self:_empty(room[1], room[2])
	end
end

function Place:_empty(at: Vector3, radius: number)
	for _, layer in self._stack._rows[self.Place].layers do
		if layer.kind == "body" then
			for index = #layer.things, 1, -1 do
				local record = layer.things[index]
				if
					record.instance
					and not record.stay
					and (record.instance:GetPivot().Position - at).Magnitude < radius
				then
					table.remove(layer.things, index)
					self:_away(record)
				end
			end
		end
	end
end

function Place:_away(record: Any)
	record.lost = true
	if record.hop then
		record.hop()
	end
	if record.life then
		record.life:Stop()
	end
	if record.instance then
		self._watchers[record.instance] = nil
		self.Kit:Drop(record.instance)
	elseif record.gone then
		record.gone()
	end
end

function Place:_destroy()
	self.Folder:Destroy()
end

-- ─── Those who notice ───────────────────────────────────────────────────────────

function Place:Watch(thing: Any, options: Any)
	local o = options or {}
	local home = thing:GetPivot()
	self._watchers[thing] = {
		thing = thing,
		life = o.life,
		home = home,
		near = o.near or 110,
		turn = o.turn or 6,
		hop = o.hop or 0,
		seen = o.seen,
		tilt = o.tilt or 0,
		on = false,
		yaw = 0,
		pitch = 0,
		jump = 1,
	}
end

function Place:_tick(dt: number, _beat: number)
	local eye = self:Eye()
	for thing, w in self._watchers do
		local way = eye - w.home.Position
		local far = way.Magnitude
		local on = far < w.near
		if on ~= w.on then
			w.on = on
			if on and w.hop > 0 then
				w.jump = 0
			end
			if w.seen then
				w.seen(on)
			end
		end
		local yaw, pitch = 0, 0
		if on then
			local there = w.home:VectorToObjectSpace(way)
			yaw = math.atan2(there.X, there.Z)
			pitch = math.clamp(math.asin(math.clamp(there.Y / far, -1, 1)), -w.tilt, w.tilt)
		end
		local share = 1 - math.exp(-w.turn * dt)
		local dy = (yaw - w.yaw + math.pi) % TAU - math.pi
		local moving = math.abs(dy) > 0.004 or math.abs(pitch - w.pitch) > 0.004 or w.jump < 1
		if moving and dt > 0 then
			w.yaw += dy * share
			w.pitch += (pitch - w.pitch) * share
			w.jump = math.min(1, w.jump + dt * 2.2)
			local cframe = w.home
				* CFrame.new(0, w.hop * 4 * w.jump * (1 - w.jump), 0)
				* CFrame.Angles(0, w.yaw, 0)
				* CFrame.Angles(-w.pitch, 0, 0)
			if w.life then
				-- Kit dresses a thing again (near, far) at its pivot; Life moves only the parts.
				if thing:IsA("Model") then
					thing.WorldPivot = cframe
				end
				w.life:Move(cframe)
			else
				thing:PivotTo(cframe)
			end
		end
	end
end

return Place
