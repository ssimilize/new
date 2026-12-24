--[[
	Tailor: a fitting with the tailor of a land. On his line hang the next pieces of his sets, one of each. A tap, and she has it on, pinned
	together: that costs nothing. Under it a seam grows with the stuff of this land that is in the bag. Is it whole, he sews: the scissors
	dance around her, and it is hers and stays on. No list, no page of goods: at most as many things as he has sets.
	With Chester it is the same with the six pieces of today, in two lines, for stars (land = "shop").
	Opened by HeroStudio:Tailor(land), from whoever stands there (system folk). The server says no when one is not in his land.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Live = require(ReplicatedStorage.Packages.Live)
local Wardrobe = require(ReplicatedStorage.Content.Wardrobe)
local shared = ReplicatedStorage.Systems.HeroStudio
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)
local Sets = require(shared.Sets)
local Slots = require(shared.Slots)
local Tailors = require(shared.Tailors)

local client = script.Parent.Parent
local Cloth = require(client.Cloth)
local Photo = require(client.Photo)
local Room = require(client.Room)

local CARD, SMALL = Vector2.new(92, 116), Vector2.new(78, 62) -- three of a tailor in a line, or six of the shop in two
local GAP = 10
local IN_LINE = 3
local SNIPS, SNIP, DONE = 5, 0.32, 2 -- how often the scissors close, seconds between, and when it is hers

local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

return {
	Build = function(ctx)
		local UI, Stage = Cloth(ctx), ctx.Stage
		local Make, Motion = UI.Make, UI.Motion
		local root = Make("Frame", {
			Name = "HeroTailor",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any

		local function page(land: string): any
			local tailor = Tailors.ById[land]
			local from = tailor and tailor.from or "tailor/" .. land
			local shop = from == "shop"
			local stuff = if shop then "all" else Lands.ById[land].stuff
			local use = ctx:Use("profile.HeroStudio")
			local look = Live.Value(Rules.look(peek(use)))
			local room = Room.open(ctx, Look.dress(peek(look)), tailor)
			local booth = room.booth
			if not tailor then
				room:Alone(true) -- Gulp stays at home
			end
			room:Share(0.3)
			room:View("whole")
			local on = Live.Value(nil :: string?) -- the path she tries on
			local sewing = Live.Value(false)
			local bag = ctx:Use(if shop then "profile.Bag.star" else "profile.Bag.stuff")

			local function offered(): { string }
				return Rules.offer(use(), from, Calendar.day(ctx:Now()))
			end
			-- His sign: a hand for each piece she may have sewn now, by him or another.
			local function hands(): number
				return Rules.hands(use(), from, ctx:Now())
			end
			local function has(): number
				return (bag() or {})[stuff] or 0
			end
			local function wearing(path: string): any
				local row, with = Rows.ById[path], Look.copy(peek(look))
				with.wear[row.slot] = row.id
				return with
			end
			local function try(path: string)
				if peek(sewing) then
					return
				end
				local row = Rows.ById[path]
				on(path)
				room:Dress(Look.dress(wearing(path)))
				local view = Slots.ById[row.slot].view
				room:View(if view == "back" then "behind" else view)
				room:Try(row)
				Stage.Sound:Play("rustle")
			end

			-- He begins only when the server has said yes; what she has on is hers when he is done.
			local function sew(path: string)
				if peek(sewing) then
					return
				end
				sewing(true)
				local fine, answer = ctx.Net:Request("Buy", { path = path })
				if not root.Parent then
					return
				elseif not fine then
					sewing(false)
					Stage.Sound:Play("nope")
					if type(answer) == "string" then
						UI.Toast({ Text = answer, Icon = if shop then "star" else "fabric" })
					end
					return
				end
				look(wearing(path))
				local code = Look.code(peek(look))
				task.spawn(function()
					ctx.Net:Request("Save", { outfit = peek(use).on, code = code })
				end)
				room:View("whole")
				room:Pose("ready", "surprised", DONE)
				local time, snips, side = 0, 0, 1
				Motion.run(function(dt: number): boolean
					if not root.Parent or not peek(sewing) then
						return false
					end
					time += dt
					if snips < SNIPS and time >= snips * SNIP then
						snips += 1
						side = -side
						if booth then
							booth:Snip()
						else
							Stage.Sound:Play("click")
						end
						Stage.Buzz("light")
						local at = room.Hero:Middle() * CFrame.new(side * 1.6, 1.4 - snips * 0.5, 0)
						Stage.Fx:Burst("confetti", at, { size = 0.45, count = 0.35 }) -- snippets
					end
					if time < DONE then
						return true
					end
					local row = Rows.ById[path]
					if booth then
						booth:Mood("cheer", 2)
					end
					on(nil)
					sewing(false)
					if row.tier >= 4 then
						room:Moment(row)
					else
						room:Pose("star", "joy", 1.6)
						Stage.Sound:Play("star")
						Stage.Fx:Burst("stars", room.Hero:Middle().Position, { size = 1 })
					end
					return false
				end)
			end

			local function hanging(path: string, i: number, many: number): any
				local size = if shop then SMALL else CARD
				local line = math.min(IN_LINE, many)
				local x = ((i - 1) % IN_LINE - (line - 1) / 2) * (size.X + GAP)
				local y = 60 + size.Y / 2 + (i - 1) // IN_LINE * (size.Y + 5)
				local row = Rows.ById[path]
				local set = row.set and Sets.ById[row.set]
				return Photo.card(UI, {
					name = "Piece_" .. row.slot .. "_" .. row.id,
					size = size,
					foot = if shop then 12 else 32,
					wall = Color3.fromHex(string.format("%06x", if set then set.colour else 0x7FD8C4))
						:Lerp(Color3.new(1, 1, 1), 0.45),
					place = UDim2.new(0.5, x, 0, y),
					on = function()
						return on() == path
					end,
					press = function()
						try(path)
					end,
					picture = Photo.picture(UI, look, path),
					under = not shop and UI.Bar({
						Value = function()
							return math.min(1, has() / row.way.n)
						end,
						Position = UDim2.new(0, 8, 1, -16),
						Size = UDim2.fromOffset(CARD.X - 16, 12),
					}) or nil,
				})
			end

			return {
				UI.Round({
					Name = "Close",
					Icon = "cross",
					Position = UDim2.new(1, -12, 0, 12),
					AnchorPoint = Vector2.new(1, 0),
					Do = function()
						ctx.Router:Close("Tailor")
					end,
				}),
				Make("Frame", {
					Name = "Rail",
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.68, 0.5),
					Size = UDim2.fromOffset(320, 290),
					Children = {
						function()
							local many, out = hands(), {}
							for i = 1, Wardrobe.WAITS do
								out[i] = UI.Icon("hand", {
									Name = if i <= many then "Hand" else "Tired",
									Size = 30,
									AnchorPoint = Vector2.new(0.5, 0.5),
									Position = UDim2.new(0.5, (i - 2) * 38, 0, 38),
									Shadow = i > many,
								})
							end
							return out
						end,
						function()
							local list = offered()
							local out = {}
							for i, path in list do
								out[i] = hanging(path, i, #list)
							end
							if #list == 0 then
								out[1] = UI.Text({
									Name = "All",
									Text = "All of it is yours!",
									Style = "title",
									On = "sky",
									Position = UDim2.fromOffset(0, 110),
									Size = UDim2.new(1, 0, 0, 34),
								})
							end
							return out
						end,
						function()
							local path = on()
							if not path then
								return nil
							end
							local row = Rows.ById[path]
							return {
								UI.Text({
									Name = "What",
									Text = row.name,
									Style = "title",
									On = "sky",
									Position = UDim2.fromOffset(0, 194),
									Size = UDim2.new(1, 0, 0, 30),
									Wrap = false,
								}),
								UI.Button({
									Name = "Sew",
									Text = function()
										return if shop
											then tostring(row.way.n)
											else math.min(has(), row.way.n) .. " / " .. row.way.n
									end,
									Raw = true,
									Icon = if shop then "star" else "fabric",
									Kind = "main",
									Width = 180,
									Wants = function()
										return has() >= row.way.n and hands() > 0 and not sewing()
									end,
									Off = function()
										return sewing()
											or (hands() < 1 and (if shop
												then "One a week. The next on Saturday!"
												else "One a day. Tomorrow again!"))
											or (
												has() < row.way.n
												and (
													if shop
														then "You need more stars."
														else "He needs more of it."
												)
											)
									end,
									AnchorPoint = Vector2.new(0.5, 0),
									Position = UDim2.new(0.5, 0, 0, 236),
									Do = function()
										task.spawn(sew, path)
									end,
								}),
							}
						end,
					},
				}),
			}
		end

		return {
			Root = root,
			Modal = false,
			Open = function(args)
				stop = UI.Mount(root, function()
					return page(args.land)
				end)
			end,
			Close = function()
				local old = stop
				stop = nil
				if old then
					old()
				end
			end,
		}
	end,
}
