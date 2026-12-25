--[[
	Blot: what lives in his Hollow (shared/Sketch, Kit/sketch). Everything in there is paper, and without colour. Only a picture on each screen.

		Blot.new(cave) -> den        cave = client/Cave: frame, _put, lit
		den:Step(now, at)            at = where I am, in the frame of the cave
		den:Destroy()

	- Through the ink, and my paws draw. What I have run round gets up and comes with me; the one before it runs to the wall, jumps into a
	  picture, and that one has its colours from then on, also tomorrow (profile.Hills.art). Whoever is with me when I leave comes along (server: global.Hills.drawn).
	- He paints himself, and when somebody comes he turns the canvas round, quickly: a lion. Whoever stands still beside it for a while is
	  painted in.
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Sketch = require(Hills.Sketch)
local Doodle = require(script.Parent.Doodle)
local Inside = require(script.Parent.Inside)

local Blot = {}
Blot.__index = Blot

local C, A = CFrame.new, CFrame.Angles
local sin, clamp = math.sin, math.clamp
local AWAY = C(0, -400, 0)
local EASEL = Sketch.EASEL
local LINE = 90 -- so many strokes, then the oldest is dry and gone
local STROKE = 1.6
local WET, DRY = Color3.fromRGB(58, 18, 122), Color3.fromRGB(33, 24, 51)
local MOONS = { { -22, 4 }, { 20, 8 }, { 24, -20 }, { -15, -16 } }
local STILL = 3.5 -- seconds of patience

-- Where in its picture a drawing lives.
local function spot(at: CFrame, n: number): CFrame
	return at * C(if n % 2 == 0 then -9 else 9, 0.5, 3.4)
end

function Blot.new(cave: any): any
	local ctx, frame = cave.ctx, cave.frame
	local self = setmetatable({
		ctx = ctx,
		cave = cave,
		frame = frame,
		own = {},
		points = {},
		strokes = {},
		next = 1,
		ink = 0,
		walls = {},
		done = 0,
		moons = {},
		turn = math.pi,
		calm = 0,
	}, Blot)
	local art = ctx.Store:Get("profile.Hills.art") or {}
	self.done = ctx.Store:Get("profile.Hills.hung") or 0
	local function put(name: string, at: CFrame, options: any?): any
		return cave:_put("sketch/" .. name, at, options)
	end
	for _, name in { "walls", "page", "ink" } do
		put(name, C())
	end
	put("puddle", C(Sketch.PUDDLE.x, 0, Sketch.PUDDLE.z))
	put("easel", C(EASEL.x, 0, EASEL.z))
	self.canvas, self.us = put("canvas", AWAY), put("canvas_us", AWAY)
	self.arm = put("arm", AWAY)
	for n = 1, 6 do
		local at = Sketch.panel(n)
		-- What she has drawn here before lives there still.
		local lives = art["w" .. n]
		self.walls[n] = {
			at = at,
			off = put("wall" .. n, if lives then AWAY else at),
			on = put("wall" .. n .. "_on", if lives then at else AWAY),
		}
		if lives then
			local home = frame * spot(at, n)
			self.walls[n].pet = Doodle.new(ctx, lives, home, 0)
			self.walls[n].pet:Jump(-9, home)
		end
	end
	for _, row in Sketch.Crumbs do
		cave:_put(
			row[1],
			C(row[2], Sketch.height(row[2], row[3]), row[3]) * A(0, math.rad(row[4]), 0),
			{ scale = row[5] }
		)
	end
	local holder = Inside.holder(frame)
	table.insert(self.own, holder)
	for i, p in MOONS do
		local at = Vector3.new(p[1], 27 + i % 2 * 4, p[2])
		self.moons[i] = {
			thing = put("moon", C(at)),
			at = at,
			lamp = Inside.lamp(holder, frame * at, 40, Color3.fromRGB(255, 226, 170)),
		}
	end
	self.sun = Inside.beam(holder, frame * Vector3.new(3, 40, 2), 60, 118, Color3.fromRGB(255, 240, 214))
	for i = 1, LINE do
		local part = Inside.part("HollowInk", Enum.PartType.Block, Vector3.new(1, 0.12, 1), WET)
		part.Material, part.Transparency = Enum.Material.SmoothPlastic, 1
		self.strokes[i] = { part = part, since = -99 }
		table.insert(self.own, part)
	end
	return self
end

function Blot:_clear()
	self.points = {}
	for _, one in self.strokes do
		one.since = math.min(one.since, (self.now or 0) - 11) -- it dries at once
	end
end

function Blot:_rises(now: number, loop: any)
	local ctx, Stage = self.ctx, self.ctx.Stage
	local here = self.frame * C(loop.x, Sketch.height(loop.x, loop.z) + 0.1, loop.z)
	Stage.Sound:Play("page", { at = here.Position })
	Stage.Sound:Play("star", { at = here.Position })
	Stage.Fx:Burst("splash", here.Position, { size = math.min(4, loop.r * 0.6), ground = here.Y })
	local before = self.pal
	self.pal = Doodle.new(ctx, loop.kind, here, now)
	task.spawn(function()
		ctx.Net:Request("Draw", { kind = loop.kind })
	end)
	if not before then
		return
	end
	-- As the server counts it: one picture after the other, and when all are full the oldest makes room.
	local n = self.done % #self.walls + 1
	self.done += 1
	local wall, last = self.walls[n], self.done == #self.walls
	local old = wall.pet
	before:Jump(now, self.frame * spot(wall.at, n), function()
		if old then
			old:Away()
		end
		wall.off:PivotTo(AWAY)
		wall.on:PivotTo(self.frame * wall.at)
		wall.since = self.now
		local middle = (self.frame * wall.at * C(0, 14, 3)).Position
		Stage.Fx:Burst(if last then "confetti" else "paint", middle, { size = 5 })
		Stage.Sound:Note(n, { volume = 0.6 })
		if last then
			self.cave.lit = self.now
			Stage.Sound:Voice(self.cave.row.line, "happy", { kg = 6000, volume = 0.8 })
			Stage.Camera:Shake(0.12)
		end
	end)
	wall.pet = before
end

function Blot:_draw(now: number, at: Vector3)
	local Stage = self.ctx.Stage
	local down = at.Y < Sketch.height(at.X, at.Z) + 0.7
	if down and Sketch.wets(at.X, at.Z) then
		if self.ink < Sketch.INK - 20 then
			local spot = self.frame * Vector3.new(at.X, 0.3, at.Z)
			Stage.Sound:Play("splash", { at = spot, volume = 0.5 })
			Stage.Fx:Burst("splash", spot, { size = 1.6, ground = spot.Y })
		end
		self.ink = Sketch.INK
		self.points = {} -- inside the ink there is no line
		return
	elseif self.ink <= 0 or not down then
		return
	end
	local last = self.points[#self.points]
	if not last then
		self.points[1] = { at.X, at.Z }
		return
	end
	local dx, dz = at.X - last[1], at.Z - last[2]
	local far = math.sqrt(dx * dx + dz * dz)
	if far < STROKE then
		return
	elseif far > 14 then -- a leap: a new line begins
		self.points = { { at.X, at.Z } }
		return
	end
	self.ink -= far
	table.insert(self.points, { at.X, at.Z })
	if #self.points > LINE then
		table.remove(self.points, 1)
	end
	local one = self.strokes[self.next]
	self.next = self.next % LINE + 1
	local x, z = (at.X + last[1]) / 2, (at.Z + last[2]) / 2
	one.since = now
	-- The line grows thin when there is little left.
	one.part.Size = Vector3.new(0.35 + 0.95 * math.min(1, self.ink / 60), 0.12, far + 0.5)
	one.part.CFrame = self.frame * C(x, Sketch.height(x, z) + 0.1, z) * A(0, math.atan2(dx, dz), 0)
	one.part.Color, one.part.Transparency = WET, 0
	local loop = Sketch.loop(self.points)
	if loop then
		self:_rises(now, loop)
		self:_clear()
	end
end

function Blot:_paints(now: number, dt: number, at: Vector3)
	local Stage = self.ctx.Stage
	local far = math.sqrt((at.X - EASEL.x) ^ 2 + (at.Z - EASEL.z) ^ 2)
	local quick = if self.was then (at - self.was).Magnitude / math.max(dt, 1e-3) else 0
	self.was = at
	local near = far < (if self.near then 27 else 21)
	if near ~= self.near then
		if self.near ~= nil then
			Stage.Sound:Play("whoosh", { at = (self.frame * C(EASEL.x, 16, EASEL.z)).Position, volume = 0.5 })
		end
		self.near, self.calm, self.friends = near, 0, false
	end
	if near and not self.friends then
		self.calm = if quick < 1.5 then self.calm + dt else 0
		if self.calm > STILL then
			self.friends, self.cave.lit = true, now
			local spot = (self.frame * C(EASEL.x, 18, EASEL.z + 3)).Position
			Stage.Sound:Play("star", { at = spot })
			Stage.Sound:Voice(self.cave.row.line, "happy", { kg = 30, at = spot })
			Stage.Fx:Burst("hearts", spot, { size = 3 })
		end
	end
	-- Round it goes, a little too far.
	local want = if near and not self.friends then 0 else math.pi
	self.spin = ((self.spin or 0) + (want - self.turn) * dt * 190) * math.exp(-dt * 13)
	self.turn += self.spin * dt
	local place = self.frame * C(EASEL.x, 16, EASEL.z + 1.6) * A(-0.1, 0, 0)
	self.canvas:PivotTo(if self.friends then AWAY else place * A(0, self.turn, 0))
	self.us:PivotTo(if self.friends then place * A(0, self.turn - math.pi, 0) else AWAY)
	-- The arm paints as long as nobody looks; caught, it holds quite still and trembles.
	local busy = not near or self.friends
	local dab = if busy then sin(now * 5) * 0.12 else 0.35 + 0.01 * sin(now * 40)
	self.arm:PivotTo(
		self.frame
			* C(EASEL.x + 9, 5 + (if busy then 0.9 * sin(now * 1.7) else 2), EASEL.z - 4)
			* A(0, -0.35 - dab, 0)
			* A(0, 0, if busy then 0.08 * sin(now * 2.3) else -0.15)
	)
end

function Blot:Step(now: number, at: Vector3)
	local dt = clamp(now - (self.now or now), 0, 0.1)
	self.now = now
	self:_draw(now, at)
	self:_paints(now, dt, at)
	for _, one in self.strokes do
		local s = now - one.since
		if s < 16 then
			one.part.Color = WET:Lerp(DRY, clamp(s / 3, 0, 1))
			one.part.Transparency = clamp((s - 11) / 4, 0, 1)
		end
	end
	if self.pal then
		self.pal:Follow(now, dt, self.frame * at, function(x, z)
			local p = self.frame:PointToObjectSpace(Vector3.new(x, 0, z))
			return self.frame.Y + Sketch.height(p.X, p.Z)
		end)
	end
	for _, wall in self.walls do
		if wall.pet then
			wall.pet:Step(now)
		end
		local s = now - (wall.since or -9)
		if s < 1.5 then -- so glad to have colours
			wall.on:PivotTo(self.frame * wall.at * A(0, 0, 0.05 * math.exp(-s * 3) * sin(s * 22)))
		end
	end
	for i, moon in self.moons do
		moon.thing:PivotTo(
			self.frame * C(moon.at) * A(0, 0.5 * sin(now * 0.4 + i), 0.08 * sin(now * 0.9 + i * 2))
		)
		moon.lamp.Brightness = 0.75 + 0.1 * sin(now * 1.3 + i) + 0.08 * math.min(6, self.done)
	end
	self.sun.Brightness = 3 + 0.35 * math.min(6, self.done)
end

function Blot:Destroy()
	if self.pal then
		self.pal:Destroy()
	end
	for _, wall in self.walls do
		if wall.pet then
			wall.pet:Destroy()
		end
	end
	for _, part in self.own do
		part:Destroy()
	end
	table.clear(self.own)
	table.clear(self.walls)
	self.pal = nil
end

return Blot
