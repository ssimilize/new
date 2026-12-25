--[[
	Rest: what of Umble nobody walks into while he sleeps round a ranch: his head, neck, paws, haunches and tail, as walls for mount. They
	are where walk lays him (Walk/Pose), whether his large pieces are drawn just now or not.

		Rest.walls(edge, ground) -> { { id, piece, recipe, at, foot, yaw } }     in the numbers of the ranch; at = the frame of the piece, foot =
		                                                                  the place under it where mount wants the wall: its lowest point
		Rest.within(walls, x, y, z, more?) -> id | nil                    is this place in the middle of one of his pieces?
		Rest.out(edge, ground) -> x, y, z                                 where whoever got into him stands again: before his nose
]]

local replicated = game:GetService("ReplicatedStorage")
local Solids = require(replicated.Systems.Mount.Solids)
local Pose = require(replicated.Systems.Walk.Pose)

export type Wall = { id: string, piece: string, recipe: string, at: CFrame, foot: Vector3, yaw: number }

local Rest = {}

local NAPE = -25
local PIECES = {
	head = "head",
	neck = "neck",
	paw1 = "foot",
	paw2 = "foot",
	mound1 = "mound",
	mound2 = "mound",
	mound3 = "mound",
	tail1 = "tail_1",
	tail2 = "tail_2",
	tail3 = "tail_3",
}

function Rest.walls(edge: number, ground: (number, number) -> number): { Wall }
	local pose, list = Pose.rest(edge, 0, ground) :: any, {}
	for id, name in PIECES do
		local recipe = "toon/umble_" .. name
		local shape, at = Solids.Shape(recipe), pose[id]
		if shape and typeof(at) == "CFrame" then
			local _, yaw = at:ToOrientation()
			-- Tail and neck lie on a slope, a wall stands level: as high as the piece is in its middle. The neck is long and has a second
			-- one for its end behind the head, or she would stand up to her ears in it there.
			local x, z = (shape.x0 + shape.x1) / 2, (shape.z0 + shape.z1) / 2
			for name, along in if id == "neck" then { neck = z, nape = NAPE } else { [id] = z } do
				table.insert(list, {
					id = name,
					piece = id,
					recipe = recipe,
					at = at,
					foot = Vector3.new(at.X, (at * Vector3.new(x, 0, along)).Y + shape.foot, at.Z),
					yaw = yaw,
				})
			end
		end
	end
	return list
end

-- How high the piece really is there, from its lowest point: whoever stands on his back is not in him.
local alone: { [string]: any } = {}
local function top(recipe: string, x: number, z: number): number
	local one = alone[recipe]
	if not one then
		one = Solids.new()
		one:Set("it", recipe, 0, 0, 0, 0, 1)
		alone[recipe] = one
	end
	return one:Floor(x, z, 1e5, 0) or -math.huge
end

function Rest.within(walls: { Wall }, x: number, y: number, z: number, more: number?): string?
	local pad = more or 0
	for _, one in walls do
		local shape = Solids.Shape(one.recipe) :: any
		local p = one.at:PointToObjectSpace(Vector3.new(x, y, z))
		local up = p.Y - shape.foot
		for _, row in shape.rows do
			if up > row[1] - pad and up < row[2] + pad then
				local u, v = (p.X - row[3]) / (row[5] + pad), (p.Z - row[4]) / (row[6] + pad)
				local into = if row[7] == 1 then u * u + v * v < 1 else math.abs(u) < 1 and math.abs(v) < 1
				if into and (pad > 0 or up < top(one.recipe, p.X, p.Z)) then
					return one.id
				end
			end
		end
	end
	return nil
end

function Rest.out(edge: number, ground: (number, number) -> number): (number, number, number)
	local pose = Pose.rest(edge, 0, ground) :: any
	local at = (pose.head * CFrame.new(0, 0, 84)).Position
	return at.X, ground(at.X, at.Z), at.Z
end

return Rest
