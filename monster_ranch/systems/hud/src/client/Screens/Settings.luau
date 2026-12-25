--[[
	Settings: two pages. The first is about what one hears and sees, the second makes the game easier for a hand, an eye or a
	head that needs it: a calm camera, buttons on the left, tapping instead of holding, more time. Everything happens in the frame of the touch: the music gets louder under the finger,
	the ladder changes sides behind the page. Prefs are Live; systems/settings keeps them in the save.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

local Env = require(game:GetService("Players").LocalPlayer.PlayerScripts:WaitForChild("Core").UI.Env) :: any

local ROW = 47
local LEAVE = 0.3
local CENTRE = Vector2.new(0, 0.5)
local ROW_MOST = 30 -- faces of hidden ones in the row at once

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

		-- Who may invite me me for a swap or a play fight (systems/folk keeps it), and those I have hidden: a touch on the crossed
		-- speaker shows their faces in a row, a touch on a face brings back that one only. No names.
		local asks = Live.Value("all")
		local hidden = Live.Value({} :: { number }) -- user ids, the one hidden last first
		local faces = Live.Value(false)
		local second = Live.Value(false) -- the page that makes it easier

		local function show(user: number)
			local left = {}
			for _, one in hidden() do
				if one ~= user then
					table.insert(left, one)
				end
			end
			local before = hidden()
			hidden(left)
			task.spawn(function()
				if not Env.kernel.Net:Request("Hud.Show", { user = user }) then
					hidden(before) -- the server has not heard it
				end
			end)
			if #left == 0 then
				faces(false)
				ctx:Get("Hud"):Toast({ Text = "Nobody is hidden", Icon = "friends" })
			end
		end

		local function row(): any
			local buttons: { any } = {
				UI.Make("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
			}
			for n, user in hidden() do
				if n > ROW_MOST then
					break -- the older ones come into the row as these go
				end
				table.insert(
					buttons,
					Kit.Button({
						Name = "Hidden_" .. user,
						Tone = "soft",
						Size = 44,
						LayoutOrder = n,
						Children = {
							UI.Make("ImageLabel", {
								Image = "rbxthumb://type=AvatarHeadShot&id=" .. user .. "&w=100&h=100",
								BackgroundTransparency = 1,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.5),
								Size = UDim2.fromOffset(36, 36),
								ZIndex = 3,
								Children = { UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) },
							}),
						},
						Do = function()
							show(user)
						end,
					})
				)
			end
			return UI.Make("ScrollingFrame", {
				Name = "Faces",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(0, ROW * 3 - 2),
				Size = UDim2.fromOffset(448, 50),
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.X,
				ScrollingDirection = Enum.ScrollingDirection.X,
				ScrollBarThickness = 0,
				Children = buttons,
			})
		end

		local function who(): any
			if not ctx.Store:Get("profile.Folk") then
				return nil
			end
			local known = ctx.Store:Get("profile.Folk.asks") or "all"
			asks(known)
			local hides = ctx.Store:Get("profile.Hud.hides") or {}
			local list = {}
			for uid in hides do
				table.insert(list, tonumber(string.sub(uid, 2)) :: number)
			end
			table.sort(list, function(a, b)
				return hides["u" .. a] > hides["u" .. b]
			end)
			hidden(list)
			faces(false)
			return function()
				local some, open = #hidden() > 0, faces()
				return {
					if open then row() else nil,
					if open
						then nil
						else UI.Make("Frame", {
							BackgroundTransparency = 1,
							Size = UDim2.fromScale(1, 1),
							Children = {
								word("friends", "Who may invite me", 0, 3, 108),
								Kit.Pick({
									Name = "Asks",
									Value = asks,
									Changed = function(new: string)
										local before = known
										known = new
										task.spawn(function()
											if
												not Env.kernel.Net:Request("Folk.Asks", { who = new })
												and known == new
											then
												known = before
												asks(before)
											end
										end)
									end,
									Width = if some then 304 else 350,
									Position = UDim2.fromOffset(150, ROW * 3),
									Rows = {
										{ id = "all", text = "Everybody" },
										{ id = "friends", text = "Friends" },
										{ id = "none", text = "Nobody" },
									},
								}),
							},
						}),
					some and Kit.Button({
						Name = "ShowAll",
						Icon = "mute",
						Size = 44,
						Tone = if open then "main" else nil,
						Do = function()
							faces(not faces())
						end,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromOffset(480, ROW * 3 + 22),
					}) or nil,
				}
			end
		end

		local function switch(
			name: string,
			icon: string,
			text: string,
			row: number,
			value: any,
			changed: any?
		): any
			return {
				word(icon, text, 0, row, 360),
				Kit.Switch({
					Name = name,
					Value = value,
					Position = UDim2.fromOffset(428, ROW * row),
					Changed = changed,
				}),
			}
		end

		-- Two moving pictures: one taps the one one likes to look at.
		local function look(wild: boolean): any
			local name = if wild then "Wild" else "Calm"
			local x = if wild then 456 else 384
			local function mine(): boolean
				return Prefs.Motion() == wild
			end
			return {
				Kit.Button({
					Name = name,
					Icon = string.lower(name),
					Size = 56,
					Tone = function()
						return if mine() then "main" else "soft"
					end,
					Do = function()
						Prefs.Motion(wild)
					end,
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.fromOffset(x, 0),
				}),
				function()
					return mine()
							and Kit.Icon("check", {
								Name = "Mine",
								Size = 24,
								On = "page",
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromOffset(x + 24, 48),
								ZIndex = 6,
							})
						or nil
				end,
			}
		end

		local function easier(): any
			return Kit.Page({
				Name = "Easier",
				Title = "Easier to play",
				Width = 540,
				Height = 304,
				Seed = 5,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Close = function()
					second(false)
				end,
				Children = {
					Kit.Icon(
						"camera",
						{ Size = 32, On = "page", AnchorPoint = CENTRE, Position = UDim2.fromOffset(0, 28) }
					),
					Kit.Text({
						Text = "How do you like to look?",
						Align = "left",
						AnchorPoint = CENTRE,
						Position = UDim2.fromOffset(40, 28),
						Size = UDim2.fromOffset(300, 48),
					}),
					look(false),
					look(true),
					UI.Make("Frame", {
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(0, 14),
						Size = UDim2.fromScale(1, 1),
						Children = {
							switch("Left", "lefthand", "Buttons for the left hand", 1, Prefs.LeftHanded),
							switch("Taps", "hand", "Tap once, do not hold", 2, Prefs.Taps),
							switch("Gentle", "clock", "More time for everything", 3, Prefs.Gentle),
							switch("Buzz", "bolt", "Buzz", 4, Prefs.Haptics, function(on)
								if on and ctx.Stage and ctx.Stage.Buzz then
									ctx.Stage.Buzz("heavy")
								end
							end),
						},
					}),
				},
			})
		end

		local function first(): any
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
					word("rainbow", "Picture", 0, 1, 100),
					Kit.Pick({
						Name = "Picture",
						Value = picture,
						Width = 350,
						Position = UDim2.fromOffset(150, ROW),
						Rows = {
							{ id = "0", text = "Auto" },
							{ id = "1", text = "Fast" },
							{ id = "2", text = "Nice" },
							{ id = "3", text = "Best" },
						},
					}),
					word("flag", "Language", 0, 2, 100),
					Kit.Pick({
						Name = "Language",
						Value = Prefs.Language,
						Width = 350,
						Position = UDim2.fromOffset(150, ROW * 2),
						Rows = {
							{ id = "en", text = "English", raw = true },
							{ id = "es", text = "Español", raw = true },
							{ id = "pt", text = "Português", raw = true },
						},
					}),
					who(),
					Kit.Button({
						Name = "ToEasier",
						Text = "Easier to play",
						Icon = "hand",
						Tone = "soft",
						Size = 44,
						Width = 250,
						Do = function()
							second(true)
						end,
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.fromOffset(250, ROW * 4 + 1),
					}),
				},
			})
		end

		local function page(): any
			return function()
				return if second() then easier() else first()
			end
		end

		return {
			Root = root,
			Open = function()
				second(false)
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
