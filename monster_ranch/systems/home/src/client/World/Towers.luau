--[[
	Lets the towers of a ranch sway (numbers: shared/Sway). Only the picture leans, on this phone alone: the solids stay where they
	are, so a tower stands still while somebody is on it, inside it, or while something in it grows.

		towers = Towers.new(ctx, yard)    towers:Step(dt, beat)    writes yard.bends[slot of a carrier] = { axis in the world, angle }
		and yard.loose[slot] = true for everything that leans just now
]]

local replicated = game:GetService("ReplicatedStorage")
local Stack = require(replicated.Systems.Home.Stack)
local Sway = require(replicated.Systems.Home.Sway)
local Things = require(replicated.Systems.Home.Things)

local Towers = {}
Towers.__index = Towers

local AGAIN = 0.3 -- seconds: which towers are there, which are near
local MOST, FAR = 3, 350 -- so many sway at once; studs
local ROOM = 8 -- studs around it: somebody so near its axis and off the ground may be about to land on it
local SOFT = 7 -- how fast it comes to rest and starts again
local FLAT = Vector3.new(1, 0, 1)

function Towers.new(ctx: any, yard: any): any
	yard.bends, yard.loose = {}, {}
	return setmetatable({ ctx = ctx, yard = yard, look = 0, all = {}, known = nil, clock = 0 }, Towers)
end

-- { root = tower } of everything that stands on something, with its height and width as it is drawn.
function Towers:_find(): { [string]: any }
	local yard, found = self.yard, {}
	for slot, spot in yard.want do
		if spot.on and (spot.at or "top") == "top" then
			local root, below = Stack.root(yard.want, slot)
			local tower = found[root]
			if not tower then
				tower = { root = root, slots = {}, joints = 0, high = 0, wide = 0, count = 0 }
				found[root] = tower
			end
			tower.joints = math.max(tower.joints, below)
			tower.count += 1
		end
	end
	for root, tower in found do
		local foot = yard.pieces[root]
		for _, slot in Stack.all(yard.want, root) do
			local piece, spot = yard.pieces[slot], yard.want[slot]
			table.insert(tower.slots, slot)
			if piece and foot then
				local thing = Things.get(spot.recipe) :: any
				tower.high = math.max(
					tower.high,
					piece.At.Position.Y - foot.At.Position.Y + thing.height * piece.Scale
				)
				tower.wide = math.max(tower.wide, thing.radius * piece.Scale)
			end
		end
	end
	return found
end

function Towers:_look()
	local yard, old = self.yard, self.all
	local found, near = self:_find(), {}
	for root, tower in found do
		local was = old[root]
		tower.share, tower.x, tower.z, tower.since =
			was and was.share or 0, was and was.x or 0, was and was.z or 0, was and was.since or 99
		local a = (string.byte(root, -1) * 2.4) % (2 * math.pi) -- each has a side it likes
		tower.way = Vector3.new(math.cos(a), 0, math.sin(a))
		if self.known and yard.settled and tower.count > (self.known[root] or 0) then
			tower.since = 0
			local top = yard.pieces[root]
			if top then
				self.ctx.Stage.Sound:Play("creak", { at = top.At.Position, volume = 0.5 })
			end
		end
		if yard.pieces[root] and yard.at then
			tower.away = ((yard.pieces[root].At.Position - yard.at) * FLAT).Magnitude
			if tower.away < FAR then
				table.insert(near, tower)
			end
		end
	end
	if next(yard.want) then
		self.known = {}
		for root, tower in found do
			self.known[root] = tower.count
		end
	end
	for root, tower in old do
		if not found[root] then
			self:_still(tower)
		end
	end
	table.sort(near, function(a, b)
		return a.away < b.away
	end)
	for index, tower in near do
		tower.may = index <= MOST
	end
	self.all = found
end

function Towers:_still(tower: any)
	for _, slot in tower.slots do
		self.yard.bends[slot], self.yard.loose[slot] = nil, nil
	end
end

function Towers:_rests(tower: any): boolean
	local yard = self.yard
	local foot = yard.pieces[tower.root]
	if not tower.may or not foot or yard.walks then
		return true
	end
	for _, slot in tower.slots do
		local piece = yard.pieces[slot]
		if yard.open == slot or piece and piece.growing then
			return true
		end
	end
	local me = yard.me()
	local way = me and me - foot.At.Position
	return way ~= nil and way.Y > 6 and (way * FLAT).Magnitude < tower.wide + ROOM
end

function Towers:Step(dt: number, beat: number)
	local yard = self.yard
	self.look -= dt
	if self.look <= 0 then
		self.look = AGAIN
		self:_look()
	end
	for _, tower in self.all do
		tower.since += dt
		local rests = self:_rests(tower)
		local soft = 1 - math.exp(-SOFT * dt)
		tower.share += ((if rests then 0 else 1) - tower.share) * soft
		if rests and tower.share < 0.02 then
			if tower.leans then
				tower.leans, tower.share = false, 0
				self:_still(tower)
			end
			continue
		end
		tower.leans = true
		local foot, me = yard.pieces[tower.root], yard.me()
		local x, z = 0, 0
		if me and foot then
			local way = (me - foot.At.Position) * FLAT
			if way.Magnitude > 0.5 then
				local lean = way.Unit * Sway.lean(tower.high, tower.wide, way.Magnitude - tower.wide)
				x, z = lean.X, lean.Z
			end
		end
		local slow = 1 - math.exp(-2 * dt)
		tower.x += (x - tower.x) * slow
		tower.z += (z - tower.z) * slow
		local to = tower.way
				* (Sway.breath(tower.high, tower.wide, beat) + Sway.THINK * Sway.think(tower.since))
			+ Vector3.new(tower.x, 0, tower.z)
		local total = to.Magnitude * tower.share * yard.much()
		local bend = if total > 0.01
			then {
				axis = Vector3.new(0, 1, 0):Cross(to.Unit),
				angle = math.rad(Sway.joint(total, tower.joints)),
			}
			else nil
		for _, slot in tower.slots do
			yard.bends[slot], yard.loose[slot] = bend, true
		end
	end
end

function Towers:Destroy()
	table.clear(self.yard.bends)
	table.clear(self.yard.loose)
end

return Towers
