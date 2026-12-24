--[[
	Glass, client: under a prism sky the body somebody has just left stands there for ten seconds (shared/Laws). Its back is a floor (Mount:Frames),
	and whoever has become too small for the water she stands in is thrown up onto it: so it is a bridge.

		Glass.new(ctx, Mount) -> glass      glass:Step(now)      glass:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Laws = require(ReplicatedStorage.Systems.Clouds.Laws)

local FAR = 900 -- studs: further off nobody sees it, and the floor is of no use
local GLOW = Color3.fromRGB(206, 190, 255)

local Glass = {}
Glass.__index = Glass

function Glass.new(ctx: any, Mount: any): any
	return setmetatable({ ctx = ctx, Mount = Mount, shown = {} }, Glass)
end

function Glass._show(self: any, id: string, row: any)
	local ctx, Mount = self.ctx, self.Mount
	local rider = ctx.Store:Get("global.Mount.riders." .. id)
	if not rider or not rider.line then
		return
	end
	local studs, back, half = Big.SIZES[row.size + 1].studs, Laws.back(row.size), Laws.half(row.size)
	local place = CFrame.new(row.x, row.y, row.z) * CFrame.Angles(0, row.r, 0)
	local body = ctx.Critters.New({
		line = rider.line,
		form = row.size + 1,
		size = studs,
		stuff = rider.stuff,
		coat = "prism",
		own = false,
		still = true,
		quiet = true,
	})
	body:Place(place)
	local name = "glass_" .. id
	Mount:Frames(name, function()
		return place * CFrame.new(0, back, 0)
	end, { half = half, low = -1.5, high = 30 + studs })
	self.shown[id] = { body = body, name = name, till = row.till, at = place.Position, studs = studs }
	ctx.Stage.Sound:Play("law.prism", { at = place.Position })
	ctx.Stage.Fx:Burst(
		"sparkle",
		place.Position + Vector3.new(0, studs * 0.5, 0),
		{ size = studs * 0.4, colour = GLOW }
	)
	local Land = ctx:Get("Land")
	if row.user == ctx.Player.UserId and Land and Mount:Size() < row.size then
		if Land:Water(row.x, row.z) - Land:Floor(row.x, row.z) > Laws.WET then
			Mount:Fling(Laws.up(row.size))
		end
	end
end

function Glass._drop(self: any, id: string)
	local one = self.shown[id]
	self.shown[id] = nil
	self.Mount:Frames(one.name, nil)
	one.body:Destroy()
	self.ctx.Stage.Fx:Burst(
		"shatter",
		one.at + Vector3.new(0, one.studs * 0.5, 0),
		{ size = one.studs * 0.5, colour = GLOW }
	)
end

function Glass.Step(self: any, now: number)
	local rows, me = self.ctx.Store:Get("global.Clouds.glass") or {}, self.Mount:Place().Position
	for id, one in self.shown do
		local row = rows[id]
		if not row or row.till ~= one.till or now >= one.till then
			self:_drop(id)
		end
	end
	for id, row in rows do
		if
			not self.shown[id]
			and now < row.till
			and (Vector3.new(row.x, me.Y, row.z) - me).Magnitude < FAR
		then
			self:_show(id, row)
		end
	end
end

function Glass.Destroy(self: any)
	for id in self.shown do
		self:_drop(id)
	end
end

return Glass
