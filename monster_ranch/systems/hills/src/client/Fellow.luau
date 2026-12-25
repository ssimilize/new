--[[
	Fellow: something from a finished Hollow that goes after somebody: a clean cloud of Mizzle's that rains what it likes (Kit/suds: lamb1..5), a warm
	bun of Granny Bun's (Kit/covers), whoever was in an egg of Uncle Floe's (Kit/eggs: hatch1..6), a weather of Aunt Pancake's (Kit/airs), the dark himself, with his
	lamp (Kit/lamps: shade). The same words as Doodle.

		Fellow.new(ctx, kind, at, now) -> fellow     at = CFrame, front +z
		fellow:Follow(now, dt, to, ground)           to = whoever it goes after, ground(x, z) -> y
		fellow:Away()                                it is gone, softly
		Fellow.KINDS                                 kind -> { recipe, size, high, rain }: high = it floats so high; 0 = it hops
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Eggs = require(Hills.Eggs)
local Wash = require(Hills.Wash)

local Fellow = {
	KINDS = {
		bun = { recipe = "covers/bun", size = 0.8, high = 0, rain = "hearts", every = 4 },
		sun = { recipe = "airs/sun", size = 0.72, high = 8, rain = "sparkle", every = 0.8 },
		rain = { recipe = "airs/rain", size = 0.72, high = 8, rain = "splash", every = 0.7 },
		snow = { recipe = "airs/snow", size = 0.72, high = 8, rain = "snow", every = 0.8 },
		storm = { recipe = "airs/storm", size = 0.72, high = 8, rain = "sparks", every = 1.6 },
		shade = { recipe = "lamps/shade", size = 0.95, high = 0, rain = "fireflies", every = 5 },
		wind = { recipe = "airs/wind", size = 0.72, high = 8, rain = "petals", every = 1 },
	} :: { [string]: any },
}
Fellow.__index = Fellow
for _, kind in Eggs.KINDS do
	Fellow.KINDS[kind] = { recipe = "eggs/" .. kind, size = 0.9, high = 0, rain = "sparkle", every = 5 }
end
for i, row in Wash.LAMBS do
	Fellow.KINDS["lamb" .. i] =
		{ recipe = "suds/lamb" .. i, size = 0.62, high = 6.5, rain = row.rain, every = 0.9 }
end

local C, A = CFrame.new, CFrame.Angles
local sin, clamp = math.sin, math.clamp
local BACK = 6

function Fellow.new(ctx: any, kind: string, at: CFrame, now: number): any
	local row = Fellow.KINDS[kind]
	return setmetatable({
		ctx = ctx,
		row = row,
		kind = kind,
		thing = ctx.World.Kit:Put(row.recipe, at, { scale = row.size }),
		at = at.Position,
		yaw = select(2, at:ToOrientation()),
		born = now,
		pace = 0,
		next = now + 1,
	}, Fellow)
end

function Fellow:_rain(now: number, ground: number)
	if now > self.next then
		local row = self.row
		self.next = now + row.every * (1 + 0.5 * math.abs(sin(now * 7)))
		self.ctx.Stage.Fx:Burst(
			row.rain,
			self.at + Vector3.new(0, if row.high > 0 then -0.5 else 4, 0),
			{ size = 0.8, ground = ground }
		)
	end
end

function Fellow:Follow(now: number, dt: number, to: Vector3, ground: (number, number) -> number)
	local way = (to - self.at) * Vector3.new(1, 0, 1)
	local far = way.Magnitude
	if far > 140 then -- she has flown: it is there already
		self.at, far = to - Vector3.new(BACK, 0, 0), 0
	end
	local want = if far > BACK then math.min(110, (far - BACK) * 3) else 0
	self.pace += (want - self.pace) * math.min(1, dt * 5)
	if far > 0.5 then
		self.at += way.Unit * math.min(self.pace * dt, far)
		local look = math.atan2(way.X, way.Z)
		self.yaw += ((look - self.yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 6)
	end
	local low = ground(self.at.X, self.at.Z)
	local lean = clamp(self.pace / 50, 0, 1)
	local place
	if self.row.high > 0 then
		-- It floats: up to its height at once, and softly after every step of the ground.
		local high = low + self.row.high + 0.7 * sin(now * 2 + self.born)
		self.at = Vector3.new(
			self.at.X,
			math.max(self.at.Y + (high - self.at.Y) * math.min(1, dt * 5), low + 1),
			self.at.Z
		)
		place = C(self.at)
			* A(0, self.yaw, 0)
			* A(0.25 * lean, 0, 0.08 * sin(now * 3 + self.born) * (1 + lean))
	else
		self.at = Vector3.new(self.at.X, low, self.at.Z)
		local runs = clamp(self.pace / 12, 0, 1)
		place = C(self.at + Vector3.new(0, 2.2 * runs * math.abs(sin(now * 8)), 0))
			* A(0, self.yaw, 0)
			* A(0.12 * runs * sin(now * 16), 0, 0.05 * sin(now * 2.6 + self.born))
	end
	self.thing:PivotTo(place)
	self:_rain(now, low)
end

function Fellow:Away()
	if self.thing then
		self.ctx.Stage.Fx:Burst(self.row.rain, self.at, { size = 2.5, ground = self.at.Y - self.row.high })
		self.ctx.Stage.Sound:Play("poof", { at = self.at })
		self:Destroy()
	end
end

function Fellow:Destroy()
	if self.thing then
		self.ctx.World.Kit:Drop(self.thing)
		self.thing = nil
	end
end

return Fellow
