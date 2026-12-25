--[[
	Album: one friend on a page. On the left it lives in a hoop, under it the four bodies it can have: felt = it can, chalk = not
	yet, and the seam between them grows with every first time. On the right its first times, 36 of them, each a patch of the land
	where it was; the photo taken at that moment lies on it as long as this visit lasts.
	Left and right turn to the next friend. Two buttons: ride it, or let it come along (again: it stays at home). Beside the hoop a hanger and a bowl: each lays
	a tray over its first times, with the coats and hats it can wear, or with what it likes best of my basket (HANDS.md 4).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Coats = require(ReplicatedStorage.Content.Coats)
local Foods = require(ReplicatedStorage.Content.Foods)
local Lines = require(ReplicatedStorage.Content.Lines)
local Live = require(ReplicatedStorage.Packages.Live)
local Loves = require(ReplicatedStorage.Systems.Hold.Config)
local Memories = require(ReplicatedStorage.Content.Memories)
local Toys = require(ReplicatedStorage.Content.Toys)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Config = require(ReplicatedStorage.Systems.Friends.Config)
local Hats = require(script.Parent.Parent.Hats)
local Icons = require(script.Parent.Parent.Icons)
local Photos = require(script.Parent.Parent.Photos)

local WIDE, HIGH = 540, 300
local CELL, ROW = 48, 6
local TILE = 72 -- one thing on the tray
local TREATS = 3 -- so many of my basket, what it likes best first
local LEAVE = 0.25
local FORMS = { 24, 30, 38, 46 }

return {
	Build = function(ctx)
		local UI = ctx.UI
		local Make = UI.Make
		local Kit = ctx:Get("Hud").Kit
		local Friends = ctx:Get("Friends")
		local shown = Live.Value("m1")
		local typed = Live.Value(nil :: string?)
		local tray = Live.Value(nil :: string?) -- "wear" | "eat"
		local act = Live.Value(nil :: string?) -- what it does in the hoop for a moment
		local save = ctx:Use("profile.Friends")

		-- Whose page it is, without being told when it turns.
		local function now(): string
			return Live.Untrack(function()
				return shown()
			end)
		end
		local function monster(): any
			local all = (save() or {}).monsters or {}
			return all[shown()]
		end
		local function count(): number
			local n = 0
			for _ in (monster() or { memories = {} }).memories do
				n += 1
			end
			return n
		end
		local function holds(): number
			local one = monster()
			return if one then Big.holds(count(), one.start) else 0
		end
		-- How far the seam to the next body is sewn.
		local function far(): number
			local n, size = count(), holds()
			if size >= 3 then
				return 1
			end
			local from = if size == 0 then 0 else Big.MEMORIES[size]
			return math.clamp((n - from) / (Big.MEMORIES[size + 1] - from), 0, 1)
		end
		local function place(): number?
			return table.find((save() or {}).team or {}, shown())
		end
		local function turn(by: number)
			local list = Friends:List()
			local at = table.find(list, now()) or 1
			shown(list[(at - 1 + by) % #list + 1])
			act(nil)
		end
		local function team(first: boolean)
			local id = now()
			local list = { id }
			for _, other in Friends:Team() do
				if other ~= id and #list < 3 then
					table.insert(list, other)
				end
			end
			if not first then
				-- Behind the one she rides; the last one makes room.
				table.remove(list, 1)
				if #list > 2 then
					table.remove(list)
				end
				table.insert(list, id)
			end
			task.spawn(function()
				ctx.Net:Request("Team", { ids = list })
			end)
		end
		-- A place on the bench may stay empty on purpose (NUMBERS.md 22.17). Whom she rides stays, so somebody is always left.
		local function sit()
			local list, id = Friends:Team(), now()
			local at = table.find(list, id)
			if at and at > 1 then
				table.remove(list, at)
				task.spawn(function()
					ctx.Net:Request("Team", { ids = list })
				end)
			end
		end

		-- ─── The tray ────────────────────────────────────────────────────────────

		local function sorry(why: any)
			if type(why) == "string" then
				ctx:Get("Hud"):Toast({ Text = why, Icon = "heart" })
			end
		end

		-- Tap = on, tap again = off.
		local function dress(what: string, id: string)
			local one = Friends:Get(now())
			if one then
				local args: any = { id = now() }
				args[what] = if one[what] == id then "none" else id
				task.spawn(function()
					local ok, why = ctx.Net:Request("Dress", args)
					if ok then
						ctx.Stage.Sound:Voice(one.line, "proud")
					else
						sorry(why)
					end
				end)
			end
		end

		local function feed(food: string)
			local id = now()
			local one = Friends:Get(id)
			local Hold = ctx:Get("Hold")
			if one and Hold and Hold.Treat then
				task.spawn(function()
					local ok, got = Hold:Treat(food, id)
					if not ok then
						sorry(got)
					elseif now() == id then
						act("eat")
						ctx.Stage.Sound:Voice(one.line, "eats")
						task.wait(1.6)
						if now() == id then
							act(if got.love then "cheer" else nil)
							if got.love then
								ctx.Stage.Sound:Voice(one.line, "happy")
								task.wait(2)
								act(nil)
							end
						end
					end
				end)
			end
		end

		-- What of my basket it likes: its favourite, then what grows at its home, then the rest.
		local function treats(): { any }
			local one = monster()
			local have = ctx.Store:Get("profile.Bag.treat") or {}
			local list = {}
			for _, food in if one then Foods.List else {} do
				local n = have[food.id] or 0
				if n > 0 then
					local love = if Loves.favourite(one.line) == food.id
						then 2
						elseif food.world == Lines.ById[one.line].world then 1
						else 0
					table.insert(list, { food = food, n = n, love = love })
				end
			end
			table.sort(list, function(a, b)
				if a.love ~= b.love then
					return a.love > b.love
				end
				return a.food.index < b.food.index
			end)
			return table.move(list, 1, TREATS, 1, {})
		end

		local function window(food: any): any
			local thing = ctx.World.Kit:Get(food.world .. "/food_" .. food.id)
			thing:PivotTo(CFrame.new())
			local camera = Make(
				"Camera",
				{ FieldOfView = 30, CFrame = CFrame.lookAt(Vector3.new(1.6, 2.2, 6), Vector3.new(0, 0.9, 0)) }
			)
			return Make("ViewportFrame", {
				Name = "Food",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				CurrentCamera = camera,
				Children = { camera, thing },
			})
		end

		local function tile(index: number, name: string, tip: string, fn: () -> (), children: { any }): any
			local cell: any
			cell = Make("TextButton", {
				Name = name,
				Text = "",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset((index - 1) % 4 * TILE, (index - 1) // 4 * TILE),
				Size = UDim2.fromOffset(TILE - 4, TILE - 4),
				On = {
					Activated = function()
						Kit.Tip(cell, tip)
						fn()
					end,
				},
				Children = children,
			})
			return cell
		end

		local function worn(what: string, id: string): any
			return function()
				local one = monster()
				return if one and one[what] == id
					then Kit.Icon("check", {
						Size = 24,
						On = "main",
						AnchorPoint = Vector2.new(1, 1),
						Position = UDim2.fromScale(1, 1),
						ZIndex = 3,
					})
					else nil
			end
		end

		local function wear(): { any }
			local cells = {}
			local wardrobe = (save() or {}).wardrobe or {}
			for _, coat in Coats.List do
				local mine = wardrobe["coat_" .. coat.id] == true
				table.insert(
					cells,
					tile(#cells + 1, "Coat_" .. coat.id, coat.name, function()
						if mine then
							dress("coat", coat.id)
						end
					end, {
						Kit.Outline({
							Line = function()
								local one = monster()
								return one and one.line
							end,
							Form = 1,
							Size = 52,
							Loop = if mine then coat.colour else nil,
							State = if mine then "now" else "chalk",
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
						}),
						worn("coat", coat.id),
					})
				)
			end
			for name in wardrobe do
				local id = string.match(name, "^hat_(.+)$")
				local hat = id and Toys.HatById[id]
				if hat then
					table.insert(
						cells,
						tile(#cells + 1, "Hat_" .. id, hat.name, function()
							dress("hat", id)
						end, {
							Kit.Icon("crown", {
								Size = 44,
								On = "page",
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.5),
							}),
							worn("hat", id),
						})
					)
				end
			end
			return cells
		end

		local function eat(): { any }
			local cells = {}
			for index, row in treats() do
				table.insert(
					cells,
					tile(index, "Treat_" .. row.food.id, row.food.name, function()
						feed(row.food.id)
					end, {
						window(row.food),
						Kit.Text({
							Name = "Count",
							Raw = true,
							Text = tostring(row.n),
							AnchorPoint = Vector2.new(1, 1),
							Position = UDim2.fromScale(1, 1),
							Size = UDim2.fromOffset(28, 20),
							ZIndex = 3,
						}),
					})
				)
			end
			if #cells == 0 then
				-- Nothing in the basket: an empty bowl, and where to get something.
				table.insert(
					cells,
					Kit.Text({
						Name = "Empty",
						Text = "Your basket is empty. Treats grow by the roads.",
						Size = UDim2.new(1, -20, 0, 60),
						Position = UDim2.fromOffset(10, 20),
						Wrap = true,
					})
				)
			end
			return cells
		end

		local function hand(name: string, icon: string, which: string, x: number): any
			return Kit.Button({
				Name = name,
				Icon = icon,
				Size = 44,
				Tone = function()
					return if tray() == which then "main" else "soft"
				end,
				Position = UDim2.fromOffset(x, 54),
				Do = function()
					local open = Live.Untrack(function()
						return tray()
					end)
					tray(if open == which then nil else which)
				end,
			})
		end

		local function bodies(): any
			local list = {}
			local x = 0
			for size = 0, 3 do
				local side = FORMS[size + 1]
				table.insert(
					list,
					Kit.Outline({
						Name = "Body" .. size,
						Line = function()
							local one = monster()
							return one and one.line
						end,
						Form = size + 1,
						Size = side,
						State = function()
							return if size <= holds() then "now" else "chalk"
						end,
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.fromOffset(x, 46),
					})
				)
				x += side + 5
			end
			return list
		end

		local function memory(index: number, row: any): any
			local function done(): any
				return (monster() or { memories = {} }).memories[row.id]
			end
			local spot = UDim2.fromOffset((index - 1) % ROW * CELL, (index - 1) // ROW * CELL)
			local cell: any
			cell = Make("TextButton", {
				Name = "First_" .. row.id,
				Text = "",
				BackgroundTransparency = 1,
				Position = spot,
				Size = UDim2.fromOffset(CELL - 2, CELL - 2),
				On = {
					Activated = function()
						Kit.Tip(cell, row.name)
					end,
				},
				Children = {
					function()
						local how = done()
						if not how then
							return Kit.Icon(Icons[row.id], {
								Size = 28,
								On = "page",
								State = "no", -- there, but not yet: one must be able to see what it is
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.5),
							})
						end
						local land = string.match(tostring(how), "^(%S+)")
						local world = Worlds.ById[land] or Worlds.ById.toon
						local photo = Photos.Of(row.id, now())
						return Make("Frame", {
							Name = "Patch",
							Size = UDim2.new(1, -4, 1, -4),
							Position = UDim2.fromOffset(2, 2),
							Rotation = (index * 37 % 7) - 3,
							BackgroundColor3 = world.colours.base,
							Children = {
								Make("UICorner", { CornerRadius = UDim.new(0, 9) }),
								Make(
									"UIStroke",
									{ Thickness = 2, Color = Color3.new(1, 1, 1), Transparency = 0.1 }
								),
								if photo
									then Make("ImageLabel", {
										Name = "Photo",
										BackgroundTransparency = 1,
										Size = UDim2.fromScale(1, 1),
										Image = photo,
										ScaleType = Enum.ScaleType.Crop,
										Children = { Make("UICorner", { CornerRadius = UDim.new(0, 9) }) },
									})
									else Kit.Icon(Icons[row.id], {
										Size = 30,
										On = "main",
										AnchorPoint = Vector2.new(0.5, 0.5),
										Position = UDim2.fromScale(0.5, 0.5),
									}),
							},
						})
					end,
				},
			})
			return cell
		end

		-- The name is where one writes it: touch it and type. The server has it checked by Roblox before anybody sees it.
		local function called(): any
			return Make("Frame", {
				Name = "Called",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(-6, 100),
				Size = UDim2.fromOffset(212, 44),
				ZIndex = 3,
				Children = {
					Kit.Text({
						Name = "Name",
						Raw = true,
						Text = function()
							save()
							return if typed() then typed() else Friends:Called(shown())
						end,
						Position = UDim2.fromOffset(0, 8),
						Size = UDim2.new(1, 0, 0, 24),
						Wrap = false,
					}),
					UI.Field({
						Name = "Type",
						Value = typed,
						Clean = function(text: string)
							return string.sub(
								text,
								1,
								utf8.offset(text, Config.NAME + 1)
										and (utf8.offset(text, Config.NAME + 1) :: number) - 1
									or #text
							)
						end,
						Start = function()
							local one = monster()
							return if one then one.name else ""
						end,
						Done = function(text)
							typed(nil)
							local id = now()
							local one = Friends:Get(id)
							if one and text ~= one.name then
								task.spawn(function()
									local ok, why = ctx.Net:Request("Name", { id = id, name = text })
									if not ok and type(why) == "string" then
										ctx:Get("Hud"):Toast({ Text = why, Icon = "heart" })
									end
								end)
							end
						end,
					}),
				},
			})
		end

		local function page(): any
			local firsts = {}
			for index, row in Memories.List do
				table.insert(firsts, memory(index, row))
			end
			return Kit.Page({
				Title = "Album",
				Width = WIDE,
				Height = HIGH,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Close = function()
					ctx.Router:Close("Album")
				end,
				Children = {
					-- As it is: its stuff, its coat, its hat.
					Make("Frame", {
						Name = "Shown",
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(49, 5),
						Size = UDim2.fromOffset(102, 102),
						Children = {
							function()
								local one = monster()
								return if one
									then Kit.Picture({
										Name = "Hoop",
										Line = one.line,
										Form = holds() + 1,
										Stuff = one.stuff,
										Coat = one.coat or nil,
										Outfit = if one.hat then { hat = Hats.piece(one.hat) } else nil,
										Act = act(),
										Size = 102,
									})
									else nil
							end,
						},
					}),
					hand("Hanger", "hanger", "wear", -8),
					hand("Bowl", "bowl", "eat", 162),
					Kit.Button({
						Name = "Before",
						Icon = "arrowLeft",
						Size = 44,
						Position = UDim2.fromOffset(-8, 2),
						Do = function()
							turn(-1)
						end,
					}),
					Kit.Button({
						Name = "Next",
						Icon = "arrowRight",
						Size = 44,
						Position = UDim2.fromOffset(162, 2),
						Do = function()
							turn(1)
						end,
					}),
					called(),
					Make("Frame", {
						Name = "Bodies",
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(24, 130),
						Size = UDim2.fromOffset(160, 46),
						Children = bodies(),
					}),
					Kit.Thread({ Value = far, Width = 160, Position = UDim2.fromOffset(20, 178) }),
					Kit.Button({
						Name = "Ride",
						Text = function()
							return if place() == 1 then "You ride it" else "Ride"
						end,
						Width = 104,
						Size = 44,
						Off = function()
							return place() == 1
						end,
						Position = UDim2.fromOffset(-6, 192),
						Do = function()
							team(true)
						end,
					}),
					Kit.Button({
						Name = "Along",
						Icon = function()
							return if place() then "check" else "paw"
						end,
						Size = 44,
						Tone = "soft",
						Off = function()
							return place() == 1
						end,
						Position = UDim2.fromOffset(152, 192),
						Do = function() -- once: it comes along, again: it sits down
							if place() then
								sit()
							else
								team(false)
							end
						end,
					}),
					Make("ScrollingFrame", {
						Name = "Firsts",
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Position = UDim2.fromOffset(208, -4),
						Size = UDim2.fromOffset(ROW * CELL + 8, HIGH - 62),
						CanvasSize = UDim2.fromOffset(0, math.ceil(#Memories.List / ROW) * CELL),
						ScrollBarThickness = 4,
						ScrollingDirection = Enum.ScrollingDirection.Y,
						Visible = function()
							return tray() == nil
						end,
						Children = firsts,
					}),
					function()
						local which = tray()
						return if which
							then Make("ScrollingFrame", {
								Name = "Tray",
								BackgroundTransparency = 1,
								BorderSizePixel = 0,
								Position = UDim2.fromOffset(208, -4),
								Size = UDim2.fromOffset(ROW * CELL + 8, HIGH - 62),
								CanvasSize = UDim2.fromOffset(0, 4 * TILE),
								ScrollBarThickness = 4,
								ScrollingDirection = Enum.ScrollingDirection.Y,
								Children = if which == "wear" then wear() else eat(),
							})
							else nil
					end,
				},
			})
		end

		local root = Make("Frame", {
			Name = "Album",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: (() -> ())?
		return {
			Root = root,
			Open = function(params)
				tray(nil)
				act(nil)
				shown(params and params.id or Friends:Team()[1] or "m1")
				stop = UI.Mount(root, page)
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
