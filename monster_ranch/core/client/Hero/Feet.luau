--!native
--!optimize 2
--[[
	Feet: the hero on her own feet in the open world (design/wild/HERO.md 7). Mount says where they are, here is how she gets down
	from her monster, what opens on her back when she jumps from a hill, and how she comes down. Getting on is Ride:Leap.

		local feet = Feet.new(hero)
		feet:Off(seat, critter, size)       she gets off: from a kitten, a horse, a house she is brought down from her seat (a CFrame) to
		                                    where Mount has her; over the brow of a hill Mount moves her itself
		feet:Step(dt, place, foot, name, share) -> place, shift?, name, share, size?
		    foot = { speed, turn, vy, air, glides?, swim? }      as Mount says it; glides = nil: something opens by itself
		    name, share = what she would do on the ground; size = hers while she grows beside a kitten
		feet:Stop()                         she is on it again
		feet:Hopping() -> boolean           on her way down from the seat
		feet.Open -> by?                    what carries her through the air just now
		Feet.by(look) -> "wings" | "cape" | "umbrella" | "leaf"       what it is with these clothes: nobody has nothing
]]

local Fur = require(script.Parent.Fur)
local Gust = require(script.Parent.Gust)
local Ride = require(script.Parent.Ride)
local Poses = require(game:GetService("ReplicatedStorage").Packages.Wear).Poses
local Rows = Poses.Feet

type Any = any

local Feet = {}
Feet.__index = Feet

local V3, UP = Vector3.new, Vector3.yAxis
local abs, clamp, exp, max, min, pi, rad, sin =
	math.abs, math.clamp, math.exp, math.max, math.min, math.pi, math.rad, math.sin

local EDGE = 0.35 -- seconds in the air until something opens by itself
local FALLS = -30 -- studs a second: no jump of hers is so fast
local LONG = 0.75 -- seconds in the air with nothing open: she lies on the wind
local DIVES = -44 -- studs a second with it open
local BENDS = 0.9 -- radians a second: from there on she beats her wings
local MIDDLE, GRIP = 2.6, 7.2 -- over her feet: what she turns around when she flies, and when she hangs from something
local ROLLS = 46 -- studs a second at which she comes down head over heels
local ROLL = 0.52 -- seconds
local BARREL, FIRST, EVERY = 0.62, 1.5, 4.6 -- once round her own length, for joy: seconds; after so many, and again

local function smooth(u: number): number
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

local known: { [any]: string } = setmetatable({}, { __mode = "k" }) :: any
function Feet.by(look: Any): string
	local by = known[look]
	if not by then
		local has: { [string]: boolean } = {}
		for _, path in look.pieces or {} do
			local name = if type(path) == "table" then path[1] or path.path or path.id else path
			local slot, id = string.match(tostring(name), "^(%w+)/(%w+)")
			if slot then
				has[slot] = true
				has[id :: string] = true
			end
		end
		by = if has.wings
			then "wings"
			elseif has.cape then "cape"
			elseif has.umbrella then "umbrella"
			else "leaf"
		known[look] = by
	end
	return by
end

function Feet.new(hero: Any): Any
	return setmetatable({
		hero = hero,
		mover = hero._mover,
		off = nil,
		aloft = 0,
		bends = 0,
		roll = 0,
		pitch = 0,
		rolling = 0,
		pitching = 0,
		Open = nil :: string?,
	}, Feet)
end

function Feet:Hopping(): boolean
	return self.off ~= nil
end

function Feet:Off(seat: CFrame, critter: Any, size: number)
	self:Stop()
	if size >= 3 then
		self.brow = true
		return
	end
	self.off = {
		size = size,
		time = 0,
		critter = critter,
		at = critter.place:PointToObjectSpace(seat.Position),
		world = seat.Position,
		turned = seat.Rotation,
		k = self.hero._k,
	}
end

function Feet:_shuts()
	self.Open = nil
	if self.gust then
		self.gust:Stop()
		self.gust = nil
	end
end

function Feet:Stop()
	self:_shuts()
	self.off, self.brow, self.tumbles, self.barrel = nil, nil, nil, nil
	self.aloft, self.roll, self.pitch, self.rolling, self.pitching = 0, 0, 0, 0, 0
end

-- How high the fur is there, in the world; nil beside her.
local function skin(critter: Any, size: number, at: Vector3): number?
	local fur = not critter.gone and critter.body and Fur.of(critter.line, size + 1)
	if not fur or not fur.map then
		return nil
	end
	local frame, stud = Fur.frame(critter, fur)
	local p = frame:PointToObjectSpace(at) / stud
	if abs(p.X) > 3.4 or abs(p.Z) > 3.4 then
		return nil
	end
	local y = Ride.top(fur, p.X, p.Z)
	return if y then (frame * (V3(p.X, y, p.Z) * stud)).Y else nil
end

