--[[
	Mark: the one piece that says "wild", stuck in the fur of its head: a leaf in Toon, a safety pin in Plush, a red
	berry in Jelly. It stands up freely beside the ear, before hair, crests and clouds, half as wide as the head and more: one tells a wild
	one from one's own across a meadow (the first ones sat behind the ear, and in the film nobody could see them).
	Whoever belongs to somebody never has one. In the moment it becomes a friend it shakes it off.

		local marks = Mark.new(ctx)
		local off = marks:Put(critter, stuff)       any critter, also one that another system has made (ring, hold: Wild:Wear)
		off()                                       away at once
		off(true)                                   it shakes, and the piece flies off
		marks:Free(critter)                         the same without shaking, for a body that goes this moment
		marks:Step(dt)                              every picture: follows its size, moves those that fly
	One mesh, as wide as the head it sits on; it comes with the first body and goes with the critter.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Stuck = require(ReplicatedStorage.Systems.Wild.Stuck)
local Thing = require(script.Parent.Thing)

local Mark = {}
Mark.__index = Mark

local OF = { plush = "wild/mark_pin", jelly = "wild/mark_berry" } -- by what it is made of: that is its land
local LEAF = "wild/mark_leaf"
local FLIES, WAITS = 1.3, 0.22 -- seconds in the air; so long it has been shaking
local LARGE = 1.4 -- widths of its head; systems/wild/tools/stuck.py has the same number
local PLAIN = { 0.12, 0, -0.08, -0.7 } -- a body that Stuck does not know

-- How wide its head is, in studs (eyes stand about four sevenths of it apart, as in Critters/Wear).
local function wide(critter): number
	local eyes = critter.rig and critter.rig.eyes
	local apart = if eyes then (eyes[1].at - eyes[2].at).Magnitude else 0.3
	return math.max(0.1, LARGE * math.clamp(apart * 1.75, 0.3, 0.75) * critter.body.k)
end

-- Where on her: from the crown, on her right side.
local function spot(critter): CFrame
	local kit = critter.rig and critter.rig.kit
	local row = kit and Stuck[kit.line]
	local at = row and row[tonumber(kit.stage)] or PLAIN
	local k = critter.body.k
	return CFrame.new(at[1] * k, at[2] * k, at[3] * k)
		* CFrame.Angles(0, 0, at[4])
		* CFrame.Angles(0.15, 0, 0)
end

function Mark.new(ctx: any): any
	local self = setmetatable({ ctx = ctx, on = {} :: { [any]: boolean }, flying = {} :: { any } }, Mark)
	for _, name in { LEAF, OF.plush, OF.jelly } do
		ctx.World.Kit:Expect(name, 600)
	end
	ctx.Bin:Add(function()
		for one in self.on do
			self:_drop(one)
		end
		for _, one in self.flying do
			one.thing:Destroy()
		end
		table.clear(self.on)
		table.clear(self.flying)
	end)
	return self
end

function Mark:_drop(one)
	if one.it then
		one.stop()
		if not one.critter.gone then
			one.letGo()
		end
		self.ctx.World.Kit:Drop(one.it)
		one.it = nil
	end
end

function Mark:_hang(one, size: number)
	self:_drop(one)
	local critter, Kit = one.critter, self.ctx.World.Kit
	local it = Kit:Put(one.name, critter.place, { scale = size, parent = critter.model })
	one.it, one.size = it, size
	one.letGo = critter:Attach(it, "head", spot(critter))
	-- The real one has other parts than the plain one that stood in for it.
	one.stop = Kit:Watch(it, function(over)
		if not over and one.it == it and not critter.gone then
			one.size = 0
		end
	end)
end

function Mark:Put(critter: any, stuff: string?): (boolean?) -> ()
	local one = { critter = critter, name = OF[stuff or ""] or LEAF, size = 0 } :: any
	self.on[one] = true
	return function(shake: boolean?)
		if not self.on[one] then
			return
		elseif shake and one.it and not critter.gone then
			if not one.off then
				one.off = WAITS
				critter:Do("shake", { seconds = 0.7 })
			end
			return
		end
		self:_drop(one)
		self.on[one] = nil
	end
end

-- Its body goes this moment, because it is a friend now: only the piece is left, and flies.
function Mark:Free(critter: any)
	for one in self.on do
		if one.critter == critter and one.it then
			self:_fly(one)
			return
		end
	end
end

function Mark:_fly(one)
	local critter = one.critter
	local size = one.size
	local place = critter.place * critter:Local("head") * spot(critter)
	local thing = Thing.new(self.ctx.World.Kit, one.name, Workspace)
	thing:At(place, size)
	table.insert(
		self.flying,
		{ thing = thing, from = place, size = size, t = 0, side = critter.place.RightVector }
	)
	self:_drop(one)
	self.on[one] = nil
end

function Mark:Step(dt: number)
	for one in self.on do
		local critter = one.critter
		if critter.gone then
			self:_drop(one)
			self.on[one] = nil
		elseif one.off then
			one.off -= dt
			if one.off <= 0 then
				self:_fly(one)
			end
		elseif critter.mesh or one.it then
			local size = wide(critter)
			if math.abs(size - one.size) > 0.03 * size then
				self:_hang(one, size)
			end
		end
	end
	for i = #self.flying, 1, -1 do
		local one = self.flying[i]
		one.t += dt
		local t = one.t / FLIES
		if t >= 1 then
			one.thing:Destroy()
			table.remove(self.flying, i)
		else
			-- Up and to the side, then it sails down and is gone.
			local up = (3.4 * t - 3.6 * t * t) * one.size
			local out = (1.5 * t + 0.25 * math.sin(t * 11)) * one.size
			one.thing:At(
				CFrame.new(one.side * out + Vector3.new(0, up, 0))
					* one.from
					* CFrame.Angles(0.5 * math.sin(t * 9), 5 * t, 0),
				one.size * math.clamp((1 - t) / 0.3, 0.02, 1)
			)
		end
	end
end

-- So many wear one now, so many fly.
function Mark:Count(): (number, number)
	local n = 0
	for one in self.on do
		n += if one.it then 1 else 0
	end
	return n, #self.flying
end

return Mark
