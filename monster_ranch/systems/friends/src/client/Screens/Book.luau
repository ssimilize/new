--[[
	Book: 36 families in nine stuffs, 324 patches. One page for each land with the four families at home there: a chalk outline until
	one of them is your friend, then felt; the hearts of the family; and nine little patches, one for each stuff you have it in.
	A patch wears a band in the colour of every coat she has had it in there: with all ten it shimmers like a rainbow.
	What it is known by stands beside it from the first day: that is how one finds it. The families of a land that is not open yet
	are grey shadows, until a guest or an egg has brought one. Behind the lands: the nine tricks of the nine stuffs (NUMBERS.md 20.9), which
	glow when she knows them all, and the weathers she has made (Hud:Weather).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Live = require(ReplicatedStorage.Packages.Live)
local Stuffs = require(ReplicatedStorage.Content.Stuffs)
local Worlds = require(ReplicatedStorage.Content.Worlds)

local WIDE, HIGH = 548, 304
local LEAVE = 0.25
local MORE = { "tricks", "weather" } -- the last two pages: what she knows, and what she has made
local CARD = Vector2.new(173, 66) -- from one trick to the next
local GOLD = Color3.fromRGB(255, 214, 92)
local ALL = #Lines.List * #Stuffs.List

-- The colours of a page: its stuff first, then each coat that is in it (bit 0 = the plain coat, then content/Coats).
local function bands(base: Color3, page: number): ColorSequence
	local list = { base }
	for index, coat in Coats.List do
		if bit32.btest(page, 2 ^ index) then
			table.insert(list, coat.colour)
		end
	end
	local keys = {}
	for i, colour in list do
		table.insert(keys, ColorSequenceKeypoint.new(if #list == 1 then 0 else (i - 1) / (#list - 1), colour))
	end
	if #keys == 1 then
		table.insert(keys, ColorSequenceKeypoint.new(1, base))
	end
	return ColorSequence.new(keys)
end

return {
	Build = function(ctx)
		local UI = ctx.UI
		local Make = UI.Make
		local Kit = ctx:Get("Hud").Kit
		local Hud = ctx:Get("Hud")
		local Friends = ctx:Get("Friends")
		local ring, clouds = ctx:Use("profile.Ring"), ctx:Use("profile.Clouds")
		local land = Live.Value("toon")
		local save = ctx:Use("profile.Friends")
		local far: { [string]: string } = {}

		local function book(): any
			return (save() or {}).book or {}
		end
		local function has(line: string): boolean
			local mine = book()
			for _, stuff in Stuffs.List do
				if mine[line .. "_" .. stuff.id] then
					return true
				end
			end
			return false
		end

		local function family(index: number, line: any, open: boolean): any
			local x, y = (index - 1) % 2 * 256, (index - 1) // 2 * 98
			local patches, hearts = {}, {}
			for i, stuff in Stuffs.List do
				local world = Worlds.ById[stuff.land]
				local function mine(): boolean
					return book()[line.id .. "_" .. stuff.id] ~= nil
				end
				table.insert(
					patches,
					Make("Frame", {
						Name = "Stuff_" .. stuff.id,
						Position = UDim2.fromOffset((i - 1) * 17, 0),
						Size = UDim2.fromOffset(14, 14),
						BackgroundColor3 = Color3.new(1, 1, 1),
						BackgroundTransparency = function()
							return if mine() then 0 else 0.82
						end,
						Children = {
							Make("UICorner", { CornerRadius = UDim.new(0, 4) }),
							Make("UIGradient", {
								Rotation = 45,
								Color = function()
									return bands(world.colours.base, book()[line.id .. "_" .. stuff.id] or 0)
								end,
							}),
							Make("UIStroke", {
								Thickness = 1.5,
								Color = function()
									return Kit.Stuff().page.text
								end,
								Transparency = function()
									return if mine() then 0.2 else 0.65
								end,
							}),
						},
					})
				)
			end
			local _, need = Friends:Trust(line.id)
			for i = 1, need do
				table.insert(
					hearts,
					Kit.Icon("heart", {
						Size = 15,
						On = "page",
						Chalk = function()
							save()
							return (Friends:Trust(line.id)) < i
						end,
						Position = UDim2.fromOffset((i - 1) * 16, 0),
					})
				)
			end
			return Make("Frame", {
				Name = "Family_" .. line.id,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(x, y),
				Size = UDim2.fromOffset(250, 96),
				Children = {
					Kit.Outline({
						Line = line.id,
						Form = 3,
						Size = 78,
						State = function()
							return if has(line.id) then "now" elseif open then "chalk" else "no"
						end,
						Position = UDim2.fromOffset(0, 2),
					}),
					Kit.Text({
						Name = "Called",
						Raw = true,
						Text = line.name,
						Align = "left",
						Position = UDim2.fromOffset(86, 0),
						Size = UDim2.fromOffset(160, 22),
					}),
					Make("Frame", {
						Name = "Hearts",
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(39 - need * 8, 80), -- under the figure: names are long
						Size = UDim2.fromOffset(need * 16, 15),
						Children = hearts,
					}),
					Kit.Text({
						Name = "Known",
						Text = if open or has(line.id)
							then far[line.id] or "Not met yet"
							else "Still under its cloud",
						Style = "small",
						Align = "left",
						Top = true,
						Position = UDim2.fromOffset(86, 21),
						Size = UDim2.fromOffset(166, 54),
						Children = {},
					}),
					Make("Frame", {
						Name = "Patches",
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(86, 78),
						Size = UDim2.fromOffset(153, 14),
						Children = patches,
					}),
				},
			})
		end

		local function knows(stuff: string): boolean
			return ((ring() or {}).tricks or {})[stuff] == true
		end
		local function wise(): boolean
			for _, stuff in Stuffs.List do
				if not knows(stuff.id) then
					return false
				end
			end
			return true
		end

		local extra = {
			tricks = function(): any
				local cards = {
					Make("Frame", {
						Name = "Glow",
						Position = UDim2.fromOffset(-8, -8),
						Size = UDim2.fromOffset(524, 206),
						BackgroundColor3 = GOLD,
						BackgroundTransparency = 0.45,
						Visible = wise,
						Children = { Make("UICorner", { CornerRadius = UDim.new(0, 18) }) },
					}),
				}
				for i, stuff in Stuffs.List do
					local card = Hud:TrickCard({
						Stuff = stuff.id,
						Known = function()
							return knows(stuff.id)
						end,
					})
					card.Position = UDim2.fromOffset((i - 1) % 3 * CARD.X, (i - 1) // 3 * CARD.Y)
					card.ZIndex = 2
					table.insert(cards, card)
				end
				return cards
			end,
			weather = function(): any
				return {
					Hud:Weather({
						Made = function()
							return (clouds() or {}).made or {}
						end,
						Thanks = function()
							return (clouds() or {}).thanks or 0
						end,
					}),
				}
			end,
		}
		local face = {
			tricks = function()
				return Kit.Icon("question", {
					Size = 30,
					On = "page",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
				})
			end,
			weather = function()
				return Kit.Cloud({
					Size = 34,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
				})
			end,
		}

		local function page(): any
			local tabs = {}
			for index, id in MORE do
				table.insert(
					tabs,
					Make("TextButton", {
						Name = "Page_" .. id,
						Text = "",
						BackgroundTransparency = function()
							return if land() == id then 0.8 else 1
						end,
						BackgroundColor3 = GOLD,
						Position = UDim2.fromOffset((#Lands.List + index - 1) * 46, 0),
						Size = UDim2.fromOffset(44, 44),
						On = {
							Activated = function()
								land(id)
							end,
						},
						Children = { Make("UICorner", { CornerRadius = UDim.new(0, 12) }), face[id]() },
					})
				)
			end
			for index, one in Lands.List do
				local world = Worlds.ById[one.id]
				table.insert(
					tabs,
					Make("TextButton", {
						Name = "Land_" .. one.id,
						Text = "",
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset((index - 1) * 46, 0),
						Size = UDim2.fromOffset(44, 44),
						On = {
							Activated = function()
								land(one.id)
							end,
						},
						Children = {
							Make("Frame", {
								Name = "Dot",
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.5),
								Size = function()
									return if land() == one.id
										then UDim2.fromOffset(34, 34)
										else UDim2.fromOffset(22, 22)
								end,
								BackgroundColor3 = world.colours.base,
								BackgroundTransparency = if Lands.open(one.id) then 0 else 0.7, -- still folded up
								Children = {
									Make("UICorner", { CornerRadius = UDim.new(0.35, 0) }),
									Make("UIStroke", {
										Thickness = 2.5,
										Color = function()
											return Kit.Stuff().page.text
										end,
									}),
								},
							}),
						},
					})
				)
			end
			return Kit.Page({
				Title = function()
					local world = Worlds.ById[land()]
					return if world then world.name elseif land() == "tricks" then "Tricks" else "Weather"
				end,
				Width = WIDE,
				Height = HIGH,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Close = function()
					ctx.Router:Close("Book")
				end,
				Children = {
					Make("Frame", {
						Name = "Families",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 194),
						Children = {
							function()
								local here, list = land(), {}
								if extra[here] then
									return Make("Frame", {
										Name = here,
										BackgroundTransparency = 1,
										Size = UDim2.fromScale(1, 1),
										Children = extra[here](),
									})
								end
								for _, line in Lines.List do
									if line.world == here then
										table.insert(list, family(#list + 1, line, Lands.open(here)))
									end
								end
								if not Lands.open(here) then
									table.insert(list, Make("Frame", { Name = "Closed", Visible = false }))
								end
								return Make("Frame", {
									Name = here,
									BackgroundTransparency = 1,
									Size = UDim2.fromScale(1, 1),
									Children = list,
								})
							end,
						},
					}),
					Make("Frame", {
						Name = "Lands",
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(-6, 196),
						Size = UDim2.fromOffset((#Lands.List + #MORE) * 46, 44),
						Children = tabs,
					}),
					Kit.Text({
						Name = "All",
						Style = "small",
						Align = "right",
						Text = function()
							local n = 0
							for _ in book() do
								n += 1
							end
							return { "%s of " .. ALL, n }
						end,
						Position = UDim2.fromOffset(340, -30),
						Size = UDim2.fromOffset(100, 24),
						Visible = function()
							return extra[land()] == nil
						end,
					}),
				},
			})
		end

		local root = Make("Frame", {
			Name = "Book",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: (() -> ())?
		return {
			Root = root,
			Open = function(params)
				-- What a family is known by belongs to the wild ones; without them the book still opens.
				local wild = ReplicatedStorage.Systems:FindFirstChild("Wild")
				if wild and next(far) == nil then
					for line, habit in require(wild.Habits) :: any do
						far[line] = habit.far
					end
				end
				land(params and params.land or "toon")
				stop = UI.Mount(root, page)
			end,
			Close = function()
				local old = stop
				stop = nil
				if old then
					task.delay(LEAVE, old)
				end
			end,
		}
	end,
}
