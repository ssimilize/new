--!native
--[[
	Flyer: the hero in the hands of the flight, the seesaw and `together`. The same functions as the flyer of the flight
	(systems/flight/src/client/World/Flyer.luau), so either stands where the other stood; only the body is hers, with her own
	poses, face, hair and wings.

		local flyer = Hero.Flyer({ look, own?, critters?, parent?, reduced?, kg = fn(line)?, stage? })
		flyer:Place(cframe)            feet; looks along -Z. Every frame by whoever holds it. In the air the holder lays her down
		flyer:Pose(name, share?)       the names of the flight; "carry" is on top of the egg, "open" wide against the air
		flyer:Pass(dt)                 so much time went by; the next Place uses it up
		flyer:Wind(direction, vx, vy, right, up)     how fast she moves in the window: she leans into it, the legs come after
		flyer:Kick(roll)               a throw out of balance: springs back
		flyer:Crew({ line })           friends as small as kittens, on her back between and below the wings
		flyer:Hold(egg?)               in the arms: anything with :Place(cframe)
		flyer:Seen(boolean)            the whole flyer is there, or not
		flyer:Hot(boolean)             the fever of a flight: she awakens in 1.6 seconds, and is herself again when it is over
		flyer:Seat(slot) flyer:Kitten()
		flyer.Middle() .Back() .Arms() -> CFrame
		flyer.Hero                     her, for Face, LookAt, Effect, Awaken
		flyer.Folder .Rim .Friends .Up .Doll        as there; Folder.Scarf: an unseen part behind her neck, trails hang on it
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Bin = require(ReplicatedStorage.Packages.Bin)
local Wear = require(ReplicatedStorage.Packages.Wear)

local Worn = require(script.Parent.Worn)

local Flyer = {}
Flyer.__index = Flyer

local exp, clamp, min, rad = math.exp, math.clamp, math.min, math.rad
local V3 = Vector3.new

local FOOT, HEIGHT = Wear.Figure.FOOT, Wear.Figure.HEIGHT
local RISE = 18 -- degrees her chest is up while she lies in the air: the camera follows her, and her back is what she shows
local UP, DOWN = CFrame.new(0, FOOT, 0), CFrame.new(0, -FOOT, 0)
local CHEST = CFrame.new(0, 0.45, 0) -- from the waist to the middle of her body
local KITTEN = 1.45 -- studs: what a friend on her back measures
local LYING = CFrame.Angles(rad(82), 0, 0)
-- Below the wings, so that these stay free: one on the small of her back, two on the way to her legs.
local SEATS = {
	CFrame.new(0.52, -0.95, 0.72) * CFrame.Angles(0, 0, rad(-12)),
	CFrame.new(-0.52, -0.95, 0.72) * CFrame.Angles(0, 0, rad(12)),
	CFrame.new(0, 0.05, 0.98),
}
local NAMES: { [string]: string } = { carry = "clasp", open = "flare" }

function Flyer.new(Hero: any, options: any): any
	local bin = Bin.new()
	local folder = bin:Add(Instance.new("Folder"))
	folder.Name = "Flyer"
	folder.Parent = options.parent or Workspace
	local hero = Hero.New({
		look = options.look,
		own = options.own,
		detail = if options.own then "own" else "far",
		parent = folder,
		stage = options.stage,
		now = options.now,
		skip = options.skip,
	})
	hero.Laid = true
	local self = setmetatable({
		Hero = hero,
		Folder = folder,
		Friends = {} :: { any },
		Up = 1,
		-- What others ask of the doll of the flight.
		Doll = {
			Model = hero.Model,
			Height = HEIGHT,
			Foot = FOOT,
			Index = Wear.Figure.INDEX,
			Parts = hero.Parts,
			CFrames = hero.CFrames,
			Own = true,
		},
		_bin = bin,
		_critters = options.critters,
		_kg = options.kg,
		_calm = options.reduced and 0.35 or 1,
		_place = CFrame.identity,
		_dt = 0,
		_lean = { 0, 0, 0, 0 },
		_legs = { 0, 0 },
		_kick = 0,
		_rise = RISE,
		_kickSpeed = 0,
		_seen = true,
		_wind = nil,
		_vx = 0,
		_vy = 0,
		_more = {},
		_own = options.own == true,
		_worn = Worn.new(hero, { own = options.own }),
	}, Flyer) :: any
	if self._own then
		Flyer.Mine = self
	end
	hero.More = self._more

	local scarf = Instance.new("Part")
	scarf.Name = "Scarf"
	scarf.Size, scarf.Transparency = V3(0.5, 0.2, 0.5), 1
	scarf.Anchored, scarf.CanCollide, scarf.CanTouch, scarf.CanQuery = true, false, false, false
	scarf.CastShadow = false
	scarf.Parent = folder
	self._scarf = scarf
	-- A breath of light around her, for dark hair in front of a dark sky; her ink line does the rest. The flight fills it.
	local rim = Instance.new("Highlight")
	rim.Name = "Rim"
	rim.FillTransparency = 1
	rim.OutlineColor = Color3.new(1, 1, 1)
	rim.OutlineTransparency = 0.7
	rim.DepthMode = Enum.HighlightDepthMode.Occluded
	rim.Adornee = hero.Model
	rim.Parent = folder
	self.Rim = rim

	local waist = Wear.Figure.INDEX.waist
	function self.Middle(): CFrame
		return hero.CFrames[waist] * CHEST
	end
	function self.Back(): CFrame
		return self.Middle() * CFrame.new(0, 0, 0.6)
	end
	function self.Arms(): CFrame
		return self.Middle() * CFrame.new(0, 0, -1.5)
	end
	if self._critters and self._critters.Watch then -- every pet around looks up at who flies
		self._critters.Watch(self, function()
			return self._place
		end)
	end
	return self
end

-- ─── What others say ─────────────────────────────────────────────────────────────────

function Flyer:Pose(name: string, share: number?)
	self._pose = NAMES[name] or name
	self.Hero:Pose(self._pose, share)
end

function Flyer:Pass(dt: number)
	self._dt += dt
end

function Flyer:Wind(direction: Vector3?, vx: number?, vy: number?, _right: Vector3?, _up: Vector3?)
	self._wind = direction
	self._vx, self._vy = vx or 0, vy or 0
end

function Flyer:Kick(roll: number)
	self._kickSpeed += roll
end

function Flyer:Crew(lines: { string })
	for _, friend in self.Friends do
		friend.critter:Destroy()
	end
	self.Friends = {}
	if not self._critters then
		return
	end
	for slot, line in lines do
		local critter = self._critters.New({
			line = line,
			kg = self._kg and self._kg(line),
			size = KITTEN,
			still = true,
			quiet = true,
			own = true,
			detail = "light",
			outfit = { scarf = true },
			parent = self.Folder,
		})
		critter:Do("fly")
		self.Friends[slot] = { critter = critter, line = line, lent = false, slot = slot }
	end
	self:_friends()
end

function Flyer:Kitten(): number
	return KITTEN
end

function Flyer:Hold(egg: any)
	self._egg = egg
end

function Flyer:Seat(slot: number): CFrame
	return self.Middle() * SEATS[(slot - 1) % #SEATS + 1] * LYING
end

function Flyer:Hot(on: boolean)
	self._hot = on
	if on then
		self._worn:Awaken({ short = true })
	else
		self._worn:Home()
	end
end

function Flyer:Seen(on: boolean)
	if self._seen ~= on then
		self._seen = on
		self.Folder.Parent = if on then Workspace else nil
	end
end

-- ─── Every frame ────────────────────────────────────────────────────────────────────

function Flyer:_friends()
	for slot, friend in self.Friends do
		if not friend.lent then
			friend.critter:Place(self:Seat(slot))
		end
	end
end

local function spring(
	x: number,
	speed: number,
	goal: number,
	quick: number,
	damp: number,
	dt: number
): (number, number)
	speed += ((goal - x) * quick * quick - 2 * damp * quick * speed) * dt
	return x + speed * dt, speed
end

-- Leaning into a movement, a little too far, and back; the legs a moment later.
function Flyer:_leans(dt: number): CFrame
	local lean, legs = self._lean, self._legs
	local vx, vy = if self._wind then self._vx else 0, if self._wind then self._vy else 0
	local steps = if dt > 0.02 then math.ceil(dt * 60) else 1
	for _ = 1, steps do
		local h = dt / steps
		lean[1], lean[2] = spring(lean[1], lean[2], clamp(vx * 1.05, -52, 52), 15, 0.42, h)
		lean[3], lean[4] = spring(lean[3], lean[4], clamp(vy * 0.8, -34, 34), 14, 0.5, h)
		self._kick, self._kickSpeed = spring(self._kick, self._kickSpeed, 0, 11, 0.16, h)
	end
	local late = 1 - exp(-dt * 8)
	legs[1] += (lean[1] - legs[1]) * late
	legs[2] += (lean[3] - legs[2]) * late
	local calm = self._calm
	local roll, nod, drag = lean[1], lean[3], (lean[1] - legs[1]) * calm
	local more = self._more
	more.neck = V3(nod * 0.4, -roll * 0.5, 0) * calm
	more.waist = V3(nod * 0.25 * calm, 0, -drag * 0.3)
	more.lefthip, more.righthip =
		V3(legs[2] * 0.5 * calm, 0, drag * 0.5), V3(legs[2] * 0.5 * calm, 0, drag * 0.5)
	-- The outer arm opens, the inner one folds in.
	local left, right = clamp(roll, 0, 52) * calm, clamp(-roll, 0, 52) * calm
	more.leftshoulder = V3(0, 0, -left * 0.8 + right * 0.25)
	more.rightshoulder = V3(0, 0, right * 0.8 - left * 0.25)
	return CFrame.Angles(rad(nod * 0.5), rad(-roll * 0.26), rad(-roll * 0.75 + self._kick))
end

function Flyer:Place(cframe: CFrame)
	local dt = min(self._dt, 0.1)
	self._dt = 0
	self._place = cframe
	local hero = self.Hero
	self._rise += ((if self._pose == "arrow" then 5 else RISE) - self._rise) * (1 - exp(-dt * 9))
	hero.Shift = UP * self:_leans(dt) * CFrame.Angles(rad(self._rise), 0, 0) * DOWN
	hero:Place(cframe)
	hero:Step(dt)
	self.Doll.Parts = hero.Parts
	self._scarf.CFrame = self.Middle() * CFrame.new(0, 0.55, 0.75)
	self:_friends()
	local flies = self._wind ~= nil
	self._worn:Step(
		dt,
		{ seen = self._seen, ground = not flies, moving = flies, flying = flies, hot = self._hot }
	)
	if self._egg then
		local ok, why = pcall(self._egg.Place, self._egg, self.Arms())
		if not ok then -- somebody else's thing: without it the flight goes on
			self._egg = nil
			warn("[Hero] the egg in the arms failed: " .. tostring(why))
		end
	end
end

function Flyer:Destroy()
	if self._critters and self._critters.Watch then
		self._critters.Watch(self, nil)
	end
	self:Crew({})
	self._egg = nil
	self._worn:Stop(true)
	if Flyer.Mine == self then
		Flyer.Mine = nil
	end
	self.Hero:Destroy()
	self._bin:Destroy()
end

return Flyer
