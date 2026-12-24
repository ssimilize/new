--[[
	Nights: over the windows of her own house hang the nights she has won together with somebody: two faces and the number of the night, the newest first
	(profile.Night.wall = { { user, night } }, system night).

		local stop = Nights(ctx, folder, { frame, .. })      where each picture hangs: its middle, looking into the room; stop(frames) moves them,
		                                                     stop() takes them down
]]

local FACE = "rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"
local WIDE, HIGH, DOTS = 4.6, 2.3, 30

return function(ctx: any, folder: Instance, frames: { CFrame }, scale: number): (({ CFrame }?) -> ())?
	local UI = ctx.UI
	local wall = ctx.Store:Get("profile.Night.wall") or {}
	local hung = {}
	for index = 1, math.min(#wall, #frames) do
		local one = wall[index]
		local board = Instance.new("Part")
		board.Name = "HomeNight"
		board.Size, board.Color = Vector3.new(WIDE, HIGH, 0.2) * scale, Color3.fromRGB(201, 138, 75)
		board.Material, board.CFrame = Enum.Material.SmoothPlastic, frames[index]
		board.Anchored, board.CanCollide, board.CanQuery, board.CanTouch, board.CastShadow =
			true, false, false, false, false
		board.Parent = folder
		local function face(user: number, x: number): any
			return UI.Make("ImageLabel", {
				Image = string.format(FACE, user),
				BackgroundColor3 = Color3.fromRGB(255, 241, 214),
				BorderSizePixel = 0,
				Position = UDim2.new(x, 0, 0, 6),
				Size = UDim2.fromOffset(46, 46),
				Children = { UI.Make("UICorner", { CornerRadius = UDim.new(1, 0) }) },
			})
		end
		local stop = UI.Mount(board, function()
			return UI.Make("SurfaceGui", {
				Name = "HomeNight",
				Face = Enum.NormalId.Front,
				SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
				PixelsPerStud = DOTS / scale,
				LightInfluence = 0.35,
				MaxDistance = 90,
				Children = {
					face(ctx.Player.UserId, 0.04),
					face(one.user, 0.62),
					UI.Text({
						Text = tostring(one.night),
						Raw = true,
						Style = "title",
						On = "paper",
						Position = UDim2.new(0.38, 0, 0, 14),
						Size = UDim2.new(0.24, 0, 0, 32),
					}),
				},
			})
		end)
		table.insert(hung, { board = board, stop = stop })
	end
	if #hung == 0 then
		return nil
	end
	return function(now: { CFrame }?)
		for index, one in hung do
			if now then
				one.board.CFrame = now[index]
			else
				one.stop()
				one.board:Destroy()
			end
		end
	end
end
