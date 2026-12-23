--[[
	PetCard: the tag of one pet, on a string beside her; she stands model meanwhile. The Feed thumb in the corner feeds
	her as long as it hangs there, so the card has no button of its own for it.

		Router:Open("Pets.PetCard", { line = "staticat" })

	Three sides of one card: her (name, weight, trick, rank), "wear" (coats and gifts) and "swap" (two bowls: whoever is
	tapped is shown with both new weights and the new height of the jump, before anything happens).
]]

local GuiService = game:GetService("GuiService")
local replicated = game:GetService("ReplicatedStorage")

local Coats = require(replicated.Content.Coats)
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Live = require(replicated.Packages.Live)
local Text = require(replicated.Packages.Text)
local Tricks = require(replicated.Content.Tricks)
local Config = require(replicated.Systems.Pets.Config)
local Rules = require(replicated.Systems.Pets.Rules)

local Feeding = require(script.Parent.Parent.Feeding)
local Look = require(script.Parent.Parent.Look)
local Strip = require(script.Parent.Parent.Strip)

local WIDE, TALL = 226, 262
local CENTRE = Vector2.new(0.5, 0.5)
local GIFTS = { { "flag", "Scarf" }, { "crown", "Hat" }, { "music", "Dance" }, { "bolt", "Trick" } }
local GREY = Color3.fromRGB(190, 180, 168)

