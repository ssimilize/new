--[[
	Bouncer: my own body and the law of the lagoon. It hears that I have touched something, asks what it was, and throws me back so
	that I come down on a beat. Nothing here belongs to a server: a bounce is only movement.

		local b = Bouncer.new(host)
		    host = { place = fn() -> Vector3 (feet), velocity = fn() -> Vector3, size = fn() -> 0..3, tall = fn() -> studs,
		             fling = fn(vy, dvx, dvz), under = fn(x, y, z) -> y, recipe | "water" | nil, free = fn() -> boolean,
		             sweet = fn() -> boolean: it rains sugar here,
		             beat = fn() -> beats, stick = fn() -> x, z (where the thumb wants to, up to 1),
		             aim = fn(what) -> { x, y, z, high?, exact? } | nil      a toy that throws to a place; high at least, or exactly
		             swallow = fn(at, fell, beat) -> boolean      she has fallen into something and is not thrown back
		             bounced = fn(what) }     what = { x, y, z, recipe, tapped, high, count, late }
		b:Tap()                a press, whenever it comes
		b:Landed()             I have come down on something
		b:Lift(high, to?)      something lifts me now (her heart, the wave), if I stand; to = { x, y, z }: and throws me there
		b:Step(dt)
		b.flight               the flight now, or nil          b.count   landings in time, one after the other
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Beat = require(Shared.Beat)
local Bounce = require(Shared.Bounce)

local Bouncer = {}
Bouncer.__index = Bouncer

local STAND = 0.6 -- so near over the ground one stands on it ..
local PUT = 40 -- studs in one frame: nobody flies so fast, somebody has put her there
local CALM = 0.08 -- .. when one has not come down for so many seconds: the last frame of a fall is no standing

function Bouncer.new(host: any): any
	return setmetatable({
		host = host,
		flight = nil,
		count = 0,
		pressed = nil, -- the last press at all
		tap = nil, -- the last one that counts
		peak = -math.huge,
		calm = 0, -- seconds since one last came down
		against = 0,
		was = nil, -- where she was a frame ago
		last = nil, -- the landing before this flight, for a press that comes a little late
	}, Bouncer)
end

function Bouncer:Tap()
	local beat = self.host.beat()
	if self.pressed and beat - self.pressed < 0.12 and beat >= self.pressed then
		return -- the same press, told twice
	end
	local counts = Beat.fresh(self.pressed, beat)
	self.pressed = beat
	if not counts then
		self.tap = nil
		return
	end
	self.tap = beat
	local last = self.last
	if last and not last.tapped and beat - last.beat <= Beat.GOOD then
		self:_throw(last, true, true)
	end
end

function Bouncer:_throw(last: any, tapped: boolean, late: boolean?)
	local host = self.host
	local high = Bounce.next(last.fell, tapped, last.skin, last.size, host.sweet and host.sweet())
	last.tapped = tapped
	self.tap = nil
	if tapped then
		self.count += 1
	elseif not late then
		self.count = 0
	end
	if not high then
		self.flight, self.last = nil, nil
		return
	end
	local what = {
		x = last.x,
		y = last.y,
		z = last.z,
		recipe = last.recipe,
		tapped = tapped,
		high = high,
		count = self.count,
		late = late or false,
	}
	local to = host.aim(what)
	if to and to.high then
		high = if to.exact then to.high else math.min(math.max(high, to.high), Bounce.MOST)
		what.high = high
	end
	self.flight = Bounce.flight(last.beat, high, { x = last.x, y = last.y, z = last.z }, to)
	self.against = 0
	host.bounced(what)
end

function Bouncer:Landed()
	local host = self.host
	if not host.free() then
		return
	end
	local at, beat = host.place(), host.beat()
	local y, recipe = host.under(at.X, at.Y, at.Z)
	local skin = if recipe == "water" then Bounce.WATER elseif recipe then Bounce.skin(recipe) else nil
	local fell = self.peak - at.Y
	self.peak = at.Y
	self.flight, self.last = nil, nil
	if host.swallow(at, fell, beat) then
		self.count = 0
		return
	end
	if not skin or fell < 0.5 then
		self.count = 0
		return
	end
	self.last = {
		x = at.X,
		y = y or at.Y,
		z = at.Z,
		beat = beat,
		fell = fell,
		skin = skin,
		size = host.size(),
		recipe = recipe,
		tapped = false,
	}
	local tapped = self.tap ~= nil and beat >= self.tap and beat - self.tap <= Beat.GOOD
	self:_throw(self.last, tapped)
end

function Bouncer:Lift(high: number, to: any?)
	local host = self.host
	if self.flight or not host.free() then
		return
	end
	local at = host.place()
	self.flight = Bounce.flight(host.beat(), high, { x = at.X, y = at.Y, z = at.Z }, to)
	self.against = 0
	self.last = nil
	self.peak = at.Y
	self:Step(1 / 60)
end

function Bouncer:Step(dt: number)
	if dt <= 0 then
		return -- no time, no speed: dividing by it would make her position no number for good
	end
	local host = self.host
	local at = host.place()
	if self.was and (at - self.was).Magnitude > PUT then -- the old curve and the old height are not hers any more
		self.flight, self.last, self.count, self.peak, self.high = nil, nil, 0, at.Y, nil
	end
	self.was = at
	local flight = self.flight
	if not host.free() then
		self.flight, self.last, self.count, self.peak, self.high = nil, nil, 0, at.Y, nil
		return
	end
	if not flight then
		local y = host.under(at.X, at.Y, at.Z)
		self.calm = if self.high and self.high - at.Y > 0.1 then 0 else self.calm + dt
		self.high = at.Y
		local stands = y and at.Y - y < (if self.calm < CALM then 0.02 else STAND)
		self.peak = if stands then at.Y else math.max(self.peak, at.Y)
		return
	end
	self.peak = math.max(self.peak, at.Y)
	local soon = host.beat() + dt * Beat.PER_SECOND
	if soon >= flight.till + 0.1 then
		self.flight = nil -- there was nothing under her: she falls on by herself
		return
	end
	local x, y, z = Bounce.at(flight, soon)
	-- She comes down fast. A stud deep in a dome is a wall to Mount and slaps her off its side: so she ends on it, not in it.
	local floor = if y < at.Y then host.under(x, at.Y, z) else nil
	if floor and at.Y >= floor then
		y = math.max(y, floor - 0.12)
	end
	local vy = math.clamp((y - at.Y) / dt, -260, 170)
	local dvx, dvz = 0, 0
	if flight.aimed then
		-- A toy throws her to its next step. Whoever wants away from there gets away.
		local wx, wz = host.stick()
		local tx, tz = flight.b.x - at.X, flight.b.z - at.Z
		local far = math.sqrt(tx * tx + tz * tz)
		self.against = if far > 4 and (wx * tx + wz * tz) / far < -0.4 then self.against + dt else 0
		if self.against > 0.2 then
			flight.aimed = false
		else
			local v = host.velocity()
			dvx, dvz = (x - at.X) / dt - v.X, (z - at.Z) / dt - v.Z
		end
	end
	host.fling(vy, dvx, dvz)
end

return Bouncer
