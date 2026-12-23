--!native
--[[
	Walker: the hero in place of a character of Roblox. The character stays what walks, what the camera follows and what
	others ask for (its root, its humanoid); it is only not seen, and she stands on its feet and does what it does.

		local walker = Hero.Walker({ character, look, own?, stage?, parent? })
		walker:Step(dt)            every frame
		walker:Look(look)          other clothes
		walker:Pose(name?, seconds?)     a gesture over what she does by herself (wave, cheer); it ends when she walks
		walker.Hero                her, for Face, LookAt, Effect, Awaken
		walker:Destroy()           the character is seen again

	She steps aside by herself while somebody else shows the player (the flight hides the character and its name), and when
	the camera is in her head. Others are drawn less often the further away they are, and not at all beyond FAR.
]]

local Workspace = game:GetService("Workspace")

local Walker = {}
Walker.__index = Walker

local clamp, exp = math.clamp, math.exp
local V3 = Vector3.new

local AGAIN = 0.3 -- seconds: hats arrive late, and the camera of Roblox writes to the same property
local FAR = 260 -- studs
local JUMP = 14 -- studs in one frame: a journey, not a step

function Walker.new(Hero: any, options: any): any
	local character = options.character
	local hero = Hero.New({
		look = options.look,
		own = options.own,
		detail = if options.own then "own" else "far",
		parent = options.parent,
		stage = options.stage,
		now = options.now,
		skip = { character },
	})
	local self = setmetatable({
		Hero = hero,
		_character = character,
		_own = options.own == true,
		_left = 0,
		_wait = 0,
		_late = 0,
		_seen = 0, -- as she is shown below: clothes that are made already are ready at the first step
		_air = 0,
		_place = nil,
		_gesture = nil,
		_ends = 0,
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

function Walker:Look(look: any)
	self.Hero:Look(look)
end

function Walker:Pose(name: string?, seconds: number?)
	self._gesture, self._ends = name, seconds or 2
end

-- The parts of the character; only when she can be seen instead of them.
function Walker:_hide(on: boolean)
	for _, one in self._character:GetDescendants() do
		if one:IsA("BasePart") then
			one.LocalTransparencyModifier = if on then 1 else 0
		end
	end
	self._hides = on
end

-- What the body does, in her words.
local function does(self: any, human: any, speed: Vector3, dt: number): (string, number)
	local state = human:GetState()
	local flat = V3(speed.X, 0, speed.Z).Magnitude
	if human.Sit or state == Enum.HumanoidStateType.Seated then
		return "sit", 1
	end
	if state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping then
		self._air += dt
		-- A curb is not a jump.
		if self._air > 0.09 then
			return if speed.Y > -26 then "hop" else "fall", 1
		end
	else
		if self._air > 0.9 then
			self._gesture, self._ends = "land", 0.32
		end
		self._air = 0
	end
	if flat > 1.2 then
		return "run", clamp(flat / 15, 0.35, 1)
	end
	return "stand", 1
end

function Walker:Step(dt: number)
	local hero = self.Hero
	local root, human = self._root, self._human
	if not root or not human or not root.Parent then
		self:_find()
		return
	end
	-- Somebody else shows the player, and hides the name with the character.
	local away = human.DisplayDistanceType == Enum.HumanoidDisplayDistanceType.None or not hero:Ready()
	local camera = Workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else root.Position
	local far = (eye - root.Position).Magnitude
	if far > FAR then
		away = true
	end
	self._left -= dt
	if not away and (self._left <= 0 or not self._hides) then
		self._left = AGAIN
		self:_hide(true)
	elseif away and self._hides then
		self._hides = false
		-- The flight keeps the character unseen for as long as it has it; else it is seen again.
		if human.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then
			self:_hide(false)
		end
	end
	local seen = if away then 0 elseif self._own then clamp((far - 2.2) / 2, 0, 1) else 1
	if seen ~= self._seen then
		self._seen = seen
		hero:Show(seen)
	end
	if away then
		self._place = nil
		return
	end
	-- Hers every frame; others every second to sixth.
	self._late += dt
	self._wait -= 1
	if self._wait > 0 then
		return
	end
	self._wait = if self._own or far < 40 then 1 elseif far < 90 then 2 elseif far < 160 then 4 else 6
	dt, self._late = self._late, 0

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

	local name, share = does(self, human, root.AssemblyLinearVelocity, dt)
	if self._gesture then
		self._ends -= dt
		if self._ends <= 0 or (name ~= "stand" and self._gesture ~= "land") then
			self._gesture = nil
		else
			name, share = self._gesture, 1
		end
	end
	hero:Pose(name, share)
	hero:Place(place)
	hero:Step(dt)
end

function Walker:Destroy()
	if self._hides and self._character.Parent then
		self:_hide(false)
	end
	self.Hero:Destroy()
end

return Walker
