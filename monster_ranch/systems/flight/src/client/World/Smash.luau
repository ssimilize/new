--# selene: allow(mixed_table)
--[[
	Smash: six ways to go through a floor. What breaks and how belongs to the world (core/client/World/Stack, Burst); this is
	what the flyer does about it, from half a second before to half a second after. No two floors of a flight the same.

		local smash = Smash.new(flyer, { stage, seed, calm, shout })      calm: no spinning (reduced motion)
		local turn = smash:Step(t, holes)      t: second of the climb, holes: when the floors come. A turn of the body
		smash:Step(t, holes, first, hold)      first[i]: this floor was never broken. There the course stands still for `hold`
		                                       more seconds: the run-up plays meanwhile, and the hit is when it goes on
		smash.Way                              its name while it lasts, or nil

	The body lies on the air: y is ahead (the head), z its back, x its right side.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)

local Smash = {}
Smash.__index = Smash

local WHITE, GOLD = Color3.new(1, 1, 1), Color3.fromRGB(255, 207, 56)
local TAU = 2 * math.pi
local clamp, sin = math.clamp, math.sin
local new, angles = CFrame.new, CFrame.Angles

local function smooth(x: number): number
	x = clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
-- From 0 at `from` to 1 at `to`.
local function over(d: number, from: number, to: number): number
	return smooth((d - from) / (to - from))
end

-- pose: { second, name of Flyer.POSES }; cue: { second, what happens }; turn: the body `d` seconds from the floor.
local WAYS = {
	{ -- like a hero: draws back and goes through fist first
		name = "fist",
		pose = { { -0.42, "fist" }, { 0.4, "fly" } },
		cue = {
			{ -0.4, sound = "whoosh", pitch = 1.3 },
			{ 0, sound = "bang", pitch = 1.5, word = "POW!", colour = GOLD, burst = "stars", kick = 6 },
		},
		turn = function(d)
			local back = over(d, -0.42, -0.2) * (1 - over(d, -0.16, -0.02))
			local out = over(d, -0.16, 0) * (1 - over(d, 0.12, 0.45))
			return new(0, 2.4 * out - 1.6 * back, 0) * angles(0, -0.5 * back + 0.35 * out, 0)
		end,
	},
	{ -- a cannonball
		name = "ball",
		pose = { { -0.45, "tuck" }, { 0.3, "cheer" }, { 0.6, "fly" } },
		cue = {
			{ -0.45, sound = "jump", pitch = 1.2 },
			{ 0, sound = "bounce", word = "BOING!", colour = WHITE, kick = 5 },
		},
		turn = function(d)
			return angles(-2 * TAU * over(d, -0.45, 0.35), 0, 0)
		end,
	},
	{ -- a drill
		name = "drill",
		pose = { { -0.5, "arrow" }, { 0.36, "fly" } },
		cue = { { -0.45, sound = "whoosh", pitch = 0.9 }, { 0, sound = "rip", burst = "sparks", kick = 5 } },
		turn = function(d)
			return angles(0, 3 * TAU * over(d, -0.5, 0.42), 0)
		end,
	},
	{ -- does not fit: stuck to the hips, legs kicking, plop
		name = "stuck",
		pose = { { -0.1, "stuck" }, { 0.36, "cheer" }, { 0.75, "fly" } },
		cue = {
			{ 0, sound = "thud" },
			{ 0.08, sound = "squeak", pitch = 0.9 },
			{ 0.2, sound = "squeak", pitch = 1.2 },
			{ 0.34, sound = "pop", word = "PLOP!", colour = WHITE, burst = "stars", kick = 8 },
		},
		turn = function(d)
			local held = over(d, -0.02, 0.05) * (1 - over(d, 0.33, 0.4))
			local out = over(d, 0.34, 0.44) * (1 - over(d, 0.5, 0.9))
			local pull = sin(d * 52) * held
			return new(0.35 * pull, -5 * held + 2.6 * out + 0.4 * pull, 0)
				* angles(0, 0.12 * pull, 0.2 * pull)
		end,
	},
	{ -- good manners
		name = "knock",
		pose = { { -0.62, "knock" }, { 0, "wave" }, { 0.7, "fly" } },
		cue = {
			{ -0.56, sound = "wood", word = "KNOCK KNOCK!", colour = WHITE },
			{ -0.38, sound = "wood" },
			{ -0.2, sound = "wood" },
			{ 0, sound = "bell", pitch = 1.3, kick = 4 },
		},
		turn = function(d)
			local knock = if d < -0.1
				then math.max(0, sin((d + 0.6) / 0.18 * TAU)) * over(d, -0.6, -0.52)
				else 0
			return new(0, 0.7 * knock, 0) * angles(-0.12 * knock, 0, 0)
		end,
	},
	{ -- cannot look
		name = "peek",
		pose = { { -0.6, "hide" }, { 0.34, "cheer" }, { 0.8, "fly" } },
		cue = {
			{ -0.55, sound = "squeak", pitch = 1.5 },
			{ 0, sound = "crack", kick = 5 },
			{ 0.36, sound = "breath", word = "PHEW!", colour = WHITE },
		},
		turn = function(d)
			local fear = over(d, -0.6, -0.4) * (1 - over(d, 0.05, 0.3))
			return new(0.12 * sin(d * 70) * fear, -0.8 * fear, 0) * angles(0, 0, 0.08 * sin(d * 61) * fear)
		end,
	},
}
Smash.WAYS = WAYS

function Smash.new(flyer: any, options: any): any
	local order = {}
	for index = 1, #WAYS do
		order[index] = index
	end
	Rng.new(Rng.seed(options.seed, "smash")):Shuffle(order)
	return setmetatable({
		_flyer = flyer,
		_stage = options.stage,
		_shout = options.shout,
		_calm = options.calm == true,
		_order = order,
		_at = nil,
		_done = 0,
		_posed = 0,
		Way = nil :: string?,
	}, Smash)
end

function Smash:_cue(row: any)
	local stage = self._stage
	stage.Sound:Play(row.sound, { pitch = row.pitch or 1, volume = 0.9 })
	if row.kick then
		stage.Camera:Kick({ fov = row.kick })
	end
	if row.word and self._shout then
		self._shout(row.word, row.colour, 0.7)
	end
	local scarf = row.burst and self._flyer.Folder:FindFirstChild("Scarf")
	if scarf then
		stage.Fx:Burst(row.burst, scarf.Position, { size = 1.2, ride = scarf })
	end
end

function Smash:Step(t: number, holes: { number }, first: { [number]: boolean }?, hold: number?): CFrame?
	local way = self._now
	if not way then
		for index, at in holes do
			local new = first ~= nil and first[index] == true
			local due = if new
				then (hold or 0) > 0 and t > at - 0.8 and t < at + 0.2
				else t > at - 0.65 and t < at
			if index > (self._last or 0) and due then
				self._new = new
				self._last, self._at = index, at
				self._done, self._posed = 0, 0
				way = WAYS[self._order[(index - 1) % #WAYS + 1]]
				self._now, self.Way = way, way.name
				break
			end
		end
		if not way then
			return nil
		end
	end
	if self._new and (hold or 0) > 0 then
		self._at = t + (hold :: number)
	elseif self._new then
		self._new, self._at = false, t
	end
	local d = t - self._at
	while way.pose[self._posed + 1] and d >= way.pose[self._posed + 1][1] do
		self._posed += 1
		self._flyer:Pose(way.pose[self._posed][2])
	end
	while way.cue[self._done + 1] and d >= way.cue[self._done + 1][1] do
		self._done += 1
		self:_cue(way.cue[self._done])
	end
	if self._posed == #way.pose and self._done == #way.cue and d > 0.95 then
		self._now, self.Way = nil, nil
		return nil
	end
	return if self._calm then nil else way.turn(d)
end

return Smash
