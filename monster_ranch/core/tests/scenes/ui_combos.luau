-- Screens of design/DIRECTION.md put together from the blocks: a pet's card on a string, a spread of the book, the
-- question before a goodbye, the counted result. They are patterns to copy; the README explains each.
--   python tools/shot.py ui_combos --size 568x320
return function(s)
	local Live = s.Packages.Live
	local UI, Text = s.Core.UI, s.Packages.Text
	local layer = s.kernel.Router.Layer
	local CENTRE = Vector2.new(0.5, 0.5)
	local function part(size, at, colour, shape)
		local p = s.c.Instance.new("Part")
		p.Size, p.Position, p.Color, p.Anchored = size, at, colour, true
		p.Shape = shape or Enum.PartType.Block
		p.Parent = s.workspace
		return p
	end
	part(Vector3.new(300, 2, 300), Vector3.new(0, -1, 0), Color3.fromRGB(116, 219, 76))
	local body =
		part(Vector3.new(5, 5, 5), Vector3.new(-4, 2.5, -4), Color3.fromRGB(255, 210, 63), Enum.PartType.Ball)
	s:Camera(CFrame.lookAt(Vector3.new(0, 6, 16), Vector3.new(0, 4, -4)), 60)
	UI.Hud:Mode("off")

	-- PetCard: a card beside her, with the next form as a shadow at the end of the bar.
	local kg = Live.Value(137)
	local stop = UI.Mount(layer, function()
		local card = UI.Card({
			Size = UDim2.fromOffset(214, 166),
			Children = {
				UI.Text({
					Text = "Budling",
					Raw = true,
					Style = "title",
					Align = "left",
					Size = UDim2.new(1, -56, 0, 34),
					Position = UDim2.fromOffset(4, 0),
				}),
				UI.Count({
					Value = kg,
					Format = Text.weight,
					Style = "head",
					Align = "left",
					Position = UDim2.fromOffset(4, 36),
					Size = UDim2.fromOffset(120, 28),
				}),
				UI.Bar({
					Value = function()
						return kg() / 400
					end,
					Position = UDim2.fromOffset(4, 78),
					Size = UDim2.new(1, -66, 0, 24),
				}),
				UI.Portrait({
					Pet = { line = "budling", form = 2 },
					Shadow = true,
					Size = 58,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0, 80),
					ZIndex = 3,
				}),
				UI.Row({
					Gap = 8,
					Position = UDim2.fromOffset(0, 112),
					Children = {
						UI.Round({ Icon = "flame", Kind = "main" }),
						UI.Round({ Icon = "bag" }),
						UI.Round({ Icon = "hand", Kind = "plain" }),
					},
				}),
			},
		})
		UI.Beside(card, { At = body, Side = "right", Gap = 60 })
		return card
	end)
	s:Step(0.8)
	kg(212)
	s:Step(0.7)
	s:Shot("pet card")
	stop()

	-- Book: one spread, found stickers and shadows, stamps below.
	stop = UI.Mount(layer, function()
		local lines = { "staticat", "budling", "inklet", "cometkit" }
		local stickers, stamps = {}, {}
		for index, line in lines do
			stickers[index] = UI.Portrait({
				Pet = { line = line, form = 3 },
				Shadow = index > 2,
				Size = 104,
				LayoutOrder = index,
				Rotation = (index % 2 * 2 - 1) * 3,
				Text = index <= 2 and "First!" or nil,
				Raw = true,
				Do = function() end,
			})
		end
		for index = 1, 6 do
			stamps[index] = UI.Icon("star", { Size = 28, Shadow = index > 2, LayoutOrder = index })
		end
		return UI.Panel({
			Title = "Book",
			Icon = "book",
			Scroll = false,
			Children = {
				UI.Row({ Gap = 14, Children = stickers }),
				UI.Row({ Gap = 12, Position = UDim2.fromOffset(0, 136), Children = stamps }),
			},
			Main = { UI.Round({ Icon = "arrowRight", Kind = "main", Size = 56 }) },
		})
	end)
	s:Step(1)
	s:Shot("book")
	UI.Skin("plush")
	s:Step(0.8)
	s:Shot("book, plush")
	UI.Skin("toon")
	stop()

	-- Result: lines that count one after the other, then the button.
	stop = UI.Mount(layer, function()
		local rows = {}
		for index, row in { { "arrowUp", 655, Text.height }, { "ring", 12 }, { "star", 2150 } } do
			local shown = Live.Value(0)
			UI.Motion.after(0.3 * index, function()
				shown(row[2])
			end)
			rows[index] = UI.Stars({
				Icon = row[1],
				Value = shown,
				Format = row[3],
				Style = "title",
				Tall = 48,
				Width = 190,
				LayoutOrder = index,
			})
		end
		return UI.Make("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Children = {
				UI.Column({
					Gap = 10,
					AnchorPoint = CENTRE,
					Position = UDim2.fromScale(0.5, 0.45),
					Children = rows,
				}),
				UI.Button({
					Text = "Jump",
					Icon = "jump",
					Kind = "main",
					Big = "large",
					Width = 200,
					Wants = true,
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, -16, 1, -16),
				}),
			},
		})
	end)
	s:Step(1.6)
	s:Shot("result")
	stop()

	task.spawn(function()
		UI.Ask({
			Title = "Let her go?",
			Text = "She walks to the stars and does not come back.",
			Icon = "moon",
			Choices = {
				{ id = "yes", text = "Let go", kind = "main", icon = "check" },
				{ id = "no", text = "Stay" },
			},
		})
	end)
	s:Step(1)
	s:Shot("ask")
end
