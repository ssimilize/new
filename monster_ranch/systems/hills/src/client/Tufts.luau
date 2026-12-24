--# selene: allow(mixed_table)
--[[
	Tufts: where it itches, the fur stands up, as tall as the body that can scratch there: 3 studs, 9, 24. It trembles; every
	bit of scratching lays some of it flat. At the nose hang eight dark beads, one for each of the eight Big it wants there; in each that
	has been given shines THE LIGHT (Big:Glow). When too many lights are out already, the bead itself is gold.

		Tufts.new(ctx, bed) -> tufts
		tufts:Step(spots, now, pose)       spots of the state; false and 100 = nothing there
		tufts:Destroy()
]]

local Light = require(game:GetService("ReplicatedStorage").Content.Light)

local Tufts = {}
Tufts.__index = Tufts

local TALL = { [0] = 0.75, 1.1, 2.3, 3 } -- of a tuft that is 10 high
local MANY = { [0] = 12, 11, 9, 8 }
local DIM = Color3.fromRGB(120, 88, 60)
local sin = math.sin

function Tufts.new(ctx: any, bed: any): any
	return setmetatable({ ctx = ctx, bed = bed, spots = {} :: { [number]: any } }, Tufts)
end

function Tufts:_open(i: number): any
	local row, form = self.bed.row, self.bed.form
	local spot = row.spots[i]
	local lights = form.lights or { 34, 128 }
	local list = {}
	for n = 1, MANY[spot.size] do
		if spot.kind == "light" then
			local ball = Instance.new("Part")
			ball.Shape = Enum.PartType.Ball
			ball.Size = Vector3.one * 3.4
			ball.Material = Enum.Material.Neon
			ball.Color = DIM
			ball.Anchored, ball.CanCollide, ball.CanQuery, ball.CanTouch, ball.CastShadow =
				true, false, false, false, false
			ball.Parent = workspace
			local a = math.rad(200 - (n - 1) / 7 * 220)
			table.insert(list, {
				thing = ball,
				at = Vector3.new(math.cos(a) * 21, lights[1] + math.sin(a) * 19, lights[2]),
			})
		else
			-- Like seeds in a sunflower: even, and never the same distance twice.
			local a, far = n * 2.4, spot.r * 0.82 * math.sqrt((n - 0.4) / MANY[spot.size])
			local x, z = spot.x + math.cos(a) * far, spot.z + math.sin(a) * far
			local fx, fz = form.middle[1], form.middle[2]
			for _ = 1, 12 do -- on its skin, not in the grass beside it
				if self.bed.At(x, z).Position.Y - self.bed.root.Y > 6 then
					break
				end
				x, z = x + (fx - x) * 0.12, z + (fz - z) * 0.12
			end
			local thing = self.ctx.World.Kit:Put(
				row.land .. "/" .. row.form .. "_tuft",
				self.bed.At(x, z),
				{ scale = TALL[spot.size] }
			)
			table.insert(list, { thing = thing, x = x, z = z, turn = n * 1.7 })
		end
	end
	return { list = list, kind = spot.kind, size = spot.size, left = #list }
end

function Tufts:_close(i: number)
	local open = self.spots[i]
	if open then
		for _, one in open.list do
			self:_drop(open, one)
		end
		self.spots[i] = nil
	end
end

function Tufts:_drop(open: any, one: any)
	if one.light then
		one.light:Stop()
		one.light = nil
	end
	if one.thing then
		if open.kind == "light" then
			one.thing:Destroy()
		else
			self.ctx.World.Kit:Drop(one.thing)
		end
		one.thing = nil
	end
end

function Tufts:Step(spots: { any }, now: number)
	for i = 1, 4 do
		local done = spots and spots[i]
		if not done or done >= 100 then
			if self.spots[i] and done then
				self:Done(i)
			end
			self:_close(i)
			continue
		end
		local open = self.spots[i]
		if not open then
			open = self:_open(i)
			self.spots[i] = open
		end
		if open.kind == "light" then
			local on = math.floor(done / 100 * 8 + 0.01)
			for n, one in open.list do
				local bob = Vector3.new(0, sin(now * 3 + n) * 0.8, 0)
				local place = self.bed.root * CFrame.new(one.at + bob)
				one.thing.CFrame = place
				one.thing.Color = if n <= on then Light.GOLD else DIM
				if n <= on then
					if not one.light then
						local Big = self.ctx:Get("Big")
						one.light = Big and Big:Glow(6)
						if one.light then
							self.ctx.Stage.Fx:Burst(
								"sparkle",
								place.Position,
								{ size = 3, colour = Light.GOLD }
							)
						end
					end
					if one.light then
						one.light:Put(place.Position)
					end
				elseif one.light then
					one.light:Stop()
					one.light = nil
				end
			end
			continue
		end
		local left = math.ceil(#open.list * (1 - done / 100))
		for n, one in open.list do
			if one.thing and n > left then
				self.ctx.Stage.Fx:Burst(
					"dust",
					self.bed.At(one.x, one.z, 1).Position,
					{ size = 0.5 + open.size }
				)
				self.ctx.Stage.Sound:Play(
					"rustle",
					{ at = self.bed.At(one.x, one.z).Position, pitch = 1.3 - open.size * 0.2 }
				)
				self:_drop(open, one)
			elseif one.thing then
				-- It itches: a shiver runs through it, a rest, a shiver.
				local beat = math.max(0, sin(now * 2.2 + i)) ^ 2
				local shiver = sin(now * 27 + n * 2) * 0.22 * beat
				one.thing:PivotTo(self.bed.At(one.x, one.z) * CFrame.Angles(shiver, one.turn, shiver * 0.7))
			end
		end
	end
end

function Tufts:Done(i: number)
	local spot = self.bed.row.spots[i]
	local at = self.bed.At(spot.x, spot.z, 4).Position
	self.ctx.Stage.Fx:Burst("hearts", at, { size = 4 + spot.size * 3 })
	self.ctx.Stage.Sound:Play("purr", { at = at, line = self.bed.row.line, body = 3 })
end

function Tufts:Destroy()
	for i = 1, 4 do
		self:_close(i)
	end
end

return Tufts
