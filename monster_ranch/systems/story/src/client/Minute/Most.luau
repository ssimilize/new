--[[
	Most: Baron Most on Schluck, his vacuum, as one figure. A very small man who believes that he is large.

		local most = Most.new(core, parent)        core = kernel.Core (World.Kit)
		most:Place(cframe)       the ground under him; he looks along -Z like everybody else
		most:Aim(point?)         the nozzle goes there as far as the hose reaches; nil = it lies curled in front
		most:Suck(0..1)          the hose swallows, everything trembles
		most:Fill(0..1)          the bag; it swells too far and settles
		most:Mood("calm" | "greedy" | "laugh" | "oh")
		most:Look(point?)        his head
		most:Lift(studs)         the full bag carries him: he hangs under it and swings
		most:At("mouth" | "bag" | "seat" | "leak") -> CFrame
		most:Step(dt)            every frame
		most:Destroy()
]]

local Thing = require(script.Parent.Thing)

local Most = {}
Most.__index = Most

Most.THINGS = {
	"toon/most",
	"toon/most_head",
	"toon/most_arm",
	"toon/most_vacuum",
	"toon/most_bag",
	"toon/most_nozzle",
	"toon/most_ring",
}

local BACK = CFrame.Angles(0, math.pi, 0) -- recipes look along +Z
local SEAT, NECK = CFrame.new(0, 24.4, 0.6), CFrame.new(0, 3.05, 0.05)
local ARM = { CFrame.new(-1.05, 2.45, 0.1), CFrame.new(1.05, 2.45, 0.1) }
local PIPE = CFrame.new(0, 27.2, -12)
local HOSE, OUT = Vector3.new(0, 22.4, 18.2), Vector3.new(0, 0.53, 0.85)
local REACH = 34 -- studs of hose, straight
local RINGS = 17
local FAT = { 0.92, 2.7 } -- the bag, empty and full

local rad, sin, cos, exp, clamp, max, min =
	math.rad, math.sin, math.cos, math.exp, math.clamp, math.max, math.min

local function spring(row: any, goal: number, dt: number, stiff: number, damp: number)
	row.v += ((goal - row.x) * stiff - row.v * damp) * dt
	row.x += row.v * dt
end

function Most.new(core: any, parent: Instance): any
	local Kit = core.World.Kit
	local self = setmetatable({
		time = 0,
		place = CFrame.identity,
		suck = 0,
		power = 0,
		mood = "calm",
		lift = { x = 0, v = 0 },
		up = 0,
		fill = { x = FAT[1], v = 0 },
		full = FAT[1],
		tip = nil, -- of the hose, in the frame of the vacuum
		aim = nil,
		look = nil,
		turn = Vector2.zero,
		rings = {},
	}, Most) :: any
	self.vacuum = Thing.new(Kit, "toon/most_vacuum", parent, { shadow = true })
	self.man = Thing.new(Kit, "toon/most", parent)
	self.head = Thing.new(Kit, "toon/most_head", parent)
	self.arms = { Thing.new(Kit, "toon/most_arm", parent), Thing.new(Kit, "toon/most_arm", parent) }
	self.bag = Thing.new(Kit, "toon/most_bag", parent, { shadow = true })
	self.nozzle = Thing.new(Kit, "toon/most_nozzle", parent)
	for i = 1, RINGS do
		self.rings[i] = Thing.new(Kit, "toon/most_ring", parent)
	end
	self.now = {}
	return self
end

function Most:Place(cframe: CFrame)
	self.place = cframe * BACK
end

function Most:Aim(point: Vector3?)
	self.aim = point
end

function Most:Suck(power: number)
	self.power = power
end

function Most:Fill(share: number)
	self.full = FAT[1] + (FAT[2] - FAT[1]) * share
end

function Most:Mood(mood: string)
	if mood ~= self.mood then
		self.mood, self.since = mood, self.time
	end
end

function Most:Look(point: Vector3?)
	self.look = point
end

function Most:Lift(studs: number)
	self.up = studs
end

function Most:At(name: string): CFrame
	return self.now[name] or self.place
end

-- A point and the way there of a cubic curve.
local function curve(a: Vector3, b: Vector3, c: Vector3, d: Vector3, t: number): (Vector3, Vector3)
	local u = 1 - t
	local at = a * (u * u * u) + b * (3 * u * u * t) + c * (3 * u * t * t) + d * (t * t * t)
	local way = (b - a) * (3 * u * u) + (c - b) * (6 * u * t) + (d - c) * (3 * t * t)
	return at, way
end

