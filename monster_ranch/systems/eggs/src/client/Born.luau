--[[
	Born: the sticker of a newborn. It slaps onto the glass, says who she is, and flies into the book.

		local born = Born.new(ctx, shell)      not seen yet: her portrait is the dearest thing of the whole show, so it is
		                                       made while the egg still wobbles, not in the frame in which she comes out
		born:Show()       slaps onto the glass; with a twin the row of paw prints gets hers
		born:Fly()        into the book button, then it is gone
		born:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lines = require(ReplicatedStorage.Content.Lines)
local Live = require(ReplicatedStorage.Packages.Live)

local Prints = require(script.Parent.Prints)

type Any = any

local Born = {}
Born.__index = Born

local WIDE, TALL = 292, 96
local PRESSED = 0.38 -- seconds after she is out her paw lies on the nest (World/Hatch, World/Rim)

local function words(shell: Any): (Any, Any, string)
	local coat = shell.coat and Coats.ById[shell.coat]
	if shell.called then
		return "The paw prints called her!", Lines.Rarities[shell.rarity].name, "paw"
	elseif shell.gift and coat and not shell.new then
		return "A coat from the prints!", coat.name, "paw"
	elseif shell.new then
		return "A new friend!", Lines.Rarities[shell.rarity].name, "sticker"
	elseif shell.up then
		return "The family grows!", { "Family step %s", tostring(shell.family) }, "crown"
	elseif shell.newCoat and coat then
		return "A new coat!", coat.name, "drop"
	end
	return "A twin!", { "%s twins", tostring(shell.twins) }, "twin"
end

function Born.new(ctx: Any, shell: Any): Any
	local UI = ctx.UI
	local gui = ctx.Player:FindFirstChild("PlayerGui")
	local layer = gui and gui:FindFirstChild("Top") and gui.Top:FindFirstChild("Layer")
	if not layer then
		return nil
	end
	local self: Any = setmetatable({ _ctx = ctx }, Born)
	local line = Lines.ById[shell.line]
	local rarity = Lines.Rarities[shell.rarity]
	local title, note, icon = words(shell)
	self._destroy = UI.Mount(layer, function()
		local place = UI.Make("Frame", {
			Name = "Born",
			Visible = false,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.37, 0, 1, -TALL / 2 - 10),
			Size = UDim2.fromOffset(WIDE, TALL),
		})
		local size = UI.Make("UIScale", { Scale = 0.2, Parent = place })
		self._place, self._size = place, size
		self._paper = UI.Card({
			Name = "Paper",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(WIDE - 44, 74),
			Children = {
				UI.Text({
					Text = title,
					Style = "small",
					On = "card",
					Align = "left",
					Position = UDim2.fromOffset(46, -4),
					Size = UDim2.new(1, -50, 0, 20),
					Wrap = false,
				}),
				UI.Text({
					Text = line.name,
					Raw = true,
					Style = "title",
					On = "card",
					Align = "left",
					Position = UDim2.fromOffset(46, 14),
					Size = UDim2.new(1, -50, 0, 26),
					Wrap = false,
				}),
				UI.Make("Frame", {
					Name = "Rarity",
					BackgroundColor3 = rarity.colour,
					Position = UDim2.fromOffset(46, 42),
					Size = UDim2.new(1, -54, 0, 20),
					Children = {
						UI.Make("UICorner", { CornerRadius = UDim.new(0, 8) }),
						UI.Text({
							Text = note,
							Style = "small",
							On = "sky",
							Size = UDim2.fromScale(1, 1),
							Wrap = false,
						}),
					},
				}),
			},
		})
		self._paper.Parent = place
		if shell.prints then
			self._prints = Live.Value(shell.prints - 1)
			self._count = shell.prints
			local row = Prints(ctx, {
				World = line.world,
				Count = self._prints,
				Size = 17,
				Step = 17,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -16, 0, 3),
				ZIndex = 5,
			})
			row.Parent = place
		end
		-- The sticker itself: white rim, a little askew.
		local sticker = UI.Portrait({
			Name = "Sticker",
			Pet = { line = shell.line, form = 1, coat = shell.coat or nil },
			Size = 92,
			Kind = "paper",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, -4, 0.5, 0),
			ZIndex = 4,
			Children = UI.Icon(if icon == "sticker" then "star" else icon, {
				Size = 34,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.95, 0.06),
				ZIndex = 6,
			}),
		})
		sticker.Rotation = -7
		sticker.Parent = place
		self._sticker = sticker
		self._pop = UI.Motion.spring(0.2, 3.4, 0.42, function(value)
			size.Scale = math.max(0.01, value)
		end)
		return place
	end)
	return self
end

function Born:Show()
	self.Seen = true
	self._place.Visible = true
	self._pop:To(1)
	self._ctx.Stage.Sound:Play("sticker", { volume = 0.9 })
	if self._prints then
		self._ctx.UI.Motion.after(PRESSED, function()
			if not self._gone then
				self._prints(self._count)
			end
		end)
	end
end

function Born:Fly()
	if self._flying or self._gone then
		return
	end
	self._flying = true
	local ctx = self._ctx
	local place, size = self._place, self._size
	local button = ctx.UI.Hud:Find("eggs_book")
	local from = place.AbsolutePosition + place.AbsoluteSize / 2
	local to = if button and button.AbsoluteSize.X > 0
		then button.AbsolutePosition + button.AbsoluteSize / 2
		else Vector2.new(-60, from.Y / 2)
	self._paper.Visible = false
	local scale = math.max(0.01, place.Parent.UIScale.Scale)
	local start = place.Position
	local way = (to - from) / scale
	ctx.UI.Motion.tween(0.55, function(u)
		if self._gone then
			return
		end
		local pull = u * u * (3 - 2 * u)
		local arc = math.sin(u * math.pi) * -60
		place.Position = start + UDim2.fromOffset(way.X * pull + WIDE * 0.32 * pull, way.Y * pull + arc)
		place.Rotation = -200 * pull
		size.Scale = 1 - 0.55 * pull
	end, function()
		if self._gone then
			return
		end
		ctx.Stage.Sound:Play("sticker", { pitch = 1.2 })
		ctx.Stage.Buzz("light")
		self:Destroy()
	end)
end

function Born:Destroy()
	if not self._gone then
		self._gone = true
		self._destroy()
		if self.Landed then -- also when it never flew
			self.Landed()
		end
	end
end

return Born
