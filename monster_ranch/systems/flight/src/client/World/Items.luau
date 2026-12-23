--!native
--[[
	Items: what hangs in the way, as the player sees it. Stars turn on the beat and jump to the hand, a caught hoop
	closes around the trail and stays there as a bead, what is in the way shakes its fists for a second.

		local items = Items.new({ things, stage, look })          look(place) -> names of Worlds:Items
		items:Course(course?, at)
		    at(t, studs) -> CFrame     the window so many studs further on
		items:Step(dt, now, leg, body)                            once a frame; body: where stars jump to
		items:Caught(event) items:Smash(event)                    events of the Leg
		items:Fire() -> CFrame?                                   the last bead leaves (the rocket)
		items.Beads                                               how many hang on the string
		items:Broke(left)  items:Fill(count)  items:Clear()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sky = require(ReplicatedStorage.Content.Sky)
local Shared = ReplicatedStorage.Systems.Flight
local Config = require(Shared.Config)
local Tally = require(Shared.Tally)

local Items = {}
Items.__index = Items

local SHOWN = { star = 40, ring = 12, hazard = 8, glow = 8, cell = 1 }
local BEADS = 10
local MOST = { star = 40, ring = 12 + BEADS + 4, hazard = 8, glow = 8, cell = 1 } -- of each in the air; beads are hoops
local SIGHT = { star = 1.9, ring = 2.7, hazard = 2.4, glow = 3, cell = 4 } -- seconds before its moment
local MAGNET = 0.16 -- seconds: a star that will be caught leaves its place
local PULL = 0.32 -- seconds: a hoop that is on a rope comes over
local HALOS = 14
local SETTLED = 0.35 -- seconds before its moment a meteor stops falling
-- How a hazard comes to its place; only the picture, it counts where it stands. Meteors: a pack says `falls`.
local COMES = { lump = "drop", yarn = "sweep" }
local PRINT = "clay/print" -- a lump falls onto its shadow
local NOWHERE = CFrame.new(0, -5000, 0)
local WARN = 1 -- seconds a hazard shakes before it is here
local UPRIGHT = CFrame.Angles(math.pi / 2, 0, 0)
local FACE = CFrame.Angles(math.rad(-32), 0, 0) -- everything looks a little down to the camera behind the flyer
local STRING = 0.95 -- studs between beads
local BEAD = 0.2 -- of a hoop
local HANG = 0.55 -- studs down the screen for each one back: where the way is flat they would fly into the lens
local PLANET = 14 -- studs from the middle of the tiny planet to where one flies

local sin, max, min, clamp, floor, pi = math.sin, math.max, math.min, math.clamp, math.floor, math.pi

function Items.new(options: any)
	return setmetatable({
		_things = options.things,
		_stage = options.stage,
		_look = options.look,
		_near = {}, -- items on the screen: { item, thing, index, spin }
		_loose = {}, -- caught or broken ones on their last way
		_free = {}, -- used rows
		_beads = {},
		_trail = {}, -- where the body was: { now, x, y }, the newest first
		_list = {}, -- the items of the course
		_queues = {} :: { [string]: any }, -- by kind: their numbers, the next one, how many are shown
		_now = 0,
		Beads = 0,
		Grow = 1, -- how big hoops are (Big rings)
		Bare = false, -- the ring over the nest is somebody else's (Eggs:Cell)
		Drain = nil :: CFrame?, -- where the stars go (Black hole)
		Halo = nil :: any, -- { name, colour }: what stars wear that count double (Bloom)
		Tilt = FACE,
		Bend = 0,
	}, Items)
end

-- What things are called in a place.
function Items:Look(place: number): any
	return self._look(place)
end

-- Where the next hoop is on the screen.
function Items:Next(): CFrame?
	return self._nextRing
end

function Items:_row(): any
	return table.remove(self._free) or {}
end

-- The course that is flown now, and the way it hangs on. No course: only the beads are left.
function Items:Course(course: any, at: (number, number) -> CFrame)
	for _, row in self._near do
		if not row.kept then
			self._things:Give(row.thing)
		end
		if row.halo then
			self._things:Give(row.halo)
		end
		if row.print then
			self._things:Give(row.print)
		end
		table.clear(row)
		table.insert(self._free, row)
	end
	table.clear(self._near)
	self._list, self._at, self._queues = if course then course.items else {}, at, {}
	for index, item in self._list do
		local queue = self._queues[item.kind]
		if not queue then
			queue = { list = {}, next = 1, out = 0 }
			self._queues[item.kind] = queue
		end
		table.insert(queue.list, index)
	end
	table.clear(self._trail)
end

-- A place of the window: flat, or rolled up around the way where the sky is a tiny planet (Bend 0 to 1).
function Items.fold(x: number, y: number, bend: number): CFrame
	if bend <= 0 then
		return CFrame.new(x, y, 0)
	end
	local round = CFrame.Angles(0, 0, -x / Config.PLANET * 2 * pi) * CFrame.new(0, PLANET + y, 0)
	return if bend >= 1 then round else CFrame.new(x, y, 0):Lerp(round, bend)
end
local fold = Items.fold
Items.Planet = PLANET

local function ease(share: number): number
	return share * share * (3 - 2 * share)
end

-- What was not caught gets small before it would fly through the lens and fill the picture.
local function passed(wait: number): number
	return clamp(1 + (wait + 0.03) / 0.07, 0.02, 1)
end

function Items:_take(index: number, item: any): any
	local look = self:Look(item.place)
	local kind = item.kind
	local thing = self._things:Take(kind, look[kind], look.colour, MOST[kind])
	if not thing then
		return nil
	end
	local row = self:_row()
	row.item, row.thing, row.index = item, thing, index
	row.kind = kind
	row.comes = if kind == "hazard" then (if look.falls then "falls" else COMES[item.hazard]) else nil
	row.size = if kind == "hazard"
		then item.size / (look.radius or 3)
		elseif kind == "cell" then item.size / 5
		else 1
	return row
end

function Items:Step(dt: number, now: number, leg: any, body: CFrame)
	if not self._at then
		return
	end
	self._now = now
	local list, near, things, at = self._list, self._near, self._things, self._at
	local beat = self._stage.Beat()
	for kind, queue in self._queues do -- each kind in the order of its moments
		local sight = now + SIGHT[kind]
		while queue.list[queue.next] and list[queue.list[queue.next]].t <= sight do
			local index = queue.list[queue.next]
			local item = list[index]
			if item.t > now - 0.02 then
				local row = if queue.out < SHOWN[kind] then self:_take(index, item) else nil
				if not row then
					break
				end
				queue.out += 1
				table.insert(near, row)
			end
			queue.next += 1
		end
	end

	local pulse = 1 - beat % 1 -- 1 on the beat, then falling
	pulse *= pulse
	local turn = ease(clamp(beat % 1 * 1.8, 0, 1)) * pi + floor(beat) * pi
	local tally, tilt, bend = leg.Tally, self.Tilt, self.Bend
	local first = nil -- the hoop that is next
	for index = #near, 1, -1 do
		local row = near[index]
		local item, thing = row.item, row.thing
		local wait = item.t - now
		local kind = row.kind
		if row.halo and (row.done or wait < -0.18) then
			self:_bare(row, leg)
		end
		if row.done or wait < -0.18 and kind ~= "cell" or (kind == "cell" and wait < -item.stay - 0.3) then
			if not row.kept then
				things:Give(thing)
			end
			if row.print then
				things:Give(row.print)
			end
			self._queues[kind].out -= 1
			table.clear(row)
			near[index] = near[#near]
			near[#near] = nil
			table.insert(self._free, row)
			continue
		end
		local studs = wait * Sky.APPROACH
		if kind == "cell" then
			studs = max(studs, 0) -- it flies along
		end
		local frame = at(now, studs) * fold(item.x, item.y, bend)
		if kind == "star" then
			local scale = 1 + 0.16 * pulse
			if wait < MAGNET and Tally.touches(tally, item, leg.X, leg.Y) then
				local pull = ease(clamp(1 - wait / MAGNET, 0, 1))
				frame = frame:Lerp(body, pull * 0.85)
				scale *= 1 + 0.35 * sin(pull * pi)
			elseif tally.windows[1] and Tally.active(tally, "blackhole", item.t) and wait < 0.8 then
				frame = frame:Lerp(self.Drain or at(now, 26) * CFrame.new(0, 5, 0), ease(1 - wait / 0.8))
				scale *= 0.4 + 0.6 * wait / 0.8
			end
			if self.Halo and Tally.active(tally, "bloom", item.t) then
				scale *= 1.25
				if not row.halo and wait < 1.1 then
					row.halo = things:Take("halo", self.Halo.name, self.Halo.colour, HALOS)
					row.haloAge = 0
				end
			end
			if wait < 0 then
				scale *= passed(wait)
			end
			things:Move(thing, frame * tilt * CFrame.Angles(0, turn + item.t * 2, 0), scale)
			if row.halo then -- opens like a flower around it
				row.haloAge += dt
				local open = min(1, row.haloAge / 0.25)
				things:Move(
					row.halo,
					frame * tilt * CFrame.Angles(0, 0, now * 2 + item.t),
					scale * 0.85 * (open * (2 - open) + 0.2 * sin(open * pi))
				)
			end
		elseif kind == "ring" then
			if not first or item.t < first then
				first = item.t
				self._nextRing = frame
			end
			row.wait = wait
			local grow = if self.Grow > 1 and Tally.active(tally, "float", item.t) then self.Grow else 1
			row.grow = (row.grow or 1) + (grow - (row.grow or 1)) * min(1, dt * 9)
			local scale = row.grow * (1 + (if self._first == item.t then 0.13 else 0.04) * pulse)
			if wait < PULL and Tally.reach(tally, item) == math.huge then -- on a rope, or on the rail: it comes by itself
				local pull = ease(clamp(1 - wait / PULL, 0, 1))
				frame = frame:Lerp(at(now, studs) * fold(leg.X, leg.Y, bend), pull)
			end
			things:Move(thing, frame * CFrame.Angles(0, 0, sin(beat * pi / 2 + item.t) * 0.12), scale)
		elseif kind == "glow" then
			things:Move(thing, frame * CFrame.Angles(0, 0, beat * 0.4), 1 + 0.08 * pulse)
		elseif kind == "hazard" then
			local scale = row.size
			local shake, tilted = 0, tilt
			if wait < WARN then -- it has seen you
				local wild = 1 - wait / WARN
				shake = sin(now * 34) * 0.16 * (0.4 + wild)
				scale *= 1 + 0.14 * sin(now * 17) * wild + 0.12 * wild
			end
			if wait < 0 then
				scale *= passed(wait)
			end
			local comes, away = row.comes, wait - SETTLED
			if comes == "drop" then
				if wait < 1.35 and not row.print then
					row.print = things:Take("print", PRINT, nil, 4)
				end
				if row.print then -- grows and grows, and then one looks up
					local near = 1 - clamp(away, 0, 1)
					things:Move(
						row.print,
						frame * CFrame.new(0, 0, -1.5) * UPRIGHT,
						(0.03 + 0.09 * near) * row.size
					)
				end
			end
			if comes and away > 0 then -- in its place in time to be dodged
				local side = if row.index % 2 == 0 then away else -away
				if comes == "falls" then -- a meteor: across the way, from above
					frame *= CFrame.new(side * 26, away * 20, 0)
				elseif comes == "drop" then
					frame *= CFrame.new(0, away * (12 + 26 * away), 0)
				else -- yarn rolls across, faster than it looks
					frame *= CFrame.new(side * 24, sin(away * 9) * 0.8, 0)
					tilted = tilt * CFrame.Angles(0, 0, -side * 9)
				end
			elseif comes == "drop" and away > -0.12 then -- plop
				scale *= 1 + 0.25 * sin(-away / 0.12 * pi)
			end
			things:Move(thing, frame * tilted * CFrame.Angles(0, shake, shake), scale)
		elseif self.Bare then
			things:Move(thing, NOWHERE, 1)
		else
			things:Move(thing, frame * CFrame.Angles(0, 0, -beat * 0.7), row.size)
		end
	end
	self._first = first
	if not first then
		self._nextRing = nil
	end

	self:_string(dt, now, leg)
	self:_flying(dt)
	self:_planet(dt, now)
end

-- The tiny planet itself: it rolls away under the flyer, and grows out of nothing at its border.
function Items:_planet(dt: number, now: number)
	local planet, bend = self._ball, self.Bend
	if bend <= 0 then
		if planet then
			self._things:Give(planet)
			self._ball = nil
		end
		return
	end
	planet = planet or self._things:Take("planet", "flight/planet", nil, 1)
	self._ball = planet
	if planet then
		self._roll = (self._roll or 0) + dt * 1.4
		self._things:Move(planet, self._at(now, 5) * CFrame.Angles(self._roll, 0, 0), max(0.02, bend))
	end
end

-- The hoops one has caught, on a string behind the flyer: each is where the body was a moment ago.
function Items:_string(dt: number, now: number, leg: any)
	local trail = self._trail
	local spot = if #trail >= 72 then table.remove(trail) else {}
	spot[1], spot[2], spot[3] = now, leg.X, leg.Y
	table.insert(trail, 1, spot)
	local beads, at = self._beads, self._at
	local beat = self._stage.Beat()
	local step = 1
	for index, bead in beads do
		local ago = now - 0.045 * index - 0.03
		while trail[step + 1] and trail[step][1] > ago do
			step += 1
		end
		local x, y = trail[step][2], trail[step][3]
		bead.age += dt
		local goal = fold(x, y, self.Bend)
		local back = 2.4 + STRING * index
		bead.back += (back - bead.back) * min(1, dt * 12)
		local swing = sin(beat * pi * 0.5 - index * 0.7) * 0.3
		local bump = max(0, 1 - (beat - index * 0.12) % 1 * 3)
		local frame = at(now, -bead.back)
			* goal
			* CFrame.new(swing, -HANG * bead.back, 0)
			* CFrame.Angles(0.35, swing, index)
		local scale = bead.scale + (BEAD - bead.scale) * min(1, dt * 16)
		bead.scale = scale
		bead.frame = frame
		self._things:Move(bead.thing, frame, scale * (1 + 0.22 * bump))
	end
end

-- What is on its last way.
function Items:_flying(dt: number)
	local loose = self._loose
	for index = #loose, 1, -1 do
		local one = loose[index]
		one.left -= dt
		if one.left <= 0 then
			self._things:Give(one.thing)
			loose[index] = loose[#loose]
			loose[#loose] = nil
			table.insert(self._free, one)
		else
			one.at += one.speed * dt
			one.turn += dt * one.spin
			one.speed *= 1 - min(1, dt * one.brake)
			local share = one.left / one.life
			local scale = one.scale * (if share > 0.6 then 1 else share / 0.6)
			local frame = self._at(self._now, one.at.Z) * fold(one.at.X, one.at.Y, self.Bend)
			self._things:Move(one.thing, frame * CFrame.Angles(one.turn, one.turn * 0.7, 0), scale)
		end
	end
end

-- Lets a thing fly off, in the frame of the window: x right, y up, z along the way.
function Items:_throw(
	thing: any,
	x: number,
	y: number,
	z: number,
	speed: Vector3,
	life: number,
	scale: number
)
	local one = self:_row()
	one.thing, one.at, one.speed = thing, Vector3.new(x, y, z), speed
	one.left, one.life, one.scale = life, life, scale
	one.turn, one.spin, one.brake = 0, 9, 1.5
	table.insert(self._loose, one)
end

-- The flower of a star that counts double: caught, it flies off as the second star.
function Items:_bare(row: any, leg: any)
	if row.done then
		self:_throw(row.halo, leg.X, leg.Y, 0, Vector3.new((row.index % 2 * 2 - 1) * 14, 16, 6), 0.45, 0.9)
	else
		self._things:Give(row.halo)
	end
	row.halo = nil
end

function Items:_find(index: number): any
	for _, row in self._near do
		if row.index == index and not row.done then
			return row
		end
	end
	return nil
end

function Items:Caught(event: any)
	local row = self:_find(event.index)
	if not row then
		return
	end
	row.done = true
	if row.kind == "ring" and #self._beads < BEADS then
		-- The hoop itself becomes the newest bead: it closes around the trail.
		row.kept = true
		table.insert(self._beads, 1, { thing = row.thing, scale = row.grow or 1, back = 0, age = 0 })
		self.Beads = #self._beads
	elseif row.kind == "glow" then
		row.kept = true
		self:_throw(row.thing, event.x, event.y, 0, Vector3.new(0, 0, 0), 0.35, 1.25)
	end
end

function Items:Smash(event: any)
	local row = self:_find(event.index)
	if row then
		row.done, row.kept = true, true
		local side = if event.x > row.item.x then -1 else 1
		self:_throw(row.thing, row.item.x, row.item.y, 0, Vector3.new(side * 46, 30, 50), 0.7, row.size)
	end
end

-- Beads fly off until `left` remain.
function Items:Broke(left: number)
	while #self._beads > left do
		local bead = table.remove(self._beads)
		local side = if #self._beads % 2 == 0 then 1 else -1
		local last = self._trail[1]
		self:_throw(
			bead.thing,
			if last then last[2] else 0,
			if last then last[3] else 0,
			-bead.back,
			Vector3.new(side * (16 + 3 * #self._beads), 14, 8),
			0.8,
			bead.scale
		)
	end
	self.Beads = #self._beads
end

-- So many beads on the string, without a hoop to make them from: a full beat, an updraft, the rocket.
function Items:Fill(count: number, place: number)
	local look = self:Look(place)
	while #self._beads < min(count, BEADS) do
		local thing = self._things:Take("ring", look.ring, look.colour, MOST.ring)
		if not thing then
			break
		end
		table.insert(self._beads, { thing = thing, scale = 0.05, back = 2, age = 0 })
	end
	self.Beads = #self._beads
end

-- The last bead of the string goes off. Returns where it was.
function Items:Fire(): CFrame?
	local bead = table.remove(self._beads)
	self.Beads = #self._beads
	if not bead then
		return nil
	end
	local last = self._trail[1]
	self:_throw(
		bead.thing,
		if last then last[2] else 0,
		if last then last[3] else 0,
		-bead.back,
		Vector3.new(0, 0, -70),
		0.45,
		bead.scale * 1.6
	)
	return bead.frame
end

function Items:Clear()
	if self._ball then
		self._things:Give(self._ball)
		self._ball = nil
	end
	for _, row in self._near do
		self._things:Give(row.thing)
		if row.halo then
			self._things:Give(row.halo)
		end
	end
	for _, one in self._loose do
		self._things:Give(one.thing)
	end
	for _, bead in self._beads do
		self._things:Give(bead.thing)
	end
	for _, list in { self._near, self._loose, self._beads, self._trail, self._free } do
		table.clear(list :: any)
	end
	self._list, self._queues, self._at, self.Beads, self.Grow, self.Bend = {}, {}, nil, 0, 1, 0
	self.Drain, self.Halo, self.Bare = nil, nil, false
end

return Items
