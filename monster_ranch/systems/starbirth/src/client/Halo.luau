--[[
	Halo: the sign that somebody is big enough for the stars: a star of the night circles over her head, by day too.

		local halo = Halo.new(ctx)
		halo:Step(dt, lines)     lines = those who are ready now and stand on their own feet
		halo:Destroy()
]]

local Halo = {}
Halo.__index = Halo

function Halo.new(ctx: any): any
	return setmetatable({ ctx = ctx, stars = {}, time = 0 }, Halo)
end

function Halo:Step(dt: number, lines: { string })
	self.time += dt
	local Pets = self.ctx:Get("Pets")
	local Kit = self.ctx.World.Kit
	for line, star in table.clone(self.stars) do
		if not table.find(lines, line) then
			self.stars[line] = nil
			Kit:Drop(star)
		end
	end
	for index, line in lines do
		local body = Pets and Pets:Body(line)
		if body and not body.gone then
			local h = body.height
			if not self.stars[line] then
				self.stars[line] = Kit:Put("birth/spark", body.place, { scale = h / 80, shadow = false })
			end
			local a = self.time * 1.1 + index * 2
			local head = (body.place * body:Local("head")).Position
			local at = head
				+ Vector3.new(
					math.cos(a) * 0.34 * h,
					h * (0.2 + 0.03 * math.sin(a * 2.3)),
					math.sin(a) * 0.34 * h
				)
			local eye = workspace.CurrentCamera.CFrame.Position
			self.stars[line]:PivotTo(
				CFrame.lookAt(at, at * 2 - eye) * CFrame.Angles(0, 0, math.sin(a * 1.7) * 0.3)
			)
		end
	end
end

function Halo:Destroy()
	for _, star in self.stars do
		self.ctx.World.Kit:Drop(star)
	end
	table.clear(self.stars)
end

return Halo
