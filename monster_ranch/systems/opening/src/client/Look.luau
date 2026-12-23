--[[
	Look: at home the camera keeps the one thing in the picture that matters now, past the player's shoulder, until somebody
	walks or turns the camera. From then on it is theirs, for the rest of the minute.

		local look = Look.new(ctx)
		look:At(where)      where() -> Vector3?      nil: nothing, the camera goes home
		look:Free()         the player has taken the camera
		look:Step(dt)
]]

local PRIORITY = 5 -- under everything the systems film themselves

local Look = {}
Look.__index = Look

function Look.new(ctx: any)
	return setmetatable({ ctx = ctx, where = nil, camera = nil, free = false }, Look) :: any
end

function Look:At(where: (() -> Vector3?)?)
	self.where = where
	if not where then
		self:_drop()
	end
end

function Look:Free()
	self.free = true
	self:_drop()
end

function Look:_drop()
	if self.camera then
		self.camera:Release(0.6)
		self.camera = nil
	end
end

function Look:_take()
	self.camera = self.ctx.Stage.Camera:Take({
		name = "OpeningLook",
		priority = PRIORITY,
		blend = 0.7,
		step = function()
			local me, it = self.me, self.it
			local away = (me - it) * Vector3.new(1, 0, 1)
			away = if away.Magnitude < 0.5 then Vector3.zAxis else away.Unit
			local side = Vector3.new(away.Z, 0, -away.X)
			local eye = me + away * 10 + side * 5 + Vector3.new(0, 4, 0)
			return CFrame.lookAt(eye, it:Lerp(me, 0.2) + Vector3.new(0, 0.4, 0)), 62, it
		end,
	})
end

function Look:Step(dt: number)
	local character = self.ctx.Player.Character
	local root = character and character.PrimaryPart
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local it = self.where and not self.free and self.where()
	if not it or not root then
		self:_drop()
		return
	elseif humanoid and humanoid.MoveDirection.Magnitude > 0.1 then
		self:Free()
		return
	end
	self.me = root.Position
	self.it = if self.camera then self.it:Lerp(it, 1 - math.exp(-dt * 4)) else it
	if not self.camera then
		self:_take()
	end
end

return Look
