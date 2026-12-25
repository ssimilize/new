--[[
	Table: what stands round the giant while he has a wish, and says without a word who is wanted: seats as wide as a house, a star that runs as
	fast as a horse, one biscuit for a hill, cakes with something under them for a kitten, wafers that rise under houses. It grows out of the ground and is gone with the wish.

		Table.Names() -> { recipe }
		Table.new(ctx, ground) -> table
		table:Step(dt, now, see | nil)          see: only while he has a wish
		table:Found(x, z)                       the cake that had it jumps
		table:Destroy()
]]

local Wishes = require(game:GetService("ReplicatedStorage").Systems.Dusk.Wishes)

local Table = {}
Table.__index = Table

local V = Vector3.new
local LAYER = 6.1 -- one wafer lies so high over the next one

function Table.Names(): { string }
	return { "dusk/wafer", "dusk/doughnut", "dusk/star", "dusk/cookie", "dusk/cupcake", "dusk/cherry" }
end

function Table.new(ctx: any, ground: (number, number) -> number): any
	return setmetatable({ ctx = ctx, ground = ground, things = {}, up = 0 }, Table)
end

function Table:_clear()
	for _, one in self.things do
		self.ctx.World.Kit:Drop(one)
	end
	table.clear(self.things)
	self.key = nil
end

function Table:_put(see: any)
	local Kit = self.ctx.World.Kit
	local function put(name: string, count: number, scale: number)
		for _ = 1, count do
			table.insert(self.things, Kit:Put(name, CFrame.new(0, -4000, 0), { scale = scale }))
		end
	end
	self.key, self.up = see.wish .. see.step, 0
	if see.wish == "wobble" then
		put("dusk/doughnut", Wishes.SEATS, 0.85)
	elseif see.wish == "race" then
		put("dusk/star", 3, 4)
	elseif see.wish == "tower" then
		for i = 1, see.plates do
			put("dusk/wafer", 1 + math.ceil(Wishes.UP * (i - 1) / (see.plates - 1) / LAYER), 1)
		end
	elseif see.wish == "hug" then
		put("dusk/cookie", 1, 1.7)
	else
		put("dusk/cupcake", Wishes.CAKES, 1.15)
		put("dusk/cherry", 1, 0.55)
	end
end

function Table:Found(x: number, z: number)
	self.found = { x = x, z = z, t = 0 }
	local at = V(x, self.ground(x, z) + 8, z)
	self.ctx.Stage.Fx:Burst("confetti", at, { size = 3 })
	self.ctx.Stage.Sound:Play("pop", { at = at, pitch = 1.3 })
end

function Table:Step(dt: number, now: number, see: any)
	if not see or see.wish .. see.step ~= self.key then
		if self.key then
			-- Back into the ground first.
			self.up -= dt * 2.5
			if self.up <= 0 then
				self:_clear()
			end
		end
		if not self.key and see then
			self:_put(see)
			self.last = see
		end
		see = self.last
	else
		self.last = see
		self.up = math.min(1, self.up + dt * 1.6)
	end
	if not see or not self.key then
		return
	end
	local s = 1.70158
	local up = 1 + (s + 1) * (self.up - 1) ^ 3 + s * (self.up - 1) ^ 2 -- a little too high, and back
	local function put(thing: any, x: number, z: number, high: number, turn: CFrame?)
		thing:PivotTo(CFrame.new(x, self.ground(x, z) + high - (1 - up) * 24, z) * (turn or CFrame.identity))
	end
	local list = self.things
	if see.wish == "wobble" then
		for i, seat in list do
			local x, z = Wishes.seat(see, i)
			put(seat, x, z, 2.5 + 1.2 * math.sin(now * 5.6 + i) * see.share, CFrame.Angles(math.pi / 2, 0, i))
		end
	elseif see.wish == "race" then
		for i, star in list do
			local x, z = Wishes.star(see, now - (i - 1) * 0.35)
			put(
				star,
				x,
				z,
				9 + math.abs(math.sin(now * 5 - i)) * 6,
				CFrame.Angles(0, now * 3 + i, math.sin(now * 4) * 0.3)
			)
		end
	elseif see.wish == "tower" then
		-- Each stands on a pile of others that comes out of the ground with it.
		local n = 0
		for i = 1, see.plates do
			local x, z = Wishes.plate(see, i)
			local lift = Wishes.lift(see, i, now)
			local many = 1 + math.ceil(Wishes.UP * (i - 1) / (see.plates - 1) / LAYER)
			local sway = 0.5 * math.sin(now * 2.2 + i) * lift / Wishes.UP
			for k = 0, many - 1 do
				n += 1
				local high = lift - k * LAYER
				local lean = sway * math.max(0, high) / Wishes.UP
				put(
					list[n],
					x + lean * 3 * see.fz,
					z - lean * 3 * see.fx,
					math.max(high, -14 - k),
					CFrame.Angles(0, math.atan2(-see.fx, -see.fz) + (k % 2) * 0.12 + k, 0)
				)
			end
		end
	elseif see.wish == "hug" then
		local x, z = Wishes.biscuit(see)
		put(list[1], x, z, 1.5, CFrame.Angles(math.pi / 2, 0, 0))
	else
		for i = 1, Wishes.CAKES do
			local x, z = Wishes.cake(see, i)
			-- The right one cannot hold still for long: it is ticklish.
			local itch = if i == see.spot and now % 4 < 0.9 then math.sin(now * 34) * 0.16 else 0
			local jump = 0
			if self.found and (self.found.x - x) ^ 2 + (self.found.z - z) ^ 2 < 4 then
				jump = math.sin(math.min(self.found.t, 1) * math.pi) * 14
			end
			put(list[i], x, z, 8.5 + jump, CFrame.Angles(0, i, itch))
		end
		if self.found then
			self.found.t += dt * 1.8
			local cherry, t = list[Wishes.CAKES + 1], math.min(self.found.t, 1)
			put(
				cherry,
				self.found.x,
				self.found.z,
				14 + math.sin(t * math.pi) * 26,
				CFrame.Angles(0, t * 9, 0)
			)
			if t >= 1 then
				self.found = nil
				cherry:PivotTo(CFrame.new(0, -4000, 0))
			end
		end
	end
end

function Table:Destroy()
	self:_clear()
end

return Table
