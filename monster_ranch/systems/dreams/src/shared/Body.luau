--[[
	Body: my own body in a dream, beside what riding does: where it is in the sentence of rooms, what the trouble does to it, and how it
	comes back when it falls out at the bottom: it falls in again at the top, at the last hem. Pure: the client and the bot of the specs use the same.

	  local body = Body.new(made, ground)          takes over ground.air and adds to ground.wind
	  body:Step(dt, seconds, me, power) -> up      me = { x, y, z, size, tall }; up = throw her now, studs a second, or nil
	  body.Room   the room she is in (index)       body.Back { x, z } the last hem       body.Tossed   she is falling in from the top
	  body.Leans  seconds she has leant on the wall with the crack: hot enough it melts, and the rope pulls a house's wall down
	  body.Still  seconds without moving
	  body.Out    what `Moves.at` said last
	  body:Other(dt, user, them, power)       somebody else who dreams here leans on the wall: it goes for me as well. them = { x, z, size }
]]

local Config = require(script.Parent.Config)
local Make = require(script.Parent.Make)
local Moves = require(script.Parent.Moves)

local HIGH, ROOM = Config.HIGH, Config.ROOM
local TOSS, SPIT = 170, 96 -- out of the pit, out of the water
local HOME = 1.7 -- seconds in the air until she is over the hem

local Body = {}
Body.__index = Body

function Body.new(made: any, ground: any): any
	local x, z = made.start.x, made.start.z
	local self: any = setmetatable({
		Room = 1,
		Back = { x = x, z = z },
		Tossed = false,
		Leans = 0,
		Still = 0,
		_leans = {}, -- [user] = seconds, for the others
		Out = { lift = 0, light = 0, slow = 0, wx = 0, wz = 0, up = 0 },
		_made = made,
		_ground = ground,
		_still = 0,
		_was = 0,
		_since = 0,
		_blow = { 0, 0 },
	}, Body)
	local gust = ground.wind
	function ground.air(): (number, number, number)
		if self.Tossed then
			return 0, 0, 0
		end
		return self.Out.lift, self.Out.light, self.Out.slow
	end
	function ground.wind(px: number, py: number, pz: number, size: number): (number, number)
		if self.Tossed then
			return self._blow[1], self._blow[2]
		end
		local wx, wz = gust(px, py, pz, size)
		-- A boat takes along whoever stands on it.
		for _, one in ground:Of("boat") do
			if
				one.vx
				and px > one.x0
				and px < one.x1
				and pz > one.z0
				and pz < one.z1
				and math.abs(py - one.y1) < 0.6
			then
				wx, wz = wx + one.vx, wz + one.vz
			end
		end
		return wx + self.Out.wx, wz + self.Out.wz
	end
	return self
end

-- The room of a place, and how far into it.
function Body:_room(x: number, z: number): (number?, number)
	for index = #self._made.rooms, 1, -1 do
		local right, ahead = Make.inside(self._made.rooms[index], x, z)
		if math.abs(right) <= ROOM.wide / 2 + 20 and ahead >= -ROOM.hem and ahead <= ROOM.long + 20 then
			return index, ahead
		end
	end
	return nil, 0
end

function Body:_where(me: any)
	local index, ahead = self:_room(me.x, me.z)
	if index then
		self.Room = index
		-- A hem she has stood on is where she comes back to.
		if ahead < 14 and me.y > HIGH - 1 and me.y < HIGH + 1 then
			local x, z = Make.point(self._made.rooms[index], 0, -6)
			self.Back = { x = x, z = z }
		end
	end
end

function Body:_wet(me: any): boolean
	for _, one in self._ground:Of("water") do
		if
			me.x > one.x0
			and me.x < one.x1
			and me.z > one.z0
			and me.z < one.z1
			and me.y + me.tall * 0.8 < one.y1
		then
			return true
		end
	end
	return false
end

-- -> how long this one has leant on the wall of that room by now
function Body:_lean(dt: number, index: number, me: any, power: string?, leans: number): number
	local room = self._made.rooms[index]
	local melts = (table.find(self._made.troubles, "comet") or power == "comet") and me.size == 1
	local pulls = (table.find(self._made.troubles, "lasso") or power == "lasso") and me.size == 2
	if room.id ~= "crack" or room.shelter or not (melts or pulls) then
		return 0
	end
	local mark = self._ground:Of("hole")
	for _, one in mark do
		if one.room == index then
			local right, ahead = Make.inside(room, me.x, me.z)
			local near = ahead > 70
				and ahead < 92
				and math.abs(right - one.item.right) < (if pulls then 60 else 9)
			leans = if near then leans + dt else 0
			if leans > 1.6 then
				self._ground:Down(index, pulls ~= nil and pulls ~= false)
			end
		end
	end
	return leans
end

function Body:Other(dt: number, user: number, them: any, power: string?)
	local index = self:_room(them.x, them.z)
	self._leans[user] = if index then self:_lean(dt, index, them, power, self._leans[user] or 0) else 0
end

function Body:Step(dt: number, seconds: number, me: any, power: string?): number?
	local up: number?
	if self.Tossed then
		self._since += dt
		local dx, dz = self.Back.x - me.x, self.Back.z - me.z
		local left = math.max(HOME - self._since, 0.12)
		self._blow = { dx / left, dz / left }
		if self._since > 0.4 and me.y <= HIGH + 1 and me.y > HIGH - 2 or self._since > 5 then
			self.Tossed = false
		end
	end
	if not self.Tossed then
		self:_where(me)
		local wet = self:_wet(me)
		if wet or self._ground:Fell(me.y) then
			self.Tossed, self._since = true, 0
			self._blow = { 0, 0 }
			up = if wet then SPIT else TOSS
		end
	end
	local moved = self._x and (math.abs(me.x - self._x) + math.abs(me.z - self._z)) / math.max(dt, 1e-3) or 99
	self._x, self._z = me.x, me.z
	self._still = if moved < 2 then self._still + dt else 0
	self.Still = self._still
	local room = self._made.rooms[self.Room]
	self.Leans = self:_lean(dt, self.Room, me, power, self.Leans)
	self._ground.Eaten = power == "blackhole"
	local hx, hz = Make.point(room, 0, ROOM.long / 2)
	local fx, fz = Make.point(room, 0, ROOM.long + 8)
	self.Out = Moves.at({ troubles = self._made.troubles, power = power }, seconds, {
		x = me.x,
		y = me.y,
		z = me.z,
		size = me.size,
		still = self._still,
		covered = room.shelter ~= nil,
		back = self.Back,
		hole = { x = hx, z = hz },
		fore = { x = fx, z = fz },
		was = self._was,
	})
	self._was = seconds
	if self.Out.up > 0 and not up and not self.Tossed and me.y <= HIGH + 40 then
		up = self.Out.up
	end
	return up
end

return Body
