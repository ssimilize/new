--[[
	Drawing: the picture as it comes into the sky. Stars fly out of the burst to their corners, one note each, then a thread
	of light runs from star to star, then she opens her eyes and winks.

		local drawing = Drawing.new(ctx, at, line, colour)    at = Night.at of her place, in the world
		drawing:Step(dt)      drawing.done: from here on the picture of the kit may stand there instead
		drawing:Finish()      all of it at once        drawing:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Glow = require(ReplicatedStorage.Packages.Craft.Glow)
local Night = require(ReplicatedStorage.Systems.Starbirth.Night)

local Drawing = {}
Drawing.__index = Drawing

Drawing.STARS = 1.5 -- seconds until the last star stands
Drawing.THREAD = 1.5 -- until the thread is closed
Drawing.EYES = 0.9
local FLY = 0.8 -- one star's way
local STAR, THREAD, EYE =
	Color3.fromRGB(255, 244, 210), Color3.fromRGB(156, 194, 255), Color3.fromRGB(255, 226, 130)

local function part(self: any, shape: Enum.PartType, colour: Color3): Part
	local one = Instance.new("Part")
	one.Anchored, one.CanCollide, one.CanQuery, one.CanTouch, one.CastShadow =
		true, false, false, false, false
	one.Shape, one.Material, one.Color = shape, Enum.Material.Neon, Glow.colour(colour, true)
	one.Size = Vector3.one * 0.1
	one.Parent = self.folder
	return one
end

function Drawing.new(ctx: any, at: CFrame, line: string, colour: Color3): any
	local folder = Instance.new("Folder")
	folder.Name = "Drawing"
	folder.Parent = workspace
	local self: any = setmetatable({
		ctx = ctx,
		at = at,
		folder = folder,
		time = 0,
		stars = {},
		threads = {},
		eyes = {},
		done = false,
	}, Drawing)
	local whole = 0
	for _, stroke in Night.points(line) do
		for index, point in stroke do
			if point[3] == 1 then
				table.insert(
					self.stars,
					{ x = point[1], y = point[2], part = part(self, Enum.PartType.Ball, STAR) }
				)
			end
			local to = stroke[index % #stroke + 1]
			local way = Vector2.new(to[1] - point[1], to[2] - point[2])
			table.insert(self.threads, {
				from = Vector2.new(point[1], point[2]),
				way = way,
				start = whole,
				long = way.Magnitude,
			})
			whole += way.Magnitude
		end
	end
	self.whole = whole
	for index, star in self.stars do
		star.start = (index - 1) / math.max(1, #self.stars - 1) * (Drawing.STARS - FLY)
		star.bend = Vector2.new(-star.y, star.x) * (if index % 2 == 0 then 0.5 else -0.5)
		star.part.Color = Glow.colour(colour:Lerp(STAR, 0.4), true)
	end
	local x, y = Night.eyes(line)
	for side = -1, 1, 2 do
		table.insert(self.eyes, { x = x + side * 2.1, y = y, side = side })
	end
	return self
end

function Drawing:_star(star: any, t: number)
	local u = math.clamp((t - star.start) / FLY, 0, 1)
	if star.landed then
		-- Rings after like a bell, then burns quietly.
		local since = t - star.start - FLY
		local size = 2.2 + 2.4 * math.exp(-since * 4) + 0.25 * math.sin(t * 5 + star.x)
		star.part.Size = Vector3.one * size
		return
	end
	local out = Ease.outCubic(u)
	local x = star.x * out + star.bend.X * Ease.bell(u) * 0.6
	local y = star.y * out + star.bend.Y * Ease.bell(u) * 0.6
	star.part.Size = Vector3.one * (0.4 + 1.8 * math.min(1, u * 3))
	star.part.CFrame = self.at * CFrame.new(x, y, 0.4 + 14 * Ease.bell(u))
	if u >= 1 then
		star.landed = true
		star.part.Color = Glow.colour(STAR, true)
		self.count = (self.count or 0) + 1
		self.ctx.Stage.Sound:Note(self.count)
		if self.count % 4 == 0 then
			self.ctx.Stage.Buzz("light")
		end
	end
end

function Drawing:_thread(u: number)
	local reached = u * self.whole
	for index = self.drawn or 1, #self.threads do
		local thread = self.threads[index]
		if thread.start >= reached then
			break
		end
		local share = math.min(1, (reached - thread.start) / math.max(0.01, thread.long))
		if not thread.part then
			thread.part = part(self, Enum.PartType.Block, THREAD)
		end
		local middle = thread.from + thread.way * share / 2
		thread.part.Size = Vector3.new(thread.long * share + 0.3, 0.62, 0.5)
		thread.part.CFrame = self.at
			* CFrame.new(middle.X, middle.Y, 0)
			* CFrame.Angles(0, 0, math.atan2(thread.way.Y, thread.way.X))
		if share >= 1 then
			self.drawn = index + 1
		end
	end
end

function Drawing:_look(t: number)
	for _, eye in self.eyes do
		if not eye.part then
			eye.part = part(self, Enum.PartType.Ball, EYE)
			self.ctx.Stage.Sound:Play("plink", { volume = 0.8, pitch = 1.2 + 0.2 * eye.side })
		end
		-- They pop open; at 0.45 the right one winks.
		local open = if t < 0.18 then t / 0.18 * 1.25 else 1 + 0.25 * math.exp(-(t - 0.18) * 14)
		if eye.side == 1 then
			open *= 1 - Ease.bell(math.clamp((t - 0.45) / 0.3, 0, 1)) * 0.9
		end
		eye.part.Size = Vector3.new(2.7, math.max(0.3, 3.2 * open), 1)
		eye.part.CFrame = self.at * CFrame.new(eye.x, eye.y, 0.3)
	end
end

function Drawing:Step(dt: number)
	if self.done then
		return
	end
	self.time += dt
	local t = self.time
	for _, star in self.stars do
		if t > star.start then
			self:_star(star, t)
		end
	end
	if t > Drawing.STARS then
		self:_thread(math.min(1, (t - Drawing.STARS) / Drawing.THREAD))
	end
	local eyes = t - Drawing.STARS - Drawing.THREAD
	if eyes > 0 then
		self:_look(eyes)
		self.done = eyes >= Drawing.EYES
	end
end

function Drawing:Finish()
	self.done = true
end

function Drawing:Destroy()
	self.done = true
	self.folder:Destroy()
end

return Drawing
