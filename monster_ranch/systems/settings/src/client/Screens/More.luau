--[[
	More: round buttons that fly out of the pressed one onto an arc. A tap beside them, the cross in the middle, B: back.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

local SIZE = 58
local NEAR, FAR = 122, 215 -- pixels from the cross: the inner arc and the outer one
local FROM, TO = -78, -5 -- degrees: from nearly straight up to nearly flat, on the side of the free screen
local INNER = 2 -- with more than three buttons the last ones stand on an arc of their own, so that no name is covered
local AFTER = 0.035 -- seconds between two
local LEAVE = 0.25
local CENTRE = Vector2.new(0.5, 0.5)

return {
	Build = function(ctx)
		local UI = ctx.UI
		local root =
			UI.Make("Frame", { Name = "More", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
		local at = Vector2.new(34, 290) -- the middle of the fan
		local stop: any

		-- Where the button of the HUD stands, in the pixels of the kit.
		local function place()
			local button = UI.Hud:Find("settings_more")
			button = button and (button:FindFirstChild("More", true) or button)
			local layer = root:FindFirstAncestorWhichIsA("ScreenGui")
			if button and layer and button.AbsoluteSize.X > 0 then
				local scale = button.AbsoluteSize.X / 48
				at = (button.AbsolutePosition + button.AbsoluteSize / 2 - layer.AbsolutePosition) / scale
			end
		end

		local function one(row: any, index: number, count: number): any
			local outer = if count > 3 then count - INNER else 0
			local far = if index <= outer then FAR else NEAR
			local place, places = index, outer
			if index > outer then
				place, places = index - outer, count - outer
			end
			local slack = if outer > 0 and index > outer then 9 else 0
			local share = if places > 1 then (place - 1) / (places - 1) else 0.5
			local angle = math.rad(FROM + slack + (TO - FROM - 2 * slack) * share)
			local side = if Live.Untrack(function()
					return ctx.Prefs.LeftHanded()
				end)
				then -1
				else 1
			local way = Vector2.new(math.cos(angle) * far * side, math.sin(angle) * far)
			local button = UI.Round({
				Name = "More_" .. row.id,
				Icon = row.icon,
				Text = row.text,
				Named = true,
				Size = SIZE,
				Kind = if row.id == "Settings" then "plain" else "soft",
				New = row.new,
				AnchorPoint = CENTRE,
				ZIndex = 2,
				LayoutOrder = index,
				Do = row.open,
			})
			local spring = UI.Motion.spring(0, 3.2, 0.62, function(p)
				button.Position = UDim2.fromOffset(at.X + way.X * p, at.Y + way.Y * p)
			end)
			if Live.Untrack(function()
				return ctx.Prefs.Motion()
			end) then
				spring:Set(0)
				UI.Motion.after(AFTER * (index - 1), function()
					spring:To(1)
					ctx.Stage.Sound:Play("tick", { pitch = 0.9 + 0.09 * index, volume = 0.5 })
				end)
			else
				spring:Set(1)
			end
			return button
		end

		local function fan(): { any }
			local rows = ctx:Get("Settings"):Fan()
			local list = {}
			for index, row in rows do
				list[index] = one(row, index, #rows)
			end
			table.insert(
				list,
				UI.Round({
					Name = "Back",
					Icon = "cross",
					Kind = "bad",
					Tint = Color3.new(1, 1, 1),
					Sound = "back",
					AnchorPoint = CENTRE,
					Position = UDim2.fromOffset(at.X, at.Y),
					ZIndex = 3,
					Do = function()
						ctx.Router:Close()
					end,
				})
			)
			return list
		end

		return {
			Root = root,
			Open = function()
				place()
				stop = UI.Mount(root, fan)
			end,
			Close = function()
				local old = stop
				stop = nil
				if old then
					task.delay(LEAVE, old) -- they fly back into the button first
				end
			end,
		}
	end,
}
