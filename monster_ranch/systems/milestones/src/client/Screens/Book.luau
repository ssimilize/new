--[[
	Book: first the nine families as they stand on the shelf, and the present of the codes. A touch opens a family: each ladder is a
	card with what comes next, how far it is, and its steps as coins. Nothing can be collected here: a medal is there when it is reached.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Text = require(ReplicatedStorage.Packages.Text)
local Laws = require(ReplicatedStorage.Content.Laws)
local shared = ReplicatedStorage.Systems.Milestones
local Medals = require(shared.Medals)
local Rules = require(shared.Rules)
local Words = require(script.Parent.Parent.Words)

local LEAVE = 0.25
local TILE = 98
local COIN, HIGH, GAP, IN_ROW = 64, 32, 5, 6
local METAL = {
	{ Color3.fromRGB(240, 164, 106), Color3.fromRGB(166, 92, 46) },
	{ Color3.fromRGB(226, 235, 246), Color3.fromRGB(128, 146, 172) },
	{ Color3.fromRGB(255, 214, 74), Color3.fromRGB(196, 132, 14) },
	{ Color3.fromRGB(255, 190, 238), Color3.fromRGB(190, 84, 168) },
}

return {
	Build = function(ctx)
		local UI = ctx.UI
		local tab = Live.Value("all")
		local save = ctx:Use("profile.Milestones")

		local function steps(ladder: any): number
			return ((save() or {}).got or {})[ladder.stat] or 0
		end
		local function value(ladder: any): number
			return ((save() or {}).now or {})[ladder.stat] or 0
		end

		local function coin(ladder: any, index: number): any
			local colours = METAL[Rules.metal(#ladder.steps, index)]
			local function has(): boolean
				return steps(ladder) >= index
			end
			return UI.Make("Frame", {
				Name = "Coin_" .. ladder.stat .. index,
				Size = UDim2.fromOffset(COIN, HIGH),
				Position = UDim2.fromOffset(
					((index - 1) % IN_ROW) * (COIN + GAP),
					(index - 1) // IN_ROW * (HIGH + GAP)
				),
				BackgroundColor3 = function()
					return if has() then colours[1] else Color3.fromRGB(120, 110, 130)
				end,
				BackgroundTransparency = function()
					return if has() then 0 else 0.78
				end,
				Children = {
					UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
					UI.Make("UIStroke", {
						Thickness = 2.5,
						Color = colours[2],
						Transparency = function()
							return if has() then 0 else 0.7
						end,
					}),
					UI.Text({
						Text = function()
							return Words.short(UI, ladder, index)
						end,
						Raw = true,
						Style = "small",
						On = "card",
						Transparency = function()
							return if has() then 0 else 0.35
						end,
						Position = UDim2.fromOffset(2, 2),
						Size = UDim2.new(1, -4, 1, -4),
					}),
				},
			})
		end

		-- How far to the next step, in what the ladder counts.
		local function share(ladder: any): number
			local at = steps(ladder)
			local goal = ladder.steps[at + 1]
			if not goal then
				return 1
			end
			if ladder.format == "place" then
				local reached = (ctx.Store:Get("profile.Worlds") or {}).best or 0
				return math.clamp(reached / Laws.floor(goal), 0, 1)
			end
			return math.clamp(value(ladder) / goal, 0, 1)
		end

		local function card(ladder: any, order: number): any
			local coins = {}
			for index in ladder.steps do
				coins[index] = coin(ladder, index)
			end
			local rows = math.ceil(#ladder.steps / IN_ROW)
			return UI.Card({
				Name = "Ladder_" .. ladder.stat,
				LayoutOrder = order,
				Pad = 0,
				Size = UDim2.new(1, 0, 0, 52 + rows * (HIGH + GAP)),
				Children = {
					UI.Icon(ladder.icon, { Size = 34, Position = UDim2.fromOffset(8, 6) }),
					UI.Text({
						Text = function()
							return Words.long(UI, ladder, math.min(steps(ladder) + 1, #ladder.steps))
						end,
						Style = "body",
						On = "card",
						Align = "left",
						Position = UDim2.fromOffset(50, 6),
						Size = UDim2.new(1, -196, 0, 34),
					}),
					UI.Bar({
						Name = "Way",
						Value = function()
							return share(ladder)
						end,
						Kind = "good",
						Text = function()
							local goal = ladder.steps[steps(ladder) + 1]
							if not goal or ladder.format == "place" then
								return ""
							end
							local short = if ladder.format == "weight" then Text.weight else Text.stars
							return short(value(ladder)) .. " / " .. short(goal)
						end,
						Raw = true,
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -12, 0, 10),
						Size = UDim2.fromOffset(128, 26),
					}),
					UI.Make("Frame", {
						Name = "Coins",
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(12, 45),
						Size = UDim2.new(1, -24, 0, rows * (HIGH + GAP)),
						Children = coins,
					}),
				},
			})
		end

		-- ─── Codes ───────────────────────────────────────────────────────────────

		local typed = Live.Value("")
		local busy = Live.Value(false)
		local function send()
			local plain = Rules.code(typed())
			if not plain or busy() then
				return
			end
			busy(true)
			local ok = ctx.Net:Request("Code", { text = plain })
			busy(false)
			if ok then
				typed("")
				ctx.Stage.Sound:Play("fanfare")
				UI.Toast({ Text = "A present for your ranch!", Icon = "gift", Kind = "good" })
			else
				ctx.Stage.Sound:Play("nope")
			end
		end
		local function codes(): any
			local box: any
			box = UI.Make("TextBox", {
				Name = "CodeBox",
				BackgroundTransparency = 1,
				TextTransparency = 1,
				Text = Live.Untrack(function()
					return typed()
				end),
				ClearTextOnFocus = false,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 5,
				Changed = {
					Text = function()
						if box then -- not while it is made
							typed(string.sub(box.Text, 1, 24))
						end
					end,
				},
			})
			return UI.Card({
				Name = "Codes",
				Pad = 0,
				Size = UDim2.new(1, 0, 0, 132),
				Children = {
					UI.Icon("gift", { Size = 64, Position = UDim2.fromOffset(18, 30) }),
					UI.Text({
						Text = "Do you have a code?",
						Style = "head",
						On = "card",
						Align = "left",
						Position = UDim2.fromOffset(100, 14),
						Size = UDim2.new(1, -116, 0, 34),
					}),
					UI.Card({
						Kind = "well",
						Pad = 0,
						Position = UDim2.fromOffset(100, 58),
						Size = UDim2.new(1, -240, 0, 50),
						Children = {
							UI.Text({
								Name = "Typed",
								Text = function()
									local now = typed()
									return if now == "" then "..." else string.upper(now)
								end,
								Raw = true,
								Style = "head",
								On = "well",
								Position = UDim2.fromOffset(8, 5),
								Size = UDim2.new(1, -16, 0, 38),
							}),
							box,
						},
					}),
					UI.Button({
						Name = "Send",
						Text = "Open",
						Kind = "main",
						Width = 116,
						Busy = busy,
						Wants = function()
							return Rules.code(typed()) ~= nil
						end,
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -14, 0, 58),
						Do = send,
					}),
				},
			})
		end

		-- ─── All of them ─────────────────────────────────────────────────────────

		local function tile(id: string, icon: string, text: string, index: number, family: any?): any
			local function counts(): (number, number)
				if not family then
					return 0, 1
				end
				return Rules.family((save() or {}).got or {}, family)
			end
			local function metal(): any
				return if family then METAL[Rules.cup(counts())] else METAL[4]
			end
			local column, row = (index - 1) % 5, (index - 1) // 5
			return UI.Card({
				Name = "Tile_" .. id,
				Pad = 0,
				Position = UDim2.new(column / 5, 3, 0, row * (TILE + 6)),
				Size = UDim2.new(1 / 5, -6, 0, TILE),
				Do = function()
					tab(id)
				end,
				Children = {
					UI.Make("Frame", {
						Name = "Medal",
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.new(0.5, 0, 0, 6),
						Size = UDim2.fromOffset(46, 46),
						BackgroundColor3 = function()
							local colours = metal()
							return if colours then colours[1] else Color3.fromRGB(120, 110, 130)
						end,
						BackgroundTransparency = function()
							return if metal() then 0 else 0.8
						end,
						Children = {
							UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
							UI.Make("UIStroke", {
								Thickness = 3,
								Color = function()
									local colours = metal()
									return if colours then colours[2] else Color3.fromRGB(120, 110, 130)
								end,
								Transparency = function()
									return if metal() then 0 else 0.7
								end,
							}),
							UI.Icon(icon, {
								Size = 34,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.5),
							}),
						},
					}),
					UI.Text({
						Text = text,
						Style = "small",
						On = "card",
						Position = UDim2.fromOffset(2, 55),
						Size = UDim2.new(1, -4, 0, 20),
					}),
					family and UI.Text({
						Name = "Count",
						Text = function()
							return string.format("%d/%d", counts())
						end,
						Raw = true,
						Style = "small",
						On = "card",
						Position = UDim2.fromOffset(2, 73),
						Size = UDim2.new(1, -4, 0, 18),
					}),
				},
			})
		end
		local function shelf(): any
			local tiles = {}
			for index, family in Medals.List do
				tiles[index] = tile(family.id, family.icon, family.text, index, family)
			end
			table.insert(tiles, tile("codes", "gift", "Codes", 10))
			return UI.Make("Frame", {
				Name = "All",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 2 * TILE + 8),
				Children = tiles,
			})
		end

		-- ─── The page ────────────────────────────────────────────────────────────

		local root =
			UI.Make("Frame", { Name = "MedalBook", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
		local stop: any
		local function page(): any
			local function family(): any
				for _, one in Medals.List do
					if one.id == tab() then
						return one
					end
				end
				return nil
			end
			return UI.Panel({
				Title = function()
					local one = family()
					return if one then one.text elseif tab() == "codes" then "Codes" else "Medals"
				end,
				Icon = "trophy",
				Children = {
					function()
						if tab() == "all" then
							return shelf()
						end
						local one = family()
						local cards, tall = {}, 0
						for index, ladder in if one then one.ladders else {} do
							cards[index] = card(ladder, index)
							tall += 60 + math.ceil(#ladder.steps / IN_ROW) * (HIGH + GAP)
						end
						return UI.Make("Frame", {
							Name = "Leaf",
							BackgroundTransparency = 1,
							Size = UDim2.new(1, 0, 0, math.max(tall, 132)),
							Children = {
								UI.Round({
									Name = "Back",
									Icon = "arrowLeft",
									Position = UDim2.fromOffset(2, 4),
									Do = function()
										tab("all")
									end,
								}),
								UI.Column({
									Name = "Ladders",
									Gap = 8,
									Position = UDim2.fromOffset(58, 0),
									Size = UDim2.new(1, -58, 1, 0),
									Children = if one then cards else codes(),
								}),
							},
						})
					end,
				},
			})
		end
		return {
			Root = root,
			Open = function()
				tab("all")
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
