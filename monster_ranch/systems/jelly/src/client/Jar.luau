--[[
	Jar: the glass jar one of the four heads sits on, from inside: a mouse door for kittens, a round wall, a floor. What is in it says
	the toy that has it (Frog, Sock, Fish).

		local jar = Jar.new(ctx, { x, z }, { id, within = fn(x, z) -> y, recipe | nil, wall = fn(x, z, r, low) -> x, z, went = fn(inside),
		                                       free = fn() -> boolean | nil: the glass holds nobody just now })
		                                       all of it in studs of the jar: its middle, its front +z, y over its plate
		jar:Frame() -> CFrame | nil            where the land has put it
		jar:Step(at) -> mine | nil, far        every frame; mine = where I am in it; nil: too far away to be drawn
		jar:Under(x, z, top) -> y, recipe      nil: I am not in there
		jar.inside                             jar:Leave()
		Jar.door(kit, frame) -> thing          the mouse door, to be dropped by whoever asked for it

	Inside is no other place: the same spot of the land with a floor and walls of its own (Mount:World).
]]

local Jar = {}
Jar.__index = Jar

local V, CF = Vector3.new, CFrame.new
local GLASS = 44 -- studs from the middle to the glass, inside
local DOOR = { angle = math.rad(50), wide = 3, shut = 64, out = 67, rim = 58 } -- seen from the front
local SEE = 260

Jar.FLOOR = 0.3

function Jar.new(ctx: any, place: any, room: any): any
	return setmetatable({ ctx = ctx, place = place, room = room, inside = false }, Jar)
end

function Jar.door(kit: any, frame: CFrame): any
	local s, c = math.sin(DOOR.angle), math.cos(DOOR.angle)
	return kit:Put(
		"jelly/mouse_door",
		frame * CF(s * DOOR.rim, 0, c * DOOR.rim) * CFrame.Angles(0, DOOR.angle, 0)
	)
end

function Jar:Frame(): CFrame?
	if self.frame == nil then
		self.frame = false
		local Land = self.ctx:Get("Land")
		for _, row in Land:Rows("jelly") do
			if
				row.recipe == "jelly/plate"
				and (row.x - self.place.x) ^ 2 + (row.z - self.place.z) ^ 2 < 400
			then
				self.frame = Land:Place(row, 1)
			end
		end
	end
	return self.frame or nil
end

-- u: into the door, v: across it.
local function door(x: number, z: number): (number, number)
	local s, c = math.sin(DOOR.angle), math.cos(DOOR.angle)
	return x * s + z * c, x * c - z * s
end

function Jar:Under(x: number, z: number, top: number): (number?, string?)
	if not self.inside then
		return nil, nil
	end
	local frame = self:Frame() :: CFrame
	local at = frame:PointToObjectSpace(V(x, frame.Y, z))
	local y, recipe = self.room.within(at.X, at.Z)
	if y and frame.Y + y <= top then
		return frame.Y + y, recipe
	end
	return frame.Y + Jar.FLOOR, "jelly/plate"
end

function Jar:_world(): any
	local frame, room = self:Frame() :: CFrame, self.room
	local base = frame.Y
	return {
		ground = function(): number
			return base + Jar.FLOOR
		end,
		floor = function(x: number, z: number, top: number): (number?, any)
			local at = frame:PointToObjectSpace(V(x, base, z))
			local y, recipe = room.within(at.X, at.Z)
			if y and base + y <= top then
				return base + y, { id = room.id, recipe = recipe }
			end
			return nil, nil
		end,
		push = function(x: number, z: number, r: number, low: number): (number, number, any, number)
			if room.free and room.free() then
				return x, z, nil, 0
			end
			local at = frame:PointToObjectSpace(V(x, base, z))
			local nx, nz = at.X, at.Z
			local u, v = door(nx, nz)
			if u > GLASS - 6 and math.abs(v) < DOOR.wide then
				return x, z, nil, 0 -- in the doorway
			end
			local far = math.sqrt(nx * nx + nz * nz)
			local most = GLASS - r
			if far > most then
				nx, nz = nx / far * most, nz / far * most
			end
			nx, nz = room.wall(nx, nz, r, low - base)
			local moved = math.sqrt((nx - at.X) ^ 2 + (nz - at.Z) ^ 2)
			if moved < 1e-3 then
				return x, z, nil, 0
			end
			local to = frame * V(nx, 0, nz)
			return to.X, to.Z, { id = "jelly_jar", recipe = "jelly/mould" }, moved
		end,
		roof = function(): (number, any)
			return math.huge, nil
		end,
	}
end

function Jar:_go(inside: boolean)
	if self.inside ~= inside then
		self.inside = inside
		self.room.went(inside)
		self.ctx:Get("Mount"):World(if inside then self:_world() else nil)
	end
end

function Jar:Leave()
	self:_go(false)
end

function Jar:Step(at: Vector3): (Vector3?, number)
	local frame = self:Frame()
	if not frame then
		return nil, math.huge
	end
	local mine = frame:PointToObjectSpace(at)
	local far = math.sqrt(mine.X ^ 2 + mine.Z ^ 2)
	if far > SEE then
		self:_go(false)
		return nil, far
	end
	local Mount = self.ctx:Get("Mount")
	local u, v = door(mine.X, mine.Z)
	if self.inside then
		if u > DOOR.out or far > DOOR.out + 6 or Mount:Size() > 0 or Mount:Busy() then
			self:_go(false)
		end
	elseif
		Mount:Size() == 0
		and not Mount:Busy()
		and u < DOOR.shut
		and u > GLASS
		and math.abs(v) < DOOR.wide
		and mine.Y < 8
	then
		self:_go(true)
	end
	return mine, far
end

return Jar
