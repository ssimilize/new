--[[
	Screen: the Crow Screen. At six in the evening the bed sheet in the south-east lights up and shows what was done in the meadows today
	(shared/Film, server/Reel): three, two, one, a scene for each, and at the end whoever sits before it. Twelve pictures a second, it
	flickers and rattles; the birds and the scarecrow watch it. Who is in the land but not there sees a pin. No text but the players' names.

	  Screen.new(ctx) -> screen      screen:Step(dt, at, near)
	  screen.view                    what is built while it runs and somebody is near enough: { stage, part, index, .. } | nil, for specs
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Film = require(ReplicatedStorage.Systems.Toon.Film)
local Stagelet = require(script.Parent.Stagelet)

local SCALE = 1.3 -- of the row of the sheet
local WIDE, TALL = 45, 26 -- studs
local DOTS = 14 -- a stud
local OUT = 2.1 -- studs before the folds
local FROM, SHOWS = -math.pi * 0.75, 300 -- where the sheet looks; how far away it is still built
local HEARS = 110
local PAPER, INK, WARM =
	Color3.fromRGB(255, 246, 222), Color3.fromRGB(58, 40, 44), Color3.fromRGB(255, 238, 206)
local HILL, MEADOW = Color3.fromRGB(240, 222, 178), Color3.fromRGB(226, 200, 150)
local MOST = 5 -- players in the last scene
local V3, V2 = Vector3.new, Vector2.new
local ROWS = { bird = 5, scarecrow = 0 } -- how high they hop

local Screen = {}
Screen.__index = Screen

function Screen.new(ctx: any): any
	return setmetatable({
		ctx = ctx,
		Land = ctx:Get("Land"),
		view = nil :: any,
		mark = nil :: any,
		rows = nil :: any,
		hop = 0,
		time = 0,
	}, Screen)
end

local function round(parent: UDim?): any
	return { CornerRadius = parent or UDim.new(1, 0) }
end

-- The picture on the sheet: paper, two hills, the stage, what is drawn over it.
function Screen:_paint(board: any, view: any): any
	local UI = self.ctx.UI
	local Make = UI.Make
	local function keep(name: string)
		return function(instance)
			view[name] = instance
		end
	end
	return UI.Mount(board, function()
		local rings = {}
		for i = 1, 3 do
			rings[i] = Make("Frame", {
				Name = "Ring" .. i,
				AnchorPoint = V2(0.5, 0.5),
				BackgroundTransparency = 1,
				Visible = false,
				ZIndex = 4,
				Ref = keep("ring" .. i),
				Children = {
					Make("UICorner", round()),
					Make(
						"UIStroke",
						{ Color = INK, Thickness = 5, Transparency = 0.25, Ref = keep("line" .. i) }
					),
				},
			})
		end
		return Make("SurfaceGui", {
			Name = "CrowScreen",
			Face = Enum.NormalId.Front,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			PixelsPerStud = DOTS,
			LightInfluence = 0,
			Brightness = 1.25,
			MaxDistance = SHOWS + 60,
			ClipsDescendants = true,
			Children = {
				Make("Frame", {
					Name = "Paper",
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = PAPER,
					ClipsDescendants = true,
					Children = {
						Make("UICorner", round(UDim.new(0, 26))),
						Make("Frame", {
							Name = "Hill",
							AnchorPoint = V2(0.5, 0),
							Position = UDim2.fromScale(0.24, 0.6),
							Size = UDim2.fromScale(0.9, 1.1),
							BackgroundColor3 = HILL,
							Children = { Make("UICorner", round()) },
						}),
						Make("Frame", {
							Name = "Meadow",
							AnchorPoint = V2(0.5, 0),
							Position = UDim2.fromScale(0.62, Film.FLOOR - 0.06),
							Size = UDim2.fromScale(1.8, 1.4),
							BackgroundColor3 = MEADOW,
							Children = { Make("UICorner", round()) },
						}),
						Make("ViewportFrame", {
							Name = "Stage",
							Size = UDim2.fromScale(1, 1),
							Ambient = Color3.fromRGB(198, 188, 186),
							LightColor = Color3.fromRGB(255, 248, 232),
							LightDirection = V3(-0.4, -0.8, -0.7),
							ImageColor3 = WARM,
							ZIndex = 3,
							Ref = keep("frame"),
						}),
						rings,
						UI.Icon("heart", {
							Name = "Heart",
							Size = UDim2.fromScale(0.14, 0.24),
							AnchorPoint = V2(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.32),
							Visible = false,
							ZIndex = 5,
							Ref = keep("heart"),
						}),
						UI.Text({
							Name = "Who",
							Text = "",
							Raw = true,
							Style = "title",
							On = "paper",
							Scale = 1.6,
							AnchorPoint = V2(0.5, 1),
							Position = UDim2.fromScale(0.5, 0.985),
							Size = UDim2.fromScale(0.8, 0.12),
							ZIndex = 6,
							Ref = keep("who"),
						}),
						Make("Frame", {
							Name = "Leader",
							Size = UDim2.fromScale(1, 1),
							BackgroundColor3 = PAPER,
							Visible = false,
							ZIndex = 7,
							Ref = keep("leader"),
							Children = {
								Make("Frame", {
									Name = "Across",
									AnchorPoint = V2(0, 0.5),
									Position = UDim2.fromScale(0, 0.5),
									Size = UDim2.new(1, 0, 0, 4),
									BackgroundColor3 = INK,
									BackgroundTransparency = 0.5,
								}),
								Make("Frame", {
									Name = "Hand",
									AnchorPoint = V2(0.5, 0.5),
									Position = UDim2.fromScale(0.5, 0.5),
									Size = UDim2.new(0, 6, 1.9, 0),
									BackgroundColor3 = INK,
									BackgroundTransparency = 0.35,
									Ref = keep("hand"),
								}),
								Make("Frame", {
									Name = "Round",
									AnchorPoint = V2(0.5, 0.5),
									Position = UDim2.fromScale(0.5, 0.5),
									Size = UDim2.fromOffset(250, 250),
									BackgroundColor3 = PAPER,
									ZIndex = 2,
									Children = {
										Make("UICorner", round()),
										Make("UIStroke", { Color = INK, Thickness = 9 }),
										UI.Text({
											Name = "Count",
											Text = "",
											Raw = true,
											Style = "title",
											On = "paper",
											Scale = 6,
											AnchorPoint = V2(0.5, 0.5),
											Position = UDim2.fromScale(0.5, 0.5),
											Size = UDim2.fromScale(1, 1),
											ZIndex = 3,
											Ref = keep("count"),
										}),
									},
								}),
							},
						}),
						Make("Frame", { -- a scratch on the film
							Name = "Scratch",
							Size = UDim2.new(0, 2, 1, 0),
							BackgroundColor3 = INK,
							BackgroundTransparency = 0.7,
							ZIndex = 8,
							Ref = keep("scratch"),
						}),
						Make("Frame", { -- flicker, and from scene to scene through the dark
							Name = "Dark",
							Size = UDim2.fromScale(1, 1),
							BackgroundColor3 = INK,
							ZIndex = 9,
							Ref = keep("dark"),
							Children = { Make("UICorner", round(UDim.new(0, 26))) },
						}),
					},
				}),
			},
		})
	end)
end

function Screen:_open(film: any)
	local board = Instance.new("Part")
	board.Name = "CrowScreen"
	board.Anchored, board.CanCollide, board.CanQuery, board.CanTouch, board.CastShadow =
		true, false, false, false, false
	board.Transparency = 1
	board.Size = V3(WIDE, TALL, 0.05)
	local out = V3(math.sin(FROM), 0, math.cos(FROM))
	local at = V3(Film.AT.x, self.Land:Floor(Film.AT.x, Film.AT.z) + 15.9 * SCALE, Film.AT.z) + out * OUT
	board.CFrame = CFrame.lookAt(at, at + out)
	board.Parent = workspace
	local light = Instance.new("SpotLight")
	light.Face, light.Angle, light.Range, light.Brightness = Enum.NormalId.Front, 130, 60, 0
	light.Color = WARM
	light.Parent = board
	local view: any =
		{ film = film, board = board, light = light, part = nil, index = -1, last = -1, share = 0 }
	view.stop = self:_paint(board, view)
	view.stage = Stagelet.new(self.ctx, view.frame, WIDE / TALL)
	view.off = self.ctx.Bin:Add(function() -- the place closes while it runs
		view.off = nil
		self:_close()
	end)
	self.view = view
end

function Screen:_close()
	local view = self.view
	if not view then
		return
	end
	self.view = nil
	view.stage:Clear()
	view.stop()
	view.board:Destroy()
	self:_watch(nil)
end

-- Who sits before it now: the nearest first, I among them.
function Screen:_sits(): { any }
	local ctx = self.ctx
	local Mount, Big = ctx:Get("Mount"), ctx:Get("Big")
	local list = {}
	for _, row in ctx.Store:Get("global.Mount.riders") or {} do
		local seen = row.line and not row.foot and Mount:Seen(row.user)
		if seen then
			local dx, dz = seen.at.X - Film.AT.x, seen.at.Z - Film.AT.z
			local far = dx * dx + dz * dz
			if far < Film.SEES * Film.SEES then
				table.insert(list, {
					what = "end",
					user = row.user,
					line = row.line,
					stuff = row.stuff,
					coat = row.coat or nil,
					size = Big:Size(row.key) or 0,
					far = if row.user == ctx.Player.UserId then -1 else far,
				})
			end
		end
	end
	table.sort(list, function(a, b)
		return a.far < b.far
	end)
	for i = #list, MOST + 1, -1 do
		list[i] = nil
	end
	return list
end

function Screen:_turn(view: any, part: string, index: number)
	view.part, view.index, view.last = part, index, -1
	local scenes = view.film.scenes
	local Critters = self.ctx.Critters
	if part == "leader" then
		view.cast = { scenes[1] }
		view.stage:Cast(view.cast)
	elseif part == "scene" then
		if index > 1 or #view.stage.pets == 0 then
			view.cast = { scenes[index] }
			view.stage:Cast(view.cast)
		end
	else
		view.cast = self:_sits()
		view.stage:Cast(view.cast)
	end
	local soon = part == "scene" and scenes[index + 1]
	if soon then
		Critters.Preload(soon.line, soon.size + 1, soon.stuff) -- who plays next is made while this one runs
	end
	view.leader.Visible = part == "leader"
	view.who.Text = if part == "scene" then scenes[index].name else ""
end

-- One picture of the film.
function Screen:_shoot(view: any, share: number, frame: number)
	local part = view.part
	local flicker = math.noise(frame * 0.73, 4.1) -- -0.5 .. 0.5
	local fade = if part == "leader"
		then math.clamp((share - 0.96) / 0.04, 0, 1)
		else math.max(1 - share / 0.05, (share - 0.955) / 0.045, 0)
	view.dark.BackgroundTransparency = math.clamp(0.95 + flicker * 0.07 - fade, 0, 1)
	view.light.Brightness = (1.7 + flicker * 0.7) * (1 - 0.8 * fade)
	view.scratch.Visible = frame % 7 < 2
	view.scratch.Position = UDim2.fromScale(0.5 + math.noise(math.floor(frame / 7) * 3.7, 0.5), 0)
	if part == "leader" then
		view.count.Text = tostring(3 - math.min(2, math.floor(share * 3)))
		view.hand.Rotation = share * 3 % 1 * 360
	end
	local scene = view.cast[1]
	local picture = Film.pose(
		if scene then scene.what else "end",
		if part == "leader" then 0 else share,
		if scene then Film.TALL[scene.size + 1] else 0.2,
		#view.cast
	)
	if part == "end" then -- each as large as she is, the largest a little smaller so that all have room
		for i, one in view.cast do
			picture.pets[i][3] = Film.TALL[one.size + 1]
		end
	end
	view.stage:Show(picture, if part == "end" then -1 else 1)
	for i = 1, 3 do
		local ring, now = view["ring" .. i], picture.rings[i]
		ring.Visible = now ~= nil
		if now then
			ring.Position = UDim2.fromScale(now[1], now[2])
			ring.Size = UDim2.fromScale(now[3] * TALL / WIDE, now[3])
			view["line" .. i].Transparency = math.clamp(now[3], 0.1, 0.95)
		end
	end
	local heart = picture.heart
	view.heart.Visible = heart ~= nil
	if heart then
		local beat = heart * (1 + 0.12 * math.sin(frame * 0.8))
		view.heart.Size = UDim2.fromScale(0.13 * beat, 0.13 * beat * WIDE / TALL)
	end
end

function Screen:_sounds(view: any, share: number, frame: number, at: Vector3)
	local before = view.last
	view.last = share
	local there = view.board.Position
	if (at - there).Magnitude > HEARS then
		return
	end
	local Sound = self.ctx.Stage.Sound
	if frame % 3 == 0 then
		Sound:Play("tick", { at = there, volume = 0.16, pitch = 0.8 + 0.1 * (frame % 2) })
	end
	if view.part == "leader" then
		if math.floor(share * 3) ~= math.floor(before * 3) then
			Sound:Play("count", { at = there, volume = 0.6 })
		end
		return
	elseif view.part == "end" then
		if before < 0.5 and share >= 0.5 then
			Sound:Play("cheer", { at = there, volume = 0.7 })
			self.ctx.Stage.Fx:Burst("stars", there, { size = 8 })
			self.hop = 1
		end
		return
	end
	for _, key in Film.KEYS[view.cast[1].what] or {} do
		if before < key[1] and share >= key[1] and share < key[1] + 0.1 then
			Sound:Play(key[2], { at = there, volume = 0.55, pitch = key[3] })
			self.hop = 1
		end
	end
end

-- The birds and the scarecrow of this corner turn to it, and hop when something happens.
function Screen:_watch(view: any)
	if not self.rows then
		self.rows = {}
		for _, row in self.Land:All("toon") do
			local kind = string.match(row.recipe, "^toon/(%w+)$")
			local dx, dz = row.x - Film.AT.x, row.z - Film.AT.z
			if kind and ROWS[kind] and dx * dx + dz * dz < 80 * 80 then
				table.insert(self.rows, { row = row, high = ROWS[kind], bird = kind == "bird" })
			end
		end
	end
	for i, one in self.rows do
		local row = one.row
		if view then
			local x, z = row.x, row.z
			local turn, roll = 0, 0
			if one.bird then
				turn = math.atan2(Film.AT.x - x, Film.AT.z - z) - (row.r or 0)
			else
				roll = 0.05 * math.sin(self.time * 2.2)
			end
			local hop = one.high * math.abs(math.sin(self.hop * math.pi * 2 + i)) * self.hop
			local foot = self.Land:Floor(x, z)
			self.Land:Lay(
				row,
				CFrame.new(x, foot + hop, z) * CFrame.Angles(0, turn, roll) * CFrame.new(-x, -foot, -z)
			)
		else
			self.Land:Lay(row, nil)
		end
	end
end

function Screen:_pin(film: any, left: number, far: number, here: boolean)
	local Hud = self.ctx:Get("Hud")
	local want = Hud ~= nil and here and film ~= nil and left > 12 and far > Film.SEES
	if want and not self.mark then
		self.mark = Hud:Mark("crow", {
			icon = "camera",
			x = Film.AT.x,
			z = Film.AT.z,
			up = 48,
			order = 6,
		})
	elseif not want and self.mark then
		self.mark()
		self.mark = nil
	end
end

function Screen:Step(dt: number, at: Vector3, here: boolean)
	self.time += dt
	self.hop = math.max(0, self.hop - dt * 1.4)
	local film = self.ctx.Store:Get("global.Toon.film") or nil
	local now = self.ctx:Now()
	local far = V3(at.X - Film.AT.x, 0, at.Z - Film.AT.z).Magnitude
	local part, index, share = nil, 0, 0
	if film then
		part, index, share = Film.now(film, now)
	end
	self:_pin(part and film, if film then film.at + Film.long(film) - now else 0, far, here)
	if not part or far > SHOWS then
		self:_close()
		return
	end
	if self.view and self.view.film.at ~= film.at then
		self:_close()
	end
	if not self.view then
		self:_open(film)
	end
	local view = self.view
	local frame = math.floor(now * Film.RATE)
	self:_watch(view)
	if view.shot == frame then
		return
	end
	view.shot = frame
	if view.part ~= part or view.index ~= index then
		self:_turn(view, part, index)
	end
	self:_shoot(view, share, frame)
	self:_sounds(view, share, frame, at)
end

return Screen
