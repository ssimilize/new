--[[
	Body: one rider as one sees him: the monster, and the hero on it or on her own feet beside it. Mine and those of the others alike.

		local body = Body.new(ctx, user, mine)
		body:Wear(row)                 row of state riders: line, stuff, coat, hat, foot
		body:Size(size, was?)          the pop: the new form in this very frame, then she swells or shrinks to it
		body:Step(dt, now)             now = { at = CFrame of the feet, speed, turn, vy, air, slope?, flat?, climbs? }
		                               with legs = { air, vy, glides, swim } the hero is on foot there, and the monster is where
		                               body.pal says (shared/Beside; whoever moves the hero steps it)
		body:Dizzy(left | false)       so many seconds she still holds this size: she sways, her eyes swim, and at the end: hic
		body:Nose(at)                  she leans over to this place and touches it with her nose
		body:Leap(from)                up into the saddle, from that place
		body:Carried(dt, carry)        somebody else says where hero and monster are (Mount:Carry)
		body:Away(on)                  the monster is out of the world (a fight shows another copy of it)
		body:Seat() -> CFrame          where the hero sits or stands
		body:Head() -> Vector3 | nil   where he is on a house or a hill, in studs from her feet: her head, or the balcony of what she
		                               carries when he would be hidden on her head (shared/Seats)
		body.critter, body.tall (as one sees it now), body.size
		body:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)
local Spring = require(ReplicatedStorage.Packages.Spring)
local Config = require(ReplicatedStorage.Systems.Mount.Config)
local Seats = require(ReplicatedStorage.Systems.Mount.Seats) :: any

local abs, clamp, exp, log, min, max, sqrt =
	math.abs, math.clamp, math.exp, math.log, math.min, math.max, math.sqrt

-- Radians to either side she looks with somebody on her head: on a hill more than nine degrees put a tuft of her crown before him.
local GLANCE = { [2] = 0.4, [3] = 0.16 }
local PATIENCE = 8 -- seconds the old monster stays at most while the bodies of the new one come
local SWING = 0.12 -- a change swings this share past its goal, whatever the two sizes are

local LIMBO = Instance.new("Folder") -- never in the world

local Body = {}
Body.__index = Body

function Body.new(ctx: any, user: number, mine: boolean): any
	return setmetatable({
		ctx = ctx,
		user = user,
		mine = mine,
		size = 0,
		tall = Rules.SIZES[1].studs,
		roll = 0,
		pitch = 0,
		hero = 1,
		aloft = 0,
		stands = 0,
		again = 0,
		at = CFrame.identity,
	}, Body)
end

function Body:Wear(row: any)
	local ctx = self.ctx
	local line = row and row.line or nil
	local same = line == self.line and row and row.stuff == self.stuff and (row.coat or nil) == self.coat
	self.row = row
	if same then
		self.waits = nil
		if
			row
			and row.key
			and self.key
			and row.key ~= self.key
			and self.critter
			and not self.pal
			and not self.away
		then
			self:Leap(self:Seat()) -- her twin
		end
		self.key = row and row.key or nil
		return
	end
	-- Another monster of mine: the one I ride stays on the screen until the four bodies of the new one are here.
	if self.mine then
		local here = ctx.Critters.Mine(line, row and row.stuff, self.size + 1)
		if line and self.critter and not here then
			local waits = self.waits
			if not waits or waits.line ~= line then
				self.waits = { line = line, left = PATIENCE, look = 0.2 }
			end
			return
		end
	end
	self:_put(row, line)
end

function Body:_put(row: any, line: string?)
	local ctx = self.ctx
	self.waits = nil
	-- Another monster under him: he jumps from the old one to the new one, wherever the change comes from (the story, the team, a trade).
	local key, from = row and row.key or nil, nil
	if self.critter then
		if line and key and self.key and key ~= self.key and not self.pal and not self.away then
			from = self:Seat()
		end
		self.critter:Destroy()
		self.critter = nil
	end
	self.key = key
	self.line, self.stuff, self.coat = line, row and row.stuff, row and row.coat or nil
	if line then
		self.critter = ctx.Critters.New({
			line = line,
			form = self.size + 1,
			size = Rules.SIZES[self.size + 1].studs,
			stuff = self.stuff,
			coat = self.coat,
			own = self.mine,
			detail = if self.mine then "full" else nil,
			still = true,
			outfit = if row.hat then { hat = row.hat } else nil,
		})
		self.critter:Place(self.at)
		if self.away then -- another monster under her meanwhile: that one is away as well
			self:Away(true)
		end
		if from then
			self:Leap(from)
		end
		self:_near()
	end
end

-- The four bodies of my own must be there before I tap: the one I am first, and they stay (Meshes forgets what nobody has asked for in
-- a minute).
function Body:_near()
	if self.mine and self.line then
		self.ctx.Critters.Mine(self.line, self.stuff, self.size + 1)
	end
	self.again = 25
end

function Body:_waits(dt: number)
	local waits = self.waits
	waits.left -= dt
	waits.look -= dt
	if waits.look > 0 and waits.left > 0 then
		return
	end
	waits.look = 0.2
	local row = self.row
	if waits.left <= 0 or self.ctx.Critters.Mine(waits.line, row.stuff, self.size + 1) then
		self:_put(row, waits.line)
	end
end

-- Another form for the same critter, in one frame. The old body stays until the new one is here.
local function form(critter: any, wanted: number): boolean
	if critter.form == wanted then
		return true
	end
	if critter.Pop then
		return critter:Pop(wanted)
	end
	critter:_drop()
	critter:_wearForm(wanted)
	critter.hitK = nil
	critter:_scale()
	critter.wear:Dress()
	critter:_fetch()
	return true
end

-- She swells and shrinks in shares, not in studs: in studs the swing past the goal would take a hill that becomes a kitten
-- below nothing, and a body of minus ten studs never comes back. Every change swings the same share too far.
function Body:_to(studs: number, seconds: number)
	local critter = self.critter
	if seconds <= 0 then
		self.swell = nil
		critter:Resize(studs, 0)
		return
	end
	local from, goal = log(max(critter.height, 0.1)), log(studs)
	local way = abs(goal - from)
	if way < 0.01 then
		self.swell = nil
		critter:Resize(studs, 0)
		return
	end
	local much = -log(min(SWING / way, 0.5))
	self.swell = {
		at = from,
		speed = if self.swell then self.swell.speed else 0,
		goal = goal,
		pace = 1.15 / seconds,
		damping = much / sqrt(math.pi * math.pi + much * much),
	}
end

function Body:_swell(dt: number)
	local swell, critter = self.swell, self.critter
	if not swell or not critter then
		return
	end
	swell.at, swell.speed = Spring.solve(swell.at, swell.speed, swell.goal, swell.pace, swell.damping, dt)
	if abs(swell.at - swell.goal) < 0.003 and abs(swell.speed) < 0.03 then
		swell.at, self.swell = swell.goal, nil
	end
	critter:Resize(exp(swell.at), 0)
end

function Body:Size(size: number, was: number?)
	local critter = self.critter
	self.size = size
	if not critter then
		return
	end
	local studs = Rules.SIZES[size + 1].studs
	form(critter, size + 1)
	if was then
		self:_to(studs, Config.CHANGE)
		-- first she gathers herself, then she is there: flat while she grows, long while she shrinks
		critter:Squash(if size > was then 0.22 else -0.16)
	else
		self:_to(studs, 0)
	end
end

local perches: { [any]: string } = {}

local function perch(critter: any): string
	local rig = critter.rig
	local name = perches[rig]
	if not name then -- once for every body there is
		local kit = rig.kit
		local row = kit and (Seats[kit.line] or {})[(tonumber(kit.stage) or 0) - 1]
		local on = row and row[5]
		name = if on and critter:Mark("perch", on[1], Vector3.new(on[2], on[3], on[4]))
			then "perch"
			else "head"
		perches[rig] = name
	end
	return name
end

function Body:Head(): Vector3?
	local critter = self.critter
	return critter and critter:Local(perch(critter)).Position
end

function Body:Seat(): CFrame
	local critter = self.critter
	if not critter then
		return self.at
	end
	-- On a house and on a hill the hero is on her head: there one sees him from everywhere, behind a tail one does not.
	local high = self.size >= 2
	local seat = critter.place * critter:Local(if high then perch(critter) else "back")
	-- She sits upright like somebody who rides: half of what the back does, all of where it goes.
	local up = seat.UpVector:Lerp(Vector3.yAxis, if high then 0.85 else 0.5)
	local look = critter.place.LookVector
	return CFrame.lookAlong(seat.Position, look, up)
end

-- What it does with itself beside her: it sits down, and after a while it asks.
function Body:_idles(pal: any)
	local critter = self.critter
	if pal.mood == self.mood then
		return
	end
	self.mood = pal.mood
	if self.rest and pal.mood ~= "asks" then
		self.rest:Stop()
		self.rest = nil
	end
	if pal.mood == "sits" then
		self.rest = critter:Do("sit")
	elseif pal.mood == "asks" then
		self.rest = nil
		if pal.size >= 2 then
			critter:Own("nose") -- a shove of a house goes over her head: it comes down to her with its nose
		else
			critter:Do("shove")
		end
	end
	critter:LookAt(if pal.mood == "goes" or not self.walker
		then nil
		else function()
			return self.at.Position + Vector3.new(0, Config.FOOT.studs * 0.85, 0)
		end)
end

function Body:Dizzy(left: number | false)
	local critter = self.critter
	self.faint = if left then { left = left, t = 0 } else nil
	if critter then
		critter:Mood(if left then "dizzy" else "calm")
	end
end

function Body:Nose(at: Vector3)
	local critter = self.critter
	if not critter then
		return
	end
	local way = (at - critter.place.Position) * Vector3.new(1, 0, 1)
	-- her own nose is about half her height in front of her feet
	self.ahead = nil
	self.nose = { t = 0, far = clamp(way.Magnitude - critter.height * 0.5, 0, critter.height * 0.4) }
	critter:LookAt(at)
	critter:Own("boop")
	critter:Mood("happy")
end

-- He sits on her head and the eye right behind him: she looks where she runs and a little to both sides. Left to herself she turns up
-- to 63 degrees to whatever there is, and her ear sweeps through the eye (start has seen it). Others look at what they like when they
-- stand. body.eyed = when the eye was last behind her (init).
function Body:_ahead(dt: number, ridden: boolean, speed: number)
	local critter = self.critter
	self.stands = if speed > 1 then 0 else self.stands + dt
	local eyed = os.clock() - (self.eyed or -9) < 1
	local wants = ridden and self.size >= 2 and (eyed or self.stands < 2.5) and not self.nose
	if not wants then
		if self.ahead == critter then
			self.ahead = nil
			critter:LookAt(nil)
		end
		return
	elseif self.ahead == critter then
		return
	end
	self.ahead = critter
	critter:LookAt(function()
		local her, tall = self.at, critter.height
		return her:PointToWorldSpace(
			CFrame.Angles(0, GLANCE[max(self.size, 2)] * math.sin(os.clock() * 0.9), 0)
				* Vector3.new(0, tall * 0.8, -tall * 3)
		)
	end)
end

-- Over there, a moment, and back with a little hop: 0 .. 1 of the way.
function Body:_leans(dt: number, critter: any): number
	local nose = self.nose
	if not nose then
		return 0
	end
	nose.t += dt
	local u = nose.t / Config.NOSES.seconds
	if u >= 1 then
		self.nose = nil
		critter:LookAt(nil)
		critter:Squash(-0.12)
		critter:Mood(if self.faint then "dizzy" else "calm")
		return 0
	end
	return math.sin(min(u / 0.35, 1) * math.pi / 2) * (1 - clamp((u - 0.65) / 0.35, 0, 1)) * nose.far
end

-- Slowly at first, further and quicker towards the end; she is still steered as always, only her body does not know it.
function Body:_sways(dt: number, critter: any): (number, number)
	local faint = self.faint
	if not faint then
		return 0, 0
	end
	local was = faint.left
	faint.left -= dt
	local much = clamp(1 - faint.left / Rules.DIZZY, 0, 1)
	faint.t += dt * (1.6 + 2.6 * much)
	local HIC, Sound = Config.HIC, self.ctx.Stage.Sound
	if was > HIC.warn and faint.left <= HIC.warn then
		Sound:Play("dizzy", { body = self.size, at = if self.mine then nil else critter.place.Position })
	elseif was > HIC.hic and faint.left <= HIC.hic then
		critter:Squash(-0.24)
	end
	local reach = Config.REEL[self.size + 1] * (0.25 + 0.75 * much)
	return math.sin(faint.t) * reach, math.sin(faint.t * 1.7) * reach * 0.4
end

function Body:Leap(from: CFrame)
	self.leap = { from = from, t = 0 }
	if self.rest then
		self.rest:Stop()
	end
	self.rest, self.mood, self.ahead = nil, nil, nil
	if self.critter then
		self.critter:LookAt(nil)
		self.critter:Squash(0.16) -- it ducks for her
	end
end

local beside = { at = CFrame.identity } :: any -- the monster at her side, as Step wants it

function Body:Step(dt: number, now: any)
	if self.waits then
		self:_waits(dt)
	end
	local ctx, critter = self.ctx, self.critter
	local her, legs = now.at, now.legs
	self.at = her
	local pal = if legs then self.pal else nil
	if pal then
		local flat = sqrt(pal.vx * pal.vx + pal.vz * pal.vz)
		beside.at = CFrame.new(pal.x, pal.y, pal.z) * CFrame.Angles(0, pal.yaw, 0)
		beside.speed, beside.turn, beside.vy, beside.air = flat, pal.turn, pal.vy, pal.air
		beside.slope = if pal.air or flat < 2
			then 0
			else math.atan2(pal.vy, max(flat, 10)) * Config.NOSE[pal.size + 1]
		now = beside
	end
	local rule = Rules.SIZES[self.size + 1]
	if self.studs then -- back from somebody's hands: her own height again
		self.studs = nil
		if critter then
			self:_to(rule.studs, 0.2)
		end
	end
	local soft = 1 - exp(-dt * 9)
	self:_swell(dt)
	if critter then
		self.again -= dt
		if self.again <= 0 then
			self:_near()
		end
		local share = min(now.speed / rule.speed, 1.4)
		-- Into the curve like a motorcycle; the hill only a little.
		local lean = clamp(now.turn * share * Config.LEAN[self.size + 1], -0.5, 0.5)
		self.roll += (lean - self.roll) * soft
		local nose = if now.air
			then clamp(now.vy / 160, -0.5, 0.45) * Config.NOSE[self.size + 1] / Config.NOSE[1]
			else now.slope or 0
		if now.climbs then
			nose = now.slope
		end
		self.pitch += (nose - self.pitch) * (1 - exp(-dt * Config.NODS[self.size + 1]))
		local sideways, forth = self:_sways(dt, critter)
		local lean = self:_leans(dt, critter)
		critter:Place(
			now.at * CFrame.new(0, 0, -lean) * CFrame.Angles(self.pitch + forth, 0, self.roll + sideways)
		)
		self.aloft = if now.air then self.aloft + dt else 0
		critter:Drive(now.speed, now.turn)
		self:_ahead(dt, not legs, now.speed)
		if critter.Ridden then
			critter:Ridden(if legs then nil elseif self.size >= 2 then perch(critter) else "back")
		end
		if critter.Trail then
			-- out of the picture: he looks past it, on a house and a hill also when she stands
			local low = now.speed > 2 or self.size >= 2 and os.clock() - (self.eyed or -9) < 1
			critter:Trail(if self.size > 0 and low and not legs then 1 else 0)
		end
		if now.flat and now.flat > 0.02 then
			critter:Squash(now.flat * 2.4 * dt) -- held against her own spring: about half as high as she is
		end
		if self.aloft > 0.12 and not self.falls and not now.climbs then
			self.falls = critter:Do("fall")
		elseif not now.air and self.falls then
			self.falls:Stop()
			self.falls = nil
		end
		self.tall = if legs then Config.FOOT.studs else critter.height
		if pal then
			self:_idles(pal)
		end
	else
		self.tall = Config.FOOT.studs
	end
	-- the hero
	local Hero = ctx:Get("Hero")
	local walker = Hero and Hero:Of(self.user)
	if walker ~= self.walker then
		self.walker = walker
	end
	if walker then
		local k = if critter and not legs then rule.hero else 1
		self.hero += (k - self.hero) * (1 - exp(-dt * 14))
		if abs(self.hero - k) < 0.01 then
			self.hero = k
		end
		walker.Legs = legs
		local leap = self.leap
		if leap then
			leap.t += dt
			local u = leap.t / Config.FOOT.leap
			if u >= 1 or not critter or legs then
				self.leap = nil
				if critter and not legs then
					critter:Squash(0.12)
				end
			end
		end
		if critter and not legs then
			local seat, pose = self:Seat(), if self.size == 3 then "stand" else "sit"
			if self.leap then
				local u = leap.t / Config.FOOT.leap
				local far = (seat.Position - leap.from.Position).Magnitude
				seat = leap.from:Lerp(seat, u) + Vector3.new(0, math.sin(u * math.pi) * (1.5 + far * 0.2), 0)
				pose = "hop"
			end
			walker:Carry({
				place = seat,
				pose = pose,
				size = max(self.hero, 0.2),
			})
		else
			walker:Carry(nil)
			walker:Size(self.hero)
		end
	end
end

-- `home` is where the critter puts itself when it is drawn again: set also while it is not drawn at all (level "off", without a parent),
-- or it would come back into nowhere and stay there.
function Body:Away(on: boolean)
	self.away = on or nil
	local critter = self.critter
	if not critter then
		return
	end
	critter.home = if on then LIMBO else nil
	if critter.level ~= "off" then
		critter.model.Parent = if on then LIMBO else critter.world.folder
	end
end

function Body:Carried(_: number, carry: any)
	local critter, walker = self.critter, self.walker
	self.ahead = nil -- she looks where he wants who has her
	if critter and carry.body then
		if carry.studs and self.studs ~= carry.studs then
			self.studs = carry.studs
			self:_to(carry.studs, 0)
		end
		self.at = carry.body
		critter:Place(carry.body)
	end
	if walker then
		walker:Carry({ place = carry.hero, pose = carry.pose, size = 1 })
		self.hero = 1
	end
end

function Body:Destroy()
	if self.walker then
		self.walker:Carry(nil)
		self.walker.Legs = nil
		self.walker = nil
	end
	if self.critter then
		self.critter:Destroy()
		self.critter = nil
	end
end

return Body
