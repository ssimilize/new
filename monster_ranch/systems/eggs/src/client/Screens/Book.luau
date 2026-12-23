--[[
	Book: the sticker album. One page for each world in the craft of that world, and a last one with the odds.

	A page: the four who hatch there as big stickers, the missing ones as shadows with the height of their nest and how likely
	they are; the ten coats as stamps; what the full page gives. A sticker that is new is slapped on while the player looks.
	Tap a sticker: the book closes and she comes running. Turn the page with a swipe, an egg below, or L1 and R1.
]]

local UserInputService = game:GetService("UserInputService")
local replicated = game:GetService("ReplicatedStorage")

local Coats = require(replicated.Content.Coats)
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Live = require(replicated.Packages.Live)
local Text = require(replicated.Packages.Text)
local Worlds = require(replicated.Content.Worlds)
local Config = require(replicated.Systems.Eggs.Config)
local Rules = require(replicated.Systems.Eggs.Rules)
local WorldRules = require(replicated.Systems.Worlds.Config)

local Album = require(script.Parent.Parent.Album)
local Glitter = require(script.Parent.Parent.Glitter)
local Prints = require(script.Parent.Parent.Prints)
local Sight = require(script.Parent.Parent.Sight)

type Any = any

local CENTRE = Vector2.new(0.5, 0.5)
local WIDE, TALL = 500, 224 -- the page; larger screens make everything larger
local FACE, APART = 104, 122
local LEAN = { -3, 2, -2, 4 }
local GOLD, PALE = Color3.fromRGB(255, 214, 74), Color3.fromRGB(255, 252, 226)
local INK = Color3.fromRGB(58, 34, 20) -- names on gold, in every craft
local GREY = Color3.fromRGB(158, 156, 176)
local BONUS = math.floor((WorldRules.PAGE - 1) * 100 + 0.5)

local function peek(value: Any): Any
	return Live.Untrack(function()
		return value()
	end)
end

-- The odds as they are, not rounded.
local function exact(value: number): string
	local text = string.format("%.4g%%", value)
	return if Text.Language() == "en" then text else (string.gsub(text, "%.", ","))
end

