--[[
	Fish: the bubbles of the goldfish in the jar of the axolotl, and the ride up in one (shared/Lift).

		local fish = Fish.new(ctx)
		fish:Step(at, beat, dt)                        every frame near the lagoon
		fish:Under(x, z, top) -> y, recipe | nil       what lies there inside; nil: I am not in there
		fish:Rides() -> boolean                        the bubble has me: nobody else throws me now
		fish:Tap() -> boolean                          a press: the bubble bursts; false: there was none around me
		fish:Clear()
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Beat = require(Shared.Beat)
local Lift = require(Shared.Lift)
local Place = require(Shared.Place)
local Jar = require(script.Parent.Jar)

local Fish = {}
Fish.__index = Fish

local PINK, GOLD = Color3.fromRGB(255, 170, 220), Color3.fromRGB(255, 222, 110)
local MADE = 19 -- jelly/gum: so large is half of it
local MOUTH = Vector3.new(-17, 28, 0)

function Fish.new(ctx: any): any
	local self = setmetatable({ ctx = ctx, ride = nil, said = -math.huge }, Fish)
	self.jar = Jar.new(ctx, Place.AXOLOTL, {
		id = "jelly_fish",
		within = function()
			return nil, nil
		end,
		wall = function(x: number, z: number)
			return x, z
		end,
		free = function(): boolean
			return self.ride ~= nil
		end,
		went = function() end,
	})
	return self
end

function Fish:Under(x: number, z: number, top: number): (number?, string?)
	return self.jar:Under(x, z, top)
end

function Fish:Rides(): boolean
	return self.ride ~= nil
end

function Fish:In(): boolean
	return self.jar.inside
end

-- Where the head ends, over the plate.
function Fish:_top(frame: CFrame): number
	local solids = self.ctx:Get("Mount"):Solids()
	local y = solids and solids:Floor(frame.X, frame.Z, math.huge, 2)
	return if y and y - frame.Y > Lift.HIGH then y - frame.Y else 146
end

function Fish:_build(frame: CFrame)
	local Kit = self.ctx.World.Kit
	self.door = Jar.door(Kit, frame)
end

-- One bubble; it is put up again when its size has changed enough to be seen.
function Fish:_draw(at: Vector3, size: number)
	local Kit = self.ctx.World.Kit
	local scale = math.floor(size * Lift.R / MADE * 100 + 0.5) / 100
	if scale < 0.02 then
		self:_burst(false)
		return
	end
	if self.scale ~= scale then
		if self.bubble then
			Kit:Drop(self.bubble)
		end
		self.scale = scale
		self.bubble = Kit:Put("jelly/gum", CFrame.new(at), { scale = scale, shadow = false, colour = PINK })
	end
	self.bubble:PivotTo(CFrame.new(at - Vector3.new(0, MADE * scale, 0) + Vector3.new(0, Lift.R * size, 0)))
	self.seen = at
end

function Fish:_burst(loud: boolean)
	if self.bubble then
		self.ctx.World.Kit:Drop(self.bubble)
		if loud then
			self.ctx.Stage.Sound:Play("pop", { at = self.seen, pitch = 0.8 })
			self.ctx.Stage.Fx:Burst("bubbles", self.seen + Vector3.new(0, 3, 0), { size = 4, colour = PINK })
		end
		self.bubble, self.scale = nil, nil
	end
end

function Fish:_arrive(frame: CFrame)
	local Stage = self.ctx.Stage
	self.ride = nil
	self:_burst(true)
	Stage.Sound:Play("ready", { volume = 0.6 })
	Stage.Fx:Burst("ring", frame * Vector3.new(0, self.top, 0), { size = 5, colour = GOLD })
	task.spawn(function()
		self.ctx.Net:Request("Look")
	end)
end

function Fish:Tap(): boolean
	if not self.ride then
		return false
	end
	self.ride = nil
	self:_burst(true)
	return true
end

function Fish:Step(at: Vector3, beat: number, dt: number)
	local mine, far = self.jar:Step(at)
	if not mine and not self.ride then
		self:Clear()
		return
	end
	local frame = self.jar:Frame() :: CFrame
	if not self.door then
		self:_build(frame)
	end
	local Mount, Stage = self.ctx:Get("Mount"), self.ctx.Stage
	local ride = self.ride
	if ride then
		if Mount:Size() > 0 or Mount:Busy() then
			self:Tap()
			return
		end
		local u = Lift.share(ride.began, beat)
		if u >= 1 or beat < ride.began then
			self:_arrive(frame)
			return
		end
		-- where she is to be at the end of this frame
		local x, y, z = Lift.path(Lift.share(ride.began, beat + dt * Beat.PER_SECOND), self.top)
		local to = frame * Vector3.new(x, y, z)
		self:_draw(at - Vector3.new(0, Lift.R - 1, 0), 1 + 0.03 * math.sin(beat * math.pi))
		if (to - at).Magnitude > 24 then -- something has held her back: it lets her go
			self:Tap()
			return
		elseif dt > 0 then
			local seen = Mount:Seen(self.ctx.Player.UserId)
			local v = if seen then seen.velocity else Vector3.zero
			local want = (to - at) / dt
			Mount:Fling(
				math.clamp(want.Y, -80, 80),
				math.clamp(want.X, -80, 80) - v.X,
				math.clamp(want.Z, -80, 80) - v.Z
			)
		end
		if Beat.passed(ride.was, beat, 2) then
			Stage.Sound:Note(1 + math.floor(u * 9))
		end
		ride.was = beat
		return
	end
	local size, waits = Lift.bubble(beat)
	local spot = frame * Vector3.new(Lift.SPOT.x, Jar.FLOOR, Lift.SPOT.z)
	if size > 0 then
		self:_draw(spot, size)
	else
		self:_burst(far < 90)
	end
	if beat // Lift.EVERY ~= self.said // Lift.EVERY then
		self.said = beat
		if far < 90 then
			local mouth = frame * MOUTH
			Stage.Fx:Burst("bubbles", mouth, { size = 2, colour = PINK })
			Stage.Sound:Play("squeak", { at = mouth, pitch = 0.45, volume = 0.5 })
		end
	end
	if waits and mine and self.jar.inside and Lift.inside(mine.X, mine.Y, mine.Z) then
		self.top = self:_top(frame)
		self.ride = { began = beat, was = beat }
		Stage.Buzz("light")
		Stage.Sound:Play("pop", { at = spot, pitch = 1.6, volume = 0.5 })
	end
end

function Fish:Clear()
	self.ride = nil
	self:_burst(false)
	if self.door then
		self.ctx.World.Kit:Drop(self.door)
		self.door = nil
	end
	self.jar:Leave()
end

return Fish
