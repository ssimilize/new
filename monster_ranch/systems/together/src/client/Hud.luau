--[[
	Hud: what together shows while the world is on screen: one button to everything, the call to the Great Launch when its
	clock rings, a hand to wave with when somebody is near, and four buttons on a neighbour's ranch.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Config = require(ReplicatedStorage.Systems.Together.Config)

local CENTRE = Vector2.new(0.5, 0.5)

return function(ctx: any, Together: any, live: any, parts: any)
	local UI = ctx.UI
	local visit, hello = parts.visit, parts.hello
	local hearts = ctx:Use("profile.Together.hearts")
	local open = ctx:Use("profile.Worlds.open")
	local helping = ctx:Use("session.Together.helping")
	local along = ctx:Use("session.Together.along")
	local great = ctx:Use("global.Together.great")

	local function add(spec: any)
		ctx.Bin:Add(UI.Hud:Add(spec))
	end

	local ringing = Live.Map(function()
		return live.Left() <= Config.GREAT_JOIN and (open() or 1) >= Config.GREAT_PLACE
	end)

	add({
		id = "together_button",
		slot = "topRight",
		order = 5,
		build = function()
			return UI.Round({
				Icon = "trophy",
				Name = "Together",
				Text = "Together",
				Badge = function()
					return hearts() or 0
				end,
				Visible = function()
					return (open() or 1) >= Config.GREAT_PLACE
				end,
				Do = function()
					ctx.Router:Toggle("Plaza")
				end,
			})
		end,
	})

	-- "Great Launch 0:17  Join". While one waits: who else came.
	add({
		id = "together_great",
		slot = "topRight",
		order = 6,
		build = function()
			return UI.Make("Frame", {
				Name = "GreatPlace",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(196, 92),
				Visible = function()
					return ringing() or live.Joined()
				end,
				Children = function()
					if not ringing() and not live.Joined() then
						return nil
					end
					return UI.Card({
						Name = "Great",
						Kind = "main",
						Size = UDim2.fromScale(1, 1),
						Children = {
							UI.Icon("clock", {
								Size = 34,
								Position = UDim2.fromOffset(0, 0),
							}),
							UI.Text({
								Text = "Great Launch!",
								Style = "body",
								On = "main",
								Align = "left",
								Wrap = false,
								Position = UDim2.fromOffset(38, 0),
								Size = UDim2.new(1, -38, 0, 20),
							}),
							UI.Text({
								Text = function()
									local count = 0
									for _ in great() and great().riders or {} do
										count += 1
									end
									return if count > 1
										then { "%s friends are ready", tostring(count) }
										else "All giants on one seesaw"
								end,
								Style = "small",
								On = "main",
								Align = "left",
								Wrap = false,
								Position = UDim2.fromOffset(38, 19),
								Size = UDim2.new(1, -38, 0, 16),
							}),
							UI.Text({
								Name = "Seconds",
								Text = function()
									return tostring(live.Left())
								end,
								Raw = true,
								Style = "title",
								On = "main",
								Position = UDim2.new(0, 0, 1, -38),
								Size = UDim2.fromOffset(56, 36),
							}),
							function()
								local on = live.Joined()
								return UI.Button({
									Name = if on then "GreatLeave" else "GreatJoin",
									Text = if on then "Stay here" else "Join",
									Kind = if on then "soft" else "good",
									Big = "small",
									Width = 112,
									AnchorPoint = Vector2.new(1, 1),
									Position = UDim2.fromScale(1, 1),
									Do = function()
										if on then
											Together:Leave()
										else
											Together:Join()
										end
									end,
								})
							end,
						},
					})
				end,
			})
		end,
	})

	add({
		id = "together_hello",
		slot = "topRight",
		order = 7,
		build = function()
			return UI.Make("Frame", {
				Name = "HelloPlace",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(110, 60),
				Children = function()
					if not live.Company() then
						return nil
					end
					local close = live.Close()
					local asks = hello.Asks()
					local five = asks or close
					return {
						UI.Round({
							Icon = "music",
							Name = "Wave",
							Text = "Wave",
							Named = true,
							AnchorPoint = Vector2.new(1, 0),
							Position = UDim2.fromScale(1, 0),
							Do = function()
								hello:Wave()
							end,
						}),
						five and UI.Round({
							Icon = "hand",
							Name = "Five",
							Text = "High five",
							Named = true,
							Kind = if asks then "good" else "soft",
							AnchorPoint = Vector2.new(1, 0),
							Position = UDim2.new(1, -58, 0, 0),
							Do = function()
								hello:Five(five)
							end,
						}),
					}
				end,
			})
		end,
	})

	-- On a neighbour's ranch their buttons take the place of mine.
	local function guest(at: any): any
		local function button(name: string, icon: string, text: any, x: number, fn: () -> (), kind: any?): any
			return UI.Round({
				Name = name,
				Icon = icon,
				Text = text,
				Named = true,
				Kind = kind,
				Size = 62,
				Position = UDim2.fromOffset(x, 22),
				Do = fn,
			})
		end
		return {
			UI.Text({
				Text = { "%s's ranch", at.name },
				Style = "head",
				On = "sky",
				Wrap = false,
				Position = UDim2.fromOffset(-40, -6),
				Size = UDim2.new(1, 80, 0, 26),
			}),
			function()
				local on = helping() == at.user
				return button("Help", "jump", if on then "Call back" else "Help jump", 0, function()
					visit:Help(at.user, not on)
				end, if on then "good" else "soft")
			end,
			function()
				local on = along() == at.user
				return button("Along", "feather", if on then "Stay here" else "Fly along", 84, function()
					visit:Along(at.user, not on)
				end, if on then "good" else "soft")
			end,
			button("Stickers", "gift", "Sticker", 168, function()
				visit.Picking(true)
			end),
			button("GoHome", "home", "Go home", 252, function()
				visit:Home()
			end),
		}
	end

	local function box(at: any): any
		local out: { any } = {
			UI.Text({
				Text = { "A sticker for %s", at.name },
				Style = "head",
				On = "sky",
				Wrap = false,
				Position = UDim2.fromOffset(-60, 0),
				Size = UDim2.new(1, 120, 0, 26),
			}),
		}
		for index, sticker in Config.STICKERS do
			table.insert(
				out,
				UI.Round({
					Name = "Stick_" .. sticker,
					Icon = sticker,
					Size = 46,
					AnchorPoint = CENTRE,
					Position = UDim2.new(0.5, (index - 4.5) * 52, 0, 58),
					Do = function()
						visit:Stick(at.user, sticker)
					end,
				})
			)
		end
		return out
	end

	add({
		id = "together_visit",
		slot = "bottom",
		order = 5,
		build = function()
			return UI.Make("Frame", {
				Name = "VisitPlace",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(314, 92),
				Children = function()
					local at = visit.At()
					if not at then
						return nil
					elseif visit.Picking() then
						return box(at)
					end
					return guest(at)
				end,
			})
		end,
	})
	Live.Effect(function()
		local at = visit.At()
		UI.Hud:Only(
			"together_visit",
			if at
				then { "together_visit", "together_button", "together_great", "together_hello", "Pets.Stars" }
				else nil
		)
	end)

	-- On the plaza: the way home.
	add({
		id = "together_home",
		slot = "bottomLeft",
		order = 5,
		build = function()
			return UI.Round({
				Icon = "home",
				Name = "PlazaHome",
				Text = "Go home",
				Named = true,
				Size = 62,
				Visible = function()
					return live.Away() and not live.Busy() and visit.At() == nil
				end,
				Do = function()
					visit:Home()
				end,
			})
		end,
	})
end
