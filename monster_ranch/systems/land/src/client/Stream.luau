--!native
--!optimize 2
--[[
	Stream: the things of all lands near by, each as far away as it is large, a little work every frame.

		Stream.new(ctx, { factor = fn(row) -> number, gone = fn(key) -> boolean }) -> stream
		stream:Step()
		stream:Again(key, was?)      its size or being there has changed; it goes from `was` (a factor) to its size with a swing
		stream:Root(row) -> instance | nil
		stream:Waiting() -> count    how many are wanted and not down yet
		stream:Count() -> all, shown
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Things = require(ReplicatedStorage.Systems.Land.Things)

local SEAMS = "seams" -- read like a land, after the last one
local LOOKS = 8 -- all are looked at once in so many frames
local STAY = 1.12 -- shown until so much farther
local BUCKETS = 6
local SWING = 0.45 -- seconds in which a thing takes its new size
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
		_began = nil,
	}, Stream)
end

local function measure(self: any, one: any)
	local row = one.row
	local head = row.on or row
	one.factor = self._ask.factor(head)
	one.gone = head.key and self._ask.gone(head.key) or false
	one.at = Things.place(row, one.factor)
	local p = one.at.Position
	one.x, one.y, one.z = p.X, p.Y, p.Z
	-- What is fastened to another is seen as far as that one.
	one.long = max(head.wide, head.tall) * one.factor
end

function Stream:_read(land: string)
	self._lands[land] = true
	for _, row in if land == SEAMS then Things.seams() else Things.of(land) do
		local one = { row = row }
		measure(self, one)
		table.insert(self._all, one)
		self._of[row] = one
	end
end

function Stream:_put(one: any)
	local row, World = one.row, self._ctx.World
	local thing = World.Kit:Put(row.recipe, one.at, {
		scale = row.scale * one.factor,
		shadow = if row.flat then false else nil,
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
end

function Stream:_drop(one: any)
	if one.thing then
		self._ctx.World.Kit:Drop(one.thing)
		one.thing, one.life = nil, nil
		self._wheels[one] = nil
		self._swings[one] = nil
		self._shown -= 1
	end
end

function Stream:Root(row: any): any
	local one = self._of[row]
	return one and one.thing
end

function Stream:Waiting(): number
	return self._waiting
end

function Stream:Count(): (number, number)
	return #self._all, self._shown
end

function Stream:Again(key: string, was: number?)
	local row = Things.get(key)
	local one = row and self._of[row]
	if not one then
		return
	end
	for _, part in { row, table.unpack(row.parts or {}) } do
		local it = self._of[part]
		local before, shown = it.factor, it.thing ~= nil
		self:_drop(it)
		measure(self, it)
		if shown and not it.gone then
			self:_put(it)
			local from = (was or before) / it.factor
			if math.abs(from - 1) > 0.01 then
				it.swing = it.life or self._ctx.World.Life:Add(it.thing, {})
				it.from, it.since = from, os.clock()
				it.swing:Stretch(Vector3.one * from)
				self._swings[it] = true
			end
		end
	end
end

local function smaller(eye: Vector3, reach: number, one: any): number
	local dx, dy, dz = one.x - eye.X, one.y - eye.Y, one.z - eye.Z
	local far = max(one.long * reach, Config.LEAST) * (if one.row.far then Config.FAR else 1)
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
	local reach = Config.REACH[self._ctx.Prefs.Quality()] or Config.REACH[2]

	-- The next land that is not read yet, the nearest first; one a frame.
	local next, best = nil, math.huge
	for _, land in Lands.List do
		if not self._lands[land.id] then
			local d = max(math.abs(land.x - eye.X), math.abs(land.z - eye.Z))
			if d < best then
				next, best = land.id, d
			end
		end
	end
	if next then
		self:_read(next)
	elseif not self._lands[SEAMS] then
		self:_read(SEAMS)
	end

	local all, queue = self._all, self._queue
	for _ = 1, math.ceil(#all / LOOKS) do
		self._turn = self._turn % #all + 1
		local one = all[self._turn]
		local d = smaller(eye, reach, one)
		if one.thing then
			if one.gone or d > STAY * STAY then
				self:_drop(one)
			end
		elseif not one.waits and not one.gone and d < 1 then
			one.waits = true
			self._waiting += 1
			local bucket = clamp(floor(math.sqrt(d) * BUCKETS) + 1, 1, BUCKETS)
			queue[bucket] = queue[bucket] or {}
			table.insert(queue[bucket], one)
		end
	end

	local slice = if clock - self._began < 6 then Config.FIRST else Config.SLICE
	for bucket = 1, BUCKETS do -- the first are the nearest for their size
		local list = queue[bucket]
		while list and #list > 0 and os.clock() - clock < slice do
			local one: any = table.remove(list)
			one.waits = nil
			self._waiting -= 1
			if not one.thing and not one.gone and smaller(eye, reach, one) < STAY * STAY then
				self:_put(one)
			end
		end
	end

	for one in self._swings do
		local t = (clock - one.since) / SWING
		if t >= 1 then
			one.swing:Stretch(Vector3.one)
			if one.swing ~= one.life then
				one.swing:Stop()
			end
			one.swing = nil
			self._swings[one] = nil
		else
			-- over the goal once and back
			local k = 1 - math.exp(-5.5 * t) * math.cos(8 * t)
			one.swing:Stretch(Vector3.one * (one.from + (1 - one.from) * k))
		end
	end
	for one in self._wheels do
		one.life:Move(one.at * CFrame.Angles(0, 0, math.rad(one.row.wheel) * (clock % 3600)))
	end
end

function Stream:Destroy()
	for _, one in self._all do
		self:_drop(one)
	end
	table.clear(self._all)
end

return Stream
