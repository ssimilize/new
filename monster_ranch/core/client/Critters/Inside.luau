--[[
	Inside: the camera is in the middle of somebody's body. The outline of a body is the body once more, inside out: from within it is
	a black sky (bus 4, 24 Dec 2026: she became a kitten beside large friends). So whoever has the camera in her steps back until it is
	out again, all of her and in one step. Mount keeps the camera away from walls; this is the net below it.

	Inside.new() -> inside      inside:Step(list, eye, dt)      inside:Clear()      inside.Count = how many step back just now
	inside:Told(bodies, glass, own?)      until the next step: of these ({ { critter } }) somebody knows it better than the box around
	                                them, who measured them (the eye of the ride): glass[critter] steps back, the others stay, and so
	                                does the one she rides, whose wings are always around the eye behind her head

	Only LocalTransparencyModifier is touched, and only on parts nobody else has faded, so nothing has to be put back by hand.
]]
local Inside = {}
Inside.__index = Inside

-- All of her or nothing, and in one step: skin and ink line are one mesh, so half of her would show the ink from behind, torn and black.
local GONE = 1
local NEAR = 0.6 -- studs in front of the eye, where Roblox begins to draw
local STAY = 1.06 -- a little further out than in, so that nobody flickers at the edge
local HOLD = 0.25 -- seconds she stays away after the camera is out
local GIANT, CORE = 20, 0.62 -- studs: of whoever is taller the box is mostly air under her wings; her body is an egg, so much of it

function Inside.new()
	return setmetatable({ Count = 0, faded = {}, known = {}, glass = {} }, Inside)
end

function Inside:Told(bodies: { any }, glass: { [any]: any }, own: any?)
	table.clear(self.known)
	table.clear(self.glass)
	if own then
		self.known[own] = true
	end
	for _, body in bodies do
		self.known[body.critter] = true
	end
	for critter in glass do
		self.glass[critter] = true
	end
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
	if critter.height > GIANT then
		half = half * CORE + Vector3.one * NEAR
		return (p / half).Magnitude < 1
	end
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
	local faded, known, glass = self.faded, self.known, self.glass
	for _, critter in list do
		if critter.portrait or critter.level == "off" or critter.gone then
			continue
		end
		local row = faded[critter]
		if glass[critter] or not known[critter] and within(critter, eye, if row then STAY else 1) then
			if not row then
				row = { parts = {}, amount = 0, left = HOLD }
				faded[critter] = row
				self.Count += 1
			end
			row.amount, row.left = GONE, HOLD
		end
	end
	table.clear(known)
	table.clear(glass)
	for critter, row in faded do
		if critter.gone or critter.level == "off" or row.left <= 0 then
			row.amount = 0
		end
		row.left -= dt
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
