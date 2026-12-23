--[[
	Wishes: at most three thoughts, each with the pet who thinks it and what it gives. A tap flies to her. Nobody counts, nothing
	runs out: a wish stays until it comes true.
]]

local replicated = game:GetService("ReplicatedStorage")
local Lines = require(replicated.Content.Lines)
local Laws = require(replicated.Content.Laws)
local Live = require(replicated.Packages.Live)
local Text = require(replicated.Packages.Text)

local Wishes = require(script.Parent.Parent.World.Wishes)

local CENTRE = Vector2.new(0.5, 0.5)
local WIDE, TALL, GAP = 154, 186, 10

return {
	Build = function(ctx: any)
		local UI = ctx.UI
		local Pets = ctx:Get("Pets")
		local wishes = ctx:Use("profile.Ranch.wishes")
		local last = ctx:Use("profile.Flight.last")

		local function thought(wish: any, index: number): any
			local line = wish.line
			local kg = Live.Untrack(function()
				return if Pets then Pets:Kg(line) else Laws.NEWBORN_KG
			end)
			local place = wish.kind == "home"
			return UI.Card({
				Name = "Wish" .. index,
				Size = UDim2.fromOffset(WIDE, TALL),
				LayoutOrder = index,
				Do = function()
					ctx.Router:Close("Wishes")
					ctx:Get("Ranch"):FlyTo(line)
				end,
				Children = {
					UI.Portrait({
						Pet = { line = line, form = Laws.form(kg) },
						Size = 66,
						Position = UDim2.fromOffset(4, 0),
					}),
					UI.Icon(Wishes.ICONS[wish.kind], {
						Size = 46,
						AnchorPoint = CENTRE,
						Position = UDim2.fromOffset(WIDE - 44, 34),
						Rotation = 6,
					}),
					UI.Text({
						Text = if place and Lines.ById[line]
							then Wishes.Text("home")
							else Wishes.Text(wish.kind),
						Style = "body",
						On = "card",
						Position = UDim2.fromOffset(0, 72),
						Size = UDim2.new(1, -4, 0, 46),
					}),
					UI.Row({
						Gap = 4,
						Position = UDim2.new(0, 4, 1, -34),
						Size = UDim2.new(1, -8, 0, 30),
						Children = {
							UI.Icon("star", { Size = 24, LayoutOrder = 1 }),
							UI.Text({
								Text = function()
									return Text.stars(math.max(1, last() or 0))
								end,
								Raw = true,
								Style = "head",
								On = "card",
								LayoutOrder = 2,
								Size = UDim2.fromOffset(62, 28),
							}),
							UI.Icon("heart", { Size = 24, LayoutOrder = 3 }),
						},
					}),
				},
			})
		end

		local root = UI.Make("Frame", {
			Name = "Wishes",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any = nil
		local function build(): any
			return UI.Panel({
				Name = "Panel",
				Title = "Wishes",
				Icon = "heart",
				Scroll = false,
				Children = function()
					local list = wishes() or {}
					return Live.Untrack(function()
						if #list == 0 then
							return {
								UI.Icon("heart", {
									Size = 84,
									AnchorPoint = CENTRE,
									Position = UDim2.fromScale(0.5, 0.36),
								}),
								UI.Text({
									Text = "Everybody is happy! Fly, and somebody will think of something.",
									Style = "head",
									On = "paper",
									AnchorPoint = CENTRE,
									Position = UDim2.fromScale(0.5, 0.74),
									Size = UDim2.new(1, -60, 0, 60),
								}),
							}
						end
						local cards = {}
						for index, wish in list do
							cards[index] = thought(wish, index)
						end
						return UI.Row({
							Gap = GAP,
							AnchorPoint = CENTRE,
							Position = UDim2.fromScale(0.5, 0.47),
							Size = UDim2.new(1, 0, 0, TALL),
							Children = cards,
						})
					end)
				end,
			})
		end
		return {
			Root = root,
			Open = function()
				stop = UI.Mount(root, build)
			end,
			Close = function()
				if stop then
					stop()
					stop = nil
				end
			end,
		}
	end,
}
