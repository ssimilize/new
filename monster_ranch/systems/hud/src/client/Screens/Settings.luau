--[[
	Settings: eight things on one page. Everything happens in the frame of the touch: the music gets louder under the finger,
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

		local function show(user: number)
			local left = {}
			for _, one in hidden() do
				if one ~= user then
					table.insert(left, one)
				end
			end
			hidden(left)
			task.spawn(function()
				Env.kernel.Net:Request("Hud.Show", { user = user })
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
				Position = UDim2.fromOffset(0, ROW * 4 - 2),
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
			asks(ctx.Store:Get("profile.Folk.asks") or "all")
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
								word("friends", "Who may invite me", 0, 4, 108),
								Kit.Pick({
									Name = "Asks",
									Value = asks,
									Changed = function(new: string)
										task.spawn(function()
											Env.kernel.Net:Request("Folk.Asks", { who = new })
										end)
									end,
									Width = if some then 304 else 350,
									Position = UDim2.fromOffset(150, ROW * 4),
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
						Position = UDim2.fromOffset(480, ROW * 4 + 22),
					}) or nil,
				}
			end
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
					word("rocket", "Wild camera", 252, 1, 130), -- shakes, swings and fast flights
					Kit.Switch({
						Name = "Motion",
						Value = Prefs.Motion,
						Position = UDim2.fromOffset(428, ROW),
					}),
					word("rainbow", "Picture", 0, 2, 100),
					Kit.Pick({
						Name = "Picture",
						Value = picture,
						Width = 350,
						Position = UDim2.fromOffset(150, ROW * 2),
						Rows = {
							{ id = "0", text = "Auto" },
							{ id = "1", text = "Fast" },
							{ id = "2", text = "Nice" },
							{ id = "3", text = "Best" },
						},
					}),
					word("flag", "Language", 0, 3, 100),
					Kit.Pick({
						Name = "Language",
						Value = Prefs.Language,
						Width = 350,
						Position = UDim2.fromOffset(150, ROW * 3),
						Rows = {
							{ id = "en", text = "English", raw = true },
							{ id = "es", text = "Español", raw = true },
							{ id = "pt", text = "Português", raw = true },
						},
					}),
					who(),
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
