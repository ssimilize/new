--[[
	Bubble: a soap bubble that carries the player over the ranches: to the plaza, to a neighbour, home. The character
	belongs to this phone, so the server only sees somebody arrive.

		local bubble = Bubble.new(world)
		bubble:Ride(to: CFrame, done?)      where the feet will stand      bubble:Finish()   there at once
		bubble:Step(dt)
]]

local Ease = require(game:GetService("ReplicatedStorage").Packages.Ease)

local FEET = 3 -- from the middle of the character to its feet

local Bubble = {}
Bubble.__index = Bubble

function Bubble.new(world: any)
	return setmetatable({ world = world, ride = nil :: any }, Bubble)
end

function Bubble:Ride(to: CFrame, done: (() -> ())?)
	local world = self.world
	local root = world.root()
	self:Finish()
	if not root or world.busy() then
		return
	end
	local far = (to.Position - root.Position).Magnitude
	local ball = Instance.new("Part")
	ball.Name = "Bubble"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.one * 8
	ball.Material = Enum.Material.Glass
	ball.Color = Color3.fromRGB(190, 236, 255)
	ball.Transparency, ball.Reflectance = 0.55, 0.15
	ball.Anchored, ball.CanCollide, ball.CanTouch, ball.CanQuery, ball.CastShadow =
		true, false, false, false, false
	ball.CFrame = root.CFrame
	ball.Parent = world.folder
	self.ride = {
		root = root,
		ball = ball,
		was = root.Anchored,
		from = root.CFrame,
		to = to * CFrame.new(0, FEET, 0),
		t = 0,
		seconds = math.clamp(0.7 + far / 260, 0.8, 1.9),
		high = math.clamp(far * 0.2, 6, 46),
		done = done,
	}
	root.Anchored = true
	world.ctx.UI.Hud:Aside("together_bubble", true)
	world.ctx.Stage.Sound:Play("whoosh", { pitch = 1.3 })
	world.ctx.Stage.Buzz("light")
end

function Bubble:Finish()
	local ride = self.ride
	if not ride then
		return
	end
	self.ride = nil
	local Stage = self.world.ctx.Stage
	ride.ball:Destroy()
	if ride.root.Parent then
		ride.root.CFrame = ride.to
		ride.root.AssemblyLinearVelocity = Vector3.zero
		ride.root.Anchored = ride.was
	end
	self.world.ctx.UI.Hud:Aside("together_bubble", false)
	Stage.Sound:Play("pop")
	Stage.Fx:Burst("bubbles", ride.to.Position, { size = 1.6 })
	if ride.done then
		ride.done()
	end
end

function Bubble:Step(dt: number)
	local ride = self.ride
	if not ride then
		return
	end
	ride.t += dt
	local u = ride.t / ride.seconds
	if u >= 1 or not ride.root.Parent then
		self:Finish()
		return
	end
	local s = Ease.inOutSine(u)
	local at = ride.from:Lerp(ride.to, s) + Vector3.yAxis * ride.high * math.sin(math.pi * s)
	ride.root.CFrame = at
	-- It wobbles, and is a little too small for its passenger at both ends.
	local wobble = 0.35 * math.sin(ride.t * 17)
	ride.ball.Size = Vector3.one * (8 * math.min(1, 0.4 + 5 * math.min(u, 1 - u)) + wobble)
	ride.ball.CFrame = CFrame.new(at.Position)
end

return Bubble
