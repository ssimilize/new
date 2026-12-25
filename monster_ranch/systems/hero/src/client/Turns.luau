--!native
--[[
	Turns: twenty people round one hill were twenty full steps in every frame. Here they share a purse: I always have my turn, and so do
	the two whom one sees largest; the others go on where the purse ended in the frame before. Whoever has to wait is carried along by her
	monster or her own feet (Walker), and what she missed is made up for in one step.

		local turns = Turns.new(clock?)
		turns:Step(dt, walkers, quality, each)      walkers = { [any] = walker }; each(walker, may) steps one of them, `may` = in full
		turns:Fresh()                               somebody came or left
		turns.Full, turns.Waited                    so many of the last frame (measuring)
]]

local Turns = {}
Turns.__index = Turns

local PURSE = { 0.001, 0.0015, 0.0025 } -- seconds a frame for all but me, by quality
local SURE = 2 -- the nearest ones do not ask
local LONGEST = 6 -- frames: nobody waits longer, however dear a step is on this phone; people who move three times a second are puppets
local AGAIN = 0.5 -- seconds: who is near is asked anew
local SLOW = 2 -- times the purse at most in long frames: at 20 pictures a second nobody shall wait three times as long

function Turns.new(clock: (() -> number)?): any
	return setmetatable(
		{ clock = clock or os.clock, list = {}, from = 1, wait = 0, Full = 0, Waited = 0 },
		Turns
	)
end

function Turns:Fresh()
	self.wait = 0
end

local function nearer(a: any, b: any): boolean
	return (a._far or math.huge) < (b._far or math.huge)
end

function Turns:_order(walkers: { [any]: any })
	local list = self.list
	table.clear(list)
	for _, walker in walkers do
		if not walker.Hero.Own then
			table.insert(list, walker)
		end
	end
	table.sort(list, nearer)
end

function Turns:Step(dt: number, walkers: { [any]: any }, quality: number, each: (any, boolean) -> ())
	local count, own = 0, nil
	for _, walker in walkers do
		if walker.Hero.Own then
			own = walker
		else
			count += 1
		end
	end
	if own then
		each(own, true)
	end
	self.wait -= dt
	local list = self.list
	if self.wait <= 0 or #list ~= count then
		self.wait = AGAIN
		self:_order(walkers)
	end
	local clock = self.clock
	local left = PURSE[math.clamp(quality, 1, 3)] * math.clamp(dt * 60, 1, SLOW)
	local full, waited = 0, 0
	local function step(walker: any, may: boolean)
		local due = walker:Due()
		local began = clock()
		each(walker, may)
		left -= clock() - began
		if due then
			if may then
				full += 1
			else
				waited += 1
			end
		end
	end
	for i = 1, math.min(SURE, count) do
		step(list[i], true)
	end
	local rest = count - SURE
	if rest > 0 then
		local from, first, least = (self.from - 1) % rest, nil, math.ceil(rest / LONGEST)
		for i = 0, rest - 1 do
			local at = (from + i) % rest
			local may = left > 0 or i < least
			if not may and not first and list[SURE + 1 + at]:Due() then
				first = at + 1
			end
			step(list[SURE + 1 + at], may)
		end
		self.from = first or self.from
	end
	self.Full, self.Waited = full, waited
end

return Turns
