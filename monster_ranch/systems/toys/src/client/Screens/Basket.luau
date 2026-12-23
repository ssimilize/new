--[[
	Basket: food, toys, hats and trails, as they look. One tap on a food or a toy and it is in the hand, on the grass. Hats are tried
	on: one pet stands there as a model and wears what is tapped. What is missing costs hearts, once.
]]

local replicated = game:GetService("ReplicatedStorage")
local DecorRules = require(replicated.Systems.Decor.Rules)
local Foods = require(replicated.Content.Foods)
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Live = require(replicated.Packages.Live)
local Rules = require(replicated.Systems.Toys.Rules)
local Toys = require(replicated.Content.Toys)
local Trails = require(replicated.Content.Trails)

local Hats = require(script.Parent.Parent.World.Hats)

local CELL = Vector2.new(112, 138)
local TABS = {
	{ id = "food", icon = "bowl", text = "Food" },
	{ id = "toy", icon = "ring", text = "Toys" },
	{ id = "hat", icon = "crown", text = "Hats" },
	{ id = "trail", icon = "comet", text = "Trails" },
}
local LIST = { food = Foods.List, toy = Toys.Toys, hat = Toys.Hats, trail = Trails.List }
local TALLEST = 150 -- pixels of the picture of the model

local function recipe(kind: string, row: any): string
	return row.world
		.. "/"
		.. kind
		.. "_"
		.. (if kind == "food" then row.id else string.sub(row.id, #row.world + 2))
end

return {
	Build = function(ctx: any)
		local UI = ctx.UI
		local save = ctx:Use("profile.Toys")
		local pets = ctx:Use("profile.Pets.pets")
		local loved = ctx:Use("profile.Decor.loved")
		local highest = ctx:Use("profile.Worlds.open")
		local tab = Live.Value("food")
		local model = Live.Value(false) -- the line that tries hats on
		local busy = Live.Value(false)
		local system = function()
			return ctx:Get("Toys")
		end
		local function hearts(): number
			local Decor = ctx:Get("Decor")
			return if Decor then Decor:Hearts() else 0
		end
		local function open(kind: string, row: any): boolean
			local now = highest() or 1
			return if kind == "food" then DecorRules.grows(row.id, now) else Rules.open(row.id, now)
		end
		local function has(kind: string, row: any): boolean
			return kind == "food" or Rules.has(save() or {}, row.id)
		end
		local function lines(): { string }
			local list = {}
			for line, pet in pets() or {} do
				if Lines.ById[line] then
					table.insert(list, { line = line, eaten = pet.eaten or 0 })
				end
			end
			table.sort(list, function(a, b)
				return if a.eaten == b.eaten then a.line < b.line else a.eaten > b.eaten
			end)
			local out = {}
			for index, one in list do
				out[index] = one.line
			end
			return out
		end
		local function worn(): string?
			local line = model()
			return line and ((save() or {}).worn or {})[line]
		end
		local function on(kind: string, row: any): boolean
			if kind == "hat" then
				return worn() == row.id
			end
			return kind == "trail" and (save() or {}).trail == row.id
		end

		-- ─── Tapped ──────────────────────────────────────────────────────────────

		local function use(kind: string, row: any)
			if kind == "food" or kind == "toy" then
				ctx.Router:Close("Basket")
				system():Play(kind, row.id)
				return
			end
			local ok, why
			if kind == "hat" then
				ok, why = system():Wear(model(), if worn() == row.id then "none" else row.id)
			else
				ok, why = system():Trail(if on("trail", row) then "none" else row.id)
			end
			if ok then
				ctx.Stage.Sound:Play("toggle")
				ctx.Stage.Buzz("light")
			else
				UI.Toast({ Text = tostring(why), Icon = "bag", Kind = "bad" })
			end
		end
		local function press(kind: string, row: any)
			if busy() then
				return
			end
			busy(true)
			task.spawn(function()
				local ok, why = true, nil
				if not has(kind, row) then
					ok, why = system():Buy(row.id)
					if ok then
						ctx.Stage.Sound:Play("unlock", { pitch = 1.1 })
					else
						UI.Toast({ Text = tostring(why), Icon = "heart", Kind = "bad" })
					end
				end
				if ok then
					use(kind, row)
				end
				busy(false)
			end)
		end

		-- ─── A card ──────────────────────────────────────────────────────────────

		local function ribbon(row: any, shut: any): any
			local bands = {}
			for index, one in row.ribbons or { { colour = row.colour } } do
				table.insert(
					bands,
					UI.Make("Frame", {
						BorderSizePixel = 0,
						LayoutOrder = index,
						Size = UDim2.new(1, 0, 0, if row.ribbons then 44 / #row.ribbons else 20),
						BackgroundColor3 = function()
							return if shut() then Color3.fromRGB(70, 74, 112) else one.colour
						end,
						Children = {
							UI.Make("UIGradient", { Transparency = NumberSequence.new(1, 0) }),
						},
					})
				)
			end
			return UI.Make("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 74),
				Children = {
					UI.Make("Frame", {
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 2, 0.5, 0),
						Size = UDim2.new(1, -34, 0, 44),
						Rotation = -9,
						Children = {
							UI.Make("UIListLayout", {
								VerticalAlignment = Enum.VerticalAlignment.Center,
								SortOrder = Enum.SortOrder.LayoutOrder,
							}),
							bands,
						},
					}),
					UI.Icon("star", {
						Size = 34,
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, 0, 0.5, -8),
						Shadow = shut,
					}),
				},
			})
		end

		local function card(kind: string, row: any): any
			local function shut(): boolean
				return not open(kind, row)
			end
			local picture
			if kind == "trail" then
				picture = ribbon(row, shut)
			else
				picture = ctx:Get("Decor"):Picture(
					recipe(kind, row),
					{ Size = UDim2.new(1, 0, 0, 76), Shape = 1.28, Shadow = shut }
				)
			end
			return UI.Card({
				Name = "Toy_" .. row.id,
				Size = UDim2.fromScale(1, 1),
				Pad = 6,
				-- How many pets are known to love this food best.
				Badge = function()
					local count = 0
					for _, food in if kind == "food" then loved() or {} else {} do
						count += if food == row.id then 1 else 0
					end
					return if count > 0 then count else nil
				end,
				Off = function()
					if shut() then
						return "Fly to its world first."
					elseif not has(kind, row) and hearts() < row.hearts then
						return "Wishes and pats bring more hearts."
					end
					return nil
				end,
				Do = function()
					press(kind, row)
				end,
				Children = {
					picture,
					UI.Text({
						Text = row.name,
						Style = "small",
						On = "card",
						Position = UDim2.fromOffset(0, 75),
						Size = UDim2.new(1, 0, 0, 28),
					}),
					UI.Row({
						Gap = 2,
						Align = "center",
						Position = UDim2.new(0, 0, 1, -24),
						Size = UDim2.new(1, 0, 0, 24),
						Children = function()
							if shut() then
								return { UI.Icon("lock", { Size = 22 }) }
							elseif on(kind, row) then
								return { UI.Icon("check", { Size = 24 }) }
							elseif has(kind, row) then
								return {
									UI.Icon(
										if kind == "hat"
											then "crown"
											elseif kind == "trail" then "comet"
											else "hand",
										{ Size = 22 }
									),
								}
							end
							return {
								UI.Icon("heart", { Size = 22, LayoutOrder = 1 }),
								UI.Text({
									Text = tostring(row.hearts),
									Raw = true,
									Style = "head",
									On = "card",
									LayoutOrder = 2,
									Size = UDim2.fromOffset(34, 24),
								}),
							}
						end,
					}),
				},
			})
		end

		-- ─── The model ───────────────────────────────────────────────────────────

		local function step(by: number)
			local list = Live.Untrack(lines)
			local index = table.find(list, model()) or 1
			model(list[(index - 1 + by) % #list + 1] or false)
			ctx.Stage.Sound:Play("page")
		end
		local function portrait(): any
			local line = model()
			if not line then
				return nil
			end
			return Live.Untrack(function()
				local pet = (pets() or {})[line]
				local kg = Laws.kg(pet.eaten or 0, pet.rank)
				local frame, critter =
					ctx.Critters.Portrait(line, Laws.form(kg), { coat = pet.coat or nil, zoom = 0.8 })
				frame.Name = "Model"
				local off: any = nil
				Live.Effect(function()
					local id = worn()
					Live.Untrack(function()
						if off then
							off()
							off = nil
							critter:Squash(0.12)
						end
						if id then
							off = Hats.put(ctx, critter, id)
							critter:Do("proud")
						end
					end)
				end)
				Live.Scope(function()
					Live.Cleanup(function()
						if off then
							off()
						end
						frame:Destroy()
					end)
				end)
				return frame
			end)
		end
		local function stand(): any
			return UI.Make("Frame", {
				Name = "Stand",
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 148, 1, -54),
				Position = UDim2.fromOffset(0, 54),
				Children = {
					UI.Make("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, TALLEST),
						Children = portrait,
					}),
					UI.Round({
						Name = "HatBack",
						Icon = "arrowLeft",
						Size = 46,
						Position = UDim2.new(0, 0, 1, -50),
						Do = function()
							step(-1)
						end,
					}),
					UI.Round({
						Name = "HatNext",
						Icon = "arrowRight",
						Size = 46,
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, 0, 1, -50),
						Do = function()
							step(1)
						end,
					}),
				},
			})
		end

		local function page(kind: string): any
			return UI.Make("ScrollingFrame", {
				Name = "Things",
				Position = UDim2.fromOffset(if kind == "hat" then 148 else -4, 52),
				Size = UDim2.new(1, if kind == "hat" then -140 else 8, 1, -46),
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
						PaddingTop = UDim.new(0, 10),
						PaddingBottom = UDim.new(0, 30),
					}),
					UI.Grid({
						Items = function()
							return LIST[kind]
						end,
						Key = function(row)
							return row.id
						end,
						Cell = CELL,
						Build = function(row)
							return card(
								kind,
								Live.Untrack(function()
									return row()
								end)
							)
						end,
					}),
				},
			})
		end

		local root = UI.Make("Frame", {
			Name = "Basket",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any = nil
		local function build(): any
			return UI.Panel({
				Name = "Panel",
				Title = "Toy basket",
				Icon = "bag",
				Scroll = false,
				Children = {
					UI.Stars({
						Value = hearts,
						Icon = "heart",
						Width = 96,
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -36, 0, -44),
					}),
					UI.Tabs({ Value = tab, Tabs = TABS, Size = UDim2.new(1, 0, 0, 46) }),
					UI.Make("Frame", {
						Name = "Page",
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						Children = function()
							local kind = tab()
							return Live.Untrack(function()
								return if kind == "hat" then { stand(), page(kind) } else { page(kind) }
							end)
						end,
					}),
				},
			})
		end
		return {
			Root = root,
			Open = function(params: any)
				if params and params.tab then
					tab(params.tab)
				end
				if not model() or not (pets() or {})[model()] then
					model(lines()[1] or false)
				end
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
