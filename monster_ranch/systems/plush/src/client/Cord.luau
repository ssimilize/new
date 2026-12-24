--[[
	Cord: one cord as one sees it: a soft band from its hook, with a ring of wood at the end, a thick knot at the thick ones. Loose it swings a little; in a mouth it
	hangs through until it is taut.

	  Cord.new(ctx, row, hook: Vector3) -> cord
	  cord:Step(dt, out, mouth: Vector3?, tight)      out = 0..1 of its way; mouth = where it is held; tight = 0..1
	  cord:Snap()                                      let go: the end whips back and swings
	  cord:Wiggle()                                    it cannot keep still: take me
	  cord:End() -> Vector3                            where one takes it
	  cord:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bin = require(ReplicatedStorage.Packages.Bin)
local Config = require(ReplicatedStorage.Systems.Plush.Config)

local RED, CREAM, BLUE =
	Color3.fromRGB(222, 62, 70), Color3.fromRGB(255, 238, 208), Color3.fromRGB(76, 128, 214)

local Cord = {}
Cord.__index = Cord

local function ball(size: number, colour: Color3): Part
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CastShadow = false
	part.Material = Enum.Material.Fabric
	part.Size, part.Color = Vector3.one * size, colour
	return part
end

function Cord.new(ctx: any, row: any, hook: Vector3): any
	local bin = Bin.new()
	-- What needs somebody strong is thick: one sees it before one tries.
	local thick = 0.35 + math.sqrt(row.need) * 0.45
	local knob = bin:Add(ball(0.4, RED))
	knob.Transparency = 1
	local what, scale = "plush/cord_ring", 0.5 + thick * 0.35
	if row.need >= 3 then
		what, scale = "plush/rope_end", 0.35 + thick * 0.22
	end
	local Kit = ctx.World.Kit
	local tip = Kit:Put(what, CFrame.new(hook), { scale = scale })
	bin:Add(function()
		Kit:Drop(tip)
	end)
	local base = bin:Add(ball(0.4, RED))
	base.Transparency = 1
	base.Position, knob.Position = hook, hook - Vector3.new(0, 2, 0)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = base, knob
	-- Both look down, so that the band hangs through.
	a.CFrame, b.CFrame = CFrame.Angles(0, 0, -math.pi / 2), CFrame.Angles(0, 0, math.pi / 2)
	local band = Instance.new("Beam")
	band.Attachment0, band.Attachment1 = a, b
	band.Width0, band.Width1 = thick, thick
	band.FaceCamera = true
	band.Segments = 14
	band.Color = ColorSequence.new(if row.need < 1 then CREAM elseif row.need < 3 then BLUE else RED)
	band.LightInfluence = 1
	band.Parent = base
	base.Parent, knob.Parent = workspace, workspace
	return setmetatable({
		_ctx = ctx,
		_bin = bin,
		_band = band,
		_base = base,
		_knob = knob,
		_tip = tip,
		_turn = hook.Z % 6.28,
		_t = hook.X % 7,
		_wild = 0,
		_at = knob.Position,
		row = row,
		hook = hook,
	}, Cord)
end

function Cord:End(): Vector3
	return self._at
end

function Cord:Snap()
	self._wild = 1
end

function Cord:Wiggle()
	self._wild = math.max(self._wild, 0.35)
end

function Cord:Step(dt: number, out: number, mouth: Vector3?, tight: number)
	local row = self.row
	self._t += dt
	self._wild = math.max(0, self._wild - dt * 0.9)
	local hook = self.hook
	if row.dir then
		hook += Vector3.new(row.dir[1], 0, row.dir[2]) * row.give * out
	end
	self._base.Position = hook
	local goal
	if mouth then
		goal = mouth
	else
		local swing = 0.35 + self._wild * 3
		local fast = 1.4 + self._wild * 9
		goal = hook
			+ Vector3.new(
				math.sin(self._t * fast) * swing,
				-Config.REST * 0.55,
				math.cos(self._t * fast * 0.8) * swing
			)
	end
	-- In a mouth it is there at once, else it follows softly.
	self._at = if mouth then goal else self._at:Lerp(goal, 1 - math.exp(-dt * 14))
	self._knob.Position = self._at
	local far = (self._at - hook).Magnitude
	local slack = (1 - math.clamp(tight, 0, 1)) * math.min(far * 0.45, 9)
	self._band.CurveSize0, self._band.CurveSize1 = slack, -slack
	-- Taut it trembles.
	if tight > 0.9 then
		self._knob.Position += Vector3.new(0, math.sin(self._t * 60) * 0.08 * out, 0)
	end
	-- Loose it hangs down; pulled it points along the cord.
	local at = self._knob.Position
	if mouth and far > 1 then
		self._tip:PivotTo(CFrame.lookAt(at, hook) * CFrame.Angles(math.pi / 2, 0, 0))
	else
		local lean = math.sin(self._t * 1.4) * (0.08 + self._wild * 0.6)
		self._tip:PivotTo(CFrame.new(at) * CFrame.Angles(lean, self._turn, lean * 0.6))
	end
end

function Cord:Destroy()
	self._bin:Destroy()
end

return Cord
