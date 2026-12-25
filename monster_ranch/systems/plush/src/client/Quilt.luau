--[[
	Quilt: her quilt gives way to the zip. Both halves go apart as far as it is open, so that one sees the light under it and falls in; and whoever
	pulls it as a house is carried on the padding (shared/Quilt).

	  Quilt.new(ctx) -> quilt
	  quilt:Step(dt, out, mine, size)      out = how far the zip is open; mine = I have its cord
	  quilt:Destroy()                      everything lies as the land has it
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Plush
local Config = require(Shared.Config)
local Rules = require(Shared.Quilt)

local Quilt = {}
Quilt.__index = Quilt

local SIDES = { ["plush/belly_in"] = -1, ["plush/belly_out"] = 1 }
local FLOOR = "plush_quilt"
local HOUSE = 2

function Quilt.new(ctx: any): any
	return setmetatable({ ctx = ctx, halves = nil, up = 0, floor = false }, Quilt)
end

function Quilt:_find()
	self.halves = {}
	local count = {}
	for _, row in self.ctx:Get("Land"):Rows("plush") do
		local side = SIDES[row.recipe]
		if side then
			count[row.recipe] = (count[row.recipe] or 0) + 1
			table.insert(
				self.halves,
				{ row = row, side = side, length = count[row.recipe], shift = 0, solid = 0 }
			)
		end
	end
end

-- The wall goes with its picture, or she bumps into nothing.
function Quilt:_wall(half: any, shift: number)
	if half.solid == shift then
		return
	end
	local solids, row = self.ctx:Get("Mount"):Solids(), half.row
	if not solids then
		return
	end
	local at = self.ctx:Get("Land"):Place(row).Position
	solids:Near(at.X, at.Z, 80, function(thing)
		if thing.tag == row then
			half.found = thing
		end
	end)
	local thing = half.found
	half.found = nil
	if thing then
		solids:Set(
			thing.id,
			thing.recipe,
			thing.x,
			thing.y,
			thing.z + shift - half.solid,
			thing.yaw,
			thing.scale,
			row
		)
		half.solid = shift
	end
end

function Quilt:_lay(out: number)
	local Land = self.ctx:Get("Land")
	local open = Rules.parts(out)
	for _, half in self.halves do
		local share = open[half.length] or 0
		local shift = half.side * Rules.shift(share)
		if math.abs(shift - half.shift) > 0.02 or (shift == 0 and half.shift ~= 0) then
			half.shift = shift
			half.moved = true
		end
		self:_wall(half, if share > 0.6 then half.side * Rules.shift(1) else 0)
	end
	-- One half is fastened to the other and goes with it: both are laid again, the upper one last.
	for _, half in self.halves do
		if half.moved and not half.row.on then
			for _, other in self.halves do
				other.moved = other.moved or other.row.on == half.row
			end
		end
	end
	for _, fastened in { false, true } do
		for _, half in self.halves do
			if half.moved and (half.row.on ~= nil) == fastened then
				half.moved = nil
				Land:Lay(half.row, if half.shift == 0 then nil else CFrame.new(0, 0, half.shift))
			end
		end
	end
end

function Quilt:Step(dt: number, out: number, mine: boolean, size: number)
	local Mount = self.ctx:Get("Mount")
	if not self.halves then
		self:_find()
	end
	self:_lay(out)
	local goal = if mine and size == HOUSE then 1 else 0
	self.up += math.clamp(goal - self.up, -dt * 4, dt * 2)
	if (self.up > 0) ~= self.floor then
		self.floor = self.up > 0
		local Land = self.ctx:Get("Land")
		Mount:Floor(
			FLOOR,
			if self.floor
				then function(wx, wz)
					local lift = Rules.lift(wx - Config.LAND.x, wz - Config.LAND.z)
					return if lift > 0.05 then Land:Height(wx, wz) + lift * self.up else nil
				end
				else nil
		)
	end
	-- The slider of the land is out of sight while ours runs along: nobody bumps into it.
	if mine ~= self.mine then
		self.mine = mine
		local solids = Mount:Solids()
		local x, z = Config.at(Config.ById.zip.x, Config.ById.zip.z)
		for _, thing in if solids then { self.metal } else {} do
			thing.soft = false
		end
		self.metal = nil
		if mine and solids then
			solids:Near(x, z, 40, function(thing)
				if thing.recipe == "plush/slider" then
					thing.soft, self.metal = true, thing
				end
			end)
		end
	end
end

function Quilt:Destroy()
	if self.floor then
		self.ctx:Get("Mount"):Floor(FLOOR, nil)
	end
	if self.metal then
		self.metal.soft = false
	end
	for _, half in self.halves or {} do
		self.ctx:Get("Land"):Lay(half.row, nil)
		self:_wall(half, 0)
	end
	self.halves, self.metal, self.mine, self.up, self.floor = nil, nil, nil, 0, false
end

return Quilt
