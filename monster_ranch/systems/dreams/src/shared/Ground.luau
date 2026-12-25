--[[
	Ground: a floor of a dream as riding feels it (Motion of system mount asks: ground floor push roof wind). Pure: boxes out of the same plan
	that is drawn, so what one sees is what one stands on. All rooms turn by quarters, so every box lies straight.

	  Ground.new(made, place) -> g            made = Make.floor; places are studs of the slot, heights from Config.HIGH up
	  g.ground g.floor g.push g.roof g.wind   what Motion.step wants as `world`: give it g
	  g:Of(role) -> { box }                   box = { item, room, x0 x1 z0 z1 y0 y1, off, recipe }
	  g:Gate(room, open)   g:Toy(room, size)   g:Tear(room, row)     what the server says, or what one has done oneself
	  g:Friends(list)                         { { x, z, size } } those who were set down: a bridge over a hole, or a back with a tail to walk up
	  g:Down(room, all)                       the wall with the crack: a hole as high as the wall, or all of it is gone
	  g:At(seconds)                           where those who march and swim are now; the picture asks Ground.folk and Ground.boat too
	  g.Eaten = true                          the button hole has swallowed those who march, and the wind
	  g:Fell(y) -> boolean                    out at the bottom
	  Ground.folk(item, room, seconds) -> right       Ground.boat(item, room, seconds) -> ahead
]]

local Config = require(script.Parent.Config)
local Make = require(script.Parent.Make)
local Plan = require(script.Parent.Plan)

local HIGH, BODY = Config.HIGH, Config.BODY
local PIT = 1 -- the ground of a pit: riding makes water of everything below 0
local CELL = 48
local SOLID = require(script.Parent.Parent.Mount.Config).SOLID -- what is lower than this share of a body is nothing to it
local min, max, floor, sqrt, huge = math.min, math.max, math.floor, math.sqrt, math.huge

local Ground = {}
Ground.__index = Ground

Ground.Holes = { gap = 72, canyon = 50 } -- where the hole of a room begins (Plan)
local LANE = 76 -- half the way of those who march; then they start again on the other side

function Ground.folk(item: any, room: any, seconds: number): number
	local way = 2 * LANE
	return ((item.phase * way + seconds * room.pace) % way - LANE) * item.way
end

-- Boats go to and fro between the banks and wait a moment at each.
function Ground.boat(item: any, room: any, seconds: number): number
	local share = (seconds / 9 + item.phase) % 1
	local there = if share < 0.5 then share * 2 else 2 - share * 2
	there = math.clamp(there * 1.5 - 0.25, 0, 1)
	return 56 + 5 + there * (room.wide - 10)
end

local function box(
	self: any,
	frame: any,
	room: number,
	item: any,
	right: number,
	ahead: number,
	wide: number,
	long: number
): any
	local ax, az = Make.point(frame, right - wide / 2, ahead - long / 2)
	local bx, bz = Make.point(frame, right + wide / 2, ahead + long / 2)
	local one: any = {
		item = item,
		room = room,
		frame = frame,
		x0 = min(ax, bx),
		x1 = max(ax, bx),
		z0 = min(az, bz),
		z1 = max(az, bz),
		y0 = HIGH + item.up,
		y1 = HIGH + item.up + item.high,
		off = false,
	}
	if item.role then
		self._roles[item.role] = self._roles[item.role] or {}
		table.insert(self._roles[item.role], one)
	end
	return one
end

local function still(self: any, one: any)
	for a = floor(one.x0 / CELL), floor(one.x1 / CELL) do
		for b = floor(one.z0 / CELL), floor(one.z1 / CELL) do
			local key = a * 4096 + b
			local cell = self._cells[key]
			if not cell then
				cell = {}
				self._cells[key] = cell
			end
			table.insert(cell, one)
		end
	end
end

-- Things that move or change are few: they are looked at one by one.
local LIVE = { gate = true, toy = true, folk = true, boat = true, paper = true }
local FOLK_WIDE = 7

local function add(self: any, list: { any }, frame: any, room: number)
	for _, item in list do
		if item.role == "toy" then
			local one = box(self, frame, room, item, item.right, item.ahead, 1, 1)
			table.insert(self._live, one)
			self:_toy(one, item.natural)
		elseif item.role == "folk" then
			table.insert(self._live, box(self, frame, room, item, 0, item.ahead, FOLK_WIDE, FOLK_WIDE))
		elseif item.role == "boat" then
			table.insert(self._live, box(self, frame, room, item, 0, item.ahead, 14, 10))
		elseif item.shape == "mark" or item.shape == "wind" or item.shape == "water" then
			box(self, frame, room, item, item.right, item.ahead, item.wide, item.long)
		elseif item.shape == "ramp" then
			local one = box(self, frame, room, item, item.right, item.ahead, item.wide, item.long)
			-- Its top falls from the near end to the far one; turned around it rises.
			one.ramp = if item.turn == 180 then 1 else -1
			still(self, one)
		elseif item.shape == "door" then
			local side = 2.4
			for _, sign in { -1, 1 } do
				still(
					self,
					box(
						self,
						frame,
						room,
						item,
						item.right + sign * (item.wide + side) / 2,
						item.ahead,
						side,
						item.long
					)
				)
			end
		elseif item.role == "shelter" then
			local post = table.clone(item)
			post.role = nil
			still(self, box(self, frame, room, post, item.right, item.ahead, 3, 3))
		elseif
			item.solid
			and (
				item.shape == "tile"
				or item.shape == "wall"
				or item.shape == "block"
				or item.shape == "plate"
			)
		then
			local one = box(self, frame, room, item, item.right, item.ahead, item.wide, item.long)
			if LIVE[item.role] then
				table.insert(self._live, one)
			else
				still(self, one)
			end
		end
	end
