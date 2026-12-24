--[[
	Cloud: a thought, floating: a cloud with the real thing in it, small, always turned to the eye. It pops in a little too large.

		local cloud = Cloud.new(ctx, recipe, tall?)      tall = how high the thing is drawn; without it it is measured
		cloud:Show(at, scale, dt)      every frame       cloud:Drop()
]]
local Cloud = {}
Cloud.__index = Cloud

local POP = 0.32 -- seconds
local ROOM = 3.6 -- studs of the cloud's inside

local function put(Kit: any, name: string): any
	local thing = Kit:Put(name, CFrame.new(0, -400, 0), { scale = 1, shadow = false })
	return { thing = thing, size = if thing:IsA("Model") then nil else thing.Size }
end

local function place(one: any, scale: number, at: CFrame)
	if one.size then
		one.thing.Size = one.size * scale
	else
		one.thing:ScaleTo(scale)
	end
	one.thing:PivotTo(at)
end

function Cloud.new(ctx: any, recipe: string, tall: number?): any
	local Kit = ctx.World.Kit
	local picture = put(Kit, recipe)
	local size = picture.size or (if tall then nil else picture.thing:GetExtentsSize())
	return setmetatable({
		Kit = Kit,
		cloud = put(Kit, "toon/work_thought"),
		picture = picture,
		tall = tall or math.max(0.1, size.X * 0.8, size.Y),
		age = 0,
	}, Cloud)
end

function Cloud:Show(at: Vector3, scale: number, dt: number)
	self.age += dt
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	local u = math.min(1, self.age / POP)
	scale *= math.max(0.05, 1 + 1.6 * (u - 1) ^ 3 + 0.6 * (u - 1) ^ 2)
	at += Vector3.new(0, 0.35 * scale * math.sin(self.age * 1.3), 0)
	local flat = Vector3.new(eye.X, at.Y, eye.Z)
	if (flat - at).Magnitude < 0.5 then
		return
	end
	local face = CFrame.lookAt(at, flat) * CFrame.Angles(0, math.pi, 0) -- its front, +z, to the eye
	place(self.cloud, scale, face)
	place(
		self.picture,
		scale * ROOM / self.tall,
		face
			* CFrame.new(0, -1.7 * scale, 1.6 * scale)
			* CFrame.Angles(0.12, 0.5 * math.sin(self.age * 0.8), 0)
	)
end

function Cloud:Drop()
	self.Kit:Drop(self.cloud.thing)
	self.Kit:Drop(self.picture.thing)
end

return Cloud
