--[[
	Lens: films a fight. It only rises, sinks and nods; it never turns to a side, never zooms by itself. Whoever jumps high takes it
	along: it looks up and steps back a little (Places.after). A hit may push it (Stage.Camera's kicks); that is gone after a quarter of
	a second. It cuts into the ring, and travels out of it.
	Reduced motion: it never travels. Another pair is a cut with a short shade, and nobody who jumps takes it along.

		Lens.new(ctx, stand) -> lens      lens:Go(mine, its, now?)      lens.at = { y, z, pitch }
		lens:From(share)                  begins so much of the way nearer, and draws back by itself
				lens:Step(dt, heads?, hurry?)     heads = the points that have to stay in the picture now; hurry = somebody grows
		lens:About(point, studs)          whose face this picture is about, and how large it is: for the guard of the camera

		lens:Destroy(seconds)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Spring = require(ReplicatedStorage.Packages.Spring)
local Places = require(ReplicatedStorage.Systems.Ring.Places)

local SPEED = 1.5 -- swings a second; without overshoot it is there after about 0.45 s
local HURRY = 3.2 -- while somebody grows: the lens is back before the body is large
local UP, DOWN = 4.5, 1.2 -- after somebody who jumps, and back again
local SHADE = 0.5 -- seconds between two shades at least: nothing flickers

local Lens = {}
Lens.__index = Lens

function Lens.new(ctx, stand)
	local self = setmetatable({
		at = Places.lens(1, 1),
		to = Places.lens(1, 1),
		rest = Places.lens(1, 1), -- where it would be if nobody jumped
		v = { y = 0, z = 0, pitch = 0 },
		near = Places.deep(1),
		share = 0,
		rises = 0,
		about = Vector3.new(0, 1, -5),
		tall = 1,
		calm = not ctx.Prefs.Motion(),
		shaded = 0, -- seconds until the next shade
		camera = ctx.Stage.Camera,
	}, Lens) :: any

	self.take = ctx.Stage.Camera:Take({
		name = "Ring",
		priority = 50,
		blend = 0,
		step = function()
			local at = self.at
			return stand:Eye(at.y, at.z, at.pitch), Places.FOV
		end,
		subject = function(): (Vector3?, number, any)
			return stand:World(self.about), self.tall, nil
		end,
		through = function(): boolean
			return true -- whatever is in the way has made room (Room)
		end,
	})
	return self
end

function Lens:About(point: Vector3, studs: number)
	self.about, self.tall = point, studs
end

function Lens:Go(mine: number, its: number, now: boolean?)
	local was = self.to
	self.to = Places.lens(mine, its)
	self.near = Places.deep(math.min(mine, its))
	if self.calm and not now and (was.y ~= self.to.y or was.pitch ~= self.to.pitch) then
		now = true
		if self.shaded <= 0 and self.camera.Soften then
			self.shaded = SHADE
			self.camera.Soften()
		end
	end
	if now then
		self.at, self.rest = self.to, table.clone(self.to)
		self.v = { y = 0, z = 0, pitch = 0 }
		self.share, self.rises = 0, 0
	end
end

function Lens:From(share: number)
	if self.calm then
		return
	end
	self.rest.z -= share * self.near
	self.at = table.clone(self.rest)
end

function Lens:Step(dt: number, heads: { Vector3 }?, hurry: boolean?)
	if self.calm then
		self.shaded -= dt
		return
	end
	local speed = if hurry then HURRY else SPEED
	for key, goal in self.to do
		self.rest[key], self.v[key] = Spring.solve(self.rest[key], self.v[key], goal, speed, 1, dt)
	end
	local much = if heads then Places.much(self.rest, heads, self.near) else 0
	self.share, self.rises =
		Spring.solve(self.share, self.rises, much, if much > self.share then UP else DOWN, 1, dt)
	self.at = Places.after(self.rest, self.share, self.near)
end

function Lens:Destroy(seconds: number?)
	self.take:Release(seconds or 0.35)
end

return Lens