end

function Ground.new(made: any, place: any): any
	local self: any = setmetatable({ Made = made, _cells = {}, _live = {}, _roles = {} }, Ground)
	add(self, Plan.start(place), made.start, 0)
	for index, room in made.rooms do
		add(self, Plan.room(room, place), room, index)
	end
	add(self, Plan.doors(place), made.doors, #made.rooms + 1)

	local none = {}
	local function each(x: number, z: number): ({ any }, { any })
		return self._cells[floor(x / CELL) * 4096 + floor(z / CELL)] or none, self._live
	end
	local function topOf(one: any, x: number, z: number): number
		if not one.ramp then
			return one.y1
		end
		local _, ahead = Make.inside(one.frame, x, z)
		local share = math.clamp((ahead - one.item.ahead) / one.item.long + 0.5, 0, 1)
		return one.y0 + one.item.high * (if one.ramp > 0 then share else 1 - share)
	end

	function self.ground(_x: number, _z: number): number
		return PIT
	end
	function self.floor(x: number, z: number, top: number, tall: number): (number?, any)
		local best, thing = nil, nil
		for _, list in { each(x, z) } do
			for _, one in list do
				if not one.off and x >= one.x0 and x <= one.x1 and z >= one.z0 and z <= one.z1 then
					local y = topOf(one, x, z)
					if
						y <= top
						and (best == nil or y > best)
						and not (one.small and one.y1 - one.y0 < tall * SOLID)
					then
						best, thing = y, one
					end
				end
			end
		end
		return best, thing
	end
	function self.push(
		x: number,
		z: number,
		r: number,
		low: number,
		high: number,
		tall: number
	): (number, number, any, number)
		local hit, far = nil, 0
		local function list(boxes: { any })
			for _, one in boxes do
				if
					one.off
					or one.y0 >= high
					or one.y1 <= low
					or (one.small and one.y1 - one.y0 < tall * SOLID)
				then
					continue
				end
				local nx, nz = math.clamp(x, one.x0, one.x1), math.clamp(z, one.z0, one.z1)
				local dx, dz = x - nx, z - nz
				local d = dx * dx + dz * dz
				if d < 1e-8 and one.y1 <= low + 3 then
					continue -- she came from above, faster than a frame: the floor lifts her onto it
				end
				if d >= r * r or (one.ramp and topOf(one, nx, nz) <= low) then
					continue
				end
				local deep
				if d > 1e-8 then
					d = sqrt(d)
					deep = r - d
					x, z = x + dx / d * deep, z + dz / d * deep
				else -- the middle is inside: out by the nearest side
					local w, e, n, s = x - one.x0, one.x1 - x, z - one.z0, one.z1 - z
					local least = min(w, e, n, s)
					deep = least + r
					if least == w then
						x = one.x0 - r
					elseif least == e then
						x = one.x1 + r
					elseif least == n then
						z = one.z0 - r
					else
						z = one.z1 + r
					end
				end
				if deep > far then
					hit, far = one, deep
				end
			end
		end
		list(self._live)
		-- A body can be wider than a cell.
		local seen = {}
		for a = floor((x - r) / CELL), floor((x + r) / CELL) do
			for b = floor((z - r) / CELL), floor((z + r) / CELL) do
				local cell = self._cells[a * 4096 + b]
				if cell and not seen[cell] then
					seen[cell] = true
					list(cell)
				end
			end
		end
		return x, z, hit, far
	end
	function self.roof(x: number, z: number, r: number, low: number, _tall: number): (number, any)
		local best, thing = huge, nil
		for _, list in { each(x, z) } do
			for _, one in list do
				if
					not one.off
					and one.y0 > low
					and one.y0 < best
					and x > one.x0 - r * 0.5
					and x < one.x1 + r * 0.5
					and z > one.z0 - r * 0.5
					and z < one.z1 + r * 0.5
				then
					best, thing = one.y0, one
				end
			end
		end
		return best, thing
	end
	-- Gusts blow whoever is too light out of the room again, but not down in the groove.
	function self.wind(x: number, y: number, z: number, size: number): (number, number)
		for _, one in if self.Eaten then none else self._roles.wind or none do
			local room = made.rooms[one.room]
			if
				BODY.weight[size + 1] < room.force
				and x > one.x0
				and x < one.x1
				and z > one.z0
				and z < one.z1
				and y + BODY.high[size + 1] > HIGH + 0.4
			then
				local ax, az = Make.point(one.frame, 0, 0)
				local bx, bz = Make.point(one.frame, 0, -1)
				local blow = if size == 0 then 34 else 78
				return (bx - ax) * blow, (bz - az) * blow
			end
		end
		return 0, 0
	end
	self:At(0)
	return self
end

function Ground:Of(role: string): { any }
	return self._roles[role] or {}
end

local function move(one: any, right: number, ahead: number, wide: number, long: number)
	local ax, az = Make.point(one.frame, right - wide / 2, ahead - long / 2)
	local bx, bz = Make.point(one.frame, right + wide / 2, ahead + long / 2)
	one.x0, one.x1, one.z0, one.z1 = min(ax, bx), max(ax, bx), min(az, bz), max(az, bz)
end

-- A bridge lies in its hole with its top at the ground and reaches over it from the size that is asked; a cushion throws; a weight just stands.
function Ground:_toy(one: any, size: number)
	local item, high = one.item, BODY.high[size + 1]
	one.size = size
	if item.top then
		local room = self.Made.rooms[one.room]
		local reaches = size >= room.toy.needs
		one.off = not reaches
		one.y0, one.y1 = HIGH - high, HIGH
		move(one, item.right, item.ahead, BODY.wide[size + 1] + 4, room.wide + 8)
	else
		one.small = true
		one.y0, one.y1 = HIGH + item.up, HIGH + item.up + high * (if item.bounce then 0.5 else 0.8)
		one.recipe = if item.bounce and size >= 1 then "dream/cushion" else nil
		move(one, item.right, item.ahead, high * 0.9, high * 0.9)
	end
end

function Ground:Toy(room: number, size: number)
	for _, one in self:Of("toy") do
		if one.room == room and one.size ~= size then
			self:_toy(one, size)
		end
	end
end

function Ground:Gate(room: number, open: boolean)
	for _, one in self:Of("gate") do
		if one.room == room then
			one.off = open
		end
	end
end

function Ground:Tear(room: number, row: number)
	for _, one in self:Of("paper") do
		if one.room == room and one.item.row == row then
			one.off = true
		end
	end
end

function Ground:At(seconds: number)
	for _, one in self:Of("folk") do
		local room = self.Made.rooms[one.room]
		local right = Ground.folk(one.item, room, seconds)
		one.small = true
		one.off = self.Eaten == true
		one.y0, one.y1 = HIGH + room.under, HIGH + one.item.size
		move(one, right, one.item.ahead, FOLK_WIDE, FOLK_WIDE)
	end
	for _, one in self:Of("boat") do
		local room = self.Made.rooms[one.room]
		one.y0, one.y1 = HIGH - 2.4, HIGH + 0.2
		local x, z = one.x0, one.z0
		move(one, 0, Ground.boat(one.item, room, seconds), 14, 12)
		-- How fast it goes, for whoever stands on it.
		local dt = seconds - (one.at or seconds)
		one.vx, one.vz =
			if dt > 0 and dt < 1 then (one.x0 - x) / dt else 0,
			if dt > 0 and dt < 1 then (one.z0 - z) / dt else 0
		one.at = seconds
	end
end

-- Whoever is long enough and lies near a hole lies over it. Before a ledge he sits down, and his tail is the way up.
function Ground:Friends(list: { any })
	for index = #self._live, 1, -1 do
		if self._live[index].friend then
			table.remove(self._live, index)
		end
	end
	for _, one in list do
		local wide, long, high = BODY.wide[one.size + 1], BODY.long[one.size + 1], BODY.high[one.size + 1]
		for index, room in self.Made.rooms do
			local right, ahead = Make.inside(room, one.x, one.z)
			if
				math.abs(right) > Config.ROOM.wide / 2 + 10
				or ahead < -20
				or ahead > Config.ROOM.long + 10
			then
				continue
			end
			local function put(more: any, r: number, a: number, w: number, l: number): any
				local item = { up = more.up or 0, high = more.high, ahead = a, long = l, right = r, wide = w }
				local made = box(self, room, index, item, r, a, w, l)
				made.friend, made.ramp = one, more.ramp
				table.insert(self._live, made)
				return made
			end
			local hole = Ground.Holes[room.id]
			if hole and long >= room.wide + 4 and ahead > hole - 40 and ahead < hole + room.wide + 40 then
				put({ up = -6, high = 7 }, right, hole + room.wide / 2, wide, room.wide + 8)
			else
				local back = high * 0.86
				put({ high = back }, right, ahead, wide * 0.7, wide * 0.9)
				if one.size >= 2 then
					local tail = back * 1.7
					put({ high = back, ramp = 1 }, right, ahead - wide * 0.45 - tail / 2, 7, tail)
				end
			end
			break
		end
	end
end

function Ground:Down(room: number, all: boolean)
	for _, one in self:Of("crackwall") do
		if one.room == room and (all or one.item.over) then
			one.off = true
		end
	end
end

function Ground:Fell(y: number): boolean
	return y < HIGH - 34
end

return Ground
