--[[
	Prints: the eight paw prints of a nest as a row of little paws, for the ladder and the book.

		Prints(ctx, { World, Count = fn() -> number, Size, Step, Position, AnchorPoint, ZIndex }) -> GuiObject
		Prints.wide(step) -> pixels

	Those that are there have the colour of the world, the next one breathes, and when all are there a wave runs over them.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Paws = require(ReplicatedStorage.Systems.Eggs.Paws)

type Any = any

local CENTRE = Vector2.new(0.5, 0.5)
local EMPTY = Color3.fromRGB(214, 196, 164)

local Prints = {}

function Prints.wide(step: number): number
	return Paws.FULL * step
end

local function row(ctx: Any, options: Any): Any
	local UI = ctx.UI
	local size, step = options.Size or 14, options.Step or 15
	local count = options.Count
	local colour = Paws.colour(options.World)
	local paws = {}
	for index = 1, Paws.FULL do
		paws[index] = UI.Icon("paw", {
			Name = "Print" .. index,
			Size = size,
			AnchorPoint = CENTRE,
			Position = UDim2.fromOffset((index - 0.5) * step, size / 2 + (if index % 2 == 0 then -1 else 1)),
			Rotation = if index % 2 == 0 then 12 else -12,
			Colour = function()
				return if index <= count() then colour else EMPTY
			end,
			Faded = function()
				return index > count()
			end,
		})
	end
	return UI.Make("Frame", {
		Name = "Prints",
		BackgroundTransparency = 1,
		Position = options.Position,
		AnchorPoint = options.AnchorPoint,
		ZIndex = options.ZIndex,
		Size = UDim2.fromOffset(Prints.wide(step), size),
		Children = paws,
		Ref = function(frame)
			if not ctx.Prefs.Motion() then
				return
			end
			UI.Motion.run(function()
				local there = Live.Untrack(function()
					return count()
				end)
				local now = os.clock()
				for index, paw in paws do
					local grown = 1
					if there >= Paws.FULL then
						grown = 1 + 0.34 * math.max(0, math.sin(now * 5 - index * 0.55)) ^ 3
					elseif index == there + 1 then
						grown = 1.08 + 0.2 * math.sin(now * 4.4)
					end
					paw.Size = UDim2.fromOffset(size * grown, size * grown)
				end
				return frame.Parent ~= nil
			end)
		end,
	})
end

return setmetatable(Prints, {
	__call = function(_, ctx, options)
		return row(ctx, options)
	end,
}) :: Any
