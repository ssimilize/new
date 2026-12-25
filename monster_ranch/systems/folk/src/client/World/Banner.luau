--[[
	Banner: a champion is as tall as a child, and from fifty steps he is ten pixels, behind a cottage nothing. So a pole that looks over the roofs stands beside him with a cloth in his colour and
	the picture of the rule of the week on it. It turns to whoever comes. The cloth hangs down when he has something for her: the land has the hearts
	he asks for, and he has not paid yet this week; else it is rolled up. So one sees across a land whom to visit, without an arrow.

		local banner = Banner.new(ctx, x, z, colour)
		banner:Up(on)          is he worth a visit now?         banner:Turn(n | nil)      the rule of the week
		banner:Hide(on)        while there is a fight at his place
		banner:Step(dt, me)    banner:Destroy()                 banner:Down() -> 0..1     how far the cloth hangs
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Turns = require(ReplicatedStorage.Systems.Folk.Turns)

local Me = require(script.Parent.Me)
local Thing = require(script.Parent.Thing)

type Any = any

local Banner = {}
Banner.__index = Banner

local ASIDE = 5 -- studs from him to the pole
local ROOM = 1.6 -- of the pole: nothing of the land stands there
local ARM = 37.4 -- where the cloth hangs
local ROLLED = 0.09
local BADGE, SIGN = 5, 3 -- the picture: under the arm, and how large

-- The first free place around him, behind him before any other.
local function place(ctx: Any, x: number, z: number): (number, number)
	local Land = ctx:Get("Land")
	for step = 0, 7 do
		local a = math.rad(200 + step * 45)
		local px, pz = x + math.sin(a) * ASIDE, z + math.cos(a) * ASIDE
		if not Land or #Land:Things(px, pz, ROOM) == 0 then
			return px, pz
		end
	end
	return x, z - ASIDE
end

function Banner.new(ctx: Any, x: number, z: number, colour: Color3): Any
	local folder = Instance.new("Folder")
	folder.Name = "Folk_banner"
	folder.Parent = workspace
	local Kit = ctx.World.Kit
	local px, pz = place(ctx, x, z)
	return setmetatable({
		_ctx = ctx,
		_folder = folder,
		_x = px,
		_z = pz,
		_pole = Thing.new(Kit, "folk/pole", folder, { shadow = true }),
		_cloth = Thing.new(Kit, "folk/cloth", folder, { shadow = true, colour = colour }),
		_soft = { x = 0, v = 0, goal = 0 },
		_time = (x * 7 + z) % 10,
	}, Banner) :: Any
end

function Banner:Up(on: boolean)
	local soft = self._soft
	local goal = if on then 1 else 0
	if goal ~= soft.goal then
		soft.goal = goal
		if self._known then
			self._ctx.Stage.Sound:Play("rustle", { at = self:_at(), pitch = 0.8 })
		else
			soft.x = goal -- it hung like that before I came
		end
	end
	self._known = true
end

function Banner:Turn(n: number?)
	if n == self._n then
		return
	end
	self._n = n
	if self._sign then
		self._sign:Destroy()
	end
	self._sign = n and Thing.new(self._ctx.World.Kit, Turns.patch(n), self._folder) or nil
end

function Banner:Hide(on: boolean)
	if on == self._hidden then
		return
	end
	self._hidden = on
	self._pole:Show(not on)
	self._cloth:Show(not on)
end

function Banner:Down(): number
	return self._soft.x
end

function Banner:_at(): Vector3
	return Vector3.new(self._x, Me.floor(self._ctx, self._x, self._z), self._z)
end

function Banner:Step(dt: number, me: Vector3)
	local sign = self._sign
	if self._hidden then
		if sign then
			sign:Show(false)
		end
		return
	end
	self._time += dt
	local soft, t = self._soft, self._time
	local step = math.min(dt, 1 / 30)
	soft.v += ((soft.goal - soft.x) * 70 - soft.v * 9) * step
	soft.x += soft.v * step
	local at = self:_at()
	local way = me - at
	local yaw = self._yaw or 0
	if way.X * way.X + way.Z * way.Z > 9 then
		local want = math.atan2(way.X, way.Z)
		local turn = (want - (self._yaw or want) + math.pi) % (2 * math.pi) - math.pi
		yaw = (self._yaw or want) + turn * (1 - math.exp(-dt * 2.5))
	end
	self._yaw = yaw
	local pole = CFrame.new(at) * CFrame.Angles(0, yaw, 0)
	self._pole:At(pole)
	local long = math.max(ROLLED, soft.x)
	local sway = math.sin(t * 1.3) * 5 + math.sin(t * 2.9) * 2
	local cloth = pole
		* CFrame.new(0, ARM, 0.6)
		* CFrame.Angles(math.rad(sway * long), 0, math.rad(math.sin(t * 0.9) * 2 * long))
	self._cloth:At(cloth, 1, Vector3.new(1, long, 1 + (1 - math.min(1, long)) * 3))
	if sign then
		local seen = long > 0.6
		sign:Show(seen)
		if seen then
			sign:At(cloth * CFrame.new(0, -BADGE * long, 0.28), SIGN)
		end
	end
end

function Banner:Destroy()
	self._pole:Destroy()
	self._cloth:Destroy()
	if self._sign then
		self._sign:Destroy()
	end
	self._folder:Destroy()
end

return Banner
