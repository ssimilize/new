--[[
	Road: a path of stones from left to right, a thing beside each. The free side lies below the path; the second side above it, and only
	while the shop is there. A tap looks at a thing: a hat goes onto an own pet, anything else stands there large. What has been reached
	is taken with the big button. Older seasons are pages above: they stay walkable for ever.
]]

local replicated = game:GetService("ReplicatedStorage")
local Decor = require(replicated.Content.Decor)
local Live = require(replicated.Packages.Live)
local Rules = require(replicated.Systems.Season.Rules)
local Seasons = require(replicated.Content.Seasons)
local Toys = require(replicated.Content.Toys)

local WIDE = 148 -- the thing she looks at
local STEP = 104 -- from stone to stone
local CARD = Vector2.new(92, 72)
local TALL = Vector2.new(96, 112) -- without the second side
local STONE = 40
local AHEAD, BEHIND = Color3.fromRGB(231, 216, 190), Color3.fromRGB(255, 196, 46)

local function recipe(id: string): string
	local world, name = string.match(id, "^(%a+)_(.+)$")
	return world .. "/" .. (if Toys.HatById[id] then "hat" else "toy") .. "_" .. name
end

local function row(id: string): any
	return Decor.ById[id] or Toys.HatById[id] or Toys.ById[id]
end

