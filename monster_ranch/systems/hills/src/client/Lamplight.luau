--[[
	Lamplight: what lives in his Hollow (shared/Lamps, Kit/lamps): all he has collected against the dark. Only a picture on each screen.

		Lamplight.new(cave) -> den       cave = client/Cave: frame, _put, lit
		den:Step(now, at)                at = where I am, in the frame of the cave
		den:Destroy()

	- Nine night lights, one from each land, are out. Whoever comes close lights them, each with the next note; ten of the ninety small ones on the
	  shelves go on with each.
	- After the ninth a cord comes down from the ceiling, with a star on it. He would never pull it. It puts out everything.
	- Then there are stars, and in them a duck, a whale and a kitten. And two eyes under the bed; they come closer, and light a night light of
	  their own: the dark was afraid as well. He goes along with her, also outside (server: global.Hills.drawn).
	- From then on the cord is only a cord: on, and off.
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Lamps = require(Hills.Lamps)
local Fellow = require(script.Parent.Fellow)
local Inside = require(script.Parent.Inside)

local Lamplight = {}
Lamplight.__index = Lamplight

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -400, 0)
local sin, clamp, abs = math.sin, math.clamp, math.abs
local CORD, BED, MANY = Lamps.CORD, Lamps.BED, #Lamps.List
local PEEK, COMES, LIGHTS = 1.8, 4, 6.4 -- seconds in the dark: eyes under the bed, they come out, they have a lamp
local STEP = { 1, 1.122, 1.26, 1.498, 1.682, 2, 2.245, 2.52, 3 } -- five notes, up and up
local TONE = {
	Color3.fromRGB(255, 120, 95),
	Color3.fromRGB(255, 214, 110),
	Color3.fromRGB(255, 140, 210),
	Color3.fromRGB(255, 190, 90),
	Color3.fromRGB(255, 240, 200),
	Color3.fromRGB(255, 220, 160),
	Color3.fromRGB(120, 215, 255),
	Color3.fromRGB(225, 205, 255),
	Color3.fromRGB(140, 230, 255),
}

function Lamplight.new(cave: any): any
	local ctx, frame = cave.ctx, cave.frame
	local self = setmetatable({
		ctx = ctx,
		cave = cave,
		frame = frame,
		own = {},
		lamps = {},
		lit = 0,
		all = 0, -- how bright everything is: 0 when the cord has been pulled
		small = 0,
		drop = 1, -- 1 = the cord is still up under the ceiling
		free = true, -- she has let go of it
	}, Lamplight)
	local function put(name: string, at: CFrame, options: any?): any
		return cave:_put("lamps/" .. name, at, options)
	end
	put("walls", C())
	put("floor", C())
	self.hundred, self.stars = { thing = put("hundred", C()) }, { thing = put("stars", C()) }
	self.cord, self.eyes = put("cord", AWAY), put("eyes", AWAY)
	local holder = Inside.holder(frame)
	table.insert(self.own, holder)
	for i, row in Lamps.List do
		local at = C(row.x, 0, row.z) * A(0, math.rad(row.turn), 0)
		self.lamps[i] = {
			row = row,
			at = at,
			thing = put(row.land, at),
			level = 0,
			lamp = Inside.lamp(holder, (frame * at * C(0, row.lamp, 3)).Position, 30, TONE[i]),
		}
	end
	for _, row in Lamps.Crumbs do
		cave:_put(row[1], C(row[2], 0, row[3]) * A(0, math.rad(row[4]), 0), { scale = row[5] })
	end
	self.air = Inside.lamp(holder, frame * Vector3.new(0, 24, 0), 80, Color3.fromRGB(150, 130, 255))
	self.warm = Inside.beam(holder, frame * Vector3.new(0, 38, 4), 66, 150, Color3.fromRGB(255, 214, 160))
	self.his = Inside.lamp(holder, frame * Vector3.new(0, 3, BED.z), 26, Color3.fromRGB(255, 214, 110))
	return self
end

function Lamplight:_at(p: Vector3): Vector3
	return (self.frame * C(p)).Position
end

function Lamplight:_lamps(now: number, dt: number, at: Vector3)
	local Stage = self.ctx.Stage
	for i, one in self.lamps do
		local row = one.row
		local far = math.sqrt((at.X - row.x) ^ 2 + (at.Z - row.z) ^ 2)
		if not one.on and far < Lamps.REACH and at.Y < 12 then
			one.on = now
			self.lit += 1
			local top = self:_at(Vector3.new(row.x, row.lamp + 2, row.z))
			Stage.Sound:Play("light", { at = top })
			Stage.Sound:Play("bell", { at = top, pitch = 0.7 * STEP[self.lit] })
			Stage.Fx:Burst("sparkle", top, { size = 2 })
			if self.lit == MANY then
				self.cave.lit, self.comes = now, now + 1.2
				Stage.Sound:Play("cheer", { at = top })
				Stage.Fx:Burst("fireflies", self:_at(Vector3.new(0, 18, 0)), { size = 6 })
			end
		end
		local want = 0
		if one.on then
			-- An old bulb: twice, and then for good.
			local s = now - one.on
			want = if s < 0.12 or s > 0.3 then 1 else 0.2
			want *= 0.93 + 0.07 * sin(now * 2.3 + i * 2)
		elseif far < 17 then
			want = if sin(now * 13 + i) > 0.55 then 0.28 else 0 -- it would like to
		end
		want *= self.all
		one.level += (want - one.level) * math.min(1, dt * 16)
		one.lamp.Brightness = 2.2 * one.level
		Inside.shine(one, one.level)
		local s = if one.on then now - one.on else 9
		local hop = if s < 1.4 then 2 * math.exp(-s * 3) * abs(sin(s * 9)) else 0
		local lean = if self.dark then 0 else 0.03 * sin(now * 1.6 + i * 1.7)
		one.thing:PivotTo(self.frame * one.at * C(0, hop, 0) * A(0, 0, lean))
	end
end

function Lamplight:_pulls(now: number, at: Vector3)
	local Stage = self.ctx.Stage
	local far = math.sqrt((at.X - CORD.x) ^ 2 + (at.Z - CORD.z) ^ 2)
	if far > CORD.r + 3 then
		self.free = true
	elseif self.drop < 0.05 and self.free and far < CORD.r and not (self.dark and not self.met) then
		self.free, self.pulled = false, now
		local star = self:_at(Vector3.new(CORD.x, CORD.y, CORD.z))
		Stage.Sound:Play("clunk", { at = star })
		if self.dark then
			self.dark, self.cave.lit = nil, now
			Stage.Sound:Play("light", { at = star })
			Stage.Fx:Burst("stars", star, { size = 2.5 })
		else
			self.dark = now
			Stage.Sound:Voice(self.cave.row.line, "surprised", { kg = 3000 })
		end
	end
end

-- The one time that matters: she stands in the dark, and it looks back.
function Lamplight:_meets(now: number, at: Vector3)
	local Stage = self.ctx.Stage
	if self.met or not self.dark then
		return
	end
	local s = now - self.dark
	local under = Vector3.new(BED.x, 2, BED.z + BED.r - 1.5)
	if s < PEEK then
		return
	elseif not self.peeked then
		self.peeked = true
		Stage.Sound:Play("squeak", { at = self:_at(under), pitch = 0.5 })
	end
	-- As far as she lets him; he stops four steps before her.
	local way = (at - under) * Vector3.new(1, 0, 1)
	local far = way.Magnitude
	local to = if far > 7 then under + way.Unit * (far - 7) else under
	local u = clamp((s - COMES) / (LIGHTS - COMES - 0.4), 0, 1)
	local p = under:Lerp(Vector3.new(to.X, 3.4, to.Z), u)
		+ Vector3.new(0, 0.5 * abs(sin(s * 9)) * (if u < 1 then u else 0), 0)
	local yaw = math.atan2(at.X - p.X, at.Z - p.Z)
	if s < LIGHTS then
		local shut = s % 1.7 < 0.13 or s < PEEK + 0.1
		self.eyes:PivotTo(if shut then self.frame * AWAY else self.frame * C(p) * A(0, yaw, 0.1 * sin(s * 2)))
		if u > 0 and now > (self.steps or 0) then
			self.steps = now + 0.35
			Stage.Sound:Play("tap", { at = self:_at(p), volume = 0.5 })
		end
		return
	end
	-- Click.
	self.met, self.cave.lit = now, now
	self.eyes:PivotTo(self.frame * AWAY)
	local spot = Vector3.new(p.X, 0, p.Z)
	self.pal = Fellow.new(self.ctx, "shade", self.frame * C(spot) * A(0, yaw, 0), now)
	Stage.Sound:Play("light", { at = self:_at(p) })
	Stage.Sound:Play("heart", { at = self:_at(p) })
	Stage.Fx:Burst("hearts", self:_at(p + Vector3.new(0, 3, 0)), { size = 2 })
	Stage.Fx:Burst("fireflies", self:_at(p), { size = 3 })
	local ctx = self.ctx
	task.spawn(function()
		ctx.Net:Request("Draw", { kind = "shade" })
	end)
end

function Lamplight:Step(now: number, at: Vector3)
	local dt = clamp(now - (self.now or now), 0, 0.1)
	self.now = now
	local Stage = self.ctx.Stage
	self:_pulls(now, at)
	self.all += ((if self.dark then 0 else 1) - self.all) * math.min(1, dt * 20)
	self:_lamps(now, dt, at)
	self:_meets(now, at)
	-- The small ones: a tenth with each large one, so the room gets warmer and warmer.
	local share = self.lit / MANY
	self.small += (share - self.small) * math.min(1, dt * 2)
	Inside.shine(self.hundred, self.small * self.all)
	-- Stars that glow by themselves; one sees them as soon as nothing else does.
	Inside.shine(self.stars, 1 - 0.75 * self.all)
	self.air.Brightness = 0.35 + 0.9 * self.small * self.all
	self.warm.Brightness = 0.6 * self.all + 2.2 * self.small * self.all
	if self.comes and now > self.comes then
		if self.drop == 1 then
			Stage.Sound:Play("whoosh", { at = self:_at(Vector3.new(0, 20, 0)) })
		end
		self.drop = math.max(0, self.drop - dt * 0.9)
		if self.drop == 0 and not self.rang then
			self.rang = now
			Stage.Sound:Play("bell", { at = self:_at(Vector3.new(0, CORD.y, 0)), pitch = 1.6 })
		end
	end
	if self.comes then
		local s = now - (self.pulled or -9)
		local tug = -1.8 * math.exp(-s * 4) * abs(math.cos(s * 7))
		local swing = 0.03 * sin(now * 1.3) + (if s < 3 then 0.12 * math.exp(-s) * sin(s * 6) else 0)
		local hop = if self.pulled then 0 else 0.5 * abs(sin(now * 3)) -- here, here
		self.cord:PivotTo(
			self.frame
				* C(CORD.x, CORD.y + 40 + 36 * self.drop ^ 2 + tug + hop, CORD.z)
				* A(swing, 0, swing * 0.7)
				* C(0, -40, 0)
				* A(0, 0.6 * sin(now * 0.8), 0)
		)
	end
	if self.pal then
		local ground = self.frame.Y
		self.pal:Follow(now, dt, self.frame * at, function()
			return ground
		end)
		self.his.Parent.WorldPosition = self.pal.at + Vector3.new(0, 4, 0)
		self.his.Brightness = 1.6 + 0.15 * sin(now * 9)
	end
end

function Lamplight:Destroy()
	if self.pal then
		self.pal:Destroy()
		self.pal = nil
	end
	for _, part in self.own do
		part:Destroy()
	end
	table.clear(self.own)
	table.clear(self.lamps)
end

return Lamplight
