--[[
	Slider: the slider of the zip that runs along with it, and the mouse on it (shared/Slider). The one of the land stands still and is out of
	sight meanwhile.

	  Slider.new(ctx) -> slider
	  slider:Step(dt, out, held)      out = how far the zip is open, held = somebody has its cord
	  slider:Destroy()                the one of the land is back; the next Step begins anew
]]

local Systems = game:GetService("ReplicatedStorage").Systems
local Config = require(Systems.Plush.Config)
local Rules = require(Systems.Plush.Slider)
local Swap = require(script.Parent.Swap)

local SCALE, TALL = 0.67, 34 -- as in the rows of the land; how high he is then
local STANDS = 8 -- the middle of the metal over the quilt
local WEST = CFrame.Angles(0, -math.pi / 2, 0) -- he looks where he pulls
local AWAY = 220 -- further off nobody sees him lean

local Slider = {}
Slider.__index = Slider

function Slider.new(ctx: any): any
	return setmetatable({ ctx = ctx, t = 0, what = "tries" }, Slider)
end

function Slider:Step(dt: number, out: number, held: boolean)
	local ctx = self.ctx
	local Land, zip = ctx:Get("Land"), Config.ById.zip
	if not self.thing then
		self.own = Swap.new(ctx, "plush/slider")
		self.thing = ctx.World.Kit:Put("plush/slider", CFrame.new(), { scale = SCALE })
		self.out, self.speed = out, 0
	end
	self.own:Set(true)
	-- The server tells the way of the zip a few times a second.
	local was = self.out
	self.out += (out - was) * math.min(1, dt * 8)
	self.speed += ((self.out - was) / math.max(dt, 1e-3) - self.speed) * math.min(1, dt * 6)
	local what = Rules.what(self.out, self.speed, held)
	self.t += dt
	local x, z = Config.at(zip.x + zip.dir[1] * zip.give * self.out, zip.z)
	local at = Vector3.new(x, Land:Floor(x, z) + STANDS, z)
	local near = (workspace.CurrentCamera.CFrame.Position - at).Magnitude < AWAY
	if what ~= self.what then
		self.what, self.t = what, 0
		if near and what == "proud" then
			ctx.Stage.Fx:Burst("stars", at + Vector3.new(0, TALL * 0.8, 0), { size = 2 })
			ctx.Stage.Sound:Play("squeak", { at = at, pitch = 1.5 })
		elseif near and what == "pulls" then
			ctx.Stage.Sound:Play("squeak", { at = at, pitch = 1.1 })
		end
	end
	if not near and self.still == at then
		return
	end
	self.still = at
	local pose = Rules.pose(what, self.t)
	-- Leaning is around his feet, and away from what he pulls: he hangs in it.
	self.thing:PivotTo(
		CFrame.new(at + Vector3.new(zip.dir[1] * pose.along * TALL, pose.up * TALL, 0))
			* WEST
			* CFrame.Angles(pose.lean * 0.6, 0, 0)
	)
end

function Slider:Destroy()
	if self.thing then
		self.ctx.World.Kit:Drop(self.thing)
		self.own:Destroy()
		self.thing, self.own, self.still = nil, nil, nil
	end
end

return Slider
