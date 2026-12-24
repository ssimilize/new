--[[
	Portrait: in the round frame on the wall of her own house looks the first friend of her team.

		local board, stop = Portrait(ctx, folder, scale)      a part 2.8 studs wide whose front looks to +z; nil when she has no friend yet
]]

local WIDE, DOTS = 2.7, 40

return function(ctx: any, folder: Instance, scale: number): (any, (() -> ())?)
	local Friends = ctx:Get("Friends")
	local first = Friends and Friends:Team()[1]
	local one = first and Friends:Get(first)
	if not one or not ctx.Critters or not ctx.Critters.Portrait then
		return nil, nil
	end
	local board = Instance.new("Part")
	board.Name = "HomePortrait"
	board.Size, board.Transparency = Vector3.new(WIDE, WIDE, 0.05) * scale, 1
	board.Anchored, board.CanCollide, board.CanQuery, board.CanTouch, board.CastShadow =
		true, false, false, false, false
	local face = Instance.new("SurfaceGui")
	face.Name, face.Face = "Face", Enum.NormalId.Back
	face.SizingMode, face.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, DOTS / scale
	face.LightInfluence, face.MaxDistance = 0.3, 90
	face.Parent = board
	local paper = Instance.new("Frame")
	paper.Size, paper.BackgroundColor3, paper.BorderSizePixel =
		UDim2.fromScale(1, 1), Color3.fromRGB(255, 241, 214), 0
	paper.Parent = face
	local round = Instance.new("UICorner")
	round.CornerRadius, round.Parent = UDim.new(1, 0), paper
	local view = ctx.Critters.Portrait(one.line, one.form or 1, { coat = one.coat })
	view.Size, view.Position = UDim2.fromScale(0.86, 0.86), UDim2.fromScale(0.07, 0.07)
	view.Parent = paper
	board.Parent = folder
	return board, function()
		view:Destroy()
		board:Destroy()
	end
end
