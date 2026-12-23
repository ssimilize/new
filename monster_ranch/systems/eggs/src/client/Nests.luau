--[[
	Nests: one rung of the ladder at the top of the climb. The egg of the world in its straw, the four who live there (dark
	while they are missing) and under each how likely she is, in percent; the weather hangs on the egg. Along the upper edge
	the paw prints of the twins. When all are there the four make room for the one who comes: somebody new, for certain. In a
	nest where nobody is left whom they could call, it says instead of the faces that eight bring a new coat; and when there is
	no coat left either, that they rest.

		Nests.card(ctx, { Nest, Size, Best, Do }) -> GuiObject      Size = the place that was reached

	Four pets are four little bodies, so they come one after the other, a frame apart, the marked nest first.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lines = require(ReplicatedStorage.Content.Lines)
local Live = require(ReplicatedStorage.Packages.Live)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Rules = require(ReplicatedStorage.Systems.Eggs.Rules)

local Basket = require(script.Parent.Basket)
local Prints = require(script.Parent.Prints)
local Sight = require(script.Parent.Sight)

type Any = any

local Nests = {}

local WIDE, TALL = 196, 42
local FACE = 31 -- pixels of one pet
local LEFT = 38
local CLOSE, LOOSE = 28, 37 -- from pet to pet: beside the ring that runs out, and without it

function Nests.card(ctx: Any, options: Any): Any
	local UI = ctx.UI
	local nest = options.Nest
	local world = Worlds.List[nest]
	local coat = Sight.coat(ctx, nest)
	local pets = Sight.pets(ctx)
	local prints = Sight.prints(ctx)
	local odds = Rules.chances(nest, Rules.size(options.Size or nest), 0, pets, prints)
	local count, due = Rules.prints(nest, pets, prints), Rules.due(nest, pets, prints)
	local goal, dressed = Rules.goal(nest, pets), Rules.dressed(nest, pets, prints)
	local plain = goal ~= "friend" -- words instead of faces: she knows them, and there is no room for both
	local function best(): boolean
		local marked = options.Best
		return if type(marked) == "function" then marked() else marked == true
	end
	local children: { Any } = {
		Basket(ctx, {
			World = world.id,
			Size = 50,
			Position = UDim2.fromOffset(-9, -9),
			ZIndex = 3,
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
	if count then
		table.insert(
			children,
			Prints(ctx, {
				World = world.id,
				Count = function()
					return count
				end,
				Size = 13,
				Step = 13,
				Position = UDim2.fromOffset(LEFT + 2, -7), -- the list of the flight cuts off what stands out further
				ZIndex = 5,
			})
		)
	end
	if plain then
		table.insert(
			children,
			UI.Text({
				Name = "Coat",
				Text = if not goal
					then "The prints rest"
					elseif dressed then "Now a new coat!"
					else "8 = a new coat",
				Style = "small",
				On = "sky",
				Colour = if dressed then Color3.fromRGB(255, 232, 140) else nil,
				Position = UDim2.fromOffset(LEFT, if goal then 4 else -3),
				-- Beside the ring that runs out.
				Size = function()
					return UDim2.fromOffset(if best() then 104 else 144, if goal then 16 else 24)
				end,
				ZIndex = 5,
			})
		)
	end
	if due then
		table.insert(
			children,
			UI.Text({
				Name = "Due",
				Text = "Somebody new!",
				Style = "small",
				On = "sky",
				Colour = Lines.Rarities[due].colour,
				Position = UDim2.fromOffset(LEFT + 38, 4),
				-- Two lines beside the ring that runs out.
				Size = function()
					return UDim2.fromOffset(if best() then 70 else 108, 34)
				end,
				ZIndex = 3,
			})
		)
	end
	for rarity = if due then due else 1, if due then due else #Lines.Rarities do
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
					if due then
						return UDim2.fromOffset(LEFT + 4, 0)
					end
					return UDim2.fromOffset(LEFT + (rarity - 1) * (if best() then CLOSE else LOOSE), 0)
				end,
				ZIndex = 2,
				Children = {
					function()
						if plain or not ready() then
							return nil
						end
						local picture = ctx.Critters.Portrait(line, 1, {})
						local face = if due then 38 else FACE
						picture.Size = UDim2.fromOffset(face, face)
						picture.Position = UDim2.fromOffset((FACE - face) / 2, if due then -6 else -4)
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
							return Sight.percent(odds[rarity]) .. (if best() and not due then "" else "%")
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