function Feet:_down(dt: number, place: CFrame, off: Any, row: Any): (CFrame, CFrame?, string, number, number?)
	local u = off.time / row.long
	local critter, size = off.critter, off.size
	if not critter.gone and critter.place then
		off.world = critter.place * off.at
	end
	local from, to = off.world, place.Position
	local way = V3(to.X - from.X, 0, to.Z - from.Z)
	local out = if way.Magnitude > 0.1 then way.Unit else place.LookVector
	-- The side she gets off at stays the same, wherever she runs meanwhile.
	off.side = off.side or if off.turned.RightVector:Dot(out) < 0 then "left" else "right"
	local name = row[off.side][1][2]
	for _, key in row[off.side] do
		if u >= key[1] then
			name = key[2]
		end
	end
	local point, turned, shift, k
	if size == 0 then
		-- She has always been as large as this; it was only that everything else had grown.
		point = from:Lerp(to, smooth(u)) + UP * (3.2 * u * (1 - u))
		turned = off.turned:Lerp(place.Rotation, smooth(u * 1.4))
		local grown = 1 - (1 - u) ^ 3 + 0.5 * sin(u * pi) * u * (1 - u) * 2
		k = off.k + (1 - off.k) * grown
	elseif size == 1 then
		-- Up on her hands, the leg over, and down beside it with her face to it.
		local flat = from:Lerp(to, smooth((u - 0.16) / 0.74))
		-- Mount throws her up a little; as long as her hands are in the fur she goes half as high.
		point = V3(flat.X, if to.Y > from.Y then from.Y + (to.Y - from.Y) * 0.5 else to.Y, flat.Z)
		local side = if off.side == "right" then 1 else -1
		turned = off.turned:Lerp(place.Rotation, smooth((u - 0.4) / 0.6))
			* CFrame.Angles(0, side * rad(62) * sin(smooth(u) * pi), 0)
	else
		-- Down its fur, wherever that goes; where it ends she falls the rest.
		local flat = from:Lerp(to, smooth(u / 0.3))
		local y = off.y or from.Y
		local fur = if off.falls then nil else skin(critter, size, flat)
		if fur and fur > critter.place.Position.Y + 3 and (u < 0.2 or fur > y - (70 + 60 * u) * dt) then
			local soft = y + (fur - y) * (1 - exp(-dt * 26))
			y = max(soft, fur - 0.25)
			off.slope = if dt > 0 then (y - (off.y or y)) / dt else 0
		elseif u > 0.12 then
			off.falls = off.falls or { u = u, y = y }
			local fall = off.falls
			-- Where Mount has her she falls by herself: she slips into that.
			y = fall.y + (to.Y - fall.y) * smooth((u - fall.u) / (0.94 - fall.u))
		end
		off.y = y
		point = V3(flat.X, y, flat.Z)
		local face = CFrame.lookAlong(Vector3.zero, out)
		turned = if u < 0.75
			then off.turned:Lerp(face, smooth(u / 0.2))
			else face:Lerp(place.Rotation, smooth((u - 0.75) / 0.25))
		local steep = if off.falls then 0 else clamp((off.slope or 0) / 40, -0.9, 0.2)
		off.steep = (off.steep or 0) + (steep - (off.steep or 0)) * (1 - exp(-dt * 12))
		shift = CFrame.Angles(off.steep * 0.8, 0, 0)
	end
	self.hero:Wind(-out * 14 - UP * 12)
	return turned.Rotation + point, shift, name, 1, k
end

