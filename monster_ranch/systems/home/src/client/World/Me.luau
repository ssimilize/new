--[[
	Me: the player as a guest of a piece (decor/shared/World/Guest says what a guest can). Her body belongs to the mount, which
	places it anew in every frame: so whoever throws or carries her says it there, and never to her character.

		local guest = Me.new(yard)        :Fling(studs)   :Ride(fn, seconds, { act, out, done, fits, soft })   :Leap(..)   :Free()
		guest.ride                        what carries her now, or nil

	Her monster rides along, she on its back; alone she sits in it herself. Who is too large for the seat is not carried: large
	ones stamp on toys instead. fits = true: she does, whatever the piece was made for (the pole in a small house). soft = true: no bounce at the end.
]]

local replicated = game:GetService("ReplicatedStorage")
local Guest = require(replicated.Systems.Decor.World.Guest)
local Motion = require(replicated.Systems.Mount.Config)

local Me = {}

local MOST = 12 -- studs, in the size of the piece: larger than the seat
local HOP = 0.25 -- seconds: onto the seat, and off it
local FREE = 0.3 -- seconds after which a new push of the stick is a wish to leave; WANTS: an old one too
local WANTS = 1.6
local DOWN = 30 -- studs a second upwards, when a ride is over
local POSE: { [string]: string } =
	{ stand = "stand", run = "run", fly = "fly", sit = "sit", curl = "tuck", lie = "float" }

local function mount(self: any): any
	return self.stage.ctx:Get("Mount")
end

local function feet(self: any): Vector3
	local Mount = mount(self)
	return if Mount and Mount.Place then Mount:Place().Position else self:_feet()
end

local function push(self: any): Vector3
	local character = self.stage.ctx.Player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	return if human then human.MoveDirection else Vector3.zero
end

-- Where her feet are, and with them her monster.
local function carry(self: any, ride: any, at: CFrame)
	local Mount = mount(self)
	local critter = Mount:Body()
	ride.carry.body = if critter then at else nil
	ride.carry.hero = if critter then at * critter:Local("back") else at
	ride.carry.pose = if critter then "sit" else ride.pose
	Mount:Carry(ride.carry)
end

-- lost: somebody else has her already (a fight, a hand): nothing to give back.
local function off(self: any, cut: boolean, lost: boolean?)
	local ride = self.ride
	if not ride then
		return
	end
	self.ride = nil
	ride.stop()
	if ride.sits then
		ride.sits:Stop()
	end
	local Mount = mount(self)
	self.stage.pose(nil)
	if ride.held and not lost then
		Mount:Give("home")
		if not cut and not ride.soft then
			Mount:Fling(DOWN)
		end
	end
	if ride.done then
		ride.done(cut)
	end
end

-- By her place, as the touch was counted: her body comes a moment later, and the first step onto a toy was lost.
function Me:Near(piece: any): boolean
	local character = self.stage.ctx.Player.Character
	if not character or not character.PrimaryPart or self.stage.away() then
		return false
	end
	local way = (feet(self) - piece.At.Position) * Vector3.new(1, 0, 1)
	return way.Magnitude < piece.Size * piece.Scale + 3.5
end

function Me:Fling(studs: number)
	local Mount, piece = mount(self), self.piece
	if Mount and piece and self:Near(piece) then
		self:Free()
		Mount:Fling(math.sqrt(2 * Motion.GRAVITY * studs * piece.Scale))
	end
end

function Me:Ride(fn: (number, number) -> CFrame, seconds: number, options: any?)
	local o = options or {}
	local Mount, piece = mount(self), self.piece
	if not Mount or not piece or not o.fits and not self:Near(piece) then
		return
	end
	self:Free()
	if self.Studs > MOST and not o.fits or Mount:Busy() then
		return
	end
	local ride: any = {
		done = o.done,
		soft = o.soft,
		piece = piece,
		pose = POSE[o.act or "sit"] or "sit",
		carry = { hero = CFrame.identity, pose = "sit", body = nil, studs = nil },
		out = o.out and piece:Out(o.out),
		held = true,
	}
	local from = feet(self)
	if
		Mount:Take("home", function()
			if self.ride == ride then
				off(self, true, true)
			end
		end) == false
	then
		return -- something holds her fast just now
	end
	self.ride = ride
	self.stage.pose(o.act or "sit")
	local critter = Mount:Body()
	if critter and critter.Do and ride.pose == "sit" then
		ride.sits = critter:Do("sit") -- a monster that stands there has its legs through the seat
	end
	-- Getting off is part of the way: the last moment goes from the seat to where she gets off.
	local long = seconds + (if ride.out then HOP else 0)
	ride.stop = piece:Run(long, function(_, t)
		if self.ride ~= ride then
			return
		end
		if self.stage.away() then
			off(self, true)
			return
		end
		local pushed = push(self).Magnitude > 0.5
		-- Whoever walked into it still holds the stick: that is no wish to leave. Letting go and pushing again is.
		ride.free = ride.free or not pushed and t > FREE
		if pushed and (ride.free or t > WANTS) then
			off(self, true)
			return
		end
		local now = math.min(t, seconds)
		local at = piece:Out(fn(now / seconds, now))
		local on = math.min(1, t / HOP)
		if on < 1 then -- the first moment is a hop onto it, never a jump cut
			at = at.Rotation + from:Lerp(at.Position, on) + Vector3.new(0, 6 * on * (1 - on), 0)
		elseif ride.out and t > seconds then
			local left = math.min(1, (t - seconds) / HOP)
			at = at.Rotation + at.Position:Lerp(ride.out, left) + Vector3.new(0, 6 * left * (1 - left), 0)
		end
		carry(self, ride, at)
	end, function()
		if self.ride == ride then
			off(self, false)
		end
	end)
end

function Me:Free()
	off(self, true)
end

function Me.new(yard: any): any
	local guest = Guest.player(yard)
	guest.Near, guest.Fling, guest.Ride, guest.Free = Me.Near, Me.Fling, Me.Ride, Me.Free
	return guest
end

return Me
