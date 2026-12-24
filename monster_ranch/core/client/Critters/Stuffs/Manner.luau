--[[
	Manner: how each stuff moves. The moves are the workshop's, the same for all; what the body is made of decides what it does with
	them: how it springs, how far the upper half stays behind, whether it stands on the ground at all.

		Manner.new(critter, stuff) -> manner         when she puts that body on (Critter, _behave)
		manner:Pose(dt)                              before every pose
		manner:Squash(amount)                        for Critter:Squash: landings, knocks
		manner:Step(power)                           a foot came down
		manner:Poke(way, power)                      a finger; way in world space, away from it
		manner.sway, manner.lift                     how far what is one height up leans; how high she hangs over her feet
		manner.every                                 seconds between two pictures of a stuff that is animated by hand (clay, film)

	A row:   spring  { swings a second, damping, how much }     the squash of the whole body; damping 1 and more: it creeps back
	         sway    { swings a second, damping, how much, how far at most }     the upper half on a spring of its own
	         step    how much of a step goes into the squash     pace  her own time: 0.7 = long, slow strides
	         beat    pictures a second     float, moon, flicker  what only one of them does
]]

local Spring = require(game:GetService("ReplicatedStorage").Packages.Spring)

local Manner = {}
Manner.__index = Manner

local v3 = Vector3.new
local abs, clamp, exp, floor, max, noise, sin, cos, pi =
	math.abs, math.clamp, math.exp, math.floor, math.max, math.noise, math.sin, math.cos, math.pi
local ZERO = Vector3.zero

type Row = {
	spring: { number },
	sway: { number }?,
	step: number?,
	pace: number?,
	beat: number?,
	float: boolean?,
	moon: boolean?,
	flicker: boolean?,
}

Manner.Of = {
	-- A drawing: everything is a little too much, and over quickly.
	ink = { spring = { 3.6, 0.2, 1.45 }, step = 0.05 },
	-- Rings after every step.
	jelly = { spring = { 4.6, 0.09, 1.2 }, sway = { 3.4, 0.11, 1, 0.2 }, step = 0.1 },
	-- Stays as it was pressed and creeps back; twelve pictures a second, as with any figure one moves by hand.
	clay = { spring = { 0.75, 1.15, 1.25 }, beat = 12 },
	-- Heavy and soft: it sags, and the head comes last.
	plush = { spring = { 2.1, 0.5, 1.1 }, sway = { 1.7, 0.42, 1, 0.16 }, step = 0.06 },
	-- Full of air: hardly squashes, hangs above the ground and leans away from where it goes.
	foil = { spring = { 6, 0.4, 0.35 }, sway = { 0.8, 0.3, 1.1, 0.3 }, pace = 0.9, float = true },
	-- Thick and wet: flows after itself.
	paint = { spring = { 1.9, 0.62, 1.15 }, sway = { 1.3, 0.8, 0.5, 0.1 }, step = 0.05 },
	-- An old film: twelve pictures a second, and now and then one is missing.
	film = { spring = { 3.6, 0.22, 1.4 }, beat = 12, flicker = true },
	-- The hair arrives after the cat.
	fluff = { spring = { 2.6, 0.5, 0.8 }, sway = { 1.15, 0.75, 1, 0.2 }, step = 0.03 },
	-- Weighs a sixth.
	moon = { spring = { 1.5, 0.3, 0.9 }, sway = { 0.9, 0.5, 0.5, 0.12 }, pace = 0.68, moon = true },
} :: { [string]: Row }

function Manner.new(critter: any, stuff: string)
	local row = Manner.Of[stuff]
	return setmetatable({
		critter = critter,
		row = row,
		stuff = stuff,
		template = nil, -- her body when it was made here; Critter says so
		pace = row.pace or 1,
		every = row.beat and 1 / row.beat,
		sway = ZERO,
		swayV = ZERO,
		lift = 0,
		side = 1,
		t = critter.id * 1.7 % 10,
		frame = 1,
		hold = 0,
	}, Manner)
end

function Manner:Squash(amount: number)
	local critter, spring = self.critter, self.row.spring
	amount *= spring[3]
	if spring[2] >= 1 then
		critter.squashX = clamp(critter.squashX - amount * 1.35, -0.7, 0.7)
	else
		critter.squashV -= amount * spring[1] * critter.pace * pi * 3.9
	end
end

function Manner:Step(power: number)
	local much = self.row.step
	if much then
		self:Squash(much * power)
	end
	local sway = self.row.sway
	if sway and much then
		self.side = -self.side
		self.swayV += v3(self.side * much * power * sway[1] * 2, 0, 0)
	end
end

function Manner:Poke(way: Vector3, power: number)
	self:Squash(0.16 * power)
	local sway = self.row.sway
	if sway then
		local own = self.critter.place:VectorToObjectSpace(v3(way.X, 0, way.Z))
		self.swayV += own * (power * sway[4] * sway[1] * 9)
	end
end

function Manner:Pose(dt: number)
	local critter, row = self.critter, self.row
	local pace = critter.pace
	self.t += dt
	local spring = row.spring
	critter.squashX, critter.squashV =
		Spring.solve(critter.squashX, critter.squashV, 0, spring[1] * pace, spring[2], dt)

	local at = critter.place.Position
	local was = self.was or at
	self.was = at
	local sway = row.sway
	if sway then
		-- What is up there has a weight of its own: it stays where it was, and a spring brings it after.
		local gone = (at - was) / max(critter.height, 0.1)
		if critter.settle or gone:Dot(gone) > 1 then
			self.sway, self.swayV = ZERO, ZERO
		else
			local x = self.sway - critter.place:VectorToObjectSpace(v3(gone.X, 0, gone.Z)) * sway[3]
			x, self.swayV = Spring.solve(x, self.swayV, ZERO, sway[1] * pace, sway[2], dt)
			local far = x.Magnitude
			if far > sway[4] then
				x *= sway[4] / far
				self.swayV *= 0.8
			end
			self.sway = x
		end
	end
	local gait = critter.gait or 0
	local calm = critter:Doing() == "sleep"
	if row.float then
		local up = if calm then 0.012 else 0.055 + 0.03 * sin(self.t * 1.5)
		self.lift += (up - self.lift) * (1 - exp(-dt * 2.5))
		if not calm then
			self.sway += v3(0.012 * sin(self.t * 0.9), 0, 0.009 * cos(self.t * 1.13)) * dt * 6
		end
	elseif row.moon then
		-- Every step is a small jump.
		self.lift = gait * 0.13 * abs(sin(pi * 2 * (critter.body.phase or 0)))
	elseif row.flicker then
		self:_film()
	end
end

-- Another picture of the same film with every drawing; the strip does not run quite straight.
function Manner:_film()
	local frames = self.template and self.template.frames
	local beat = floor(self.t * 12)
	if beat == self.beat then
		return
	end
	self.beat = beat
	self.lift = 0.006 * noise(beat * 0.73, 3.1, 0)
	if noise(beat * 0.37, 9.2, 1) > 0.42 then
		self.lift += 0.035 -- here somebody glued it
	end
	if frames and #frames > 1 and self.critter.level == "full" then
		local frame = beat % #frames + 1
		if frame ~= self.frame then
			self.frame = frame
			for _, one in self.critter.puppet.parts do
				if one.name ~= "volt" then
					one.part.TextureContent = frames[frame]
				end
			end
		end
	end
end

return Manner
