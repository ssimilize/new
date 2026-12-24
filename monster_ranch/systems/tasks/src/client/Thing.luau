--[[
	Thing: something of a task one can slide large and small, with one finger as everything in this world (big finds it by its Body).

		local thing = Thing.new(shelf, recipe, high, key | nil, natural size?)     high = studs of the recipe; no key: only looked at
		    recipe = { line, form, ... }: a monster instead (Critters.New), thing.model is the critter
		thing:Place(cframe, studs)      where it stands and how high it is now; as often as you like
		thing:Veil(0..1)                a mere idea of itself: how much one sees through it
		thing:Grow(size)  -> studs      what size it has now; it pops there in GROW seconds, with its sound. Use it for Place
		thing:Show(ghost, sign)         the white hand slides up (1) or down (-1) on it
		thing.cframe   thing.studs   thing:Destroy()
]]
local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Ease = require(game:GetService("ReplicatedStorage").Packages.Ease)
local Ghost = require(script.Parent.Ghost)

local GROW = 0.32

local Thing = {}
Thing.__index = Thing

function Thing.new(shelf: any, recipe: any, high: number, key: string?, natural: number?)
	local self = setmetatable({ shelf = shelf, recipe = recipe, high = high, studs = 0 }, Thing) :: any
	if key then
		local hit = Instance.new("Part")
		hit.Name, hit.Anchored, hit.CanCollide, hit.CanTouch = "TaskBody", true, false, false
		hit.Transparency, hit.CastShadow = 1, false
		hit:SetAttribute("Body", key)
		hit:SetAttribute("Natural", natural or 1)
		hit.Parent = workspace
		self.hit = hit
	end
	return self
end

function Thing:Place(cframe: CFrame, studs: number)
	self.cframe = cframe
	if type(self.recipe) == "table" then
		if not self.model then
			self.model = self.shelf.ctx.Critters.New(self.recipe)
		end
		if math.abs(studs - self.studs) > 0.01 * studs then
			self.studs = studs
			self.model:Resize(studs, 0)
			if self.hit then
				self.hit.Size = Vector3.one * studs
			end
		end
		self.model:Place(cframe)
	elseif math.abs(studs - self.studs) > 0.01 * studs then
		self:_drop()
		self.studs = studs
		self.model = self.shelf.Kit:Put(self.recipe, cframe, { scale = studs / self.high })
		if self.hit then
			self.hit.Size = Vector3.one * studs
		end
	else
		self.model:PivotTo(cframe)
	end
	if self.hit then
		self.hit.CFrame = cframe * CFrame.new(0, studs / 2, 0)
	end
end

function Thing:Grow(size: number): number
	local shelf, now = self.shelf, os.clock()
	local studs = Big.SIZES[size + 1].studs
	if self.size == nil then
		self.size = size
	elseif size ~= self.size then
		self.from, self.at, self.size = self.studs, now, size
		if self.cframe then
			shelf.Stage.Fx:Burst("poof", self.cframe.Position, { size = 0.5 + size })
			shelf.Stage.Sound:Play(
				"pop",
				{ at = self.cframe.Position, pitch = if size == 0 then 1.7 else 0.9 }
			)
		end
	end
	local t = self.at and (now - self.at) / GROW or 1
	return if t < 1 then math.max(0.4, self.from + (studs - self.from) * Ease.outBack(t)) else studs
end

function Thing:Show(ghost: any, sign: number)
	local middle = Ghost.world(function()
		return self.cframe.Position + Vector3.new(0, self.studs * 0.5, 0)
	end)
	ghost:Show("drag", function()
		local at, view = middle(), workspace.CurrentCamera.ViewportSize
		local t = (os.clock() * 0.8) % 1
		return at and at - Vector2.new(0, sign * (Ease.outCubic(t) - 0.5) * view.Y * 0.3)
	end)
end

local function each(model: any, fn: (any) -> ())
	if model:IsA("BasePart") then
		fn(model)
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			fn(part)
		end
	end
end

function Thing:Veil(share: number)
	self.veil = share
	if self.model then
		each(self.model, function(part)
			part.Transparency, part.CastShadow = share, share == 0
		end)
	end
end

function Thing:_drop()
	if self.model and type(self.recipe) == "table" then
		self.model:Destroy()
		self.model = nil
	elseif self.model then
		if self.veil then
			each(self.model, function(part)
				part.Transparency = 0
			end)
		end
		self.shelf.Kit:Drop(self.model)
		self.model = nil
	end
end

function Thing:Destroy()
	self:_drop()
	if self.hit then
		self.hit:Destroy()
	end
end

return Thing
