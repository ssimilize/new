--[[
	Faces: who somebody is, without a word: the head of their hero, as the studio draws it. Nobody has a name on the screen.

		Faces.of(ctx, userId, size) -> an instance for UI        until the picture is there, and without a studio: a paw
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

type Any = any

local Faces = {}
local MIDDLE, CENTRE = UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)

function Faces.of(ctx: Any, userId: number, size: number): Any
	local Make = ctx.UI.Make
	local there = Live.Value(false)
	local frame = Make("ViewportFrame", {
		Name = "Face",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(255, 253, 255),
		LightColor = Color3.fromRGB(40, 37, 32),
		LightDirection = Vector3.new(-0.5, -0.8, 0.9),
		Children = { Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) },
	})
	local Studio = ctx:Get("HeroStudio")
	if Studio and Studio.Portrait then
		local look = Studio:Look(userId)
		local hair = look and look.wear and look.wear.hair
		if look then
			(require :: any)(Studio.Portrait).into(frame, look, hair or "look/now", function(fine: boolean)
				if frame.Parent then
					there(fine)
				end
			end)
		end
	end
	return Make("Frame", {
		Name = "Who",
		BackgroundTransparency = 1,
		AnchorPoint = CENTRE,
		Position = MIDDLE,
		Size = UDim2.fromOffset(size, size),
		ZIndex = 2,
		Children = {
			frame,
			function()
				return not there()
						and ctx.UI.Icon
						and ctx.UI.Icon("paw", { Size = size * 0.7, AnchorPoint = CENTRE, Position = MIDDLE })
					or nil
			end,
		},
	})
end

return Faces