function Most:Step(dt: number)
	self.time += dt
	local t = self.time
	local follow = 1 - exp(-dt * 5)
	self.suck += (self.power - self.suck) * (1 - exp(-dt * 7))
	local suck = self.suck
	spring(self.lift, self.up, dt, 5, 3.4)
	spring(self.fill, self.full, dt, 90, 7)

	-- The machine: idles, trembles when it swallows, hangs crooked in the air.
	local flies = clamp(self.lift.x / 12, 0, 1)
	local shake = suck * 0.35
	local base = self.place
		* CFrame.new(
			sin(t * 47) * shake,
			self.lift.x + sin(t * 9) * 0.12 + sin(t * 61) * shake * 0.6,
			sin(t * 39) * shake
		)
		* CFrame.Angles(
			rad(9 * flies + 3 * suck + sin(t * 1.7) * 5 * flies),
			0,
			rad(sin(t * 1.3) * 7 * flies + sin(t * 53) * suck)
		)
	local puff = 1 + sin(t * 9) * 0.008 + suck * sin(t * 31) * 0.02
	self.vacuum:At(base, 1, Vector3.new(1 / puff, puff, 1 / puff))

	-- Himself.
	local laugh = if self.mood == "laugh" then 1 else 0
	local greedy = if self.mood == "greedy" then 1 else 0
	local oh = if self.mood == "oh" then 1 else 0
	local hop = laugh * math.abs(sin(t * 11)) * 0.55 + oh * max(0, 1 - (t - (self.since or 0)) * 2.5) * 2
	local seat = base
		* SEAT
		* CFrame.new(0, hop, 0)
		* CFrame.Angles(rad(greedy * 14 - laugh * 9 + sin(t * 2) * 2), 0, rad(laugh * sin(t * 5.5) * 6))
	self.man:At(seat, 1, Vector3.new(1 + laugh * sin(t * 22) * 0.03, 1 - laugh * sin(t * 22) * 0.04, 1))
	local wants = Vector2.zero
	if self.look then
		local at = (seat * NECK):PointToObjectSpace(self.look)
		wants = Vector2.new(
			clamp(math.atan2(at.X, at.Z), -1.2, 1.2),
			clamp(math.atan2(at.Y, math.sqrt(at.X * at.X + at.Z * at.Z)), -0.5, 0.75)
		)
	end
	self.turn += (wants - self.turn) * follow
	local neck = seat
		* NECK
		* CFrame.Angles(0, self.turn.X, 0)
		* CFrame.Angles(
			-self.turn.Y + rad(sin(t * 11) * 9 * laugh - 10 * laugh),
			0,
			rad(sin(t * 2.3) * 3 + laugh * sin(t * 5.5) * 8)
		)
	self.head:At(neck)
	-- One hand on the lever, the other says what he thinks.
	self.arms[2]:At(seat * ARM[2] * CFrame.Angles(rad(-78 + suck * 22 + sin(t * 40) * suck * 3), 0, rad(26)))
	local wave = if laugh > 0
		then CFrame.Angles(rad(-150 + sin(t * 11) * 16), 0, rad(-34))
		elseif greedy > 0 then CFrame.Angles(rad(-86 + sin(t * 7) * 7), 0, rad(8))
		elseif oh > 0 then CFrame.Angles(rad(-172), 0, rad(-12 + sin(t * 25) * 6))
		else CFrame.Angles(rad(-24 + sin(t * 2) * 4), 0, rad(-30))
	self.arms[1]:At(seat * ARM[1] * wave)

	-- The bag: it leans back, wobbles, and carries him when he flies.
	local fat = self.fill.x
	local fast = clamp(self.fill.v * 0.05, -0.25, 0.25)
	local pipe = base
		* PIPE
		* CFrame.Angles(rad(-30 + 26 * flies + sin(t * 2.1) * 3), 0, rad(sin(t * 1.6) * 4))
	self.bag:At(
		pipe,
		fat,
		Vector3.new(1 - fast * 0.5 + sin(t * 3.1) * 0.012, 1 + fast, 1 - fast * 0.5 - sin(t * 3.1) * 0.012)
	)

	-- The hose is a snake that knows what it wants.
	local tip
	if self.aim then
		local want = base:PointToObjectSpace(self.aim)
		local way = want - HOSE
		local far = way.Magnitude
		tip = HOSE + way.Unit * min(REACH, max(12, far - 6))
	else
		tip = Vector3.new(9 + sin(t * 1.1) * 3, 7 + sin(t * 1.9) * 1.6, 34)
	end
	tip += Vector3.new(sin(t * 2.7), cos(t * 2.1), sin(t * 1.9)) * (1.4 - suck * 0.7)
	self.tip = if self.tip then self.tip + (tip - self.tip) * follow else tip
	local heading = if self.aim
		then (base:PointToObjectSpace(self.aim) - self.tip)
		else Vector3.new(0.4, -0.25 + sin(t * 1.9) * 0.2, 1)
	self.heading = if self.heading then self.heading:Lerp(heading.Unit, follow) else heading.Unit
	local way = self.heading.Unit
	local long = (self.tip - HOSE).Magnitude
	local a, b = HOSE, HOSE + OUT * max(9, long * 0.5)
	local c, d = self.tip - way * max(7, long * 0.4), self.tip
	for i, ring in self.rings do
		local share = (i - 0.5) / RINGS
		local at, along = curve(a, b, c, d, share)
		-- What it swallows runs along it as bulges, from the mouth to the belly.
		local gulp = max(0, sin((share * 3 + t * 2.6) * math.pi * 2)) ^ 3 * suck
		ring:At(base * CFrame.lookAlong(at, along), 1 + gulp * 0.7 + 0.12 * sin(share * 9))
	end
	local mouth = base * CFrame.lookAlong(self.tip, -way)
	self.nozzle:At(
		mouth,
		1 + suck * (0.12 + sin(t * 37) * 0.05),
		Vector3.new(1 - suck * 0.06, 1 + suck * 0.18, 1)
	)

	local now = self.now
	now.mouth = CFrame.lookAlong((mouth * CFrame.new(0, 0, 11)).Position, base:VectorToWorldSpace(way))
	now.bag = pipe * CFrame.new(0, 9 * fat, 0)
	now.leak = pipe * CFrame.new(1.6 * fat, 8 * fat, 7 * fat)
	now.seat = seat
end

function Most:Destroy()
	for _, thing in { self.vacuum, self.man, self.head, self.arms[1], self.arms[2], self.bag, self.nozzle } do
		thing:Destroy()
	end
	for _, ring in self.rings do
		ring:Destroy()
	end
	table.clear(self.rings)
end

return Most
