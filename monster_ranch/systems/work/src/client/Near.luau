--[[
	Near, client: what the works of the last places share: what stands in a yard, one offer at a time, and asking the server.

		Near.flat(a, b) -> studs on the ground
		Near.yards(self, recipe, size) -> { { user, yard, slot, spot, at, drawn } }     every yard in sight that has one so large
		Near.mine(self, recipe, size, at, beyond) -> Vector3 | nil       my own, when she is beside it
		Near.out(self, at) -> boolean                  out in the land, on nobody's ranch
		Near.above(self, me) -> fn() -> Vector3        over her head
		Near.offer(self, id, key | nil, offer | nil)   one of this module at a time, through Prompts
		Near.use(self, what, key?, done?, icon)        done(news) after a yes; a no is said
	self has: ctx, ranches, prompts.
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)

local Near = {}

function Near.flat(a: Vector3, b: Vector3): number
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

function Near.yards(self: any, recipe: string, size: number): { any }
	local list = {}
	for _, one in self.ranches() do
		local yard = one.yard
		for slot, spot in yard.want or {} do
			local drawn = spot.recipe == recipe and yard:Drawn(slot) or 0
			if drawn >= size then
				local at = yard:Frame(spot).Position
				table.insert(
					list,
					{ user = one.user, yard = yard, slot = slot, spot = spot, at = at, drawn = drawn }
				)
			end
		end
	end
	return list
end

function Near.mine(self: any, recipe: string, size: number, at: Vector3, beyond: number): Vector3?
	for _, one in Near.yards(self, recipe, size) do
		if
			one.user == self.ctx.Player.UserId
			and Near.flat(one.at, at) < HomeConfig.ROUND[one.drawn + 1] + beyond
		then
			return one.at
		end
	end
	return nil
end

function Near.out(self: any, at: Vector3): boolean
	for _, one in self.ranches() do
		local plot = one.yard.plot
		if plot and Near.flat(plot.Position, at) < HomeConfig.FENCE then
			return false
		end
	end
	return true
end

function Near.above(self: any, me: CFrame): () -> Vector3
	return function()
		local Mount = self.ctx:Get("Mount")
		local now = Mount and Mount:Place() or me
		return now.Position + Vector3.new(0, 11, 0)
	end
end

function Near.offer(self: any, id: string, key: string?, offer: any?)
	if (self.offered and self.offered.key) == key then
		return
	end
	if self.offered then
		self.offered.stop()
		self.offered = nil
	end
	local Hud = self.ctx:Get("Hud")
	if key and offer and Hud then
		self.offered = { key = key, stop = self.prompts:Offer(Hud, id, offer) }
	end
end

function Near.use(self: any, what: string, key: string?, done: ((any) -> ())?, icon: string)
	if self.busy then
		return
	end
	self.busy = true
	task.spawn(function()
		local ok, news = self.ctx.Net:Request("Use", { what = what, key = key })
		self.busy = false
		if not ok then
			self.ctx.UI.Toast({ Text = tostring(news), Icon = icon, Kind = "bad" })
			return
		end
		self.ctx.Stage.Buzz("medium")
		local Mount = self.ctx:Get("Mount")
		local me = Mount and Mount:Place()
		if me then
			self.ctx.Stage.Sound:Play("pop", { at = me.Position })
			self.ctx.Stage.Fx:Burst("confetti", me.Position + Vector3.new(0, 5, 0), { size = 1.2 })
		end
		if done then
			done(news)
		end
	end)
end

return Near
