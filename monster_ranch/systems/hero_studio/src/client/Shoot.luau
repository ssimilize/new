--[[
	Shoot: the show and the photo studio. The board of the studio is gone, she has the whole screen.

		Shoot.view(UI, ctx, room, look, mode, leave) -> children for the page
			look    the look she wears (shared/Look)
			mode    Live: "film" (Film.luau, sixteen seconds, then what she wears) or "photo"
			leave() back to the board

	Photo: a finger to the side walks the camera around her, up and down lifts it. Poses and dances she has, all her faces,
	the skies of the worlds she has reached, and four frames: none, an instant picture, the cover of a magazine with what is
	rarest on her, a card to collect. Taken by the shutter of the postcards: Roblox asks before anything is kept.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local shared = ReplicatedStorage.Systems.HeroStudio
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)
local Sets = require(shared.Sets)

local Film = require(script.Parent.Film)

local V2 = Vector2.new
local CENTRE = V2(0.5, 0.5)
local FRONT = CFrame.Angles(0, math.pi, 0)
local STAND = 8.6 -- studs before the middle of the stage: free to walk around, Gulp is well behind her
local exp, rad = math.exp, math.rad
local LENS = 34
local TAN = math.tan(math.rad(LENS / 2))

-- { studs away, what it looks at }; with wings the first step back is a longer one
local NEAR = { { 13, 2.6 }, { 8.4, 3.05 }, { 5.4, 3.6 } }
local WINGS = { 17, 3 }
-- How much lower the camera stands, in parts of the way to her: over a table, and for the paper at the lower end of a frame.
-- The cover has her lower instead: her hair may hide the feet of the big letters, not the letters.
local TABLE = 0.05
local LOWER = { none = 0, instant = 0.025, cover = -0.055, card = -0.01 }
local GAME = (require(ReplicatedStorage.Content.Release) :: any).Title

local FACES = {
	{ "smile", "Smile" },
	{ "joy", "Joy" },
	{ "laugh", "Laughing" },
	{ "wink", "Wink" },
	{ "tease", "Cheeky" },
	{ "smirk", "Sly" },
	{ "love", "In love" },
	{ "sparkle", "Amazed" },
	{ "determined", "Brave" },
	{ "power", "Fierce" },
	{ "surprised", "Surprised" },
	{ "shout", "Loud" },
	{ "sleepy", "Sleepy" },
	{ "dizzy", "Dizzy" },
	{ "sad", "Sad" },
	{ "neutral", "Calm" },
}
local WITH = { { "hand", "showoff", "lasso" }, { "friend", "buddy", "friend" } } -- slot, pose (packages/Wear/Stances), icon
local FRAMES = { { "none", "cross" }, { "instant", "camera" }, { "cover", "book" }, { "card", "star" } }
local TIERS = { 0x9FB0C8, 0x54B9FF, 0xA06BFF, 0xFF9A2E, 0xFF5FA8 }

local function hex(value: number): Color3
	return Color3.fromHex(string.format("%06X", value))
end

local Shoot = {}

-- What she wears, the rarest first.
function Shoot.best(look: any): { any }
	local out = {}
	for slot, id in look.wear do
		local row = Rows.ById[slot .. "/" .. id]
		if row and slot ~= "pose" and slot ~= "idle" then
			table.insert(out, row)
		end
	end
	table.sort(out, function(a, b)
		return if a.tier == b.tier then a.path < b.path else a.tier > b.tier
	end)
	return out
end

-- What stands under her: never the name of the account. The set she wears the most of, else the rarest she has on.
function Shoot.title(look: any, best: { any }): string
	local counts, most = {}, nil
	for _, row in best do
		if row.set and look.wear[row.slot] == row.id and Sets.ById[row.set] then
			counts[row.set] = (counts[row.set] or 0) + 1
			if counts[row.set] >= 3 and (not most or counts[row.set] > counts[most]) then
				most = row.set
			end
		end
	end
	return if most then Sets.ById[most].name elseif best[1] then best[1].name else "That is me!"
end

-- ─── The camera of the photographer ──────────────────────────────────────────────────

local function photographer(room: any, wings: boolean): any
	local self: any = { yaw = 12, pitch = 5, near = 1, lens = LENS, floor = Film.floor(STAND), back = false }
	local steps = table.clone(NEAR)
	if wings then
		table.insert(steps, 1, WINGS)
	end
	self.steps = #steps
	local now = { yaw = -30, pitch = 12, far = 17, at = 2.6, low = TABLE }
	self.low = TABLE
	local base = CFrame.new(0, self.floor, STAND)
	function self.Step(_: any, dt: number)
		local wanted, share = steps[self.near], 1 - exp(-dt * 8)
		now.yaw += (self.yaw - now.yaw) * share
		now.pitch += (self.pitch - now.pitch) * share
		now.far += (wanted[1] - now.far) * share
		now.at += (wanted[2] - now.at) * share
		now.low += (self.low - now.low) * share
		-- She turns with the camera, but not all the way: one sees her from the side, and still her face.
		self.place = base * CFrame.Angles(0, rad(now.yaw * 0.55), 0) * FRONT
		local camera = workspace.CurrentCamera
		local size = if camera then camera.ViewportSize else V2(568, 320)
		local far = now.far * math.max(1, 1.45 / (size.X / math.max(1, size.Y)))
		self.eye = base
			* CFrame.new(0, now.at, 0)
			* CFrame.Angles(0, rad(now.yaw), 0)
			* CFrame.Angles(rad(-now.pitch), 0, 0)
			* CFrame.new(0, -now.low * far, far)
		if self.head then
			self.head(room.Home * self.eye, far)
		end
	end
	function self.Drag(_: any, way: Vector2)
		self.yaw = math.clamp(self.yaw - way.X * 0.4, -150, 150)
		self.pitch = math.clamp(self.pitch + way.Y * 0.25, -9, 42)
	end
	self:Step(0)
	return self
end

-- ─── What lies over the picture ──────────────────────────────────────────────────────

local function stars(UI: any, many: number, size: number): any
	local list = {}
	for i = 1, many do
		list[i] = UI.Icon("star", { Size = size, LayoutOrder = i })
	end
	return list
end

-- The name of the magazine stands behind her head: big letters in the world, not on the glass.
local function masthead(room: any, colour: Color3): (Instance, (CFrame, number) -> ())
	local place = Instance.new("Part")
	place.Name, place.Anchored, place.CanCollide, place.CanQuery, place.CanTouch =
		"Masthead", true, false, false, false
	place.Transparency, place.Size = 1, Vector3.one * 0.05
	local gui = Instance.new("BillboardGui")
	gui.LightInfluence, gui.AlwaysOnTop = 0, false
	gui.Adornee = place
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.FontFace = Font.new("rbxasset://fonts/families/LuckiestGuy.json")
	label.Text, label.TextScaled, label.TextColor3 = "WOW!", true, colour
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.LineJoinMode =
		Color3.fromRGB(27, 27, 47), 5, Enum.LineJoinMode.Round
	stroke.Parent = label
	label.Parent, gui.Parent = gui, place
	place.Parent = room.folder
	local last = 0
	return place,
		function(eye: CFrame, far: number)
			-- As wide as the picture, at its upper end, some studs behind her.
			local away = far + 2.4
			local camera = workspace.CurrentCamera
			local size = if camera then camera.ViewportSize else V2(568, 320)
			local tall = 2 * away * TAN
			local wide = tall * size.X / math.max(1, size.Y) * 0.8
			if math.abs(wide - last) > 0.05 then
				last = wide
				gui.Size = UDim2.fromScale(wide, tall * 0.42)
			end
			place.CFrame = eye * CFrame.new(0, tall * 0.23, -away)
		end
end

local FRAME = {}

function FRAME.instant(UI: any, name: any): any
	local Make = UI.Make
	local paper = Color3.fromRGB(255, 251, 240)
	local function bar(x: number, y: number, w: number, h: number): any
		return Make("Frame", {
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromScale(w, h),
			BackgroundColor3 = paper,
			BorderSizePixel = 0,
			ZIndex = 2,
		})
	end
	return {
		bar(0, 0, 1, 0.05),
		bar(0, 0, 0.03, 1),
		bar(0.97, 0, 0.03, 1),
		bar(0, 0.8, 1, 0.2),
		UI.Text({
			Text = name,
			Style = "title",
			On = "paper",
			Position = UDim2.fromScale(0.08, 0.815),
			Size = UDim2.fromScale(0.84, 0.15),
			Rotation = -2,
			ZIndex = 3,
		}),
		UI.Text({
			Text = GAME,
			Raw = true,
			Style = "small",
			On = "paper",
			Align = "right",
			AnchorPoint = V2(1, 1),
			Position = UDim2.fromScale(0.965, 0.985),
			Size = UDim2.fromScale(0.4, 0.06),
			ZIndex = 3,
		}),
	}
end

function FRAME.cover(UI: any, name: any, best: { any }): any
	local lines = {}
	for i = 1, math.min(3, #best) do
		local row = best[i]
		-- Left, right, left: beside her, never over her.
		local right = i == 2
		lines[i] = UI.Make("Frame", {
			Name = "Line" .. i,
			BackgroundTransparency = 1,
			AnchorPoint = V2(if right then 1 else 0, 0),
			Position = UDim2.fromScale(if right then 0.97 else 0.03, 0.34 + (i - 1) * 0.17),
			Size = UDim2.fromScale(0.27, 0.16),
			Rotation = if right then 3 else -3,
			Children = {
				UI.Text({
					Text = row.name,
					Style = "head",
					On = "sky",
					Align = if right then "right" else "left",
					Size = UDim2.fromScale(1, 0.62),
				}),
				UI.Row({
					Gap = 1,
					AnchorPoint = V2(if right then 1 else 0, 1),
					Position = UDim2.fromScale(if right then 1 else 0, 1),
					Size = UDim2.fromScale(1, 0.38),
					Align = if right then "right" else "left",
					Children = stars(UI, row.tier, 15),
				}),
			},
		})
	end
	return {
		lines,
		-- The strip over the big letters says where this is.
		UI.Text({
			Text = GAME,
			Raw = true,
			Style = "head",
			On = "sky",
			AnchorPoint = V2(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.008),
			Size = UDim2.fromScale(0.6, 0.07),
			ZIndex = 3,
		}),
		UI.Text({
			Text = name,
			Style = "huge",
			On = "sky",
			AnchorPoint = V2(0.5, 1),
			Position = UDim2.fromScale(0.5, 0.985),
			Size = UDim2.fromScale(0.8, 0.17),
			ZIndex = 3,
		}),
	}
end

function FRAME.card(UI: any, name: any, best: { any }): any
	local Make = UI.Make
	local tier = if best[1] then best[1].tier else 1
	local tint, dark = hex(TIERS[tier]), Color3.fromRGB(40, 30, 78)
	local wide = 0.8
	return {
		Make("Frame", {
			Name = "Card",
			AnchorPoint = CENTRE,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(wide, 0.94),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundTransparency = 1,
			Children = {
				-- One very thick line outside the card hides what is beside it.
				Make("UICorner", { CornerRadius = UDim.new(0, 16) }),
				Make("UIStroke", { Color = dark, Thickness = 900, LineJoinMode = Enum.LineJoinMode.Round }),
				Make("Frame", {
					Name = "Edge",
					AnchorPoint = CENTRE,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, -14, 1, -14),
					BackgroundTransparency = 1,
					Children = {
						Make("UICorner", { CornerRadius = UDim.new(0, 10) }),
						Make("UIStroke", { Color = tint, Thickness = 9 }),
					},
				}),
				UI.Card({
					Name = "Plate",
					Kind = "dark",
					Pad = 4,
					AnchorPoint = V2(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -8),
					Size = UDim2.new(1, -26, 0, 60),
					Children = {
						UI.Text({
							Text = name,
							Style = "head",
							On = "dark",
							Size = UDim2.new(1, 0, 0, 26),
							Wrap = false,
						}),
						UI.Row({
							Gap = 1,
							AnchorPoint = V2(0.5, 1),
							Position = UDim2.fromScale(0.5, 1),
							Size = UDim2.new(1, 0, 0, 20),
							Children = stars(UI, tier, 18),
						}),
					},
				}),
			},
		}),
	}
end

-- ─── The page ────────────────────────────────────────────────────────────────────────

function Shoot.view(UI: any, ctx: any, room: any, look: any, mode: any, leave: () -> ()): any
	local Make, Motion, Stage = UI.Make, UI.Motion, ctx.Stage
	local function peek(live: any): any
		return Live.Untrack(function()
			return live()
		end)
	end
	local best = Shoot.best(look)
	local name = Shoot.title(look, best)
	local save = ctx.Store:Get("profile.HeroStudio")
	local reached = ctx.Store:Get("profile.Worlds.open") or 1

	-- The sky is borrowed; whoever leaves gives it back.
	local before = Stage.Light:Which()
	local sky = Live.Value(0) -- 0: the sky there was
	Live.Cleanup(function()
		if peek(sky) ~= 0 and before then
			Stage.Light:Look(before, 0.5)
		end
		room:Direct(nil)
		room:Pose(nil, "happy", 1)
	end)

	local function film(): any
		local shown = Live.Value(false)
		local show: any
		show = Film.new(ctx, room, look, {
			done = function()
				mode("photo")
			end,
		})
		room:Direct(show)
		local stop = Motion.run(function()
			if show.Title and not peek(shown) then
				shown(true)
			end
			return true
		end)
		Live.Cleanup(function()
			stop()
			show:Stop()
		end)
		local bars = {}
		for i, top in { true, false } do
			local bar = Make("Frame", {
				Name = "Bar",
				AnchorPoint = V2(0, if top then 0 else 1),
				Position = UDim2.fromScale(0, if top then 0 else 1),
				Size = UDim2.fromScale(1, 0),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BorderSizePixel = 0,
				ZIndex = 2,
			})
			Motion.tween(0.5, function(u: number)
				bar.Size = UDim2.fromScale(1, 0.085 * (1 - (1 - u) ^ 3))
			end)
			bars[i] = bar
		end
		return {
			bars,
			Make("TextButton", {
				Name = "SkipShow",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 1,
				On = {
					Activated = function()
						show:Skip()
					end,
				},
			}),
			function()
				if not shown() then
					return nil
				end
				local banner, sticker = UI.Sticker({
					Name = "Star",
					Kind = "dark",
					Shape = "card",
					AnchorPoint = V2(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -30),
					Size = UDim2.fromOffset(300, 74),
					ZIndex = 5,
					Children = {
						UI.Text({
							Text = name,
							Style = "title",
							On = "dark",
							Position = UDim2.fromOffset(10, 5),
							Size = UDim2.new(1, -20, 0, 36),
							Wrap = false,
						}),
						UI.Row({
							Gap = 2,
							Position = UDim2.fromOffset(0, 42),
							Size = UDim2.new(1, 0, 0, 24),
							Children = stars(UI, if best[1] then best[1].tier else 1, 22),
						}),
					},
				})
				local spring = Motion.spring(0, 4.5, 0.34, function(s)
					sticker.swell(s, (1 - s) * -16)
				end)
				spring:To(1)
				return banner
			end,
		}
	end

	local function photo(): any
		local director = photographer(room, look.wear.wings ~= nil)
		room:Direct(director)
		local tray = Live.Value("pose") -- "": none, and the whole picture is seen
		local alone = Live.Value(false) -- Gulp is not in the picture
		local frame = Live.Value("none")
		local pose, face = Live.Value(look.wear.pose or "none"), Live.Value("smile")
		local away = Live.Value(false)
		local flash = Live.Value(1)
		local result = Live.Value(nil :: any)
		local alive = true
		Live.Cleanup(function()
			alive = false
			room:Alone(false)
		end)
		Live.Effect(function()
			local low = LOWER[frame()]
			director.low = if away() or tray() == "" then low else math.max(low, 0) + TABLE
		end)
		local function strike()
			local id = peek(pose)
			room:Pose(if id == "none" then "stand" else id, peek(face), 3600)
		end
		strike()

		local function chip(id: string, icon: any, on: () -> boolean, press: () -> (), order: number): any
			return UI.Round({
				Name = id,
				Icon = icon,
				Size = 46,
				Kind = function()
					return if on() then "main" else "plain"
				end,
				LayoutOrder = order,
				Do = function()
					press()
					Stage.Sound:Play("pop")
				end,
			})
		end
		local TRAYS = {}
		function TRAYS.pose(): { any }
			local list = {
				chip("Pose_none", "hand", function()
					return pose() == "none"
				end, function()
					pose("none")
					strike()
				end, 0),
			}
			-- What she holds and who is with her want to be in the picture.
			for _, one in WITH do
				local slot, id, icon = one[1], one[2], one[3]
				if look.wear[slot] then
					table.insert(
						list,
						chip("Pose_" .. id, icon, function()
							return pose() == id
						end, function()
							pose(id)
							strike()
						end, #list + 1)
					)
				end
			end
			for _, slot in { "pose", "dance" } do
				for _, row in Rows.Slot[slot] do
					if save and Rules.owns(save, row.path) then
						table.insert(
							list,
							chip("Pose_" .. row.id, row.icon, function()
								return pose() == row.id
							end, function()
								pose(row.id)
								strike()
							end, #list + 1)
						)
					end
				end
			end
			return list
		end
		function TRAYS.face(): { any }
			local list = {}
			for i, one in FACES do
				list[i] = UI.Button({
					Name = "Face_" .. one[1],
					Text = one[2],
					Kind = function()
						return if face() == one[1] then "main" else "plain"
					end,
					Size = UDim2.fromOffset(96, 44),
					LayoutOrder = i,
					Do = function()
						face(one[1])
						strike()
						Stage.Sound:Play("pop")
					end,
				})
			end
			return list
		end
		function TRAYS.sky(): { any }
			for i, world in Worlds.List do
				if i <= reached then
					Stage.Sketch(world.id) -- a draft of each, so that a tap changes the sky at once
				end
			end
			local list = {
				chip("Gulp", "hanger", function()
					return not alone()
				end, function()
					alone(not peek(alone))
					room:Alone(peek(alone))
				end, -1),
				chip("Sky_0", "home", function()
					return sky() == 0
				end, function()
					sky(0)
					Stage.Light:Look(before, 0.6)
				end, 0),
			}
			for i, world in Worlds.List do
				if i <= reached then
					list[i + 2] = Make("TextButton", {
						Name = "Sky_" .. i,
						Size = UDim2.fromOffset(46, 46),
						LayoutOrder = i,
						BackgroundColor3 = Color3.new(1, 1, 1),
						On = {
							Activated = function()
								sky(i)
								Stage.Light:Look(world.id, 0.6)
								Stage.Sound:Play("page")
							end,
						},
						Children = {
							Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
							Make("UIGradient", {
								Rotation = 90,
								Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, world.sky.top),
									ColorSequenceKeypoint.new(0.55, world.sky.horizon),
									ColorSequenceKeypoint.new(0.6, world.colours.base),
									ColorSequenceKeypoint.new(1, world.colours.second),
								}),
							}),
							Make("UIStroke", {
								Color = UI.Colours().ink,
								Thickness = function()
									return if sky() == i then 5 else 2.5
								end,
							}),
						},
					})
				end
			end
			return list
		end
		function TRAYS.frame(): { any }
			local list = {}
			for i, one in FRAMES do
				list[i] = chip("Frame_" .. one[1], one[2], function()
					return frame() == one[1]
				end, function()
					frame(one[1])
				end, i)
			end
			return list
		end

		local function snap()
			if peek(away) then
				return
			end
			away(true)
			Stage.Sound:Play("ready")
			local Postcards = ctx:Get("Postcards")
			local Shutter = Postcards and Postcards.Shutter
			task.delay(0.35, function()
				local function took(id: any?)
					if not alive then
						return
					end
					Stage.Sound:Play("click")
					Stage.Buzz("medium")
					Motion.tween(0.45, function(u: number)
						flash(u)
					end)
					task.delay(0.5, function()
						if alive then
							result({ id = id })
						end
					end)
				end
				if alive and Shutter then
					Shutter.Take(took)
				else
					took(nil)
				end
			end)
		end

		local finger: any
		return {
			Make("TextButton", {
				Name = "Look",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 0,
				On = {
					InputBegan = function(input)
						if
							input.UserInputType == Enum.UserInputType.Touch
							or input.UserInputType == Enum.UserInputType.MouseButton1
						then
							finger = input.Position
						end
					end,
					InputChanged = function(input)
						if finger then
							local way = input.Position - finger
							finger = input.Position
							director:Drag(V2(way.X, way.Y))
						end
					end,
					InputEnded = function(input)
						if
							input.UserInputType == Enum.UserInputType.Touch
							or input.UserInputType == Enum.UserInputType.MouseButton1
						then
							finger = nil
						end
					end,
				},
			}),
			-- The frame, and behind her head the name of the magazine.
			function()
				local kind = frame()
				if kind == "cover" then
					local place, follow = masthead(room, hex(TIERS[if best[1] then best[1].tier else 1]))
					director.head = follow
					Live.Cleanup(function()
						director.head = nil
						place:Destroy()
					end)
				end
				return FRAME[kind]
						and Make("Frame", {
							Name = "Frame",
							BackgroundTransparency = 1,
							Size = UDim2.fromScale(1, 1),
							ZIndex = 1,
							Children = FRAME[kind](UI, name, best),
						})
					or nil
			end,
			-- The controls: gone while the picture is taken.
			Make("Frame", {
				Name = "Controls",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 4,
				Visible = function()
					return not away()
				end,
				Children = {
					UI.Round({
						Name = "Back",
						Icon = "hanger",
						Size = 44,
						Kind = "plain",
						Position = UDim2.fromOffset(8, 8),
						Do = leave,
					}),
					UI.Round({
						Name = "Near",
						Icon = "eye",
						Size = 44,
						Kind = "soft",
						AnchorPoint = V2(1, 0),
						Position = UDim2.new(1, -8, 0, 8),
						Do = function()
							director.near = director.near % director.steps + 1
							Stage.Sound:Play("whoosh")
						end,
					}),
					UI.Round({
						Name = "Again",
						Icon = "music",
						Size = 44,
						Kind = "soft",
						AnchorPoint = V2(1, 0),
						Position = UDim2.new(1, -8, 0, 58),
						Do = function()
							mode("film")
						end,
					}),
					(function()
						local list = {}
						for i, one in
							{
								{ "pose", "pose" },
								{ "face", "face" },
								{ "sky", "cloud" },
								{ "frame", "book" },
							}
						do
							list[i] = UI.Round({
								Name = "Tray_" .. one[1],
								Icon = one[2],
								Size = 40,
								Kind = function()
									return if tray() == one[1] then "main" else "plain"
								end,
								Position = UDim2.new(0, 10, 1, -75 - (5 - i) * 46),
								-- The same one again: the table goes, and the whole picture is there.
								Do = function()
									tray(if peek(tray) == one[1] then "" else one[1])
									Stage.Sound:Play("page")
								end,
							})
						end
						return list
					end)(),
					UI.Card({
						Name = "Tray",
						Pad = 4,
						AnchorPoint = V2(0, 1),
						Position = UDim2.new(0, 8, 1, -7),
						Size = UDim2.new(1, -106, 0, 66),
						Visible = function()
							return tray() ~= ""
						end,
						Children = function()
							local list = (TRAYS[tray()] or TRAYS.pose)()
							return Make("ScrollingFrame", {
								Name = "Chips",
								Size = UDim2.fromScale(1, 1),
								BackgroundTransparency = 1,
								ScrollBarThickness = 0,
								ScrollingDirection = Enum.ScrollingDirection.X,
								AutomaticCanvasSize = Enum.AutomaticSize.X,
								CanvasSize = UDim2.new(),
								Children = {
									Make("UIListLayout", {
										FillDirection = Enum.FillDirection.Horizontal,
										VerticalAlignment = Enum.VerticalAlignment.Center,
										SortOrder = Enum.SortOrder.LayoutOrder,
										Padding = UDim.new(0, 6),
									}),
									Make(
										"UIPadding",
										{ PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) }
									),
									list,
								},
							})
						end,
					}),
					UI.Round({
						Name = "Shutter",
						Icon = "camera",
						Size = 76,
						Kind = "main",
						AnchorPoint = V2(1, 1),
						Position = UDim2.new(1, -10, 1, -8),
						Do = snap,
					}),
				},
			}),
			Make("Frame", {
				Name = "Flash",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = flash,
				Active = false,
				ZIndex = 8,
			}),
			function()
				local picture = result()
				if not picture then
					return nil
				end
				local function again()
					result(nil)
					away(false)
				end
				return UI.Card({
					Name = "Taken",
					AnchorPoint = V2(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -12),
					Size = UDim2.fromOffset(if picture.id then 420 else 300, 66),
					ZIndex = 6,
					Children = UI.Row({
						Gap = 10,
						Size = UDim2.fromScale(1, 1),
						Children = {
							picture.id and UI.Button({
								Name = "Photo_Keep",
								Text = "Keep it",
								Icon = "heart",
								Kind = "main",
								Width = 150,
								LayoutOrder = 1,
								Do = function()
									ctx:Get("Postcards").Shutter.Keep(picture.id, function(kept: boolean)
										if kept then
											UI.Toast({
												Text = "Your picture is safe!",
												Icon = "heart",
												Kind = "good",
											})
										end
									end)
								end,
							}),
							UI.Button({
								Name = "Photo_Again",
								Text = "Once more",
								Icon = "camera",
								Kind = if picture.id then "soft" else "main",
								Width = 170,
								LayoutOrder = 2,
								Do = again,
							}),
							UI.Round({ Name = "Photo_Done", Icon = "cross", LayoutOrder = 3, Do = leave }),
						},
					}),
				})
			end,
		}
	end

	return function()
		return if mode() == "film" then film() else photo()
	end
end

return Shoot
