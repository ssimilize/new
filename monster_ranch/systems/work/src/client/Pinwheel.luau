--[[
	Pinwheel: the kitten's work at the mill, worn at the shoulder while one hangs on the line. It stands still, and turns by itself when
	something is near that one would ride past: the nearer, the quicker, and it looks where it is. Once that is found it has flown away.

		local pinwheel = Pinwheel.new(ctx)      pinwheel:Step(dt)      pinwheel:Destroy()
		Pinwheel.pace(far) -> turns a second    Pinwheel.nearest(at, open) -> { x, z } | nil, far
]]
local Pinwheel = {}
Pinwheel.__index = Pinwheel

local REACH = 120 -- studs
local HERE = 14 -- nearer one sees it oneself
local LOOK = 0.4 -- seconds
local SIZE = 0.62
local AT = CFrame.new(1.05, 0.9, 0.35) -- in the frame of the rider

function Pinwheel.pace(far: number): number
	if far > REACH then
		return 0
	end
	return 0.4 + 2.6 * (1 - math.max(0, far - HERE) / (REACH - HERE)) ^ 1.5
end

-- open = global.Tasks.open: what rests just now is no secret.
function Pinwheel.nearest(at: Vector3, open: { [string]: any }): (any, number)
	local best, far = nil, math.huge
	for _, state in open do
		local away = math.sqrt((state.x - at.X) ^ 2 + (state.z - at.Z) ^ 2)
		if not state.till and away < far then
			best, far = state, away
		end
	end
	return best, far
end

function Pinwheel.new(ctx: any): any
	return setmetatable({ ctx = ctx, look = 0, angle = 0, speed = 0, goal = 0 }, Pinwheel)
end

function Pinwheel:_off()
	if self.stick then
		self.ctx.World.Kit:Drop(self.stick)
		self.ctx.World.Kit:Drop(self.top)
		self.stick, self.top = nil, nil
	end
end

function Pinwheel:Step(dt: number)
	local body = self.ctx.Player.Character
	local root = body and body.PrimaryPart
	self.look -= dt
	if self.look <= 0 then
		self.look = LOOK
		local has = (self.ctx.Store:Get("profile.Work.line.pinwheel") or 0) > 0
		if not has or not root then
			self:_off()
			return
		elseif not self.stick then
			local Kit = self.ctx.World.Kit
			self.stick = Kit:Put("toon/made_pinwheel", root.CFrame, { scale = SIZE, shadow = false })
			self.top = Kit:Put("toon/made_pinwheel_top", root.CFrame, { scale = SIZE, shadow = false })
		end
		local spot, far = nil, math.huge
		if not self.ctx.Store:Get("session.Tasks.now") then
			spot, far = Pinwheel.nearest(root.Position, self.ctx.Store:Get("global.Tasks.open") or {})
		end
		self.goal = Pinwheel.pace(far)
		self.to = if self.goal > 0 and spot then Vector3.new(spot.x, 0, spot.z) else nil
	end
	if not self.stick or not root then
		return
	end
	self.speed += (self.goal - self.speed) * math.min(1, dt * 1.6) -- it takes a breath to start, and one to stop
	self.angle = (self.angle + self.speed * dt * 2 * math.pi) % (2 * math.pi)
	local at = (root.CFrame * AT).Position
	local ahead = if self.to
		then (self.to - at) * Vector3.new(1, 0, 1)
		else root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if ahead.Magnitude < 0.1 then
		ahead = Vector3.new(0, 0, 1)
	end
	local want = CFrame.lookAt(Vector3.zero, -ahead.Unit) -- its front is +z
	self.way = if self.way then self.way:Lerp(want, math.min(1, dt * 4)) else want
	local stand = self.way + at
	self.stick:PivotTo(stand)
	self.top:PivotTo(stand * CFrame.new(0, 2 * SIZE, 0.2 * SIZE) * CFrame.Angles(0, 0, self.angle))
end

function Pinwheel:Destroy()
	self:_off()
end

return Pinwheel