-- 24 bytes are all a name may have; a letter is not cut in half.
local function short(name: string): string
	while #name > 24 do
		local last = utf8.offset(name, -1)
		name = string.sub(name, 1, (last or #name) - 1)
	end
	return name
end

return {
	Build = function(ctx: any)
		local UI = ctx.UI
		local Pets = ctx:Get("Pets")
		local root = UI.Make("Frame", {
			Name = "PetCard",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any = nil

		-- ─── Her ─────────────────────────────────────────────────────────────────────

		local function front(line: string, row: () -> any, page: any)
			local kg = function()
				return Pets:Kg(line)
			end
			local trick = Tricks.ById[Lines.ById[line].trick]
			local dots = {}
			for index, coat in Coats.List do
				dots[index] = UI.Make("Frame", {
					Name = "Dot",
					LayoutOrder = index,
					Size = UDim2.fromOffset(11, 11),
					BackgroundColor3 = function()
						return if table.find(row().coats, coat.id) then coat.colour else GREY
					end,
					BackgroundTransparency = function()
						return if table.find(row().coats, coat.id) then 0 else 0.6
					end,
					Children = {
						UI.Make("UICorner", { CornerRadius = UDim.new(1, 0) }),
						UI.Make("UIStroke", {
							Thickness = 1.5,
							Color = Color3.fromRGB(43, 30, 60),
							Transparency = function()
								return if table.find(row().coats, coat.id) then 0 else 0.7
							end,
						}),
					},
				})
			end
			local coats = UI.Make("Frame", {
				Name = "Coats",
				LayoutOrder = 3,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(82, 28),
				Children = {
					UI.Make("UIGridLayout", {
						CellSize = UDim2.fromOffset(11, 11),
						CellPadding = UDim2.fromOffset(6, 6),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					dots,
				},
			})
			return {
				UI.Count({
					Value = kg,
					Format = Text.weight,
					Style = "title",
					Align = "left",
					Position = UDim2.fromOffset(2, 58),
					Size = UDim2.fromOffset(150, 32),
				}),
				UI.Bar({
					Value = function()
						return Feeding.share(kg())
					end,
					Kind = "good",
					Tall = 22,
					Position = UDim2.fromOffset(2, 92),
					Size = function()
						return UDim2.new(1, if Laws.form(kg()) < 4 then -44 else -4, 0, 22)
					end,
				}),
				function()
					local form = Laws.form(kg())
					if form >= 4 then
						return UI.Icon("crown", { Size = 30, Position = UDim2.new(1, -34, 0, 58) })
					end
					return UI.Portrait({
						Pet = { line = line, form = form + 1 },
						Shadow = true,
						Size = 56,
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, 4, 0, 90),
						ZIndex = 4,
					})
				end,
				UI.Icon(Look.TRICK[trick.id] or "bolt", {
					Size = 46,
					Position = UDim2.fromOffset(0, 124),
				}),
				UI.Text({
					Text = trick.name,
					Style = "body",
					Align = "left",
					Position = UDim2.fromOffset(52, 120),
					Size = UDim2.new(1, -52, 0, 20),
				}),
				UI.Text({
					Text = function()
						return UI.Say(trick.text, tostring(trick.values[Laws.form(kg())]))
					end,
					Raw = true,
					Style = "small",
					Align = "left",
					Muted = true,
					Position = UDim2.fromOffset(52, 139),
					Size = UDim2.new(1, -50, 0, 48),
				}),
				UI.Row({
					Gap = 10,
					Align = "left",
					Position = UDim2.fromOffset(0, 190),
					Size = UDim2.new(1, 0, 0, 52),
					Children = {
						UI.Round({
							Name = "Wear",
							Icon = "bag",
							LayoutOrder = 1,
							Do = function()
								page("wear")
							end,
						}),
						UI.Round({
							Name = "Bowls",
							Icon = "bowl",
							LayoutOrder = 2,
							Off = function()
								return #Pets:Lines() < 2 and "She has nobody to swap with yet." or false
							end,
							Do = function()
								page("swap")
							end,
						}),
						-- A mountain has somewhere to go: the way to the stars takes the place of the dots.
						function()
							local Starbirth = ctx:Get("Starbirth")
							if Starbirth and Starbirth:Near(line) then
								return UI.Round({
									Name = "Birth",
									Icon = "star",
									LayoutOrder = 3,
									Kind = "main",
									Wants = function()
										return Starbirth:Ready(line)
									end,
									Do = function()
										ctx.Router:Close("PetCard")
										ctx.Router:Open("Starbirth.Birth", { line = line })
									end,
								})
							end
							return coats
						end,
					},
				}),
			}
		end

		-- ─── What she wears ──────────────────────────────────────────────────────────

		local function wear(line: string, row: () -> any)
			local cells = {}
			for index, coat in Coats.List do
				local function has(): boolean
					return table.find(row().coats, coat.id) ~= nil
				end
				cells[index] = UI.Round({
					Name = "Coat_" .. coat.id,
					LayoutOrder = index,
					Size = 38,
					Icon = function()
						return if not has()
							then "question"
							elseif row().worn == coat.id then "check"
							else "drop"
					end,
					Tint = if table.find(row().coats, coat.id) then coat.colour else nil,
					Kind = function()
						return if row().worn == coat.id then "main" else "soft"
					end,
					Off = function()
						return if has()
							then false
							else { "A twin brings this coat: %s", UI.Say(coat.weather) }
					end,
					Do = function()
						Pets:Dress(line, if row().worn == coat.id then "none" else coat.id, nil)
					end,
				})
			end
			local gifts = {}
			for index, gift in GIFTS do
				gifts[index] = UI.Round({
					Name = "Gift" .. index,
					LayoutOrder = index,
					Size = 44,
					Icon = gift[1],
					Kind = function()
						return if row().gift >= index then "main" else "soft"
					end,
					Off = function()
						local hearts = row().hearts
						return if hearts >= Config.GIFTS[index]
							then false
							else {
								"Pat her: %s of %s hearts",
								tostring(hearts),
								tostring(Config.GIFTS[index]),
							}
					end,
					Do = function()
						Pets:Dress(line, nil, if row().gift == index then index - 1 else index)
					end,
				})
			end
			return {
				UI.Make("Frame", {
					Name = "CoatGrid",
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(0, 58),
					Size = UDim2.new(1, 0, 0, 96),
					Children = {
						UI.Make("UIGridLayout", {
							CellSize = UDim2.fromOffset(38, 41),
							CellPadding = UDim2.fromOffset(4, 7),
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),
						cells,
					},
				}),
				UI.Row({
					Gap = 8,
					Position = UDim2.fromOffset(0, 180),
					Size = UDim2.new(1, 0, 0, 50),
					Children = gifts,
				}),
			}
		end

		-- ─── Two bowls ───────────────────────────────────────────────────────────────

		local function swap(line: string, row: () -> any, page: any)
			local other = Live.Value(nil :: string?)
			local others = Live.Map(function()
				local list = {}
				for _, name in Pets:Lines() do
					if name ~= line then
						table.insert(list, name)
					end
				end
				table.sort(list, function(a, b)
					local x, y = Pets:Kg(a), Pets:Kg(b)
					return if x ~= y then x > y else a < b
				end)
				return list
			end)
			-- The two after the swap, with the ranks they have.
			local after = Live.Map(function()
				local who = other()
				local mine, hers = row(), who and Pets:Row(who)
				if not who or not hers then
					return nil
				end
				return {
					who = who,
					mine = Laws.kg(hers.eaten, mine.rank),
					hers = Laws.kg(mine.eaten, hers.rank),
				}
			end)
			local function half(x: number, name: () -> string?, now: () -> number, new: () -> number)
				return UI.Make("Frame", {
					Name = "Half",
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(x, 128),
					Size = UDim2.fromOffset(98, 62),
					Children = {
						function()
							local who = name()
							if not who then
								return nil
							end
							return UI.Portrait({
								Pet = {
									line = who,
									form = Laws.form(new()),
									coat = Pets:Row(who).worn or nil,
								},
								Size = 44,
							})
						end,
						UI.Text({
							Text = function()
								return Text.weight(new())
							end,
							Raw = true,
							Style = "body",
							Align = "left",
							Position = UDim2.fromOffset(48, 2),
							Size = UDim2.fromOffset(56, 22),
						}),
						UI.Icon(function()
							return if new() >= now() then "arrowUp" else "arrowDown"
						end, { Size = 18, Position = UDim2.fromOffset(50, 25) }),
					},
				})
			end
			return {
				Strip(UI, {
					Name = "Others",
					Items = others,
					Cell = Vector2.new(54, 60),
					Position = UDim2.fromOffset(-6, 50),
					Size = UDim2.new(1, 12, 0, 76),
					Build = function(her)
						return UI.Portrait({
							Name = "Other_" .. her,
							Pet = {
								line = her,
								form = Live.Untrack(function()
									return Laws.form(Pets:Kg(her))
								end),
							},
							Size = 54,
							Still = true,
							Text = function()
								return Text.weight(Pets:Kg(her))
							end,
							Raw = true,
							Kind = function()
								return if other() == her then "main" else "card"
							end,
							Do = function()
								other(her)
							end,
						})
					end,
				}),
				function()
					if not other() then
						return UI.Text({
							Text = "Tap a pet: the two trade what they have eaten.",
							Style = "body",
							Muted = true,
							Position = UDim2.fromOffset(4, 132),
							Size = UDim2.new(1, -8, 0, 66),
						})
					end
					return nil
				end,
				function()
					local who = other()
					if not who then
						return nil
					end
					local team = Pets:Team()
					local now = Pets:Height(team)
					local new = Pets:Height(team, { [line] = after().mine, [who] = after().hers })
					return {
						half(0, function()
							return line
						end, function()
							return Pets:Kg(line)
						end, function()
							local both = after()
							return if both then both.mine else 0
						end),
						half(106, other, function()
							return Pets:Kg(who)
						end, function()
							local both = after()
							return if both then both.hers else 0
						end),
						UI.Icon("flag", { Size = 26, Position = UDim2.fromOffset(0, 200) }),
						UI.Text({
							Name = "Jump",
							Text = Text.height(now) .. " > " .. Text.height(new),
							Raw = true,
							Style = "small",
							Align = "left",
							Position = UDim2.fromOffset(28, 202),
							Size = UDim2.fromOffset(92, 24),
						}),
						UI.Button({
							Name = "Swap",
							Text = "Swap",
							Kind = "good",
							Big = "small",
							Width = 88,
							AnchorPoint = Vector2.new(1, 0),
							Position = UDim2.new(1, 0, 0, 194),
							Busy = function()
								return not Pets:CanSwap()
							end,
							Do = function()
								page("her")
								Pets:Swap(line, who)
							end,
						}),
					}
				end,
			}
		end

		-- ─── The card ────────────────────────────────────────────────────────────────

		local function name(line: string, row: () -> any)
			local typed = Live.Value(nil :: string?)
			local box
			box = UI.Make("TextBox", {
				Name = "Rename",
				BackgroundTransparency = 1,
				TextTransparency = 1,
				Text = "",
				ClearTextOnFocus = false,
				Size = UDim2.new(1, -44, 0, 36),
				Position = UDim2.fromOffset(0, -4),
				ZIndex = 5,
				On = {
					Focused = function()
						box.Text = Look.name(line, row())
						typed(box.Text)
					end,
					FocusLost = function()
						local new = short(box.Text)
						local same = new == Look.name(line, row())
						if same or typed() == nil then
							typed(nil)
							return
						end
						typed(new) -- stays until the server has said yes or no
						task.spawn(function()
							Pets:Rename(line, new)
							typed(nil)
						end)
					end,
				},
				Changed = {
					Text = function()
						if typed() ~= nil then
							typed(short(box.Text))
						end
					end,
				},
			})
			return {
				UI.Text({
					Name = "PetName",
					Text = function()
						local now = typed()
						return if now == nil then Look.name(line, row()) else now .. "|"
					end,
					Raw = true,
					Style = "title",
					Align = "left",
					Size = UDim2.new(1, -50, 0, 32),
					Position = UDim2.fromOffset(2, -4),
					Wrap = false,
				}),
				box,
			}
		end

		local function rank(row: () -> any)
			local stars = {}
			for index = 1, #Config.FAMILY do
				stars[index] = UI.Icon("star", {
					Size = 20,
					LayoutOrder = index,
					Faded = function()
						return Rules.family(row().twins) < index
					end,
				})
			end
			return UI.Row({
				Gap = 1,
				Align = "left",
				Position = UDim2.fromOffset(1, 30),
				Size = UDim2.new(1, 0, 0, 22),
				Children = {
					stars,
					UI.Icon("twin", { Size = 22, LayoutOrder = 7 }),
					UI.Text({
						Name = "Twins",
						Text = function()
							local twins = row().twins
							local next = Rules.nextFamily(twins)
							return if next then twins .. "/" .. next else tostring(twins)
						end,
						Raw = true,
						Style = "small",
						Align = "left",
						LayoutOrder = 8,
						Size = UDim2.fromOffset(48, 20),
					}),
				},
			})
		end

		-- From the card to her neck, slack like string.
		local function string(card: any, line: string)
			local parts = {}
			for index = 1, 5 do
				parts[index] = UI.Make("Frame", {
					Name = "String",
					AnchorPoint = CENTRE,
					BackgroundColor3 = Color3.fromRGB(255, 246, 224),
					BorderSizePixel = 0,
					ZIndex = 1,
					Children = {
						UI.Make("UIStroke", { Thickness = 1.5, Color = Color3.fromRGB(43, 30, 60) }),
						UI.Make("UICorner", { CornerRadius = UDim.new(1, 0) }),
					},
				})
			end
			UI.Motion.run(function()
				local body = Pets:Body(line)
				local camera = workspace.CurrentCamera
				if not body or not root.Parent then
					return true
				end
				local scale = UI.Hud.scale(camera.ViewportSize)
				-- Tied at her side, not across her face.
				local neck = camera:WorldToViewportPoint(
					(body.place * body:Local("neck")).Position - camera.CFrame.RightVector * 0.3 * body.height
				)
				local inset = GuiService:GetGuiInset()
				local to = (Vector2.new(neck.X, neck.Y) - inset - root.AbsolutePosition) / scale
				local from = (
					card.AbsolutePosition
					+ card.AbsoluteSize * Vector2.new(1, 0)
					- root.AbsolutePosition
				)
						/ scale
					+ Vector2.new(-8, 26)
				local slack = 14
				local function point(u: number): Vector2
					return from:Lerp(to, u) + Vector2.new(0, 4 * u * (1 - u) * slack)
				end
				for index, part in parts do
					local a, b = point((index - 1) / #parts), point(index / #parts)
					local way = b - a
					part.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
					part.Size = UDim2.fromOffset(way.Magnitude + 1, 3)
					part.Rotation = math.deg(math.atan2(way.Y, way.X))
				end
				return true
			end)
			return parts
		end

		local function build(line: string)
			local page = Live.Value("her")
			-- What was last seen of her: a card may outlive its pet by a moment.
			local known = Live.Untrack(function()
				return Pets:Row(line)
			end)
			local function row(): any
				known = Pets:Row(line) or known
				return known
			end
			local card
			card = UI.Card({
				Name = "Tag",
				Size = UDim2.fromOffset(WIDE, TALL),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				ZIndex = 3,
				Children = {
					name(line, row),
					rank(row),
					function()
						local now = page()
						return Live.Untrack(function()
							if now == "wear" then
								return wear(line, row)
							elseif now == "swap" then
								return swap(line, row, page)
							end
							return front(line, row, page)
						end)
					end,
				},
			})
			return {
				string(card, line),
				card,
				UI.Round({
					Name = "Close",
					Icon = function()
						return if page() == "her" then "cross" else "arrowLeft"
					end,
					Size = 40,
					Kind = "plain",
					AnchorPoint = CENTRE,
					Position = UDim2.new(0, 12 + WIDE - 27, 0.5, -TALL / 2 + 14),
					ZIndex = 8,
					Do = function()
						if page() == "her" then
							ctx.Router:Close("PetCard")
						else
							page("her")
						end
					end,
				}),
			}
		end

		local screen
		screen = {
			Root = root,
			Modal = false,
			Open = function(params: any)
				local line = params and params.line
				if
					not line
					or not Live.Untrack(function()
						return Pets:Row(line)
					end)
					or not Pets:Pose(line)
				then
					ctx.Router:Close("PetCard")
					return
				end
				stop = UI.Mount(root, function()
					return build(line)
				end)
			end,
			Close = function()
				if stop then
					stop()
					stop = nil
				end
				Pets:Pose(nil)
			end,
		}
		return screen
	end,
}
