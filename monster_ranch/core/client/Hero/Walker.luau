--!native
--[[
	Walker: the hero in place of a character of Roblox. The character stays what walks, what the camera follows and what
	others ask for (its root, its humanoid); it is only not seen, and she stands on its feet and does what it does.

		local walker = Hero.Walker({ character, look, own?, stage?, parent?, critters?, world? })
		walker:Step(dt)            every frame
		walker:Look(look)          other clothes
		walker:Size(k)             1 = as she is made, 0.25 = beside a kitten; every frame if you like (Hero:Size)
		walker:Carry({ place, pose? = "sit", size? } | nil)     somebody carries her (a monster's back): from now on she is
		                           at `place` (where her feet, or sitting her seat, would be) instead of on her character,
		                           in this pose and size; say it every frame, or change .place in the table. nil = she
		                           walks again, in the size she has.
		                           With ride = { critter, size, speed, full, turn, vy, air } she rides that monster with all
		                           she has: place and pose are then her own business (Ride)
		walker:Carried() -> what Carry was told last, or nil
		walker.Legs = { air, vy, glides, swim?, speed? } or nil      she goes on her own feet beside her monster: Mount says how, and puts
		                           the root of her character there in every frame. Carried by a monster one frame and with Legs the
		                           next: she gets off it (Feet); the other way round: she leaps on (Ride:Leap)
		walker:Hopping() -> boolean     on her way down or up: do not begin another one
		walker.Enters = fn() or nil     the next time she gets on her monster it is no leap but the entrance she wears; fn is called when
		                           it was one
		walker:Rests() -> boolean       she stands, or her monster does
		walker:Leaps() -> boolean       she was on her own feet a moment ago, or is on her way up
		walker:Glide() -> by, open      "wings" "cape" "umbrella" "leaf": what would carry her in these clothes; is it open now?
		walker:Pose(name?, seconds?)     a gesture or a scene over what she does by herself (wave, victory, a dance: that one goes
		                           on until she walks or somebody says Pose(nil)); it ends when she walks
		walker.Hero                her, for Face, LookAt, Effect, Awaken
		walker.Mind                her own ideas: where she looks, what she does with nothing to do, how she takes what happens
		                           (Mind:Notice, Mind:React). world() says what it is like here, see Mind
		Walker.Seconds(name) Walker.Dances(name)       how long a scene takes; is it a dance?
		walker:Riding() -> boolean      on a monster (Ride): a pose is then only for her arms, back and head
		walker:Lend(on)            a film shows this player with another figure: neither she nor her character is seen until Lend(false)
		walker:Away() -> studs?         from the camera; nil = nobody sees her. Others begin as the crowd (Hero:As): who of them
		                           gets painted clothes says systems/hero (Crowd)
		walker.Doing               "stand" "walk" "run" "hop" "fall" "sit": what the body does
		walker:Arrive()            her entrance, if she wears one: she comes home, or into the game
		walker:Shows() -> boolean  :Dancing() -> name?  :Standing() -> boolean
		walker.Stance = row | nil  how she stands where she would just stand (beside a fight: "ringside"); none of her own scenes then
		walker:Awaken(done?) -> boolean       her awakening, if she wears one; she stays awake for AWAKE seconds
		walker:Destroy()

	She has weight: she leans into a start and into a bend, skids when she stops, stretches when she leaps and goes into her
	knees when she lands, as deep as she fell. From very high she lands on her nose, and is fine.

	The character itself is never seen, nobody's: not while she is still being made, not when she cannot be made, not beyond FAR
	(Avatar; Hero.Avatar for whoever knows a character before there is a walker).

	She steps aside by herself while somebody else shows the player (the flight says so with DisplayDistanceType None), and when
	the camera is in her head. Others are drawn less often the further away they are, and not at all beyond FAR.
]]

local Workspace = game:GetService("Workspace")

local Avatar = require(script.Parent.Avatar)
local Feet = require(script.Parent.Feet)
local Hang = require(script.Parent.Hang)
local Mind = require(script.Parent.Mind)
local Ride = require(script.Parent.Ride)
local Star = require(script.Parent.Star)
local Worn = require(script.Parent.Worn)
local Poses = require(game:GetService("ReplicatedStorage").Packages.Wear).Poses

local Walker = {}
Walker.__index = Walker

local clamp, exp = math.clamp, math.exp
local V3 = Vector3.new

local FAR = 260 -- studs
local JUMP = 14 -- studs in one frame: a journey, not a step
local HURRY = 8.5 -- studs a second: from here on she runs
local CLOTH = 14 -- studs: from here on nobody counts how often in a second a lock swings
local GALLOP = 0.55 -- of what her monster can run: from here on her trail flies behind her
local TRAILS = 24 -- studs a second, when something else carries her
local RARE = 1 / 19 -- seconds between two swings on the lowest quality: a weak phone makes thirty pictures, and each lock moves in every second
local PLAIN = 70 -- studs: from here on nobody sees that a hand comes after its arm
local AWAKE = 25 -- seconds
local HILL = 3 -- the size at which she awakens with her monster
local RISES = 0.55 -- seconds on her feet again before she does
local SNORE = 3.4 -- seconds
local LEAVES = 6 -- studs a second, times her size: it runs, and an entrance on its back is over
local SAILS = 0.22 -- seconds of sinking until one believes of somebody else that she flies
local OTHERS = 120 -- studs: of others only those one can see
local HARD, SPLAT = 58, 104 -- studs a second downwards: she needs a moment; she lies there

local turn = 0
function Walker.new(Hero: any, options: any): any
	local character = options.character
	turn += 1
	local hero = Hero.New({
		look = options.look,
		own = options.own,
		detail = if options.own then "own" else "crowd",
		parent = options.parent,
		stage = options.stage,
		now = options.now,
		skip = { character },
	})
	local self = setmetatable({
		Hero = hero,
		_character = character,
		_own = options.own == true,
		_parent = options.parent,
		_avatar = Avatar.new(character, options.own),
		_wait = 0,
		_turn = turn,
		_late = 0,
		_seen = 0, -- as she is shown below: clothes that are made already are ready at the first step
		_air = 0,
		_place = nil,
		_gesture = nil,
		_ends = 0,
		_fell = 0, -- how fast she came down
		_ran = 0, -- how fast she was a moment ago
		_speed = Vector3.zero,
		_push = 0,
		_bend = 0,
		_facing = nil,
		_world = options.world,
		_worn = Worn.new(hero, { own = options.own }),
		_hang = Hang.new(hero),
		Doing = "stand",
		_feet = Feet.new(hero),
		_foot = { full = 18, speed = 0, turn = 0, vy = 0, air = false },
		Mind = Mind.new(hero, { own = options.own, critters = options.critters, world = options.world }),
	}, Walker) :: any
	self:_find()
	hero:Show(0)
	return self
end

function Walker:_find()
	local character = self._character
	self._human = character:FindFirstChildOfClass("Humanoid")
	self._root = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
end

Walker.Seconds = Poses.seconds

-- A dance goes on until somebody ends it.
function Walker.Dances(name: string): boolean
	local act = Poses.ACTS[name]
	return act ~= nil and act.loop == true and not act.work
end

function Walker:Arrive(): boolean
	return self._worn:Arrive()
end

-- What she shows now because somebody asked for it: a pose, a dance, an awakening.
function Walker:Shows(): boolean
	return self._gesture ~= nil or self._worn:Busy()
end

function Walker:Dancing(): string?
	local name = self._gesture
	return if name and Walker.Dances(name) then name else nil
end

function Walker:Standing(): boolean
	return self.Doing == "stand" and self._place ~= nil and self.Hero:Ready()
end

function Walker:Awaken(done: (() -> ())?): boolean
	local show = self._worn:Awaken({ done = done })
	self._awake = AWAKE
	return show ~= nil
end

function Walker:Look(look: any)
	self._worn:Home()
	self.Hero:Look(look)
end

function Walker:Lend(on: boolean)
	self._lent = on
	self.Hero:Lend(on)
end

function Walker:Size(k: number)
	if not self._size then -- while she gets off a kitten she grows as Feet says
		self.Hero:Size(k)
	end
end

function Walker:Carry(how: any)
	if how == nil and self._carried then
		self._place, self._went = nil, nil -- she does not glide from there to her character
		self:_dismounts()
	end
	self._carried = how
end

-- What hangs on her and is moved by itself (Hang): the scarf of wins.
function Walker:Hang(piece: any?, others: { any }?)
	self._hang:Wear(piece, others)
end

function Walker:Carried(): any
	return self._carried
end

function Walker:Hopping(): boolean
	local bond = self.Hero.Bond
	return self._feet:Hopping() or bond ~= nil and bond.Flying ~= nil and bond.Flying.leap == true
end

function Walker:Rests(): boolean
	local ride = self._ride
	if ride then
		return ride.now.speed < 3 and not ride.now.air
	end
	return self:Standing()
end

function Walker:Leaps(): boolean
	local bond = self.Hero.Bond
	return self._strolled ~= nil or bond ~= nil and bond.Flying ~= nil and bond.Flying.leap == true
end

function Walker:Glide(): (string, boolean)
	return Feet.by(self.Hero._look), self._feet.Open ~= nil
end

-- On a monster (Ride): where she is, and what she does there.
function Walker:_rides(ride: any, dt: number): (CFrame?, string?)
	local hero, worn = self.Hero, self._worn
	local wakes = self._gesture ~= nil or hero:Deeds() ~= nil or self.Mind:Wakes()
	local from = self._strolled -- she was beside it a moment ago
	local enters = self.Enters
	if from and enters then
		self.Enters = nil
		if worn:Arrive() then
			enters()
			self._strolled, self._size, from = nil, nil, nil
			self._feet:Stop()
		end
	end
	-- An entrance in the saddle: its back is the stage. Whoever goes on has seen enough of it.
	if worn.coming and (ride.air or ride.speed > LEAVES * (ride.size + 1)) then
		worn:Free()
	end
	if hero.Bond then
		hero.Bond.Stage = worn.coming ~= nil
	end
	local place, name = Ride.carry(hero, ride, dt, wakes, from)
	if not place then
		return nil, nil
	end
	if from then
		self._strolled, self._size = nil, nil
		self._feet:Stop()
		if ride.size > 0 and ride.critter.Squash then
			ride.critter:Squash(0.24) -- it ducks for her
		end
		if hero._mover.Said then
			hero._mover.Said(
				if ride.speed > ride.full * 0.4 then "hopcatch" else "hopon",
				{ body = ride.size }
			)
		end
	end
	local now = hero.Bond
	self._ride = now
	self:_rises(ride.size, now)
	self:_naps(now:Asleep(), now, dt)
	return place, name
end

-- It has stood still for so long that she sleeps on it; when it walks on she starts up.
function Walker:_naps(sleeps: boolean, ride: any, dt: number)
	local said = self.Hero._mover.Said
	local word
	if sleeps ~= (self._sleeps ~= nil) then
		self.Mind:Sleeps(sleeps)
		self._sleeps = if sleeps then SNORE * 0.5 else nil
		word = if not sleeps and ride.Landed > 1 then "gasp" else nil
	elseif sleeps then
		self._sleeps -= dt
		if self._sleeps <= 0 then
			self._sleeps, word = SNORE, "snore"
		end
	end
	if word and said then
		said(word)
	end
end

-- Her monster is a hill: she awakens with it, on the way (no film, no camera), and is herself again when it is none any more.
function Walker:_rises(size: number, now: any)
	if size == HILL then
		if not self._risen and not now.Flying and now.Landed > RISES and now.Landed < 5 then
			self._risen = true
			if self._own or (self._far or 0) < OTHERS then
				self._worn:Awaken({ short = true })
			end
		end
		self._awake = AWAKE
	elseif self._risen then
		self._risen = nil
		self._worn:Home()
	end
end

-- A friend on a hill, too far away to be seen: a star over her.
function Walker:_shines(dt: number, eye: Vector3)
	local carried = self._carried
	local ride = carried and carried.ride
	local up = not self._own and ride and ride.size == HILL
	if up and not self._star then
		self._star = Star.new(self._parent)
	end
	if self._star then
		self._star:Step(dt, if up then carried.place.Position else nil, eye)
	end
end

-- Studs from the camera, nil when nobody sees her.
function Walker:Away(): number?
	return if self._seen > 0
			and self._far
			and not self._lent
		then self._far * math.sqrt(self.Hero._k)
		else nil
end

function Walker:Riding(): boolean
	return self._ride ~= nil
end

function Walker:_dismounts()
	local ride = self._ride
	if ride then
		self._left = { ride.place, ride.now.critter, ride.now.size }
		if self._risen then
			self._risen = nil
			self._worn:Home()
		end
		self:_naps(false, self._ride, 0)
		self._ride = nil
		self.Hero.Bond, self.Hero.Shift = nil, nil
		self.Hero:Wind(nil)
	end
end

function Walker:Pose(name: string?, seconds: number?)
	self._gesture = name
	self._ends = seconds or name and Poses.seconds(name) or 2
	self.Hero._mover.Ended = nil
end

-- What the body does, in her words.
local function does(self: any, sits: boolean, air: boolean, speed: Vector3, dt: number): (string, number)
	local flat = V3(speed.X, 0, speed.Z).Magnitude
	local mover = self.Hero._mover
	if sits then
		return "sit", 1
	end
	if air then
		if self._air == 0 and speed.Y > 20 then
			mover:Press(-0.4)
		end
		self._air += dt
		self._fell = math.max(self._fell, -speed.Y)
		-- A curb is not a jump.
		if self._air > 0.09 then
			return if speed.Y > -26 then "hop" else "fall", 1
		end
	else
		local fell = self._fell
		if self._air > 0.09 and fell > 12 then
			mover:Press(clamp((fell - 10) / 60, 0.15, 1.05))
			if fell > SPLAT and flat < 5 then
				self._gesture, self._ends = "splat", Poses.seconds("splat")
				mover.Ended = nil
			elseif fell > HARD and flat < 5 then
				self._gesture, self._ends = "land", 0.4
			end
		end
		self._air, self._fell = 0, 0
	end
	if flat > 1.2 then
		return if flat > HURRY then "run" else "walk", clamp(flat / 2.4, 0.5, 1)
	end
	-- The feet stand, the rest of her would like to go on.
	if self._ran > 13 then
		self._gesture, self._ends = "skid", 0.3
	end
	return "stand", 1
end

-- Into a start, against a stop, and into the bend she runs.
function Walker:_lean(place: CFrame, speed: Vector3, dt: number)
	local mover = self.Hero._mover
	local look, was = place.LookVector, self._facing or place.LookVector
	self._facing = look
	if dt <= 0 then
		return
	end
	local flat = V3(speed.X, 0, speed.Z)
	local push = clamp((flat - self._speed):Dot(look) / dt * 0.09, -15, 17)
	local turn = math.deg(math.atan2(was.Z * look.X - was.X * look.Z, was.X * look.X + was.Z * look.Z)) / dt
	local bend = clamp(-turn * flat.Magnitude * 0.0032, -17, 17)
	self._speed = flat
	self._push += (push - self._push) * (1 - exp(
		-dt * (if math.abs(push) > math.abs(self._push) then 26 else 7)
	))
	self._bend += (bend - self._bend) * (1 - exp(-dt * 8))
	mover.Lean = Vector2.new(self._push, self._bend)
	mover.Speed = flat.Magnitude
	self._ran += (flat.Magnitude - self._ran) * (1 - exp(-dt * 11))
end

-- On her own feet where Mount has her: beside her monster, through a door, over the brow of a hill.
function Walker:_strolls(legs: any, root: any, human: any, dt: number): (CFrame, string, number, Vector3)
	local feet, hero = self._feet, self.Hero
	local left = self._left
	if left and left[1] then
		feet:Off(left[1], left[2], left[3])
		if hero._mover.Said then
			hero._mover.Said("hopoff", { body = left[3] })
		end
	end
	self._left = nil
	local foot, look = self._foot, self._place and self._place.LookVector
	local place = self:_afoot(root, human, dt)
	if look and dt > 0 then
		local now = place.LookVector
		local turn = math.atan2(look.X * now.Z - look.Z * now.X, look.X * now.X + look.Z * now.Z) / dt
		foot.turn += (clamp(-turn, -4, 4) - foot.turn) * (1 - exp(-dt * 9))
	else
		foot.turn = 0
	end
	local goes = root.AssemblyLinearVelocity
	foot.speed = legs.speed or V3(goes.X, 0, goes.Z).Magnitude
	foot.air, foot.vy, foot.swim = legs.air == true, legs.vy or 0, legs.swim
	-- Of others one only sees how they fall: a jump is no flight.
	foot.sails = if legs.glides then (foot.sails or 0) + dt else 0
	foot.glides = foot.sails > (if self._own then 0 else SAILS)
	local speed = place.LookVector * foot.speed + V3(0, foot.vy, 0)
	local name, share = does(self, human.Sit, foot.air, speed, dt)
	local shift, size
	place, shift, name, share, size = feet:Step(dt, place, foot, name, share)
	hero.Shift = shift
	self._size = size
	self._strolled = place
	return place, name, share, speed
end

-- Where she stands on the feet of her character.
function Walker:_afoot(root: any, human: any, dt: number): CFrame
	-- On her own feet Mount has put the root there itself, and for every kind of body in the same way.
	local up = if human.RigType == Enum.HumanoidRigType.R6 and not self.Legs
		then 3
		else human.HipHeight + root.Size.Y / 2
	local place = root.CFrame * CFrame.new(0, -up, 0)
	-- She stands upright, whatever pushes the body.
	local ahead = place.LookVector * V3(1, 0, 1)
	if ahead.Magnitude > 0.05 and not human.Sit then
		place = CFrame.lookAlong(place.Position, ahead.Unit)
	end
	local was = self._place
	if was and (was.Position - place.Position).Magnitude < JUMP then
		-- Others arrive in steps of the network, and she turns like somebody with a body.
		place = was:Lerp(place, 1 - exp(-dt * (if self._own then 40 else 14)))
		if self._own then
			place = place.Rotation + (root.CFrame * CFrame.new(0, -up, 0)).Position
		end
	end
	self._place = place
	return place
end

-- Is it her turn in this frame? (Before Step, for whoever deals out the time of a frame.)
function Walker:Due(): boolean
	return self._wait <= 1 and (self._seen or 0) > 0
end

-- may = false: not in full now, there is no time left in this frame. She is carried along and has her turn as soon as she may.
function Walker:Step(dt: number, may: boolean?)
	local hero = self.Hero
	local root, human = self._root, self._human
	if not root or not human or not root.Parent then
		self:_find()
		return
	end
	self._avatar:Step(dt)
	-- Somebody else shows the player.
	local taken = human.DisplayDistanceType == Enum.HumanoidDisplayDistanceType.None
	local made = hero:Ready()
	local lent = self._lent == true -- unseen she goes on, so that she is where she belongs when the film lets her go
	local away = taken or not made
	local camera = Workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else root.Position
	local carried = self._carried
	local legs = not carried and self.Legs or nil
	local size = if carried then carried.size else self._size
	if size and size ~= hero._k then
		hero:Size(size)
	end
	local k = hero._k
	local here = if carried then carried.place.Position else root.Position
	local far = (eye - here).Magnitude / math.sqrt(k) -- a small one is as good as further away
	self._far = far
	if far > FAR then
		away = true
	end
	if not lent then
		self:_shines(dt, eye)
	end
	local seen = if away
		then 0
		elseif self._own then clamp(((eye - here).Magnitude / k - 2.2) / 2, 0, 1)
		else 1
	if seen ~= self._seen then
		self._seen = seen
		hero:Show(seen)
	end
	if away then
		self._place = nil
		if self._worn.look then
			self._worn:Step(dt, { seen = false })
			self._hang:Step(dt, false)
		end
		return
	end
	-- Hers every frame; others every second to sixth.
	self._late += dt
	self._wait -= 1
	if self._wait > 0 or may == false and self._place then
		self._wait = math.max(self._wait, 0)
		-- Her monster moves in every frame, and so do her own feet: whoever is stepped every second to sixth would slide about on its
		-- back, or go in jerks.
		local under, was = if carried then carried.ride and carried.ride.critter else root, self._under
		if was and under == was then
			local place = if carried then under.place else root.CFrame
			if place ~= self._underAt then
				hero:Along(place * self._underAt:Inverse())
			end
		end
		return
	end
	local flies = legs ~= nil or self._ride ~= nil and self._ride.Flying ~= nil
	local every = if far < 40 then 1 elseif far < 90 then 2 elseif far < 160 then 4 else 6
	if self._own then
		-- From a house on the player sees her small: every other frame, as long as there are plenty of them.
		every = if far < 40 or flies or dt > 1 / 45 then 1 else 2
	end
	hero.Half = if Worn.Quality() < 2 then RARE else far > CLOTH
	-- Whoever comes into sight together (a film ends) would think in the same frame from then on: each begins at another one.
	self._wait = every + (if self._place then 0 else self._turn % every)
	dt, self._late = self._late, 0

	local place, speed, name, share, rides
	if legs then
		place, name, share, speed = self:_strolls(legs, root, human, dt)
	elseif carried then
		if carried.ride then
			place, rides = self:_rides(carried.ride, dt)
		elseif self._ride then
			self:_dismounts()
		end
		place = place or carried.place
		local went = self._went
		local way = if went and dt > 0 then place.Position - went else Vector3.zero
		speed = if way.Magnitude < JUMP then way / math.max(dt, 1e-3) / math.sqrt(k) else Vector3.zero
		self._went = place.Position
		self._place = place
		self._air, self._fell, self._ran = 0, 0, 0
		name, share = rides or carried.pose or "sit", 1
	else
		place = self:_afoot(root, human, dt)
		-- Whoever is a quarter as tall takes twice as many steps for the same way (as a mouse beside a horse).
		speed = root.AssemblyLinearVelocity / math.sqrt(k)
		local state = human:GetState()
		name, share = does(
			self,
			human.Sit or state == Enum.HumanoidStateType.Seated,
			state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping,
			speed,
			dt
		)
	end
	self._left = nil
	if not legs and self._strolled then -- not on her monster either: a film, a throw, somebody else's hands
		self._strolled, self._size = nil, nil
		self._feet:Stop()
		hero.Shift = nil
		hero:Wind(nil)
	end
	if name == "stand" and self.Stance then
		name = self.Stance
	end
	self.Doing = name
	self:_lean(place, if rides then Vector3.zero else speed, dt)
	if rides or legs and legs.air then
		hero._mover.Lean = Vector2.zero -- her back says it (Ride), or all of her (Feet)
	end
	if carried then
		self._ran = 0 -- it is not she who runs
	end
	local mover = hero._mover
	mover.plain = not self._own and far > PLAIN
	local world = self._world and self._world()
	mover.Clock = world and world.clock
	local own = self.Mind:Step(dt, place, name, self._ran)
	local gesture = self._gesture
	self.Mind:Rides(if rides then carried.ride.critter else nil)
	if rides then
		-- On a monster her legs have something to do: a wave, a yawn, a laugh is laid over the ride.
		if not gesture and not hero:Deeds() and not self._worn.coming then
			local answer = self.Mind:Answer()
			if answer then
				self:Pose(answer)
				gesture = answer
			end
		end
		if gesture and gesture ~= self._over then
			hero:Do(gesture, { seconds = if self._ends < 1e6 then self._ends else nil })
			self._over = gesture
		end
		if gesture then
			self._ends -= dt
			if self._ends <= 0 or hero:Deeds() ~= gesture then
				self._gesture = nil
			end
		end
		if not self._gesture and self._over then
			if hero:Deeds() == self._over then
				hero:Do(nil)
			end
			self._over = nil
		end
	elseif gesture then
		self._ends -= dt
		if
			self._ends <= 0
			or mover.Ended == gesture
			or (not carried and name ~= "stand" and gesture ~= "land" and gesture ~= "skid")
		then
			self._gesture = nil
		else
			name, share = gesture, 1
		end
	elseif own then
		name = own
	end
	local worn = self._worn
	local busy = worn:Busy()
	if not busy or rides and not worn.coming then
		-- In the saddle an awakening does not pose her either: there it is light and cloth around who she is anyway.
		hero:Pose(name, share)
	elseif self._ran > 6 then
		-- It poses her itself; who walks off has seen enough of it.
		worn:Free()
		if hero._show then
			hero._show:Skip()
		end
	end
	if hero._show and not busy then
		self._awake -= dt
		if self._awake <= 0 then
			worn:Home()
		end
	end
	local ground = self._air == 0 and not carried and not self._feet:Hopping()
	-- Behind her there is something only when she really goes: on a monster that stands, a clothes-line would hang in the picture.
	local trails = not ground
	if carried then
		local ride = carried.ride
		trails = if ride
			then ride.air == true or (ride.speed or 0) > (ride.full or 30) * GALLOP
			else speed.Magnitude > TRAILS
	end
	hero.Floor = if ground or rides and worn.coming then place.Y else nil
	hero:Place(place)
	worn:Under(if rides then carried.ride else nil, dt)
	self._hang:Step(dt, seen > 0.5 and not lent and not worn.coming, if rides then carried.ride else nil)
	hero:Step(dt)
	if rides then
		self._under, self._underAt = carried.ride.critter, carried.ride.critter.place
	elseif not carried and not self._own then
		self._under, self._underAt = root, root.CFrame
	else
		self._under, self._underAt = nil, nil
	end
	worn:Step(dt, {
		seen = seen > 0.5 and not lent,
		ground = ground,
		trails = trails,
		moving = self.Doing == "run" or self.Doing == "walk",
		near = far,
	})
end

function Walker:Destroy()
	self._avatar:Destroy()
	self._worn:Stop(true)
	self._hang:Stop()
	if self._star then
		self._star:Destroy()
	end
	self.Hero:Destroy()
end

return Walker
