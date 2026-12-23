--[[
	Tower: the whole tower as one tall picture, the ranch at the bottom. A floor for every world, above the Moon the zones
	of the Deep Sky with their medals. Who was never there sees shadows in the light of the right sky, and how high it is.
	The line with the flag is the best flight. Tap a floor: who hatches there, or which rule holds.

	The picture is made of a few round frames a floor: all of it has to fit into a phone's memory next to the world.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Live = require(replicated.Packages.Live)
local SkyRules = require(replicated.Content.SkyRules)
local Text = require(replicated.Packages.Text)
local WorldList = require(replicated.Content.Worlds).List

local Banner = require(script.Parent.Parent.Banner)

type Any = any

local TALL = 96 -- of a floor
local GROUND = 26 -- meadow under the first
local AHEAD = 2 -- zones one sees above the highest open place
local CARD = 196 -- width of the card on the right
local ROUND = UDim.new(1, 0)
local MEDALS = { "Bronze", "Silver", "Gold" }

-- What stands on a floor: { x share, width, height, sunk } of round tops, and what hangs under it.
local HILLS = { { 0.05, 90, 34 }, { 0.8, 120, 44 }, { 0.6, 60, 20 }, { 0.97, 70, 60 } }
local DROPS = { { 0.05, 20, 12 }, { 0.15, 14, 22 }, { 0.46, 18, 8 }, { 0.84, 16, 24 }, { 0.93, 28, 14 } }

local function build(ctx: Any): Any
	local UI = ctx.UI
	local Make = UI.Make

	local function open(): number
		return ctx.Store:Get("profile.Worlds.open") or 1
	end
	local function best(): number
		return ctx.Store:Get("profile.Worlds.best") or 0
	end
	local function has(line: string): boolean
		return ctx.Store:Get("profile.Pets.pets." .. line) ~= nil
	end
	local function medal(zone: number): number
		return (ctx.Store:Get("profile.Worlds.medals") or {})[(SkyRules.ofZone(zone) :: Any).id] or 0
	end
	local now = Live.Untrack(open)
	local chosen = Live.Value(now)
	local last = math.min(math.max(Laws.WORLDS + AHEAD, now + AHEAD), Laws.LAST_PLACE)
	local all = last * TALL + GROUND

	local function round(colour: Any, x: number, width: number, height: number, y: UDim, order: number): Any
		return Make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(UDim.new(x, 0), y),
			Size = UDim2.fromOffset(width, height * 2),
			BackgroundColor3 = colour,
			ZIndex = order,
			Children = { Make("UICorner", { CornerRadius = ROUND }) },
		})
	end

	local function floor(place: number): Any
		local world = WorldList[Laws.art(place)]
		local zone = Laws.zone(place)
		local ink = world.colours.ink:Lerp(world.sky.top, 0.18)
		local function known(): boolean
			return place <= open()
		end
		local function tint(colour: Color3): () -> Color3
			return function()
				return if known() then colour else ink
			end
		end
		local base = tint(world.colours.base)
		local children: { Any } = {
			Make("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(world.sky.top, world.sky.horizon),
			}),
			-- The tower, a little thinner on every floor, with a ring and a window.
			Make("Frame", {
				Name = "Tower",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.3, 0),
				Size = UDim2.new(0, math.max(24, 48 - 2 * place), 1, 0),
				BackgroundColor3 = tint(world.colours.second),
				ZIndex = 2,
			}),
			round(base, 0.3, 62 - 2 * math.min(place, 12), 9, UDim.new(0.45, 0), 3),
			round(tint(world.colours.accent), 0.3, 13, 8, UDim.new(0.72, 0), 3),
		}
		for index, hill in HILLS do
			local colour = if index % 2 == 0 then world.colours.third else world.colours.base
			table.insert(children, round(tint(colour), hill[1], hill[2], hill[3], UDim.new(1, 0), 2))
		end
		-- Its floor.
		table.insert(
			children,
			Make("Frame", {
				Name = "Floor",
				Position = UDim2.new(0, 0, 1, -9),
				Size = UDim2.new(1, 0, 0, 9),
				BackgroundColor3 = base,
				ZIndex = 4,
			})
		)
		-- What hangs down from the world above.
		if place < last then
			local above = WorldList[Laws.art(place + 1)].colours
			for _, drop in DROPS do
				table.insert(
					children,
					round(function()
						return if place < open() then above.base else above.ink:Lerp(world.sky.top, 0.18)
					end, drop[1], drop[2], drop[3], UDim.new(0, 0), 4)
				)
			end
		end

		table.insert(
			children,
			Make("Frame", {
				Name = "Words",
				Position = UDim2.new(0.3, 36, 0, 14),
				Size = UDim2.new(0.7, -40, 0, 62),
				BackgroundTransparency = 1,
				ZIndex = 6,
				Children = {
					UI.Text({
						Name = "Name",
						Text = function()
							return if known() then (Banner.Name(ctx, place)) else "???"
						end,
						Raw = true,
						Style = "head",
						On = "sky",
						Align = "left",
						Size = UDim2.new(1, 0, 0, 30),
					}),
					UI.Icon("star", {
						Size = 24,
						Position = UDim2.fromOffset(0, 32),
						Shadow = function()
							return not known()
						end,
					}),
					UI.Text({
						Name = "Worth",
						Text = function()
							if not known() then
								return Text.height(Laws.floor(place))
							end
							return Text.times(Laws.starValue(place))
						end,
						Raw = true,
						Style = "body",
						On = "sky",
						Align = "left",
						Position = UDim2.fromOffset(30, 32),
						Size = UDim2.new(1, -30, 0, 24),
					}),
				},
			})
		)
		if zone == 0 then
			-- Its nest: how many of those who hatch there live on the ranch.
			table.insert(children, function()
				if not known() then
					return nil
				end
				local count, line4 = 0, Lines.ByWorld[world.id]
				for _, pet in line4 do
					count += if has(pet.id) then 1 else 0
				end
				return {
					UI.Icon("egg", {
						Name = "Nest",
						Size = 26,
						Position = UDim2.new(0.3, 112, 0, 45),
						ZIndex = 6,
					}),
					UI.Text({
						Name = "Found",
						Text = string.format("%d/%d", count, #line4),
						Raw = true,
						Style = "body",
						On = "sky",
						Align = "left",
						Position = UDim2.new(0.3, 142, 0, 46),
						Size = UDim2.fromOffset(44, 24),
						ZIndex = 6,
					}),
				}
			end)
		end
		if zone > 0 then
			for index = 1, #MEDALS do
				table.insert(
					children,
					UI.Icon("crown", {
						Name = "Medal" .. index,
						Size = 26,
						AnchorPoint = Vector2.new(1, 1),
						Position = UDim2.new(1, -8 - (#MEDALS - index) * 26, 1, -16),
						Shadow = function()
							return index > medal(zone)
						end,
						ZIndex = 6,
					})
				)
			end
		end
		-- The one that is waited for.
		table.insert(children, function()
			if place ~= open() + 1 then
				return nil
			end
			return UI.Icon("rocket", {
				Name = "Next",
				Size = 30,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -8, 0, 8),
				ZIndex = 6,
			})
		end)
		return Make("TextButton", {
			Name = "Floor" .. place,
			Position = UDim2.fromOffset(0, all - GROUND - place * TALL),
			Size = UDim2.new(1, 0, 0, TALL),
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.new(1, 1, 1),
			ClipsDescendants = true,
			On = {
				Activated = function()
					chosen(place)
					ctx.Stage.Sound:Note(place)
				end,
			},
			Children = children,
		})
	end

	local floors = {}
	for place = 1, last do
		floors[place] = floor(place)
	end
	local toon = WorldList[1].colours
	local tower
	tower = Make("ScrollingFrame", {
		Name = "Picture",
		Size = UDim2.new(1, -CARD - 10, 1, 0),
		CanvasSize = UDim2.fromOffset(0, all),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarImageTransparency = 0.4,
		Children = {
			floors,
			Make("Frame", {
				Name = "Meadow",
				Position = UDim2.fromOffset(0, all - GROUND),
				Size = UDim2.new(1, 0, 0, GROUND),
				BackgroundColor3 = toon.base,
			}),
			Make("Frame", {
				Name = "Record",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = function()
					return UDim2.fromOffset(0, all - GROUND - Laws.z(best()) * TALL)
				end,
				Size = UDim2.new(0.3, 30, 0, 4), -- up to the tower, clear of the words
				BackgroundColor3 = Color3.fromRGB(255, 222, 70),
				Visible = function()
					return best() > 0
				end,
				ZIndex = 300,
				Children = {
					UI.Icon("flag", {
						Size = 34,
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.fromOffset(2, 6),
						ZIndex = 2,
					}),
					UI.Text({
						Name = "Best",
						Text = function()
							return Text.height(best())
						end,
						Raw = true,
						Style = "small",
						On = "sky",
						Align = "left",
						Position = UDim2.fromOffset(34, -21),
						Size = UDim2.fromOffset(80, 19),
						ZIndex = 2,
					}),
				},
			}),
		},
	})
	-- It opens where the player stands; the next floor peeps in above.
	local function look()
		local high = tower.AbsoluteWindowSize.Y
		local scale = UI.Hud.scale(workspace.CurrentCamera.ViewportSize)
		high = if high > 0 then high / scale else 220
		tower.CanvasPosition =
			Vector2.new(0, math.max(0, all - GROUND - (now + 0.7) * TALL - high * 0.2) * scale)
	end
	look()
	UI.Motion.after(0.02, look)

	-- ─── Who is at home there ────────────────────────────────────────────────

	local function card(): Any
		local place = chosen()
		local known = place <= open()
		local zone = Laws.zone(place)
		local title, line = Banner.Name(ctx, place)
		local rows: { Any } = {
			UI.Text({
				Name = "Title",
				Text = if known then title else "???",
				Raw = true,
				Style = "head",
				On = "card",
				Size = UDim2.new(1, 0, 0, 26),
			}),
		}
		if not known then
			table.insert(
				rows,
				UI.Text({
					Text = { "Fly up to %s", Text.height(Laws.floor(place)) },
					Style = "small",
					On = "card",
					Position = UDim2.fromOffset(0, 26),
					Size = UDim2.new(1, 0, 0, 20),
				})
			)
		else
			table.insert(
				rows,
				UI.Text({
					Text = line,
					Raw = true,
					Style = "small",
					On = "card",
					Position = UDim2.fromOffset(0, 26),
					Size = UDim2.new(1, 0, 0, 20),
				})
			)
		end
		if zone > 0 then
			local rule: Any = SkyRules.ofZone(zone)
			table.insert(
				rows,
				UI.Text({
					Name = "Rule",
					Text = if known then rule.text else "Every zone up here plays by a rule of its own.",
					Style = "small",
					On = "card",
					Position = UDim2.fromOffset(0, 50),
					Size = UDim2.new(1, 0, 1, -104),
				})
			)
			local won = medal(zone)

			for index, name in MEDALS do
				table.insert(
					rows,
					UI.Icon("crown", {
						Name = name,
						Size = if index == 3 then 44 else 36,
						AnchorPoint = Vector2.new(0.5, 1),
						Position = UDim2.new(0.5, (index - 2) * 48, 1, 0),
						Shadow = index > won,
					})
				)
			end
			return rows
		end
		local pets = {}
		for index, pet in Lines.ByWorld[WorldList[place].id] do
			pets[index] = UI.Portrait({
				Name = pet.id,
				Pet = { line = pet.id, form = 1 },
				Shadow = not (known and has(pet.id)),
				Size = 62,
				LayoutOrder = index,
				Position = UDim2.fromOffset((index - 1) % 2 * 74, (index - 1) // 2 * 72),
			})
		end
		table.insert(
			rows,
			Make("Frame", {
				Name = "Nest",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 23),
				Size = UDim2.fromOffset(136, 138),
				BackgroundTransparency = 1,
				Children = pets,
			})
		)
		return rows
	end

	return UI.Panel({
		Title = "Tower",
		Icon = "flag",
		Scroll = false,
		Children = {
			tower,
			UI.Card({
				Name = "Home",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.new(0, CARD, 1, 0),
				Children = { card },
			}),
		},
	})
end

return {
	Build = function(ctx: Any)
		local root = ctx.UI.Make("Frame", {
			Name = "Tower",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: Any = nil
		return {
			Root = root,
			Open = function()
				stop = ctx.UI.Mount(root, function()
					return build(ctx)
				end)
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
