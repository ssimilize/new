--[[
	Ball: the ball of light with a cold, with everything that moves on it: ears that fold back, a flame, a face for ordinary times and one
	for the moment before it sneezes. It squashes and springs by itself.
		local ball = Ball.new(ctx)
		ball:Step(dt, cframe of its foot, scale, { ah = 0..1, sniff = seconds between two sniffles | nil, near = with sound })
		ball:Squash(0.4)      ball:Hide()      ball:Destroy()
]]
local Thing = require(script.Parent.Thing)

local Ball = {}
Ball.__index = Ball

function Ball.new(ctx: any): any
	return setmetatable({
		ctx = ctx,
		calm = Thing.new(ctx, "plays/ball"),
		ah = Thing.new(ctx, "plays/ball_ah"),
		ears = { [-1] = Thing.new(ctx, "plays/ear"), [1] = Thing.new(ctx, "plays/ear") },
		flame = Thing.new(ctx, "plays/flame"),
		flat = 0, -- a spring
		speed = 0,
		clock = 0,
		back = 0,
		sniffs = 1,
	}, Ball)
end

function Ball:Squash(amount: number)
	self.speed += amount * 14
end

function Ball:Step(dt: number, at: CFrame, scale: number, look: any)
	self.clock += dt
	dt = math.min(dt, 0.05)
	self.speed += (-self.flat * 190 - self.speed * 11) * dt
	self.flat = math.clamp(self.flat + self.speed * dt, -0.4, 0.45)
	local ah = look.ah or 0
	self.back += (ah - self.back) * math.min(dt * 14, 1)
	if look.sniff and ah < 0.1 then
		self.sniffs -= dt
		if self.sniffs <= 0 then
			self.sniffs = look.sniff
			self:Squash(-0.35)
			if look.near then
				self.ctx.Stage.Sound:Play("sniff", { at = at.Position, pitch = 1.1, volume = 0.7 })
			end
		end
	end
	-- "Aaah": it draws itself up and back, and trembles
	local shiver = self.back * 0.05 * math.sin(self.clock * 52)
	local tall = 1 - self.flat + self.back * 0.12
	local body = at * CFrame.Angles(self.back * 0.42, shiver, shiver * 0.6)
	local size = scale * (1 + self.back * 0.12)
	if self.back > 0.35 then
		self.calm:Hide()
		self.ah:Put(body, size)
	else
		self.ah:Hide()
		self.calm:Put(body, size)
	end
	local top = 1.6 * size
	for side, ear in self.ears do
		local flap = math.sin(self.clock * 5.3 + side) * 0.05 + self.flat * 0.9
		ear:Put(
			body
				* CFrame.new(side * 0.48 * size, top, -0.05 * size)
				* CFrame.Angles(self.back * 1.5 + flap, 0, -side * (0.36 + self.back * 0.4 + self.flat * 0.8)),
			size * tall
		)
	end
	self.flame:Put(
		body
			* CFrame.new(0, 1.8 * size, 0)
			* CFrame.Angles(self.back * 0.8, self.clock * 1.4, 0.1 * math.sin(self.clock * 7)),
		size * (0.75 + 0.1 * math.sin(self.clock * 9) + self.back * 0.6)
	)
	self.top = body * CFrame.new(0, 2 * size, 0)
end

function Ball:Hide()
	self.calm:Hide()
	self.ah:Hide()
	self.flame:Hide()
	for _, ear in self.ears do
		ear:Hide()
	end
end

function Ball:Destroy()
	self.calm:Destroy()
	self.ah:Destroy()
	self.flame:Destroy()
	for _, ear in self.ears do
		ear:Destroy()
	end
end

return Ball
