--[[
	Street: what the biggest underpants of the world do to the street below them, and what comes back when they are off (lands/toon.md 5).
	In their shadow it is evening at noon, the deeper in the more, and seven sunflowers hang their heads. Off comes the cloth: the sun is back, and one after the other
	lifts her head, once around the street, each with her note. From then on they look after whoever walks by, and sleep at night.

		local street = Street.new(ctx, parent)
		street:Step(dt, { roof, film, eye, from })      roof = the cloth hangs over the street now; film = no light of its own;
		                                                eye = the camera, from = where the player stands (nil: nowhere)
		street:Up() -> 0..7                             so many heads are up: for the specs
		street:Destroy()
]]

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Thing = require(script.Parent.Minute.Thing)

local WASHING = Config.WASHING
local SEEN = 420 -- studs from the street in which they stand there
local PIECES, LONG = 4, 5 -- of a stalk, and how long each is
local EACH, RISES, BOWS = 0.36, 0.9, 1.3 -- seconds from one to the next; to lift a head; to let it hang
local NEAR = 46 -- studs in which she looks after somebody
-- The shadow of the cloth: half as wide as this, thrown from so high over the street; so many studs in from its rim it is all there, and in
-- so many seconds. No further away than FAR, however low the sun stands.
local CLOTH = { x = 74, z = 46, high = 78, deep = 25, seconds = 1.2, far = 120 }

-- Where they stand, once around the street from the seam of the east: x, z, size.
local PLACES = {
	{ -286, -275, 0.86 },
	{ -348, -258, 0.98 },
	{ -365, -271, 0.8 },
	{ -374, -305, 0.92 },
	{ -347, -340, 0.8 },
	{ -306, -338, 1 },
	{ -293, -317, 0.84 },
}
local NOTES = { 0, 2, 4, 7, 9, 12, 16 } -- half tones over the first bell
-- How far each piece of the stalk leans forward, and the head on top of it, in degrees: awake, and with her head hanging.
local AWAKE, HANGS = { 1, -3, -4, -2, -10 }, { 4, 14, 32, 38, -6 }

-- What lies in it, and half of that at the most: the sun on the hills behind it stays as it is, and so does the sky. (Until the first play in
-- Studio the whole picture turned to night with one step.)
local MOST = 0.5
local DUSK = {
	exposure = -0.5,
	contrast = 0.1,
	tint = Color3.fromRGB(206, 190, 255),
	shade = Color3.fromRGB(112, 98, 168),
}

local V, rad, sin, clamp = Vector3.new, math.rad, math.sin, math.clamp

local Street = {}
Street.__index = Street

function Street.new(ctx: any, parent: Instance): any
	local Land = ctx:Get("Land")
	local middle = V(WASHING.x, 0, WASHING.z)
	local self =
		setmetatable({ ctx = ctx, parent = parent, time = 0, flowers = {}, since = 0 }, Street) :: any
	for i, place in PLACES do
		local at = V(place[1], Land:Height(place[1], place[2]), place[2])
		local way = middle - at
		self.flowers[i] = {
			foot = CFrame.lookAt(at, at - V(way.X, 0, way.Z)), -- fronts are +z: she looks into the street
			at = at,
			size = place[3],
			up = 1, -- 1 = her head is up, 0 = it hangs
			turn = 0,
		}
	end
	return self
end

-- A little too far, and back.
local function spring(x: number): number
	return 1 + 2.7 * (x - 1) ^ 3 + 1.7 * (x - 1) ^ 2
end

function Street:_build()
	local Kit = self.ctx.World.Kit
	for _, one in self.flowers do
		one.stalk = {}
		for n = 1, PIECES do
			one.stalk[n] = Thing.new(Kit, "toon/street_stalk", self.parent, { shadow = true })
		end
		one.leaves = Thing.new(Kit, "toon/street_leaves", self.parent, { shadow = true })
		one.glad = Thing.new(Kit, "toon/street_bloom", self.parent, { shadow = true })
		one.sad = Thing.new(Kit, "toon/street_sad", self.parent, { shadow = true })
	end
	self.built = true
end

function Street:_clear()
	for _, one in self.flowers do
		if one.stalk then
			for _, piece in one.stalk do
				piece:Destroy()
			end
			for _, name in { "leaves", "glad", "sad" } do
				one[name]:Destroy()
				one[name] = nil
			end
			one.stalk = nil
		end
	end
	self.built = false
end

-- How deep in the shadow of the cloth a place is: 0 at its rim, 1 from `deep` studs in. The sun stands where the engine has it, so it is the
-- same shadow that lies on the grass.
function Street.Shade(at: Vector3, floor: number, sun: Vector3): number
	local up = CLOTH.high - (at.Y - floor)
	if up <= 0 or sun.Y <= 0.05 then
		return 0
	end
	local way = V(sun.X, 0, sun.Z) * (up / sun.Y)
	if way.Magnitude > CLOTH.far then
		way = way.Unit * CLOTH.far
	end
	local x, z = (at.X + way.X - WASHING.x) / CLOTH.x, (at.Z + way.Z - WASHING.z) / CLOTH.z
	return clamp((1 - math.sqrt(x * x + z * z)) * CLOTH.z / CLOTH.deep, 0, 1)
