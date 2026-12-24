--[[
	Steer: which way the player pushes, from stick, keys or thumb, seen from the camera that films.

		Steer.read(ctx, side?) -> x, z       a way over the ground, up to 1 long; 0, 0 = nothing. side = the camera stands so many
		                                     radians round her: taken out again, or pushing forward would lead her in a circle
		Steer.held(ctx) -> boolean    is there any hand on it?

	The character of Roblox says it for every device (Humanoid.MoveDirection), also while he is held in place.
]]

local Steer = {}

function Steer.read(ctx: any, side: number?): (number, number)
	local character = ctx.Player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local way = human and human.MoveDirection
	if not way or way.Magnitude < 0.08 then
		return 0, 0
	end
	if side then
		way = CFrame.Angles(0, -side, 0) * way
	end
	return way.X, way.Z
end

function Steer.held(ctx: any): boolean
	local x, z = Steer.read(ctx)
	return x ~= 0 or z ~= 0
end

return Steer
