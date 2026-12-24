--[[
	Prints, client: a warm print that says how large somebody has to be who stands in it, and grows or shrinks when that changes.

		local print = Prints.new(shelf, size)
		print:Want(size)     print:Right(boolean)      it lies still and rings, or breathes and waits
		print:Step(dt, at)   at = the ground under it, toes to +z        print:Destroy()
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Wide = require(ReplicatedStorage.Systems.Tasks.Kinds.Trail).wide

local CF = CFrame.new
local GROW = 0.45

local Prints = {}
Prints.__index = Prints

function Prints.new(shelf: any, size: number): any
	return setmetatable(
		{ shelf = shelf, size = size, from = Wide(size), since = -9, time = 0, right = false },
		Prints
	)
end

function Prints:_wide(): number
	local t = math.clamp((self.time - self.since) / GROW, 0, 1)
	return self.from + (Wide(self.size) - self.from) * Ease.outBack(t)
end

function Prints:Want(size: number)
	if size ~= self.size then
		self.from = self:_wide()
		self.size, self.since = size, self.time
	end
end

function Prints:Right(right: boolean): boolean
	local new = right and not self.right
	self.right = right
	return new
end

function Prints:Step(dt: number, at: CFrame)
	self.time += dt
	local wide = self:_wide()
	-- a thing of the kit has its size from the start: while it grows, a new one every few frames
	if not self.paw or math.abs(wide - self.shown) > wide * 0.08 or self.size ~= self.last then
		self:_drop()
		self.shown, self.last = wide, self.size
		self.paw = self.shelf.Kit:Put("toon/task_paw", at, { scale = wide / 10, shadow = false })
		self.glow = self.shelf.Kit:Put("toon/task_pawglow", at, { scale = wide / 10, shadow = false })
	end
	self.paw:PivotTo(at)
	local up = if self.right then 0.2 else 0.02 + 0.14 * math.sin(self.time * 4)
	self.glow:PivotTo(at * CF(0, up * math.max(1, wide / 10), 0))
end

function Prints:_drop()
	if self.paw then
		self.shelf.Kit:Drop(self.paw)
		self.shelf.Kit:Drop(self.glow)
		self.paw, self.glow = nil, nil
	end
end

function Prints:Destroy()
	self:_drop()
end

return Prints
