--[[
	Beads: one for every jumper, on top of the screen: how many are still to come and how the taps were.
	beads:Set(index, grade, colour)   beads:Full()   beads:Destroy()
]]

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local Beads = {}
Beads.__index = Beads

local ICONS = { "star", "check", "paw" }

function Beads.new(ctx: any, count: number)
	local UI = ctx.UI
	local self = setmetatable({ rows = {} }, Beads)
	for index = 1, count do
		self.rows[index] = Live.Value(false :: any)
	end
	self.remove = UI.Hud:Add({
		id = "seesaw_beads",
		slot = "top",
		modes = { "show" },
		build = function()
			local children = {}
			for index, row in self.rows do
				local size = Live.Value(1)
				local spring = UI.Motion.spring(1, 3, 0.4, function(s)
					size(s)
				end)
				Live.Effect(function()
					if row() then
						spring:Kick(6)
					end
				end)
				children[index] = UI.Make("Frame", {
					Name = "Bead" .. index,
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(36, 36),
					LayoutOrder = index,
					Children = {
						UI.Make("UIScale", { Scale = size }),
						UI.Make("Frame", {
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromOffset(32, 32),
							BackgroundColor3 = function()
								local now = row()
								return if now then now.colour else Color3.fromRGB(27, 27, 47)
							end,
							BackgroundTransparency = function()
								return if row() then 0 else 0.55
							end,
							Children = {
								UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
								UI.Make("UIStroke", { Color = Color3.fromRGB(27, 27, 47), Thickness = 3 }),
								function()
									local now = row()
									return UI.Icon(if now then ICONS[now.grade] else "paw", {
										Size = if now then 26 else 20,
										AnchorPoint = Vector2.new(0.5, 0.5),
										Position = UDim2.fromScale(0.5, 0.5),
									})
								end,
							},
						}),
					},
				})
			end
			return UI.Make("Frame", {
				Name = "Beads",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(count * 42, 40),
				Children = {
					UI.Row({ Gap = 6, Align = "center", Children = children, Size = UDim2.fromScale(1, 1) }),
				},
			})
		end,
	})
	return self
end

function Beads:Set(index: number, grade: number, colour: Color3)
	self.rows[index]({ grade = grade, colour = colour })
end

function Beads:Full()
	for index, row in self.rows do
		local now = row()
		if now then
			row({ grade = 1, colour = Color3.fromRGB(255, 210, 63), again = index })
		end
	end
end

function Beads:Destroy()
	self.remove()
end

return Beads
