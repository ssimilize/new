--[[
	Sleeper: the sky of a dream is the one who dreams it: my own monster, from edge to edge, asleep behind the end of the world. It breathes,
	and with each snore the dream hops. Ways turn, a sky does not get lost: it glides along, so that it always lies ahead of whoever rides, a
	little to the side, and comes closer from room to room.

	  Sleeper.new(ctx, { line, stuff, coat }, made, x, z, parent?) -> sleeper      x, z = the middle of the slot
	  sleeper:Step(dt, seconds, room) -> boolean       room = index of the one she is in; true in the frame in which it snores
	  sleeper:Lid(share)                         0 fast asleep, 1 awake: the dream is nearly over
	  sleeper:Destroy()
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Dreams
local Config = require(Shared.Config)
local Make = require(Shared.Make)

local Sleeper = {}
Sleeper.__index = Sleeper

local SNORE = 5 -- seconds from one to the next
local FIRST = 2.2 -- the first one, while one still falls
local HIGH = 620 -- studs
local LAST, EACH = 480, 210 -- how far from the middle of the last room, and so much more for each room before it
local ASIDE = 0.3 -- radians beside the way: the far shapes of the place are seen as well
local GLIDE = 0.55 -- of the way that is left, in a second

local function spot(made: any, x: number, z: number, index: number): CFrame
	local room = made.rooms[index]
	local cx, cz = Make.point(room, 0, Config.ROOM.long / 2)
	local far = LAST + EACH * (#made.rooms - index)
	-- Towards the side where the way goes on, always the same one when it goes straight.
	local after = made.rooms[index + 1]
	local bend = if after then (after.turn - room.turn + 1) % 4 - 1 else 0
	local side = if bend == 0 then (if made.rooms[1].look % 2 == 0 then 1 else -1) else bend
	local ex, ez =
		Make.point(room, side * math.sin(ASIDE) * far, Config.ROOM.long / 2 + math.cos(ASIDE) * far)
	local at = Vector3.new(x + ex, Config.HIGH - HIGH * 0.42, z + ez) -- half under the horizon
	return CFrame.lookAt(at, Vector3.new(x + cx, at.Y, z + cz)) -- her face towards whoever comes
end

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
	local at = spot(made, x, z, 1)
	pet:Place(at)
	pet:Do("sleep")
	return setmetatable({
		_ctx = ctx,
		_pet = pet,
		_next = FIRST,
		_lid = 0,
		_made = made,
		_x = x,
		_z = z,
		_room = 1,
		_at = at,
		_goal = at,
	}, Sleeper)
end

function Sleeper:Step(dt: number, seconds: number, room: number?): boolean
	if room and room ~= self._room and self._made.rooms[room] then
		self._room = room
		self._goal = spot(self._made, self._x, self._z, room)
	end
	if self._at ~= self._goal then
		local Prefs = self._ctx.Prefs
		if Prefs and not Prefs.Motion() or (self._at.Position - self._goal.Position).Magnitude < 1.5 then
			self._at = self._goal
		else
			self._at = self._at:Lerp(self._goal, 1 - math.exp(-dt * GLIDE))
		end
		self._pet:Place(self._at)
	end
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
