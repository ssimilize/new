--[[
	Map: the quilt itself. Nine lands, each a patch of its own stuff. What you have found is on it in felt, what you have not
	is chalk; a land that is not open yet lies folded under wool, a needle in it; where you stand your monster stands. At most three pins. A tap on a land says its name; there is no list.
	A folded land that has its day says how many mornings are left (content/Opening). The little house is home: a tap goes there.
	On the left stand the friends on Roblox who are here (Hud:Pals), in a loop of gold: each has her face on the quilt where she is NOW, and a
	tap on one of the two goes there. Who is in a dream, a film, a night or behind a shut gate is pale and has a sign. The hand calls them: "come!"
	Under the quilt the Hills of the land that was tapped (HillRows).
	Below them the ranches, with a little house at the face of the owner, small on the quilt (not those of friends who are here) and large beside it, where a tap visits: ranches
	lie closer together than thumbs. Those of friends first; the hidden ones not at all.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands) :: any
local Live = require(ReplicatedStorage.Packages.Live)
local Opening = require(ReplicatedStorage.Content.Opening) :: any
local HillRows = require(script.Parent.Parent.HillRows) :: any

local OVER = 5 -- so far one patch lies over the next
local SIDE = 1300
local Env = require(game:GetService("Players").LocalPlayer.PlayerScripts:WaitForChild("Core").UI.Env) :: any
local CENTRE = Vector2.new(0.5, 0.5)

local PLACES: { [string]: any } = {} -- where a ranch can lie
for _, list in { Lands.SITES, Lands.BEDS } do
	for _, row in list do
		PLACES[row.id] = row
	end
end

return {
	Build = function(ctx)
		local Hud = ctx:Get("Hud")
		local Kit, UI = Hud.Kit, ctx.UI
		local root = UI.Make("Frame", {
			Name = "Map",
			BackgroundTransparency = 1,
			AnchorPoint = CENTRE,
			-- a little up when the Hills hang under it
			Position = UDim2.new(
				0.5,
				0,
				0.5,
				if ReplicatedStorage.Systems:FindFirstChild("Hills") then -12 else 12
			),
		})
		local stop: any

		-- Laid out anew at every opening: on a PC the window may have become smaller.
		local function lay(): () -> any
			-- as large as the screen allows: what is on a patch grows with it, what a thumb takes stays as it is
			local k = math.clamp(math.min((Kit.Screen.X - 170) / 356, (Kit.Screen.Y - 64) / 212), 1, 1.7)
			local function grown(points: number): number
				return math.floor(points * k + 0.5)
			end
			local WIDE, HIGH = grown(122), grown(74) -- a patch
			local wide, high = WIDE * 3 - OVER * 2, HIGH * 3 - OVER * 2
			root.Size = UDim2.fromOffset(wide, high)

			-- from the world to points of the quilt
			local function spot(x: number, z: number): UDim2
				local u, v = math.clamp(x / SIDE + 1.5, 0.05, 2.95), math.clamp(z / SIDE + 1.5, 0.05, 2.95)
				return UDim2.fromOffset(u / 3 * wide, v / 3 * high)
			end

			-- Wool over a folded land, its colour shows at the edges; the needle that holds the thread stands in it.
			local function folded(column: number, line: number): any
				local lean = if (column + line) % 2 == 0 then 1 else -1
				local eye = Vector2.new(WIDE / 2 + grown(40) * lean, 7)
				return {
					Kit.Cloud({
						Size = grown(98),
						AnchorPoint = CENTRE,
						Position = UDim2.new(0.5, grown(-8) * lean, 0.5, 2),
						ZIndex = 2,
					}),
					UI.Make("Frame", {
						Name = "Stuck",
						BackgroundTransparency = 1,
						AnchorPoint = CENTRE,
						Position = UDim2.new(0.5, grown(31) * lean, 0.5, -4),
						Size = UDim2.fromOffset(grown(52), 6),
						Rotation = 90 + 20 * lean, -- its eye above, its point in the wool
						ZIndex = 4,
						Children = { Kit.Needle({ Size = grown(52) }) },
					}),
					Kit.Line({ -- the thread one will pull one day
						Name = "Thread",
						From = eye,
						To = Vector2.new(WIDE / 2 + grown(52) * lean, HIGH - 12),
						Bend = -9 * lean,
						Pitch = 6,
						Colour = Color3.fromRGB(255, 200, 60),
						Sewn = true,
						ZIndex = 5,
					}),
				}
			end

			-- Mornings until it opens; nil: nobody knows yet.
			local function mornings(id: string): number?
				local now = ctx:Now()
				for _, one in Opening.next(now, 99) do
					if one.id == id then
						return math.max(1, math.ceil((one.at - now) / 86400))
					end
				end
				return nil
			end

			local function land(row: any, said: any): any
				local soon = if Lands.open(row.id) then nil else mornings(row.id)
				local column, line = row.at[1] + 1, row.at[2] + 1
				local open = Lands.open(row.id)
				local known = open and Hud:Knows(row.id)
				local x, y = column * (WIDE - OVER), line * (HIGH - OVER)
				local turn = ((column * 7 + line * 5) % 5 - 2) * 0.5
				local families = {}
				for index, id in row.homes do
					local found = Hud:Found(id)
					families[index] = Kit.Outline({
						Name = id,
						Line = id,
						Form = 1,
						Size = grown(25),
						State = if found then "now" else "chalk",
						AnchorPoint = CENTRE,
						Position = UDim2.fromOffset(WIDE / 2 + (index - 2.5) * grown(26), HIGH - grown(24)),
						ZIndex = 3,
					})
				end
				return Kit.Pressable({
					Do = function()
						said(row.id)
					end,
				}, function(on)
					local art = UI.Make("Frame", {
						Name = "Art",
						BackgroundTransparency = 1,
						AnchorPoint = CENTRE,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(WIDE, HIGH),
						Rotation = turn,
						Children = {
							Kit.Patch({
								Stuff = row.stuff,
								Tone = if known then "bit" else "page",
								Round = 9,
								Seed = column * 3 + line + 2,
								Size = UDim2.fromOffset(WIDE, HIGH),
							}),
							if not open
								then folded(column, line)
								elseif known then families
								else Kit.Outline({ -- somebody lives there, and nobody has told you more
									Name = "Somebody",
									Line = row.homes[3],
									Form = 3,
									Size = grown(46),
									State = "chalk",
									AnchorPoint = CENTRE,
									Position = UDim2.fromScale(0.5, 0.52),
									ZIndex = 3,
								}),
						},
					})
					return UI.Make("TextButton", {
						Name = "Land_" .. row.id,
						Position = UDim2.fromOffset(x, y),
						Size = UDim2.fromOffset(WIDE, HIGH),
						ZIndex = 1 + (column + line) % 2,
						On = on,
						Children = {
							art,
							soon and Kit.Label({
								Name = "Soon",
								Text = tostring(soon),
								Raw = true,
								Icon = "sun",
								Tall = 11,
								AnchorPoint = CENTRE,
								Position = UDim2.new(0.5, 0, 0.5, grown(4)),
								ZIndex = 6,
							}) or nil,
						},
					}),
						art
				end)
			end

			-- Where to, close the map, and say why not.
			local function go(how: () -> (boolean, any))
				ctx.Router:Close()
				task.spawn(function()
					local ok, why = how()
					if not ok and type(why) == "string" and why ~= "TooFast" then
						Hud:Toast({ Text = why, Icon = "home" })
					end
				end)
			end

			local GOLD = Color3.fromRGB(255, 200, 60)

			local Mount = ctx:Get("Mount")
			-- Why nobody can go to her now.
			local SIGNS: { [string]: string } =
				{ dream = "moon", night = "moon", film = "camera", gate = "lock", fight = "ring" }
			local there = ctx:Use("session.Hud.pals") -- as long as the map is open, she moves on it
			-- one column, two when there are many and there is room
			local down = math.max(1, (high + 24) // 50)
			local most = down * (if Kit.Screen.X - wide > 260 then 2 else 1)
			local function seat(index: number, all: number): UDim2
				local column, line = (index - 1) // down, (index - 1) % down
				local lines = math.min(down, all - column * down)
				return UDim2.new(0, -34 - column * 46, 0.5, (line - (lines - 1) / 2) * 50)
			end

			-- The friends who are here: -> faces on the quilt, buttons beside it
			local function pals(): ({ any }, { any })
				local flat, tall = {}, {}
				for index, one in Hud:Pals() do
					if index > math.max(4, most - 1) then -- one place is for the button that calls them
						break
					end
					local function row(): any
						return (there() or {})[one.uid]
					end
					local function shut(): string?
						local now = row()
						return now and now.why and SIGNS[now.why] or nil
					end
					local function pale(): number
						local now = row()
						return if now and (not now.why or now.why == "fight" or now.why == "cave")
							then 0
							else 0.45
					end
					local function face(name: string, side: number, more: any): any
						local props = {
							Class = "ImageButton",
							Name = name .. index,
							User = one.user,
							Side = side,
							Friend = true,
							AutoButtonColor = false,
							ImageTransparency = pale,
							Visible = function()
								return row() ~= nil
									and not (Mount and Mount.Hidden and Mount:Hidden(one.user))
							end,
							SelectionImageObject = Env.ClothRing,
							Children = {
								function()
									local sign = shut()
									return sign
											and Kit.Icon(sign, {
												Name = "Shut",
												Size = side * 0.52,
												On = "page",
												AnchorPoint = CENTRE,
												Position = UDim2.fromScale(0.84, 0.84),
												ZIndex = 3,
											})
										or nil
								end,
							},
							On = {
								Activated = function()
									ctx.Router:Close()
									Hud:Go(one.user)
								end,
							},
						}
						for key, value in more do
							props[key] = value
						end
						return Hud:Face(props)
					end
					table.insert(
						flat,
						face("PalAt", 34, {
							ZIndex = 10,
							Selectable = false, -- the pad has the one on the left
							Position = function()
								local now, here = row(), Hud:Where()
								if not now then
									return UDim2.fromOffset(0, 0)
								end
								-- side by side with me when she is that near
								local beside = here
									and math.abs(here.X - now.x) < 330
									and math.abs(here.Z - now.z) < 420
								return spot(now.x, now.z)
									+ UDim2.fromOffset(
										if beside then (if now.x < here.X then -34 else 34) else 0,
										0
									)
							end,
						})
					)
					table.insert(tall, function(place: UDim2): any
						return face("Pal", 44, { ZIndex = 9, Position = place })
					end)
				end
				if #tall > 0 then
					table.insert(tall, function(place: UDim2): any
						return Kit.Button({
							Name = "Call",
							Icon = "hand",
							Tone = "main",
							Size = 44,
							AnchorPoint = CENTRE,
							Position = place,
							ZIndex = 9,
							Do = function()
								ctx.Router:Close()
								Hud:Call()
							end,
						})
					end)
				end
				return flat, tall
			end

			-- The ranches of the others, friends first; beside the quilt after `first` others.
			local function ranches(before: number): ({ any }, { any })
				local list = {}
				local friends = ctx.Store:Get("session.Home.friends") or {}
				local hidden = ctx.Store:Get("session.Hud.hidden") or {}
				for id, row in ctx.Store:Get("global.Home.sites") or {} do
					local place = PLACES[id]
					if row and place and row.user ~= ctx.Player.UserId and not hidden["u" .. row.user] then
						table.insert(list, {
							id = id,
							at = place,
							user = row.user,
							friend = friends["u" .. row.user] == true,
						})
					end
				end
				table.sort(list, function(a, b)
					if a.friend ~= b.friend then
						return a.friend
					end
					return a.user < b.user
				end)
				local function face(kind: string, one: any, side: number, more: any): any
					local props = {
						Image = "rbxthumb://type=AvatarHeadShot&id=" .. one.user .. "&w=100&h=100",
						BackgroundColor3 = Color3.fromRGB(255, 244, 224),
						AnchorPoint = CENTRE,
						Size = UDim2.fromOffset(side, side),
						Children = {
							UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
							UI.Make("UIStroke", {
								Thickness = if side < 30 then 1.5 else 3,
								Color = if one.friend then GOLD else Color3.fromRGB(58, 36, 60),
								ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
							}),
						},
					}
					for key, value in more do
						props[key] = value
					end
					return UI.Make(kind, props)
				end
				local flat, tall = {}, {}
				for index = 1, math.min(most - before, #list) do
					local one = list[index]
					if not Hud:Pal(one.user) then -- a friend who is here has her face where she is, not a second one at home
						table.insert(
							flat,
							face("ImageLabel", one, 17, {
								Name = "Lives_" .. one.id,
								Position = spot(one.at.x, one.at.z),
								ZIndex = if one.friend then 7 else 6,
							})
						)
					end
					table.insert(tall, function(place: UDim2): any
						local button = face("ImageButton", one, 44, {
							Name = "Ranch_" .. one.id,
							AutoButtonColor = false,
							Position = place,
							ZIndex = 9,
							SelectionImageObject = Env.ClothRing,
							On = {
								Activated = function()
									go(function()
										return Env.kernel.Net:Request("Home.Visit", { site = one.id })
									end)
								end,
							},
						})
						Kit.Icon("home", { -- her house, not she
							Name = "House",
							Size = 24,
							On = "page",
							AnchorPoint = CENTRE,
							Position = UDim2.fromScale(0.86, 0.84),
							ZIndex = 3,
						}).Parent =
							button
						return button
					end)
				end
				return flat, tall
			end

			-- Everybody else: on the quilt, and in the column beside it.
			local function others(): { any }
				local flat, tall = pals()
				local houses, doors = ranches(#tall)
				table.move(houses, 1, #houses, #flat + 1, flat)
				table.move(doors, 1, #doors, #tall + 1, tall)
				for index, build in tall do
					table.insert(flat, build(seat(index, #tall)))
				end
				return flat
			end

			local function home(): any
				local Home = ctx:Get("Home")
				local at = Home and Home.Where and Home:Where()
				if not at then
					return nil
				end
				-- while I am there it stands beside me, not on me
				local here = Hud:Where()
				local near = here and math.abs(here.X - at.X) < 380 and math.abs(here.Z - at.Z) < 450
				return Kit.Button({
					Name = "Home",
					Icon = "home",
					Tone = "main",
					Size = 38,
					AnchorPoint = CENTRE,
					Position = spot(at.X, at.Z) + UDim2.fromOffset(if near then 36 else 0, 0),
					ZIndex = 9,
					Do = function()
						go(function()
							return Home:Go()
						end)
					end,
				})
			end

			local function build(): any
				local here = Hud:Where() or Vector3.zero
				local said = Live.Value(Lands.at(here.X, here.Z))
				local children = {}
				for _, row in Lands.List do
					table.insert(children, land(row, said))
				end
				for index, mark in Hud:Marks() do
					-- the twin egg and the cloud with ears move: they say themselves where they are
					local at = type(mark.at) == "function" and mark.at()
						or Vector3.new(mark.x or 0, 0, mark.z or 0)
					table.insert(
						children,
						Kit.Pin({
							Name = "Pin" .. index,
							Size = 30,
							Colour = mark.colour,
							Position = spot(at.X, at.Z),
							ZIndex = 7,
						})
					)
				end
				for _, face in others() do
					table.insert(children, face)
				end
				table.insert(children, home())
				table.insert(children, HillRows.Build(ctx, said, wide))
				local lead = Hud:Lead()
				table.insert(
					children,
					Kit.Outline({
						Name = "Me",
						Line = if lead then lead.line else "staticat",
						Form = 1,
						Size = grown(34),
						State = "now",
						Loop = Color3.fromRGB(255, 200, 60),
						AnchorPoint = Vector2.new(0.5, 0.8),
						Position = spot(here.X, here.Z),
						ZIndex = 8,
					})
				)
				table.insert(
					children,
					Kit.Label({
						Name = "Said",
						Text = function()
							return Lands.ById[said()].name
						end,
						Tall = 12,
						AnchorPoint = Vector2.new(0.5, 1),
						Position = UDim2.new(0.5, 0, 0, 7), -- over the edge of the quilt: on a phone it ends at the glass
						ZIndex = 10,
					})
				)
				-- What else there is hangs beside the quilt, so that the glass outside stays empty.
				local beside = {
					{ "book", "Book", "Friends.Book" },
					{ "camera", "Photo", "Hud.Photo" },
					{ "gear", "Settings", "Hud.Settings" },
				}
				for index, one in beside do
					table.insert(
						children,
						Kit.Button({
							Name = one[2],
							Icon = one[1],
							Size = 52,
							Do = function()
								if one[1] == "camera" then
									ctx.Router:Close()
								end
								ctx.Router:Open(
									one[3],
									if one[1] == "book" then { land = Env.peek(said) } else nil
								)
							end,
							AnchorPoint = CENTRE,
							Position = UDim2.new(1, 44, 0.5, 14 + (index - 2) * grown(62)),
							ZIndex = 9,
						})
					)
				end
				table.insert(
					children,
					Kit.Ribbon({
						Do = function()
							ctx.Router:Close()
						end,
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.new(1, -26, 0, -22),
						ZIndex = 9,
					})
				)
				return children
			end
			return build
		end

		return {
			Root = root,
			Open = function()
				stop = stop or UI.Mount(root, lay())
			end,
			Close = function()
				local old = stop
				stop = nil
				if old then
					task.delay(0.3, old)
				end
			end,
		}
	end,
}
