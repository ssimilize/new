--[[
	Paws: before the door of a Hill, in gold, the paw of each family of hers that has won alone against one like it (NUMBERS.md 22.17).

		local paws = Paws.new(ctx, row)      paws:Step(list, near)      list = profile.Hills.paws[key]      paws:Destroy()
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Hollow = require(Hills.Hollow)

local Paws = {}
Paws.__index = Paws

local WIDE, FAR = 7, 17 -- studs from one to the next, and from the door
local MOST = 12

function Paws.new(ctx: any, row: any): any
	return setmetatable({ ctx = ctx, row = row, things = {}, n = 0 }, Paws)
end

-- In two rows on both sides of the way, the first ones nearest to it.
function Paws:_place(n: number): CFrame
	local x, z, turn = Hollow.door(self.row)
	local side = if n % 2 == 1 then 1 else -1
	local at = CFrame.new(x, 0, z)
		* CFrame.Angles(0, turn, 0)
		* CFrame.new(side * 9, 0, FAR + (n - 1) // 2 * WIDE)
		* CFrame.Angles(0, side * 0.35, 0)
	return at + Vector3.new(0, self.ctx:Get("Land"):Height(at.X, at.Z) + 0.35, 0)
end

function Paws:Step(list: any, near: boolean)
	local Kit, n = self.ctx.World.Kit, 0
	for _ in if near and list then list else {} do
		n = math.min(n + 1, MOST)
	end
	if n < self.n then
		for _, thing in self.things do
			Kit:Drop(thing)
		end
		table.clear(self.things)
		self.n = 0
	elseif n > self.n and Kit:Expect({ "cord/paw" }) then
		for i = self.n + 1, n do
			local at = self:_place(i)
			self.things[i] = Kit:Put("cord/paw", at)
			if self.was == i - 1 then -- while I stand there
				self.ctx.Stage.Sound:Play("star", { at = at.Position })
				self.ctx.Stage.Fx:Burst("sparkle", at.Position, { size = 2 })
			end
		end
		self.n = n
	end
	self.was = if near then self.n else nil
end

function Paws:Destroy()
	self:Step(nil, false)
end

return Paws
