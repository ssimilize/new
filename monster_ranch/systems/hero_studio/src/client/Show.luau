--[[
	Show: the stage on the plaza as everybody sees it: a round floor with lamps, a cone of light, and on it a hero who turns
	slowly in the pose she likes. Whoever stands near gets two buttons: up there oneself, and a heart. It exists only near by.

		Show.start(ctx) -> stop
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.Systems.HeroStudio
local Live = require(ReplicatedStorage.Packages.Live)
local Look = require(shared.Look)
local Spots = require(shared.Spots)

local THING = "toon/studio_stage"
local SCALE = 0.62
local FLOOR = 0.58 * SCALE
local FRONT = CFrame.Angles(0, math.pi, 0)

local Show = {}

local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

function Show.start(ctx: any): () -> ()
	local UI, Stage = ctx.UI, ctx.Stage
	local floor: any, lamp: any, hero: any = nil, nil, nil
	local shown = { code = "", user = 0, hearts = 0, awake = 0 }
	local turn, posed = 0, 0
	local near = Live.Value(false)
	local place = Live.Value(0) -- of mine in the row
	local calls: { () -> () } = {}

	local function away()
		if hero then
			hero:Destroy()
			hero = nil
		end
		shown.code, shown.user = "", 0
	end
	local function clear()
		away()
		if floor then
			ctx.World.Kit:Drop(floor)
			lamp:Destroy()
			floor, lamp = nil, nil
		end
	end
	local function build()
		floor = ctx.World.Kit:Put(THING, Spots.STAGE, { parent = workspace, shadow = false, scale = SCALE })
		lamp = Instance.new("Part")
		lamp.Name = "ShowLight"
		lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch = true, false, false, false
		lamp.Transparency = 1
		lamp.Size = Vector3.one
		lamp.CFrame = Spots.STAGE * CFrame.new(0, 15, 3) * CFrame.Angles(math.rad(-12), 0, 0)
		local light = Instance.new("SpotLight")
		light.Face, light.Angle, light.Range, light.Brightness = Enum.NormalId.Bottom, 46, 24, 2.2
		light.Color = Color3.fromRGB(255, 236, 196)
		light.Parent = lamp
		lamp.Parent = workspace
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
				hero.Floor = (Spots.STAGE * CFrame.new(0, FLOOR, 0)).Position.Y
				Stage.Fx:Burst("stars", Spots.STAGE * CFrame.new(0, 3, 0), { size = 1.2 })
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
			Stage.Fx:Burst("hearts", Spots.STAGE * CFrame.new(0, 5, 0), { size = 1.3 })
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
				if floor then
					clear()
				end
			else
				if not floor then
					build()
				end
				sync(stage)
			end
			local close = by < Spots.NEAR
			if close ~= peek(near) then
				near(close)
				-- Whoever walks away gives the place to the next one.
				if not close and peek(place) > 0 then
					place(0)
					task.spawn(function()
						ctx.Net:Request("Show", { on = false })
					end)
				end
			end
			if hero then
				turn += dt * 0.7
				posed -= dt
				if posed <= 0 then
					hero:Pose(shown.pose)
					posed = math.huge
				end
				hero:Place(Spots.STAGE * CFrame.new(0, FLOOR, 0) * FRONT * CFrame.Angles(0, turn, 0))
				hero:Step(dt)
			end
		end, { name = "Show" })
	)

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
	table.insert(
		calls,
		UI.Hud:Add({
			id = "hero_show",
			slot = "bottom",
			order = 3,
			modes = { "ranch" },
			build = function()
				local stage = ctx:Use("global.HeroStudio.stage")
				local function mine(): boolean
					local now = stage()
					return now and now.user == ctx.Player.UserId or false
				end
				return UI.Row({
					Name = "HeroShow",
					Gap = 10,
					Visible = function()
						return near()
					end,
					Size = UDim2.fromOffset(330, 54),
					Children = {
						UI.Button({
							Name = "ShowMe",
							Text = function()
								return if mine()
									then "Step down"
									elseif place() > 1 then "You are next!"
									else "Show my hero"
							end,
							Icon = "star",
							Kind = function()
								return if mine() then "soft" else "main"
							end,
							Width = 190,
							LayoutOrder = 1,
							Do = function()
								local on = not (peek(mine) or peek(place) > 0)
								ask("Show", { on = on }, function(answer)
									place(answer.place)
								end)
							end,
						}),
						UI.Round({
							Name = "ShowLove",
							Icon = "heart",
							Kind = "good",
							Size = 48,
							LayoutOrder = 2,
							Visible = function()
								return stage() and not mine() or false
							end,
							Badge = function()
								local now = stage()
								return now and now.hearts > 0 and now.hearts or nil
							end,
							Do = function()
								local now = peek(stage)
								if now then
									ask("Love", { user = now.user })
								end
							end,
						}),
						UI.Round({
							Name = "ShowShine",
							Icon = "bolt",
							Kind = "main",
							Size = 48,
							LayoutOrder = 3,
							Visible = mine,
							Do = function()
								ask("Shine")
							end,
						}),
					},
				})
			end,
		})
	)
	return function()
		for _, call in calls do
			call()
		end
		clear()
	end
end

return Show
