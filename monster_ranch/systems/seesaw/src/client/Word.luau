--[[
	Word: the word of the last tap. The bang tears the camera away, so this one stays on the glass. It hangs there from the
	first second, empty: at the tap it only has to be filled.
	Word.new(ctx)   word:Say("PERFECT", colour, size)   word:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Live = require(ReplicatedStorage.Packages.Live)

local LIFE = 0.65
local BOX = Vector2.new(520, 120)

local Word = {}
Word.__index = Word

function Word.new(ctx: any)
	local UI = ctx.UI
	local self =
		setmetatable({ ctx = ctx, text = Live.Value(""), colour = Live.Value(Color3.new(1, 1, 1)) }, Word)
	self.remove = UI.Hud:Add({
		id = "seesaw_word",
		slot = "top",
		order = 9,
		modes = { "show", "flight" },
		build = function()
			self.scale = UI.Make("UIScale", { Scale = 0.01 })
			self.label = UI.Text({
				Name = "Word",
				Text = self.text,
				Raw = true,
				Style = "huge",
				Scale = 1.7,
				On = "sky",
				Colour = self.colour,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(0, 74),
				Size = UDim2.fromOffset(BOX.X, BOX.Y),
				Rotation = -5,
			})
			self.scale.Parent = self.label
			return UI.Make("Frame", {
				Name = "WordAt",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(1, 1),
				Children = { self.label },
			})
		end,
	})
	return self
end

function Word:Say(text: string, colour: Color3, size: number)
	self.colour(colour)
	self.text(self.ctx.UI.Say(text))
	local scale, label = self.scale, self.label
	if not scale then
		return
	end
	self.ctx.UI.Motion.tween(LIFE, function(u)
		local t = u * LIFE
		local swell = if t < 0.14
			then 0.7 + 0.55 * Ease.outCubic(t / 0.14)
			else 1.25 - 0.25 * math.min(1, (t - 0.14) / 0.12)
		if u > 0.8 then
			swell = 1 - (u - 0.8) / 0.2
		end
		scale.Scale = math.max(0.01, swell * size)
		label.Position = UDim2.fromOffset(0, 74 - 14 * u)
	end)
end

function Word:Destroy()
	self.remove()
end

return Word
