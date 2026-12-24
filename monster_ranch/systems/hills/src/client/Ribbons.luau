--# selene: allow(mixed_table)
--[[
	Ribbons: whoever pulls holds a ribbon of golden light, from his monster to the Hill. Twenty of them are twenty beams.

		Ribbons.new(folder) -> ribbons
		ribbons:Step(from = { [user] = Vector3 }, to: Vector3, size 0..3, now, back)     back = the Big flows home into it
		ribbons:Destroy()
]]

local Light = require(game:GetService("ReplicatedStorage").Content.Light)

local Ribbons = {}
Ribbons.__index = Ribbons

local GOLD, HEART = Light.GOLD, Light.HOT
local WIDE = { [0] = 0.5, 0.9, 1.8, 3.4 }

function Ribbons.new(parent: any): any
	local anchor = Instance.new("Part")
	anchor.Name = "HillRibbons"
	anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = true, false, false, false
	anchor.Transparency, anchor.Size = 1, Vector3.one
	anchor.CFrame = CFrame.new()
	anchor.Parent = parent
	return setmetatable({ anchor = anchor, list = {} :: { [any]: any } }, Ribbons)
end

function Ribbons:_tie(user: any): any
	local one =
		{ a = Instance.new("Attachment"), b = Instance.new("Attachment"), beam = Instance.new("Beam") }
	one.a.Parent, one.b.Parent = self.anchor, self.anchor
	local beam = one.beam
	beam.Attachment0, beam.Attachment1 = one.a, one.b
	beam.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, HEART),
		ColorSequenceKeypoint.new(0.3, GOLD),
		ColorSequenceKeypoint.new(1, GOLD),
	})
	beam.LightEmission, beam.LightInfluence = 0.6, 0
	beam.FaceCamera = true
	beam.Segments = 16
	beam.Transparency = NumberSequence.new(0.1)
	beam.Parent = self.anchor
	self.list[user] = one
	return one
end

function Ribbons:Step(from: { [any]: Vector3 }, to: Vector3, size: number, now: number, back: boolean?)
	for user, one in self.list do
		if not from[user] then
			one.a:Destroy()
			one.b:Destroy()
			one.beam:Destroy()
			self.list[user] = nil
		end
	end
	for user, at in from do
		local one = self.list[user] or self:_tie(user)
		local n = (tonumber(user) or 1) % 17
		-- It hangs, tightens, and trembles: a hand on a ribbon.
		local tight = 0.5 + 0.5 * math.sin(now * 5 + n)
		local far = (to - at).Magnitude
		one.a.WorldCFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
		one.b.WorldCFrame = CFrame.new(to) * CFrame.Angles(0, 0, math.pi / 2)
		one.beam.CurveSize0 = far * (0.24 - 0.18 * tight)
		one.beam.CurveSize1 = -far * (0.1 - 0.08 * tight)
		local wide = math.clamp(far * 0.012, 0.35, WIDE[size])
		one.beam.Width0 = wide * (if back then 1.5 else 0.7)
		one.beam.Width1 = wide * (if back then 0.7 else 1.5)
	end
end

function Ribbons:Destroy()
	self.list = {}
	self.anchor:Destroy()
end

return Ribbons
