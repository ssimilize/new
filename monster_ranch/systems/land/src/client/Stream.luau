--!native
--!optimize 2
--[[
	Stream: the things of all lands near by, each as far away as it is large, a little work every frame.

		Stream.new(ctx, { factor = fn(row) -> number, gone = fn(key) -> boolean, taken = fn(site) -> boolean, shown = fn(one), hidden = fn(one),
		                             moved = fn(one, move | nil), changed = fn(one) }) -> stream
		                             one = { row, at, factor, long }: a thing that stands now, or not any more
		stream:Step()
		stream:Again(key, was?)      its size or being there has changed; it goes from `was` (a factor) to its size with a swing.
		                             One that was gone and is seen from here comes up out of the ground; one that goes, goes with a puff
		stream:Site(id)              a home site has been taken or left: its present goes or comes
		stream:Float(now)            what floats in a basin that runs dry goes down with the water (shared/Tide)
		stream:Aside(eye, dt)        what floats and is no larger than a house swims out of the eye's way, and home again behind it: in
		                             this player's picture only. As a wall it stays where the row says
		Stream.clear(x, z, away) -> x, z      a place out of that circle: away = { x, z, r, turn = radians round it meanwhile }
		stream:Root(row) -> instance | nil
		stream:Lay(row, move | nil)  the thing and all that is fastened to it stand at move * their place for now; nil: at their place again
		stream:Laid(row) -> boolean  it does, or a part of it
		stream:Carry(row, move | nil) somebody else moves it for a moment (client/Golden): what burns in it goes along
		stream:Lend(row, root | nil) client/Toys has it for a while and root is there instead; nil: it stands here again. What
		                             happens to it meanwhile (its size, a story) is said with `changed`
		stream:Waiting() -> count    how many are wanted and not down yet
		stream:Count() -> all, shown
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Things = require(ReplicatedStorage.Systems.Land.Things)
local Tide = require(ReplicatedStorage.Systems.Land.Tide)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Cover = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Cover)

local SEAMS, SITES = "seams", "sites" -- read like lands, after the last one
-- All are looked at once in so many frames; in fewer while the eye flies, and at the start.
local LOOKS, HASTE = 24, 8
local FAST = 70 -- studs a second
local STAY = 1.12 -- shown until so much farther
local BUCKETS = 6
local LOOK = 160 -- studs in which going and coming is shown
local SWING = 0.45 -- seconds in which a thing takes its new size
local ENDS = 5 -- frames in which it has it before Life lets go: what is far off is drawn in every fourth only
local ROOM = 3.5 -- studs between the eye and what swims by
local SWIMS, HOMEWARD, ROUND = 34, 9, 1.6 -- studs: the tallest that goes aside; studs a second on its way home; radians a second round the eye
local clamp, max, floor = math.clamp, math.max, math.floor

local Stream = {}
Stream.__index = Stream

function Stream.new(ctx: any, ask: any)
	return setmetatable({
		_ctx = ctx,
		_ask = ask,
		_all = {}, -- { one }
		_of = {}, -- [row] = one
		_lands = {}, -- those whose rows are read
		_turn = 0,
		_queue = table.create(BUCKETS),
		_waiting = 0,
		_shown = 0,
		_swings = {},
		_wheels = {},
		_floats = {},
		_began = nil,
	}, Stream)
end

local function measure(self: any, one: any)
	local row = one.row
	local head = row.on or row
	one.factor = self._ask.factor(head)
	one.gone = head.key and self._ask.gone(head.key) or head.site and self._ask.taken(head.site) or false
	one.at = Things.place(row, one.factor)
	local p = one.at.Position
	one.x, one.y, one.z = p.X, p.Y, p.Z
	-- What is fastened to another is seen as far as that one.
	one.long = max(head.wide, head.tall) * one.factor
	if row.toy then -- but not the seeds of a dandelion or the keys of a piano
		one.long = math.min(one.long, 2 * max(row.wide, row.tall) * one.factor)
	end
end

-- Where it stands now.
local function placed(one: any): CFrame
	return if one.laid then one.laid * one.at else one.at
end

-- So far from its place: with the water, and out of the eye's way.
local function off(one: any): Vector3
	local aside = one.aside
	return Vector3.new(if aside then aside.x else 0, one.deep or 0, if aside then aside.z else 0)
end

local function move(one: any, to: CFrame)
	if one.life then
		one.life:Move(to)
	elseif one.swing then
		one.swing:Move(to)
	else
		one.thing:PivotTo(to)
	end
end

-- Reads a land in a thread of its own: about 100 ms of work, a slice of every frame.
function Stream:_read(land: string)
	self._lands[land] = true
	self._reading = true
	task.spawn(function()
		local more = Cover.Work(0.001, 0.006)
		local function rest()
			if not more() then
				task.wait()
				more = Cover.Work(0.001, 0.006)
			end
		end
		local ok, err = pcall(function()
			for _, row in
				if land == SEAMS
					then Things.seams(rest)
					elseif land == SITES then Things.presents()
					else Things.of(land, rest)
			do
				if self._over then
					return
				end
				local one = { row = row }
				measure(self, one)
				table.insert(self._all, one)
				self._of[row] = one
				rest()
			end
		end)
		self._reading = false
		if not ok then
			warn("[land] could not read " .. land .. ": " .. tostring(err))
		end
	end)
end

function Stream:_put(one: any)
	local row, World = one.row, self._ctx.World
	local thing = World.Kit:Put(row.recipe, placed(one), {
		scale = row.scale * one.factor,
		shadow = if row.flat then false else nil,
		colour = row.colour,
	})
	if row.key then
		thing:SetAttribute("Body", row.key)
	end
	one.thing = thing
	self._shown += 1
	if row.live then
		one.life = World.Life:Add(thing, row.live)
	elseif row.wheel then
		one.life = World.Life:Add(thing, { far = one.long * 12 })
		self._wheels[one] = true
	end
	if (row.on or row).float then
		one.deep = 0
		self._floats[one] = true
	end
	self._ask.shown(one)
end

function Stream:_drop(one: any)
	if one.thing then
		self._ask.hidden(one)
		if one.swing and one.swing ~= one.life then
			one.swing:Stop()
		end
		self._ctx.World.Kit:Drop(one.thing)
		one.thing, one.life, one.swing, one.aside = nil, nil, nil, nil
		self._wheels[one] = nil
		self._floats[one] = nil
		self._swings[one] = nil
		self._shown -= 1
	end
end

-- How far below 0 the water carries it now; on the dry floor it lies.
local function sunk(one: any, now: number): number
	local row = one.row.on or one.row
	local level = Tide.at(row.x, row.z, now)
	return if level < 0 then max(level, math.min(Ground.Floor(row.x, row.z), 0)) else 0
end

function Stream:Float(now: number)
	for one in self._floats do
		local deep = sunk(one, now)
		if math.abs(deep - one.deep) > 0.02 then
			one.deep = deep
			move(one, placed(one) + off(one))
		end
	end
end

function Stream.clear(
	x: number,
	z: number,
	away: { x: number, z: number, r: number, turn: number? }
): (number, number)
	local dx, dz = x - away.x, z - away.z
	local far = math.sqrt(dx * dx + dz * dz)
	if far >= away.r then
		return x, z
	end
	local a = if far < 0.01 then 0 else math.atan2(dz, dx) + (away.turn or 0)
	return away.x + math.cos(a) * away.r, away.z + math.sin(a) * away.r
end

-- It is moved from where it is, not from its place: so it goes round the eye and never springs from one side to the other.
function Stream:Aside(eye: Vector3, dt: number)
	for one in self._floats do
		local row = one.row
		local tall, wide = row.tall * one.factor, row.wide * one.factor
		local aside = one.aside
		if row.on or one.laid or tall > SWIMS then
			continue
		end
		local near = wide / 2 + ROOM
		if not aside and (math.abs(eye.X - one.x) > near or math.abs(eye.Z - one.z) > near) then
			continue
		end
		local x, z = if aside then aside.x else 0, if aside then aside.z else 0
		local far = math.sqrt(x * x + z * z)
		local left = max(0, far - HOMEWARD * dt)
		if far > 0 then
			x, z = x / far * left, z / far * left
		end
		-- As wide as an egg around it is at the height of the eye.
		local high = (eye.Y - (one.y + (one.deep or 0) + tall * 0.4)) / (tall / 2 + ROOM)
		if math.abs(high) < 1 then
			-- round the eye, the shorter way home: or one that is met head on would swim before it for ever
			local hx, hz, dx, dz = one.x - eye.X, one.z - eye.Z, one.x + x - eye.X, one.z + z - eye.Z
			local round = math.atan2(dx * hz - dz * hx, dx * hx + dz * hz)
			x, z = Stream.clear(one.x + x, one.z + z, {
				x = eye.X,
				z = eye.Z,
				r = near * math.sqrt(1 - high * high),
				turn = clamp(round, -ROUND * dt, ROUND * dt),
			})
			x, z = x - one.x, z - one.z
		end
		if x * x + z * z < 0.0001 then
			if aside then
				one.aside = nil
				move(one, placed(one) + off(one))
			end
		elseif not aside or math.abs(aside.x - x) + math.abs(aside.z - z) > 0.01 then
			one.aside = { x = x, z = z }
			move(one, placed(one) + off(one))
		end
	end
end

function Stream:Root(row: any): any
	local one = self._of[row]
	return one and (one.thing or one.root)
end

function Stream:Lend(row: any, root: any)
	for _, part in { row, table.unpack(row.parts or {}) } do
		local one = self._of[part]
		if one and (part == row or part.toy) then
			one.lent, one.root = root ~= nil, if part == row then root else nil
			if root then
				self:_drop(one)
			elseif not one.thing and not one.gone then
				self:_put(one)
			end
		end
	end
end

-- Has somebody moved it, or a part of it?
function Stream:Laid(row: any): boolean
	for _, part in { row, table.unpack(row.parts or {}) } do
		local one = self._of[part]
		if one and one.laid then
			return true
		end
	end
	return false
end

function Stream:Waiting(): number
	return self._waiting + (if self._reading and self._shown == 0 then 1 else 0)
end

function Stream:Count(): (number, number)
	return #self._all, self._shown
end

-- Near enough that somebody may be looking at it.
function Stream:Lay(row: any, to: CFrame?)
	for _, part in { row, table.unpack(row.parts or {}) } do
		local one = self._of[part]
		if one and one.laid ~= to then
			one.laid = to
			if one.thing then
				move(one, placed(one) + off(one))
				self._ask.moved(one, to)
			elseif one.lent then
				self._ask.changed(self._of[part.on or part])
			end
		end
	end
end

function Stream:Carry(row: any, to: CFrame?)
	local one = self._of[row]
	if one and one.thing then
		self._ask.moved(one, if to and one.laid then to * one.laid else to or one.laid)
	end
end

function Stream:_seen(one: any): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and (one.at.Position - camera.CFrame.Position).Magnitude < max(LOOK, one.long * 12)
end

function Stream:_burst(name: string, one: any, factor: number)
	if self:_seen(one) then
		local size = max(one.row.wide, one.row.tall) * factor
		self._ctx.Stage.Fx:Burst(
			name,
			one.at.Position + Vector3.new(0, size * 0.3, 0),
			{ size = clamp(size / 5, 0.5, 6) }
		)
	end
end

function Stream:Again(key: string, was: number?)
	local row = Things.get(key)
	if row and self._of[row] then
		self:_again(row, was)
	end
end

-- Somebody has moved in there, or out.
function Stream:Site(id: string)
	if self._lands[SITES] then
		for _, row in Things.presents() do
			if row.site == id and not row.on and self._of[row] then
				self:_again(row)
			end
		end
	end
end

function Stream:_again(row: any, was: number?)
	for _, part in { row, table.unpack(row.parts or {}) } do
		local it = self._of[part]
		if not it then -- its land is being read just now
			continue
		end
		if it.lent then
			measure(self, it)
			self._ask.changed(it)
			continue
		end
		local before, shown, gone = it.factor, it.thing ~= nil, it.gone
		self:_drop(it)
		measure(self, it)
		if shown and it.gone and part == row then
			self:_burst("poof", it, before)
		end
		local grows = gone and not it.gone and self:_seen(it)
		if grows then
			before = 0.03 * it.factor
			if part == row then
				self:_burst("petals", it, it.factor)
			end
		end
		if (shown or grows) and not it.gone then
			self:_put(it)
			local from = (was or before) / it.factor
			if math.abs(from - 1) > 0.01 then
				it.swing = it.life or self._ctx.World.Life:Add(it.thing, {})
				it.from, it.since, it.ends = from, os.clock(), nil
				it.swing:Stretch(Vector3.one * from)
				self._swings[it] = true
			end
		end
	end
end

-- 1 = as far away as it is seen. close: how far what is only for close eyes is seen, as a share of its `within`.
local function smaller(eye: Vector3, reach: number, one: any, close: number): number
	if one.row.from and eye.Y < one.row.from then
		return math.huge
	end
	local dx, dy, dz = one.x - eye.X, one.y - eye.Y, one.z - eye.Z
	local far = max(one.long * reach, Config.LEAST) * (if one.row.far then Config.FAR else 1)
	if one.row.within then
		far = math.min(far, one.row.within * one.factor * close)
	end
	return (dx * dx + dy * dy + dz * dz) / (far * far)
end

function Stream:Step()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local clock = os.clock()
	self._began = self._began or clock
	local eye = camera.CFrame.Position
	local quality = self._ctx.Prefs.Quality()
	local reach, close = Config.REACH[quality] or Config.REACH[2], Config.WITHIN[quality] or 1

	-- The next land that is not read yet, the nearest first.
	local next, best = nil, math.huge
	for _, land in Lands.List do
		if not self._lands[land.id] then
			local d = max(math.abs(land.x - eye.X), math.abs(land.z - eye.Z))
			if d < best then
				next, best = land.id, d
			end
		end
	end
	next = next or (if not self._lands[SITES] then SITES elseif not self._lands[SEAMS] then SEAMS else nil)
	if next and not self._reading then
		self:_read(next)
	end

	local all, queue = self._all, self._queue
	local gone = clock - (self._last or clock)
	local fast = self._eye and (eye - self._eye).Magnitude > FAST * gone or clock - self._began < 8
	self._last, self._eye = clock, eye
	self._hurry = if fast then clock + 1 else self._hurry or 0
	for _ = 1, math.ceil(#all / (if clock < self._hurry then HASTE else LOOKS)) do
		self._turn = self._turn % #all + 1
		local one = all[self._turn]
		local d = smaller(eye, reach, one, close)
		if one.thing then
			if one.gone or d > STAY * STAY then
				self:_drop(one)
			end
		elseif not one.waits and not one.gone and not one.lent and d < 1 then
			one.waits = true
			self._waiting += 1
			local bucket = clamp(floor(math.sqrt(d) * BUCKETS) + 1, 1, BUCKETS)
			queue[bucket] = queue[bucket] or {}
			table.insert(queue[bucket], one)
		end
	end

	local more = Cover.Work(0.0015, 0.008)
	for bucket = 1, BUCKETS do -- the first are the nearest for their size
		local list = queue[bucket]
		while list and #list > 0 and more() do
			local one: any = table.remove(list)
			one.waits = nil
			self._waiting -= 1
			if
				not one.thing
				and not one.gone
				and not one.lent
				and smaller(eye, reach, one, close) < STAY * STAY
			then
				self:_put(one)
			end
		end
	end

	for one in self._swings do
		local t = (clock - one.since) / SWING
		if t >= 1 then
			one.swing:Stretch(Vector3.one)
			one.ends = (one.ends or 0) + 1
			if one.ends > ENDS then
				if one.swing ~= one.life then
					one.swing:Stop()
					-- Life moves the pieces and not the pivot, and from now on it is moved by its pivot: it may have been laid meanwhile.
					if one.thing:IsA("Model") then
						one.thing.WorldPivot = placed(one) + off(one)
					end
				end
				one.swing, one.ends = nil, nil
				self._swings[one] = nil
			end
		else
			-- over the goal once and back
			local k = 1 - math.exp(-5.5 * t) * math.cos(8 * t)
			one.swing:Stretch(Vector3.one * (one.from + (1 - one.from) * k))
		end
	end
	for one in self._wheels do
		one.life:Move(placed(one) * CFrame.Angles(0, 0, math.rad(one.row.wheel) * (clock % 3600)))
	end
end

function Stream:Destroy()
	self._over = true
	for _, one in self._all do
		self:_drop(one)
	end
	table.clear(self._all)
end

return Stream
