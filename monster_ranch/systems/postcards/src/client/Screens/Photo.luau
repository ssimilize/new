--[[
	Photo: the picture fills the screen; what is touched lies at its edges. A finger on the picture turns the camera around the
	group, two fingers go nearer, a finger on a sticker carries it, a tap on one makes it bigger or smaller, off the card it is gone.

	The shutter: the controls leave, the stamp falls onto the card, the picture is taken, the flash. Then: keep it, or once more.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Sky = require(ReplicatedStorage.Content.Sky)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local shared = ReplicatedStorage.Systems.Postcards
local Config = require(shared.Config)
local Papers = require(shared.Papers)
local Rules = require(shared.Rules)

local client = script.Parent.Parent
local Group = require(client.Group)
local Paper = require(client.Paper)
local Shutter = require(client.Shutter)

local LENS = 50
local TRAY = Vector2.new(360, 66)

return {
	Build = function(ctx)
		local UI, Stage = ctx.UI, ctx.Stage
		local root = UI.Make("Frame", {
			Name = "PhotoMode",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any

		local function page(): any
			local open = ctx:Use("profile.Worlds.open")
			local place = Live.Value(1)
			local pose = Live.Value("look")
			local tray = Live.Value(nil :: string?)
			local away = Live.Value(false) -- the controls: gone while the picture is taken
			local fallen = Live.Value(0) -- the stamp
			local flash = Live.Value(1)
			local result = Live.Value(nil :: any) -- { id? } when there is a picture
			local stickers: { any } = {} -- { icon, x, y, size, live }
			local count = Live.Value(0)
			local near = 1
			local yaw, pitch, zoom = 0, 9, 1
			local alive = true
			local group: any, camera: any

			local function now(value: any): any
				return Live.Untrack(function()
					return value()
				end)
			end

			-- ─── The camera ──────────────────────────────────────────────────────

			local seen = CFrame.new()
			local function eye(): Vector3
				return seen.Position
			end
			local far = 12
			local smooth = { yaw = 0, pitch = 9, far = 12 }
			local function film(dt: number): (CFrame, number, Vector3?)
				local ease = 1 - math.exp(-dt * 12)
				smooth.yaw += (yaw - smooth.yaw) * ease
				smooth.pitch += (pitch - smooth.pitch) * ease
				smooth.far += (far * zoom - smooth.far) * ease
				local middle = group.Middle + Vector3.new(0, math.min(group.Tall * 0.45, 9), 0)
				local turn = CFrame.Angles(0, math.rad(smooth.yaw), 0)
					* CFrame.Angles(math.rad(-smooth.pitch), 0, 0)
				seen = group.base.Rotation * turn * CFrame.new(0, 0, smooth.far) + middle
				return seen, LENS, middle
			end

			local plot = Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1)
			group = Group.new(ctx, plot, eye)
			if not group then
				task.defer(function()
					ctx.Router:Close("Photo")
				end)
				return nil
			end
			-- Everybody fits: as wide as they stand, as high as the tallest.
			far = 3 + math.max(group.Wide * 1.15, group.Tall * 1.3)
			smooth.far = far * 1.5
			yaw = group:Free(far)
			smooth.yaw = yaw
			film(0)
			group:Pose(Config.POSES[1])
			UI.Hud:Mode("off")
			camera = Stage.Camera:Take({ name = "Postcards", priority = 12, blend = 0.6, step = film })
			local own = ctx:Get("Postcards")
			local function step(dt: number)
				group:Step(dt)
				-- Whoever needs the player now (a launch with friends) gets them.
				local Flight = ctx:Get("Flight")
				if Flight and Flight:Busy() or not group:Here() then
					ctx.Router:Close("Photo")
				end
			end
			own.Step = step
			Live.Cleanup(function()
				alive = false
				own.Step = nil
				camera:Release(0.5)
				group:Destroy()
				if UI.Hud.Now() == "off" then
					UI.Hud:Mode("ranch")
				end
			end)

			-- ─── Stickers ────────────────────────────────────────────────────────

			local paper: any
			local function share(at: Vector2): (number, number)
				local size = paper.AbsoluteSize
				local from = paper.AbsolutePosition
				return (at.X - from.X) / math.max(1, size.X), (at.Y - from.Y) / math.max(1, size.Y)
			end
			local function ratio(): number
				return paper.AbsoluteSize.X / math.max(1, paper.AbsoluteSize.Y)
			end
			local function changed()
				count(now(count) + 1)
			end
			local turn = 0
			local function stick(icon: string)
				if #stickers >= Config.MOST_STICKERS then
					table.remove(stickers, 1)
				end
				turn += 1
				local spot = Config.SPOTS[(turn - 1) % #Config.SPOTS + 1]
				local one = { icon = icon, x = spot[1], y = spot[2], size = 1 } :: any
				one.at = Live.Value(UDim2.fromScale(one.x, one.y))
				one.big = Live.Value(1)
				one.lean = ((turn * 37) % 25) - 12
				table.insert(stickers, one)
				Stage.Sound:Play("sticker")
				Stage.Buzz("light")
				changed()
			end
			local first: any, second: any
			local apart, before = 1, 1 -- of two fingers, when the second came
			UI.Glass({
				Down = function(finger)
					if now(away) or finger.Key then
						return
					end
					tray(nil)
					local x, y = share(finger.At)
					local index = Rules.sticker(stickers, x, y, ratio())
					if index then
						local one = table.remove(stickers, index)
						table.insert(stickers, one) -- now it lies on top
						finger.sticker, finger.dx, finger.dy = one, one.x - x, one.y - y
						one.big(Config.SIZES[one.size] * 1.15)
						Stage.Buzz("light")
						changed()
					elseif first and not second then
						second = finger
						apart, before = math.max(1, (finger.At - first.At).Magnitude), zoom
					elseif not first then
						first = finger
					end
					finger.yaw, finger.pitch = yaw, pitch
				end,
				Move = function(finger)
					if finger.sticker then
						local x, y = share(finger.At)
						local one = finger.sticker
						one.x, one.y = x + finger.dx, y + finger.dy
						one.at(UDim2.fromScale(one.x, one.y))
					elseif first and second then
						local wide = math.max(1, (second.At - first.At).Magnitude)
						zoom = math.clamp(before * apart / wide, 0.5, 2)
					elseif finger == first then
						yaw = finger.yaw - finger.Moved.X * Config.TURN
						pitch = math.clamp(
							finger.pitch + finger.Moved.Y * Config.TURN,
							Config.PITCH[1],
							Config.PITCH[2]
						)
					end
				end,
				Up = function(finger)
					if finger == first or finger == second then
						-- Whoever stays starts from here.
						first = if finger == first then second else first
						second = nil
						if first then
							first.yaw = yaw + first.Moved.X * Config.TURN
							first.pitch = pitch - first.Moved.Y * Config.TURN
						end
					end
					local one = finger.sticker
					if not one then
						return
					end
					if finger.Seconds < 0.3 and finger.Moved.Magnitude < 8 then
						one.size = one.size % #Config.SIZES + 1
						Stage.Sound:Play("tap")
					elseif Rules.out(one.x, one.y) then
						table.remove(stickers, table.find(stickers, one) :: number)
						Stage.Sound:Play("rip")
						changed()
					else
						Stage.Sound:Play("sticker")
					end
					one.big(Config.SIZES[one.size])
				end,
			})

			-- ─── The shutter ─────────────────────────────────────────────────────

			local function shoot()
				if now(away) or now(result) then
					return
				end
				tray(nil)
				away(true)
				Stage.Sound:Play("ready")
				local on = now(place)
				task.delay(Config.STAMP, function()
					if not alive then
						return
					end
					UI.Motion.tween(0.2, function(u)
						fallen(u * u)
					end, function()
						Stage.Sound:Play("land", { volume = 0.8 })
						Stage.Buzz("heavy")
					end)
				end)
				task.delay(Config.SHOT, function()
					if not alive then
						return
					end
					local id: any
					Shutter.Take(function(found)
						id = found
						if alive and now(result) then
							result({ id = id })
						end
					end)
					task.wait(Config.FLASH)
					if not alive then
						return
					end
					Stage.Sound:Play("click")
					UI.Motion.tween(0.45, function(u)
						flash(u)
					end)
					task.spawn(function()
						ctx.Net:Request("Taken", { place = on })
					end)
					task.wait(Config.AFTER)
					if alive then
						result({ id = id })
					end
				end)
			end
			local function again()
				result(nil)
				fallen(0)
				away(false)
			end

			-- ─── What can be touched ─────────────────────────────────────────────

			local function shown(): boolean
				return not away()
			end
			local function choose(id: string)
				tray(if now(tray) == id then nil else id)
			end
			local function button(id: string, icon: any, order: number, act: () -> ()): any
				return UI.Round({
					Name = "Photo_" .. id,
					Icon = icon,
					Position = UDim2.new(0, 22, 0.5, -118 + order * 56),
					Do = act,
				})
			end
			local function cell(
				name: string,
				chosen: () -> boolean,
				act: () -> (),
				children: any,
				off: any?
			): any
				return UI.Card({
					Name = name,
					Pad = 0,
					Kind = function()
						return if chosen() then "main" else "card"
					end,
					Size = UDim2.fromOffset(52, 50),
					Off = off,
					Do = act,
					Children = children,
				})
			end
			local function icon(name: string): any
				return UI.Icon(name, {
					Size = 34,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.48),
				})
			end
			local function choices(which: string): { any }
				local list = {}
				if which == "pose" then
					for index, row in Config.POSES do
						list[index] = cell("Pose_" .. row.id, function()
							return pose() == row.id
						end, function()
							pose(row.id)
							group:Pose(row)
						end, icon(row.icon))
					end
				elseif which == "paper" then
					for index in Worlds.List do
						local function closed(): boolean
							return (open() or 1) < index
						end
						list[index] = cell("Paper_" .. index, function()
							return place() == index
						end, function()
							if now(closed) then
								Stage.Sound:Play("nope")
								UI.Toast({ Text = "Fly there first.", Icon = "lock", Kind = "info" })
								return
							end
							place(index)
							Stage.Sound:Play("page")
						end, {
							UI.Make("Frame", {
								Name = "Place",
								BackgroundTransparency = 1,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.48),
								Size = UDim2.fromOffset(42, 32),
								Children = Paper.small(UI, index),
							}),
							UI.Icon(function()
								if closed() then
									return "lock"
								end
								return if own:Stamp(index) then Papers[Worlds.List[index].id].icon else nil
							end, {
								Size = 22,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.48),
								ZIndex = 4,
							}),
						})
					end
				else
					for index, name in Config.STICKERS do
						list[index] = cell("Sticker_" .. name, function()
							return false
						end, function()
							stick(name)
						end, icon(name))
					end
				end
				return list
			end
			local function trayOf(which: string): any
				local cells = choices(which)
				local wide = #cells * 56 + 8
				for index, one in cells do
					one.Position = UDim2.fromOffset(6 + (index - 1) * 56, 4)
				end
				return UI.Card({
					Name = "Tray",
					Pad = 0,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, -16, 1, -14),
					Size = UDim2.fromOffset(math.min(TRAY.X, wide + 8), TRAY.Y),
					ZIndex = 8,
					Children = UI.Make("ScrollingFrame", {
						Name = "Row",
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Position = UDim2.fromOffset(4, 1),
						Size = UDim2.new(1, -8, 1, -4),
						CanvasSize = UDim2.fromOffset(wide, 0),
						ScrollingDirection = Enum.ScrollingDirection.X,
						ScrollBarThickness = 0,
						Children = cells,
					}),
				})
			end

			paper = UI.Make("Frame", {
				Name = "Paper",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Children = {
					function()
						local on = place()
						return { Paper.edge(UI, on), Paper.hello(UI, on), Paper.stamp(UI, on, fallen) }
					end,
					function()
						count()
						local list = {}
						for index, one in stickers do
							list[index] = UI.Make("Frame", {
								Name = "Stuck_" .. one.icon,
								BackgroundTransparency = 1,
								SizeConstraint = Enum.SizeConstraint.RelativeYY,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = one.at,
								Size = function()
									return UDim2.fromScale(
										Config.STICKER * one.big(),
										Config.STICKER * one.big()
									)
								end,
								Rotation = one.lean,
								ZIndex = 5 + index,
								Children = UI.Icon(one.icon, { Size = UDim2.fromScale(1, 1) }),
							})
						end
						return list
					end,
				},
			})
			return {
				paper,
				UI.Make("Frame", {
					Name = "Controls",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Visible = shown,
					ZIndex = 20,
					Children = {
						button("Close", "cross", 0, function()
							ctx.Router:Close("Photo")
						end),
						button("Pose", "paw", 1, function()
							choose("pose")
						end),
						button("Papers", "book", 2, function()
							choose("paper")
						end),
						button("Stickers", "star", 3, function()
							choose("sticker")
						end),
						UI.Round({
							Name = "Photo_Near",
							Icon = "plus",
							AnchorPoint = Vector2.new(1, 1),
							Position = UDim2.new(1, -46, 1, -132),
							Do = function()
								near = near % #Config.DISTANCES + 1
								zoom = Config.DISTANCES[near]
								Stage.Sound:Play("whoosh", { volume = 0.5 })
							end,
						}),
						UI.Thumb({
							Name = "Photo_Shoot",
							Icon = "camera",
							AnchorPoint = Vector2.new(1, 1),
							Position = UDim2.new(1, -24, 1, -24),
							Do = shoot,
						}),
						function()
							local which = tray()
							return if which then trayOf(which) else nil
						end,
					},
				}),
				UI.Make("Frame", {
					Name = "After",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Visible = function()
						return result() ~= nil
					end,
					ZIndex = 21,
					Children = function()
						local picture = result()
						if not picture then
							return nil
						end
						return UI.Row({
							Gap = 12,
							AnchorPoint = Vector2.new(0.5, 1),
							Position = UDim2.new(0.5, 0, 1, -26),
							Size = UDim2.fromOffset(500, 56),
							Children = {
								picture.id and UI.Button({
									Name = "Photo_Keep",
									Text = "Keep it",
									Icon = "heart",
									Kind = "main",
									Width = 150,
									LayoutOrder = 1,
									Do = function()
										Shutter.Keep(picture.id, function(kept)
											if kept then
												UI.Toast({
													Text = "Your postcard is safe!",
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
									Width = 190,
									LayoutOrder = 2,
									Do = again,
								}),
								UI.Round({
									Name = "Photo_Done",
									Icon = "cross",
									LayoutOrder = 3,
									Do = function()
										ctx.Router:Close("Photo")
									end,
								}),
							},
						})
					end,
				}),
				UI.Make("Frame", {
					Name = "Flash",
					BackgroundColor3 = Color3.new(1, 1, 1),
					BackgroundTransparency = flash,
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1.2, 1.4),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Active = false,
					Visible = function()
						return flash() < 1
					end,
					ZIndex = 40,
				}),
			}
		end
		return {
			Root = root,
			Modal = false,
			Open = function()
				stop = UI.Mount(root, page)
			end,
			Close = function()
				local old = stop
				stop = nil
				if old then
					old()
				end
			end,
		}
	end,
}
