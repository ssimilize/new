--[[
	Show: the stage on the plaza as everybody sees it: Gulp with its round floor, a cone of light, and on its tongue a hero who turns
	slowly in the pose she likes. Whoever stands near gets two buttons: up there oneself, and a heart. It exists only near by.

		Show.start(ctx) -> stop
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.Systems.HeroStudio
local Live = require(ReplicatedStorage.Packages.Live)
local Look = require(shared.Look)
local Spots = require(shared.Spots)

local Gulp = require(script.Parent.Gulp)

local STAND = CFrame.new(0, 0.58, 5) -- on the tongue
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
	local shown = { code = "", user = 0, hearts = 0, awake = 0 }
	local turn, posed = 0, 0
	local near = false
	local place = Live.Value(0) -- of mine in the row
	local calls: { () -> () } = {}

	local function away()
		if hero then
			gulp:Bite()
			hero:Destroy()
			hero = nil
		end
		shown.code, shown.user = "", 0
	end
	local function clear()
		away()
		if gulp then
			gulp:Destroy()
			folder:Destroy()
			gulp, folder = nil, nil
		end
	end
	local function build()
		folder = Instance.new("Folder")
		folder.Name = "HeroShow"
		folder.Parent = workspace
		gulp = Gulp.new(ctx, Spots.STAGE, folder)
		local lamp = Instance.new("Part")
		lamp.Name = "ShowLight"
		lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch = true, false, false, false
		lamp.Transparency = 1
		lamp.Size = Vector3.one
		lamp.CFrame = Spots.STAGE * CFrame.new(0, 17, 8) * CFrame.Angles(math.rad(-12), 0, 0)
		local light = Instance.new("SpotLight")
		light.Face, light.Angle, light.Range, light.Brightness = Enum.NormalId.Bottom, 46, 24, 2.2
		light.Color = Color3.fromRGB(255, 236, 196)
		light.Parent = lamp
		lamp.Parent = folder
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
				gulp:Spit()
				Stage.Fx:Burst("stars", Spots.STAGE * CFrame.new(0, 3, 5), { size = 1.2 })
				Stage.Sound:Play("cheer", { at = Spots.STAGE.Position })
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
		if stage.hearts > shown.hearts then
			gulp:Love()
			Stage.Fx:Burst("hearts", Spots.STAGE * CFrame.new(0, 5, 5), { size = 1.3 })
			Stage.Sound:Play("star", { at = Spots.STAGE.Position })
			hero:Face("joy", 1.5)
			hero:Pose("cheer")
			posed = 1.4
		end
		if stage.awake > shown.awake and shown.awakening then
			hero:Awaken(shown.awakening, { film = false })
			posed = 8
		end
		shown.hearts, shown.awake = stage.hearts, stage.awake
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
						Size = UDim2.fromOffset(132, 134), -- fixed: the HUD makes room by it; two by two ends above the jump button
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
									return if mine()
										then "Down"
										elseif place() > 1 then "Next!"
										else "Show me!"
								end,
								Icon = "star",
								Kind = function()
									return if mine() then "soft" else "main"
								end,
								LayoutOrder = 1,
								Do = function()
									local on = not (peek(mine) or peek(place) > 0)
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
							round({
								Name = "ShowShine",
								Text = "Shine!",
								Icon = "bolt",
								Kind = "main",
								LayoutOrder = 3,
								Visible = mine,
								Badge = badge,
								Do = function()
									ask("Shine")
								end,
							}),
							round({
								Name = "ShowPhoto",
								Text = "Photo",
								Icon = "camera",
								Kind = "soft",
								LayoutOrder = 4,
								Visible = function()
									return ctx:Get("Postcards") ~= nil
								end,
								Do = function()
									ctx:Get("Postcards"):OpenMore()
								end,
							}),
						},
					})
				end,
			})
	end
	table.insert(calls, function()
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
			if far > Spots.SEEN then
				if gulp then
					clear()
				end
			else
				if not gulp then
					build()
				end
				sync(stage)
			end
			local close = by < Spots.NEAR
			if close ~= near then
				near = close
				buttons(close)
				-- Whoever walks away gives the place to the next one.
				if not close and peek(place) > 0 then
					place(0)
					task.spawn(function()
						ctx.Net:Request("Show", { on = false })
					end)
				end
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
				turn += dt * 0.7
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
