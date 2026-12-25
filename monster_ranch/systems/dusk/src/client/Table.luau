--[[
	Table: what stands round the giant while he has a wish, and says without a word who is wanted: seats as wide as a house, a star that runs as
	fast as a horse, one biscuit for a hill, cakes with something under them for a kitten, wafers that rise under houses. It grows out of the ground and is gone with the wish.

		Table.Names(row) -> { recipe }          row of Config.Giants: each has things of his own
		Table.new(ctx, ground, row) -> table
		table:Step(dt, now, see | nil)          see: only while he has a wish
		table:Found(x, z)                       the cake that had it jumps
		table:Destroy()
]]

local Wishes = require(game:GetService("ReplicatedStorage").Systems.Dusk.Wishes)

local Table = {}
Table.__index = Table

local V = Vector3.new

function Table.Names(row: any): { string }
	local own = row.things
	local names = { own.seat[1], own.run[1], own.rug[1], own.box[1], own.lost[1] }
	for _, name in own.tower[1] do
		table.insert(names, name)
	end
	return names
end

function Table.new(ctx: any, ground: (number, number) -> number, row: any): any
	return setmetatable({ ctx = ctx, ground = ground, own = row.things, things = {}, up = 0 }, Table)
end

-- How many lie over each other under the i-th place of the tower.
local function layers(see: any, i: number, step: number): number
	return 1 + math.ceil(Wishes.up(see) * (i - 1) / (see.plates - 1) / step)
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
	local own = self.own
	local function put(what: any, count: number)
		for _ = 1, count do
			table.insert(self.things, Kit:Put(what[1], CFrame.new(0, -4000, 0), { scale = what[2] }))
		end
	end
	self.key, self.up = see.wish .. see.step, 0
	if see.wish == "wobble" then
		put(own.seat, Wishes.SEATS)
	elseif see.wish == "race" then
		put(own.run, 3)
	elseif see.wish == "tower" then
		for i = 1, see.plates do
			for k = 1, layers(see, i, own.tower[2]) do
				put({ own.tower[1][(i + k) % #own.tower[1] + 1], 1 }, 1)
			end
		end
	elseif see.wish == "hug" then
		put(own.rug, 1)
	else
		put(own.box, Wishes.CAKES)
		put(own.lost, 1)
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
	local list, own = self.things, self.own
	if see.wish == "wobble" then
		for i, seat in list do
			local x, z = Wishes.seat(see, i)
			put(seat, x, z, own.seat[3] + 1.2 * math.sin(now * 5.6 + i) * see.share, CFrame.Angles(0, i, 0))
		end
	elseif see.wish == "race" then
		for i, star in list do
			local x, z = Wishes.star(see, now - (i - 1) * own.gallop.gap)
			put(
				star,
				x,
				z,
				own.run[3] + math.abs(math.sin(now * 5 - i)) * own.gallop.jump,
				if own.gallop.way
					then CFrame.Angles(
						0,
						math.atan2(-(z - see.z), x - see.x) + 0.12 * math.sin(now * 9 + i),
						0
					)
					else CFrame.Angles(0, now * 3 + i, math.sin(now * 4) * 0.3)
			)
		end
	elseif see.wish == "tower" then
		-- Each stands on a pile of others that comes out of the ground with it.
		local n = 0
		for i = 1, see.plates do
			local x, z = Wishes.plate(see, i)
			local lift = Wishes.lift(see, i, now)
			local many, tall = layers(see, i, own.tower[2]), Wishes.up(see)
			local sway = 0.5 * math.sin(now * 2.2 + i) * lift / tall
			for k = 0, many - 1 do
				n += 1
				local high = lift - k * own.tower[2]
				local lean = sway * math.max(0, high) / tall
				put(
					list[n],
					x + lean * 3 * see.fz,
					z - lean * 3 * see.fx,
					math.max(high, -14 - k),
					CFrame.Angles(0, math.atan2(-see.fx, -see.fz) + (k % 3 - 1) * 0.13, 0)
				)
			end
		end
	elseif see.wish == "hug" then
		local x, z = Wishes.biscuit(see)
		put(list[1], x, z, own.rug[3], CFrame.Angles(0, math.atan2(-see.fx, -see.fz), 0))
	else
		for i = 1, Wishes.CAKES do
			local x, z = Wishes.cake(see, i)
			-- The right one cannot hold still for long: it is ticklish.
			local itch = if i == see.spot and now % 4 < 0.9 then math.sin(now * 34) * 0.16 else 0
			local jump = 0
			if self.found and (self.found.x - x) ^ 2 + (self.found.z - z) ^ 2 < 4 then
				jump = math.sin(math.min(self.found.t, 1) * math.pi) * 14
			end
			put(list[i], x, z, own.box[3] + jump, CFrame.Angles(0, i, itch))
		end
		if self.found then
			self.found.t += dt * 1.8
			local cherry, t = list[Wishes.CAKES + 1], math.min(self.found.t, 1)
			put(
				cherry,
				self.found.x,
				self.found.z,
				own.lost[3] + math.sin(t * math.pi) * 26,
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
