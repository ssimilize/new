--!native
--[[
	Walker: the hero in place of a character of Roblox. The character stays what walks, what the camera follows and what
	others ask for (its root, its humanoid); it is only not seen, and she stands on its feet and does what it does.

		local walker = Hero.Walker({ character, look, own?, stage?, parent?, critters?, world?, waited? })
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
		walker:Destroy()           the character is seen again

	She has weight: she leans into a start and into a bend, skids when she stops, stretches when she leaps and goes into her
	knees when she lands, as deep as she fell. From very high she lands on her nose, and is fine.

	My own character is not seen from the first frame on, also while she is still being made: the avatar of Roblox is not who one
	is here. After WAIT seconds it is seen after all, so that nobody stays unseen when a hero cannot be made (waited = seconds
	that have gone already; Hero.Hide(character, on) for whoever knows the character before there is a walker).

	She steps aside by herself while somebody else shows the player (the flight hides the character and its name), and when
	the camera is in her head. Others are drawn less often the further away they are, and not at all beyond FAR.
]]

local Workspace = game:GetService("Workspace")

local Mind = require(script.Parent.Mind)
local Ride = require(script.Parent.Ride)
local Star = require(script.Parent.Star)
local Worn = require(script.Parent.Worn)
local Poses = require(game:GetService("ReplicatedStorage").Packages.Wear).Poses

local Walker = {}
Walker.__index = Walker

local clamp, exp = math.clamp, math.exp
local V3 = Vector3.new

local AGAIN = 0.3 -- seconds: hats arrive late, and the camera of Roblox writes to the same property
local FAR = 260 -- studs
local JUMP = 14 -- studs in one frame: a journey, not a step
local HURRY = 8.5 -- studs a second: from here on she runs
local CLOTH = 14 -- studs: from here on nobody counts how often in a second a lock swings
local PLAIN = 70 -- studs: from here on nobody sees that a hand comes after its arm
local AWAKE = 25 -- seconds
local HILL = 3 -- the size at which she awakens with her monster
local RISES = 0.55 -- seconds on her feet again before she does
local SNORE = 3.4 -- seconds
local OTHERS = 120 -- studs: of others only those one can see
local WAIT = 12 -- seconds my own character stays unseen while she is being made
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
		_left = 0,
		_wait = 0,
		_turn = turn,
		_late = 0,
		_seen = 0, -- as she is shown below: clothes that are made already are ready at the first step
		_air = 0,
		_place = nil,
		_making = options.waited or 0,
		_hides = (options.waited or 0) > 0 and options.waited < WAIT,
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
		Doing = "stand",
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
	self._left = 0 -- her character is asked for at once
end

function Walker:Size(k: number)
	self.Hero:Size(k)
end

function Walker:Carry(how: any)
	if how == nil and self._carried then
		self._place, self._went = nil, nil -- she does not glide from there to her character
		self:_dismounts()
	end
	self._carried = how
end

function Walker:Carried(): any
	return self._carried
end

-- On a monster (Ride): where she is, and what she does there.
function Walker:_rides(ride: any, dt: number): (CFrame?, string?)
	local hero = self.Hero
	local wakes = self._gesture ~= nil or hero:Deeds() ~= nil or self.Mind:Wakes()
	local place, name = Ride.carry(hero, ride, dt, wakes)
	if not place then
		return nil, nil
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
	return if self._seen > 0 and self._far then self._far * math.sqrt(self.Hero._k) else nil
end

function Walker:Riding(): boolean
	return self._ride ~= nil
end

function Walker:_dismounts()
	if self._ride then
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

-- The parts of a character of Roblox.
function Walker.Hide(character: any, on: boolean)
	for _, one in character:GetDescendants() do
		if one:IsA("BasePart") then
			one.LocalTransparencyModifier = if on then 1 else 0
		end
	end
end
Walker.WAIT = WAIT

function Walker:_hide(on: boolean)
	Walker.Hide(self._character, on)
	self._hides = on
