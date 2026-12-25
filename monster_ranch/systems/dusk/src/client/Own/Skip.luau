--[[
	Skip, client: the arm that turns is his own (the figure has it: how.rope). Prints of all sizes in the ring say that anybody may jump; dust runs
	along with the arm, and whoever it catches tumbles.
]]

local Own = game:GetService("ReplicatedStorage").Systems.Dusk.Own
local Mark = require(script.Parent.Parent.Mark)
local Rule = require(Own.Skip)

local Skip = {}
Skip.__index = Skip

local C, V = CFrame.new, Vector3.new

function Skip.Names(): { string }
	return Mark.Names()
end

function Skip.new(ctx: any, ground: any): any
	local self = setmetatable({ ctx = ctx, ground = ground, marks = {}, puff = 0 }, Skip)
	for i, size in { 2, 0, 1, 2, 1 } do
		self.marks[i] = Mark.new(ctx, size, if size == 0 then 2.2 else 1)
	end
	return self
end

function Skip:_at(see: any, angle: number, far: number): Vector3
	local x, z = -see.fx, -see.fz
	local ahead, aside = math.cos(angle) * far, math.sin(angle) * far
	local wx, wz = see.x + x * ahead + z * aside, see.z + z * ahead - x * aside
	return V(wx, self.ground(wx, wz), wz)
end

function Skip:Step(dt: number, now: number, see: any, up: number)
	local on = see.wish == "skip" and see.play ~= nil and up > 0
	local angle = if on then Rule.angle(see.play, now) else 0
	for i, mark in self.marks do
		if on then
			local a = (i - 3) * 0.56
			local spot = self:_at(see, a, 122)
			-- As soon as it is near they light up: now!
			local ahead = (a - angle) % (2 * math.pi)
			mark:Place(
				C(spot + V(0, 0.2, 0)) * CFrame.Angles(0, math.atan2(see.x - spot.X, see.z - spot.Z), 0),
				dt,
				ahead < 0.7
			)
		else
			mark:Place(nil, dt)
		end
	end
	self.puff -= dt
	if on and see.mood == "wish" and now > see.play.at and self.puff <= 0 then
		self.puff = 0.16
		local at = self:_at(see, angle, 150)
		self.ctx.Stage.Fx:Burst("dust", at, { size = 2.4, ground = at.Y })
	end
	self.angle = angle
end

function Skip:Pose(how: any, see: any)
	if see.wish == "skip" and see.mood == "wish" and self.angle then
		how.rope = self.angle
		how.eyes = nil
	end
end

function Skip:Fact(fact: any, mine: boolean?)
	if not mine then
		return
	end
	local Stage = self.ctx.Stage
	if fact.what == "over" then
		Stage.Sound:Play("pop", { pitch = 1.25 })
	elseif fact.what == "tripped" then
		self.ctx:Get("Mount"):Fling(38)
		Stage.Sound:Play("bounce", { pitch = 1.2 })
		Stage.Camera:Shake(0.25)
	end
end

function Skip:Destroy()
	for _, mark in self.marks do
		mark:Destroy()
	end
end

return Skip
