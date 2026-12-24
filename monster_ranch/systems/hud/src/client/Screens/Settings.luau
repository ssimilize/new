--[[
	Settings: seven things on one page. Everything happens in the frame of the touch: the music gets louder under the finger,
	the ladder changes sides behind the page. Prefs are Live; systems/settings keeps them in the save.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

local ROW = 47
local LEAVE = 0.3
local CENTRE = Vector2.new(0, 0.5)

return {
	Build = function(ctx)
		local Kit, UI, Prefs = ctx:Get("Hud").Kit, ctx.UI, ctx.Prefs
		local root = UI.Make("Frame", {
			Name = "Settings",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any

		local function word(icon: string, text: string, x: number, row: number, wide: number): any
			local y = row * ROW + 22
			return {
				Kit.Icon(
					icon,
					{ Size = 32, On = "page", AnchorPoint = CENTRE, Position = UDim2.fromOffset(x, y) }
				),
				Kit.Text({
					Text = text,
					Align = "left",
					AnchorPoint = CENTRE,
					Position = UDim2.fromOffset(x + 40, y),
					Size = UDim2.fromOffset(wide, 40),
				}),
			}
		end
		-- 0 is "by itself"
		local function picture(new: string?): any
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

		local function page(): any
			return Kit.Page({
				Title = "Settings",
				Width = 540,
				Height = 304,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Close = function()
					ctx.Router:Close()
				end,
				Children = {
					word("music", "Music", 0, 0, 72),
					Kit.Slide({
						Name = "Music",
						Value = Prefs.Music,
						Width = 112,
						Position = UDim2.fromOffset(110, 0),
					}),
					word("sound", "Sounds", 252, 0, 80),
					Kit.Slide({
						Name = "Sounds",
						Value = Prefs.Effects,
						Width = 112,
						Position = UDim2.fromOffset(350, 0),
						Changed = function()
							local sound = ctx.Stage and ctx.Stage.Sound
							if sound then
								sound:Play("squeak")
							end
						end,
					}),
					word("bolt", "Buzz", 0, 1, 120),
					Kit.Switch({
						Name = "Buzz",
						Value = Prefs.Haptics,
						Position = UDim2.fromOffset(168, ROW),
						Changed = function(on)
							if on and ctx.Stage and ctx.Stage.Buzz then
								ctx.Stage.Buzz("heavy")
							end
						end,
					}),
					-- No "left hand" here: Roblox's stick and jump button cannot change sides, so the sizes would lie under the
					-- steering thumb. The hud still knows how (Prefs.LeftHanded), for the day they can.
					word("rocket", "Wild camera", 0, 2, 126),
					Kit.Switch({
						Name = "Motion",
						Value = Prefs.Motion,
						Position = UDim2.fromOffset(168, ROW * 2),
					}),
					Kit.Text({
						Text = "Shakes, swings and fast flights",
						Style = "small",
						Align = "left",
						AnchorPoint = CENTRE,
						Position = UDim2.fromOffset(256, ROW * 2 + 22),
						Size = UDim2.fromOffset(240, 40),
					}),
					word("rainbow", "Picture", 0, 3, 100),
					Kit.Pick({
						Name = "Picture",
						Value = picture,
						Width = 350,
						Position = UDim2.fromOffset(150, ROW * 3),
						Rows = {
							{ id = "0", text = "Auto" },
							{ id = "1", text = "Fast" },
							{ id = "2", text = "Nice" },
							{ id = "3", text = "Best" },
						},
					}),
					word("flag", "Language", 0, 4, 100),
					Kit.Pick({
						Name = "Language",
						Value = Prefs.Language,
						Width = 350,
						Position = UDim2.fromOffset(150, ROW * 4),
						Rows = {
							{ id = "en", text = "English", raw = true },
							{ id = "es", text = "Español", raw = true },
							{ id = "pt", text = "Português", raw = true },
						},
					}),
				},
			})
		end

		return {
			Root = root,
			Open = function()
				stop = stop or UI.Mount(root, page)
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
