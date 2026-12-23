--!native
--[[
	Leg: one way of a flight, up or down, as the phone lives it: the course clock, the body, what it touches, and what
	of it the server has not heard yet. No picture, no sound: `init` reads `leg.Events` after every step.

		local leg = Leg.new({ plan, course, tally, down })
		leg:Step(dt, handX, handY)        real seconds; where the thumb wants the body
		leg:Use(slot) -> use?             a crew pet does her trick now
		leg:Packet(id) -> { ... }         all that is newer than the last answer; leg:Heard(at) moves that on
		leg:Rebase(plan, course)          the server's plan was another one: flown again from the places of the way
		leg.Now leg.X leg.Y leg.VX leg.VY leg.Finish leg.Done leg.Index (the next item)
		leg.Grip leg.Freed                what sticks to the flyer after a hit; its hazard, in the step in which it lets go

	The order inside a step is the judge's: clock, body, items at their own moment (the body between the two
	frames), places, then tricks. Change it in tests/Pilot.luau and Judge as well or not at all.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Systems.Flight
local Config = require(Shared.Config)
local Course = require(Shared.Course)
local Tally = require(Shared.Tally)

local QUICK, DAMP = 30, 0.72 -- the body on its spring: there in a tenth of a second, a little beyond, back
local PIECE = 1 / 120 -- a spring that stiff wants short steps
local SHOVE = 0.3 -- seconds
local HEAVY = 1.2 -- studs the hand is ahead of a body with clay on it
local EPSILON = 1e-6

local clamp, floor, min, max, sqrt = math.clamp, math.floor, math.min, math.max, math.sqrt

export type Event = { what: string, item: any, index: number, stars: number, x: number, y: number }

local Leg = {}
Leg.__index = Leg

function Leg.new(options: { [string]: any })
	local self = setmetatable({
		Plan = options.plan,
		Course = options.course,
		Tally = options.tally,
		Now = 0,
		Before = 0,
		X = 0,
		Y = 0,
		VX = 0,
		VY = 0,
		Index = 1,
		Finish = options.course.seconds,
		Done = false,
		Down = options.down == true,
		Round = false, -- a tiny planet: out on the left, back in on the right
		Quick = QUICK,
		Events = {} :: { Event },
		Count = 0, -- how many of Events are of this step; the tables are used again
		CellSince = nil :: number?,
		CellShare = 0,
		Grip = nil :: any,
		Freed = nil :: string?,
		_shove = 0,
		_shoveX = 0,
		_shoveY = 0,
		_way = { 0, 0, 0 }, -- t, x, y, t, x, y ... as they are sent
		_sampled = 0,
		_heard = 0,
		_caught = {},
		_hit = {},
		_used = {},
	}, Leg)
	return self
end

function Leg:_event(what: string, item: any, index: number, stars: number, x: number, y: number)
	self.Count += 1
	local row = self.Events[self.Count]
	if row then
		row.what, row.item, row.index, row.stars, row.x, row.y = what, item, index, stars, x, y
	else
		self.Events[self.Count] = { what = what, item = item, index = index, stars = stars, x = x, y = y }
	end
end

function Leg:_sample(at: number, x: number, y: number)
	local way = self._way
	local count = #way
	way[count + 1] = floor(at * 100 + EPSILON)
	way[count + 2] = floor(x * 10 + 0.5)
	way[count + 3] = floor(y * 10 + 0.5)
end

function Leg:_wrap(x: number): number
	return if self.Round then x - floor(x / Config.PLANET + 0.5) * Config.PLANET else x
end

-- From one x to another, the short way round where the sky is round.
function Leg:_lerp(from: number, to: number, f: number): number
	return self:_wrap(from + self:_wrap(to - from) * f)
end

-- The body towards the hand, never faster than the judge believes.
function Leg:_body(dt: number, handX: number, handY: number)
	local x, y, vx, vy = self.X, self.Y, self.VX, self.VY
	local quick = self.Quick
	local pull, brake = quick * quick, 2 * DAMP * quick
	local left = min(dt, 0.25)
	while left > EPSILON do
		local step = min(left, PIECE)
		left -= step
		vx += (self:_wrap(handX - x) * pull - vx * brake) * step
		vy += ((handY - y) * pull - vy * brake) * step
		local speed = sqrt(vx * vx + vy * vy)
		if speed > Config.SPEED then
			vx, vy = vx * Config.SPEED / speed, vy * Config.SPEED / speed
		end
		x, y = self:_wrap(x + vx * step), y + vy * step
	end
	if self._shove > 0 then
		local push = min(dt, self._shove)
		x, y = self:_wrap(x + self._shoveX * push), y + self._shoveY * push
		self._shove -= push
	end
	local cx, cy = clamp(x, -Config.ACROSS, Config.ACROSS), clamp(y, -Config.UP, Config.UP)
	if cx ~= x then
		vx = 0
	end
	if cy ~= y then
		vy = 0
	end
	self.X, self.Y, self.VX, self.VY = cx, cy, vx, vy
end

function Leg:_pass(index: number, item: any, x: number, y: number)
	local tally = self.Tally
	local touched = Tally.touches(tally, item, x, y)
	if touched then
		table.insert(if item.kind == "hazard" then self._hit else self._caught, index)
	end
	local stars, what = Tally.pass(tally, item, touched)
	if what == "hit" then
		-- Away from what was hit; straight at it: to the side with more room.
		local dx, dy = self:_wrap(x - item.x), y - item.y
		local far = sqrt(dx * dx + dy * dy)
		if item.toss then
			dx, dy, far = item.toss, 0.13, 1.01
		elseif far < 0.3 then
			dx, dy, far = if x > 0 then -1 else 1, 0.2, 1.02
		end
		local studs = Config.HAZARDS[item.hazard].shove
		self._shove = if studs > 0 then SHOVE else 0
		self._shoveX, self._shoveY = dx / far * studs / SHOVE, dy / far * studs / SHOVE
		local grip = Config.HAZARDS[item.hazard].grip
		if grip then
			self.Grip = { kind = grip, hazard = item.hazard, x = x, y = y, till = item.t + Config.GRIP[grip] }
		end
	elseif (what == "ring" or what == "fever") and self.Grip and self.Grip.kind == "clay" then
		self.Grip.till -= 0.7 -- every ring knocks a piece off
	end
	self:_event(what or "past", item, index, stars, x, y)
end

-- What holds a flyer after a hit: clay is heavy, a thread ties to the spot. Never faster than the hand alone.
function Leg:_held(handX: number, handY: number): (number, number)
	local grip = self.Grip
	if not grip then
		return handX, handY
	end
	local dx, dy = self:_wrap(handX - grip.x), handY - grip.y
	if self.Now >= grip.till or (grip.kind == "thread" and dx * dx + dy * dy > 64) then
		self.Grip, self.Freed = nil, grip.hazard -- the thread snaps when the hand is 8 studs away
		return handX, handY
	end
	if grip.kind == "clay" then
		-- The spring is short: about 25 studs a second instead of 60.
		local hx, hy = self:_wrap(handX - self.X), handY - self.Y
		local short = min(1, HEAVY / max(sqrt(hx * hx + hy * hy), EPSILON))
		return self:_wrap(self.X + hx * short), self.Y + hy * short
	end
	return self:_wrap(grip.x + dx * 0.5), grip.y + dy * 0.5
end

-- The weather beside the way home: long enough inside, and it is caught.
function Leg:_cell(now: number)
	local index = self.Cell
	if index == nil then
		self.Cell = false
		for i, item in self.Course.items do
			if item.kind == "cell" then
				self.Cell = i
			end
		end
		index = self.Cell
	end
	if not index then
		return
	end
	local item = self.Course.items[index]
	if self.CellShare >= 1 or now < item.t or now > item.t + item.stay then
		return
	end
	local dx, dy = self.X - item.x, self.Y - item.y
	if dx * dx + dy * dy <= item.size * item.size then
		self.CellSince = self.CellSince or now
		self.CellShare = min(1, (now - self.CellSince) / Config.CELL_STAY)
		if self.CellShare >= 1 then
			table.insert(self._caught, index)
			Tally.pass(self.Tally, item, true)
			self:_event("cell", item, index, 0, self.X, self.Y)
		end
	else
		self.CellSince, self.CellShare = nil, 0
	end
end

function Leg:Step(dt: number, handX: number, handY: number)
	self.Count, self.Freed = 0, nil
	self.Before = self.Now
	if self.Done or dt <= 0 then
		return
	end
	local tally, items, finish = self.Tally, self.Course.items, self.Finish
	local before, bx, by = self.Now, self.X, self.Y
	local now = min(finish, Tally.advance(tally, before, dt))
	if now <= before then
		self.Done = before >= finish
		return
	end
	self.Now = now
	self:_body(dt, self:_held(handX, handY))
	if Tally.active(tally, "bolt", now) then
		self.X, self.Y = Course.lineAt(self.Course, now)
		self.VX, self.VY = 0, 0
	end
	local x, y = self.X, self.Y

	local at = floor(now * 100 + EPSILON) / 100
	while items[self.Index] and items[self.Index].t <= at do
		local item, index = items[self.Index], self.Index
		self.Index += 1
		if item.kind ~= "cell" then
			local ix, iy
			if Tally.active(tally, "bolt", item.t) then
				ix, iy = Course.lineAt(self.Course, item.t)
			else
				local f = clamp((item.t - before) / (now - before), 0, 1)
				ix, iy = self:_lerp(bx, x, f), by + (y - by) * f
			end
			self:_pass(index, item, ix, iy)
		end
	end
	if tally.over then
		self.Finish = min(finish, max(tally.over, now))
		finish = self.Finish
	end
	self:_cell(now)

	local sampled = self._sampled
	while sampled + Config.SAMPLE < now or (now >= finish and sampled < now) do
		sampled = if now - sampled > 2 * Config.SAMPLE then sampled + Config.SAMPLE else now
		local f = clamp((sampled - before) / (now - before), 0, 1)
		if floor(sampled * 100 + EPSILON) > self._way[#self._way - 2] then
			self:_sample(sampled, self:_lerp(bx, x, f), by + (y - by) * f)
		end
	end
	self._sampled = sampled
	self.Done = now >= finish
end

-- The pet in this crew slot. nil: not yet.
function Leg:Use(slot: number): any
	local at = floor(self.Now * 100 + EPSILON) / 100
	if self.Done or at >= self.Finish - 0.5 then
		return nil
	end
	local use = Tally.trick(self.Tally, slot, at)
	if use then
		table.insert(self._used, { slot = slot, t = floor(at * 100 + 0.5) })
	end
	return use
end

-- ─── What the server hears ───────────────────────────────────────────────────────────

function Leg:Heard(at: any)
	if type(at) == "number" then
		self._heard = max(self._heard, at)
	end
end

function Leg:Answered(): boolean
	return self._heard >= self.Finish - 0.011
end

function Leg:Packet(id: number, more: { [string]: any }?): { [string]: any }
	local heard, way, items = self._heard, self._way, self.Course.items
	local packet: any = { id = id, way = {}, caught = {}, hit = {}, used = {} }
	local first = #way - 2
	while first > 1 and way[first - 3] / 100 > heard + EPSILON do
		first -= 3
	end
	if way[first] / 100 > heard + EPSILON then
		first = max(first, #way - 2 - 99 * 3)
		table.move(way, first, #way, 1, packet.way)
	end
	for key, list in { caught = self._caught, hit = self._hit } do
		local out = packet[key]
		for _, index in list do
			local item = items[index]
			if item.kind == "cell" or item.t >= heard - EPSILON then
				table.insert(out, index)
			end
		end
	end
	for _, use in self._used do
		if use.t / 100 >= heard - EPSILON then
			table.insert(packet.used, use)
		end
	end
	for key, value in more or {} do
		packet[key] = value
	end
	return packet
end

-- Flies the same way again over another course, up to now. Nothing is shown again; only the sums are new.
function Leg:Rebase(plan: any, course: any)
	local tally, way, now = Tally.new(plan, self.Tally.worth), self._way, self.Now
	if self.Down then -- the score of the climb goes on
		tally = self.Tally
		tally.glow, tally.charged = 0, false
	end
	self.Plan, self.Course, self.Tally = plan, course, tally
	self.Finish, self.Cell, self.Done = course.seconds, nil, false
	self._caught, self._hit, self.Index, self.Count = {}, {}, 1, 0
	local used, u, s = self._used, 1, 1
	self._used = {}
	local at = floor(now * 100 + EPSILON) / 100
	while true do
		local item = course.items[self.Index]
		local itemAt = if item and item.t <= at then item.t else math.huge
		local useAt = if used[u] then used[u].t / 100 else math.huge
		if itemAt == math.huge and useAt == math.huge then
			break
		elseif itemAt <= useAt then
			while way[s + 3] and way[s + 3] / 100 < itemAt do
				s += 3
			end
			local x, y = way[s + 1] / 10, way[s + 2] / 10
			local nt, nx, ny = now, self.X, self.Y
			if way[s + 3] then
				nt, nx, ny = way[s + 3] / 100, way[s + 4] / 10, way[s + 5] / 10
			end
			local f = clamp((itemAt - way[s] / 100) / max(nt - way[s] / 100, 0.01), 0, 1)
			local index = self.Index
			self.Index += 1
			if item.kind ~= "cell" then
				self:_pass(index, item, self:_lerp(x, nx, f), y + (ny - y) * f)
			end
		else
			if Tally.trick(tally, used[u].slot, useAt) then
				table.insert(self._used, used[u])
			end
			u += 1
		end
	end
	self.Count, self._shove, self.Grip = 0, 0, nil
end

return Leg
