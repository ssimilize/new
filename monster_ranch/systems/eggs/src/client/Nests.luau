--[[
	Nests: one rung of the ladder at the top of the climb. The egg of the world, the four who live there (dark while they are
	missing) and under each how likely she is, in percent; the weather hangs on the egg.

		Nests.card(ctx, { Nest, Size, Best, Do }) -> GuiObject      Size = the place that was reached

	Four pets are four little bodies, so they come one after the other, a frame apart, the marked nest first.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lines = require(ReplicatedStorage.Content.Lines)
local Live = require(ReplicatedStorage.Packages.Live)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Rules = require(ReplicatedStorage.Systems.Eggs.Rules)

local Sight = require(script.Parent.Sight)

type Any = any

local Nests = {}

local WIDE, TALL = 196, 42
local FACE = 31 -- pixels of one pet
local LEFT = 34
local CLOSE, LOOSE = 29, 38 -- from pet to pet: beside the ring that runs out, and without it

function Nests.card(ctx: Any, options: Any): Any
	local UI = ctx.UI
	local nest = options.Nest
	local world = Worlds.List[nest]
	local coat = Sight.coat(ctx, nest)
	local pets = Sight.pets(ctx)
	local odds = Rules.odds(Rules.size(options.Size or nest), 0, nil, Rules.twin(nest, pets))
	local function best(): boolean
		local marked = options.Best
		return if type(marked) == "function" then marked() else marked == true
	end
	local children: { Any } = {
		UI.Icon("egg", {
			Name = "Egg",
			Size = 34,
			Position = UDim2.fromOffset(-2, 0),
			Colour = world.colours.base,
		}),
	}
	if coat then
		table.insert(
			children,
			UI.Icon(Sight.ICONS[coat], {
				Name = "Weather",
				Size = 23,
				Position = UDim2.fromOffset(14, 14),
				Colour = Coats.ById[coat].colour,
				ZIndex = 4,
				Ref = function(icon)
					UI.Motion.run(function()
						icon.Rotation = 12 * math.sin(os.clock() * 5)
						return icon.Parent ~= nil
					end)
				end,
			})
		)
	end
	for rarity = 1, #Lines.Rarities do
		local line = Rules.line(nest, rarity)
		local here = pets[line] ~= nil
		local ready = Live.Value(false)
		local first = if Live.Untrack(best) then 0 else 4 * nest
		UI.Motion.after((first + rarity) / 40, function()
			ready(true)
		end)
		table.insert(
			children,
			UI.Make("Frame", {
				Name = "Rarity" .. rarity,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(FACE, 34),
				Position = function()
					return UDim2.fromOffset(LEFT + (rarity - 1) * (if best() then CLOSE else LOOSE), 0)
				end,
				ZIndex = 2,
				Children = {
					function()
						if not ready() then
							return nil
						end
						local picture = ctx.Critters.Portrait(line, 1, {})
						picture.Size = UDim2.fromOffset(FACE, FACE)
						picture.Position = UDim2.fromOffset(0, -5)
						if not here then
							picture.ImageColor3 = Color3.fromRGB(40, 28, 66)
							picture.ImageTransparency = 0.25
						end
						return picture
					end,
					UI.Text({
						Name = "Odds",
						Text = function()
							-- Beside the ring there is no room for the sign.
							return Sight.percent(odds[rarity]) .. (if best() then "" else "%")
						end,
						Raw = true,
						Style = "small",
						On = "sky",
						Colour = Lines.Rarities[rarity].colour,
						AnchorPoint = Vector2.new(0.5, 1),
						Position = UDim2.new(0.5, 0, 1, 2),
						Size = UDim2.fromOffset(40, 17),
						Wrap = false,
						ZIndex = 3,
					}),
				},
			})
		)
	end
	return UI.Card({
		Name = "Nest" .. nest,
		Size = UDim2.fromOffset(WIDE, TALL),
		Pad = 4,
		Kind = "paper",
		Wants = best,
		Do = options.Do,
		Children = children,
	})
end

return Nests
