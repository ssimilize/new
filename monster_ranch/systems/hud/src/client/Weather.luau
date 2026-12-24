--[[
	Weather: the last page of the book (design/wild/CLOUDS.md). Ten white clouds; what one has made once is in it for good, from the bottom
	to the top as in the sky. A tap says how it was done and what is different while it lasts, never how the others are. Below, the hearts of those who said thank you.

		Weather(Kit, Make, Live, { Made = fn() -> { [coat] = count }, Thanks = fn() -> number }) -> Frame, 510 by 194 points
	From other systems: Hud:Weather({ Made, Thanks }).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Skies = require(ReplicatedStorage.Content.Skies) :: any

local CELL, HIGH, CLOUD = 102, 74, 84
local CENTRE = Vector2.new(0.5, 0.5)

return function(Kit: any, Make: any, Live: any, props: any): any
	local chosen = Live.Value(nil :: string?)
	local function count(coat: string): number
		return (props.Made() or {})[coat] or 0
	end
	-- the one that was tapped, else the first there is
	local function now(): any
		for _, sky in Skies.List do
			if count(sky.coat) > 0 and (chosen() == nil or chosen() == sky.coat) then
				return sky
			end
		end
		return nil
	end
	local clouds = {}
	for i, sky in Skies.List do
		local function made(): boolean
			return count(sky.coat) > 0
		end
		clouds[i] = Kit.Pressable({
			Do = function()
				if made() then
					chosen(sky.coat)
				end
			end,
		}, function(on)
			local art = Make("Frame", {
				Name = "Art",
				BackgroundTransparency = 1,
				AnchorPoint = CENTRE,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(CLOUD, HIGH),
				Children = {
					Kit.Cloud({
						Size = CLOUD,
						AnchorPoint = CENTRE,
						Position = UDim2.fromScale(0.5, 0.5),
						Dye = function()
							return if made() then sky.dye else nil
						end,
						Empty = function()
							return not made()
						end,
					}),
				},
			})
			return Make("TextButton", {
				Name = "Sky_" .. sky.coat,
				Text = "",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset((i - 1) % 5 * CELL, (i - 1) // 5 * HIGH),
				Size = UDim2.fromOffset(CELL, HIGH),
				Selectable = made,
				On = on,
				Children = { art },
			}),
				art
		end)
	end
	return Make("Frame", {
		Name = "Weather",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(5 * CELL, 194),
		Children = {
			clouds,
			Kit.Text({
				Name = "Says",
				Text = function()
					local sky = now()
					return if sky then sky.says else "Only a friend as big as a hill reaches a cloud"
				end,
				Style = "small",
				Align = "left",
				Position = UDim2.fromOffset(6, 2 * HIGH + 8),
				Size = UDim2.fromOffset(410, 24),
			}),
			function() -- its law, on a star of its own
				local sky = now()
				if not (sky and sky.law) then
					return nil
				end
				return {
					Kit.Icon("star", {
						Name = "Star",
						Size = 20,
						On = "page",
						Position = UDim2.fromOffset(6, 2 * HIGH + 35),
					}),
					Kit.Text({
						Name = "Law",
						Text = sky.law,
						Style = "small",
						Align = "left",
						Position = UDim2.fromOffset(32, 2 * HIGH + 33),
						Size = UDim2.fromOffset(384, 24),
					}),
				}
			end,
			Kit.Icon("heart", {
				Name = "Thanks",
				Size = 28,
				On = "page",
				Position = UDim2.fromOffset(432, 2 * HIGH + 11),
				Chalk = function()
					return (props.Thanks() or 0) == 0
				end,
			}),
			Kit.Text({
				Name = "Count",
				Raw = true,
				Text = function()
					local n = props.Thanks() or 0
					return if n > 0 then tostring(n) else ""
				end,
				Align = "left",
				Position = UDim2.fromOffset(464, 2 * HIGH + 13),
				Size = UDim2.fromOffset(46, 24),
			}),
		},
	})
end
