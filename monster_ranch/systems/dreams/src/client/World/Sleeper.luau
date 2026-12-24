--[[
	Sleeper: the sky of a dream is the one who dreams it: my own monster, as high as a mountain, asleep behind the end of the world. It breathes,
	and with each snore the dream hops.

	  Sleeper.new(ctx, { line, stuff, coat }, made, x, z, parent?) -> sleeper      x, z = the middle of the slot
	  sleeper:Step(dt, seconds) -> boolean       true in the frame in which it snores
	  sleeper:Lid(share)                         0 fast asleep, 1 awake: the dream is nearly over
	  sleeper:Destroy()
]]

local Config = require(game:GetService("ReplicatedStorage").Systems.Dreams.Config)

local Sleeper = {}
Sleeper.__index = Sleeper

local SNORE = 5 -- seconds from one to the next
local FIRST = 2.2 -- the first one, while one still falls
local HIGH, FAR = 150, 250 -- studs

function Sleeper.new(ctx: any, one: any, made: any, x: number, z: number, parent: any): any
	local pet = ctx.Critters.New({
		line = one.line,
		form = 4,
		stuff = one.stuff,
		coat = one.coat or nil,
		size = HIGH,
		quiet = true,
		still = true,
		own = true,
		parent = parent,
	})
	-- Behind the doors, a little to the side, half under the horizon, her face towards whoever comes.
	local far = made.doors
	pet:Place(
		CFrame.new(x + far.x + 70, Config.HIGH - 62, z + far.z - FAR) * CFrame.Angles(0, math.pi * 0.92, 0)
	)
	pet:Do("sleep")
	return setmetatable({ _ctx = ctx, _pet = pet, _next = FIRST, _lid = 0 }, Sleeper)
end

function Sleeper:Step(_dt: number, seconds: number): boolean
	if seconds < self._next then
		return false
	end
	self._next = seconds + SNORE
	return self._lid < 1
end

function Sleeper:Lid(share: number)
	if share >= 1 and self._lid < 1 then
		self._pet:Do("yawn")
	end
	self._lid = share
end

function Sleeper:Destroy()
	self._pet:Destroy()
end

return Sleeper
