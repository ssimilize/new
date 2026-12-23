-- Strip: a row of pets that scrolls sideways. Options: Items (Live list of lines), Cell (pixels), Build(line), and what a
-- frame takes (Position, Size, ...).
local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local GAP, EDGE = 5, 6

return function(UI: any, props: any): any
	local cell = props.Cell
	return UI.Make("ScrollingFrame", {
		Name = props.Name or "Strip",
		Position = props.Position,
		Size = props.Size,
		ZIndex = 2,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		CanvasSize = function()
			return UDim2.fromOffset(#props.Items() * (cell.X + GAP) - GAP + 2 * EDGE, 0)
		end,
		Children = UI.List({
			Across = true,
			Quiet = true,
			Cell = cell,
			Gap = GAP,
			Items = props.Items,
			Key = function(line)
				return line
			end,
			Position = UDim2.fromOffset(EDGE, EDGE),
			Build = function(item)
				return props.Build(Live.Untrack(function()
					return item()
				end))
			end,
		}),
	})
end
