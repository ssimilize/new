--[[
	Team: the seesaw from the side. On its high end the jumpers, piled up in their order; on the low end the player with
	the crew on the back; below, all pets. At the right edge the sky with the flag of the next jump, which moves with
	every change before the server has heard of it.

	Tap a pet below: she takes the first free place, or waits for a place to be tapped. Tap one on the plank: she goes
	home. Or drag anybody anywhere. "Best" makes the heaviest team.
]]

local UserInputService = game:GetService("UserInputService")
local replicated = game:GetService("ReplicatedStorage")

local Laws = require(replicated.Content.Laws)
local Live = require(replicated.Packages.Live)
local Text = require(replicated.Packages.Text)
local Worlds = require(replicated.Content.Worlds)
local Config = require(replicated.Systems.Pets.Config)

local Order = require(script.Parent.Parent.Order)
local Strip = require(script.Parent.Parent.Strip)

local CENTRE = Vector2.new(0.5, 0.5)
local INK, WOOD = Color3.fromRGB(43, 30, 60), Color3.fromRGB(214, 148, 88)
local PLACE, SEAT = 46, 40
local TILT = 5 -- degrees of the plank at rest
local MIDDLE, LONG = 184, 356

-- Height of the middle of something `size` tall that stands on the plank at x, from the bottom of the picture.
local function on(x: number, size: number): number
	return 26 + (MIDDLE - x) * math.tan(math.rad(TILT)) + size / 2
end
local JUMP = {} -- two rows of three, the upper ones in the gaps
for slot = 1, Config.JUMPERS do
	local upper = slot > 3
	local x = 30 + ((slot - 1) % 3) * 49 + (if upper then 24 else 0)
	JUMP[slot] = { x, on(x, PLACE) + (if upper then 41 else 0) }
end
local PLAYER = { 284, on(284, 52) }
local FLY = { { 333, on(333, SEAT) + 6 }, { 324, on(324, SEAT) + 44 }, { 280, on(280, SEAT) + 51 } }

local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