end

-- What the body does, in her words.
local function does(self: any, human: any, speed: Vector3, dt: number): (string, number)
	local state = human:GetState()
	local flat = V3(speed.X, 0, speed.Z).Magnitude
	local mover = self.Hero._mover
	if human.Sit or state == Enum.HumanoidStateType.Seated then
		return "sit", 1
	end
	if state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping then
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

-- Where she stands on the feet of her character.
function Walker:_afoot(root: any, human: any, dt: number): CFrame
	local up = if human.RigType == Enum.HumanoidRigType.R6 then 3 else human.HipHeight + root.Size.Y / 2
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

function Walker:Step(dt: number)
	local hero = self.Hero
	local root, human = self._root, self._human
	if not root or not human or not root.Parent then
		self:_find()
		return
	end
	-- Somebody else shows the player, and hides the name with the character.
	local taken = human.DisplayDistanceType == Enum.HumanoidDisplayDistanceType.None
	local made = hero:Ready()
	local lent = self._lent == true -- unseen she goes on, so that she is where she belongs when the film lets her go
	local away = taken or not made
	self._making += if made then 0 else dt
	local camera = Workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else root.Position
	local carried = self._carried
	if carried and carried.size and carried.size ~= hero._k then
		hero:Size(carried.size)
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
	self._left -= dt
	local hides = not away or lent or (self._own and not taken and not made and self._making < WAIT)
	if hides and (self._left <= 0 or not self._hides) then
		self._left = AGAIN
		self:_hide(true)
	elseif not hides and self._hides then
		self._hides = false
		-- The flight keeps the character unseen for as long as it has it; else it is seen again.
		if not taken then
			self:_hide(false)
		end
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
		end
		return
	end
	-- Hers every frame; others every second to sixth.
	self._late += dt
	self._wait -= 1
	if self._wait > 0 then
		-- Her monster moves in every frame: whoever is stepped every second to sixth would slide about on its back.
		local under, was = carried and carried.ride and carried.ride.critter, self._under
		if was and under == was then
			local place = under.place
			if place ~= self._underAt then
				hero:Along(place * self._underAt:Inverse())
			end
		end
		return
	end
	local flies = self._ride ~= nil and self._ride.Flying ~= nil
	local every = if far < 40 then 1 elseif far < 90 then 2 elseif far < 160 then 4 else 6
	if self._own then
		-- From a house on the player sees her small: every other frame, as long as there are plenty of them.
		every = if far < 40 or flies or dt > 1 / 45 then 1 else 2
	end
	hero.Half = far > CLOTH
	-- Whoever comes into sight together (a film ends) would think in the same frame from then on: each begins at another one.
	self._wait = every + (if self._place then 0 else self._turn % every)
	dt, self._late = self._late, 0

	local place, speed, name, share, rides
	if carried then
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
		name, share = does(self, human, speed, dt)
	end
	if name == "stand" and self.Stance then
		name = self.Stance
	end
	self.Doing = name
	self:_lean(place, if rides then Vector3.zero else speed, dt)
	if rides then
		hero._mover.Lean = Vector2.zero -- her back says it (Ride)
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
		if not gesture and not hero:Deeds() then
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
	if not busy or rides then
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
	local ground = self._air == 0 and not carried
	hero.Floor = if ground then place.Y else nil
	hero:Place(place)
	hero:Step(dt)
	self._under = if rides then carried.ride.critter else nil
	self._underAt = if rides then carried.ride.critter.place else nil
	worn:Step(dt, {
		seen = seen > 0.5 and not lent,
		ground = ground,
		moving = self.Doing == "run" or self.Doing == "walk",
		near = far,
	})
end

function Walker:Destroy()
	if self._hides and self._character.Parent then
		self:_hide(false)
	end
	self._worn:Stop(true)
	if self._star then
		self._star:Destroy()
	end
	self.Hero:Destroy()
end

return Walker
