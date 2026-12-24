--[[
	Swap: takes a thing of the land out of sight for a moment and puts another in its place: her shut eyes for open ones, the shadow for the rabbit.

	  Swap.new(ctx, recipe, other?, options?) -> swap      recipe = a thing of Plush Hills (the first of its kind); other = what stands there instead
	  Swap.near(ctx, { [recipe] = true }, x, z, far) -> swaps      all of these within far studs of a place of the page, with what hangs on them
	  swap:Set(on)                      call it as often as you like: the land may take its thing down and put it up again
	  swap:Row() -> row | nil           swap:Other() -> instance | nil
	  swap:Destroy()
]]

local Config = require(game:GetService("ReplicatedStorage").Systems.Plush.Config)

local Swap = {}
Swap.__index = Swap

function Swap.new(ctx: any, recipe: string, other: string?, options: any?): any
	return setmetatable({ ctx = ctx, recipe = recipe, other = other, options = options or {} }, Swap)
end

function Swap.near(ctx: any, recipes: { [string]: boolean }, x: number, z: number, far: number): { any }
	local list = {}
	local wx, wz = Config.at(x, z) -- a row of the land knows its place in the world; what hangs on another has the place of that one
	for _, row in ctx:Get("Land"):Rows("plush") do
		if recipes[row.recipe] and (row.x - wx) ^ 2 + (row.z - wz) ^ 2 < far * far then
			local swap = Swap.new(ctx, row.recipe)
			swap.row = row
			table.insert(list, swap)
		end
	end
	return list
end

function Swap:Row(): any
	if self.row == nil then
		self.row = false
		for _, row in self.ctx:Get("Land"):Rows("plush") do
			if row.recipe == self.recipe then
				self.row = row
				break
			end
		end
	end
	return self.row or nil
end

function Swap:Other(): any
	return self.thing
end

local function veil(root: any, on: boolean)
	if root:IsA("BasePart") then
		root.LocalTransparencyModifier = if on then 1 else 0
	end
	for _, part in root:GetDescendants() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = if on then 1 else 0
		end
	end
end

function Swap:Set(on: boolean)
	local row = Swap.Row(self)
	if not row then
		return
	end
	local Land, Kit = self.ctx:Get("Land"), self.ctx.World.Kit
	local root = if on then Land:RootOf(row) else nil
	if root ~= self.root then
		if self.root then
			veil(self.root, false) -- it goes back on the shelf as it was
		end
		if root then
			veil(root, true)
		end
		self.root = root
	end
	if on and self.other and not self.thing then
		self.thing = Kit:Put(
			self.other,
			Land:Place(row) * (self.options.at or CFrame.new()),
			{ scale = row.scale * (self.options.scale or 1) }
		)
	elseif not on and self.thing then
		Kit:Drop(self.thing)
		self.thing = nil
	end
end

function Swap:Destroy()
	self:Set(false)
end

return Swap
