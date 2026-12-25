--[[
	Rim: a soft golden line around what one can change now: the thing under the finger or the pointer, or else the one that is
	nearest in front. One line, not twenty: it says "this one".

		local rim = Rim.new(ctx)
		rim:Show(instance | nil, strong?)      strong: a finger is on it
		rim:Step(dt)
]]

local GOLD = require(game:GetService("ReplicatedStorage").Content.Light).GOLD

local Rim = {}
Rim.__index = Rim

function Rim.new(ctx: any): any
	local line = Instance.new("Highlight")
	line.Name = "Rim"
	line.DepthMode = Enum.HighlightDepthMode.Occluded
	line.OutlineColor = GOLD
	line.FillColor = GOLD
	line.FillTransparency = 1
	line.OutlineTransparency = 1
	line.Enabled = false
	line.Parent = workspace
	ctx.Bin:Add(line)
	return setmetatable({ line = line, thing = nil, next = nil, much = 0, strong = false, clock = 0 }, Rim)
end

function Rim:Show(thing: any, strong: boolean?)
	self.next, self.strong = thing, strong == true
end

function Rim:Step(dt: number)
	self.clock += dt
	local line = self.line
	local same = self.next == self.thing
	local goal = if same and self.thing then (if self.strong then 1 else 0.62) else 0
	-- What the eye looks through is not there for a child: no golden line around nothing.
	if goal > 0 and not self.strong then
		local thing = self.thing
		local part = if thing:IsA("BasePart") then thing else thing:FindFirstChildWhichIsA("BasePart", true)
		if part and part.LocalTransparencyModifier > 0.3 then
			goal = 0
		end
	end
	self.much += math.clamp(goal - self.much, -dt * 7, dt * 5)
	if not same and self.much <= 0.02 then
		self.thing = self.next
		line.Adornee = self.thing
	end
	local on = self.much > 0.02 and self.thing ~= nil and self.thing.Parent ~= nil
	if line.Enabled ~= on then
		line.Enabled = on
	end
	if on then
		local breath = 0.08 * math.sin(self.clock * 3.2)
		line.OutlineTransparency = 1 - math.clamp(self.much + breath, 0, 1)
		line.FillTransparency = if self.strong then 0.82 else 1
	end
end

return Rim
