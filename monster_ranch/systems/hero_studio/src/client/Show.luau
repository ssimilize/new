--[[
	Show: the stage on the plaza as everybody sees it: a round stage before Gulp's tongue, a cone of light, and in it a hero who
	turns slowly in the pose she likes. Whoever stands near gets two buttons: up there oneself, and a heart. A heart flies from
	whoever gives it to her. It exists only near by.

	Who stands up there is filmed from close and low, in a slow half circle, and nothing is on the screen but "Step down" and the
	hearts that come in. Her awakening comes by itself: once at the start, and again when a heart arrives and she has breathed.
	Walking off is stepping down.

		Show.start(ctx) -> stop
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.Systems.HeroStudio
local Players = game:GetService("Players")
local Config = require(shared.Config)
local Live = require(ReplicatedStorage.Packages.Live)
local Look = require(shared.Look)
local Spots = require(shared.Spots)

local Gulp = require(script.Parent.Gulp)

local THINGS = { "toon/show_round", "toon/show_lamp", "toon/show_heart" }
for _, name in Gulp.THINGS do
	if name ~= "toon/studio_stage" then
		table.insert(THINGS, name)
	end
end
local EARLY = 40 -- studs before it is seen it is asked for
local STAND = CFrame.new(0, 0.95, 9) -- on the round stage
local LAMP = 15 -- studs over her feet
local BEHIND = 3.4 -- studs: so far behind her the cone meets the floor, for whoever looks. Before her it would bleach her
local LENS, FAR, LOW, EYES = 36, 14.8, 1.4, 2.75 -- degrees; studs away; how high the camera stands and what it looks at
local HALF, ROUND = math.rad(68), 26 -- half of the half circle, and the seconds there and back
local TWIRL, EVERY = 1.5, 8 -- seconds: once around herself, so often
local FLY = 1.15 -- seconds a heart needs
local PATIENCE = 8 -- seconds a hero may take to be made; then the show goes on without waiting
local STEP = 5 -- studs: so far from where one stood is walking off
local FRONT = CFrame.Angles(0, math.pi, 0)

local Show = {}

local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

function Show.start(ctx: any): () -> ()
	local UI, Stage = ctx.UI, ctx.Stage
	local gulp: any, folder: any, hero: any = nil, nil, nil
	local cone: any = nil -- { foot = Attachment, beams }
	local shown = { code = "", user = 0, hearts = 0, awake = 0, here = false, wait = 0 }
	local turn, posed = 0, 0
	local near = false
	local place = Live.Value(0) -- of mine in the row
	local film: any = nil -- while I stand up there
	local hidden: any = nil -- the character of whoever stands up there
	local flying: { any } = {} -- hearts on their way
	local calls: { () -> () } = {}

	-- She is on the stage, so she does not stand beside it as well.
	local function hide(userId: number?)
		if hidden then
			if hidden.human.Parent then
				hidden.human.DisplayDistanceType = hidden.names
			end
			hidden = nil
		end
		local player = userId and Players:GetPlayerByUserId(userId)
		local character = player and player.Character
		local human = character and character:FindFirstChildOfClass("Humanoid")
		if human then
			hidden = { human = human, names = human.DisplayDistanceType, character = character, left = 0 }
			human.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end
	local function unseen(dt: number)
		if hidden then
			hidden.left -= dt
			if hidden.left <= 0 then -- hats arrive late, and the camera of Roblox writes here too
				hidden.left = 0.3
				for _, one in hidden.character:GetDescendants() do
					if one:IsA("BasePart") then
						one.LocalTransparencyModifier = 1
					end
				end
			end
		end
	end

	local function away()
		hide(nil)
		for _, heart in flying do
			if heart.thing then
				ctx.World.Kit:Drop(heart.thing)
			end
		end
		table.clear(flying)
		if hero then
			gulp:Bite()
			hero:Destroy()
			hero = nil
		end
		shown.code, shown.user, shown.here = "", 0, false
	end
	local function clear()
		away()
		if gulp then
			gulp:Destroy()
			for _, key in { "round", "lamp" } do
				ctx.World.Kit:Drop(shown[key])
				shown[key] = nil
			end
			folder:Destroy()
			gulp, folder, cone = nil, nil, nil
		end
	end
	local function build()
		folder = Instance.new("Folder")
		folder.Name = "HeroShow"
		folder.Parent = workspace
		gulp = Gulp.new(ctx, Spots.STAGE, folder, true)
		local feet = Spots.STAGE * STAND
		shown.round = ctx.World.Kit:Put("toon/show_round", feet, { parent = folder, shadow = false })
		shown.lamp = ctx.World.Kit:Put(
			"toon/show_lamp",
			feet * CFrame.new(0, LAMP, 0),
			{ parent = folder, shadow = false }
		)
		local lamp = Instance.new("Part")
		lamp.Name = "ShowLight"
		lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch = true, false, false, false
		lamp.Transparency = 1
		lamp.Size = Vector3.one
		lamp.CFrame = feet * CFrame.new(0, LAMP, 0)
		local light = Instance.new("SpotLight")
		light.Face, light.Angle, light.Range, light.Brightness = Enum.NormalId.Bottom, 40, 24, 2.2
		light.Color = Color3.fromRGB(255, 236, 196)
		light.Parent = lamp
		-- The cone: a wide pale one, and a narrow bright one in it.
		local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
		top.Position, bottom.Position = Vector3.new(0, -0.6, 0), Vector3.new(0, -LAMP - 1.2, 0)
		top.Parent, bottom.Parent = lamp, lamp
		cone = { foot = bottom, beams = {} }
		for i, wide in { 9.6, 6 } do
			local beam = Instance.new("Beam")
			beam.Name = "Cone"
			beam.Attachment0, beam.Attachment1 = top, bottom
			beam.Width0, beam.Width1 = wide * 0.16, wide
			beam.FaceCamera = true
			beam.Segments = 1
			beam.Color = ColorSequence.new(Color3.fromRGB(255, 246, 190), Color3.fromRGB(255, 226, 130))
			beam.LightEmission, beam.LightInfluence = 0.35, 0
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.3),
				NumberSequenceKeypoint.new(0.75, 0.68),
				NumberSequenceKeypoint.new(1, 1),
			})
			beam.Parent = lamp
			cone.beams[i] = beam
		end
		lamp.Parent = folder
	end
	-- The light stands behind her from wherever one looks, and is out while she shines herself.
	local function light(eye: Vector3)
		local feet = (Spots.STAGE * STAND).Position
		local way = (feet - eye) * Vector3.new(1, 0, 1)
		way = if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
		cone.foot.WorldPosition = feet + way * BEHIND - Vector3.yAxis * 1.2
		local on = not (hero and hero.Lift > 0.15)
		for _, beam in cone.beams do
			if beam.Enabled ~= on then
				beam.Enabled = on
			end
		end
	end

	-- A heart goes from the hand that gives it to her heart, in a bow.
	local function throw(userId: number?, late: number)
		local player = userId and Players:GetPlayerByUserId(userId)
		local root = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local side = if #flying % 2 == 0 then 1 else -1
		local from = if root
			then root.Position + Vector3.new(0, 1.5, 0)
			else (Spots.STAGE * CFrame.new(side * 11, 2, 19)).Position
		table.insert(flying, { from = from, time = -late, side = side * (1 + #flying % 3) })
	end

	-- What the server says about the stage, as pictures.
	local function sync(stage: any)
		if not stage then
			away()
			return
		end
		if stage.user ~= shown.user or stage.code ~= shown.code then
			local look = Look.read(stage.code) or Look.first(1)
			local dress = Look.dress(look)
			local mine = stage.user == ctx.Player.UserId
			if hero and stage.user == shown.user then
				hero:Look(dress)
			else
				away()
				local Hero = require(ctx.Player.PlayerScripts.Core.Hero)
				hero = Hero.New({
					look = dress,
					parent = workspace,
					own = mine,
					detail = if mine then "own" else "far",
					stage = Stage,
				})
				hero.Floor = (Spots.STAGE * STAND).Position.Y
				shown.wait = PATIENCE
				shown.hearts, shown.awake = stage.hearts, stage.awake
			end
			if shown.aura then
				shown.aura:Stop()
			end
			shown.aura = dress.effects.aura and hero:Effect(dress.effects.aura, true) or nil
			shown.pose = dress.pose or "star"
			shown.awakening = dress.effects.awakening
			shown.user, shown.code = stage.user, stage.code
			posed = 0
		end
		for n = 1, math.min(3, stage.hearts - shown.hearts) do
			for i = 0, 2 do
				throw(if n == 1 then stage.from else nil, (n - 1) * 0.35 + i * 0.16)
			end
		end
		if stage.awake > shown.awake and shown.awakening then
			hero:Awaken(shown.awakening, { film = false })
			posed = 8
		end
		shown.hearts, shown.awake = stage.hearts, stage.awake
	end

	-- She is made in the background, a slice in every frame. Until then her player is seen where the player stands.
	local function arrive(dt: number)
		if hero and not shown.here then
			shown.wait -= dt
			if hero:Ready() or shown.wait <= 0 then
				shown.here = true
				hide(shown.user)
				gulp:Spit()
				Stage.Fx:Burst("stars", Spots.STAGE * STAND * CFrame.new(0, 3, 0), { size = 1.2 })
				Stage.Sound:Play("cheer", { at = Spots.STAGE.Position })
			end
		end
	end

	-- A heart has arrived.
	local shone = 0
	local function shine()
		if film and shown.awakening and os.clock() - shone > Config.SHINE + 1 then
			shone = os.clock()
			task.spawn(function()
				ctx.Net:Request("Shine")
			end)
		end
	end
	local function loved()
		if posed < 1 or posed == math.huge then
			gulp:Love()
			Stage.Sound:Play("star", { at = Spots.STAGE.Position })
			hero:Face("joy", 1.5)
			hero:Pose("cheer")
			posed = 1.4
		end
		Stage.Fx:Burst("hearts", Spots.STAGE * STAND * CFrame.new(0, 3.4, 0), { size = 0.6 })
		shine()
	end
	local function hearts(dt: number)
		local goal = (Spots.STAGE * STAND * CFrame.new(0, 2.9, 0)).Position
		local eye = workspace.CurrentCamera.CFrame.Position
		for i = #flying, 1, -1 do
			local heart = flying[i]
			heart.time += dt
			local u = heart.time / FLY
			if u >= 1 then
				ctx.World.Kit:Drop(heart.thing)
				table.remove(flying, i)
				loved()
			elseif u > 0 then
				heart.thing = heart.thing
					or ctx.World.Kit:Put(
						"toon/show_heart",
						CFrame.new(heart.from),
						{ parent = folder, shadow = false }
					)
				local way = goal - heart.from
				local aside = way:Cross(Vector3.yAxis)
				aside = if aside.Magnitude > 0.1 then aside.Unit else Vector3.xAxis
				local at = heart.from:Lerp(goal, u * u * (3 - 2 * u))
					+ Vector3.yAxis * (math.sin(u * math.pi) * (1.5 + 0.4 * heart.side))
					+ aside * (math.sin(u * math.pi) * 0.7 * heart.side)
				heart.thing:PivotTo(
					CFrame.lookAt(at, eye)
						* FRONT
						* CFrame.Angles(0, 0, math.sin(heart.time * 9 + heart.side) * 0.3)
				)
			end
		end
	end

	local function ask(action: string, payload: any?, done: ((any) -> ())?)
		task.spawn(function()
			local fine, answer = ctx.Net:Request(action, payload)
			if not fine then
				if type(answer) == "string" then
					UI.Toast({ Text = answer, Icon = "heart", Kind = "info" })
				end
			elseif done then
				done(answer)
			end
		end)
	end
	-- The buttons are on the screen only while somebody stands here: the HUD keeps the place of whatever it has.
	local remove: any = nil
	local function buttons(on: boolean)
		if not on then
			if remove then
				remove()
				remove = nil
			end
			return
		end
		remove = remove
			or UI.Hud:Add({
				id = "hero_show",
				slot = "right",
				order = 0,
				modes = { "ranch" },
				build = function()
					local stage = ctx:Use("global.HeroStudio.stage")
					local function mine(): boolean
						local now = stage()
						return now and now.user == ctx.Player.UserId or false
					end
					local function badge(): any
						local now = stage()
						return now and now.hearts > 0 and now.hearts or nil
					end
					local function round(props: any): any
						local order, shown = props.LayoutOrder, props.Visible
						props.LayoutOrder, props.Visible = nil, nil
						props.Size, props.Named = 46, true
						props.AnchorPoint = Vector2.new(0.5, 0)
						props.Position = UDim2.fromScale(0.5, 0)
						return UI.Make("Frame", {
							Name = props.Name .. "Cell",
							BackgroundTransparency = 1,
							LayoutOrder = order,
							Visible = if shown == nil then true else shown,
							Children = { UI.Round(props) },
						})
					end
					return UI.Make("Frame", {
						Name = "HeroShowButtons",
						BackgroundTransparency = 1,
						Size = UDim2.fromOffset(132, 62), -- fixed: the HUD makes room by it
						Children = {
							UI.Make("UIGridLayout", {
								CellSize = UDim2.fromOffset(60, 62),
								CellPadding = UDim2.fromOffset(10, 8),
								FillDirectionMaxCells = 2,
								HorizontalAlignment = Enum.HorizontalAlignment.Right,
								SortOrder = Enum.SortOrder.LayoutOrder,
							}),
							round({
								Name = "ShowMe",
								Text = function()
									return if place() > 1 then "Almost!" else "Show me!"
								end,
								Icon = "star",
								Kind = "main",
								LayoutOrder = 1,
								Do = function()
									local on = peek(place) == 0
									ask("Show", { on = on }, function(answer)
										place(answer.place)
									end)
								end,
							}),
							round({
								Name = "ShowLove",
								Text = "Heart",
								Icon = "heart",
								Kind = "good",
								LayoutOrder = 2,
								Visible = function()
									return stage() and not mine() or false
								end,
								Badge = badge,
								Do = function()
									local now = peek(stage)
									if now then
										ask("Love", { user = now.user })
									end
								end,
							}),
						},
					})
				end,
			})
	end

	-- ─── Up there oneself ────────────────────────────────────────────────────────────

	local seconds = 0
	local function swing(): number
		return math.sin(seconds / ROUND * math.pi * 2) * HALF
	end
	local function down()
		if film then
			film.handle:Release(0.9)
			film.clear()
			UI.Hud:Only("hero_show", nil)
			film = nil
		end
	end
	local function leave()
		place(0)
		task.spawn(function()
			ctx.Net:Request("Show", { on = false })
		end)
	end
	local function climb(root: any)
		local clears = {}
		seconds, shone = 0, os.clock() - Config.SHINE + 3.5
		film = { from = root.Position }
		film.clear = function()
			for _, clear_ in clears do
				clear_()
			end
		end
		UI.Hud:Only("hero_show", { "hero_show_down", "hero_show_hearts" })
		table.insert(
			clears,
			UI.Hud:Add({
				id = "hero_show_down",
				slot = "bottom",
				order = 0,
				build = function()
					return UI.Button({
						Name = "ShowDown",
						Text = "Step down",
						Kind = "plain",
						Big = "small",
						Width = 132,
						Do = leave,
					})
				end,
			})
		)
		table.insert(
			clears,
			UI.Hud:Add({
				id = "hero_show_hearts",
				slot = "top",
				order = 0,
				build = function()
					local stage = ctx:Use("global.HeroStudio.stage")
					return UI.Row({
						Name = "ShowHearts",
						Gap = 4,
						Size = UDim2.fromOffset(110, 40),
						Children = {
							UI.Icon("heart", { Size = 38, LayoutOrder = 1 }),
							UI.Text({
								Name = "Count",
								Text = function()
									local now = stage()
									return tostring(now and now.hearts or 0)
								end,
								Raw = true,
								Style = "title",
								On = "sky",
								Align = "left",
								Size = UDim2.fromOffset(60, 38),
								LayoutOrder = 2,
							}),
						},
					})
				end,
			})
		)
		film.handle = Stage.Camera:Take({
			name = "HeroShow",
			priority = 13, -- under the studio and the postcards
			blend = 0.9,
			step = function()
				local feet = Spots.STAGE * STAND
				local way = swing()
				local eye = feet * CFrame.Angles(0, way, 0) * CFrame.new(0, LOW, FAR)
				return CFrame.lookAt(eye.Position, (feet * CFrame.new(0, EYES, 0)).Position), LENS
			end,
		})
	end
	table.insert(calls, function()
		down()
		buttons(false)
	end)

	table.insert(
		calls,
		ctx:OnStep(function(dt)
			local camera = workspace.CurrentCamera
			local character = ctx.Player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local far = if camera
				then (camera.CFrame.Position - Spots.STAGE.Position).Magnitude
				else math.huge
			local by = if root then (root.Position - Spots.STAGE.Position).Magnitude else math.huge
			local stage = ctx.Store:Get("global.HeroStudio.stage")
			far = math.min(far, by)
			if far < Spots.SEEN + EARLY then
				ctx.World.Kit:Expect(THINGS)
			end
			if far > Spots.SEEN then
				if gulp then
					clear()
				end
			else
				if not gulp then
					build()
				end
				sync(stage)
				arrive(dt)
			end
			local mine = stage and stage.user == ctx.Player.UserId and shown.here and root ~= nil
			if mine and not film then
				climb(root)
			elseif film and not mine then
				place(0)
				down()
			end
			local close = by < Spots.NEAR and not film
			if close ~= near then
				near = close
				buttons(close)
			end
			-- Whoever walks away gives the place to the next one.
			if film then
				seconds += dt
				shine()
				if (root.Position - film.from).Magnitude > STEP and not film.left then
					film.left = true
					leave()
				end
			elseif by > Spots.NEAR and peek(place) > 0 then
				leave()
			end
			unseen(dt)
			if hero then
				hearts(dt)
			end
			if gulp and camera then
				light(camera.CFrame.Position)
			end
			if gulp then
				-- It looks at whoever comes, else at the hero.
				local head = (Spots.STAGE * STAND * CFrame.new(0, 4.4, 0)).Position
				gulp:Step(
					dt,
					if root and by < 40 and (turn % 5) < 2.5 or not hero
						then (if root then root.Position else head)
						else head
				)
			end
			if hero then
				if film then
					-- Her face stays in the picture; now and then she turns once, for what is on her back.
					local u = math.clamp((seconds % EVERY - EVERY + TWIRL) / TWIRL, 0, 1)
					turn = swing() * 0.7 + u * u * (3 - 2 * u) * math.pi * 2
				else
					turn += dt * 0.7
				end
				posed -= dt
				if posed <= 0 then
					hero:Pose(shown.pose)
					posed = math.huge
				end
				hero:Place(Spots.STAGE * STAND * FRONT * CFrame.Angles(0, turn, 0))
				hero:Step(dt)
			end
		end, { name = "Show" })
	)

	return function()
		for _, call in calls do
			call()
		end
		clear()
	end
end

return Show
