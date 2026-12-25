--[[
	Mark: a warm print in the grass that says how large somebody has to be who stands there. The same print as everywhere in the lands.

		Mark.Names() -> { recipe }
		Mark.new(ctx, size, more?) -> mark                 more = so many times as wide as usual
		mark:Place(at, dt, right)      at = the ground, toes to +z; right: somebody is there, it glows and lies still
		mark:Destroy()
]]

local WIDE = { 3.2, 8, 20, 52 } -- studs across, from size 0 on: a kitten's is larger than her paw, or nobody would see it
local AWAY = CFrame.new(0, -4000, 0)

local Mark = {}
Mark.__index = Mark

function Mark.Names(): { string }
	return { "toon/task_paw", "toon/task_pawglow" }
end

function Mark.new(ctx: any, size: number, more: number?): any
	local Kit, how = ctx.World.Kit, { scale = WIDE[size + 1] / 10 * (more or 1), shadow = false }
	return setmetatable({
		ctx = ctx,
		scale = how.scale,
		time = 0,
		paw = Kit:Put("toon/task_paw", AWAY, how),
		glow = Kit:Put("toon/task_pawglow", AWAY, how),
	}, Mark)
end

function Mark:Place(at: CFrame?, dt: number, right: boolean?)
	self.time += dt
	if not at then
		self.paw:PivotTo(AWAY)
		self.glow:PivotTo(AWAY)
		return
	end
	self.paw:PivotTo(at)
	local up = if right then 0.2 else 0.02 + 0.14 * math.sin(self.time * 4)
	self.glow:PivotTo(at * CFrame.new(0, up * math.max(1, self.scale), 0))
end

function Mark:Destroy()
	self.ctx.World.Kit:Drop(self.paw)
	self.ctx.World.Kit:Drop(self.glow)
end

return Mark
