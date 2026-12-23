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

-- The letter height with which a name of `count` letters is as wide as WIDE of the screen: it is read in a second, on a
-- phone too, or it need not be there.
local WIDE, TALL = 0.86, 0.3 -- of the screen
local LETTER = 0.62 -- width of a letter, of its height, with its rim
local function fit(ctx: Any, count: number, least: number, most: number): number
	local layer = ctx.Player.PlayerGui:FindFirstChild("Top")
	layer = layer and layer:FindFirstChild("Layer")
	if not layer then
		return least
	end
	local scale = layer:FindFirstChildOfClass("UIScale")
	local room = layer.AbsoluteSize / math.max(if scale then scale.Scale else 1, 0.01)
	return math.clamp(math.min(room.X * WIDE / math.max(count, 1) / LETTER, room.Y * TALL), least, most)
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
		local size = fit(ctx, #list, 22, 120)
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
				Size = UDim2.fromOffset(if letter == " " then 12 else 0, size * 1.3),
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
			Position = UDim2.fromScale(0.5, 0.33),
			Size = UDim2.new(1, 0, 0, size * 1.3 + 40),
			BackgroundTransparency = 1,
			Children = {
				Make("Frame", {
					Name = "Name",
					Size = UDim2.new(1, 0, 0, size * 1.3),
					BackgroundTransparency = 1,
					Children = children,
				}),
				UI.Text({
					Text = line,
					Raw = true,
					Style = "title",
					On = "sky",
					Position = UDim2.fromOffset(0, size * 1.3 + 2),
					Size = UDim2.new(1, 0, 0, 36),
				}),
			},
		})
	end)
end

function Banner.Small(ctx: Any, place: number)
	local UI, Make = ctx.UI, ctx.UI.Make
	local title = Banner.Name(ctx, place)
	local look = ctx.World.Stack:Look(place)
	local dream = look.craft ~= nil
	if dream then
		title = UI.Say("Today: %s", UI.Say(look.name))
	end
	-- A long line, and what it names is worth more than the line: smaller, higher, sooner gone.
	show(ctx, if dream then 1 else 1.4, function()
		local size = fit(ctx, #letters(title), 22, 84) / 46 * (if dream then 0.66 else 1)
		local scale = Make("UIScale", { Scale = 0.6 * size })
		local spring = UI.Motion.spring(0.6, 5, 0.5, function(value)
			scale.Scale = value * size
		end)
		spring:To(1)
		return Make("Frame", {
			Name = "World",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, if dream then 0.13 else 0.26),
			Size = UDim2.new(1 / size, 0, 0, 60),
			BackgroundTransparency = 1,
			Children = {
				scale,
				UI.Text({
					Text = title,
					Raw = true,
					Style = "huge",
					On = "sky",
					Size = UDim2.fromScale(1, 1),
				}),
			},
		})
	end)
end

return Banner
