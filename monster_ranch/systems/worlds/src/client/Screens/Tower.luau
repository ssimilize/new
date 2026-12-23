--[[
	Tower: the whole tower as one tall picture, the ranch at the bottom. Every floor is its world in small: a piece of its
	painted sky (Stage.Card) and in front of it the tower itself, built by the world's own pack (World.Stack:Picture), so it
	is always made of what the player flies past. Above the Moon the zones of the Deep Sky with their medals. Who was never
	there sees shadows, and how high it is.

	The flag is the best flight, the faces are the best flights of everybody who is here; the highest wears the crown. The
	narrow tower at the left is all of it at once: tap it to get there. Tap a floor: who hatches there, or which rule holds.

	A floor is drawn when it comes near the window, and stays. A floor that dreams (content/Dreams) shows its costume; the head
	of the panel says what the sky dreams today and tomorrow.
]]

local Players = game:GetService("Players")

local replicated = game:GetService("ReplicatedStorage")
local Dreams = require(replicated.Content.Dreams)
local Config = require(replicated.Systems.Worlds.Config)
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Live = require(replicated.Packages.Live)
local SkyRules = require(replicated.Content.SkyRules)
local Text = require(replicated.Packages.Text)
local WorldList = require(replicated.Content.Worlds).List

local Banner = require(script.Parent.Parent.Banner)

type Any = any

local TALL = 132 -- of a floor
local GROUND = 26 -- meadow under the first
local AHEAD = 2 -- zones one sees above the highest open place
local CARD = 196 -- width of the card on the right
local SLIM = 30 -- width of the narrow tower on the left
local AXIS = 0.27 -- where the tower stands in the picture
local VIEW = 480 -- width of the small stage it stands on
local ROUND = UDim.new(1, 0)
local MEDALS = { "Bronze", "Silver", "Gold" }
local METAL = { Color3.fromHex("C98B5A"), Color3.fromHex("D5DCE8"), Color3.fromHex("FFD23F") }
local GOLD, WHITE, INK = Color3.fromRGB(255, 222, 70), Color3.new(1, 1, 1), Color3.fromRGB(28, 26, 48)

-- The lens in front of a floor: 300 studs high, from far away, so that one tower stands on the other.
local HIGH, FOV = 300, 14
local FAR = HIGH / 2 / math.tan(math.rad(FOV / 2))
-- From where a tower is seen best (where its face is), in degrees.
local TURN = { clay = 45 }
-- What of each sky is the best: degrees to the right from its front.
local SKIES = {
	toon = 150,
	jelly = 0,
	clay = 20,
	plush = 250,
	foil = 10,
	painted = 30,
	film = 0,
	fluff = 40,
	moon = 40,
}

