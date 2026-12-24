--[[
	Book: 36 families in nine stuffs, 324 patches. One page for each land with the four families at home there: a chalk outline until
	one of them is your friend, then felt; the hearts of the family; and nine little patches, one for each stuff you have it in.
	What it is known by stands beside it from the first day: that is how one finds it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Live = require(ReplicatedStorage.Packages.Live)
local Stuffs = require(ReplicatedStorage.Content.Stuffs)
local Text = require(ReplicatedStorage.Packages.Text)
local Worlds = require(ReplicatedStorage.Content.Worlds)

local WIDE, HIGH = 548, 304
local LEAVE = 0.25
local ALL = #Lines.List * #Stuffs.List

return {
	Build = function(ctx)
		local UI = ctx.UI
		local Make = UI.Make
		local Kit = ctx:Get("Hud").Kit
		local Friends = ctx:Get("Friends")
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

		local function family(index: number, line: any): any
			local x, y = (index - 1) % 2 * 256, (index - 1) // 2 * 98
			local patches, hearts = {}, {}
			for i, stuff in Stuffs.List do
				local world = Worlds.ById[stuff.land]
				local function mine(): boolean
					return book()[line.id .. "_" .. stuff.id] == true
				end
				table.insert(
					patches,
					Make("Frame", {
						Name = "Stuff_" .. stuff.id,
						Position = UDim2.fromOffset((i - 1) * 17, 0),
						Size = UDim2.fromOffset(14, 14),
						BackgroundColor3 = world.colours.base,
						BackgroundTransparency = function()
							return if mine() then 0 else 0.82
						end,
						Children = {
							Make("UICorner", { CornerRadius = UDim.new(0, 4) }),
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
						Size = 18,
						On = "page",
						Chalk = function()
							save()
							return (Friends:Trust(line.id)) < i
						end,
						Position = UDim2.fromOffset((i - 1) * 19, 0),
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
							return if has(line.id) then "now" else "chalk"
						end,
						Position = UDim2.fromOffset(0, 2),
					}),
					Kit.Text({
						Name = "Called",
						Raw = true,
						Text = line.names[3],
						Align = "left",
						Position = UDim2.fromOffset(86, 0),
						Size = UDim2.fromOffset(100, 22),
					}),
					Make("Frame", {
						Name = "Hearts",
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(250 - need * 19, 2),
						Size = UDim2.fromOffset(need * 19, 18),
						Children = hearts,
					}),
					Kit.Text({
						Name = "Known",
						Text = far[line.id] or "Not met yet",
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

		local function page(): any
			local tabs = {}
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
					return Worlds.ById[land()].name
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
								for _, line in Lines.List do
									if line.world == here then
										table.insert(list, family(#list + 1, line))
									end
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
						Size = UDim2.fromOffset(#Lands.List * 46, 44),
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
							return Text.of("%s of " .. ALL, n)
						end,
						Position = UDim2.fromOffset(418, 206),
						Size = UDim2.fromOffset(92, 24),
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
