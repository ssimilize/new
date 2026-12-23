--[[
	Plaza: what we do together, on four ears. The course of the week with the friends beside it, the Great Launch with its
	last picture, the ranches of the neighbours, and the jar of hearts from the stickers.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Sky = require(ReplicatedStorage.Content.Sky)
local Live = require(ReplicatedStorage.Packages.Live)
local Text = require(ReplicatedStorage.Packages.Text)
local shared = ReplicatedStorage.Systems.Together
local Config = require(shared.Config)
local Rules = require(shared.Rules)

local CENTRE = Vector2.new(0.5, 0.5)
local TABS = {
	{ id = "course", icon = "flag", text = "Course" },
	{ id = "great", icon = "clock", text = "Great Launch" },
	{ id = "ranches", icon = "home", text = "Neighbours" },
	{ id = "hearts", icon = "heart", text = "Hearts" },
}
local FOOT = 32 -- the place of the main button, on ears that have none
local MEDALS = { Color3.fromRGB(214, 140, 84), Color3.fromRGB(206, 218, 232), Color3.fromRGB(255, 206, 64) }

local function build(ctx: any): any
	local UI, Make = ctx.UI, ctx.UI.Make
	local Together = ctx:Get("Together")
	local live = Together:Live()
	local tab = Live.Value("course")
	local week = ctx:Use("profile.Together.week")
	local hearts = ctx:Use("profile.Together.hearts")
	local open = ctx:Use("profile.Worlds.open")
	local friends = ctx:Use("session.Together.friends")
	local helping = ctx:Use("session.Together.helping")
	local offers = ctx:Use("global.Together.offers")
	local photo = ctx:Use("global.Together.photo")
	local wall = ctx:Use("global.Together.wall")
	local plots = ctx:Use("global.Ranch.plots")
	local pets = ctx:Use("profile.Pets.pets")

	local function words(text: any, x: number, y: number, wide: number, tall: number, more: any?): any
		local props = more or {}
		props.Text = text
		props.Align = props.Align or "left"
		props.Style = props.Style or "small"
		props.On = props.On or "paper"
		props.Position = UDim2.fromOffset(x, y)
		props.Size = UDim2.fromOffset(wide, tall)
		return UI.Text(props)
	end

	-- A row of a list: place, name, what they did.
	local function rows(list: { any }, x: number, y: number, wide: number, most: number, empty: string): any
		local out = {}
		for index = 1, math.min(#list, most) do
			local row, top = list[index], y + (index - 1) * 23
			table.insert(out, UI.Icon(row.icon, { Size = 20, Position = UDim2.fromOffset(x, top + 1) }))
			table.insert(
				out,
				words(row.name, x + 25, top, wide - 95, 22, {
					Raw = true,
					Style = "body",
					Wrap = false,
				})
			)
			table.insert(
				out,
				words(
					row.value,
					x + wide - 70,
					top,
					70,
					22,
					{ Raw = true, Style = "body", Align = "right", Wrap = false }
				)
			)
		end
		if #list == 0 then
			table.insert(out, words(empty, x, y, wide, 60))
		end
		return out
	end

	local function course(): any
		local now = ctx:Now()
		local n = Rules.week(now)
		local save = week()
		local mine = if save and save.n == n then save else { points = 0, medal = 0, share = 0 }
		local days = math.max(1, math.ceil((Rules.weekEnds(n) - now) / 86400))
		local list = { { name = UI.Say("You"), value = mine.points, me = true, icon = "crown" } }
		for _, friend in friends() or {} do
			if friend.week == n and friend.points > 0 then
				table.insert(list, { name = friend.name, value = friend.points, icon = "friends" } :: any)
			end
		end
		table.sort(list, function(a, b)
			return if a.value ~= b.value then a.value > b.value else a.name < b.name
		end)
		for _, row in list :: any do
			row.value = tostring(row.value)
		end
		local medals = {}
		for index, colour in MEDALS do
			local has = mine.medal >= index
			medals[index] = {
				UI.Icon("star", {
					Size = 50,
					Position = UDim2.fromOffset(4 + (index - 1) * 60, if index == 2 then 22 else 30),
					Colour = if has then colour else nil,
					Shadow = not has,
				}),
				words(Text.percent(Config.MEDALS[index]), 4 + (index - 1) * 60, 82, 50, 16, {
					Raw = true,
					Align = "center",
				}),
			}
		end
		return {
			words("The same stars for everybody", 0, 0, 200, 20, { Style = "body" }),
			medals,
			words("Every medal is a heart for a pet.", 0, 104, 190, 34),
			words(
				if days == 1
					then "A new course comes tomorrow"
					else { "A new course in %s days", tostring(days) },
				0,
				140,
				190,
				34
			),
			rows(list, 214, 0, 210, 7, ""),
		}
	end

	local function launch(): any
		local list, faces = {}, {}
		for index, row in wall() or {} do
			list[index] = {
				name = row.name,
				value = tostring(row.value),
				me = row.user == ctx.Player.UserId,
				icon = if index == 1 then "crown" else "ring",
			}
		end
		local last = photo()
		if last then
			for index = 1, math.min(#last.riders, 8) do
				local row = last.riders[index]
				faces[index] = UI.Portrait({
					Pet = { line = row.line, form = Laws.form(row.kg) },
					Size = 46,
					Text = row.name,
					Raw = true,
					Still = true,
					LayoutOrder = index,
					Position = UDim2.fromOffset(((index - 1) % 4) * 51, 88 + (index - 1) // 4 * 56),
				})
			end
		end
		return {
			words("Every quarter of an hour, all giants jump on one seesaw.", 0, 0, 204, 34),
			UI.Icon("clock", { Size = 36, Position = UDim2.fromOffset(0, 34) }),
			words(function()
				return Text.clock(live.Left())
			end, 42, 34, 90, 36, { Raw = true, Style = "title" }),
			if last
				then { words("Last launch", 0, 70, 200, 18), faces }
				else words("Here comes a picture of all of you.", 0, 80, 200, 40),
			words("Longest chains this week", 222, 0, 204, 20, { Style = "body" }),
			rows(list, 222, 24, 202, 7, "Nobody yet. Fly through the rings!"),
		}
	end

	local function ranches(): any
		local out, count = {}, 0
		local asks = (offers() or {})["u" .. ctx.Player.UserId] or {}
		local Band = ctx:Get("Band")
		if Band then
			count = 1
			out[1] = UI.Card({
				Name = "PetBand",
				Size = UDim2.new(1, -14, 0, 56),
				Position = UDim2.fromOffset(4, 4),
				Pad = 5,
				Children = {
					UI.Icon("music", { Size = 30, Position = UDim2.fromOffset(2, 2) }),
					words("Pet band", 38, 9, 170, 22, { Style = "body", Wrap = false, On = "card" }),
					UI.Button({
						Name = "GoBand",
						Text = "Go there",
						Kind = "main",
						Big = "small",
						Width = 104,
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.fromScale(1, 0.5),
						Do = function()
							Band:Go()
						end,
					}),
				},
			})
		end
		for index = 1, Sky.PLOTS do
			local row = (plots() or {})["p" .. index]
			if row and row.user and row.user ~= ctx.Player.UserId then
				local top = 4 + count * 62
				count += 1
				local mine = nil
				for _, offer in asks do
					mine = mine or offer.user == row.user
				end
				local on = helping() == row.user
				table.insert(
					out,
					UI.Card({
						Name = "Ranch" .. row.user,
						Size = UDim2.new(1, -14, 0, 56),
						Position = UDim2.fromOffset(4, top),
						Pad = 5,
						Children = {
							UI.Icon("home", { Size = 30, Position = UDim2.fromOffset(2, 2) }),
							words(
								row.name,
								38,
								0,
								132,
								20,
								{ Raw = true, Style = "body", Wrap = false, On = "card" }
							),
							words(
								if mine then "Jumps with you next" else Text.height(row.best or 0),
								38,
								18,
								132,
								17,
								{ Raw = not mine, Wrap = false, On = "card" }
							),
							mine and UI.Button({
								Name = "Decline",
								Text = "Not now",
								Big = "small",
								Width = 104,
								AnchorPoint = Vector2.new(1, 0.5),
								Position = UDim2.new(1, -112, 0.5, 0),
								Do = function()
									Together:Decline(row.user)
								end,
							}) or UI.Button({
								Name = "HelpFrom",
								Text = if on then "Call back" else "Help jump",
								Kind = if on then "good" else "soft",
								Big = "small",
								Width = 104,
								AnchorPoint = Vector2.new(1, 0.5),
								Position = UDim2.new(1, -112, 0.5, 0),
								Do = function()
									Together:Help(row.user, not on)
								end,
							}),
							UI.Button({
								Name = "VisitTo",
								Text = "Visit",
								Kind = "main",
								Big = "small",
								Width = 104,
								AnchorPoint = Vector2.new(1, 0.5),
								Position = UDim2.fromScale(1, 0.5),
								Do = function()
									Together:Visit(row.user)
								end,
							}),
						},
					})
				)
			end
		end
		if count == 0 then
			return UI.Text({
				Text = "You are the first one here. Neighbours will come!",
				Style = "head",
				On = "paper",
				AnchorPoint = CENTRE,
				Position = UDim2.fromScale(0.5, 0.45),
				Size = UDim2.new(1, -60, 0, 60),
			})
		end
		return Make("ScrollingFrame", {
			Name = "Ranches",
			Size = UDim2.new(1, 0, 1, FOOT),
			CanvasSize = UDim2.fromOffset(0, count * 62 + 10),
			Children = out,
		})
	end

	local function jar(): any
		local count = hearts() or 0
		local out, index = {}, 0
		local lines = {}
		for line in pets() or {} do
			table.insert(lines, line)
		end
		table.sort(lines)
		local Pets = ctx:Get("Pets")
		for _, line in lines do
			local kg = Live.Untrack(function()
				return if Pets then Pets:Kg(line) else Laws.NEWBORN_KG
			end)
			out[index + 1] = UI.Portrait({
				Name = "Heart_" .. line,
				Pet = { line = line, form = Laws.form(kg) },
				Size = 62,
				Still = true,
				Position = UDim2.fromOffset(5 + (index % 6) * 70, 5 + (index // 6) * 73),
				Off = count < 1,
				Do = function()
					local ok, answer = ctx.Net:Request("Heart", { line = line })
					if ok then
						ctx.Stage.Sound:Play("heart")
						if Pets then
							Pets:React(line, "heart")
						end
					else
						UI.Toast({ Text = answer, Icon = "heart", Kind = "bad" })
					end
				end,
			})
			index += 1
		end
		return {
			UI.Icon("heart", { Size = 34, Position = UDim2.fromOffset(0, -2) }),
			words(tostring(count), 38, 0, 50, 30, { Raw = true, Style = "title" }),
			words(
				if count > 0 then "Who gets a heart?" else "Stickers from visitors and medals bring hearts.",
				92,
				0,
				330,
				32,
				{ Style = "body" }
			),
			Make("ScrollingFrame", {
				Name = "Pets",
				Position = UDim2.fromOffset(0, 36),
				Size = UDim2.new(1, 0, 1, FOOT - 36),
				CanvasSize = UDim2.fromOffset(0, math.ceil(index / 6) * 73 + 10),
				Children = out,
			}),
		}
	end

	local pages = { course = course, great = launch, ranches = ranches, hearts = jar }
	local function main(): any
		local at = tab()
		if at == "course" then
			local may = (open() or 1) >= Config.WEEK_PLACE
			return UI.Button({
				Name = "CourseFly",
				Text = if may then "Fly" else "From the fourth world",
				Icon = if may then "feather" else "lock",
				Kind = "good",
				Width = if may then 150 else 250,
				Off = not may,
				Do = function()
					Together:Fly()
				end,
			})
		elseif at == "great" then
			return UI.Button({
				Name = "GreatGo",
				Text = function()
					return if live.Left() <= Config.GREAT_JOIN then "Join" else "Soon"
				end,
				Icon = "clock",
				Kind = "good",
				Width = 150,
				Off = function()
					return live.Left() > Config.GREAT_JOIN or (open() or 1) < Config.GREAT_PLACE
				end,
				Do = function()
					Together:Join()
				end,
			})
		end
		return nil
	end

	return UI.Panel({
		Name = "Panel",
		Title = "Together",
		Icon = "trophy",
		Tabs = TABS,
		Tab = tab,
		Scroll = false,
		Main = { main },
		Children = function()
			local page = pages[tab()]
			return page()
		end,
	})
end

return {
	Build = function(ctx: any)
		local UI = ctx.UI
		local root = UI.Make("Frame", {
			Name = "Plaza",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any = nil
		return {
			Root = root,
			Open = function()
				stop = stop or UI.Mount(root, function()
					return build(ctx)
				end)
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