end

-- It is evening for whoever stands in that shadow, not for who sees it from the road. At night it is dark anyway.
function Street:_dusk(roof: boolean, eye: Vector3, from: Vector3?)
	local share = 0
	if roof then
		local Land = self.ctx:Get("Land")
		if not Land.Dark or Land:Dark() < 0.4 then
			local at = if from then (eye + from) / 2 else eye
			share = MOST * Street.Shade(at, self.flowers[1].at.Y, Lighting:GetSunDirection())
		end
	end
	if share > 0 then
		self.dusk = self.dusk or self.ctx.Stage.Light:Push("pants", DUSK, CLOTH.seconds)
		self.dusk:To(share, CLOTH.seconds)
	elseif self.dusk then
		self.dusk:Release(0.7)
		self.dusk = nil
	end
end

function Street:_flower(i: number, dt: number, roof: boolean, sleeps: boolean, from: Vector3?)
	local one, Stage = self.flowers[i], self.ctx.Stage
	local late = if self.woken then (i - 1) * EACH else 0
	if roof then
		one.up = math.max(0, one.up - dt / BOWS)
	elseif one.up < 1 and self.since >= late then
		if one.up == 0 and self.woken then
			Stage.Sound:Play("bell", { at = one.at, pitch = 2 ^ (NOTES[i] / 12), volume = 0.8 })
			Stage.Fx:Burst("petals", one.at + V(0, 15 * one.size, 0), { size = 3 })
		end
		one.up = math.min(1, one.up + dt / RISES)
	end
	local up = if roof then one.up else spring(one.up)
	one.nap = (one.nap or 0) + clamp((if sleeps then 1 else 0) - (one.nap or 0), -dt / 2, dt / 2)
	up *= 1 - 0.7 * one.nap

	-- Awake, she looks after whoever is close; else up to the sun.
	local aim = 0
	if from and one.up == 1 and not sleeps then
		local to = one.foot:PointToObjectSpace(from)
		if to.X * to.X + to.Z * to.Z < NEAR * NEAR then
			aim = clamp(math.atan2(to.X, to.Z), -1.1, 1.1)
		end
	end
	one.turn += (aim - one.turn) * math.min(1, dt * 3)

	local sway = sin(self.time * 1.1 + i * 1.7)
	local at, size = one.foot, one.size
	for n = 1, PIECES do
		local lean = HANGS[n] + (AWAKE[n] - HANGS[n]) * up
		at *= CFrame.Angles(rad(lean), one.turn * 0.12, rad(1.4 * sway))
		one.stalk[n]:At(at, size)
		if n == 2 then
			-- The leaves hang, too, and clap once when she comes up.
			local clap = if one.up > 0 and one.up < 1 then sin(one.up * 18) * 0.12 else 0
			one.leaves:At(at, size, V(1, 0.45 + 0.55 * math.min(1, up) + clap, 1))
		end
		at *= CFrame.new(0, LONG * size, 0)
	end
	local lean = HANGS[5] + (AWAKE[5] - HANGS[5]) * up
	at *= CFrame.Angles(0, one.turn * 0.6, 0) * CFrame.Angles(rad(lean), 0, rad(3 * sway))
	local glad = up > 0.45
	if one.shows ~= glad then
		one.shows = glad
		one.glad:Show(glad)
		one.sad:Show(not glad)
	end
	(if glad then one.glad else one.sad):At(at, size)
end

function Street:Up(): number
	local n = 0
	for _, one in self.flowers do
		n += if one.up == 1 then 1 else 0
	end
	return n
end

type Now = { roof: boolean, film: boolean?, eye: Vector3, from: Vector3? }

function Street:Step(dt: number, now: Now)
	self.time += dt
	local far = now.eye - V(WASHING.x, now.eye.Y, WASHING.z)
	local near = far.Magnitude < SEEN
	if near ~= (self.built == true) then
		if near then
			self:_build()
			for _, one in self.flowers do -- whoever comes later finds it as it is
				one.up, one.shows = if now.roof then 0 else 1, nil
			end
			self.roof, self.woken = now.roof, false
		else
			self:_clear()
		end
	end
	if self.roof ~= now.roof then
		self.roof, self.since, self.woken = now.roof, 0, not now.roof
	end
	self.since += dt
	self:_dusk(now.roof and near and not now.film, now.eye, now.from)
	if not near then
		return
	end
	local Land = self.ctx:Get("Land")
	local sleeps = not now.film and Land.Dark ~= nil and Land:Dark() > 0.6
	for i in self.flowers do
		self:_flower(i, dt, now.roof, sleeps, now.from)
	end
end

function Street:Destroy()
	self:_clear()
	if self.dusk then
		self.dusk:Release(0.3)
		self.dusk = nil
	end
end

return Street
