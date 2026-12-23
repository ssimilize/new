--[[
	Settings: seven things, two columns. Everything happens in the frame of the touch: the music gets louder under the finger,
	a pet squeaks as loud as sounds are, the phone buzzes, the buttons change sides behind the page.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

local TALL, GAP = 56, 8
local LEAVE = 0.25

return {
	Build = function(ctx)
		local UI, Prefs = ctx.UI, ctx.Prefs

		local function name(icon: string, text: string, width: number): { any }
			return {
				UI.Icon(icon, { Size = 34, Position = UDim2.fromOffset(6, 10) }),
				UI.Text({
					Text = text,
					Style = "body",
					On = "card",
					Align = "left",
					Position = UDim2.fromOffset(46, 4),
					Size = UDim2.fromOffset(width, TALL - 12),
				}),
			}
		end
		local function card(id: string, x: number, y: number, wide: number, children: any): any
			return UI.Card({
				Name = "Set_" .. id,
				Pad = 0,
				Position = UDim2.new(x, if x > 0 then GAP / 2 else 0, 0, y * (TALL + GAP)),
				Size = UDim2.new(wide, if wide < 1 then -GAP / 2 else 0, 0, TALL),
				Children = children,
			})
		end

		local function slider(
			id: string,
			icon: string,
			text: string,
			x: number,
			value: any,
			changed: any
		): any
			return card(id, x, 0, 0.5, {
				name(icon, text, 72),
				UI.Slider({
					Name = "Slide_" .. id,
					Value = value,
					Steps = 10,
					Changed = changed,
					Position = UDim2.fromOffset(118, 3),
					Size = UDim2.new(1, -124, 0, 46),
				}),
			})
		end
		local function switch(
			id: string,
			icon: string,
			text: string,
			x: number,
			y: number,
			value: any,
			changed: any
		): any
			return card(id, x, y, 0.5, {
				name(icon, text, 100),
				UI.Toggle({
					Name = "Switch_" .. id,
					Value = value,
					Changed = changed,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -6, 0, 3),
				}),
			})
		end

		-- 0 is "by itself"; Tabs writes into it like into a Live value.
		local function picture(new: any?): any
			if new == nil then
				return if Prefs.Auto() then "0" else tostring(Prefs.Quality())
			end
			Live.Batch(function()
				Prefs.Auto(new == "0")
				if new ~= "0" then
					Prefs.Quality(tonumber(new) :: number)
				end
				return nil
			end)
			return nil
		end

		local root =
			UI.Make("Frame", { Name = "Settings", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
		local stop: any
		local function page(): any
			return UI.Panel({
				Title = "Settings",
				Icon = "gear",
				Children = {
					UI.Make("Frame", {
						Name = "All",
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 5 * TALL + 4 * GAP),
						Children = {
							slider("music", "music", "Music", 0, Prefs.Music),
							slider("effects", "sound", "Sounds", 0.5, Prefs.Effects, function()
								ctx.Stage.Sound:Play("squeak")
							end),
							switch("buzz", "bolt", "Buzz", 0, 1, Prefs.Haptics, function(on)
								if on then
									ctx.Stage.Buzz("heavy")
								end
							end),
							switch("left", "hand", "Left hand", 0.5, 1, Prefs.LeftHanded),
							card("motion", 0, 2, 1, {
								name("rocket", "Wild camera", 120),
								UI.Text({
									Text = "Shakes, swings and fast flights",
									Style = "small",
									On = "card",
									Align = "left",
									Position = UDim2.fromOffset(176, 6),
									Size = UDim2.new(1, -280, 0, TALL - 16),
								}),
								UI.Toggle({
									Name = "Switch_motion",
									Value = Prefs.Motion,
									AnchorPoint = Vector2.new(1, 0),
									Position = UDim2.new(1, -6, 0, 3),
								}),
							}),
							card("picture", 0, 3, 1, {
								name("rainbow", "Picture", 84),
								UI.Tabs({
									Name = "Picture",
									Value = picture,
									Tabs = {
										{ id = "0", text = "Auto" },
										{ id = "1", text = "Fast" },
										{ id = "2", text = "Nice" },
										{ id = "3", text = "Best" },
									},
									Position = UDim2.fromOffset(136, 3),
									Size = UDim2.new(1, -144, 0, 48),
								}),
							}),
							card("language", 0, 4, 1, {
								name("bubble", "Language", 84),
								UI.Tabs({
									Name = "Language",
									Value = Prefs.Language,
									Tabs = {
										{ id = "en", text = "English" },
										{ id = "es", text = "Español" },
										{ id = "pt", text = "Português" },
									},
									Position = UDim2.fromOffset(136, 3),
									Size = UDim2.new(1, -144, 0, 48),
								}),
							}),
						},
					}),
				},
			})
		end
		return {
			Root = root,
			Open = function()
				stop = UI.Mount(root, page)
			end,
			Close = function()
				local old = stop
				stop = nil
				if old then
					task.delay(LEAVE, old) -- it flies back into its button first
				end
			end,
		}
	end,
}
