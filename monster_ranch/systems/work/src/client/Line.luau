--[[
	Line: the washing line between two posts beside the gate. What the small workers have made hangs there and waves in the wind, a knot in
	the string for every time it can still be used; when something is used up its peg is empty. An Extra of the yard.

		local line = Line.new(ctx, yard)
		line:Set(rows)                  { [work id] = uses }, global.Work.lines.u<id>
		line:Peg(index, n) -> Vector3   where the n-th of so many hangs, in the world: so what flies there arrives at the right peg
		line:Order() -> { work id }     what hangs there, from the gate outward
		line:Middle() -> Vector3
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)
local Works = require(replicated.Content.Works)

local Line = {}
Line.__index = Line

local SEEN = 150 -- studs
local HALF = 8.6 -- of the string between the posts
local HIGH, SAG = 6.4, 1.3
local SIZE = 0.8
local HANG = 2.9 -- studs one of them reaches down from its peg

function Line.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, rows = {}, all = {}, clock = 0, look = 0 }, Line)
end

function Line:_frame(): CFrame
	local gate = HomeConfig.GATE
	local flat = self.yard.plot * CFrame.new(gate.x - 23, 0, gate.z) * CFrame.Angles(0, math.rad(-18), 0)
	local Land, at = self.ctx:Get("Land"), flat.Position
	return flat.Rotation + Vector3.new(at.X, if Land then Land:Height(at.X, at.Z) else 0, at.Z)
end

function Line:Set(rows: any?)
	self.told = rows
	self.rows = rows or {}
	self.look = 0
end

function Line:Order(): { string }
	local list = {}
	for _, work in Works.List do
		if (self.rows[work.id] or 0) > 0 then
			table.insert(list, work.id)
		end
	end
	return list
end

local function rope(x: number): number
	return HIGH - SAG * (1 - (x / HALF) ^ 2)
end

function Line:_x(index: number, n: number): number
	return if n < 2 then 0 else HALF * 0.86 * (1 - 2 * (index - 1) / (n - 1)) -- the first beside the gate
end

function Line:Peg(index: number, n: number): Vector3
	local x = self:_x(index, n)
	return self:_frame() * Vector3.new(x, rope(x) - HANG * SIZE * 0.5, 0)
end

function Line:Middle(): Vector3
	return self:_frame() * Vector3.new(0, HIGH - 2, 0)
end

function Line:_drop(id: string)
	local one = self.all[id]
	self.all[id] = nil
	for _, thing in one.things do
		self.ctx.World.Kit:Drop(thing)
	end
end

function Line:_hang(frame: CFrame)
	local Kit, order = self.ctx.World.Kit, self:Order()
	for id, one in table.clone(self.all) do
		if one.uses ~= self.rows[id] then
			self:_drop(id)
		end
	end
	for index, id in order do
		local x = self:_x(index, #order)
		local one = self.all[id]
		if not one then
			one = { uses = self.rows[id], things = {}, x = x, swing = 0.5 }
			self.all[id] = one
			for n = 1, one.uses do
				local knot = Kit:Put(
					"toon/work_peg",
					frame,
					{ parent = self.yard.folder, shadow = false, scale = SIZE }
				)
				table.insert(one.things, knot)
				one.knots = n
			end
			local names = { "toon/made_" .. id, "toon/made_" .. id .. "_top" }
			for n, name in names do
				if Kit:Has(name) then
					local thing =
						Kit:Put(name, frame, { parent = self.yard.folder, shadow = false, scale = SIZE })
					table.insert(one.things, thing)
					if n == 2 then
						one.top = thing
					else
						one.body = thing
					end
				end
			end
		end
		one.goal = x
	end
end

function Line:Step(dt: number)
	self.clock += dt
	self.look -= dt
	local at = self.yard.at
	if self.look <= 0 and at then
		self.look = 0.5
		local frame = self:_frame()
		local near = ((frame.Position - at) * Vector3.new(1, 0, 1)).Magnitude < SEEN
		if not near then
			self:_clear()
		else
			if not self.post then
				self.post = self.ctx.World.Kit:Put("toon/work_line", frame, { parent = self.yard.folder })
			end
			self.at = frame
			self:_hang(frame)
		end
	end
	if not self.post then
		return
	end
	for _, one in self.all do
		one.x += (one.goal - one.x) * math.min(1, dt * 5) -- they move up when a peg is free
		one.swing *= math.exp(-dt * 1.4)
		local wind = 0.09 * math.sin(self.clock * 1.7 + one.x) + one.swing * math.sin(self.clock * 7)
		local peg = self.at * CFrame.new(one.x, rope(one.x), 0)
		for n = 1, one.knots do
			one.things[n]:PivotTo(peg * CFrame.new((n - (one.knots + 1) / 2) * 0.55, 0, 0))
		end
		local hang = peg
			* CFrame.Angles(wind, 0.2 * math.sin(self.clock * 0.6 + one.x), 0)
			* CFrame.new(0, -HANG * SIZE, 0)
		if one.body then
			one.body:PivotTo(hang)
		end
		if one.top then
			one.top:PivotTo(
				hang
					* CFrame.new(0, 2 * SIZE, 0.2 * SIZE)
					* CFrame.Angles(0, 0, self.clock * 1.3 % (2 * math.pi))
			)
		end
	end
end

function Line:_clear()
	for id in table.clone(self.all) do
		self:_drop(id)
	end
	if self.post then
		self.ctx.World.Kit:Drop(self.post)
		self.post = nil
	end
end

function Line:Destroy()
	self:_clear()
end

return Line
