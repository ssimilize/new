--[[
	Chest: all things for the ranch, world by world, as they look. One tap on a card: what lies in the chest goes into the hand,
	what does not is bought with hearts and goes into the hand at once. Shut worlds show outlines, so there is something to fly for.
]]

local replicated = game:GetService("ReplicatedStorage")
local Config = require(replicated.Systems.Decor.Config)
local Decor = require(replicated.Content.Decor)
local Live = require(replicated.Packages.Live)
local Rules = require(replicated.Systems.Decor.Rules)
local Worlds = require(replicated.Content.Worlds)

local Picture = require(game:GetService("ReplicatedStorage").Systems.Decor.World.Picture)

local CELL = Vector2.new(112, 142)
local ICONS = {
	toon = "leaf",
	jelly = "drop",
	clay = "hammer",
	plush = "heart",
	foil = "candy",
	painted = "rainbow",
	film = "camera",
	fluff = "snow",
	moon = "moon",
}

return {
	Build = function(ctx: any)
		local UI = ctx.UI
		local owned = ctx:Use("profile.Decor.owned")
		local placed = ctx:Use("profile.Decor.placed")
		local spent = ctx:Use("profile.Decor.spent")
		local pets = ctx:Use("profile.Pets.pets")
		local highest = ctx:Use("profile.Worlds.open")
		local world = Live.Value("toon")
		local busy = Live.Value(false)

		local function hearts(): number
			return Rules.hearts(pets() or {}, spent() or 0)
		end
		local function has(id: string): number
			return (owned() or {})[id] or 0
		end
		-- What of it lies in the chest.
		local function left(id: string): number
			return math.max(0, has(id) - Rules.count(placed() or {}, id))
		end
		local function open(id: string): boolean
			return Rules.open(id, highest() or 1)
		end

		local function take(id: string)
			ctx.Router:Close("Chest")
			ctx:Get("Decor"):Arrange(id)
		end
		local function press(id: string)
			if busy() then
				return
			end
			if left(id) > 0 then
				take(id)
				return
			end
			busy(true)
			task.spawn(function()
				local ok, why = ctx:Get("Decor"):Buy(id, has(id))
				busy(false)
				if ok then
					ctx.Stage.Sound:Play("unlock", { pitch = 1.1 })
					take(id)
				else
					UI.Toast({ Text = tostring(why), Icon = "heart", Kind = "bad" })
				end
			end)
		end

		local function card(row: any): any
			local id = row.id
			local function shut(): boolean
				return row.hearts > 0 and not open(id)
			end
			return UI.Card({
				Name = "Piece_" .. id,
				Size = UDim2.fromScale(1, 1),
				Pad = 6,
				Badge = function()
					local count = left(id)
					return if count > 0 then count else nil
				end,
				Off = function()
					if row.hearts == 0 then
						return if left(id) == 0 then "It stands on your ranch." else nil
					elseif shut() then
						return "Fly to its world first."
					elseif left(id) == 0 and has(id) >= Config.OWNED then
						return "Your chest is full of those."
					elseif left(id) == 0 and hearts() < row.hearts then
						return "Wishes and pats bring more hearts."
					end
					return nil
				end,
				Do = function()
					press(id)
				end,
				Children = {
					Picture(ctx, id, { Size = UDim2.new(1, 0, 0, 78), Shape = 1.28, Shadow = shut }),
					UI.Text({
						Text = row.name,
						Style = "small",
						On = "card",
						Position = UDim2.fromOffset(0, 77),
						Size = UDim2.new(1, 0, 0, 28),
					}),
					UI.Row({
						Gap = 2,
						Position = UDim2.new(0, 0, 1, -26),
						Size = UDim2.new(1, 0, 0, 24),
						Children = function()
							if shut() then
								return { UI.Icon("lock", { Size = 24 }) }
							elseif left(id) > 0 then
								return {
									UI.Icon("hand", { Size = 22, LayoutOrder = 1 }),
									UI.Text({
										Text = "Place",
										Style = "body",
										On = "card",
										LayoutOrder = 2,
										Size = UDim2.fromOffset(62, 24),
									}),
								}
							end
							if row.hearts == 0 then
								return { UI.Icon("check", { Size = 24 }) }
							end
							return {
								UI.Icon("heart", { Size = 22, LayoutOrder = 1 }),
								UI.Text({
									Text = tostring(row.hearts),
									Raw = true,
									Style = "head",
									On = "card",
									LayoutOrder = 2,
									Size = UDim2.fromOffset(30, 24),
								}),
							}
						end,
					}),
				},
			})
		end

		-- What the road of a season gave her: a page of its own as soon as there is something on it.
		local function found(): { any }
			local list = {}
			for _, row in Decor.Season do
				if has(row.id) > 0 then
					table.insert(list, row)
				end
			end
			return list
		end
		local function tabs(): { any }
			local list = {}
			for _, one in Worlds.List do
				table.insert(list, { id = one.id, icon = ICONS[one.id] })
			end
			if #Live.Untrack(found) > 0 then
				table.insert(list, { id = "season", icon = "calendar" })
			end
			return list
		end
		local root = UI.Make("Frame", {
			Name = "Chest",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any = nil
		local function build(): any
			return UI.Panel({
				Name = "Panel",
				Title = "Chest",
				Icon = "bag",
				Scroll = false,
				Children = {
					-- Beside the title: a phone has room for the things then.
					UI.Stars({
						Value = hearts,
						Icon = "heart",
						Width = 96,
						Position = UDim2.fromOffset(142, -44),
					}),
					UI.Button({
						Text = "Move things",
						Icon = "hand",
						Name = "MoveThings",
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -36, 0, -50),
						Size = UDim2.fromOffset(176, 46),
						Do = function()
							ctx.Router:Close("Chest")
							ctx:Get("Decor"):Arrange()
						end,
					}),
					UI.Tabs({ Value = world, Tabs = tabs(), Size = UDim2.new(1, 0, 0, 46) }),
					UI.Make("ScrollingFrame", {
						Name = "Things",
						Position = UDim2.fromOffset(-4, 52),
						Size = UDim2.new(1, 8, 1, -46),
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
							UI.Make("Frame", {
								Name = "Page",
								BackgroundTransparency = 1,
								AutomaticSize = Enum.AutomaticSize.Y,
								Size = UDim2.fromScale(1, 0),
								Children = function()
									local list = {}
									local page = world()
									if page == "season" then
										list = Live.Untrack(found)
									end
									for _, row in Decor.List do
										if row.world == page then
											table.insert(list, row)
										end
									end
									return Live.Untrack(function()
										return UI.Grid({
											Items = function()
												return list
											end,
											Key = function(row)
												return row.id
											end,
											Cell = CELL,
											Build = function(row)
												return card(Live.Untrack(function()
													return row()
												end))
											end,
										})
									end)
								end,
							}),
						},
					}),
				},
			})
		end
		return {
			Root = root,
			Open = function(params: any)
				if params and params.world then
					world(params.world)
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
