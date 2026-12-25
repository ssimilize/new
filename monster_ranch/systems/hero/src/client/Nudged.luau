--[[
	Nudged: she has stood there for a while, and her monster pushes her to see whether she is still there (Mount's Beside, "asks").
	The moment it touches her she stumbles, swings back to it, laughs and pats it (Packages/Wear/Fond.nudged). Everybody sees it.

		local nudged = Nudged.new(ctx)
		nudged:Step(walker, user, dt)      every frame, for each walker
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Wear = require(ReplicatedStorage.Packages.Wear)

local Nudged = {}
Nudged.__index = Nudged

local PUSH = 0.33 -- seconds into "shove" of a body whose pace is 1: there it touches (Critters/Stunts)
local FAR = 160 -- studs from the lens: further away nobody sees it

function Nudged.new(ctx: any): any
	return setmetatable({ ctx = ctx, of = setmetatable({}, { __mode = "k" }) }, Nudged)
end

function Nudged:Step(walker: any, user: number, dt: number)
	local Mount = self.ctx:Get("Mount")
	local critter = not walker:Riding() and Mount and Mount.Body and Mount:Body(user)
	local pushes = critter and critter.body and critter:Doing() == "shove"
	local left = self.of[walker]
	if not pushes then
		self.of[walker] = nil
		return
	elseif left == nil then
		left = PUSH / math.max(critter.pace or 1, 0.1)
	elseif left < 0 then
		return -- this one she has had
	end
	left -= dt
	self.of[walker] = left
	if left >= 0 then
		return
	end
	local hero = walker.Hero
	local camera = workspace.CurrentCamera
	local feet = hero:Feet()
	if
		walker.Doing ~= "stand"
		or walker:Shows()
		or not hero:Ready()
		or camera and (camera.CFrame.Position - feet.Position).Magnitude > FAR
	then
		return
	end
	local aside = feet:PointToObjectSpace(critter.place.Position).X
	walker:Pose(Wear.Poses.Fond.nudged(math.clamp((critter.form or 1) - 1, 0, 3), aside < 0))
end

return Nudged
