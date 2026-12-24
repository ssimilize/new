--[[
	Picture: one piece of decor on a card, with all of it in the picture, from the front and a little above.

		Picture(ctx, id, { Size, Position, Shape = width / height, Shadow, Row })     Shadow (Live): only its outline
		                                      Row: parts that are not in content/Decor (home/client/World/Rows)
	id is a piece of decor or the name of any recipe ("toon/food_apple").
	It is a ViewportFrame with the real things in it; they go when the card goes.
]]

local replicated = game:GetService("ReplicatedStorage")
local Decor = require(replicated.Content.Decor)
local Live = require(replicated.Packages.Live)
local Rig = require(replicated.Systems.Decor.Rig)

local WHITE, NIGHT = Color3.new(1, 1, 1), Color3.fromRGB(70, 74, 112)
local FOV = 24
local TURN = CFrame.Angles(0, math.rad(24), 0) * CFrame.Angles(math.rad(-16), 0, 0)

local function read(value: any): any
	return if type(value) == "function" then value() else value
end

-- Puts the lens where everything just fits.
local function frame(lens: any, things: { any }, shape: number)
	local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, thing in things do
		local list = thing:GetDescendants()
		table.insert(list, thing)
		for _, part in list do
			if part:IsA("BasePart") then
				local half = part.Size / 2
				for corner = 0, 7 do
					local at = part.CFrame
						* Vector3.new(
							if corner % 2 == 0 then half.X else -half.X,
							if corner // 2 % 2 == 0 then half.Y else -half.Y,
							if corner // 4 == 0 then half.Z else -half.Z
						)
					local seen = TURN:VectorToObjectSpace(at)
					low, high = low:Min(seen), high:Max(seen)
				end
			end
		end
	end
	if low.X > high.X then
		return
	end
	local size, middle = high - low, TURN:VectorToWorldSpace((low + high) / 2)
	local far = math.max(size.X / shape, size.Y) / 2 / math.tan(math.rad(FOV / 2)) + size.Z * 0.15
	lens.CFrame = CFrame.new(middle) * TURN * CFrame.new(0, 0, far)
end

return function(ctx: any, id: string, props: any): any
	local lens = Instance.new("Camera")
	lens.FieldOfView = FOV
	return ctx.UI.Make("ViewportFrame", {
		Name = "Picture",
		BackgroundTransparency = 1,
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		ZIndex = props.ZIndex,
		Ambient = Color3.fromRGB(190, 186, 205),
		LightColor = Color3.fromRGB(255, 250, 236),
		LightDirection = Vector3.new(-0.5, -0.8, -0.6),
		ImageColor3 = function()
			return if read(props.Shadow) then NIGHT else WHITE
		end,
		ImageTransparency = function()
			return if read(props.Shadow) then 0.35 else 0
		end,
		Ref = function(view: any)
			lens.Parent = view
			view.CurrentCamera = lens
			local Kit = ctx.World.Kit
			local row, things, stops = props.Row or Decor.ById[id], {}, {}
			for _, part in if row then row.parts elseif Kit:Has(id) then { { id } } else {} do
				local name = if row then Rig.Recipe(row, part) else id
				local thing = Kit:Put(name, if row then Rig.Rest(part) else CFrame.identity, {
					parent = view,
					scale = part[8],
					colour = part.colour and Color3.fromHex(string.format("%06x", part.colour)),
					shadow = false,
				})
				table.insert(things, thing)
				table.insert(
					stops,
					Kit:Watch(thing, function(gone)
						if not gone then
							frame(lens, things, props.Shape or 1)
						end
					end)
				)
			end
			frame(lens, things, props.Shape or 1)
			-- A scope of its own ends before the card is destroyed: a thing on the Kit's shelf must be whole.
			Live.Scope(function()
				Live.Cleanup(function()
					for index, thing in things do
						stops[index]()
						Kit:Drop(thing)
					end
				end)
			end)
		end,
	})
end
