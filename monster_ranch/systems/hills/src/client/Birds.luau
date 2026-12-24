--[[
	Birds: the first ones who notice. They go up from its trees in a widening spiral and are gone after nine seconds.

		Birds.new(ctx, bed, now) -> birds       birds:Step(now) -> boolean: still there       birds:Destroy()
]]

local Birds = {}
Birds.__index = Birds

local MANY, LIFE = 14, 9

function Birds.new(ctx: any, bed: any, now: number): any
	local self = setmetatable({ ctx = ctx, at = now, list = {} }, Birds)
	local groves = bed.form.groves
	for i = 1, MANY do
		local g = groves[i % #groves + 1]
		local from = bed.At(g[2], g[3], 14).Position
		local thing = ctx.World.Kit:Put(
			bed.row.land .. "/" .. bed.row.form .. "_bird",
			CFrame.new(from),
			{ scale = 0.8 + i % 3 * 0.25 }
		)
		table.insert(
			self.list,
			{ thing = thing, from = from, a = i * 2.4, late = i % 5 * 0.12, wide = 14 + i % 4 * 7 }
		)
	end
	return self
end

local function where(one: any, t: number): Vector3
	local a = one.a + t * (1.5 - t * 0.07)
	local far = one.wide * (1 - math.exp(-t)) + t * t * 1.6
	return one.from + Vector3.new(math.cos(a) * far, t * 17 + 9 * (1 - math.exp(-t * 3)), math.sin(a) * far)
end

function Birds:Step(now: number): boolean
	local since = now - self.at
	for _, one in self.list do
		local t = math.max(0, since - one.late)
		local at, next = where(one, t), where(one, t + 0.1)
		if (next - at).Magnitude > 0.01 then
			-- front of the thing is +z; it beats its wings by rocking, faster while it climbs
			one.thing:PivotTo(
				CFrame.lookAt(at, at - (next - at)) * CFrame.Angles(0, 0, math.sin(now * 24 + one.a) * 0.7)
			)
		end
	end
	return since < LIFE
end

function Birds:Destroy()
	for _, one in self.list do
		self.ctx.World.Kit:Drop(one.thing)
	end
	table.clear(self.list)
end

return Birds
