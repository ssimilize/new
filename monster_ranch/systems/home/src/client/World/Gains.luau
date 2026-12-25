--[[
	Gains: what the home steps leave standing, on every ranch one can see, as his sign promised it (Config.BRINGS): from step 3 a bell at the
	gate, whoever touches it calls all who live here; from 6 a hem around the lawn, sewn from the cloth of the nine lands; from 8 the flag of
	the parade beside the gate; at 10 a little one asleep on his head. (Rooms, shops and the letterbox are at home elsewhere.)

		local gains = Gains.new(ctx, yard)      an Extra of every yard
]]

local replicated = game:GetService("ReplicatedStorage")
local Config = require(replicated.Systems.Home.Config)
local Prompt = require(script.Parent.Prompt)

local Gains = {}
Gains.__index = Gains

local SEEN, MADE = 220, 40
local V = Vector3.new

-- Where each stands, in the frame of the ranch: x, y, z, scale.
local ROWS: { any } = {
	{
		id = "bell",
		from = 3,
		at = function()
			return Config.GATE.x + 5.4, 0, Config.GATE.z - 5, 1
		end,
	},
	{
		id = "hem",
		from = 6,
		at = function(edge: number)
			return 0, 0, 0, (edge + 1.6) / MADE
		end,
	},
	{
		id = "flag",
		from = 8,
		at = function()
			return Config.GATE.x - 10.5, 0, Config.GATE.z - 1, 1.7 -- beside the gate: over it hang the flags of her chains
		end,
	},
	{
		id = "little",
		from = 10,
		still = true, -- while he walks he has it on his head, and that is walk's
		at = function()
			return 0, 0, 0, 2 -- on his nose, wherever he has that (Step)
		end,
	},
}

function Gains.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, look = 0, clock = 0, rung = -9, all = {} }, Gains)
end

function Gains:_ring()
	if self.clock < self.rung + 1.2 then
		return
	end
	self.rung = self.clock
	local at = self.all.bell.thing:GetPivot().Position + V(0, 4.6, 0)
	self.ctx.Stage.Sound:Play("bell", { at = at, pitch = 1 })
	self.ctx.Stage.Buzz("medium")
	local folk = self.yard.extras.folk
	if folk then
		folk:Called()
	end
end

function Gains:_put(row: any)
	local ctx = self.ctx
	local one: any = {
		row = row,
		thing = ctx.World.Kit:Put(
			"toon/home_" .. row.id,
			CFrame.new(),
			{ parent = self.yard.folder, scale = select(4, row.at(self.edge)) }
		),
	}
	self.all[row.id] = one
	if row.id == "bell" then
		one.swing = ctx.World.Kit:Put("toon/home_bell_cup", CFrame.new(), { parent = self.yard.folder })
		one.stop = Prompt(ctx, {
			At = function()
				return one.thing:GetPivot().Position + V(0, 4.4, 0)
			end,
			Size = 3,
			Near = 9,
			Far = 60,
			Icon = "note",
			Name = "HomeBell",
			On = function()
				return not self.yard.quiet and not self.yard.rests
			end,
			Do = function()
				self:_ring()
			end,
		})
	end
end

function Gains:_drop(id: string)
	local one = self.all[id]
	if one then
		self.all[id] = nil
		if one.stop then
			one.stop()
			self.ctx.World.Kit:Drop(one.swing)
		end
		self.ctx.World.Kit:Drop(one.thing)
	end
end

function Gains:_sync()
	local yard = self.yard
	local place = yard.extras.place
	local step = if place and place.pieces.rim then place:_step() else 0
	local edge = if step > 0 then Config.STEPS[step].edge else 0
	if edge ~= self.edge then -- the lawn has grown: the hem is let out
		self:_drop("hem")
		self.edge = edge
	end
	local near = yard.at and ((yard.plot.Position - yard.at) * V(1, 0, 1)).Magnitude < SEEN
	for _, row in ROWS do
		local want = near and step >= row.from and not (row.still and yard.walks)
		if want and not self.all[row.id] then
			self:_put(row)
		elseif not want then
			self:_drop(row.id)
		end
	end
end

function Gains:Step(dt: number)
	self.clock += dt
	self.look -= dt
	if self.look <= 0 then
		self.look = 0.5
		self:_sync()
	end
	for id, one in self.all do
		local x, y, z = one.row.at(self.edge)
		local frame = self.yard:Frame({ x = x, z = z, turn = 0 }) * CFrame.new(0, y, 0)
		if id == "flag" then
			frame *= CFrame.Angles(0, math.sin(self.clock * 1.3) * 0.12, math.sin(self.clock * 2.1) * 0.03)
		elseif id == "little" then -- it breathes
			local eye = self.yard.extras.place.pieces.eye
			frame = if eye
				then eye.Head * CFrame.new(0, 9.2 + math.sin(self.clock * 1.6) * 0.09, 46) * CFrame.Angles(
					0,
					0.5,
					0
				)
				else frame
		elseif id == "bell" then
			local since = self.clock - self.rung
			local swing = math.exp(-1.6 * since) * math.sin(since * 9) * 0.8
			one.swing:PivotTo(frame * CFrame.new(0, 6.1, 0) * CFrame.Angles(swing, 0, 0))
		end
		one.thing:PivotTo(frame)
	end
end

function Gains:Destroy()
	for id in table.clone(self.all) do
		self:_drop(id)
	end
end

return Gains
