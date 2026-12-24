--[[
	Picture: a critter in a ViewportFrame, and the camera that always has all of her in it. Every picture is taken from
	the same side: front three quarters, a little from above. She is measured as she is posed, with everything she
	wears, put in the middle, and made as large as SHARE of the frame's smaller side.

		Picture.new(critter, frame, share?)
		picture:Measure()                         again: a new form, a new outfit
		picture:Points()                          where she is now
		Picture.fit(points, share) -> CFrame      the camera for these points; pure
		Picture.seen(points, camera) -> min, max  where they are in the frame: -1 to 1 = its height
]]

local Pose = require(script.Parent.Pose)

local Picture = {}
Picture.__index = Picture

local SHARE = 0.8
local LENS = 24 -- degrees: far away, so that a snout is not larger than the pet behind it
local SIDE = Vector3.new(0.52, 0.27, -1).Unit -- from her to the camera
local LOOK = CFrame.lookAt(Vector3.zero, -SIDE)
local TAN = math.tan(math.rad(LENS / 2))
local MOMENTS = 16 -- wings beat, tails swing and ghosts bob: she is measured in this many moments ...
local MOMENT = 0.34 -- ... this many seconds apart, a whole swing of the slowest tail
local LOOSE = 0.08 -- a card that breathes changes its shape by less than this; the camera does not answer
local TURNS = 8 -- a turning pet is measured from this many sides

Picture.SIDE, Picture.SHARE = SIDE, SHARE

function Picture.seen(points: { Vector3 }, camera: CFrame): (Vector2, Vector2)
	local lowX, lowY, highX, highY = math.huge, math.huge, -math.huge, -math.huge
	for _, point in points do
		local at = camera:PointToObjectSpace(point)
		local x, y = at.X / -at.Z / TAN, at.Y / -at.Z / TAN
		lowX, lowY = math.min(lowX, x), math.min(lowY, y)
		highX, highY = math.max(highX, x), math.max(highY, y)
	end
	return Vector2.new(lowX, lowY), Vector2.new(highX, highY)
end

function Picture.fit(points: { Vector3 }, share: number): CFrame
	local sum = Vector3.zero
	for _, point in points do
		sum += point
	end
	local middle = sum / #points
	local reach = 0
	for _, point in points do
		reach = math.max(reach, (point - middle).Magnitude)
	end
	local far = reach * 1.5 / TAN
	local camera
	-- Near things look larger, so the size depends on the distance it is to give: a few rounds settle it.
	for _ = 1, 5 do
		camera = LOOK + middle + SIDE * far
		local low, high = Picture.seen(points, camera)
		local off, half = (low + high) / 2, (high - low) / 2
		middle += (camera.RightVector * off.X + camera.UpVector * off.Y) * far * TAN
		far = math.max(far * math.max(half.X, half.Y) / share, reach * 1.05)
	end
	return LOOK + middle + SIDE * far
end

function Picture.new(critter, frame: ViewportFrame, share: number?)
	local camera = Instance.new("Camera")
	camera.FieldOfView = LENS
	camera.Parent = frame
	frame.CurrentCamera = camera
	local self = setmetatable({
		critter = critter,
		frame = frame,
		camera = camera,
		share = share or SHARE,
		narrow = 1,
		points = {},
	}, Picture)
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if #self.points > 0 and math.abs(self:_narrow() - self.narrow) > LOOSE then
			self:_aim()
		end
	end)
	return self
end

-- How much narrower than high the frame is.
function Picture:_narrow(): number
	local size = self.frame.AbsoluteSize
	return if size.X > 0 and size.Y > 0 then math.min(1, size.X / size.Y) else 1
end

function Picture:_aim()
	self.narrow = self:_narrow()
	self.camera.CFrame = Picture.fit(self.points, self.share * self.narrow)
end

-- What she wears, in studs from where she stands, added to `points`.
function Picture:_worn(points: { Vector3 })
	local critter = self.critter
	for i = 1, critter.count do
		local part, at = critter.parts[i], critter.locals[i]
		if
			part ~= critter.mesh
			and part ~= critter.hit
			-- What only hangs about her in a coat may be cut off at the edge: she stays large.
			and part.Parent.Name ~= "companion"
			and part.Parent.Name ~= "Look"
			-- The egg that stands in while her body is on its way: below one that hovers it would make her small for good.
			and part.Parent.Name ~= "Egg"
			and not (critter.puppet and critter.puppet:Owns(part))
			and part.Transparency < 1
		then
			local half = part.Size / 2
			-- Round things have no corners.
			local reach = if part:IsA("Part") and part.Shape == Enum.PartType.Block then 1 else 0.7
			for n = 0, 7 do
				local corner = Vector3.new(n % 2 * 2 - 1, n // 2 % 2 * 2 - 1, n // 4 * 2 - 1)
				table.insert(points, at * (half * reach * corner))
			end
		end
	end
end

-- Everything of her that is seen now.
function Picture:Points(): { Vector3 }
	local points = Pose.outline(self.critter.body, self.critter.puppet)
	self:_worn(points)
	return points
end

-- Of many points the few that touch the edge of the picture: the others never decide where the camera stands.
local function rim(points: { Vector3 }): { Vector3 }
	local out, taken = {}, {}
	for side = 0, 15 do
		local angle = side / 16 * 2 * math.pi
		local way = LOOK.RightVector * math.cos(angle) + LOOK.UpVector * math.sin(angle) + SIDE * TAN
		local best, most = nil, -math.huge
		for i, point in points do
			local reach = point:Dot(way)
			if reach > most then
				best, most = i, reach
			end
		end
		if best and not taken[best] then
			taken[best] = true
			table.insert(out, points[best])
		end
	end
	return out
end

-- What is measured once holds for every pet of this form that wears the same.
function Picture:_key(): string
	local critter = self.critter
	local outfit = critter.outfit
	return table.concat({
		critter.name,
		critter.form,
		math.min(critter.rank, 9),
		critter.coat and critter.coat.id or "",
		tostring(outfit.hat),
		tostring(outfit.back),
		if outfit.scarf then "scarf" else "",
		if critter.spin then "turning" else "",
	}, " ")
end

function Picture:Measure()
	local critter = self.critter
	local known = critter.world.measured
	local key = self:_key()
	if known[key] then
		critter:_pose(1) -- head turned, tail at rest
	else
		local points = {}
		for _ = 1, MOMENTS do
			critter:_pose(MOMENT)
			local now = Pose.outline(critter.body, critter.puppet)
			table.move(now, 1, #now, #points + 1, points)
			self:_worn(points)
		end
		if critter.spin then
			for i = 1, #points do
				for turn = 1, TURNS - 1 do
					table.insert(points, CFrame.Angles(0, turn / TURNS * 2 * math.pi, 0) * points[i])
				end
			end
		end
		known[key] = rim(points)
	end
	self.points = known[key]
	self:_aim()
end

return Picture
