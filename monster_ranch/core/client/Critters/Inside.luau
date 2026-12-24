--[[
	Inside: the camera is in the middle of somebody's body. The outline of a body is the body once more, inside out: from within it is
	a black sky (bus 4, 24 Dec 2026: she became a kitten beside large friends). So whoever has the camera in her steps back until it is
	out again: at once going in, softly coming out. Mount keeps the camera away from walls; this is the net below it.

	Inside.new() -> inside      inside:Step(list, eye, dt)      inside:Clear()      inside.Count = how many step back just now

	Only LocalTransparencyModifier is touched, and only on parts nobody else has faded, so nothing has to be put back by hand.
]]
local Inside = {}
Inside.__index = Inside

local GONE = 0.85 -- so much of her is away: a hint of her stays, one knows where one is
local NEAR = 0.6 -- studs in front of the eye, where Roblox begins to draw
local STAY = 1.06 -- a little further out than in, so that nobody flickers at the edge
local BACK = 4 -- a second: a quarter of one until she is whole again

function Inside.new()
	return setmetatable({ Count = 0, faded = {} }, Inside)
end

local function within(critter: any, eye: Vector3, more: number): boolean
	local away = critter.place.Position - eye
	local reach = critter.height * 2 + NEAR
	if away:Dot(away) > reach * reach then
		return false
	end
	local at, size = critter:Bounds()
	local p = at:PointToObjectSpace(eye)
	local half = size * 0.5 * more
	return math.abs(p.X) < half.X + NEAR and math.abs(p.Y) < half.Y + NEAR and math.abs(p.Z) < half.Z + NEAR
end

-- Parts come and go while she steps back (another body arrives, she puts a hat on): asked again every time.
local function fade(row: any, critter: any?, amount: number)
	if critter and not critter.gone then
		for _, part in critter.model:GetDescendants() do
			if part:IsA("BasePart") and not row.parts[part] and part.LocalTransparencyModifier == 0 then
				row.parts[part] = true
			end
		end
	end
	for part in row.parts do
		part.LocalTransparencyModifier = amount
	end
end

function Inside:Step(list: { any }, eye: Vector3, dt: number)
	local faded = self.faded
	for _, critter in list do
		if critter.portrait or critter.level == "off" or critter.gone then
			continue
		end
		local row = faded[critter]
		if within(critter, eye, if row then STAY else 1) then
			if not row then
				row = { parts = {}, amount = 0 }
				faded[critter] = row
				self.Count += 1
			end
			row.amount, row.stays = GONE, true
		end
	end
	for critter, row in faded do
		if not row.stays then
			row.amount = if critter.gone or critter.level == "off"
				then 0
				else math.max(0, row.amount - BACK * dt)
		end
		row.stays = false
		fade(row, critter, row.amount)
		if row.amount == 0 then
			faded[critter] = nil
			self.Count -= 1
		end
	end
end

function Inside:Clear()
	for _, row in self.faded do
		fade(row, nil, 0)
	end
	table.clear(self.faded)
	self.Count = 0
end

return Inside