local function build(ctx: Any): Any
	local UI = ctx.UI
	local Make = UI.Make

	-- Followed while the screen is open: a friend's record rises before one's eyes.
	local openNow, bestNow = ctx:Use("profile.Worlds.open"), ctx:Use("profile.Worlds.best")
	local everybody = ctx:Use("global.Worlds.best")
	local function open(): number
		return openNow() or 1
	end
	local function best(): number
		return bestNow() or 0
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

	-- Which floors are near the window: only those are drawn.
	local window = Live.Value({ 0, 0 })
	local tower: Any

	-- The sky and the tower of a floor.
	local function scene(place: number, known: () -> boolean): Any
		local world = ctx.World.Stack:Look(place)
		local zone = Laws.zone(place)
		local night = world.colours.ink
		local sky = Live.Value(nil :: any)
		Live.Cleanup(
			ctx.Stage.Card(
				world.id,
				if zone > 0 then zone else nil,
				SKIES[world.id] or world.card or 0,
				function(content)
					sky(content)
				end
			)
		)
		local lens = Instance.new("Camera")
		lens.FieldOfView = FOV
		local turn = CFrame.Angles(0, -math.rad(TURN[world.id] or 0), 0)
		local middle = Vector3.new(0, Laws.floorStuds(place) + HIGH / 2 - 8, 0)
		lens.CFrame = CFrame.lookAt(middle + turn * Vector3.new(FAR, 0, 0), middle)
		local size = Live.Value(1)
		local spring = UI.Motion.spring(1, 14, 0.35, function(value)
			size(value)
		end)
		return {
			Make("ImageLabel", {
				Name = "Sky",
				Size = UDim2.fromScale(1, 1),
				ScaleType = Enum.ScaleType.Crop,
				ImageContent = function()
					return sky() or Content.none
				end,
				ImageColor3 = function()
					return if known() then WHITE else night:Lerp(WHITE, 0.32)
				end,
				ZIndex = 1,
			}),
			Make("ViewportFrame", {
				Name = "Stage",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(AXIS, 1),
				Size = function()
					return UDim2.fromOffset(VIEW * (2 - size()), TALL * size())
				end,
				Ambient = Color3.fromRGB(176, 170, 190),
				LightColor = Color3.fromRGB(255, 248, 232),
				LightDirection = turn * Vector3.new(-0.7, -0.8, -0.45),
				ImageColor3 = function()
					return if known() then WHITE else night
				end,
				ImageTransparency = function()
					return if known() then 0 else 0.25
				end,
				ZIndex = 2,
				Ref = function(view)
					lens.Parent = view
					view.CurrentCamera = lens
					Live.Cleanup(ctx.World.Stack:Picture(place, view))
				end,
			}),
			function() -- it shakes when it is chosen
				if chosen() == place then
					spring:Kick(2.2)
				end
				return nil
			end,
		}
	end

	local function floor(place: number): Any
		local world = ctx.World.Stack:Look(place)
		local zone = Laws.zone(place)
		local function known(): boolean
			return place <= open()
		end
		local seen = Live.Value(false)
		Live.Effect(function()
			local from, till = window()[1], window()[2]
			local y = all - GROUND - place * TALL
			if y < till + TALL and y + TALL > from - TALL then
				seen(true)
			end
		end)
		local children: { Any } = {
			Make("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(world.sky.top, world.sky.horizon),
			}),
			function()
				return if seen() then scene(place, known) else nil
			end,
			-- The edge between two worlds.
			Make("Frame", {
				Name = "Floor",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 3),
				BackgroundColor3 = function()
					return if known() then world.colours.base else world.colours.ink
				end,
				ZIndex = 4,
			}),
		}
		table.insert(
			children,
			Make("Frame", {
				Name = "Words",
				Position = UDim2.new(AXIS, 44, 0, 26),
				Size = UDim2.new(1 - AXIS, -50, 0, 62),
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
				local count, line4 = 0, Lines.ByWorld[WorldList[place].id] -- a dream is only a costume
				for _, pet in line4 do
					count += if has(pet.id) then 1 else 0
				end
				return {
					UI.Icon("egg", {
						Name = "Nest",
						Size = 26,
						Position = UDim2.new(AXIS, 116, 0, 57),
						ZIndex = 6,
					}),
					UI.Text({
						Name = "Found",
						Text = string.format("%d/%d", count, #line4),
						Raw = true,
						Style = "body",
						On = "sky",
						Align = "left",
						Position = UDim2.new(AXIS, 146, 0, 58),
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
						Colour = METAL[index],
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
	local function high(metres: number): number -- pixels from the top of the picture
		return all - GROUND - Laws.z(metres) * TALL
	end

	-- ─── Who was how high ────────────────────────────────────────────────────

	local function face(id: number, size: number, props: Any): Any
		props.Size = UDim2.fromOffset(size, size)
		props.AnchorPoint = Vector2.new(0.5, 0.5)
		props.BackgroundColor3 = WHITE
		props.Children = {
			Make("UICorner", { CornerRadius = ROUND }),
			UI.Icon("friends", {
				Size = size * 0.7,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			}),
			Make("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -4, 1, -4),
				ZIndex = 2,
				Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", id),
				Children = { Make("UICorner", { CornerRadius = ROUND }) },
			}),
			props.Crown and UI.Icon("crown", {
				Name = "Crown",
				Size = size * 0.72,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 0, size * 0.22),
				ZIndex = 3,
			}),
		}
		props.Crown = nil
		return Make("Frame", props)
	end

	-- Everybody else who is here, the highest first: { id, name, metres, crown }.
	local function others(): { Any }
		local list = {}
		for key, metres in everybody() or {} do
			local id = tonumber(string.sub(key, 2))
			local player = id and Players:GetPlayerByUserId(id)
			if player and player ~= ctx.Player and metres > 0 then
				table.insert(list, { id = id, name = player.DisplayName, metres = metres })
			end
		end
		table.sort(list, function(a, b)
			return if a.metres == b.metres then a.id < b.id else a.metres > b.metres
		end)
		if list[1] then
			list[1].crown = list[1].metres > best()
		end
		return list
	end

	local function marks(): Any
		local faces, y, column = {}, -math.huge, 0
		for index, one in others() do
			local here = high(one.metres)
			-- Close together: side by side, up to the tower.
			column = if here - y < 34 then column + 1 else 0
			y = here
			if column > 2 then
				continue
			end
			table.insert(
				faces,
				face(one.id, 34, {
					Name = "Mark" .. one.id,
					Position = UDim2.fromOffset(24 + column * 26, here),
					ZIndex = 200 - index,
					Crown = one.crown,
				})
			)
			if column == 0 then
				table.insert(
					faces,
					UI.Text({
						Name = "Who" .. one.id,
						Text = one.name,
						Raw = true,
						Style = "small",
						On = "sky",
						Align = "left",
						Position = UDim2.fromOffset(6, here + 15),
						Size = UDim2.fromOffset(92, 18),
						ZIndex = 210,
					})
				)
			end
		end
		return faces
	end

	local toon = WorldList[1].colours
	local wide = UDim2.new(1, -CARD - SLIM - 18, 1, 0)
	-- Pixels of the screen for one of ours: a panel may be smaller than the rest of the interface.
	local function zoom(): number
		local real = floors[1].AbsoluteSize.Y / TALL
		return if real > 0 then real else UI.Hud.scale(workspace.CurrentCamera.ViewportSize)
	end
	local function moved()
		local scale = zoom()
		local size = if tower then tower.AbsoluteWindowSize.Y / scale else 0
		local from = if tower then tower.CanvasPosition.Y / scale else 0
		window({ from, from + (if size > 0 then size else 220) })
	end
	-- `aim` comes to stand a little under the middle of the window, and stays there while the panel grows; until
	-- somebody scrolls.
	local aim: number? = now - 0.5
	local ours = false
	local function look(z: number?)
		aim = z or aim
		if not tower or not aim then
			return
		end
		local tall, scale = tower.AbsoluteWindowSize.Y, zoom()
		tall = if tall > 0 then tall / scale else 220
		local y = all - GROUND - (aim :: number) * TALL - tall * 0.55
		ours = true
		tower.CanvasPosition = Vector2.new(0, math.clamp(y, 0, math.max(0, all - tall)) * scale)
		ours = false
		moved()
	end
	local picture = Make("ScrollingFrame", {
		Name = "Picture",
		Position = UDim2.fromOffset(SLIM + 8, 0),
		Size = wide,
		CanvasSize = UDim2.fromOffset(0, all),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		Changed = {
			CanvasPosition = function()
				if not ours then
					moved()
				end
			end,
			AbsoluteWindowSize = function()
				look()
			end,
		},
		On = {
			InputBegan = function() -- a finger or the wheel: now it is theirs
				aim = nil
			end,
		},
		Ref = function(gui)
			tower = gui
		end,
		Children = {
			floors,
			marks,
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
					return UDim2.fromOffset(0, high(best()))
				end,
				Size = UDim2.new(AXIS, 26, 0, 4), -- up to the tower, clear of the words
				BackgroundColor3 = GOLD,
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
	look()
	for _, seconds in { 0.02, 0.25, 0.6 } do -- the panel grows open: its size on the screen comes late
		UI.Motion.after(seconds, look)
	end

	-- ─── All of it at once ───────────────────────────────────────────────────

	local rooms = {}
	for place = 1, last do
		local world = ctx.World.Stack:Look(place)
		rooms[place] = Make("TextButton", {
			Name = "Slim" .. place,
			Position = UDim2.fromScale(0, 1 - place / last),
			Size = UDim2.fromScale(1, 1 / last),
			BackgroundTransparency = 0,
			BackgroundColor3 = function()
				return if place <= open() then world.colours.base else world.colours.ink
			end,
			On = {
				Activated = function()
					look(place - 0.5)
					chosen(place)
					ctx.Stage.Sound:Note(place)
				end,
			},
		})
	end
	local function height(metres: number): UDim2
		return UDim2.fromScale(0.5, 1 - math.clamp(Laws.z(metres) / last, 0, 1))
	end
	local slim = Make("Frame", {
		Name = "Slim",
		Size = UDim2.new(0, SLIM, 1, 0),
		BackgroundTransparency = 1,
		Children = {
			Make("Frame", {
				Size = UDim2.fromScale(1, 1),
				Children = { rooms, Make("UIStroke", { Thickness = 3, Color = INK }) },
			}),
			-- What the big picture shows.
			Make("Frame", {
				Name = "Window",
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				Position = function()
					return UDim2.fromScale(0.5, math.clamp(window()[1] / all, 0, 1))
				end,
				Size = function()
					return UDim2.new(1, 4, math.min(1, (window()[2] - window()[1]) / all), 0)
				end,
				ZIndex = 5,
				Children = {
					Make("UIStroke", { Thickness = 3, Color = WHITE }),
					Make("UICorner", { CornerRadius = UDim.new(0, 6) }),
				},
			}),
			function()
				local faces = {}
				for index, one in others() do
					if index <= 5 then
						faces[index] = face(one.id, 20, {
							Name = "Small" .. one.id,
							Position = height(one.metres)
								+ UDim2.fromOffset(if index % 2 == 0 then -5 else 5, 0),
							ZIndex = 10 - index,
						})
					end
				end
				return faces
			end,
			UI.Icon("flag", {
				Name = "Flag",
				Size = 24,
				AnchorPoint = Vector2.new(0.2, 1),
				Position = function()
					return height(best())
				end,
				ZIndex = 12,
			}),
		},
	})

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
					Size = UDim2.new(1, 0, 1, -160),
				})
			)
			local won = medal(zone)
			local shares = {}
			for index, share in Config.MEDALS do
				shares[index] = string.format("%d%%", math.round(share * 100))
			end
			table.insert(
				rows,
				UI.Text({
					Name = "Shares",
					Text = { "Catch %s, %s or %s of its stars on one flight.", table.unpack(shares) },
					Style = "small",
					On = "card",
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 0, 1, -50),
					Size = UDim2.new(1, 0, 0, 58),
				})
			)
			for index, name in MEDALS do
				table.insert(
					rows,
					UI.Icon("crown", {
						Name = name,
						Colour = METAL[index],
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

	-- What is dreamt today and tomorrow, beside the title.
	local dreams = {}
	for index, words in { "Today: %s", "Tomorrow: %s" } do
		local dream = Dreams.of(ctx:Now() // 86400 + index - 1)
		if dream then
			dreams[index] = UI.Text({
				Name = if index == 1 then "Today" else "Tomorrow",
				Text = { words, UI.Say(dream.name) },
				Style = "small",
				On = "paper",
				Align = "left",
				Position = UDim2.fromOffset(172, 17 * index - 58), -- the frame of the picture begins at -3
				Size = UDim2.new(1, -236, 0, 18),
			})
		end
	end

	return UI.Panel({
		Title = "Tower",
		Icon = "flag",
		Scroll = false,
		Children = {
			dreams,
			slim,
			picture,
			-- The frame of the picture.
			Make("Frame", {
				Name = "Edge",
				Position = UDim2.fromOffset(SLIM + 8, 0),
				Size = wide,
				BackgroundTransparency = 1,
				ZIndex = 5,
				Children = {
					Make("UIStroke", { Thickness = 3, Color = INK }),
					Make("UICorner", { CornerRadius = UDim.new(0, 5) }),
				},
			}),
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
