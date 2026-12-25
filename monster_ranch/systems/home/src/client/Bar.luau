--[[
	Bar: the edge of the screen while one builds. Nothing chosen: a shelf with what is in the bag. Something chosen: the four
	sizes of that very thing (grey = the lights do not reach), turn it, put it away. No word is needed for any of it.

		Bar(ctx, build, { things = Live list of { id, count }, toys = Live list of { id, stars, stuff, n, can },
			lights = Live, make = fn(id), fetch = fn(id), wish = Live?, crumb = fn(stuff) -> recipe })
	A toy that cannot be made yet says with a picture what is missing: lack = { kind, id, have, need }. A touch: fetch.
]]

local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)
local Picture = require(replicated.Systems.Decor.World.Picture)
local Rules = require(replicated.Systems.Home.Rules)

local Rows = require(script.Parent.World.Rows)

local WIDE = 484
local SIZES = { 24, 34, 45, 58 } -- pixels of the four pictures
local THUMB = 44 -- and a button is at least so large, however small the picture in it

-- What a Live value is just now, without hearing of its changes.
local function peek(live: any): any
	return Live.Untrack(function()
		return live()
	end)
end

return function(ctx: any, build: any, o: any)
	local UI = ctx.UI
	-- To turn it: two arrows run after each other (a single round one looks like a flame, as small as that). And back again.
	UI.Icons.home_turn = UI.Icons.home_turn
		or {
			"sky",
			{
				{
					"union",
					{ { "arc", 0, 0, 30, 185, 300, 9 }, { "poly", { 38, -13, 25, -42, 6, -10 }, 3 } },
				},
				{ "union", { { "arc", 0, 0, 30, 5, 120, 9 }, { "poly", { -38, 13, -24, 42, -5, 10 }, 3 } } },
			},
		}
	UI.Icons.home_undo = UI.Icons.home_undo
		or {
			"gold",
			{
				{
					"union",
					{
						{ "line", { -14, -16, 10, -16 }, 10 },
						{ "arc", 10, 6, 22, 270, 450, 10 },
						{ "line", { 10, 28, -18, 28 }, 10 },
						{ "poly", { -42, -16, -12, -40, -12, 8 }, 4 },
					},
				},
			},
		}
	local making = Live.Value(false)
	local stop = Live.Effect(function()
		if build.On() then
			making(#peek(o.things) == 0 or o.wish ~= nil and peek(o.wish) ~= false) -- an empty bag is no page to begin with
		end
	end)
	Live.Cleanup(function()
		if type(stop) == "function" then
			stop()
		end
	end)

	-- Sewn from the cloth of the screen (hud); without a hud, in specs and small scenes, the plain ones.
	local Hud = ctx:Get("Hud")
	local Kit = Hud and Hud.Kit
	local function round(p: any): any
		if not Kit then
			return UI.Round(p)
		end
		p.Size, p.Tone, p.Kind = 52, p.Kind or "soft", nil
		return Kit.Button(p)
	end
	-- Art = how large it looks, when a thumb needs more than that
	local function card(p: any): any
		local look = p.Art or p.Size
		p.Art = nil
		if not Kit then
			return UI.Card(p)
		end
		local inside = p.Children
		return Kit.Pressable(p, function(on)
			local badge = p.Badge
			local art = Kit.Patch({
				Name = "Art",
				Tone = function()
					local kind = p.Kind
					kind = if type(kind) == "function" then kind() else kind
					return if kind == "main" then "main" else "bit"
				end,
				Round = 14,
				Size = look,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Children = {
					UI.Make("Frame", {
						Name = "Inside",
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(p.Pad or 0, p.Pad or 0),
						Size = UDim2.new(1, -2 * (p.Pad or 0), 1, -2 * (p.Pad or 0)),
						ZIndex = 2,
						Children = inside,
					}),
					if badge
						then Kit.Letters({
							Text = function()
								return tostring(badge() or "")
							end,
							Raw = true,
							Tall = 11,
							On = "bit",
							AnchorPoint = Vector2.new(1, 1),
							Position = UDim2.new(1, -5, 1, -4),
							ZIndex = 3,
						})
						else nil,
				},
			})
			local root = UI.Make("TextButton", {
				Name = p.Name,
				Size = p.Size,
				Position = p.Position,
				BackgroundTransparency = 1,
				Text = "",
				On = on,
				Children = { art },
			})
			return root, art
		end)
	end

	local function picture(id: string, size: number, more: any?): any
		local props = more or {}
		props.Row = Rows.get(id)
		props.Size = UDim2.fromOffset(size, size)
		return Picture(ctx, id, props)
	end

	local function shelf(): any
		local list = UI.List({
			Name = "HomeShelf",
			Across = true,
			Cell = Vector2.new(66, 66),
			Gap = 6,
			Position = UDim2.fromOffset(4, 4),
			Items = function()
				return if making() then o.toys() else o.things()
			end,
			Key = function(row)
				return row.id
			end,
			Build = function(row, id)
				return card({
					Name = "Shelf_" .. id,
					Size = UDim2.fromOffset(66, 66),
					Pad = 5,
					Badge = function()
						local now = row()
						local lack = now and now.lack
						if lack then
							return string.format("%d/%d", lack.have, lack.need)
						end
						return if now and (now.count or 0) > 1 then now.count else nil
					end,
					Do = function()
						if peek(making) then
							local now = peek(row)
							if now and now.lack then
								o.fetch(id)
							else
								o.make(id)
							end
						else
							local now = peek(row)
							build:Take(now and now.recipe or id, now and now.case)
						end
					end,
					Children = {
						picture(peek(row).recipe or id, 56),
						function()
							local now = row()
							local lack = now and now.lack
							if not lack then
								return if now and now.gift
									then UI.Icon(
										"gift",
										{ Size = 24, Position = UDim2.fromOffset(-3, 34), ZIndex = 4 }
									)
									else nil
							elseif lack.kind == "star" then
								return UI.Icon(
									"star",
									{ Size = 24, Position = UDim2.fromOffset(-3, 34), ZIndex = 4 }
								)
							end
							return Picture(ctx, o.crumb(lack.id), {
								Size = UDim2.fromOffset(24, 24),
								Position = UDim2.fromOffset(-3, 34),
								ZIndex = 4,
							})
						end,
					},
				})
			end,
		})
		return UI.Make("ScrollingFrame", {
			Name = "Shelf",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			ScrollingDirection = Enum.ScrollingDirection.X,
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			CanvasSize = UDim2.new(),
			Size = function()
				return UDim2.fromOffset(WIDE - (if build.Past() then 180 else 126), 76) -- the arrow back needs its place
			end,
			Position = UDim2.fromOffset(60, 2),
			Children = { list },
		})
	end

	local function ladder(): any
		-- Made again for each thing that is chosen: it shows that thing.
		return UI.Make("Frame", {
			Name = "HomeLadder",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(268, 74),
			Position = UDim2.fromOffset(64, 0),
			Ref = function(frame)
				local id = Live.Map(function()
					local chosen = build.Chosen()
					return if chosen and not chosen.work then chosen.recipe else ""
				end)
				Live.Effect(function()
					local recipe = id()
					if recipe == "" then
						return
					end
					local x = 0
					for size = 0, 3 do
						local seen = SIZES[size + 1] + 10
						local wide = math.max(seen, THUMB)
						local cell = card({
							Name = "HomeSize" .. size,
							Pad = 5,
							Size = UDim2.fromOffset(wide, wide),
							Art = UDim2.fromOffset(seen, seen),
							Position = UDim2.fromOffset(x, 70 - wide),
							Kind = function()
								local chosen = build.Chosen()
								return if chosen and chosen.size == size then "main" else "card"
							end,
							Do = function()
								build:Size(size)
							end,
							Children = {
								picture(recipe, SIZES[size + 1], {
									Shadow = function()
										local chosen = build.Chosen()
										return chosen ~= false
											and Rules.need(chosen.natural, chosen.size, size) > o.lights()
									end,
								}),
							},
						})
						cell.Parent = frame
						x += wide + 6
					end
					Live.Cleanup(function()
						for _, child in frame:GetChildren() do
							child:Destroy()
						end
					end)
				end)
			end,
		})
	end

	local function chosen(): boolean
		return build.Chosen() ~= false
	end
	local function idle(): boolean
		return build.Chosen() == false
	end

	return UI.Make("Frame", {
		Name = "HomeBar",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(WIDE, 80),
		Visible = build.On,
		Ref = function(frame)
			build.bar = frame -- the cross of a pad walks on it (World/Pad)
		end,
		Children = {
			UI.Make("Frame", {
				Name = "Idle",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Visible = idle,
				Children = {
					round({
						Name = "HomeMake",
						Icon = function()
							return if making() then "bag" else "hammer"
						end,
						Position = UDim2.fromOffset(4, 14),
						Do = function()
							making(not peek(making))
						end,
					}),
					shelf(),
					round({
						Name = "HomeBack",
						Icon = "home_undo",
						Position = UDim2.fromOffset(WIDE - 114, 14),
						Visible = build.Past,
						Do = function()
							build:Undo()
						end,
					}),
				},
			}),
			UI.Make("Frame", {
				Name = "Chosen",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Visible = chosen,
				Children = {
					round({
						Name = "HomeAway",
						Icon = "bag",
						Position = UDim2.fromOffset(4, 14),
						Visible = function()
							local it = build.Chosen()
							return it ~= false and not it.work
						end,
						Do = function()
							making(false) -- one sees it go into the bag
							build:Away()
						end,
					}),
					ladder(),
					round({
						Name = "HomeInto",
						Icon = "home",
						Kind = function()
							return if build.Peeking() then "main" else "soft"
						end,
						Position = UDim2.fromOffset(WIDE - 168, 14),
						Visible = function()
							local it = build.Chosen()
							return it ~= false and it.room == true
						end,
						Do = function()
							build:Peek()
						end,
					}),
					round({
						Name = "HomeTurn",
						Icon = "home_turn",
						Position = UDim2.fromOffset(WIDE - 114, 14),
						Do = function()
							build:Turn()
						end,
					}),
				},
			}),
			round({
				Name = "HomeDone",
				Icon = "check",
				Kind = "main",
				Position = UDim2.fromOffset(WIDE - 54, 14),
				Do = function()
					build:Close()
				end,
			}),
		},
	})
end
