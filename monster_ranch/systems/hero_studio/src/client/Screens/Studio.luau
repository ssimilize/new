--[[
	Studio: the screen over the room. Left she stands, large and alive, and a finger turns her. Right hang photos of her on
	clothes lines, one for every piece, each on her own body. A tap puts it on: Gulp eats the old one, she shows herself.
	Nothing is ever locked away: what one does not have yet is borrowed for the mirror, and a ticket says how to get it.

	The board is the inside of Gulp's mouth. Pages below: face, hair, outfit, wings, effects, motion, sets. Over the lines: the slots of the page, the paint, the filter.
	There is no button to save. Who leaves wears what is hers.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local shared = ReplicatedStorage.Systems.HeroStudio
local Colours = require(shared.Colours)
local Config = require(shared.Config)
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)
local Sets = require(shared.Sets)
local Slots = require(shared.Slots)

local client = script.Parent.Parent
local Line = require(client.Line)
local Photo = require(client.Photo)
local Room = require(client.Room)
local State = require(client.State)
local Words = require(client.Words)

local rgb = Color3.fromHex
local function hex(value: number): Color3
	return rgb(string.format("%06X", value))
end

-- How rare: the colour of the peg and of the wall behind her in the photo.
local TIERS = { 0x9FB0C8, 0x54B9FF, 0xA06BFF, 0xFF9A2E, 0xFF5FA8 }
local WALLS = { 0xDCE6F2, 0xBFE4FF, 0xDCC8FF, 0xFFDDA8, 0xFFC4DE }
local WAYS = { hearts = "heart", parcel = "gift", set = "crown", book = "book" }

local PAINTS = {
	face = { { "skin", "Skin" }, { "eye", "Eyes" }, { "eye2", "Glow in them" }, { "brow", "Brows" } },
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
PAINTS.fx = PAINTS.outfit

local CENTRE = Vector2.new(0.5, 0.5)
local HANG = 10 -- pixels a card needs under its rope besides its own cell
local STRIP, TEETH = 56, 14 -- pixels: Gulp's upper lip with the slots on it, the teeth below
local LIP, LIP2, THROAT, DEEP = 0x5AD0C3, 0x2F98A0, 0xE0557A, 0x9A2A58

return {
	Build = function(ctx)
		local UI, Stage = ctx.UI, ctx.Stage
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
			local soon: any
			local listening = state.Changed:Connect(function(what: string, row: any)
				if what == "keep" then
					Stage.Sound:Play("nope")
					say("keep")
					return
				end
				-- A row of quick taps dresses her once, not five times.
				if soon then
					soon()
				end
				soon = Motion.after(if what == "colour" then 0.12 else 0.03, function()
					room:Dress(Look.dress(peek(state.Look)))
				end)
				if row and Slots.ById[row.slot].kind == "motion" then
					room:Pose(row.id, "joy", 3)
				elseif row and Slots.ById[row.slot].kind == "fx" and what == "put" then
					room:Effect(row.path)
					room:Pose("power", "power", 1.6)
				elseif what == "put" or what == "set" or what == "wear" or what == "hang" then
					room:Bite()
					room:Pose(if what == "set" then "star" else "cheer", "joy", 1.1)
				elseif what == "dice" then
					room:Spit()
					room:Pose("star", "surprised", 1.2)
				elseif what == "colour" then
					room.Hero:Face("happy", 1)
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
					say(if row and row.tier >= 4 and what == "put" then "great" else what)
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
							UI.Icon(WAYS[way.kind] or "gift", { Size = 19, LayoutOrder = 1 }),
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
				return photo({
					size = room_ - Vector2.new(8, 10),
					name = "Piece_" .. row.slot .. "_" .. row.id,
					wall = if slot.kind == "fx" then hex(0x4A3F8C) else hex(WALLS[row.tier]),
					picture = face,
					under = ticket(row),
					on = function()
						return state.Look().wear[row.slot] == row.id
					end,
					press = function()
						kick(130)
						state:Put(row.path)
					end,
				})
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
				local function colour(place: number, which: string): Color3
					return hex(if which == "skin" then Colours.SKINS[place] else Colours.BOX[place].hex)
				end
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
							local look, same = state.Look(), true
							for _, which in parts do
								same = same and look[which] == row[which]
							end
							return if same then "main" else "paper"
						end,
						Position = UDim2.fromOffset((n - 1) * 70, 2),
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
						CanvasSize = UDim2.fromOffset(#ready * 70, 0),
						ScrollingDirection = Enum.ScrollingDirection.X,
						ScrollBarThickness = 0,
						Children = strips,
					}),
					UI.Tabs({
						Name = "Parts",
						Value = part,
						Position = UDim2.fromOffset(0, 60),
						Size = UDim2.new(1, 0, 0, 40),
						Tabs = (function()
							local list = {}
							for i, channel in channels do
								list[i] = { id = channel[1], text = channel[2] }
							end
							return list
						end)(),
					}),
					function()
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
											return if state.Look()[which] == n then 5 else 2.5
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

			-- How many are found, how far to the next pose, and the book behind it.
			local function count(): any
				local found, all = Rules.found(state.Save())
				local coming = nil
				for _, row in Rows.Slot.pose do
					if row.way.kind == "book" and row.way.n > found then
						coming = if coming and coming.way.n < row.way.n then coming else row
					end
				end
				return {
					UI.Bar({
						Name = "Found",
						Value = found / (if coming then coming.way.n else all),
						Kind = "good",
						Icon = if coming then "pose" else "crown",
						Text = if coming
							then { "%s of %s to a new pose", tostring(found), tostring(coming.way.n) }
							else {
								"%s of %s pieces found",
								tostring(found),
								tostring(all),
							},
						Position = UDim2.fromOffset(6, 11),
						Size = UDim2.new(1, -62, 0, 28),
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

			local FILTERS = { all = { "mine", "star" }, mine = { "near", "check" }, near = { "all", "gift" } }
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
					Make("Frame", {
						Name = "Mouth",
						Size = UDim2.new(1, 0, 1, -58),
						BackgroundColor3 = Color3.new(1, 1, 1),
						Children = {
							Make("UICorner", { CornerRadius = UDim.new(0, 24) }),
							Make(
								"UIGradient",
								{ Rotation = 90, Color = ColorSequence.new(hex(LIP), hex(LIP2)) }
							),
							Make("UIStroke", { Color = UI.Colours().ink, Thickness = 4 }),
							throat(),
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

			local function how(row: any): any
				local way = row.way
				if way.kind == "hearts" then
					return { "%s hearts", tostring(way.n) }
				elseif way.kind == "book" then
					return { "%s pieces in the book", tostring(way.n) }
				elseif way.kind == "set" then
					local set = Sets.ById[row.set]
					return { "The rest of %s", UI.Say(set.name) }
				end
				local world = Worlds.ById[way.world]
				return { "In a parcel over %s", UI.Say(if world then world.name else "the dream worlds") }
			end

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
						UI.Text({
							Text = how(row),
							Style = "small",
							On = "paper",
							Muted = true,
							Align = "left",
							Position = UDim2.fromOffset(12, 27),
							Size = UDim2.new(1, -66, 0, 20),
							Wrap = false,
						}),
						UI.Round({
							Name = "Get",
							Icon = if row.way.kind == "hearts" then "heart" else "star",
							Size = 44,
							Kind = "main",
							AnchorPoint = Vector2.new(1, 0.5),
							Position = UDim2.new(1, -6, 0.5, 0),
							Do = function()
								if row.way.kind == "hearts" then
									own:Buy(row.path)
								else
									own:Wish(row.path)
								end
							end,
						}),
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

			-- A finger on her turns her.
			local finger: any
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
						end
					end,
					InputChanged = function(input)
						if finger then
							room:Turn(input.Position.X - finger)
							finger = input.Position.X
						end
					end,
					InputEnded = function(input)
						if
							input.UserInputType == Enum.UserInputType.Touch
							or input.UserInputType == Enum.UserInputType.MouseButton1
						then
							finger = nil
							room:Free()
						end
					end,
				},
			})

			Motion.after(0.7, function()
				say("hello")
			end)
			return {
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
