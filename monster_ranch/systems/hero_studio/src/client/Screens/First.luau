--[[
	First: "Who are you?" Forty seconds, three questions with three answers each: a face, a head of hair, the clothes. Every tap is
	seen on her at once and leads on by itself; the dice bring three others. Who leaves gets the hero that stands there, a good one
	anyway. Opened by HeroStudio:First(done).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local shared = ReplicatedStorage.Systems.HeroStudio
local Colours = require(shared.Colours)
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)

local client = script.Parent.Parent
local Cloth = require(client.Cloth)
local Photo = require(client.Photo)
local Portrait = require(client.Portrait)
local Room = require(client.Room)

local WALLS = { Color3.fromRGB(191, 228, 255), Color3.fromRGB(255, 214, 232), Color3.fromRGB(255, 238, 176) }

local function put(look: any, from: any, parts: { string }): any
	for _, part in parts do
		look[part] = from[part]
	end
	return look
end

local function starts(slot: string): { any }
	local out = {}
	for _, row in Rows.Slot[slot] do
		if row.way.kind == "start" then
			table.insert(out, row)
		end
	end
	return out
end

-- n counts on for ever: the dice only turn the page.
local STEPS = {
	{
		title = "Who are you?",
		view = "face",
		photo = "hair",
		make = function(look: any, n: number): any
			look.skin = (n * 5 - 3) % 10 + 1
			return put(look, Colours.EYES[(n - 1) % #Colours.EYES + 1], Look.EYES)
		end,
	},
	{
		title = "Which hair?",
		view = "head",
		photo = "hair",
		make = function(look: any, n: number): any
			local list = starts("hair")
			look.wear.hair = list[(n - 1) % #list + 1].id
			return put(look, Colours.HAIR[(n * 5 - 5) % #Colours.HAIR + 1], Look.HAIR)
		end,
	},
	{
		title = "Your colours?",
		view = "whole",
		photo = "now",
		make = function(look: any, n: number): any
			for _, slot in { "top", "bottom", "shoes" } do
				local list = starts(slot)
				look.wear[slot] = list[(n - 1) % #list + 1].id
			end
			return put(look, Colours.CLOTHES[(n * 7 - 7) % #Colours.CLOTHES + 1], Look.CLOTHES)
		end,
	},
}

-- The open world has room for one more: first the clothes, then their colours. One starts as whom one has been so far.
local LONG = {
	STEPS[1],
	STEPS[2],
	{
		title = "Your clothes?",
		view = "whole",
		photo = "now",
		make = function(look: any, n: number): any
			for i, slot in { "top", "bottom", "shoes" } do
				local list = starts(slot)
				look.wear[slot] = list[(n * (if i == 2 then 2 else 1) - 1) % #list + 1].id
			end
			return look
		end,
	},
	{
		title = "Your colours?",
		view = "whole",
		photo = "now",
		make = function(look: any, n: number): any
			return put(look, Colours.CLOTHES[(n * 7 - 7) % #Colours.CLOTHES + 1], Look.CLOTHES)
		end,
	},
}

local function pathOf(step: any, look: any): string
	return if step.photo == "now" then "look/now" else "hair/" .. look.wear.hair
end

return {
	-- The three pictures of the first question, before anybody has asked it.
	Ahead = function()
		local list = {}
		for i = 1, 3 do
			local look = STEPS[1].make(Look.first(1), i)
			list[i] = { look, pathOf(STEPS[1], look) }
		end
		Portrait.ahead(list)
	end,
	Build = function(ctx)
		local UI, Stage = Cloth(ctx), ctx.Stage
		local Make, Motion = UI.Make, UI.Motion
		local root = Make("Frame", {
			Name = "HeroFirst",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any
		local own: any
		local chosen: any

		local function page(): any
			local steps = if ctx:Get("HeroStudio").Wild then LONG else STEPS
			chosen = if steps == LONG then Rules.look(ctx.Store:Get("profile.HeroStudio")) else Look.first(1)
			local step = Live.Value(1)
			local turn = Live.Value(0) -- how often the dice were thrown in this step
			local picked = Live.Value(0)
			local room = Room.open(ctx, Look.dress(chosen))
			local budget = Portrait.Budget
			Portrait.Budget = math.max(budget, 0.008) -- nothing else happens here, and she waits for them
			Live.Cleanup(function()
				Portrait.Budget = budget
			end)
			room:View("face")
			room:Share(0.215) -- her sleeve stays clear of the first card

			-- The pictures of the next question, while one looks at this one: for every answer she may give, the first cards
			-- first. Once she has chosen, only those that follow from it.
			local function ahead(number: number, looks: { any })
				local following, list = steps[number + 1], {}
				for i = 1, if following then 3 else 0 do
					for _, look in looks do
						local one = following.make(Look.copy(look), i)
						table.insert(list, { one, pathOf(following, one) })
					end
				end
				Portrait.ahead(list)
			end

			local moving = false
			local function pick(n: number, look: any)
				if moving then
					return
				end
				moving = true
				picked(n)
				chosen = look
				ahead(
					Live.Untrack(function()
						return step()
					end),
					{ look }
				)
				room:Dress(Look.dress(look))
				room:Bite()
				room:Pose("cheer", "joy", 0.9)
				Stage.Sound:Play("pop")
				Stage.Buzz("light")
				Stage.Fx:Burst("stars", room.Hero:Middle().Position, { size = 0.9 })
				Motion.after(0.9, function()
					moving = false
					local now = Live.Untrack(function()
						return step()
					end)
					picked(0)
					turn(0)
					step(now + 1)
					room:View(if steps[now + 1] then steps[now + 1].view else "whole")
					if now == #steps then
						room:Pose("star", "joy", 2)
						room:Love()
					end
				end)
			end

			local function question(): any
				local at = steps[step()]
				if not at then
					return nil
				end
				local cards, looks = {}, {}
				for i = 1, 3 do
					local n = turn() * 3 + i
					local look = at.make(Look.copy(chosen), n)
					looks[i] = look
					cards[i] = Photo.card(UI, {
						name = "Pick_" .. i,
						size = Vector2.new(100, 122),
						foot = 14,
						place = UDim2.fromScale((i - 0.5) / 3, 0.5),
						wall = WALLS[i],
						picture = Photo.picture(UI, look, pathOf(at, look)),
						on = function()
							return picked() == i
						end,
						press = function()
							pick(i, look)
						end,
					})
				end
				local number = Live.Untrack(function()
					return step()
				end)
				Motion.after(0.1, function() -- after these three have asked
					ahead(number, looks)
				end)
				return Make("Frame", {
					Name = "Question",
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.71, 0.5),
					Size = UDim2.fromOffset(322, 250),
					Children = {
						UI.Text({
							Text = at.title,
							Style = "huge",
							On = "sky",
							Size = UDim2.new(1, 0, 0, 52),
						}),
						Make("Frame", {
							Name = "Cards",
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(0, 58),
							Size = UDim2.new(1, 0, 0, 126),
							Children = cards,
						}),
						UI.Round({
							Name = "Others",
							Icon = "dice",
							Size = 56,
							AnchorPoint = Vector2.new(0.5, 1),
							Position = UDim2.fromScale(0.5, 1),
							Do = function()
								turn(Live.Untrack(function()
									return turn()
								end) + 1)
								room:Spit()
								Stage.Sound:Play("pop")
							end,
						}),
					},
				})
			end

			return {
				question,
				function()
					return step() > #steps
							and UI.Button({
								Name = "Done",
								Text = "That is me!",
								Icon = "star",
								Kind = "main",
								Big = "large",
								Width = 250,
								Wants = true,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.71, 0.55),
								Do = function()
									ctx.Router:Close("First")
								end,
							})
						or nil
				end,
				UI.Round({
					Name = "Skip",
					Icon = "skip",
					Size = 44,
					Kind = "plain",
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, -8, 1, -8),
					Do = function()
						ctx.Router:Close("First")
					end,
				}),
			}
		end

		return {
			Root = root,
			Modal = false,
			Open = function()
				own = ctx:Get("HeroStudio")
				stop = UI.Mount(root, page)
			end,
			Close = function()
				local old = stop
				stop = nil
				if old then
					own:Chose(chosen)
					old()
				end
			end,
		}
	end,
}
