--[[
	Tail: the trail a flyer wears (content/Trails.luau): ribbons, what drops off, and what flies along behind.

		local tail = Tail.new(stage, things, part, id, { near, size })    part: the scarf of the flyer; id nil: the plain ribbon
		tail:Step(dt, frame, at)      frame: right, up, ahead of the flight; at: the middle of the body. For what follows
		tail:Stop()

	near: seen from right behind (the way up): everything is short and small, and what follows flies at both sides, never
	in the middle of the picture. Otherwise long and large, a line of them one behind the other.
	Without `things` nothing follows; loop = false: nothing drops off (many in the air).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Trails = require(ReplicatedStorage.Content.Trails)

local Tail = {}
Tail.__index = Tail

local GOLD = Color3.fromRGB(255, 207, 56)
local exp, rad, sin = math.exp, math.rad, math.sin

local function thread(part: BasePart, colour: Color3): (Attachment, Beam)
	local knot = Instance.new("Attachment")
	knot.Parent = part
	local beam = Instance.new("Beam")
	beam.Width0, beam.Width1 = 0.09, 0.09
	beam.Color = ColorSequence.new(colour)
	beam.LightInfluence = 0
	beam.FaceCamera = true
	beam.Segments = 1
	beam.Attachment1 = knot
	beam.Parent = part
	return knot, beam
end

function Tail.new(stage: any, things: any?, part: any, id: string?, options: any?): any
	local given = options or {}
	local near, size = given.near == true, given.size or 1
	local row = id and Trails.ById[id]
	local self = setmetatable(
		{ _stops = {}, _pack = {}, _things = things, _time = 0, _near = near, _size = size },
		Tail
	)
	local colour = given.colour or GOLD
	local ribbons: { any } = if row
		then row.ribbons or { { colour = row.colour, wide = 0.4 } }
		else { { colour = colour, wide = 0.6 } }
	for _, ribbon in ribbons do
		table.insert(
			self._stops,
			stage.Fx:Trail(part, {
				width = ribbon.wide * size * (if near then 1 else 2.6),
				at = (ribbon.at or 0) * size * (if near then 1 else 2.6),
				life = if not near then 1.4 elseif row then 0.2 else 0.09,
				solid = row ~= nil,
				colour = ribbon.colour,
				glow = if row then 0 else nil,
			})
		)
	end
	if row and row.loop and given.loop ~= false then
		local look = if near
			then { size = 1.15 * size, life = 0.75, count = 1.7, colour = row.colour, ride = true }
			else { size = 4 * size, life = 1.1, count = 1.8, colour = row.colour }
		self._loop = stage.Fx:Loop("trail." .. row.loop, part, look)
		table.insert(self._stops, self._loop)
	end
	local follow = row and row.follow
	if follow and things then
		self._follow = follow
		if follow.string then
			self._foot = Instance.new("Attachment")
			self._foot.Parent = part
		end
		for index = 1, follow.count do
			local tint = follow.colours and follow.colours[(index - 1) % #follow.colours + 1]
			local thing =
				things:Take("tail", "flight/" .. follow.things[(index - 1) % #follow.things + 1], tint, 12)
			if thing then
				local one: any = { thing = thing, index = index, x = 0, y = 0, z = 0, born = index * 0.12 }
				if follow.string then
					one.knot, one.beam = thread(thing.parts[1], follow.string)
					one.beam.Attachment0 = self._foot
				end
				table.insert(self._pack, one)
			end
		end
	end
	return self
end

-- Where number `index` flies beside the body: a V like geese, or a line. right, up, back.
function Tail:_seat(index: number): (number, number, number)
	local side, rank = if index % 2 == 0 then 1 else -1, (index + 1) // 2
	if self._near then
		return side * (2.4 + 1.8 * rank), 1.5 - 1.5 * rank, 0.6 * rank
	end
	return side * 0.8, -0.5, 3.2 + 2.6 * index
end

function Tail:Step(dt: number, frame: CFrame, at: Vector3)
	if self._loop and self._near and self._loop.Stream then
		-- It rides along, or it would be behind the camera in a fifth of a second; the wind takes it slowly.
		self._loop:Stream(frame.LookVector * -46)
	end
	if #self._pack == 0 or dt <= 0 then
		return
	end
	self._time += dt
	local time, size, follow = self._time, self._size, self._follow
	local home = frame:PointToObjectSpace(at)
	for _, one in self._pack do
		local x, y, z = self:_seat(one.index)
		local bob = time * 5 + one.index * 1.9
		x, y = home.X + x * size, home.Y + (y + sin(bob) * 0.35) * size
		-- The last ones come after a little later: a swing goes through the row.
		local rank = (one.index + 1) // 2
		local pull = 1 - exp(-dt * 12 / (0.6 + rank * 0.8))
		if not one.placed then
			one.placed, one.x, one.y, pull = true, x, y, 1
		end
		local was = one.x
		one.x += (x - one.x) * pull
		one.y += (y - one.y) * pull
		local lean = math.clamp((one.x - was) / dt * -0.03, -0.7, 0.7)
		local grown = math.clamp((time - one.born) / 0.3, 0.05, 1)
		grown *= 1 + 0.35 * sin(grown * math.pi)
		local spin = if follow.face == nil
			then CFrame.Angles(sin(bob * 0.7) * 0.5, time * 1.6 + one.index, lean)
			elseif follow.string then CFrame.Angles(
				0.5,
				0,
				-0.35 * (x - home.X) / size / 4 + lean + sin(bob) * 0.12
			)
			else CFrame.Angles(
				0,
				rad(follow.face) * (if one.index % 2 == 0 then -1 else 1),
				lean + sin(bob) * 0.16
			)
		self._things:Move(
			one.thing,
			frame * CFrame.new(one.x, one.y, home.Z + z * size) * spin,
			follow.scale * size * grown
		)
	end
end

function Tail:Stop()
	for _, stop in self._stops do
		stop:Stop()
	end
	for _, one in self._pack do
		if one.beam then
			one.beam:Destroy()
			one.knot:Destroy()
		end
		self._things:Give(one.thing)
	end
	if self._foot then
		self._foot:Destroy()
	end
	table.clear(self._stops)
	table.clear(self._pack)
end

return Tail
