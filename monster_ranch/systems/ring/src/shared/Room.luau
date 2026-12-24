--[[
	Room: makes room for a picture in the land. What stands in it steps aside on its own feet, hop by hop, and comes home
	afterwards; what is too large for that, or has too far to go, sinks into the ground. Near the lens the grass is short: a tuft is
	taller than a kitten. Only on this screen. For the fight (Ring) and for the two hands (Hold).

		Room.new(land, base) -> room       base = the lens on the ground, looking along -z      land = the client half of Land, or nil
				room:Clear(deep, wide)             nothing stands before it, `deep` studs far, `wide` studs to each side for each stud of
		                                   distance, and nothing behind it looms over a kitten; only ever more

		room:Step(dt) -> busy              room:Back()   they come home      room:Destroy()   at once
	Whoever has made room for one picture and is in the way of the next one belongs to the next one.
]]

local max, min, abs, sin, clamp = math.max, math.min, math.abs, math.sin, math.clamp
local ASIDE = 0.8 -- seconds in which everybody has made room
local TALLEST, FAR = 45, 30 -- studs: what is taller, or has farther to go, sinks
local LOOMS, BEYOND = 0.16, 90 -- behind all that, so many studs farther: whatever is still a quarter of the picture high makes room too
local TOWERS, HORIZON = 0.27, 170 -- and as far as this whatever is higher in the picture than a kitten: two faces have the sky behind them
local AGAIN = 0.4 -- seconds

local ROUND = 130 -- studs from the lens: the largest ring of grass that lies down
local SHORT = 28 -- studs before the lens without a tuft; farther away they are small in the picture

local Room = {}
Room.__index = Room

local whose: { [string]: any } = {} -- [key of a thing] = the room it has made
local rooms = 0

Room.TOWERS, Room.HORIZON = TOWERS, HORIZON

-- The ground, or the water over it: swimmers are met on the water.
function Room.floor(land: any, x: number, z: number): number
	if not (land and land.Height) then
		return 0
	end
	local ground = land:Height(x, z)
	return if land.Water then math.max(ground, land:Water(x, z)) else ground
end

function Room.new(land: any, base: CFrame): any
	return setmetatable({
		land = if land and land.Things then land else nil,
		base = base,
		deep = 0,
		said = 0,
		aside = {}, -- [key] = { row, root, home, feet, way, go, hops, tall, u, t, wait }
	}, Room)
end

function Room:Clear(deep: number, wide: number)
	local land = self.land
	if not land or deep <= self.deep then
		return
	end
	self.deep = deep
	if not self.short then
		rooms += 1
		self.short = "room" .. rooms
		self.first = true
	end
	if land.Round then
		-- The ring itself: the grass bows outward, from its middle, and lies there until the end. Whoever grows needs a larger one.
		local far = min(deep * 1.2, ROUND)
		local lawn = self.base * Vector3.new(0, 0, 3 - far * 0.5)
		land:Round(self.short, { x = lawn.X, z = lawn.Z, r = far * 0.5 + 2 })
	elseif land.Roof and self.first then
		self.first = nil

		local far = min(deep * 1.2, SHORT)
		local lawn = self.base * Vector3.new(0, 0, 3 - far * 0.5)
		-- A floor without a ceiling: nothing grows through it, and the rain falls as before.
		land:Roof(self.short, { x = lawn.X, z = lawn.Z, r = far * 0.5 + 2, low = -1e6, high = -1e6 })
	end
	local close = min(deep * 3, deep + BEYOND)
	local last = max(close, HORIZON)

	local mid = self.base * Vector3.new(0, 0, -last * 0.5)
	for _, row in land:Things(mid.X, mid.Z, last * (0.5 + wide)) do
		local key = row.key
		local p = self.base:PointToObjectSpace(Vector3.new(row.x, self.base.Y, row.z))
		local r = row.r or 1
		local edge = max(0, -p.Z) * wide + r + 2
		if self.aside[key] or p.Z >= r or p.Z <= -last - r or abs(p.X) >= edge then
			continue
		elseif
			p.Z <= -deep - r and (row.tall or 2 * r) < -p.Z * (if -p.Z < close + r then LOOMS else TOWERS)
		then
			continue
		end
		local other = whose[key]
		if other then
			self.aside[key], other.aside[key] = other.aside[key], nil
			whose[key] = self
			continue
		end
		local root = if land.Lay then nil else land:Root(key)
		if land.Lay or root and root.Parent then
			local tall = row.tall or 2 * r
			local go = edge + 1 - abs(p.X)
			whose[key] = self
			self.aside[key] = {
				row = row,
				root = root,
				home = if root then root:GetPivot() else nil,
				feet = Vector3.new(row.x, land:Height(row.x, row.z), row.z),
				way = if p.X < 0 then -1 else 1,
				go = if tall < TALLEST and go < FAR + 1.5 * tall then go else 0,
				hops = clamp(math.round(go / max(1, 0.7 * tall)), 2, 5),
				tall = tall,
				u = 0,
				t = 0,
				wait = clamp(-p.Z / deep, 0, 1) * 0.25,
			}
		end
	end
end

function Room:_lay(one: any, move: CFrame?)
	if self.land.Lay then
		self.land:Lay(one.row, move)
	elseif one.root.Parent then
		one.root:PivotTo((move or CFrame.identity) * one.home)
	end
end

function Room:_grow()
	if self.short then
		if self.land.Round then
			self.land:Round(self.short, nil)
		elseif self.land.Roof then
			self.land:Roof(self.short, nil)
		end
		self.short = nil
	end
end

function Room:Back()
	self.back = true
	self:_grow()
	for _, one in self.aside do
		one.t = min(one.t, one.wait + ASIDE)
	end
end

function Room:_place(one: any): CFrame
	local u = one.u
	if one.go == 0 then
		return CFrame.new(0, -(one.tall * 1.15 + 1) * u * u * (3 - 2 * u), 0)
	end
	-- Each hop lands on its feet: forward only while it is in the air.
	local n = u * one.hops
	local step = math.floor(n)
	local a = n - step
	local turn, feet = self.base.Rotation, one.feet
	local to = self.base.RightVector * one.way * one.go * (step + a * a * (3 - 2 * a)) / one.hops
	local up = self.land:Height(feet.X + to.X, feet.Z + to.Z) - feet.Y
	up += 0.22 * min(one.tall, 14) * sin(a * math.pi)
	local lean = (if step % 2 == 0 then 0.14 else -0.14) * sin(a * math.pi)
	return CFrame.new(feet + to + Vector3.yAxis * up)
		* turn
		* CFrame.Angles(0, 0, lean)
		* turn:Inverse()
		* CFrame.new(-feet)
end

-- -> true while somebody is still on the way
function Room:Step(dt: number): boolean
	local busy = false
	-- Now and then it says again to all of them where they are: a plant that is loaded only now has not heard it.
	self.said += dt
	local again = self.said > AGAIN and not self.back
	if again then
		self.said = 0
	end
	for key, one in self.aside do
		if self.back and one.t <= one.wait then
			self:_lay(one, nil)
			self.aside[key], whose[key] = nil, nil
		elseif self.back or one.u < 1 then
			busy = true
			one.t += if self.back then -dt else dt
			one.u = clamp((one.t - one.wait) / ASIDE, 0, 1)
			self:_lay(one, self:_place(one))
		elseif again then
			self:_lay(one, self:_place(one))
		end
	end
	return busy
end

function Room:Destroy()
	self:_grow()
	for key, one in self.aside do
		self:_lay(one, nil)
		whose[key] = nil
	end
	table.clear(self.aside)
end

return Room