-- What carries her opens, turns her into the bend, and lets her swing.
function Feet:_flies(dt: number, place: CFrame, foot: Any, name: string, share: number)
	local hero, mover = self.hero, self.mover
	local vy, turn = foot.vy or 0, foot.turn or 0
	local by = self.Open
	if not foot.air or (foot.swim or 0) > 0.3 then
		if by or self.aloft > LONG then
			hero:Wind(nil)
			if mover.Said then
				mover.Said("down")
			end
			-- With so much way on she does not stop on two feet.
			if foot.speed > 16 and (self.fell or 0) < -ROLLS then
				self.tumbles = 0
			end
		end
		self:_shuts()
		self.aloft, self.fell = 0, 0
		if self.brow and foot.speed < 1 then
			self.brow = nil
		end
	else
		self.aloft += dt
		self.fell = vy
		local wants = foot.glides
		if wants == nil then
			wants = by ~= nil or self.aloft > EDGE and vy < FALLS
		end
		if wants and not by then
			by = Feet.by(hero._look)
			self.Open, self.since, self.flaps = by, 0, 0
			if hero.Effect then
				self.gust = hero:Effect(Gust.of(by :: string))
			end
			mover:Press(-0.9) -- it pulls her up by the shoulders
			self.pitching += 3.2
			if mover.Said then
				mover.Said("open", { by = by })
			end
		elseif not wants then
			by = nil
			self:_shuts()
		end
	end

	-- Head over heels, and on.
	if self.tumbles then
		self.tumbles += dt
		local u = self.tumbles / ROLL
		if u < 1 then
			local a = -2 * pi * smooth(u)
			return place, CFrame.new(0, 1.5, 0) * CFrame.Angles(a, 0, 0) * CFrame.new(0, -1.5, 0), "tuck", 1
		end
		self.tumbles = nil
	end
	if not foot.air or (foot.swim or 0) > 0.3 then
		self.roll, self.pitch, self.rolling, self.pitching = 0, 0, 0, 0
		return place, nil, name, share
	end

	if by then
		self.since += dt
		local rows = Rows.GLIDE[by]
		self.bends = if abs(turn) > BENDS or vy > 3 then 0.45 else self.bends - dt
		local still = by == "wings" and hero._look.fly or rows.still -- her own way to fly, when she has one
		name = if vy < DIVES then rows.dive elseif self.bends > 0 and rows.turn then rows.turn else still
		share = 1
		-- Each beat of the wings pushes the air away under her.
		if name == rows.turn then
			local flaps = (mover.time or 0) * 9 // (2 * pi)
			if flaps ~= self.flaps then
				self.flaps = flaps
				if self.gust and self.gust.state then
					self.gust.state.Beat = true
				end
				if mover.Said then
					mover.Said("beat")
				end
			end
		end
	elseif self.brow and vy > -20 then
		name, share = "browleap", 1
	elseif self.aloft > LONG and vy < FALLS then
		name, share = "skydive", 1
	else
		return place, nil, name, share
	end
	-- What hangs over her has the air under it: only in the moment it opens the umbrella overreacts.
	local below = if by and Rows.GLIDE[by].hangs and self.since > 0.35 then 0.35 else 0.8
	hero:Wind(-place.LookVector * min(foot.speed, 60) * 0.8 - UP * clamp(vy, -60, 40) * below)

	-- Into the bend: on wings she lies in it, under a leaf she swings out of it.
	local hangs = by ~= nil and Rows.GLIDE[by].hangs
	local push = self.speed and dt > 0 and clamp((foot.speed - self.speed) / dt, -120, 120) or 0
	self.speed = foot.speed
	local roll = clamp(turn * (if hangs then 0.3 else 0.52), -0.8, 0.8)
	local pitch = if hangs
		then clamp(push * 0.004 + foot.speed * 0.006, -0.5, 0.6)
		else clamp((vy + 15) * 0.012, -0.5, 0.4)
	local quick, damp = if hangs then 3.6 else 7, if hangs then 0.22 else 0.7
	local steps = max(1, math.ceil(dt * 60))
	local h = dt / steps
	for _ = 1, steps do
		self.rolling += ((roll - self.roll) * quick * quick - 2 * damp * quick * self.rolling) * h
		self.roll += self.rolling * h
		self.pitching += ((pitch - self.pitch) * quick * quick - 2 * damp * quick * self.pitching) * h
		self.pitch += self.pitching * h
	end
	-- Straight ahead for a while: she rolls once around herself, wings shut, or turns below her leaf.
	local round = 0
	if by then
		local since = self.since - FIRST
		local trick = if since > 0 then since % EVERY else -1
		if trick >= 0 and trick < dt and abs(turn) < 0.5 and vy < 0 and not self.barrel then
			self.barrel = 0
			self.around = if self.around == 1 then -1 else 1
			if mover.Said then
				mover.Said("whirl")
			end
		end
	end
	if self.barrel then
		self.barrel += dt
		local u = self.barrel / BARREL
		if u >= 1 or not by then
			self.barrel = nil
			if by and self.gust and self.gust.state then
				self.gust.state.Beat = true -- they snap open again
			end
		else
			round = 2 * pi * smooth(u) * self.around
			if not hangs and u < 0.72 then
				name = "glidebarrel"
			end
		end
	end
	local at = UP * (if hangs then GRIP else MIDDLE)
	local shift = if hangs
		then CFrame.Angles(0, round, 0) * CFrame.new(at) * CFrame.Angles(self.pitch, 0, self.roll) * CFrame.new(
			-at
		)
		else CFrame.new(at) * CFrame.Angles(self.pitch, 0, self.roll + round) * CFrame.new(-at)
	return place, shift, name, share
end

function Feet:Step(
	dt: number,
	place: CFrame,
	foot: Any,
	name: string,
	share: number
): (CFrame, CFrame?, string, number, number?)
	local off = self.off
	if off then
		local row = Rows.OFF[off.size + 1]
		off.time += dt
		if off.time < row.long then
			return self:_down(dt, place, off, row)
		end
		self.off = nil
		self.hero:Wind(nil)
		self.mover:Press(if off.size == 2 then 0.95 elseif off.size == 0 then -0.5 else 0.6)
		if self.mover.Said and off.size > 0 then
			self.mover.Said("land")
		end
	end
	return self:_flies(dt, place, foot, name, share)
end

return Feet