-- 0 at the ranch, 1 at the end of the last world; every world is as tall as the others.
local function climb(metres: number): number
	local place = Laws.place(metres)
	local from, to = Laws.floor(place), Laws.floor(place + 1)
	local part = if place == 1
		then metres / to
		else math.log(math.max(metres, from) / from) / math.log(to / from)
	return math.clamp((place - 1 + part) / #Worlds.List, 0, 1)
end

return {
	Build = function(ctx: any)
		local UI = ctx.UI
		local Pets = ctx:Get("Pets")
		local Stage = ctx.Stage
		local root = UI.Make("Frame", {
			Name = "Team",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any = nil

		local function build()
			local chosen = Live.Value(nil :: string?) -- waits for a place
			local drag: any = nil
			local spots: { any } = {} -- { gui, group, slot }: where one can be dropped
			local dragged = false -- the finger that ends a drag is not a tap

			local function team(): any
				return Pets:Team()
			end
			local function now(): any
				return Live.Untrack(team)
			end
			local function change(new: any)
				local before = Live.Untrack(function()
					return Pets:Height(team())
				end)
				chosen(nil)
				Pets:Order(new)
				local after = Live.Untrack(function()
					return Pets:Height(team())
				end)
				if after > before then
					Stage.Sound:Note(math.floor(climb(after) * 24))
				else
					Stage.Sound:Play("wood", { pitch = 0.9 })
				end
				ctx.Cue:Publish("TeamShown", new.jump, new.fly)
			end
			local function places(): (number, number)
				return Pets:Places()
			end

			-- ─── Dragging ────────────────────────────────────────────────────────────

			local function finish(at: Vector2)
				local held = drag
				drag = nil
				held.bin()
				if not held.ghost then
					return
				end
				held.ghost()
				dragged = true
				task.defer(function()
					dragged = false
				end)
				local best, near = nil, 46 * UI.Hud.scale(workspace.CurrentCamera.ViewportSize)
				for _, spot in spots do
					local middle = spot.gui.AbsolutePosition + spot.gui.AbsoluteSize / 2
					local far = (middle - at).Magnitude
					if spot.gui.Parent and far < near then
						best, near = spot, far
					end
				end
				if best then
					change(Order.put(now(), held.line, best.group, best.slot))
				elseif Order.find(now(), held.line) then
					change(Order.remove(now(), held.line))
				end
			end

			-- A finger came down on her: it may become a drag. sideways: moving across is scrolling, not dragging.
			local function take(line: string, sideways: boolean)
				if drag then
					return
				end
				local start: Vector2? = nil
				local at = Live.Value(Vector2.zero)
				local held: any = { line = line }
				local moved = UserInputService.InputChanged:Connect(function(input)
					local kind = input.UserInputType
					if kind ~= Enum.UserInputType.MouseMovement and kind ~= Enum.UserInputType.Touch then
						return
					end
					local point = Vector2.new(input.Position.X, input.Position.Y)
					start = start or point
					local way = point - start :: Vector2
					if not held.ghost then
						if sideways and math.abs(way.X) > 14 and math.abs(way.X) > math.abs(way.Y) then
							drag = nil
							held.bin()
							return
						elseif way.Magnitude < 12 then
							return
						end
						held.ghost = UI.Mount(root, function()
							return UI.Portrait({
								Name = "Ghost",
								Pet = { line = line, form = Laws.form(Pets:Kg(line)) },
								Size = 58,
								AnchorPoint = CENTRE,
								ZIndex = 50,
								Rotation = -6,
								Position = function()
									local scale = UI.Hud.scale(workspace.CurrentCamera.ViewportSize)
									local p = (at() - root.AbsolutePosition) / scale
									return UDim2.fromOffset(p.X, p.Y)
								end,
							})
						end)
						Stage.Sound:Play("pop")
					end
					at(point)
				end)
				local ended = UserInputService.InputEnded:Connect(function(input)
					local kind = input.UserInputType
					if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
						finish(Vector2.new(input.Position.X, input.Position.Y))
					end
				end)
				held.bin = function()
					moved:Disconnect()
					ended:Disconnect()
				end
				drag = held
			end
			Live.Cleanup(function()
				if drag then
					drag.bin()
					if drag.ghost then
						drag.ghost()
					end
					drag = nil
				end
			end)

			-- ─── The plank ───────────────────────────────────────────────────────────

			local function place(group: string, slot: number, at: { number }, size: number)
				local function free(): number
					local jump, fly = places()
					return if group == "jump" then jump else fly
				end
				local line = Live.Map(function()
					return team()[group][slot]
				end)
				return UI.Make("Frame", {
					Name = group .. slot,
					BackgroundTransparency = 1,
					AnchorPoint = CENTRE,
					Position = UDim2.new(0, at[1], 1, -at[2]),
					Size = UDim2.fromOffset(size, size),
					ZIndex = if group == "jump" then 10 - slot else 10 + slot,
					Visible = function()
						-- What can be used, and the next one to come.
						return slot <= math.min(free(), #team()[group] + 1) or slot == free() + 1
					end,
					Ref = function(gui)
						table.insert(spots, { gui = gui, group = group, slot = slot })
					end,
					Children = function()
						local who = line()
						if slot > free() then
							return UI.Icon("lock", {
								Size = 24,
								AnchorPoint = CENTRE,
								Position = UDim2.fromScale(0.5, 0.5),
								Faded = true,
							})
						end
						local pet = who and Pets:Row(who)
						return Live.Untrack(function()
							return UI.Portrait({
								Name = "Place",
								Pet = who and {
									line = who,
									form = Laws.form(Pets:Kg(who)),
									zoom = 1.2,
									coat = pet and pet.worn or nil,
								} or nil,
								Size = size,
								Kind = function()
									return if chosen() then "good" else "card"
								end,
								Down = who and function()
									take(who, false)
								end,
								Do = function()
									if dragged then
										return
									end
									local waiting = peek(chosen)
									if waiting then
										change(Order.put(now(), waiting, group, slot))
									elseif who then
										change(Order.remove(now(), who))
									end
								end,
							})
						end)
					end,
				})
			end

			local function seesaw()
				local seats = {}
				for slot = 1, Config.JUMPERS do
					table.insert(seats, place("jump", slot, JUMP[slot], PLACE))
				end
				for slot = 1, Config.CREW do
					table.insert(seats, place("fly", slot, FLY[slot], SEAT))
				end
				local function wooden(name: string, props: any)
					props.Name = name
					props.BackgroundColor3 = props.BackgroundColor3 or WOOD
					props.BorderSizePixel = 0
					props.AnchorPoint = CENTRE
					props.Children = {
						UI.Make("UICorner", { CornerRadius = props.Round or UDim.new(1, 0) }),
						UI.Make("UIStroke", { Thickness = 2.5, Color = INK }),
						props.Children,
					}
					props.Round = nil
					return UI.Make("Frame", props)
				end
				-- Every change lets the plank bounce.
				local plank
				local bounce = UI.Motion.spring(0, 2.6, 0.25, function(turn)
					if plank then
						plank.Rotation = TILT + turn
					end
				end)
				Live.Effect(function()
					team()
					bounce:Kick(-26)
				end)
				plank = wooden("Plank", {
					Size = UDim2.fromOffset(LONG, 12),
					Position = UDim2.new(0, MIDDLE, 1, -20),
					Rotation = TILT,
					ZIndex = 3,
				})
				-- Drawn for a phone; where there is more room it grows.
				local grown = Live.Value(1)
				local room
				local function fit()
					if not room then
						return
					end
					local scale = UI.Hud.scale(workspace.CurrentCamera.ViewportSize)
					local free = room.AbsoluteSize / scale
					grown(math.clamp(math.min(free.X / 366, free.Y / 146), 1, 1.8))
				end
				local drawing = UI.Make("Frame", {
					Name = "Drawing",
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.fromOffset(366, 146),
					Children = {
						UI.Make("UIScale", { Scale = grown }),
						wooden("Log", {
							Size = UDim2.fromOffset(38, 38),
							Position = UDim2.new(0, MIDDLE, 1, 4),
							BackgroundColor3 = Color3.fromRGB(176, 108, 62),
							ZIndex = 2,
							Children = wooden("Ring", {
								Size = UDim2.fromOffset(18, 18),
								Position = UDim2.fromScale(0.5, 0.5),
								BackgroundColor3 = Color3.fromRGB(236, 184, 120),
							}),
						}),
						plank,
						seats,
						UI.Card({
							Name = "You",
							Pad = 4,
							Size = UDim2.fromOffset(52, 54),
							AnchorPoint = CENTRE,
							Position = UDim2.new(0, PLAYER[1], 1, -PLAYER[2]),
							ZIndex = 9,
							Children = {
								UI.Icon("friends", {
									Size = 36,
									AnchorPoint = CENTRE,
									Position = UDim2.fromScale(0.5, 0.5),
									ZIndex = 1,
								}),
								UI.Make("ImageLabel", {
									BackgroundTransparency = 1,
									Size = UDim2.fromScale(1, 1),
									ZIndex = 2,
									Image = string.format(
										"rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150",
										ctx.Player.UserId
									),
								}),
							},
						}),
					},
				})
				return UI.Make("Frame", {
					Name = "Seesaw",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -124, 1, -36),
					Ref = function(gui)
						room = gui
						fit()
					end,
					Changed = { AbsoluteSize = fit },
					Children = drawing,
				})
			end

			-- ─── The sky ─────────────────────────────────────────────────────────────

			local function sky()
				local height = Live.Map(function()
					return Pets:Height(team())
				end)
				local share = UI.Motion.follow(function()
					return climb(height())
				end, { speed = 2.2, damping = 0.4 })
				local bands = {}
				local count = #Worlds.List
				for index, world in Worlds.List do
					bands[index] = UI.Make("Frame", {
						Name = world.id,
						BorderSizePixel = 0,
						BackgroundColor3 = world.colours.base,
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.fromScale(0, 1 - (index - 1) / count),
						Size = UDim2.fromScale(1, 1 / count),
						BackgroundTransparency = function()
							return if share() * count >= index - 1 then 0 else 0.65
						end,
						ZIndex = 2,
					})
				end
				return UI.Make("Frame", {
					Name = "Sky",
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(1, 0),
					Size = UDim2.new(0, 122, 1, -8),
					Children = {
						UI.Make("Frame", {
							Name = "Ruler",
							BackgroundColor3 = Color3.fromRGB(255, 250, 238),
							AnchorPoint = Vector2.new(1, 0),
							Position = UDim2.new(1, -4, 0, 6),
							Size = UDim2.new(0, 20, 1, -8),
							ClipsDescendants = false,
							Children = {
								UI.Make("UICorner", { CornerRadius = UDim.new(0, 5) }),
								UI.Make("UIStroke", { Thickness = 2.5, Color = INK }),
								bands,
								UI.Icon("flag", {
									Size = 40,
									AnchorPoint = Vector2.new(0.85, 0.85),
									ZIndex = 5,
									Position = function()
										return UDim2.new(0, 4, 1 - share(), 0)
									end,
								}),
							},
						}),
						UI.Count({
							Name = "Height",
							Value = height,
							Format = Text.height,
							Style = "head",
							Position = UDim2.fromOffset(-62, 4),
							Size = UDim2.fromOffset(122, 28),
						}),
						UI.Text({
							Name = "World",
							Text = function()
								return Worlds.List[math.min(count, Laws.place(height()))].name
							end,
							Style = "small",
							Muted = true,
							Position = UDim2.fromOffset(-62, 31),
							Size = UDim2.fromOffset(122, 20),
						}),
					},
				})
			end

			-- ─── Everybody ───────────────────────────────────────────────────────────

			local all = Live.Map(function()
				local list = Pets:Lines()
				table.sort(list, function(a, b)
					local x, y = Pets:Kg(a), Pets:Kg(b)
					return if x ~= y then x > y else a < b
				end)
				return list
			end)
			local function everybody()
				return Strip(UI, {
					Name = "All",
					Items = all,
					Cell = Vector2.new(54, 58),
					Position = UDim2.new(0, -6, 1, -20),
					Size = UDim2.new(1, -140, 0, 76),
					Build = function(line)
						local form = Live.Map(function()
							return Laws.form(Pets:Kg(line))
						end)
						return UI.Portrait({
							Name = "Take_" .. line,
							Pet = function()
								return { line = line, form = form() }
							end,
							Size = 54,
							Still = true,
							Text = function()
								return Text.weight(Pets:Kg(line))
							end,
							Raw = true,
							Kind = function()
								return if chosen() == line
									then "good"
									elseif Order.find(team(), line) then "main"
									else "card"
							end,
							Down = function()
								take(line, true)
							end,
							Do = function()
								if dragged then
									return
								end
								local mine = now()
								if Order.find(mine, line) then
									change(Order.remove(mine, line))
									return
								end
								local jump, fly = places()
								if #mine.jump < jump then
									change(Order.put(mine, line, "jump", #mine.jump + 1))
								elseif #mine.fly < fly then
									change(Order.put(mine, line, "fly", #mine.fly + 1))
								elseif jump == 1 and fly == 0 then
									change(Order.put(mine, line, "jump", 1))
								else
									chosen(if peek(chosen) == line then nil else line)
								end
							end,
						})
					end,
				})
			end

			return UI.Panel({
				Name = "Panel",
				Title = "Team",
				Icon = "friends",
				Scroll = false,
				Main = UI.Button({
					Name = "Best",
					Text = "Best",
					Icon = "arrowUp",
					Kind = "main",
					Width = 128,
					Do = function()
						local jump, fly = places()
						local pets = {}
						for _, line in peek(all) do
							pets[line] = Pets:Row(line)
						end
						change(Order.best(pets, now(), jump, fly))
					end,
				}),
				Children = { seesaw(), sky(), everybody() },
			})
		end

		return {
			Root = root,
			Open = function()
				stop = UI.Mount(root, build)
				local team = Live.Untrack(function()
					return Pets:Team()
				end)
				ctx.Cue:Publish("TeamShown", team.jump, team.fly)
			end,
			Close = function()
				if stop then
					stop()
					stop = nil
				end
			end,
		}
	end,
}
