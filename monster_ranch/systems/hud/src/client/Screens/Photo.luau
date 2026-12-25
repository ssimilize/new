--[[
	Photo: the world is the picture. Four corners of cloth hold it, as in an album, with the name of the land below; everything
	else has left. A finger turns around the monster, two go nearer; the mouse wheel and the right stick do the same.

	The shutter: buttons leave, corners and name stay on the picture. Roblox takes it and asks by itself before anything is kept.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Env = require(game:GetService("Players").LocalPlayer.PlayerScripts:WaitForChild("Core").UI.Env) :: any

local Big = require(ReplicatedStorage.Content.Big) :: any
local Lands = require(ReplicatedStorage.Content.Lands) :: any
local Live = require(ReplicatedStorage.Packages.Live)

local LENS = 50
local LEAVE = 0.3
local PATIENCE = 2 -- seconds for the engine
local WHY = "photo"

local function captures(): any
	local ok, found = pcall(function()
		return game:GetService("CaptureService") :: any
	end)
	return ok and found or nil
end

local function shoot(fn: (any?) -> ())
	local done = false
	local function finish(id: any?)
		if not done then
			done = true
			fn(id)
		end
	end
	local service = captures()
	if not (service and pcall(function()
		service:CaptureScreenshot(finish)
	end)) then
		finish(nil)
		return
	end
	task.delay(PATIENCE, finish)
end

local function keep(id: any, fn: (boolean) -> ())
	local service = captures()
	local ok = service
		and pcall(function()
			service:PromptSaveCapturesToGallery({ id }, function(results)
				fn(type(results) == "table" and results[id] == true)
			end)
		end)
	if not ok then
		fn(false)
	end
end

return {
	Build = function(ctx)
		local Hud = ctx:Get("Hud")
		local Kit, UI = Hud.Kit, ctx.UI
		local Make = UI.Make
		local root = Make("Frame", {
			Name = "Photo",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any

		local function page(): any
			local away = Live.Value(false) -- the buttons, while the picture is taken
			local taken = Live.Value(nil :: any) -- { id? }
			local flash = Live.Value(1)

			-- ─── The camera ──────────────────────────────────────────────────────

			local Mount, Land = ctx:Get("Mount"), ctx:Get("Land")
			local place = if Mount then Mount:Place() else CFrame.new(Hud:Where() or Vector3.zero)
			local size = if Mount then Mount:Size() else 0
			local tall = math.max(Big.SIZES[math.clamp(math.floor(size), 0, 3) + 1].studs, 5)
			local far = 6 + tall * 1.75
			local yaw, pitch, near = 155, 6, 1
			local smooth = { yaw = 120, pitch = 14, far = far * 1.5 }
			local focus = place.Position + Vector3.new(0, tall * 0.52, 0)
			local function film(dt: number): (CFrame, number, Vector3)
				local ease = 1 - math.exp(-dt * 10)
				-- behind a friend who rides on she goes along; which way one looks stays hers
				local at = if Mount then Mount:Place() else nil
				if at then
					place = CFrame.new(at.Position) * place.Rotation
					focus = at.Position + Vector3.new(0, tall * 0.52, 0)
				end
				smooth.yaw += (yaw - smooth.yaw) * ease
				smooth.pitch += (pitch - smooth.pitch) * ease
				smooth.far += (far * near - smooth.far) * ease
				local turn = place.Rotation
					* CFrame.Angles(0, math.rad(smooth.yaw), 0)
					* CFrame.Angles(math.rad(-smooth.pitch), 0, 0)
				local from = focus - turn.LookVector * smooth.far
				local low = (if Land and Land.Height then Land:Height(from.X, from.Z) or 0 else place.Y) + 0.8
				if from.Y < low then
					from = Vector3.new(from.X, low, from.Z)
				end
				return CFrame.lookAt(from, focus), LENS, focus
			end
			local function turn(x: number, y: number)
				yaw -= x
				pitch = math.clamp(pitch + y, -18, 62)
			end
			local function closer(by: number)
				near = math.clamp(near * by, 0.45, 2.6)
			end
			local camera = ctx.Stage
				and ctx.Stage.Camera
				and ctx.Stage.Camera:Take({
					name = "Photo",
					priority = 12,
					blend = 0.6,
					step = film,
					subject = function(): (Vector3, number)
						return focus, tall
					end,
				})
			if Mount and Mount.Take then
				Mount:Take(WHY)
			end
			Hud:Quiet(WHY, true)

			local fingers: { [InputObject]: Vector3 } = {}
			local count = 0
			local span: number? = nil
			local links = {
				UserInputService.InputChanged:Connect(function(input: InputObject)
					local kind = input.UserInputType
					if input.KeyCode == Enum.KeyCode.Thumbstick2 then
						return
					elseif kind == Enum.UserInputType.MouseWheel then
						closer(if input.Position.Z > 0 then 0.88 else 1.13)
						return
					end
					local held = if kind == Enum.UserInputType.MouseMovement
						then next(fingers)
						elseif fingers[input] then input
						else nil
					if not held then
						return
					end
					local way = input.Position - fingers[held]
					fingers[held] = input.Position
					if count >= 2 then
						local a, b
						for _, at in fingers do
							a, b = at, a
						end
						local now = (a - b).Magnitude
						if span and now > 1 then
							closer(span / now)
						end
						span = now
					else
						turn(way.X * 0.45, way.Y * 0.3)
					end
				end),
				UserInputService.InputEnded:Connect(function(input: InputObject)
					if fingers[input] then
						fingers[input] = nil
						count -= 1
						span = nil
					end
				end),
			}
			local steps = ctx:OnStep(function(dt: number)
				local ok, states = pcall(function()
					return UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1)
				end)
				for _, state in if ok and states then states else {} do
					if state.KeyCode == Enum.KeyCode.Thumbstick2 and state.Position.Magnitude > 0.2 then
						turn(state.Position.X * dt * 130, -state.Position.Y * dt * 80)
					elseif state.KeyCode == Enum.KeyCode.ButtonR2 and state.Position.Z > 0.1 then -- as far as it is pressed
						closer(math.exp(-dt * 1.4 * state.Position.Z))
					elseif state.KeyCode == Enum.KeyCode.ButtonL2 and state.Position.Z > 0.1 then
						closer(math.exp(dt * 1.4 * state.Position.Z))
					end
				end
			end, { name = "Photo", hz = 60 })
			local alive = true
			Live.Cleanup(function()
				alive = false
				for _, link in links do
					link:Disconnect()
				end
				steps:Disconnect()
				if camera then
					camera:Release(0.6)
				end
				if Mount and Mount.Give then
					Mount:Give(WHY)
				end
				Hud:Quiet(WHY, false)
			end)

			-- ─── The shutter ─────────────────────────────────────────────────────

			-- Whoever plays with a pad always has the next button in hand.
			local function choose(...: string)
				local names = { ... }
				UI.Motion.after(0.06, function()
					if alive and Env.Pad() then
						for _, name in names do
							local button = root:FindFirstChild(name, true)
							if button then
								GuiService.SelectedObject = button
								return
							end
						end
					end
				end)
			end
			local function press()
				if away() then
					return
				end
				away(true)
				ctx.Cue:Publish("Shutter")
				task.delay(0.12, function() -- the buttons are gone from the glass
					shoot(function(id)
						if not alive then
							return
						end
						if ctx.Stage and ctx.Stage.Sound then
							ctx.Stage.Sound:Play("click")
						end
						flash(0)
						UI.Motion.tween(0.5, function(u)
							flash(u)
						end)
						ctx.Cue:Publish("Photo", { land = Lands.at(place.X, place.Z), size = size })
						taken({ id = id })
						choose("Keep", "Again")
					end)
				end)
			end
			local function again()
				taken(nil)
				away(false)
				choose("Shutter")
			end
			table.insert(
				links,
				UserInputService.InputBegan:Connect(function(input: InputObject, used: boolean)
					if not used and input.KeyCode == Enum.KeyCode.Return then
						press()
					end
				end)
			)

			local corners = {}
			for which = 1, 4 do
				local right, low = which == 2 or which == 3, which >= 3
				corners[which] = Kit.Corner({
					Which = which,
					Size = 60,
					AnchorPoint = Vector2.new(if right then 1 else 0, if low then 1 else 0),
					Position = UDim2.new(
						if right then 1 else 0,
						if right then -6 else 6,
						if low then 1 else 0,
						if low then -6 else 6
					),
					ZIndex = 2,
				})
			end
			local left = ctx.Prefs.LeftHanded() == true
			return {
				Make("TextButton", {
					Name = "Glass",
					BackgroundTransparency = 1,
					Text = "",
					Selectable = false,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 1,
					On = {
						InputBegan = function(input: InputObject)
							local kind = input.UserInputType
							if
								kind == Enum.UserInputType.MouseButton1
								or kind == Enum.UserInputType.Touch
							then
								fingers[input] = input.Position
								count += 1
								span = nil
							end
						end,
					},
				}),
				corners,
				Kit.Label({
					Name = "Land",
					Text = Lands.ById[Lands.at(place.X, place.Z)].name,
					Tall = 12,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -12),
					Rotation = -1.5,
					ZIndex = 3,
				}),
				function()
					if away() then
						return nil
					end
					return {
						Kit.Button({
							Name = "Shutter",
							Icon = "camera",
							Tone = "main",
							Size = 68,
							Do = press,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(if left then 0 else 1, if left then 58 else -58, 1, -112),
							ZIndex = 5,
						}),
						Kit.Ribbon({
							Do = function()
								ctx.Router:Close("Hud.Photo")
							end,
							AnchorPoint = Vector2.new(0.5, 0),
							Position = UDim2.new(1, -96, 0, -6),
							ZIndex = 5,
						}),
					}
				end,
				function()
					local one = taken()
					if not one then
						return nil
					end
					local screen = root.AbsoluteSize -- the print has its shape, so nothing is cut off
					local high = math.floor(math.clamp(300 * screen.Y / math.max(1, screen.X), 120, 226))
					return Kit.Patch({
						Name = "Print",
						Tone = "page",
						Round = 8,
						Seed = 5,
						Rotation = -3,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.46),
						Size = UDim2.fromOffset(332, high + 80),
						ZIndex = 6,
						Children = {
							Make("ImageLabel", {
								Name = "Picture",
								BackgroundColor3 = Color3.fromRGB(38, 30, 52),
								Image = one.id or "",
								ScaleType = Enum.ScaleType.Fit,
								Position = UDim2.fromOffset(16, 16),
								Size = UDim2.new(1, -32, 0, high),
								ZIndex = 2,
								Children = {
									not one.id
											and Kit.Icon("camera", { -- this device takes no pictures of itself
												Size = 60,
												On = "tag",
												AnchorPoint = Vector2.new(0.5, 0.5),
												Position = UDim2.fromScale(0.5, 0.5),
											})
										or nil,
								},
							}),
							Kit.Button({
								Name = "Again",
								Text = "Once more",
								Tone = if one.id then "soft" else "main",
								Width = 128,
								Size = 42,
								Do = again,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = if one.id
									then UDim2.new(0.5, -68, 1, -34)
									else UDim2.new(0.5, 0, 1, -34),
								ZIndex = 3,
							}),
							one.id and Kit.Button({
								Name = "Keep",
								Text = "Keep",
								Width = 128,
								Size = 42,
								Do = function()
									keep(one.id, function(kept)
										if alive and kept then
											again()
											Hud:Toast({ Text = "In your gallery", Icon = "heart" })
										end
									end)
								end,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.new(0.5, 68, 1, -34),
								ZIndex = 3,
							}) or nil,
						},
					})
				end,
				Make("Frame", {
					Name = "Flash",
					Active = false,
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BackgroundTransparency = function()
						return flash()
					end,
					Visible = function()
						return flash() < 0.99
					end,
					ZIndex = 9,
				}),
			}
		end

		return {
			Root = root,
			Modal = false, -- no veil over the world
			Open = function()
				stop = stop or UI.Mount(root, page)
			end,
			Close = function()
				local old = stop
				stop = nil
				if old then
					task.delay(LEAVE, old)
				end
			end,
		}
	end,
}
