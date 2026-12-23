--[[
	Games: the buttons of the plaza for those who wait: sit down, a pet onto the tower, bubble tag. Each is there only where it
	can be used; the line of the bubble tag stands on top while it runs.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

return function(ctx: any, parts: any)
	local UI = ctx.UI
	local circle, tower, catch, live = parts.circle, parts.tower, parts.catch, parts.live

	local function add(id: string, slot: string, order: number, build: () -> any)
		ctx.Bin:Add(UI.Hud:Add({ id = id, slot = slot, order = order, modes = { "ranch" }, build = build }))
	end

	add("together_sit", "right", 6, function()
		return UI.Round({
			Name = "Sit",
			Icon = "flame",
			Text = function()
				return if circle.Sitting() then "Stand up" else "Sit down"
			end,
			Named = true,
			Kind = "good",
			Size = 60,
			Visible = function()
				return circle.Sitting() or circle.Free() ~= nil
			end,
			Do = function()
				if Live.Untrack(function()
					return circle.Sitting()
				end) then
					circle:Stand()
				else
					circle:Sit()
				end
			end,
		})
	end)

	add("together_tower", "right", 7, function()
		return UI.Make("Frame", {
			Name = "TowerPlace",
			BackgroundTransparency = 1,
			Size = function()
				return if tower.Holding()
					then UDim2.fromOffset(100, 112)
					elseif tower.Near() then UDim2.fromOffset(64, 72)
					else UDim2.fromOffset(0, 0)
			end,
			Children = function()
				if tower.Holding() then
					return UI.Round({
						Name = "LetGo",
						Icon = "hand",
						Text = "Let go!",
						Named = true,
						Kind = "main",
						Size = 92,
						Do = function()
							tower:Drop()
						end,
					})
				elseif tower.Near() then
					return UI.Round({
						Name = "Stack",
						Icon = "tower",
						Text = "Add a pet",
						Named = true,
						Kind = "good",
						Size = 60,
						Do = function()
							tower:Take()
						end,
					})
				end
				return nil
			end,
		})
	end)

	-- Somebody near, or somebody who waits for a second one.
	add("together_tag", "right", 8, function()
		return UI.Round({
			Name = "BubbleTag",
			Icon = "bubble",
			Text = function()
				return if catch.Playing() then "Stop" else "Bubble tag"
			end,
			Named = true,
			Kind = function()
				return if catch.Playing() then "soft" else "good"
			end,
			Visible = function()
				return catch.Playing() or (live.Plaza() and (live.Company() or catch.Waiting()))
			end,
			Do = function()
				catch:Join(not Live.Untrack(function()
					return catch.Playing()
				end))
			end,
		})
	end)

	add("together_line", "top", 6, function()
		return UI.Make("Frame", {
			Name = "TagLine",
			BackgroundTransparency = 1,
			Size = function()
				return if catch.Playing() then UDim2.fromOffset(330, 34) else UDim2.fromOffset(0, 0)
			end,
			Children = function()
				if not catch.Playing() then
					return nil
				end
				local holder = catch.Holder()
				return {
					UI.Text({
						Name = "TagWords",
						Text = if catch.News() and not holder
							then catch.News()
							elseif catch.Mine() then "The bubble is yours. Touch somebody!"
							elseif holder then { "%s has the bubble!", holder }
							elseif catch.Waiting() then "Who plays along?"
							else "The next bubble comes soon!",
						Style = "head",
						On = "sky",
						Wrap = false,
						Size = UDim2.new(1, if holder then -44 else 0, 1, 0),
					}),
					holder and UI.Text({
						Name = "TagSeconds",
						Text = function()
							return tostring(catch.Left())
						end,
						Raw = true,
						Style = "title",
						On = "sky",
						Wrap = false,
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.fromScale(1, 0),
						Size = UDim2.new(0, 42, 1, 0),
					}),
				}
			end,
		})
	end)
end