return {
	Build = function(ctx: Any)
		local UI = ctx.UI
		local Stage = ctx.Stage
		local root = UI.Make("Frame", {
			Name = "Book",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: Any, skin: Any = nil, nil

		local function build()
			local page = Album.Page
			local swiped = false -- the finger that turned the page is not a tap
			local sheet: Any = nil
			local turning: Any = nil

			local function dress(place: number)
				local world = Worlds.List[place]
				if world then
					UI.Skin(world.id)
				end
			end
			local function turn(to: number)
				local from = peek(page)
				if to < 1 or to > Album.ODDS or to == from or turning then
					return
				end
				Stage.Sound:Play("page", { pitch = 0.96 + 0.02 * to })
				local way = if to > from then 1 else -1
				turning = true
				-- The old page folds away towards the spine, the new one falls open from the other side.
				UI.Motion.tween(if ctx.Prefs.Motion() then 0.09 else 0, function(u)
					sheet.Size = UDim2.fromOffset(WIDE * (1 - u), TALL)
					sheet.Rotation = -2 * way * u
				end, function()
					page(to)
					dress(to)
					local open = UI.Motion.spring(0.05, 3.6, 0.62, function(value)
						sheet.Size = UDim2.fromOffset(WIDE * math.max(0.02, value), TALL)
						sheet.Rotation = 2 * way * (1 - value)
					end)
					open:To(1)
					turning = nil
				end)
			end

			-- ─── One sticker ─────────────────────────────────────────────────────────

			-- `prints`: the paw prints on the nest, for the one they call.
			local function sticker(
				place: number,
				rarity: number,
				full: () -> boolean,
				prints: () -> number?
			): Any
				local line = Rules.line(place, rarity)
				local row, kind = Lines.ById[line], Lines.Rarities[rarity]
				local slot: Any, size: Any = nil, nil
				local ready = Live.Value(false)
				UI.Motion.after(rarity / 40, function() -- a body is a frame's work: one after the other
					ready(true)
				end)
				local pet = Live.Map(function()
					return Sight.pets(ctx)[line]
				end)
				local falling = Live.Value(false)
				local stuck = Live.Map(function()
					return pet() ~= nil and (falling() or not Album.has(line))
				end)

				-- She falls onto the page out of the hand.
				local function slap()
					falling(true)
					UI.Motion.tween(if ctx.Prefs.Motion() then 0.16 else 0, function(u)
						size.Scale = 2.6 - 1.6 * u * u
						slot.Rotation = LEAN[rarity] - 30 * (1 - u)
					end, function()
						Album.stick(line)
						Stage.Sound:Play("sticker")
						Stage.Buzz("medium")
						if
							peek(function()
								return Rules.book(Sight.pets(ctx)).pages[place].found
							end) == #Lines.Rarities
						then
							Stage.Sound:Play("unlock")
						end
						local flat = UI.Motion.spring(0.86, 4, 0.35, function(value)
							size.Scale = value
						end)
						flat:To(1)
						if not ctx.Prefs.Motion() then
							return
						end
						for index = 1, 7 do
							local star = UI.Icon("star", {
								Name = "Spark",
								Size = 20,
								AnchorPoint = CENTRE,
								Colour = kind.colour,
								ZIndex = 9,
							})
							star.Parent = slot
							local angle = index / 7 * 2 * math.pi
							UI.Motion.tween(0.45, function(u)
								local far = 46 + 44 * (1 - (1 - u) ^ 2)
								star.Position = UDim2.new(
									0.5,
									math.cos(angle) * far,
									0.42,
									math.sin(angle) * far * 0.8 + 24 * u * u
								)
								star.Rotation = 160 * u
								star.Size = UDim2.fromOffset(20 * (1 - u * u), 20 * (1 - u * u))
							end, function()
								star:Destroy()
							end)
						end
					end)
				end
				if peek(function()
					return pet() ~= nil and Album.has(line)
				end) then
					UI.Motion.after(0.45 + 0.35 * rarity, slap)
				end

				slot = UI.Make("Frame", {
					Name = "Sticker" .. rarity,
					BackgroundTransparency = 1,
					AnchorPoint = CENTRE,
					Position = UDim2.fromOffset(WIDE / 2 + (rarity - 2.5) * APART, 62),
					Size = UDim2.fromOffset(FACE, 126),
					Rotation = LEAN[rarity],
					ZIndex = 2,
					Children = {
						UI.Make("UIScale", {
							Ref = function(scale)
								size = scale
							end,
						}),
						function()
							local here = stuck()
							if not ready() then
								return nil
							end
							local now = peek(pet)
							local form = if now then Laws.form(Laws.kg(now.eaten, now.rank)) else 1
							return UI.Portrait({
								Name = if here then "Pet_" .. line else "Missing_" .. line,
								Pet = {
									line = line,
									form = if here then form else 1,
									coat = here and now.worn or nil,
								},
								Shadow = not here,
								Still = not here,
								Size = FACE,
								LayoutOrder = rarity,
								Kind = if here then "paper" else "well",
								Sound = if here then nil else "tick",
								Do = function()
									if swiped or not here then
										return
									end
									ctx.Router:Close()
									local Pets = ctx:Get("Pets")
									if Pets and Pets.Visit then
										Pets:Visit(line)
									end
								end,
								Children = {
									UI.Make("Frame", {
										Name = "Back",
										BackgroundColor3 = kind.colour,
										BackgroundTransparency = if here then 0.45 else 0.8,
										Size = UDim2.fromScale(1, 1),
										ZIndex = 1,
										Children = { UI.Make("UICorner", { CornerRadius = UDim.new(0, 12) }) },
									}),
									not here and UI.Text({
										Name = "Hint",
										Text = function()
											return if prints() == Config.PRINTS
												then "In the next egg!"
												elseif place == 1 then "On the meadow"
												else { "From %s", Text.height(Laws.floor(place)) }
										end,
										Style = "small",
										On = "sky",
										AnchorPoint = Vector2.new(0.5, 1),
										Position = UDim2.new(0.5, 0, 1, -2),
										Size = UDim2.new(1, 8, 0, 19),
										Wrap = false,
										ZIndex = 5,
									}),
									not here and function()
										-- Beside her shadow: the way to her.
										if not prints() then
											return nil
										end
										return Prints(ctx, {
											World = Worlds.List[place].id,
											Count = function()
												return prints() or 0
											end,
											Size = 13,
											Step = 12.5,
											AnchorPoint = Vector2.new(0.5, 0),
											Position = UDim2.new(0.5, 0, 0, 3),
											ZIndex = 6,
										})
									end,
									here and now.worn and Glitter(ctx, now.worn, FACE, rarity * 0.45),
									here and now.twins > 0 and UI.Make("Frame", {
										Name = "Twins",
										BackgroundTransparency = 1,
										AnchorPoint = CENTRE,
										Position = UDim2.new(1, -22, 0, 6),
										Size = UDim2.fromOffset(44, 26),
										ZIndex = 6,
										Children = {
											UI.Icon("twin", { Size = 26 }),
											UI.Text({
												Text = "x" .. now.twins,
												Raw = true,
												Style = "small",
												On = "sky",
												Align = "left",
												Position = UDim2.fromOffset(26, 4),
												Size = UDim2.fromOffset(34, 19),
												Wrap = false,
											}),
										},
									}),
								},
							})
						end,
						UI.Text({
							Name = "Name",
							Text = function()
								local now = pet()
								if not stuck() then
									return "?  ?  ?"
								end
								return now.name
									or row.names[math.min(#row.names, Laws.form(Laws.kg(now.eaten, now.rank)))]
							end,
							Raw = true,
							Style = "small",
							On = "paper",
							Colour = function()
								return if full() then INK else UI.Colours().tones.paper.text
							end,
							Position = UDim2.fromOffset(-6, FACE + 4),
							Size = UDim2.new(1, 12, 0, 19),
							Wrap = false,
						}),
					},
				})
				return slot
			end

			-- ─── The page of a world ─────────────────────────────────────────────────

			local function spread(place: number): Any
				local world = Worlds.List[place]
				local content = Live.Map(function()
					return Rules.book(Sight.pets(ctx)).pages[place]
				end)
				local full = Live.Map(function()
					return content().found == #Lines.Rarities and Album.waiting(place) == 0
				end)
				local children: { Any } = {
					-- A full page shines: gold behind the stickers, and a light that wanders over it.
					function()
						if not full() then
							return nil
						end
						return UI.Make("Frame", {
							Name = "Glow",
							BackgroundColor3 = Color3.new(1, 1, 1),
							Position = UDim2.fromOffset(-4, 0),
							Size = UDim2.new(1, 8, 0, 130),
							Children = {
								UI.Make("UICorner", { CornerRadius = UDim.new(0, 18) }),
								UI.Make("UIGradient", {
									Rotation = 20,
									Color = ColorSequence.new({
										ColorSequenceKeypoint.new(0, GOLD),
										ColorSequenceKeypoint.new(0.42, GOLD),
										ColorSequenceKeypoint.new(0.5, PALE),
										ColorSequenceKeypoint.new(0.58, GOLD),
										ColorSequenceKeypoint.new(1, GOLD),
									}),
									Transparency = NumberSequence.new(0.08),
									Ref = function(shine)
										if not ctx.Prefs.Motion() then
											return
										end
										UI.Motion.run(function()
											shine.Offset = Vector2.new((os.clock() / 2.6 % 1) * 2.4 - 1.2, 0)
											return shine.Parent ~= nil
										end)
									end,
								}),
							},
						})
					end,
				}
				for rarity = 1, #Lines.Rarities do
					local prints = Live.Map(function()
						local pets = Sight.pets(ctx)
						return if Rules.lacks(place, pets) == rarity
							then Rules.prints(place, pets, Sight.prints(ctx))
							else nil
					end)
					table.insert(children, sticker(place, rarity, full, prints))
				end
				-- The stamps: a coat is here as soon as one of the four has it.
				for index, coat in Coats.List do
					local count = Live.Map(function()
						local found, pets = 0, Sight.pets(ctx)
						for _, line in content().lines do
							if pets[line] and table.find(pets[line].coats, coat.id) then
								found += 1
							end
						end
						return found
					end)
					table.insert(
						children,
						UI.Make("Frame", {
							Name = "Stamp_" .. coat.id,
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(4 + (index - 1) * 36, 129),
							Size = UDim2.fromOffset(30, 26),
							Rotation = (index * 7) % 11 - 5,
							Children = {
								UI.Icon(Sight.ICONS[coat.id], {
									Size = 26,
									Colour = function()
										return if count() == 0 then GREY else coat.colour
									end,
									Faded = function()
										return count() == 0
									end,
								}),
								function()
									local many = count()
									return if many > 1
										then UI.Text({
											Text = tostring(many),
											Raw = true,
											Style = "small",
											On = "sky",
											Position = UDim2.fromOffset(17, 10),
											Size = UDim2.fromOffset(16, 18),
											ZIndex = 5,
										})
										else nil
								end,
							},
						})
					)
				end
				-- Nobody is left whom the prints could call: they stand beside the coats, eight bring one.
				local bring = Live.Map(function()
					local pets, prints = Sight.pets(ctx), Sight.prints(ctx)
					return if Rules.goal(place, pets) == "coat"
						then Rules.prints(place, pets, prints)
						else nil
				end)
				table.insert(children, function()
					if not bring() then
						return nil
					end
					return Prints(ctx, {
						World = world.id,
						Count = function()
							return bring() or 0
						end,
						Size = 13,
						Step = 12.5,
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.fromOffset(496, 124),
						ZIndex = 6,
					})
				end)
				table.insert(
					children,
					UI.Text({
						Name = "Coats",
						Text = function()
							return if bring() == Config.PRINTS
								then "Next egg: a new coat!"
								elseif bring() then "Eight: a new coat"
								else { "Each coat: +%s", string.format("%d%%", Coats.EACH * 100 + 0.5) }
						end,
						Style = "small",
						On = "paper",
						Align = "right",
						Position = function()
							return UDim2.fromOffset(366, if bring() then 137 else 133)
						end,
						Size = UDim2.fromOffset(130, 19),
						Wrap = false,
					})
				)
				table.insert(
					children,
					UI.Bar({
						Name = "Page",
						Value = function()
							return content().found / #Lines.Rarities
						end,
						Icon = "star",
						Kind = function()
							return if full() then "good" else "main"
						end,
						Position = UDim2.fromOffset(6, 157),
						Size = UDim2.fromOffset(WIDE - 12, 22),
						Tall = 22,
						Text = function()
							return if full()
								then { "Page full! +%s stars in this world", BONUS .. "%" }
								else {
									"%s of 4: a full page gives +%s stars here",
									tostring(content().found),
									BONUS .. "%",
								}
						end,
					})
				)
				return UI.Make("Frame", {
					Name = "World_" .. world.id,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Children = children,
				})
			end

			-- ─── The page with the odds ──────────────────────────────────────────────

			local function odds(): Any
				local children: { Any } = {}
				-- With one single pet the page is about her world: there the next egg is never her twin.
				local pets = Sight.pets(ctx)
				local alone = Lines.ById[next(pets) or ""]
				local twin
				for place, world in Worlds.List do
					if alone and world.id == alone.world then
						twin = Rules.twin(place, pets)
					end
				end
				for rarity, kind in Lines.Rarities do
					table.insert(
						children,
						UI.Make("Frame", {
							Name = "Head" .. rarity,
							BackgroundColor3 = kind.colour,
							Position = UDim2.fromOffset(134 + (rarity - 1) * 91, 0),
							Size = UDim2.fromOffset(86, 21),
							Children = {
								UI.Make("UICorner", { CornerRadius = UDim.new(0, 8) }),
								UI.Text({
									Text = kind.name,
									Style = "small",
									On = "sky",
									Size = UDim2.fromScale(1, 1),
									Wrap = false,
								}),
							},
						})
					)
				end
				for size, name in Config.SIZES do
					local top = 23 + (size - 1) * 21
					table.insert(
						children,
						UI.Icon("egg", {
							Size = 14 + 3 * size,
							AnchorPoint = CENTRE,
							Position = UDim2.fromOffset(16, top + 12),
						})
					)
					table.insert(
						children,
						UI.Text({
							Text = name,
							Style = "small",
							On = "paper",
							Align = "left",
							Position = UDim2.fromOffset(34, top + 2),
							Size = UDim2.fromOffset(98, 20),
							Wrap = false,
						})
					)
					for rarity, value in Rules.odds(size, 0, nil, twin) do
						table.insert(
							children,
							UI.Text({
								Name = string.format("Odds%d_%d", size, rarity),
								Text = exact(value),
								Raw = true,
								Style = "body",
								On = "paper",
								Position = UDim2.fromOffset(134 + (rarity - 1) * 91, top),
								Size = UDim2.fromOffset(86, 24),
								Wrap = false,
							})
						)
					end
				end
				-- What changes these odds for this player, the most pressing first.
				local called, dressed
				for place, world in Worlds.List do
					if place > Sight.open(ctx) then
						break
					elseif Rules.due(place, pets, Sight.prints(ctx)) then
						called = world
					elseif Rules.dressed(place, pets, Sight.prints(ctx)) then
						dressed = world
					end
				end
				table.insert(
					children,
					UI.Text({
						Name = if twin then "Second" else "Prints",
						Text = if twin
							then { "No twins while %s is alone: these are the eggs of her world", alone.name }
							elseif called then {
								"Eight paw prints: the next egg from %s is somebody new",
								UI.Say(called.name),
							}
							elseif dressed then {
								"Eight paw prints: the next egg from %s wears a new coat",
								UI.Say(dressed.name),
							}
							else "Eight paw prints call somebody new, never a legendary, or bring a new coat",
						Style = "small",
						On = "paper",
						Position = UDim2.fromOffset(0, 127),
						Size = UDim2.new(1, 0, 0, 20),
						Wrap = false,
					})
				)
				table.insert(
					children,
					UI.Text({
						Name = "Glow",
						Text = {
							"Each glow ring on the way down: rare and legendary +%s",
							string.format("%d%%", Config.GLOW * 100 + 0.5),
						},
						Style = "small",
						On = "paper",
						Position = UDim2.fromOffset(0, 108),
						Size = UDim2.new(1, 0, 0, 20),
						Wrap = false,
					})
				)
				table.insert(
					children,
					UI.Bar({
						Name = "Promise",
						Value = function()
							return Sight.misses(ctx) / Config.PROMISE
						end,
						Icon = "crown",
						Position = UDim2.fromOffset(6, 150),
						Size = UDim2.fromOffset(WIDE - 12, 26),
						Tall = 26,
						Text = function()
							return {
								"Big Mama's promise: a legendary in %s eggs at the latest",
								tostring(Rules.promise(Sight.misses(ctx))),
							}
						end,
					})
				)
				return UI.Make("Frame", {
					Name = "Odds",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Children = children,
				})
			end

			-- ─── The row of eggs below: every page at a glance ───────────────────────

			local index: { Any } = {}
			for place = 1, Album.ODDS do
				local world = Worlds.List[place]
				index[place] = UI.Round({
					Name = "Page" .. place,
					Icon = if world then "egg" else "question",
					Tint = world and world.colours.base or nil,
					Size = 44,
					Kind = function()
						return if page() == place then "main" else "soft"
					end,
					Sound = "tab",
					Position = UDim2.fromOffset(3 + (place - 1) * 50, 180),
					ZIndex = 7,
					Badge = world and function()
						return Album.waiting(place)
					end or nil,
					Children = world and function()
						local found = Rules.book(Sight.pets(ctx)).pages[place].found
						return if found == #Lines.Rarities
							then UI.Icon("star", {
								Name = "Full",
								Size = 20,
								AnchorPoint = CENTRE,
								Position = UDim2.fromScale(0.86, 0.2),
								ZIndex = 5,
							})
							else nil
					end or nil,
					Do = function()
						if not swiped then
							turn(place)
						end
					end,
				})
			end

			-- ─── Fingers and pads ────────────────────────────────────────────────────

			local start: Vector2? = nil
			local wires = {
				UserInputService.InputBegan:Connect(function(input)
					local kind = input.UserInputType
					if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then
						start = Vector2.new(input.Position.X, input.Position.Y)
					elseif input.KeyCode == Enum.KeyCode.ButtonR1 or input.KeyCode == Enum.KeyCode.Right then
						turn(peek(page) + 1)
					elseif input.KeyCode == Enum.KeyCode.ButtonL1 or input.KeyCode == Enum.KeyCode.Left then
						turn(peek(page) - 1)
					end
				end),
				UserInputService.InputEnded:Connect(function(input)
					local kind = input.UserInputType
					if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then
						return
					end
					local from = start
					start = nil
					if not from then
						return
					end
					local way = Vector2.new(input.Position.X, input.Position.Y) - from
					if math.abs(way.X) > 50 and math.abs(way.X) > 1.6 * math.abs(way.Y) then
						swiped = true
						task.defer(function()
							swiped = false
						end)
						turn(peek(page) - math.sign(way.X))
					end
				end),
			}
			Live.Cleanup(function()
				for _, wire in wires do
					wire:Disconnect()
				end
			end)

			sheet = UI.Make("Frame", {
				Name = "Sheet",
				BackgroundTransparency = 1,
				AnchorPoint = CENTRE,
				Position = UDim2.fromOffset(WIDE / 2, TALL / 2),
				Size = UDim2.fromOffset(WIDE, TALL),
				ZIndex = 6, -- a sticker that falls comes from above everything
				Children = function()
					local place = page()
					return Live.Untrack(function()
						return if place == Album.ODDS then odds() else spread(place)
					end)
				end,
			})
			return UI.Panel({
				Name = "Panel",
				Title = function()
					local world = Worlds.List[page()]
					return if world then world.name else "Eggs"
				end,
				Icon = "book",
				Scroll = false,
				Most = Vector2.new(540, 292),
				Children = UI.Make("Frame", {
					Name = "Page",
					BackgroundTransparency = 1,
					AnchorPoint = CENTRE,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(WIDE, TALL),
					Children = {
						sheet,
						index,
						UI.Make("Frame", {
							Name = "Found",
							BackgroundTransparency = 1,
							AnchorPoint = Vector2.new(1, 0),
							Position = UDim2.new(1, -26, 0, -34),
							Size = UDim2.fromOffset(92, 28),
							Children = {
								UI.Icon("paw", { Size = 26 }),
								UI.Text({
									Text = function()
										return string.format(
											"%d/%d",
											Rules.book(Sight.pets(ctx)).found,
											#Lines.List
										)
									end,
									Raw = true,
									Style = "head",
									On = "paper",
									Align = "left",
									Position = UDim2.fromOffset(30, 1),
									Size = UDim2.fromOffset(62, 26),
									Wrap = false,
								}),
							},
						}),
					},
				}),
			})
		end

		return {
			Root = root,
			Open = function(params)
				skin = peek(UI.Skin)
				local wanted = params and params.place
				if wanted or peek(Album.Page) == 0 then
					Album.Page(math.clamp(wanted or peek(function()
						return Sight.open(ctx)
					end), 1, Album.ODDS))
				end
				local world = Worlds.List[peek(Album.Page)]
				if world then
					UI.Skin(world.id)
				end
				stop = UI.Mount(root, build)
			end,
			Close = function()
				if stop then
					stop()
					stop = nil
					UI.Skin(skin) -- the interface belongs to the world the player stands in
				end
			end,
		}
	end,
}
