--[[
	Lamps: little night lamps around the heap on my ranch: how deep my friends got in the dream of the week. The deeper, the taller the stalk; on it
	sits a round light with a face and a number. My own stands in the middle, if I have one.

	  Lamps.new(ctx) -> lamps
	  lamps:Show({ { user, depth } }, at)      three at most and mine, on the ground around `at`
	  lamps:Step(dt)                           they grow out of the grass, one after the other
	  lamps:Clear()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

local V, CF = Vector3.new, CFrame.new
local FACE = "rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"
local FAR = 9 -- studs from her
local LOW, EACH, MOST = 2.5, 0.3, 9 -- studs: the stalk, for each floor so much more, never more than that
local GLOWS = { 0xFFD98A, 0xBFE8FF, 0xFFC2DC, 0xD5C4FF }

local Lamps = {}
Lamps.__index = Lamps

function Lamps.new(ctx: any): any
	return setmetatable({ ctx = ctx, list = {}, t = 0 }, Lamps)
end

local function part(shape: any, colour: number, material: any): any
	local it: any = Instance.new("Part")
	it.Shape = shape
	it.Anchored, it.CanCollide, it.CanTouch, it.CanQuery, it.CastShadow = true, false, false, false, false
	it.Material = material
	it.Color = Color3.fromRGB(colour // 65536, colour // 256 % 256, colour % 256)
	it.Size = V(0.1, 0.1, 0.1)
	it.Parent = workspace
	return it
end

function Lamps:_tag(ball: any, user: number, depth: number): () -> ()
	local UI = self.ctx.UI
	local _, stop = Live.Scope(function()
		return UI.Bubble({
			At = ball,
			Up = 1.6,
			Kind = "paper",
			Size = Vector2.new(74, 38),
			Children = {
				UI.Make("ImageLabel", {
					Name = "Face",
					Image = string.format(FACE, user),
					BackgroundColor3 = Color3.fromRGB(255, 241, 214),
					Position = UDim2.fromOffset(5, 5),
					Size = UDim2.fromOffset(28, 28),
					Children = { UI.Make("UICorner", { CornerRadius = UDim.new(1, 0) }) },
				}),
				UI.Text({
					Text = tostring(depth),
					Raw = true,
					Style = "body",
					On = "paper",
					Position = UDim2.fromOffset(36, 4),
					Size = UDim2.fromOffset(32, 30),
				}),
			},
		})
	end)
	return stop
end

function Lamps:Show(rows: { any }, at: Vector3)
	self:Clear()
	local Land = self.ctx:Get("Land")
	self.t = 0
	for index, row in rows do
		-- Beside and behind her, never in front, where the way out is.
		local turn = math.rad(-60 + 120 * (if #rows > 1 then (index - 1) / (#rows - 1) else 0.5))
		local x, z = at.X + math.sin(turn) * FAR, at.Z - math.cos(turn) * FAR
		local ball = part(Enum.PartType.Ball, GLOWS[(index - 1) % #GLOWS + 1], Enum.Material.Neon)
		table.insert(self.list, {
			at = V(x, if Land then Land:Floor(x, z) else at.Y, z),
			tall = math.min(MOST, LOW + EACH * row.depth),
			ball = ball,
			stalk = part(Enum.PartType.Cylinder, 0x7A5CA8, Enum.Material.SmoothPlastic),
			stop = self:_tag(ball, row.user, row.depth),
		})
	end
end

function Lamps:Step(dt: number)
	if #self.list == 0 then
		return
	end
	self.t += dt
	for index, one in self.list do
		local k = math.clamp((self.t - index * 0.15) / 0.5, 0, 1)
		k = 1 - (1 - k) ^ 3
		local tall = math.max(0.1, one.tall * k)
		local glow = 1.7 + 0.1 * math.sin(self.t * 2 + index)
		one.stalk.Size = V(tall, 0.3, 0.3)
		one.stalk.CFrame = CF(one.at + V(0, tall / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		one.ball.Size = V(1, 1, 1) * math.max(0.1, glow * k)
		one.ball.CFrame = CF(one.at + V(0, tall + 0.7 * k, 0))
	end
end

function Lamps:Clear()
	for _, one in self.list do
		one.stop()
		one.ball:Destroy()
		one.stalk:Destroy()
	end
	self.list = {}
end

return Lamps
