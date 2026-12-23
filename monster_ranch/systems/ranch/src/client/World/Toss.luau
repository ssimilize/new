--[[
	Toss: small things that fly through the air by themselves: hats, birds, frogs, fish, stars. Thrown, falling, turning, gone.

		local toss = Toss.new(ctx, folder)
		toss:Throw(name, from, velocity, { colour, scale, gravity, spin, seconds, ground, bounce, done, thing, trail })
			trail   a burst of Stage.Fx it leaves behind, twelve a second
			thing   something that is already there; it is not dropped, done(thing) gets it back
			ground  height on which it bounces (bounce 0..1) or, without bounce, ends
		toss:Step(dt)     toss:Clear()
]]

local Toss = {}
Toss.__index = Toss

local MOST = 24

function Toss.new(ctx: any, folder: any)
	return setmetatable({ ctx = ctx, folder = folder, all = {} }, Toss)
end

function Toss:Throw(name: string?, from: CFrame, velocity: Vector3, options: any?)
	local o = options or {}
	if #self.all >= MOST and not o.thing then
		return
	end
	local thing = o.thing
		or self.ctx.World.Kit:Put(name, from, {
			parent = self.folder,
			colour = o.colour,
			scale = o.scale,
			shadow = false,
		})
	table.insert(self.all, {
		trail = o.trail,
		puff = 0,
		thing = thing,
		own = o.thing == nil,
		at = from.Position,
		turn = from.Rotation,
		v = velocity,
		g = o.gravity or 60,
		spin = o.spin or Vector3.zero,
		left = o.seconds or 3,
		ground = o.ground,
		bounce = o.bounce,
		done = o.done,
	})
end

function Toss:_end(index: number)
	local one = self.all[index]
	table.remove(self.all, index)

	if one.done then
		one.done(one.thing, one.at)
	end
	if one.own then
		self.ctx.World.Kit:Drop(one.thing)
	end
end

function Toss:Step(dt: number)
	for index = #self.all, 1, -1 do
		local one = self.all[index]
		one.left -= dt
		one.v -= Vector3.new(0, one.g * dt, 0)
		one.at += one.v * dt
		one.turn *= CFrame.Angles(one.spin.X * dt, one.spin.Y * dt, one.spin.Z * dt)
		local over = one.left <= 0
		if one.ground and one.at.Y < one.ground and one.v.Y < 0 then
			one.at = Vector3.new(one.at.X, one.ground, one.at.Z)
			if one.bounce then
				one.v = Vector3.new(one.v.X * 0.7, -one.v.Y * one.bounce, one.v.Z * 0.7)
				one.spin *= 0.6
			else
				over = true
			end
		end
		if over then
			self:_end(index)
		else
			one.thing:PivotTo(one.turn + one.at)
			if one.trail then
				one.puff -= dt
				if one.puff <= 0 then
					one.puff = 1 / 12
					self.ctx.Stage.Fx:Burst(one.trail, one.at, { size = 0.8, count = 0.4 })
				end
			end
		end
	end
end

function Toss:Clear()
	for index = #self.all, 1, -1 do
		self:_end(index)
	end
end

return Toss
