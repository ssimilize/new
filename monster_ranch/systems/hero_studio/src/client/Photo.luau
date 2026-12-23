--[[
	Photo: a card with the hero on it, as it hangs on the lines and lies in the first visit.

		Photo.picture(UI, look, path, dark?)      look = Live look, or one that stays; path as in Portrait; dark() = a shadow
		Photo.card(UI, { name, picture, wall = Color3, size?, foot?, on = fn?, press = fn, under? })
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local shared = ReplicatedStorage.Systems.HeroStudio
local Rows = require(shared.Rows)
local Slots = require(shared.Slots)

local Portrait = require(script.Parent.Portrait)

local CENTRE = Vector2.new(0.5, 0.5)

local Photo = { CELL = Vector2.new(78, 92) }

function Photo.picture(UI: any, look: any, path: string, dark: any): any
	local Make, Motion = UI.Make, UI.Motion
	local lost = Live.Value(false)
	local frame = Make("ViewportFrame", {
		Name = "Picture",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
		ImageColor3 = if dark
			then function()
				return if dark() then Color3.fromRGB(46, 34, 84) else Color3.new(1, 1, 1)
			end
			else nil,
		Ambient = Color3.fromRGB(190, 186, 200),
		LightColor = Color3.fromRGB(255, 250, 240),
		LightDirection = Vector3.new(-0.5, -0.8, 0.9),
	})
	local function now(): any
		return if type(look) == "table" and look.wear
			then look
			else Live.Untrack(function()
				return look()
			end)
	end
	local shown = ""
	Motion.watch(function()
		return if type(look) == "table" and look.wear then nil else look()
	end, function()
		local wanted = now()
		local key = Portrait.key(wanted, path)
		if key ~= shown then
			shown = key
			-- A frame later it has its parent, and whoever only scrolls past asks for nothing.
			Motion.after(0, function()
				Portrait.into(frame, wanted, path, function()
					if frame.Parent then
						lost(true)
					end
				end)
			end)
		end
	end)
	local row = Rows.ById[path]
	return {
		frame,
		function()
			return lost()
					and UI.Icon(if row then Slots.ById[row.slot].icon else "crown", {
						Size = 40,
						AnchorPoint = CENTRE,
						Position = UDim2.fromScale(0.5, 0.5),
						ZIndex = 3,
					})
				or nil
		end,
	}
end

function Photo.card(UI: any, options: any): any
	local Make = UI.Make
	local on = options.on
	local size = options.size or Photo.CELL - Vector2.new(8, 8)
	return UI.Card({
		Name = options.name,
		Pad = 0,
		Kind = function()
			return if on and on() then "main" else "paper"
		end,
		Position = options.place or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = CENTRE,
		Size = UDim2.fromOffset(size.X, size.Y),
		Do = options.press,
		Children = {
			Make("Frame", {
				Name = "Wall",
				Position = UDim2.fromOffset(5, 6),
				Size = UDim2.new(1, -10, 1, -(options.foot or 24)),
				BackgroundColor3 = options.wall,
				ClipsDescendants = true,
				Children = {
					Make("UICorner", { CornerRadius = UDim.new(0, 8) }),
					Make("UIGradient", {
						Rotation = 90,
						Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(196, 190, 214)),
					}),
					options.picture,
				},
			}),
			options.under,
		},
	})
end

return Photo
