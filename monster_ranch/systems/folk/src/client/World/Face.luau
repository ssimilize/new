--[[
	Face: who somebody is, without a word: the head of the hero, as the studio draws it. No names of players in this game.

		Face.of(ctx, userId, { Size, LayoutOrder }) -> an instance for UI        until the picture is there, and without a studio: a paw
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

type Any = any

local Face = {}

function Face.of(ctx: Any, userId: number, options: Any): Any
	local UI = ctx.UI
	local there = Live.Value(false)
	local frame = UI.Make("ViewportFrame", {
		Name = "Face",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(255, 253, 255),
		LightColor = Color3.fromRGB(40, 37, 32),
		LightDirection = Vector3.new(-0.5, -0.8, 0.9),
	})
	local Studio = ctx:Get("HeroStudio")
	if Studio and Studio.Portrait then
		local look = Studio:Look(userId)
		local hair = look.wear.hair
		require(Studio.Portrait).into(frame, look, hair or "look/now", function(fine: boolean)
			if frame.Parent then
				there(fine)
			end
		end)
	end
	return UI.Make("Frame", {
		Name = "Who",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(options.Size, options.Size),
		LayoutOrder = options.LayoutOrder,
		Children = {
			frame,
			function()
				return not there()
						and UI.Icon("paw", {
							Size = options.Size * 0.8,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
						})
					or nil
			end,
		},
	})
end

return Face
