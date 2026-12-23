--[[
	Shelf: boxes of looks. An own pet stands on the left and wears what is in the box, one after the other, before anybody pays.
	Under the boxes: the price, and "For a friend", which lists who is here. A present that waits lies on top.
]]

local replicated = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Decor = require(replicated.Content.Decor)
local Live = require(replicated.Packages.Live)
local Rules = require(replicated.Systems.Shop.Rules)
local Toys = require(replicated.Content.Toys)

local CELL = Vector2.new(104, 118)
local NEXT = 1.7 -- seconds between two hats on the model
local WIDE = 148

local function recipe(id: string): string
	if Decor.ById[id] then
		return id
	end
	local world, name = string.match(id, "^(%a+)_(.+)$")
	return world .. "/" .. (if Toys.HatById[id] then "hat" else "toy") .. "_" .. name
end

return {
	Build = function(ctx: any)
		local UI = ctx.UI
		local save = ctx:Use("profile.Shop")
		local toys = ctx:Use("profile.Toys")
		local model = Live.Value(false)
		local pick = Live.Value("")
		local turn = Live.Value(1)
		local gift = Live.Value(false) -- false, or { receipt = a present that waits, or nil }
		local shop = ctx:Get("Shop")

		local function row(): any
			return Rules.row(pick())
		end
		local function has(id: string): boolean
			local mine = toys() or {}
			return ((mine.hats or {})[id] or (mine.toys or {})[id]) == true
		end
		local seasons = ctx:Use("profile.Season.walks")
		local begun = ctx:Use("session.Season.open")
		-- What can be bought now: boxes, and the second side of the seasons that have begun.
		local function sold(): { any }
			local list = {}
			for _, one in Rules.sold() do
				if not one.season or table.find(begun() or {}, one.season) then
					table.insert(list, one)
				end
			end
			return list
		end
		local function missing(one: any): number
			if one.season then
				local walk = (seasons() or {})[one.season]
				return if walk and walk.more then 0 else #one.gives
			end
			return #Rules.missing(one, has)
		end
		local function hats(): { string }
			local out = {}
			for _, id in if row() then row().gives else {} do
				if Toys.HatById[id] then
					table.insert(out, id)
				end
			end
			return out
		end
		local function waiting(): any
			return ((save() or {}).waiting or {})[1]
		end

		local function buy(to: number)
			task.spawn(function()
				local ok, why = shop:Buy(pick(), to)
				if not ok then
					UI.Toast({ Text = tostring(why), Icon = "bag", Kind = "bad" })
				end
			end)
		end
		local function choose(to: number)
			local now = gift()
			gift(false)
			if not now or not now.receipt then
				buy(to)
				return
			end
			task.spawn(function()
				local ok, why = shop:Send(now.receipt, to)
				if not ok then
					UI.Toast({ Text = tostring(why), Icon = "gift", Kind = "bad" })
				end
			end)
		end

		-- ─── A box ───────────────────────────────────────────────────────────────

		local function card(one: any): any
			local pictures = {}
			for index, id in one.gives do
				if index <= 3 then
					table.insert(
						pictures,
						ctx:Get("Decor"):Picture(recipe(id), {
							Size = UDim2.fromOffset(50, 46),
							Position = UDim2.fromOffset(({ -4, 44, 20 })[index], ({ 0, 2, 32 })[index]),
							ZIndex = index,
						})
					)
				end
			end
			return UI.Card({
				Name = "Box_" .. one.id,
				Kind = function()
					return if pick() == one.id then "main" else "card"
				end,
				Size = UDim2.fromScale(1, 1),
				Pad = 6,
				Do = function()
					pick(one.id)
					ctx.Stage.Sound:Play("tap")
				end,
				Children = {
					UI.Make("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 78),
						Children = pictures,
					}),
					UI.Make("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 5,
						Children = function()
							return if missing(one) == 0
								then UI.Icon("check", {
									Size = 34,
									AnchorPoint = Vector2.new(0.5, 0),
									Position = UDim2.fromScale(0.5, 0),
								})
								else nil
						end,
					}),
					UI.Text({
						Text = one.name,
						Style = "small",
						On = "card",
						Position = UDim2.new(0, 0, 1, -28),
						Size = UDim2.new(1, 0, 0, 28),
					}),
				},
			})
		end

		-- ─── Who gets it ─────────────────────────────────────────────────────────

		local function people(): any
			local list = {}
			for _, player in Players:GetPlayers() do
				if player ~= ctx.Player then
					table.insert(
						list,
						UI.Button({
							Name = "Friend_" .. player.UserId,
							Text = { "For %s", player.DisplayName },
							Icon = "heart",
							Size = UDim2.fromOffset(164, 48),
							Do = function()
								choose(player.UserId)
							end,
						})
					)
				end
			end
			local alone = #list == 0
			if gift() and gift().receipt then
				table.insert(
					list,
					UI.Button({
						Name = "KeepIt",
						Text = "Keep it",
						Icon = "bag",
						Kind = "plain",
						Size = UDim2.fromOffset(164, 48),
						Do = function()
							choose(0)
						end,
					})
				)
			end
			return UI.Make("ScrollingFrame", {
				Name = "People",
				Position = UDim2.fromOffset(WIDE, 0),
				Size = UDim2.new(1, -WIDE, 1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				ScrollBarThickness = 5,
				Children = {
					UI.Make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 4) }),
					UI.Make("UIListLayout", {
						Padding = UDim.new(0, 8),
						SortOrder = Enum.SortOrder.LayoutOrder,
						Wraps = true,
						FillDirection = Enum.FillDirection.Horizontal,
					}),
					UI.Text({
						Text = if alone then "Nobody else is here right now." else "Who gets it?",
						Style = "head",
						On = "card",
						Align = "left",
						LayoutOrder = -2,
						Size = UDim2.new(1, -70, 0, 46),
					}),
					UI.Round({
						Name = "GiftBack",
						Icon = "arrowLeft",
						LayoutOrder = -1,
						Size = 46,
						Do = function()
							gift(false)
						end,
					}),
					list,
				},
			})
		end

		-- ─── The shelf ───────────────────────────────────────────────────────────

		local function shelf(): any
			local one = waiting()
			local top = if one then 52 else 0
			return UI.Make("Frame", {
				Name = "Boxes",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(WIDE, 0),
				Size = UDim2.new(1, -WIDE, 1, 0),
				Children = {
					if one
						then UI.Button({
							Name = "Waits",
							Text = if one.to > 0
								then { "Your present waits for %s", one.name }
								else "A present waits here for a friend.",
							Icon = "gift",
							Kind = "good",
							Size = UDim2.new(1, -8, 0, 46),
							Position = UDim2.fromOffset(8, 0),
							Do = function()
								gift({ receipt = one.receipt })
							end,
						})
						else nil,
					UI.Make("ScrollingFrame", {
						Name = "Things",
						Position = UDim2.fromOffset(2, top),
						Size = UDim2.new(1, 4, 1, -56 - top),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.new(),
						ScrollingDirection = Enum.ScrollingDirection.Y,
						ScrollBarThickness = 5,
						Children = {
							UI.Make("UIPadding", {
								PaddingLeft = UDim.new(0, 6),
								PaddingRight = UDim.new(0, 10),
								PaddingTop = UDim.new(0, 6),
								PaddingBottom = UDim.new(0, 16),
							}),
							UI.Grid({
								Items = sold,
								Key = function(item)
									return item.id
								end,
								Cell = CELL,
								Build = function(item)
									return card(Live.Untrack(function()
										return item()
									end))
								end,
							}),
						},
					}),
				},
			})
		end

		-- The two ways to have it.
		local function foot(): any
			return UI.Row({
				Name = "Foot",
				Gap = 8,
				Align = "right",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, WIDE + 6, 1, 2),
				Size = UDim2.new(1, -WIDE - 6, 0, 50),
				Children = {
					UI.Button({
						LayoutOrder = 2,
						Name = "ForAFriend",
						Text = "For a friend",
						Icon = "gift",
						Size = UDim2.fromOffset(182, 48),
						Do = function()
							gift({})
						end,
					}),
					UI.Button({
						LayoutOrder = 3,
						Name = "BuyIt",
						Kind = "main",
						Text = function()
							return { "%d Robux", if row() then row().robux else 0 }
						end,
						Busy = function()
							return shop.Buying() ~= false
						end,
						Off = function()
							return if row() and missing(row()) == 0
								then "You have all of this already."
								else nil
						end,
						Size = UDim2.fromOffset(150, 48),
						Do = function()
							buy(0)
						end,
					}),
				},
			})
		end

		local root = UI.Make("Frame", {
			Name = "Shelf",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any = nil
		local function build(): any
			-- Another box starts with its first hat.
			Live.Effect(function()
				pick()
				local running = true
				turn(1)
				task.spawn(function()
					while true do
						task.wait(NEXT)
						if not running then
							return
						end
						turn(turn() + 1)
					end
				end)
				Live.Cleanup(function()
					running = false
				end)
			end)
			return UI.Panel({
				Name = "Panel",
				Title = "Shop",
				Icon = "bag",
				Scroll = false,
				Children = {
					ctx:Get("Toys"):Stand({
						Line = model,
						Hat = function()
							local list = hats()
							return list[(turn() - 1) % math.max(1, #list) + 1]
						end,
						Size = UDim2.new(0, WIDE, 1, 0),
						Tall = 184,
						Zoom = 0.68,
					}),
					UI.Make("Frame", {
						Name = "Page",
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						Children = function()
							local friend = gift()
							if friend then
								return Live.Untrack(people)
							end
							return { shelf(), Live.Untrack(foot) }
						end,
					}),
				},
			})
		end
		return {
			Root = root,
			Open = function(params: any)
				local first = Live.Untrack(sold)[1]
				if params and params.id then
					pick(params.id)
				elseif not Rules.row(pick()) and first then
					pick(first.id)
				end
				gift(false)
				model(ctx:Get("Toys"):First())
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
