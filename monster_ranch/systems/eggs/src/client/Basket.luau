--[[
	Basket: the real egg of a world in a little straw nest, as a picture on a card.

		Basket(ctx, { World, Size, Position, ZIndex }) -> GuiObject

	What stands in it goes back to the Kit when the card goes.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

type Any = any

local FOV = 20
local EYE = CFrame.lookAt(Vector3.new(0, 3.3, 17), Vector3.new(0, 1.55, 0))

return function(ctx: Any, options: Any): Any
	local Kit = ctx.World.Kit
	local lens = Instance.new("Camera")
	lens.FieldOfView = FOV
	lens.CFrame = EYE
	return ctx.UI.Make("ViewportFrame", {
		Name = "Egg",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(options.Size, options.Size),
		Position = options.Position,
		ZIndex = options.ZIndex,
		Ambient = Color3.fromRGB(188, 184, 204),
		LightColor = Color3.fromRGB(255, 250, 236),
		LightDirection = Vector3.new(0.5, -0.8, -0.6),
		Ref = function(view: Any)
			lens.Parent = view
			view.CurrentCamera = lens
			local things = {
				Kit:Put("toon/egg_basket", CFrame.identity, { parent = view, shadow = false }),
				Kit:Put(options.World .. "/egg", CFrame.new(0, 1.75, 0) * CFrame.Angles(0, 0.2, 0.09), {
					parent = view,
					shadow = false,
				}),
			}
			-- A scope of its own ends before the card is destroyed: a thing on the Kit's shelf must be whole.
			Live.Scope(function()
				Live.Cleanup(function()
					for _, thing in things do
						Kit:Drop(thing)
					end
				end)
			end)
		end,
	})
end
