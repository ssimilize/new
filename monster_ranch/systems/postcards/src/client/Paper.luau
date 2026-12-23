--[[
	Paper: what lies over the picture and is in it: the edge of the card, the stamp with its postmark, and a line of greeting.
	Everything is measured in shares of the picture, so it looks the same on every screen.

		Paper.edge(UI, place)              the frame around the picture
		Paper.stamp(UI, place, fallen)     the stamp; fallen() -> 0 (up in the air) to 1 (stuck on)
		Paper.hello(UI, place)             "Hello from Toon Meadows!"
		Paper.small(UI, place)             the same edge as a small picture, for choosing
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Papers = require(ReplicatedStorage.Systems.Postcards.Papers)

local EDGE = 0.062 -- of the height of the picture

local Paper = {}

local function wobble(index: number): number
	return math.sin(index * 12.9898) * 0.5
end

-- Pieces along one side of the card. `along` = share of the way, `thick` = share across.
local function side(UI: any, world: any, paper: any, name: string, many: number, long: boolean): any
	local pieces = {}
	for index = 1, many do
		local tint = world.colours[paper.tints[(index - 1) % #paper.tints + 1]]
		local bar = paper.shape == "bar"
		local at = (index - 0.5) / many
		local size = if bar
			then (if long
				then UDim2.fromScale(1 / many + 0.002, paper.size)
				else UDim2.fromScale(paper.size, 1 / many + 0.002))
			else UDim2.fromScale(0.94 * paper.size, 0.94 * paper.size)
		pieces[index] = UI.Make("Frame", {
			Name = "Piece",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = if long then UDim2.fromScale(at, 0.5) else UDim2.fromScale(0.5, at),
			Size = size,
			BackgroundColor3 = tint,
			BorderSizePixel = 0,
			Rotation = if paper.shape == "block" then 14 * wobble(index) else 0,
			ZIndex = 2,
			Children = {
				not bar and UI.Make("UIAspectRatioConstraint", {
					AspectRatio = if paper.shape == "hole" then 0.8 else 1,
					DominantAxis = if long then Enum.DominantAxis.Height else Enum.DominantAxis.Width,
				}),
				not bar and UI.Make("UICorner", {
					CornerRadius = if paper.shape == "dot" then UDim.new(0.5, 0) else UDim.new(0.2, 0),
				}),
			},
		})
	end
	return UI.Make("Frame", {
		Name = name,
		BackgroundColor3 = world.colours[paper.paper],
		BorderSizePixel = 0,
		Children = pieces,
	})
end

function Paper.edge(UI: any, place: number): any
	local world = Worlds.List[place]
	local paper = Papers[world.id]
	local up, down =
		side(UI, world, paper, "Up", paper.many, true), side(UI, world, paper, "Down", paper.many, true)
	local many = math.floor(paper.many * 0.52)
	local left, right =
		side(UI, world, paper, "Left", many, false), side(UI, world, paper, "Right", many, false)
	up.Size, down.Size = UDim2.fromScale(1, EDGE), UDim2.fromScale(1, EDGE)
	down.AnchorPoint, down.Position = Vector2.new(0, 1), UDim2.fromScale(0, 1)
	-- The short sides are as thick as the long ones, whatever the shape of the screen.
	for _, one in { left, right } do
		one.Size = UDim2.fromScale(1, 1 - 2 * EDGE)
		one.SizeConstraint = Enum.SizeConstraint.RelativeYY
		one.Size = UDim2.fromScale(EDGE, 1 - 2 * EDGE)
	end
	left.Position = UDim2.fromScale(0, EDGE)
	right.AnchorPoint, right.Position = Vector2.new(1, 0), UDim2.fromScale(1, EDGE)
	return UI.Make("Frame", {
		Name = "Edge",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Children = {
			up,
			down,
			left,
			right,
			-- A thin line inside, so the picture ends somewhere.
			UI.Make("Frame", {
				Name = "Line",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Children = {
					UI.Make("UIPadding", {
						PaddingTop = UDim.new(EDGE, 0),
						PaddingBottom = UDim.new(EDGE, 0),
						PaddingLeft = UDim.new(EDGE * 0.56, 0),
						PaddingRight = UDim.new(EDGE * 0.56, 0),
					}),
					UI.Make("Frame", {
						Name = "Ink",
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						Children = UI.Make("UIStroke", { Thickness = 2.5, Color = world.colours.ink }),
					}),
				},
			}),
		},
	})
end

function Paper.stamp(UI: any, place: number, fallen: () -> number): any
	local world = Worlds.List[place]
	local paper = Papers[world.id]
	local teeth = {}
	for index = 0, 19 do
		-- Round the paper: 5 on the short sides, 5 on the long ones.
		local way = index % 5 / 5 + 0.1
		local x = if index < 5 then way elseif index < 10 then 1 elseif index < 15 then 1 - way else 0
		local y = if index < 5 then 0 elseif index < 10 then way elseif index < 15 then 1 else 1 - way
		teeth[index + 1] = UI.Make("Frame", {
			Name = "Tooth",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromScale(0.17, 0.17),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			BackgroundColor3 = Color3.fromRGB(255, 251, 240),
			BorderSizePixel = 0,
			Children = UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		})
	end
	local function ring(size: number): any
		return UI.Make("Frame", {
			Name = "Ring",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(size, size),
			BackgroundTransparency = 1,
			Children = {
				UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				UI.Make("UIStroke", { Thickness = 2.5, Color = world.colours.ink, Transparency = 0.25 }),
			},
		})
	end
	local waves = {}
	for index = 1, 4 do
		waves[index] = UI.Make("Frame", {
			Name = "Wave",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(0.04, 0.2 + 0.15 * index),
			Size = UDim2.new(0.75, 0, 0, 2.5),
			BackgroundColor3 = world.colours.ink,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
		})
	end
	return UI.Make("Frame", {
		Name = "Stamp",
		BackgroundTransparency = 1,
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = function()
			return UDim2.fromScale(0.895, 0.235 - 0.25 * (1 - fallen()))
		end,
		Size = function()
			local big = 1 + 1.4 * (1 - fallen())
			return UDim2.fromScale(0.21 * big, 0.25 * big)
		end,
		Rotation = function()
			return 7 - 26 * (1 - fallen())
		end,
		Visible = function()
			return fallen() > 0
		end,
		ZIndex = 4,
		Children = {
			UI.Make("Frame", {
				Name = "Back",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.fromRGB(255, 251, 240),
				BorderSizePixel = 0,
			}),
			teeth,
			UI.Make("Frame", {
				Name = "Picture",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.84, 0.86),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = 2,
				Children = {
					UI.Make("UIGradient", {
						Rotation = 90,
						Color = ColorSequence.new(world.sky.top, world.sky.horizon),
					}),
				},
			}),
			UI.Make("Frame", {
				Name = "Icon",
				BackgroundTransparency = 1,
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.72, 0.72),
				ZIndex = 3,
				Children = UI.Icon(paper.icon, { Size = UDim2.fromScale(1, 1) }),
			}),
			-- The postmark, half on the stamp.
			UI.Make("Frame", {
				Name = "Mark",
				BackgroundTransparency = 1,
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.08, 0.86),
				Size = UDim2.fromScale(0.8, 0.8),
				Rotation = -16,
				ZIndex = 5,
				Children = { ring(1), ring(0.68), waves },
			}),
		},
	})
end

function Paper.hello(UI: any, place: number): any
	local world = Worlds.List[place]
	return UI.Text({
		Name = "Hello",
		Text = function()
			return { "Hello from %s!", UI.Say(world.name) }
		end,
		Style = "title",
		On = "sky",
		Align = "left",
		Upright = Enum.TextYAlignment.Bottom,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0.055, 0.925),
		Size = UDim2.fromScale(0.6, 0.12),
		Rotation = -2,
		ZIndex = 4,
	})
end

function Paper.small(UI: any, place: number): any
	local world = Worlds.List[place]
	local paper = Papers[world.id]
	local dots = {}
	for index = 1, 5 do
		for row = 0, 1 do
			dots[#dots + 1] = UI.Make("Frame", {
				Name = "Piece",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale((index - 0.5) / 5, if row == 0 then 0.09 else 0.91),
				Size = if paper.shape == "bar"
					then UDim2.fromScale(0.13, 0.18)
					else UDim2.fromScale(0.13, 0.15),
				BackgroundColor3 = world.colours[paper.tints[(index - 1) % #paper.tints + 1]],
				BorderSizePixel = 0,
				Children = paper.shape == "dot" and UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0) })
					or nil,
			})
		end
	end
	return UI.Make("Frame", {
		Name = "Small",
		BackgroundColor3 = world.colours[paper.paper],
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Children = {
			UI.Make("UICorner", { CornerRadius = UDim.new(0, 4) }),
			UI.Make("Frame", {
				Name = "Sky",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.86, 0.64),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				Children = UI.Make("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new(world.sky.top, world.sky.horizon),
				}),
			}),
			dots,
		},
	})
end

return Paper
