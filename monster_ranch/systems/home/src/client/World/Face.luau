--[[
	Face: the round picture of a player on a small board, for the world: on a lantern she has left, on a blanket she has brought.

		local board = Face(folder, userId, wide, both?)      a part whose front looks to -z (both: to +z as well); :Destroy() ends it
]]

local DOTS = 100

return function(folder: Instance, user: number, wide: number, both: boolean?): any
	local board = Instance.new("Part")
	board.Name = "HomeFace"
	board.Size, board.Transparency = Vector3.new(wide, wide, 0.05), 1
	board.Anchored, board.CanCollide, board.CanQuery, board.CanTouch, board.CastShadow =
		true, false, false, false, false
	for _, side in if both then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Front } do
		local gui = Instance.new("SurfaceGui")
		gui.Face, gui.SizingMode = side, Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud, gui.LightInfluence, gui.MaxDistance = DOTS / wide, 0.2, 110
		local picture = Instance.new("ImageLabel")
		picture.Size, picture.BorderSizePixel = UDim2.fromScale(1, 1), 0
		picture.BackgroundColor3 = Color3.fromRGB(255, 241, 214)
		picture.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", user)
		local round = Instance.new("UICorner")
		round.CornerRadius, round.Parent = UDim.new(0.5, 0), picture
		local rim = Instance.new("UIStroke")
		rim.Thickness, rim.Color, rim.Parent = 5, Color3.fromRGB(58, 42, 72), picture
		picture.Parent = gui
		gui.Parent = board
	end
	board.Parent = folder
	return board
end
