--[[
	Studio: the screen over the room. Left she stands, large and alive, and a finger turns her. Right hang photos of her on
	clothes lines, one for every piece, each on her own body. A tap puts it on: Gulp eats the old one, she shows herself.
	Nothing is ever locked away: what one does not have yet is borrowed for the mirror, and a ticket says how to get it.

	The board is the inside of Gulp's mouth, in the open world a page of cloth. Pages below: face, hair, outfit, wings, effects, motion, sets. Over the lines: the slots of the page, the paint, the filter.
	There is no button to save. Who leaves wears what is hers.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local shared = ReplicatedStorage.Systems.HeroStudio
local Colours = require(shared.Colours)
local Config = require(shared.Config)
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)
local Slots = require(shared.Slots)

local client = script.Parent.Parent
local Cloth = require(client.Cloth)
local Line = require(client.Line)
local Photo = require(client.Photo)
local Room = require(client.Room)
local Shoot = require(client.Shoot)
local State = require(client.State)
local Swatch = require(client.Swatch)
local Ways = require(client.Ways)
local Words = require(client.Words)

local rgb = Color3.fromHex
local function hex(value: number): Color3
	return rgb(string.format("%06X", value))
end

-- How rare: the colour of the peg and of the wall behind her in the photo.
local TIERS = { 0x9FB0C8, 0x54B9FF, 0xA06BFF, 0xFF9A2E, 0xFF5FA8 }
local WALLS = { 0xDCE6F2, 0xBFE4FF, 0xDCC8FF, 0xFFDDA8, 0xFFC4DE }

local PAINTS = {
	face = { { "skin", "Skin" }, { "eye", "Eyes" }, { "eye2", "Glow" }, { "brow", "Brows" } },
	hair = { { "hair", "Hair" }, { "tip", "Tips" }, { "brow", "Brows" } },
	outfit = {
		{ "main", "First" },
		{ "second", "Second" },
		{ "accent", "Third" },
		{ "metal", "Metal" },
		{ "glow", "Glow" },
	},
}
PAINTS.back = PAINTS.outfit
local WAY = { idle = true, go = true, fly = true } -- slots that are never empty: nothing chosen is the first of them
PAINTS.fx = PAINTS.outfit

local CENTRE = Vector2.new(0.5, 0.5)
local HANG = 10 -- pixels a card needs under its rope besides its own cell
local STRIP, TEETH = 56, 14 -- pixels: Gulp's upper lip with the slots on it, the teeth below
local LIP, LIP2, THROAT, DEEP = 0x5AD0C3, 0x2F98A0, 0xE0557A, 0x9A2A58

return {
	Build = function(ctx)
		local UI, Stage = Cloth(ctx), ctx.Stage
		local Make, Motion = UI.Make, UI.Motion
		local root = Make("Frame", {
			Name = "HeroStudio",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any
		local wanted: any

		local function peek(value: any): any
			return Live.Untrack(function()
				return value()
			end)
		end

		local function page(): any
			local state = State.new(ctx)
			local own = ctx:Get("HeroStudio")
			own.State = state
			if wanted and wanted.page then
				state:Go(wanted.page)
			end
			local room = Room.open(ctx, Look.dress(peek(state.Look)))

			-- The size of the picture in thumb pixels, and how it is shared. Of the whole screen: this one swells when it opens, and
			-- every card would be made again in every frame of that.
			local whole = root:FindFirstAncestorWhichIsA("ScreenGui") or root
			local size = Live.Value(Vector2.new(568, 320))
			local function measure()
				local real = whole.AbsoluteSize
				if real.X > 0 then
					size(real / UI.Hud.scale(real))
				end
			end
			local sized = whole:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure)
			measure()
			local board = Live.Map(function() -- how wide the board on the right is
				return math.clamp(math.floor(size().X * 0.585), 326, 560)
			end)
			local function left(): number
				return size().X - board() - 8
			end
			Live.Effect(function()
				room:Share(left() / 2 / size().X)
			end)

			-- ─── Gulp speaks ─────────────────────────────────────────────────────

			local said = Live.Value(nil :: string?)
			local mode = Live.Value(nil :: string?) -- "film" or "photo": she has the screen for herself (Shoot)
			local staged = Live.Map(function()
				return mode() ~= nil
			end)
			local grand = Live.Value(nil :: any) -- the row of the rare piece whose moment it is
			local quiet: any
			local count = 0
			local function say(kind: string)
				local list = Words[kind]
				if not list then
					return
				end
				count += 1
				said(list[(count * 7) % #list + 1])
				if quiet then
					quiet()
				end
				quiet = Motion.after(2.6, function()
					said(nil)
				end)
			end

			-- ─── What happens when something changes ─────────────────────────────

			local function view()
				local slot = Slots.ById[peek(state.Slot)]
				local at = peek(state.Page)
				room:View(
					if at == "sets"
							or at == "motion"
							or at == "fx"
						then "whole"
						elseif slot then slot.view
						else "whole"
				)
			end
			Motion.watch(function()
				state.Page()
				state.Slot()
				state.Paint()
			end, view)
			-- ─── Clothes fly ─────────────────────────────────────────────────────

			local from: Vector2? = nil -- the middle of the photo that was tapped, in pixels of the picture
			local function middle(thing: GuiObject): Vector2
				return thing.AbsolutePosition - whole.AbsolutePosition + thing.AbsoluteSize / 2
			end
			-- A thing in a high arc, turning over: from the line to her, from her into the mouth behind her.
			local function fling(
				icon: string,
				start: Vector2,
				goal: Vector2,
				seconds: number,
				small: boolean,
				done: () -> ()
			)
				local scale = UI.Hud.scale(whole.AbsoluteSize)
				local thing: any
				local gone = UI.Mount(root, function()
					thing = UI.Icon(icon, {
						Size = 52,
						AnchorPoint = CENTRE,
						Position = UDim2.fromOffset(start.X / scale, start.Y / scale),
						ZIndex = 9,
					})
					return thing
				end)
				local high = math.max(46, (start - goal).Magnitude / scale * 0.24)
				Motion.tween(seconds, function(u: number)
					local at = start:Lerp(goal, u) / scale
					thing.Position = UDim2.fromOffset(at.X, at.Y - 4 * high * u * (1 - u))
					thing.Rotation = (if small then -300 else 200) * u
					local grow = if small then 1 - 0.6 * u else 0.7 + 0.5 * math.sin(u * math.pi)
					thing.Size = UDim2.fromOffset(52 * grow, 52 * grow)
				end, function()
					gone()
					done()
				end)
			end

			-- ─── A rare one ──────────────────────────────────────────────────────

			local function moment(row: any)
				own.Shown[row.path] = true
				room:Moment(row)
				Motion.after(0.6, function()
					grand(row)
				end)
				Motion.after(3, function()
					if peek(grand) == row then
						grand(nil)
					end
				end)
			end

			local soon: any
			local function dress(after: number)
				if soon then
					soon()
				end
				soon = Motion.after(after, function()
					room:Dress(Look.dress(peek(state.Look)))
				end)
			end
			-- She has it on now.
			local function wears(row: any)
				Stage.Sound:Play("pop")
				Stage.Buzz("light")
				Stage.Fx:Burst("stars", room.Hero:Middle().Position, { size = 0.8 })
				if row.tier >= 4 and not own.Shown[row.path] then
					moment(row)
					say("great")
				else
					room:Try(row)
					say(if Slots.ById[row.slot].kind == "stuff" then "stuff" else "put")
				end
			end
			local listening = state.Changed:Connect(function(what: string, row: any, old: string?)
				if what == "keep" then
					Stage.Sound:Play("nope")
					say("keep")
					return
				end
				local start = from
				from = nil
				local kind = row and Slots.ById[row.slot].kind
				if start and row and (kind == "wear" or kind == "face" or kind == "stuff") then
					-- What she had on flies into the mouth behind her, what she gets comes from the line.
					if what == "off" or old and kind == "wear" then
						fling(
							Slots.ById[row.slot].icon,
							room:Aim("her"),
							room:Aim("mouth"),
							0.34,
							true,
							function()
								room:Bite()
								Stage.Sound:Play("gulp")
							end
						)
					end
					if what == "put" then
						dress(0.24)
						fling(Slots.ById[row.slot].icon, start, room:Aim("her"), 0.26, false, function()
							if peek(state.Look).wear[row.slot] == row.id then
								wears(row)
							end
						end)
						return
					end
				end
				-- A row of quick taps dresses her once, not five times.
				dress(if what == "colour" then 0.12 else 0.03)
				if row and kind == "stuff" then
					-- (From the cushions.) A turn, so that it is seen from all sides.
					if what == "put" then
						if row.tier >= 4 and not own.Shown[row.path] then
							moment(row)
							say("great")
						else
							room:Try(row)
						end
					end
				elseif row and kind == "motion" then
					if what == "put" then
						room:Way(row)
					else
						room:Pose("shrug")
					end
				elseif row and Slots.ById[row.slot].kind == "fx" and what == "put" then
					room:Effect(row.path)
					room:Pose("power", "power", 1.6)
				elseif what == "put" or what == "set" or what == "wear" or what == "hang" then
					room:Bite()
					if what == "set" then
						room:Pose("victory")
					else
						room:Pose("cheer", "joy", 1.1)
					end
				elseif what == "dice" then
					room:Spit()
					room:Pose("twirl")
				elseif what == "colour" then
					room.Hero:Face("happy", 1)
				end
				if what == "set" and row and row.tier >= 4 and not own.Shown[row.path] then
					moment(row)
				end
				Stage.Sound:Play(
					if what == "colour" then "splash" elseif what == "off" then "gulp" else "pop"
				)
				Stage.Buzz("light")
				Stage.Fx:Burst(
					if what == "colour" then "paint" else "stars",
					room.Hero:Middle().Position,
					{ size = 0.8 }
				)
				if what ~= "colour" and what ~= "undo" then
					say(
						if what ~= "put" or not row
							then what
							elseif row.tier >= 4 then "great"
							elseif kind == "stuff" then "stuff"
							else what
					)
				end
			end)

			Live.Cleanup(function()
				listening:Disconnect()
				sized:Disconnect()
				own.State = nil
			end)

			-- ─── A photo ─────────────────────────────────────────────────────────

			-- The colours may change ten times while one looks for the right one; the photos follow when it is quiet.
			local calm = Live.Value(peek(state.Look))
			local waiting: any
			Motion.watch(function()
				state.Look()
			end, function()
				if waiting then
					waiting()
				end
				waiting = Motion.after(0.7, function()
					calm(peek(state.Look))
				end)
			end)

			local CELL = Photo.CELL
			local function photo(options: any): any
				return Photo.card(UI, options)
			end
			local function picture(path: string): any
				return Photo.picture(UI, calm, path)
			end

			-- Under a photo: worn, hers, or how one gets it.
			local function ticket(row: any): any
				return function()
					if state.Look().wear[row.slot] == row.id then
						return UI.Icon("check", {
							Size = 20,
							AnchorPoint = Vector2.new(0.5, 1),
							Position = UDim2.new(0.5, 0, 1, -1),
							ZIndex = 4,
						})
					elseif state:Owns(row.path) then
						local dots = {}
						for i = 1, row.tier do
							dots[i] = UI.Icon("star", { Size = 13, LayoutOrder = i })
						end
						return UI.Row({
							Name = "Tier",
							Gap = 0,
							AnchorPoint = Vector2.new(0.5, 1),
							Position = UDim2.new(0.5, 0, 1, -4),
							Size = UDim2.new(1, 0, 0, 14),
							ZIndex = 4,
							Children = dots,
						})
					end
					local way = row.way
					return UI.Row({
						Name = "Way",
						Gap = 2,
						AnchorPoint = Vector2.new(0.5, 1),
						Position = UDim2.new(0.5, 0, 1, -1),
						Size = UDim2.new(1, 0, 0, 20),
						ZIndex = 4,
						Children = {
							UI.Icon(Ways.icon(row), { Size = 19, LayoutOrder = 1 }),
							way.n and UI.Text({
								Text = tostring(way.n),
								Raw = true,
								Style = "small",
								On = "paper",
								Size = UDim2.fromOffset(28, 18),
								LayoutOrder = 2,
							}),
						},
					})
				end
			end

			local function piece(row: any, kick: (number) -> (), room_: Vector2, shadow: boolean?): any
				local slot = Slots.ById[row.slot]
				local face
				if slot.kind == "fx" then
					face = UI.Icon(slot.icon, {
						Size = 44,
						AnchorPoint = CENTRE,
						Position = UDim2.fromScale(0.5, 0.5),
						Colour = function()
							return hex(Colours.BOX[state.Look().glow].hex)
						end,
					})
				else
					face = Photo.picture(UI, calm, row.path, shadow and function()
						return not state:Owns(row.path)
					end)
				end
				local card: any
				card = photo({
					size = room_ - Vector2.new(8, 10),
					name = "Piece_" .. row.slot .. "_" .. row.id,
					wall = if slot.kind == "fx" then hex(0x4A3F8C) else hex(WALLS[row.tier]),
					picture = face,
					under = {
						ticket(row),
						function()
							return own.Fresh()[row.path]
									and UI.Icon("sparkle", {
										Name = "Fresh",
										Size = 24,
										AnchorPoint = CENTRE,
										Position = UDim2.new(1, -9, 0, 10),
										ZIndex = 6,
									})
								or nil
						end,
					},
					on = function()
						-- Whoever has chosen no way of their own goes as everybody does: that is the first one.
						local worn = state.Look().wear[row.slot]
						return worn == row.id
							or worn == nil and WAY[row.slot] ~= nil and row == Rows.Slot[row.slot][1]
					end,
					press = function()
						kick(130)
						from = if card then middle(card) else nil
						own:Tried(row.path)
						state:Put(row.path)
					end,
				})
				return card
			end

			-- ─── The lines ───────────────────────────────────────────────────────

			local high = Live.Map(function() -- of what hangs between the slots and the pages
				return size().Y - 8 - STRIP - 58 - TEETH - 6
			end)
			local wide = Live.Map(function()
				return board() - 20
			end)

			local items = Live.Map(function()
				local filter, out = state.Filter(), {}
				for _, row in Rows.Slot[state.Slot()] or {} do
					local mine = state:Owns(row.path)
					if
						filter == "all"
						or filter == "mine" and mine
						or filter == "near" and state:Near(row.path)
						or filter == "new" and own.Fresh()[row.path]
					then
						table.insert(out, row)
					end
				end
				return out
			end)
			-- Few things hang large, many hang small: as few ropes as they need.
			local rows, cell = Live.Value(1), Live.Value(CELL)
			Live.Effect(function()
				local most = math.max(1, math.floor(high() / (CELL.Y + HANG)))
				local many = #items()
				for ropes = 1, most do
					local tall = math.min(188, math.floor(high() / ropes) - HANG)
					local broad = math.floor(tall * CELL.X / CELL.Y)
					if ropes == most or math.ceil(many / ropes) * broad <= wide() then
						rows(ropes)
						cell(if ropes == most and tall < 110 then CELL else Vector2.new(broad, tall))
						break
					end
				end
			end)
			local function lines(): any
				return {
					Line({
						UI = UI,
						Name = "Line",
						Items = items,
						Key = function(row)
							return row.path
						end,
						Cell = cell,
						Rows = rows,
						Height = high,
						Width = wide,
						Rope = Color3.fromRGB(255, 214, 120),
						Peg = function(row)
							return hex(TIERS[row.tier])
						end,
						Again = function()
							state.Slot()
							state.Filter()
						end,
						Build = piece,
					}),
					function()
						return #items() == 0
								and UI.Text({
									Text = "Nothing here yet. Gulp is still hungry!",
									Style = "body",
									On = "sky",
									AnchorPoint = CENTRE,
									Position = UDim2.fromScale(0.5, 0.5),
									Size = UDim2.new(1, -40, 0, 48),
									ZIndex = 5,
								})
							or nil
					end,
				}
			end

			-- ─── Sets ────────────────────────────────────────────────────────────

			local function sets(): any
				local SET = Live.Map(function()
					return Vector2.new(118, math.min(178, high() - HANG))
				end)
				return Line({
					UI = UI,
					Name = "Sets",
					Items = Live.Value(Rows.Sets),
					Key = function(set)
						return set.id
					end,
					Cell = SET,
					Rows = Live.Value(1),
					Height = high,
					Width = wide,
					Rope = Color3.fromRGB(255, 214, 120),
					Peg = function(set)
						return hex(set.colour)
					end,
					Build = function(set, kick, room_)
						return photo({
							name = "Set_" .. set.id,
							size = room_ - Vector2.new(10, 10),
							foot = 58,
							wall = hex(set.colour):Lerp(Color3.new(1, 1, 1), 0.45),
							picture = picture("set/" .. set.id),
							on = function()
								local look = state.Look()
								for _, row in Rows.Set[set.id] do
									if look.wear[row.slot] ~= row.id then
										return false
									end
								end
								return true
							end,
							press = function()
								kick(110)
								state:Set(set.id)
							end,
							under = {
								UI.Text({
									Text = set.name,
									Style = "body",
									On = "paper",
									Position = UDim2.new(0, 5, 1, -50),
									Size = UDim2.new(1, -10, 0, 22),
									ZIndex = 4,
									Wrap = false,
								}),
								UI.Bar({
									Value = function()
										local found, all = Rules.set(state.Save(), set.id)
										return found / math.max(1, all)
									end,
									Kind = "good",
									Text = function()
										local found, all = Rules.set(state.Save(), set.id)
										return found .. " / " .. all
									end,
									Raw = true,
									Position = UDim2.new(0, 7, 1, -27),
									Size = UDim2.new(1, -14, 0, 20),
									Wide = 90,
									ZIndex = 4,
								}),
							},
						})
					end,
				})
			end

			-- ─── Eight hangers ───────────────────────────────────────────────────

			local function hangers(): any
				local list = {}
				for n = 1, Config.LOOKS do
					list[n] = n
				end
				local across = Config.LOOKS / 2
				local room_ = Live.Map(function()
					return high() - 42
				end)
				local tall = Live.Map(function()
					return math.min(150, math.floor(room_() / 2) - HANG)
				end)
				-- The look as a word to send to a friend; a friend's word is typed in at the same place.
				local box: any
				box = Make("TextBox", {
					Name = "Code",
					Size = UDim2.new(1, -104, 0, 36),
					Position = UDim2.new(0, 4, 1, -38),
					BackgroundColor3 = Color3.fromRGB(255, 251, 240),
					TextColor3 = UI.Colours().ink,
					FontFace = Font.fromEnum(Enum.Font.FredokaOne),
					TextSize = 17,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ClearTextOnFocus = false,
					Text = function()
						state.Look()
						return state:Code()
					end,
					ZIndex = 5,
					Children = {
						Make("UICorner", { CornerRadius = UDim.new(0, 12) }),
						Make("UIStroke", { Color = UI.Colours().ink, Thickness = 2.5 }),
					},
				})
				local try = UI.Button({
					Name = "TryCode",
					Text = "Try",
					Kind = "good",
					Big = "small",
					Width = 92,
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, -2, 1, -1),
					ZIndex = 5,
					Do = function()
						if not state:Read(box.Text) then
							say("code")
							Stage.Sound:Play("nope")
						end
					end,
				})
				return {
					box,
					try,
					Line({
						UI = UI,
						Name = "Hangers",
						Items = Live.Value(list),
						Key = function(n)
							return n
						end,
						Cell = Live.Map(function()
							return Vector2.new(math.floor(wide() / across), tall())
						end),
						Rows = Live.Value(2),
						Height = room_,
						Width = wide,
						Rope = Color3.fromRGB(255, 214, 120),
						Peg = function(n)
							return hex(TIERS[(n - 1) % #TIERS + 1])
						end,
						Build = function(n, kick, room_)
							return photo({
								name = "Hanger_" .. n,
								size = Vector2.new(math.min(room_.X - 6, 112), room_.Y - 10),
								foot = 12,
								wall = hex(WALLS[(n - 1) % #WALLS + 1]),
								on = function()
									return state.On() == n
								end,
								picture = function()
									local code = state.Save().looks[n]
									local look = if state.On() == n
										then state.Look
										else code and Look.read(code)
									if not look then
										return UI.Icon("hanger", {
											Size = 40,
											Shadow = true,
											AnchorPoint = CENTRE,
											Position = UDim2.fromScale(0.5, 0.5),
										})
									end
									return Photo.picture(
										UI,
										if state.On() == n then calm else look,
										"look/now"
									)
								end,
								press = function()
									kick(130)
									state:Wear(n)
								end,
							})
						end,
					}),
				}
			end

			-- ─── The book: everything there is; what is missing is a shadow ─────────

			local function book(): any
				local across, tall = Live.Value(2), Vector2.new(68, 79)
				Live.Effect(function()
					across(math.max(1, math.floor(high() / (tall.Y + HANG))))
				end)
				return Line({
					UI = UI,
					Name = "Book",
					Items = Live.Value(Rows.List),
					Key = function(row)
						return row.path
					end,
					Cell = tall,
					Rows = across,
					Height = high,
					Width = wide,
					Rope = Color3.fromRGB(255, 214, 120),
					Peg = function(row)
						return hex(TIERS[row.tier])
					end,
					Build = function(row, kick, room_)
						return piece(row, kick, room_, true)
					end,
				})
			end

			-- ─── Fabrics: a cushion of each, in her colours ──────────────────────

			local function stuff(): any
				local swatch = Swatch.new(calm)
				local list = { "" }
				for _, row in Rows.Slot.fabric do
					table.insert(list, row.id)
				end
				local deep = math.max(1, math.floor((high() - 106) / 54))
				local made = {}
				for n, id in list do
					local row = Rows.ById["fabric/" .. id]
					local function on(): boolean
						return (state:Stuff() or "") == id
					end
					local at, cell_ = Swatch.cell(id)
					made[n] = Make("TextButton", {
						Name = "Fabric_" .. (if id == "" then "plain" else id),
						Size = UDim2.fromOffset(48, 48),
						Position = UDim2.fromOffset((n - 1) // deep * 54 + 3, (n - 1) % deep * 54 + 3),
						BackgroundTransparency = 1,
						On = {
							Activated = function()
								if id ~= "" then
									own:Tried(row.path)
									state:Fabric(id)
								elseif not on() then
									state:Fabric(nil)
								end
							end,
						},
						Children = {
							Make("ImageLabel", {
								Name = "Cushion",
								AnchorPoint = CENTRE,
								Position = UDim2.fromScale(0.5, 0.5),
								Size = function()
									return if on() then UDim2.fromOffset(48, 48) else UDim2.fromOffset(42, 42)
								end,
								BackgroundTransparency = 1,
								ImageContent = swatch.Content,
								ImageRectOffset = at,
								ImageRectSize = cell_,
							}),
							function()
								if on() then
									return UI.Icon("check", {
										Size = 20,
										AnchorPoint = Vector2.new(1, 1),
										Position = UDim2.new(1, 2, 1, 2),
										ZIndex = 3,
									})
								elseif row and not state:Owns(row.path) then
									return UI.Icon(Ways.icon(row), {
										Size = 18,
										AnchorPoint = Vector2.new(1, 1),
										Position = UDim2.new(1, 1, 1, 1),
										ZIndex = 3,
									})
								end
								return nil
							end,
						},
					})
				end
				return Make("ScrollingFrame", {
					Name = "Cushions",
					Position = UDim2.fromOffset(0, 104),
					Size = UDim2.new(1, 0, 1, -104),
					CanvasSize = UDim2.fromOffset(math.ceil(#list / deep) * 54 + 6, 0),
					ScrollingDirection = Enum.ScrollingDirection.X,
					ScrollBarThickness = 0,
					Children = made,
				})
			end

			-- ─── Paint ───────────────────────────────────────────────────────────

			local function pots(): any
				local at = peek(state.Page)
				local channels = PAINTS[at]
				local ready, parts, stripes
				if at == "hair" then
					ready, parts, stripes = Colours.HAIR, Look.HAIR, { "hair", "tip", "brow" }
				elseif at == "face" then
					ready, parts, stripes = Colours.EYES, Look.EYES, { "eye", "eye2" }
				else
					ready, parts, stripes =
						Colours.CLOTHES, Look.CLOTHES, { "main", "second", "accent", "glow" }
				end
				local part = Live.Value(channels[1][1])
				local cloth = Live.Value(false) -- the fabrics lie there instead of the pots
				Motion.watch(function()
					part()
				end, function()
					cloth(false)
				end)
				local function colour(place: number, which: string): Color3
					return hex(if which == "skin" then Colours.SKINS[place] else Colours.BOX[place].hex)
				end
				-- All she wears, or only the piece of this slot: a wing of another colour than the coat.
				local function one(): boolean
					return state.Only()
						and Look.paints(state.Slot())
						and state.Look().wear[state.Slot()] ~= nil
				end
				local single = (at == "outfit" or at == "back")
					and UI.Round({
						Name = "OnlyThis",
						Icon = function()
							return if one() then Slots.ById[state.Slot()].icon else "hanger"
						end,
						Size = 46,
						Kind = function()
							return if one() then "main" else "plain"
						end,
						Position = UDim2.fromOffset(3, 4),
						Do = function()
							local alone = not peek(state.Only)
							state.Only(alone)
							say(if alone then "one" else "all")
							Stage.Sound:Play("page")
						end,
					})
				local stuffs = single
					and UI.Round({
						Name = "Fabrics",
						Icon = "fabric",
						Size = 46,
						Kind = function()
							return if cloth() then "main" else "plain"
						end,
						Position = UDim2.fromOffset(55, 4),
						Do = function()
							cloth(not peek(cloth))
							Stage.Sound:Play("page")
						end,
					})
				local ahead = if single then 110 else 0
				local strips = {}
				for n, row in ready do
					local bands = {}
					for i, which in stripes do
						bands[i] = Make("Frame", {
							Size = UDim2.fromScale(1 / #stripes, 1),
							Position = UDim2.fromScale((i - 1) / #stripes, 0),
							BackgroundColor3 = colour(row[which], which),
						})
					end
					strips[n] = UI.Card({
						Name = "Palette_" .. n,
						Pad = 5,
						Kind = function()
							local same = true
							for _, which in if one() then Look.PAINT else parts do
								same = same and state:Shade(which) == row[which]
							end
							return if same then "main" else "paper"
						end,
						Position = UDim2.fromOffset((n - 1) * 70 + ahead, 2),
						Size = UDim2.fromOffset(64, 50),
						Do = function()
							state:Palette(parts, row)
						end,
						Children = Make("Frame", {
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 1,
							ClipsDescendants = true,
							Children = { Make("UICorner", { CornerRadius = UDim.new(0, 8) }), bands },
						}),
					})
				end
				return {
					Make("ScrollingFrame", {
						Name = "Palettes",
						Size = UDim2.new(1, 0, 0, 58),
						CanvasSize = UDim2.fromOffset(#ready * 70 + ahead, 0),
						ScrollingDirection = Enum.ScrollingDirection.X,
						ScrollBarThickness = 0,
						Children = { strips, single, stuffs },
					}),
					UI.Tabs({
						Name = "Parts",
						Value = part,
						Position = UDim2.fromOffset(0, 60),
						Size = UDim2.new(1, 0, 0, 40),
						Wide = math.floor(peek(board)) - 24,
						Tabs = (function()
							local list = {}
							for i, channel in channels do
								local which = channel[1]
								-- On her clothes a part is known by the colour it has: "TERCEIRA" does not fit a phone's button.
								list[i] = {
									id = which,
									text = channel[2],
									colour = channels == PAINTS.outfit and function()
										return colour(state:Shade(which), which)
									end or nil,
								}
							end
							return list
						end)(),
					}),
					function()
						if cloth() then
							return stuff()
						end
						local which = part()
						local list = if which == "skin" then Colours.SKINS else Colours.BOX
						local deep = math.max(1, math.floor((high() - 106) / 46))
						local across = math.ceil(#list / deep)
						local made = {}
						for n in list do
							made[n] = Make("TextButton", {
								Name = "Pot_" .. n,
								Size = UDim2.fromOffset(40, 40),
								-- the rows of the box run downwards, so neighbours are light and dark of one colour
								Position = UDim2.fromOffset(
									(n - 1) // deep * 46 + 3,
									(n - 1) % deep * 46 + 3
								),
								BackgroundTransparency = 0,
								BackgroundColor3 = colour(n, which),
								On = {
									Activated = function()
										state:Colour(which, n)
									end,
								},
								Children = {
									Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
									Make("UIStroke", {
										Color = UI.Colours().ink,
										Thickness = function()
											return if state:Shade(which) == n then 5 else 2.5
										end,
									}),
									Make("Frame", {
										Size = UDim2.fromOffset(11, 7),
										Position = UDim2.fromOffset(8, 7),
										Rotation = -30,
										BackgroundColor3 = Color3.new(1, 1, 1),
										BackgroundTransparency = 0.35,
										Children = Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
									}),
								},
							})
						end
						return Make("ScrollingFrame", {
							Name = "Pots",
							Position = UDim2.fromOffset(0, 104),
							Size = UDim2.new(1, 0, 1, -104),
							CanvasSize = UDim2.fromOffset(across * 46 + 6, 0),
							ScrollingDirection = Enum.ScrollingDirection.X,
							ScrollBarThickness = 0,
							Children = made,
						})
					end,
				}
			end

			-- ─── The board ───────────────────────────────────────────────────────

			-- The kinds of this page. Only whole ones are seen; when there are more, an arrow turns to the next.
			local function slotsOf(): any
				local at, all = state.Page(), {}
				for _, info in Slots.PAGES do
					for _, slot in if info.id == at then info.slots else {} do
						if #Rows.Slot[slot] > 0 then
							table.insert(all, slot)
						end
					end
				end
				local first = Live.Value(0) -- so many are before the ones one sees
				local fits = Live.Map(function()
					local free = board() - 16 - (if PAINTS[at] then 100 else 50)
					local many = math.floor((free + 2) / 48)
					return if many >= #all then #all else math.max(1, math.floor((free - 40) / 48))
				end)
				-- The one she is looking at is always among them.
				Live.Effect(function()
					local place, many = table.find(all, state.Slot()) or 1, fits()
					local from = peek(first)
					first(math.clamp(from, math.max(0, place - many), math.min(place - 1, #all - many)))
				end)
				return Make("Frame", {
					Name = "Slots",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, if PAINTS[at] then -100 else -50, 0, 52),
					ZIndex = 3,
					Children = function()
						local list, from, many = {}, first(), fits()
						for i = 1, many do
							local slot = all[from + i]
							list[i] = slot
								and UI.Round({
									Name = "Slot_" .. slot,
									Icon = Slots.ById[slot].icon,
									Size = 44,
									Kind = function()
										return if state.Slot() == slot and not state.Paint()
											then "main"
											else "plain"
									end,
									Position = UDim2.fromOffset((i - 1) * 48 + 2, 2),
									Do = function()
										state.Paint(nil)
										state.Slot(slot)
										Stage.Sound:Play("page")
									end,
								})
						end
						if many < #all then
							table.insert(
								list,
								UI.Round({
									Name = "MoreSlots",
									Icon = "skip",
									Size = 40,
									Kind = "soft",
									Position = UDim2.fromOffset(many * 48 + 2, 4),
									Do = function()
										first(
											if from + many >= #all
												then 0
												else math.min(from + many, #all - many)
										)
										Stage.Sound:Play("page")
									end,
								})
							)
						end
						return list
					end,
				})
			end

			-- How many are found, how far to what the book pays next, and the book behind it.
			local BOOK = { pose = "%s of %s to a new pose", dance = "%s of %s to a new dance" }
			local function count(): any
				local found, all = Rules.found(state.Save())
				local coming = nil
				for _, row in Rows.List do
					if row.way.kind == "book" and row.way.n > found then
						coming = if coming and coming.way.n < row.way.n then coming else row
					end
				end
				return {
					UI.Bar({
						Name = "Found",
						Value = found / (if coming then coming.way.n else all),
						Kind = "good",
						Icon = if coming then coming.icon else "crown",
						Text = if coming
							then {
								BOOK[coming.slot] or "%s of %s to a new way to move",
								tostring(found),
								tostring(coming.way.n),
							}
							else {
								"%s of %s pieces found",
								tostring(found),
								tostring(all),
							},
						Position = UDim2.fromOffset(6, if UI.Kit then 6 else 11),
						Size = UDim2.new(1, -62, 0, if UI.Kit then 38 else 28),
						Wide = math.floor(board()) - 84,
					}),
					UI.Round({
						Name = "OpenBook",
						Icon = "book",
						Size = 44,
						Kind = function()
							return if state.Paint() == "book" then "main" else "plain"
						end,
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, 0, 0, 2),
						Do = function()
							state.Paint(if peek(state.Paint) == "book" then nil else "book")
							Stage.Sound:Play("page")
						end,
					}),
				}
			end

			local FILTERS = {
				all = { "mine", "star" },
				mine = { "near", "check" },
				near = { "new", "gift" },
				new = { "all", "sparkle" },
			}
			local pages = {}
			for n, info in Slots.PAGES do
				pages[n] = UI.Round({
					Name = "Page_" .. info.id,
					Icon = info.icon,
					Text = info.name,
					Size = 44,
					Kind = function()
						return if state.Page() == info.id then "main" else "soft"
					end,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale((n - 0.5) / #Slots.PAGES, 1),
					Do = function()
						state:Go(info.id)
						Stage.Sound:Play("page")
					end,
				})
			end

			-- What the photos hang in: the mouth again, from inside, with its row of teeth.
			local function throat(): any
				return Make("Frame", {
					Name = "Throat",
					Position = UDim2.fromOffset(7, STRIP),
					Size = UDim2.new(1, -14, 1, -STRIP - 6),
					ZIndex = 2,
					Children = {
						Make("UICorner", { CornerRadius = UDim.new(0, 18) }),
						Make(
							"UIGradient",
							{ Rotation = 90, Color = ColorSequence.new(hex(THROAT), hex(DEEP)) }
						),
						Make("UIStroke", { Color = UI.Colours().ink, Thickness = 3 }),
						function()
							local many = math.max(1, math.floor((board() - 50) / 34))
							local teeth = {}
							for i = 1, many do
								teeth[i] = Make("Frame", {
									Name = "Tooth",
									AnchorPoint = Vector2.new(0.5, 0),
									Position = UDim2.new((i - 0.5) / many, 0, 0, -9),
									Size = UDim2.fromOffset(
										if i % 3 == 2 then 27 else 23,
										if i % 2 == 0 then 21 else 18
									),
									BackgroundColor3 = Color3.fromRGB(255, 251, 240),
									Children = {
										Make("UICorner", { CornerRadius = UDim.new(0, 9) }),
										Make("UIStroke", { Color = UI.Colours().ink, Thickness = 2.5 }),
									},
								})
							end
							return teeth
						end,
						-- the lip lies over their roots
						Make("Frame", {
							Name = "Gum",
							Position = UDim2.fromOffset(4, -13),
							Size = UDim2.new(1, -8, 0, 11),
							BackgroundColor3 = hex(LIP):Lerp(hex(LIP2), 0.22),
							ZIndex = 3,
						}),
					},
				})
			end

			-- In the open world it is a page of cloth, as every page there.
			local function surface(props: any): any
				if UI.Kit then
					props.Seed, props.Round, props.Active = 5, 20, true
					return UI.Kit.Patch(props)
				end
				props.BackgroundColor3 = Color3.new(1, 1, 1)
				props.Children = {
					Make("UICorner", { CornerRadius = UDim.new(0, 24) }),
					Make("UIGradient", { Rotation = 90, Color = ColorSequence.new(hex(LIP), hex(LIP2)) }),
					Make("UIStroke", { Color = UI.Colours().ink, Thickness = 4 }),
					throat(),
					props.Children,
				}
				return Make("Frame", props)
			end

			local boardRoot = Make("Frame", {
				Name = "Board",
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -8, 0, 8),
				Size = function()
					return UDim2.new(0, board(), 1, -14)
				end,
				ZIndex = 3,
				Children = {
					surface({
						Name = "Mouth",
						Size = UDim2.new(1, 0, 1, -58),
						Children = {
							Make("Frame", {
								Name = "Top",
								BackgroundTransparency = 1,
								Position = UDim2.fromOffset(8, 3),
								Size = UDim2.new(1, -16, 0, 52),
								ZIndex = 4,
								Children = {
									function()
										if state.Page() == "sets" then
											return count()
										end
										return slotsOf()
									end,
									function()
										return PAINTS[state.Page()]
												and UI.Round({
													Name = "Paint",
													Icon = "paint",
													Size = 44,
													Kind = function()
														return if state.Paint() == "pots"
															then "main"
															else "soft"
													end,
													AnchorPoint = Vector2.new(1, 0),
													Position = UDim2.new(1, -48, 0, 2),
													Do = function()
														state.Paint(
															if peek(state.Paint) == "pots"
																then nil
																else "pots"
														)
														Stage.Sound:Play("page")
													end,
												})
											or nil
									end,
									function()
										return state.Page() ~= "sets"
												and UI.Round({
													Name = "Filter",
													Icon = function()
														return FILTERS[state.Filter()][2]
													end,
													Size = 44,
													Kind = "plain",
													AnchorPoint = Vector2.new(1, 0),
													Position = UDim2.new(1, 0, 0, 2),
													Do = function()
														state.Paint(nil)
														state.Filter(FILTERS[peek(state.Filter)][1])
													end,
												})
											or nil
									end,
								},
							}),
							Make("Frame", {
								Name = "Middle",
								BackgroundTransparency = 1,
								Position = UDim2.fromOffset(10, STRIP + TEETH),
								Size = UDim2.new(1, -20, 1, -STRIP - TEETH - 6),
								ZIndex = 3,
								Children = function()
									local open = state.Paint()
									if open then
										return if open == "hangers"
											then hangers()
											elseif open == "book" then book()
											else pots()
									end
									return if state.Page() == "sets" then sets() else lines()
								end,
							}),
						},
					}),
					Make("Frame", {
						Name = "Pages",
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.fromScale(0, 1),
						Size = UDim2.new(1, 0, 0, 50),
						ZIndex = 5,
						Children = pages,
					}),
				},
			})

			-- ─── Beside her ──────────────────────────────────────────────────────

			local function borrowed(): any
				local list = state:Borrowed()
				local row = list[1]
				if not row then
					return nil
				end
				local spring
				local root_, sticker = UI.Sticker({
					Name = "Borrowed",
					Kind = "paper",
					Shape = "card",
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 8, 1, -70),
					Size = function()
						return UDim2.fromOffset(math.min(240, left() - 12), 58)
					end,
					ZIndex = 6,
					Children = {
						UI.Text({
							Text = row.name,
							Style = "body",
							On = "paper",
							Align = "left",
							Position = UDim2.fromOffset(12, 5),
							Size = UDim2.new(1, -66, 0, 21),
							Wrap = false,
						}),
						UI.Icon(Ways.icon(row), {
							Name = "Way",
							Size = 18,
							Position = UDim2.fromOffset(10, 29),
						}),
						UI.Text({
							Name = "How",
							Text = Ways.how(row, state:Today(row)),
							Style = "small",
							On = "paper",
							Muted = true,
							Align = "left",
							Position = UDim2.fromOffset(31, 28),
							Size = UDim2.new(1, -83, 0, 20),
							Wrap = false,
						}),
						-- Bought here, or wished for: then its place has a mark until one is there. Else nothing to press.
						(not UI.Kit or state:Today(row) or Ways.place(row)) and UI.Round({
							Name = "Get",
							Icon = if not UI.Kit
								then (if row.way.kind == "hearts" then "heart" else "star")
								elseif state:Today(row) then "star"
								else "eye",
							Size = 44,
							Kind = function()
								return if not UI.Kit
										or state.Save().wish == row.path
										or state:Today(row)
									then "main"
									else "soft"
							end,
							Off = function()
								return UI.Kit ~= nil
									and row.way.kind == "shop"
									and state:Hands() < 1
									and "One a week. The next on Saturday!"
							end,
							AnchorPoint = Vector2.new(1, 0.5),
							Position = UDim2.new(1, -6, 0.5, 0),
							Do = function()
								if state:Today(row) then
									own:Buy(row.path)
								elseif UI.Kit and peek(state.Save).wish == row.path then
									own:Wish("none")
								else
									own:Wish(row.path)
								end
							end,
						}) or nil,
					},
				})
				spring = Motion.spring(0.6, 4, 0.4, function(s)
					sticker.swell(s, (1 - s) * 12)
				end)
				spring:To(1)
				return root_
			end

			local tools = {
				{
					"Undo",
					"undo",
					"soft",
					function()
						state:Undo()
					end,
					function()
						return state.Depth() == 0
					end,
				},
				{
					"Dice",
					"dice",
					"main",
					function()
						state:Dice()
					end,
				},
				{
					"Lock",
					function()
						return if state.Locks()[state.Page()] then "lock" else "unlock"
					end,
					function()
						return if state.Locks()[state.Page()] then "good" else "soft"
					end,
					function()
						state:Lock(peek(state.Page))
						Stage.Sound:Play("lock")
					end,
				},
				{
					"Hangers",
					"hanger",
					function()
						return if state.Paint() == "hangers" then "main" else "soft"
					end,
					function()
						state.Paint(if peek(state.Paint) == "hangers" then nil else "hangers")
						Stage.Sound:Play("page")
					end,
				},
			}
			local buttons = {}
			for n, tool in tools do
				buttons[n] = UI.Round({
					Name = "Tool_" .. tool[1],
					Icon = tool[2],
					Kind = tool[3],
					Size = if n == 2 then 54 else 44,
					Off = tool[5],
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0, 31 + (n - 1) * 56, 1, -6),
					ZIndex = 5,
					Do = tool[4],
				})
			end

			-- A finger on her turns her; a tap tickles her, and Gulp too.
			local finger: any
			local touched: any
			local function poke(point: Vector2)
				local what = room:Poke(point)
				if what == "gulp" then
					room:Spit()
					Stage.Sound:Play("burp")
					say("burp")
				elseif what == "hand" or what == "friend" then
					local row = Rows.ById[what .. "/" .. (peek(state.Look).wear[what] or "")]
					Stage.Sound:Play(row and row.sound or "pop")
				elseif what then
					Stage.Sound:Play(
						if what == "head" then "heart" elseif what == "belly" then "giggle" else "squeak"
					)
					Stage.Fx:Burst(
						if what == "head" then "hearts" else "stars",
						(if what == "head" then room.Hero:Head() else room.Hero:Middle()).Position,
						{ size = 0.5 }
					)
				end
			end
			local hand = Make("TextButton", {
				Name = "Turn",
				Size = function()
					return UDim2.new(0, left(), 1, 0)
				end,
				ZIndex = 1,
				On = {
					InputBegan = function(input)
						if
							input.UserInputType == Enum.UserInputType.Touch
							or input.UserInputType == Enum.UserInputType.MouseButton1
						then
							finger = input.Position.X
							touched = { at = input.Position, time = os.clock(), far = 0 }
						end
					end,
					InputChanged = function(input)
						if finger then
							room:Turn(input.Position.X - finger)
							finger = input.Position.X
							if touched then
								touched.far = math.max(touched.far, (input.Position - touched.at).Magnitude)
							end
						end
					end,
					InputEnded = function(input)
						if
							input.UserInputType == Enum.UserInputType.Touch
							or input.UserInputType == Enum.UserInputType.MouseButton1
						then
							finger = nil
							room:Free()
							local tap = touched
							touched = nil
							if tap and tap.far < 9 and os.clock() - tap.time < 0.45 then
								poke(Vector2.new(input.Position.X, input.Position.Y) - whole.AbsolutePosition)
							end
						end
					end,
				},
			})

			Motion.after(0.7, function()
				say("hello")
			end)
			local desk = {
				hand,
				boardRoot,
				buttons,
				borrowed,
				UI.Round({
					Name = "Close",
					Icon = "cross",
					Size = 44,
					Kind = "plain",
					Position = UDim2.fromOffset(8, 8),
					ZIndex = 6,
					Do = function()
						ctx.Router:Close("Studio")
					end,
				}),
				-- The name of a rare one: it lands, its stars come one after the other, it goes.
				function()
					local row = grand()
					if not row then
						return nil
					end
					local stars = {}
					for i = 1, row.tier do
						local star = UI.Icon("star", { Size = 26, LayoutOrder = i })
						local grow = Motion.spring(0, 5, 0.4, function(s)
							star.Size = UDim2.fromOffset(26 * s, 26 * s)
						end)
						Motion.after(0.18 + i * 0.12, function()
							grow:To(1)
							Stage.Sound:Note(i, { volume = 0.5 })
						end)
						stars[i] = star
					end
					local banner, sticker = UI.Sticker({
						Name = "Moment",
						Kind = "dark",
						Shape = "card",
						AnchorPoint = Vector2.new(0.5, 1),
						Position = function()
							return UDim2.new(0, left() / 2, 1, -70)
						end,
						Size = function()
							return UDim2.fromOffset(math.min(236, left() - 12), 68)
						end,
						ZIndex = 8,
						Children = {
							UI.Text({
								Text = row.name,
								Style = "head",
								On = "dark",
								Position = UDim2.fromOffset(8, 4),
								Size = UDim2.new(1, -16, 0, 30),
								Wrap = false,
							}),
							UI.Row({
								Name = "Stars",
								Gap = 2,
								Position = UDim2.fromOffset(0, 35),
								Size = UDim2.new(1, 0, 0, 28),
								Children = stars,
							}),
						},
					})
					local spring = Motion.spring(0.2, 5, 0.34, function(s)
						sticker.swell(s, (1 - s) * 14)
					end)
					spring:To(1)
					return banner
				end,
				function()
					local text = said()
					if not text then
						return nil
					end
					local bubble, sticker = UI.Sticker({
						Name = "Gulp",
						Kind = "dark",
						Shape = "card",
						Position = UDim2.fromOffset(58, 9),
						Size = function()
							return UDim2.fromOffset(math.min(230, left() - 62), 46)
						end,
						ZIndex = 6,
						Children = UI.Text({
							Text = text,
							Style = "body",
							On = "dark",
							Position = UDim2.fromOffset(9, 3),
							Size = UDim2.new(1, -18, 1, -8),
						}),
					})
					local spring = Motion.spring(0.3, 4.5, 0.36, function(s)
						sticker.swell(s, (1 - s) * -10)
					end)
					spring:To(1)
					return bubble
				end,
				-- Sixteen seconds of show, and pictures.
				UI.Round({
					Name = "Show",
					Icon = "music",
					Size = 44,
					Kind = "main",
					Position = UDim2.fromOffset(8, 60),
					ZIndex = 6,
					Do = function()
						mode("film")
					end,
				}),
				UI.Round({
					Name = "Shoot",
					Icon = "camera",
					Size = 44,
					Kind = "soft",
					Position = UDim2.fromOffset(8, 110),
					ZIndex = 6,
					Do = function()
						mode("photo")
					end,
				}),
			}
			return {
				Make("Frame", {
					Name = "Desk",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Visible = function()
						return not staged()
					end,
					Children = desk,
				}),
				function()
					return staged()
							and Shoot.view(UI, ctx, room, peek(state.Look), mode, function()
								mode(nil)
							end)
						or nil
				end,
			}
		end

		return {
			Root = root,
			Modal = false,
			Open = function(params: any)
				wanted = params
				stop = UI.Mount(root, page)
			end,
			Close = function()
				local old = stop
				stop = nil
				if old then
					ctx:Get("HeroStudio"):Leave()
					old()
				end
			end,
		}
	end,
}
