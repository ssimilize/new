--[[
	Seams: two hollow things close beside each other are sewn together with a golden thread, by themselves. Seen from outside here;
	walking through them: World/Inside. An Extra of the yard.

		local seams = Seams.new(ctx, yard)        seams.all["p3 p7"] = { thing, key }
]]

local replicated = game:GetService("ReplicatedStorage")
local Rooms = require(replicated.Systems.Home.Rooms)
local Things = require(replicated.Systems.Home.Things)

local Seams = {}
Seams.__index = Seams

local LOOK = 0.4
local SEEN = 160

function Seams.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, look = 0, all = {}, known = {}, before = false }, Seams)
end

-- Where the thread lies: in the middle between both walls, across the way from one to the other.
function Seams:_spot(a: any, b: any): (CFrame, number)
	local one, two = Things.get(a.Id) :: any, Things.get(b.Id) :: any
	local from, to = a.At.Position, b.At.Position
	local way = (to - from) * Vector3.new(1, 0, 1)
	local rim, other = one.radius * a.grown.Goal, two.radius * b.grown.Goal
	local along = (rim + way.Magnitude - other) / 2
	local at = from + way.Unit * along
	local low = math.min(one.height * a.grown.Goal, two.height * b.grown.Goal, rim, other)
	at = Vector3.new(at.X, (from.Y + to.Y) / 2, at.Z)
	return CFrame.lookAt(at, at + way), low * 0.55 / 3
end

function Seams:_drop(name: string)
	self.ctx.World.Kit:Drop(self.all[name].thing)
	self.all[name] = nil
end

function Seams:_sync()
	local ctx, yard = self.ctx, self.yard
	local there = {}
	local near = yard.at and ((yard.plot.Position - yard.at) * Vector3.new(1, 0, 1)).Magnitude < SEEN
	for _, seam in if near then Rooms.seams(yard.want) else {} do
		local a, b = yard.pieces[seam.a], yard.pieces[seam.b]
		local open = yard.open == seam.a or yard.open == seam.b
		if seam.way ~= "above" and a and b and not open and not a.held and not b.held then
			local spot, scale = self:_spot(a, b)
			local name, own = seam.a .. " " .. seam.b, yard:_local(spot)
			local at = own.Position
			local key = string.format("%.1f %.1f %.1f %.2f", at.X, at.Y, at.Z, scale)
			there[name] = true
			local one = self.all[name]
			if not one or one.key ~= key then
				if one then
					self:_drop(name)
				end
				self.all[name] = {
					key = key,
					own = own,
					thing = ctx.World.Kit:Put(
						"toon/home_stitches",
						spot,
						{ parent = yard.folder, scale = scale }
					),
				}
				if self.before and not one and not self.known[name] then
					ctx.Stage.Sound:Play("unwrap", { at = spot.Position, pitch = 1.3 })
					ctx.Stage.Fx:Burst(
						"sparkle",
						spot.Position + Vector3.new(0, 3 * scale, 0),
						{ size = 2 * scale }
					)
				end
				self.known[name] = true
			end
		end
	end
	for name in table.clone(self.all) do
		if not there[name] then
			self:_drop(name)
			if not yard.open then
				self.known[name] = nil -- pulled apart: together again it is news once more
			end
		end
	end
	self.before = yard.settled -- what was sewn when one came is no news
end

function Seams:Moved()
	for _, one in self.all do
		one.thing:PivotTo(self.yard.plot * one.own)
	end
end

function Seams:Step(dt: number)
	self.look -= dt
	if self.look <= 0 then
		self.look = LOOK
		self:_sync()
	end
end

function Seams:Destroy()
	for name in table.clone(self.all) do
		self:_drop(name)
	end
end

return Seams
