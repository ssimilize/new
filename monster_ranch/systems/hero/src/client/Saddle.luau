--[[
	Saddle: Mount says where a rider is; here is read off the monster under them how it goes, so that the hero can ride it with
	all she has (core/client/Hero/Ride). Nothing of Mount has to know that.

		Saddle.new(ctx) -> saddle
		saddle:Step(player, walker, dt)      before the step of the walker, which comes before that of Mount: puts `ride` into its carry
		saddle:Leave(player)

	Who gives a ride of their own in walker:Carry({ ride = ... }) is believed. Whoever is carried in another pose than "sit" or
	"stand", or without her monster (a throw, a fight), does not ride.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SIZES = require(ReplicatedStorage.Content.Big).SIZES

local Saddle = {}
Saddle.__index = Saddle

local atan2, exp, max, pi = math.atan2, math.exp, math.max, math.pi
local LOST = 240 -- studs a second more than she can run: she was put somewhere else
local FALLS = 7 -- studs a second up or down, for a horse: from there on it is no step and no slope
local SINKS = { 3, 26 } -- slower than one falls: on foil
local FLAT = 0.68 -- of its height
local FLOAT = 0.55 -- of its height a monster that swims is under water (Mount: Config.FLOAT)
local UNDER = 1.6 -- times that: whoever is deeper does not swim, but stands in a room under the sea
local DIPS = 0.2 -- seconds: so often the water is asked for
local WALL = 0.6 -- the nose so high: up a wall

function Saddle.new(ctx: any): any
	return setmetatable({ ctx = ctx, list = {} }, Saddle)
end

function Saddle:Leave(player: any)
	self.list[player] = nil
end

function Saddle:Step(player: any, walker: any, dt: number)
	local how = walker:Carried()
	local now = self.list[player]
	local given = how and how.ride and not (now and how.ride == now.ride) -- mine of the frame before is none of theirs
	-- Mount carries her up in a straight line, in the pose of a hop; she leaps it herself.
	local leaps = how ~= nil and how.pose == "hop" and walker:Leaps()
	if not how or given or not leaps and how.pose ~= "sit" and how.pose ~= "stand" then
		self.list[player] = nil
		return
	end
	local Mount = self.ctx:Get("Mount")
	local critter = Mount and Mount.Body and Mount:Body(player.UserId)
	if
		not critter
		or critter.gone
		or not critter.place
		or not critter.model:IsDescendantOf(workspace)
		or (how.place.Position - critter.place.Position).Magnitude > 1.6 * critter.height + 6
	then
		self.list[player] = nil
		return
	end
	local size = math.clamp((critter.form or 1) - 1, 0, 3)
	local rule = SIZES[size + 1]
	local at = critter.place.Position
	local look = critter.place.LookVector
	local yaw = atan2(-look.X, -look.Z)
	if not now or now.critter ~= critter then
		now = {
			critter = critter,
			at = at,
			yaw = yaw,
			speed = 0,
			turn = 0,
			vy = 0,
			sinks = 0,
			ride = {
				critter = critter,
				size = size,
				speed = 0,
				full = rule.speed,
				turn = 0,
				vy = 0,
				air = false,
			},
		}
		self.list[player] = now
	end
	-- A frame in which no time passes (a blow that stops the picture) says nothing about how fast it is.
	if dt <= 0 then
		now.ride.size, now.ride.full = size, rule.speed
		how.ride = now.ride
		return
	end
	-- What one sees of it now it did in the frame before.
	local gone = now.gone or dt
	now.gone = dt
	if gone > 0 then
		local way = at - now.at
		local flat = math.sqrt(way.X * way.X + way.Z * way.Z) / gone
		local up = way.Y / gone
		local turn = ((yaw - now.yaw + pi) % (2 * pi) - pi) / gone
		if flat > rule.speed + LOST then
			flat, up, turn = now.speed, 0, 0
		end
		now.speed += (flat - now.speed) * (1 - exp(-dt * 20))
		now.vy += (up - now.vy) * (1 - exp(-dt * 26))
		now.turn += (turn - now.turn) * (1 - exp(-dt * 12))
	end
	now.at, now.yaw = at, yaw
	-- A step or a slope is no jump; Mount lets its monster fall as soon as it has no ground.
	local climbs = look.Y > WALL and now.vy > 1
	local tall = math.sqrt(max(rule.studs, 1) / 8)
	local air = not climbs
		and (
			critter:Doing() == "fall"
			or math.abs(now.vy) > FALLS * tall and math.abs(now.vy) > 0.75 * now.speed
		)
	now.sinks = if air
			and now.vy < -SINKS[1]
			and now.vy > -SINKS[2]
			and now.speed > 0.4 * rule.speed
		then now.sinks + dt
		else 0
	local ride = now.ride
	ride.size, ride.speed, ride.full = size, now.speed, rule.speed
	ride.turn, ride.vy, ride.air = now.turn, now.vy, air
	ride.climbs, ride.glides = climbs, now.sinks > 0.35
	-- In the water: 1 = it swims. Whoever flies over it, or stands on a bridge, is dry.
	now.dips = (now.dips or 0) - dt
	if now.dips <= 0 then
		now.dips = DIPS
		local Land = self.ctx:Get("Land")
		now.water = if Land and Land.Water then Land:Water(at.X, at.Z) else nil
	end
	local deep = if now.water and not air then (now.water - at.Y) / (FLOAT * max(critter.height, 0.1)) else 0
	ride.swim = if deep > UNDER then 0 else math.clamp(deep, 0, 1)
	-- Clay in a gap is held down; a landing is over sooner.
	local scale = critter.body and critter.body.scale
	now.low = if scale and scale.Y < FLAT then (now.low or 0) + dt else 0
	ride.flat = now.low > 0.12
	how.ride = ride
end

return Saddle
