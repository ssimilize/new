--[[
	Theirs: the birth on somebody else's ranch, seen from here. No camera, no hush: a comet rises from their seesaw, bursts high
	over their ranch, their picture stands there, and a small star falls home.

		local comets = Theirs.new(ctx, skies)
		comets:Fly(key, plot, born)     born = the Born payload
		comets:Step(dt)   comets:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lines = require(ReplicatedStorage.Content.Lines)
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Ease = require(ReplicatedStorage.Packages.Ease)
local Night = require(ReplicatedStorage.Systems.Starbirth.Night)

local Theirs = {}
Theirs.__index = Theirs

local UP, REST, DOWN = 2.8, 2.6, 1.8

function Theirs.new(ctx: any, skies: any): any
	return setmetatable({ ctx = ctx, skies = skies, list = {} }, Theirs)
end

function Theirs:Fly(key: string, plot: CFrame, born: any)
	local mark = Instance.new("Part")
	mark.Name = "TheirStar"
	mark.Anchored, mark.CanCollide, mark.CanQuery, mark.CanTouch = true, false, false, false
	mark.Transparency, mark.Size, mark.CastShadow = 1, Vector3.one, false
	local from = plot * (Ranch.ends(16))
	mark.CFrame = CFrame.new(from)
	mark.Parent = workspace
	local glow = Lines.ById[born.line].glow
	local Fx = self.ctx.Stage.Fx
	Fx:Burst("rocket", from, { size = 2.4, colour = glow })
	self.ctx.Stage.Sound:Play("whoosh", { at = from, volume = 0.6 })
	table.insert(self.list, {
		key = key,
		line = born.line,
		mark = mark,
		from = from,
		at = plot * Night.at(born.slot),
		home = plot * Vector3.new(9, 1, -9),
		glow = glow,
		tail = Fx:Loop("comet", mark, { size = 3, colour = glow }),
		time = 0,
	})
end

function Theirs:_step(one: any, dt: number): boolean
	one.time += dt
	local t = one.time
	local Fx = self.ctx.Stage.Fx
	if t < UP then
		local u = Ease.outCubic(t / UP)
		local over = Vector3.new(one.from.X, one.at.Position.Y * 0.9, one.from.Z)
		one.mark.CFrame = CFrame.new(one.from:Lerp(over, u):Lerp(over:Lerp(one.at.Position, u), u))
		return true
	elseif not one.open then
		one.open = true
		one.tail:Stop()
		one.tail = nil
		Fx:Burst("birth", one.at.Position, { size = 6, colour = one.glow })
		self.ctx.Stage.Sound:Play("birth", { at = one.at.Position, volume = 0.5 })
		self.skies:Show(one.key, one.line)
	end
	local u = (t - UP - REST) / DOWN
	if u < 0 then
		return true
	elseif not one.tail then
		one.tail = Fx:Loop("comet", one.mark, { size = 1.2, colour = one.glow })
	end
	one.mark.CFrame = CFrame.new(one.at.Position:Lerp(one.home, Ease.inOutSine(math.min(1, u))))
	if u < 1 then
		return true
	end
	Fx:Burst("stars", one.home, { size = 2, colour = one.glow })
	return false
end

local function drop(self: any, one: any)
	if one.tail then
		one.tail:Stop()
	end
	one.mark:Destroy()
	self.skies:Show(one.key, one.line)
end

function Theirs:Step(dt: number)
	for index = #self.list, 1, -1 do
		local one = self.list[index]
		if not self:_step(one, dt) then
			table.remove(self.list, index)
			drop(self, one)
		end
	end
end

function Theirs:Destroy()
	for _, one in self.list do
		drop(self, one)
	end
	table.clear(self.list)
end

return Theirs
