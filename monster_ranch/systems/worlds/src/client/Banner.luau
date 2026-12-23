--[[
	Banner: the name of a world.
		Banner.Big(ctx, place, hold)    a new one: letter by letter in `hold` seconds, stays 1.6 s longer
		Banner.Small(ctx, place)        a known one: its name for a moment, high up, out of the way of the thumb; in a dream
		                                "Today: Blossom Shrine"
		Banner.Name(ctx, place) -> title, line      in the player's language
		Banner.Clear()
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local SkyRules = require(replicated.Content.SkyRules)
local WorldList = require(replicated.Content.Worlds).List

type Any = any

local Banner = {}

local gone: (() -> ())? = nil

function Banner.Clear()
	if gone then
		local old = gone
		gone = nil
		old()
	end
end

function Banner.Name(ctx: Any, place: number): (string, string)
	local UI = ctx.UI
	local zone = Laws.zone(place)
	if zone > 0 then
		return UI.Say("Deep Sky %d", zone), UI.Say((SkyRules.ofZone(zone) :: Any).name)
	end
	return UI.Say(WorldList[place].name), UI.Say("Every star counts %d", Laws.starValue(place))
end

-- Letters, not bytes: \u{e9} is one.
local function letters(text: string): { string }
	local list = {}
	for _, code in utf8.codes(text) do
		table.insert(list, utf8.char(code))
	end
	return list
end

local function show(ctx: Any, seconds: number, build: () -> Any)
	Banner.Clear()
	local layer = ctx.Player.PlayerGui:FindFirstChild("Top")
	layer = layer and layer:FindFirstChild("Layer")
	if not layer then
		return
	end
	local UI = ctx.UI
	local destroy
	destroy = UI.Mount(layer, function()
		UI.Motion.after(seconds, function()
			if gone == destroy then
				Banner.Clear()
			end
		end)
		return build()
	end)
	gone = destroy
end

function Banner.Big(ctx: Any, place: number, hold: number)
	local UI, Make = ctx.UI, ctx.UI.Make
	local title, line = Banner.Name(ctx, place)
	local list = letters(title)
	local still = not ctx.Prefs.Motion()
	show(ctx, hold + 1.6, function()
		local size = math.clamp(math.floor(520 / math.max(#list, 1) * 1.55), 34, 74)
		local children: { Any } = {
			Make("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		}
		for index, letter in list do
			local scale = Make("UIScale", { Scale = if still then size / 46 else 0.01 })
			if not still then
				UI.Motion.after((index - 1) / #list * hold * 0.7, function()
					local spring
					spring = UI.Motion.spring(0.01, 5, 0.45, function(value)
						scale.Scale = math.max(value, 0.01) * size / 46
					end)
					spring:To(1)
				end)
			end
			children[index + 1] = Make("Frame", {
				Name = "Letter",
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(if letter == " " then 14 else 0, 60),
				BackgroundTransparency = 1,
				LayoutOrder = index,
				Rotation = if index % 2 == 0 then 4 else -4,
				Children = {
					scale,
					UI.Text({
						Text = letter,
						Raw = true,
						Style = "huge",
						On = "sky",
						Size = UDim2.fromScale(0, 1),
						AutomaticSize = Enum.AutomaticSize.X, -- a share of a box that asks its content would be nothing
					}),
				},
			})
		end
		return Make("Frame", {
			Name = "NewWorld",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.36),
			Size = UDim2.new(1, -20, 0, 150),
			BackgroundTransparency = 1,
			Children = {
				Make("Frame", {
					Name = "Name",
					Size = UDim2.new(1, 0, 0, 90),
					BackgroundTransparency = 1,
					Children = children,
				}),
				UI.Text({
					Text = line,
					Raw = true,
					Style = "head",
					On = "sky",
					Position = UDim2.fromOffset(0, 96),
					Size = UDim2.new(1, 0, 0, 30),
				}),
			},
		})
	end)
end

function Banner.Small(ctx: Any, place: number)
	local UI, Make = ctx.UI, ctx.UI.Make
	local title = Banner.Name(ctx, place)
	local look = ctx.World.Stack:Look(place)
	if look.craft then -- a dream
		title = UI.Say("Today: %s", UI.Say(look.name))
	end
	show(ctx, 1.4, function()
		local scale = Make("UIScale", { Scale = 0.6 })
		local spring = UI.Motion.spring(0.6, 5, 0.5, function(value)
			scale.Scale = value
		end)
		spring:To(1)
		return Make("Frame", {
			Name = "World",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.3),
			Size = UDim2.new(1, -40, 0, 40),
			BackgroundTransparency = 1,
			Children = {
				scale,
				UI.Text({
					Text = title,
					Raw = true,
					Style = "title",
					On = "sky",
					Size = UDim2.fromScale(1, 1),
				}),
			},
		})
	end)
end

return Banner
