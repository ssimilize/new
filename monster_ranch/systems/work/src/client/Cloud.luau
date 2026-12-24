--[[
	Cloud: a thought, floating: a cloud with the real thing in it, small, always turned to the eye. It pops in a little too large.

		local cloud = Cloud.new(ctx, what, tall?)      what = a recipe, or the parts of a work (Places.picture); tall = how high
		                                               the thing is drawn; without it it is measured
		cloud:Show(at, scale, dt)      every frame       cloud:Drop()
]]
local Picture = require(script.Parent.Picture)

local Cloud = {}
Cloud.__index = Cloud

local POP = 0.32 -- seconds
local ROOM = 3.6 -- studs of the cloud's inside

function Cloud.new(ctx: any, what: any, tall: number?): any
	local Kit = ctx.World.Kit
	local parts = if type(what) == "string" then { { recipe = what, at = CFrame.identity } } else what
	local hidden = CFrame.new(0, -400, 0)
	local picture = Picture.new(Kit, parts, hidden, { scale = 1, shadow = false })
	local size = if tall then nil else picture:Size()
	return setmetatable({
		cloud = Picture.new(
			Kit,
			{ { recipe = "toon/work_thought", at = CFrame.identity } },
			hidden,
			{ shadow = false }
		),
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
	self.cloud:Scale(scale)
	self.cloud:PivotTo(face)
	self.picture:Scale(scale * ROOM / self.tall)
	self.picture:PivotTo(
		face
			* CFrame.new(0, -1.7 * scale, 1.6 * scale)
			* CFrame.Angles(0.12, 0.5 * math.sin(self.age * 0.8), 0),
		self.age
	)
end

function Cloud:Drop()
	self.cloud:Drop()
	self.picture:Drop()
end

return Cloud