return {
	Build = function(ctx: any)
		local UI = ctx.UI
		local save = ctx:Use("profile.Season")
		local open = ctx:Use("session.Season.open")
		local page = Live.Value(Seasons.List[1].id)
		local model = Live.Value(false)
		local pick = Live.Value({ stop = 1, side = "free" })
		local busy = Live.Value(false)
		local system = ctx:Get("Season")

		local function season(): any
			return Seasons.ById[page()]
		end
		local function walk(): any
			return ((save() or {}).walks or {})[page()] or Rules.new()
		end
		local function shop(): any
			return ctx:Get("Shop")
		end
		local function product(): string
			return "season_" .. page()
		end
		-- The second side is shown to whoever has it or can have it.
		local function both(): boolean
			local Shop = shop()
			return walk().more or (Shop ~= nil and Shop:Price(product()) ~= nil)
		end
		local function thing(): string
			local stop = season().stops[pick().stop] or season().stops[1]
			return stop[pick().side]
		end
		local function took(stop: number, side: string): boolean
			return (walk().took or {})[Rules.key(side, stop)] == true
		end
		local function ready(stop: number, side: string): boolean
			return walk().points >= season().stops[stop].at
				and not took(stop, side)
				and (side == "free" or walk().more)
		end
		local function bad(why: any)
			UI.Toast({ Text = tostring(why), Icon = "calendar", Kind = "bad" })
		end

		-- ─── What the big button does ────────────────────────────────────────────

		local function run(fn: () -> ())
			if busy() then
				return
			end
			busy(true)
			task.spawn(function()
				fn()
				busy(false)
			end)
		end
		local function take()
			run(function()
				local now = pick()
				local ok, why = system:Take(page(), now.stop, now.side)
				if ok then
					ctx.Stage.Sound:Play("unlock")
					ctx.Stage.Fx:Confetti()
					ctx.Stage.Buzz("medium")
				else
					bad(why)
				end
			end)
		end
		-- What she has goes straight to where it is used.
		local function use()
			local id = thing()
			if Decor.ById[id] then
				ctx.Router:Close("Road")
				ctx:Get("Decor"):Arrange(id)
			elseif Toys.HatById[id] then
				run(function()
					local ok, why = ctx:Get("Toys"):Wear(model(), id)
					if ok then
						ctx.Stage.Sound:Play("toggle")
					else
						bad(why)
					end
				end)
			else
				ctx.Router:Close("Road")
				ctx:Get("Toys"):Play("toy", id)
			end
		end

		local function action(): any
			local now = pick()
			local stop = season().stops[now.stop]
			if took(now.stop, now.side) then
				local id = thing()
				if Toys.HatById[id] and not model() then
					return nil
				end
				return UI.Button({
					Name = "UseIt",
					Text = if Decor.ById[id] then "Place" elseif Toys.HatById[id] then "Put it on" else "Play",
					Icon = if Decor.ById[id] then "hand" elseif Toys.HatById[id] then "crown" else "ring",
					Busy = busy,
					Size = UDim2.fromOffset(170, 48),
					Do = use,
				})
			elseif ready(now.stop, now.side) then
				return UI.Button({
					Name = "TakeIt",
					Text = "Take it!",
					Icon = "gift",
					Kind = "main",
					Wants = true,
					Busy = busy,
					Size = UDim2.fromOffset(170, 48),
					Do = take,
				})
			elseif now.side == "more" and not walk().more then
				return UI.Button({
					Name = "BothSides",
					Text = "Both sides",
					Icon = "bag",
					Kind = "main",
					Size = UDim2.fromOffset(190, 48),
					Do = function()
						shop():Open(product())
					end,
				})
			end
			return UI.Text({
				Name = "HowFar",
				Text = { "%d more flights or wishes", stop.at - walk().points },
				Style = "small",
				On = "card",
				Align = "right",
				Size = UDim2.fromOffset(190, 48),
			})
		end

		-- ─── The path ────────────────────────────────────────────────────────────

		local function card(index: number, side: string, size: Vector2, y: number): any
			local id = season().stops[index][side]
			return UI.Card({
				Name = "Stop_" .. side .. index,
				Kind = function()
					return if pick().stop == index and pick().side == side then "main" else "card"
				end,
				Size = UDim2.fromOffset(size.X, size.Y),
				Position = UDim2.fromOffset(8 + (index - 1) * STEP + (STEP - 12 - size.X) / 2, y),
				Pad = 5,
				Wants = function()
					return ready(index, side)
				end,
				Do = function()
					pick({ stop = index, side = side })
					ctx.Stage.Sound:Play("tap")
				end,
				Children = {
					ctx:Get("Decor"):Picture(if Decor.ById[id] then id else recipe(id), {
						Size = UDim2.fromScale(1, 1),
						Shape = size.X / size.Y,
					}),
					UI.Make("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 4,
						Children = function()
							local icon = if took(index, side)
								then "check"
								elseif ready(index, side) then "gift"
								elseif side == "more" and not walk().more then "lock"
								else nil
							return icon
								and UI.Icon(icon, {
									Size = 26,
									AnchorPoint = Vector2.new(1, 1),
									Position = UDim2.new(1, 4, 1, 4),
								})
						end,
					}),
				},
			})
		end

		-- The path itself: a band that fills, and a stone at each stop with the number of steps that lead there.
		local function path(y: number): { any }
			local stops = season().stops
			local out = {}
			local function middle(index: number): number
				return 8 + (index - 1) * STEP + (STEP - 12) / 2
			end
			local function share(): number
				local points = walk().points
				local before, from = 0, 0
				for index, stop in stops do
					if points < stop.at then
						local part = (points - before) / (stop.at - before)
						return from + (middle(index) - from) * part
					end
					before, from = stop.at, middle(index)
				end
				return from + STEP / 2
			end
			local function band(name: string, colour: Color3, wide: any, z: number)
				table.insert(
					out,
					UI.Make("Frame", {
						Name = name,
						BorderSizePixel = 0,
						BackgroundColor3 = colour,
						ZIndex = z,
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.fromOffset(0, y),
						Size = wide,
						Children = { UI.Make("UICorner", { CornerRadius = UDim.new(1, 0) }) },
					})
				)
			end
			band("Way", AHEAD, UDim2.fromOffset(middle(#stops) + STEP / 2, 14), 1)
			band("Walked", BEHIND, function()
				return UDim2.fromOffset(math.max(14, share()), 14)
			end, 2)
			for index, stop in stops do
				table.insert(
					out,
					UI.Make("Frame", {
						Name = "Stone" .. index,
						BorderSizePixel = 0,
						ZIndex = 3,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromOffset(middle(index), y),
						Size = UDim2.fromOffset(STONE, 28),
						BackgroundColor3 = function()
							return if walk().points >= stop.at then BEHIND else AHEAD
						end,
						Children = {
							UI.Make("UICorner", { CornerRadius = UDim.new(1, 0) }),
							UI.Text({
								Text = tostring(stop.at),
								Raw = true,
								Style = "small",
								On = "card",
								Size = UDim2.fromScale(1, 1),
							}),
						},
					})
				)
			end
			-- Where she is: a paw that has walked this far.
			table.insert(
				out,
				UI.Icon("paw", {
					Name = "Here",
					Size = 30,
					ZIndex = 5,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = function()
						return UDim2.fromOffset(math.max(16, share()), y - 4)
					end,
				})
			)
			return out
		end

		local function road(): any
			local two = both()
			local stops = season().stops
			local children = {}
			for index in stops do
				if two then
					table.insert(children, card(index, "more", CARD, 6))
					table.insert(children, card(index, "free", CARD, 6 + CARD.Y + 34))
				else
					table.insert(children, card(index, "free", TALL, 8))
				end
			end
			for _, one in path(if two then 6 + CARD.Y + 17 else 8 + TALL.Y + 24) do
				table.insert(children, one)
			end
			-- Opens where she is, not at the start.
			local now = Rules.stop(season(), walk().points)
			return UI.Make("ScrollingFrame", {
				Name = "Way",
				Position = UDim2.fromOffset(WIDE + 2, 0),
				Size = UDim2.new(1, -WIDE + 4, 1, -52),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.fromOffset(#stops * STEP + 14, 0),
				CanvasPosition = Vector2.new(math.max(0, (now - 1) * STEP), 0),
				ScrollingDirection = Enum.ScrollingDirection.X,
				ScrollBarThickness = 5,
				Children = children,
			})
		end

		-- ─── The thing she looks at ──────────────────────────────────────────────

		local function look(): any
			local id = thing()
			if Toys.HatById[id] then
				return ctx:Get("Toys"):Stand({
					Line = model,
					Hat = function()
						return thing()
					end,
					Size = UDim2.new(0, WIDE, 1, 0),
					Tall = 184,
					Zoom = 0.68,
				})
			end
			return ctx:Get("Decor"):Picture(if Decor.ById[id] then id else recipe(id), {
				Size = UDim2.new(0, WIDE - 8, 1, -40),
				Shape = 0.85,
			})
		end

		local function foot(): any
			return UI.Make("Frame", {
				Name = "Foot",
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, WIDE + 10, 1, 2),
				Size = UDim2.new(1, -WIDE - 10, 0, 50),
				Children = {
					UI.Text({
						Name = "What",
						Style = "head",
						On = "card",
						Align = "left",
						Size = UDim2.new(1, -196, 1, 0),
						Text = function()
							return row(thing()).name
						end,
					}),
					UI.Make("Frame", {
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.fromScale(1, 0),
						Size = UDim2.new(0, 190, 1, 0),
						Children = {
							UI.Make("UIListLayout", {
								HorizontalAlignment = Enum.HorizontalAlignment.Right,
								VerticalAlignment = Enum.VerticalAlignment.Center,
							}),
							UI.Make("Frame", {
								BackgroundTransparency = 1,
								Size = UDim2.fromScale(1, 1),
								Children = {
									function()
										return action()
									end,
								},
							}),
						},
					}),
				},
			})
		end

		-- Another road: her steps go there from now on.
		local function pages(): any
			local list = {}
			for _, id in open() or {} do
				table.insert(list, { id = id, text = Seasons.ById[id].name, icon = Seasons.ById[id].icon })
			end
			if #list < 2 then
				return nil
			end
			return UI.Tabs({
				Name = "Seasons",
				Value = page,
				Tabs = list,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -36, 0, -50),
				Size = UDim2.fromOffset(280, 46),
			})
		end

		local root = UI.Make("Frame", {
			Name = "Road",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any = nil
		-- The first thing that waits, else the next one to reach.
		local function first(): any
			local mine, two = walk(), both()
			for index in season().stops do
				for _, side in { "free", "more" } do
					if ready(index, side) and (side == "free" or two) then
						return { stop = index, side = side }
					end
				end
			end
			return { stop = math.min(#season().stops, Rules.stop(season(), mine.points) + 1), side = "free" }
		end
		local function build(): any
			local shown = false
			Live.Effect(function()
				local id = page()
				Live.Untrack(function()
					pick(first())
					if shown and (save() or {}).now ~= id then
						task.spawn(function()
							local ok, why = system:Walk(id)
							if not ok then
								bad(why)
							end
						end)
					end
					shown = true
				end)
			end)
			return UI.Panel({
				Name = "Panel",
				Title = "Season",
				Icon = "calendar",
				Scroll = false,
				Children = {
					pages,
					function()
						return look()
					end,
					function()
						page()
						both()
						return Live.Untrack(road)
					end,
					foot(),
				},
			})
		end
		return {
			Root = root,
			Open = function(params: any)
				local wanted = params and params.id or (save() or {}).now
				page(if Seasons.ById[wanted] then wanted else Seasons.List[1].id)
				model(ctx:Get("Toys"):First())
				pick(first())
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
