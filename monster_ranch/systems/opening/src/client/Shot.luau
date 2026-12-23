--[[
	Shot: the player sees who flies there. At the Moon, in the silence before the one egg floats down: once from the front, big,
	for two seconds, nothing else in the picture. Then the egg comes, and it would hide everybody: the camera of the flight has
	the hug from the side. It films whoever flies (Flight:Now), the doll of today or the hero.

		local shot = Shot.new(ctx)     nil when nobody flies
		shot:Destroy()                 the camera goes back to the flight; it does so by itself after SECONDS
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)

local Shot = {}
Shot.__index = Shot

local SECONDS = 2.2 -- from the first glide until the egg is about to come into the picture (it waits Config.QUIET up there)
local PRIORITY = 60 -- above the cameras of the flight
local FROM, TO = 10.4, 9 -- studs away: it comes a little nearer all the time
local FOV = 50 -- a body of five studs fills two thirds of the height
local LOW, EYES = -0.9, 0.5 -- from below the chest up to the face: she looks tall
local ASIDE = 0.3 -- radians: not quite from the front, the nose is seen
local OUT = 0.6

function Shot.new(ctx: any): any
	local Flight = ctx:Get("Flight")
	local now = Flight and Flight.Now and Flight:Now()
	if not now then
		return nil
	end
	local flying = Flight:_now()
	if flying and flying.flyer then
		flying.flyer:Pose("cheer")
		local hero = flying.flyer.Hero -- the doll has no face
		if hero then
			hero:Face("happy", SECONDS)
		end
	end
	local self = setmetatable({ ctx = ctx }, Shot) :: any
	ctx.UI.Hud:Aside("OpeningShot", true)
	local still = not ctx.Prefs.Motion()
	local side = if ctx.Prefs.LeftHanded() then -1 else 1
	local time, frame = 0, now.frame
	self.camera = ctx.Stage.Camera:Take({
		name = "OpeningShot",
		priority = PRIORITY,
		blend = 0.5,
		step = function(dt: number)
			time += dt
			local here = Flight:Now()
			frame = if here then here.frame else frame
			-- The window stands upright here: its Y looks where the face looks.
			local front, right = frame.YVector, frame.XVector
			local u = if still then 1 else Ease.inOutSine(math.clamp(time / SECONDS, 0, 1))
			local angle = if still then ASIDE else ASIDE * (1 - 0.6 * u)
			local way = front * math.cos(angle) + right * (math.sin(angle) * side)
			local at = frame.Position
			local eye = at + way * Ease.lerp(FROM, TO, u) + Vector3.new(0, LOW, 0)
			return CFrame.lookAt(eye, at + Vector3.new(0, EYES, 0)), FOV
		end,
	})
	self.ends = task.delay(SECONDS, function()
		self.ends = nil
		self:Destroy()
	end)
	return self
end

function Shot:Destroy()
	if self.ends then
		task.cancel(self.ends)
		self.ends = nil
	end
	if self.camera then
		self.camera:Release(OUT)
		self.camera = nil
		self.ctx.UI.Hud:Aside("OpeningShot", false)
	end
end

return Shot
