--[[
	Shot: the hat cannon. It looks about by itself; whoever climbs in flies where it looks when it goes off, on a beat: at the next one after
	a press, or when the fuse is down. A hill does not fit.

	  Shot.new(ctx) -> shot      shot:Offer(at) -> offer | nil      shot:Load()      shot:Press()
	  shot:Step(dt, at, beat, near)      shot:Fact({ what = "load" | "shot", user, size })      what others do
	  shot.mine                  nil or { phase = "in" | "waits" | "flies", ... }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Shared = ReplicatedStorage.Systems.Toon
local Tells = require(script.Parent.Tells)
local Cannon = require(Shared.Cannon)
local Config = require(Shared.Config)

local C = Config.CANNON
local IN = 0.55 -- seconds of the hop into it
local DEEP = { 7, 4, -2 } -- how far behind the lip each size sits: of a house one sees all but its seat
local KICK = 9 -- studs back

local Shot = {}
Shot.__index = Shot

function Shot.new(ctx: any): any
	return setmetatable({
		ctx = ctx,
		Mount = ctx:Get("Mount"),
		Land = ctx:Get("Land"),
		kick = 0, -- 1 = just now
		gulp = 0,
		mine = nil :: any,
		asks = false,
		tells = Tells.new(ctx),
	}, Shot)
end

function Shot:_floor(): number
	return self.Land:Height(C.x, C.z)
end

function Shot:Offer(at: Vector3): any
	local dx, dz = at.X - C.x, at.Z - C.z
	if
		self.mine
		or self.asks
		or self.Mount:Busy()
		or dx * dx + dz * dz > C.reach * C.reach
		or self.Mount:Size() > #C.shots - 1
	then
		return nil
	end
	return {
		what = "cannon",
		icon = "jump",
		x = C.x,
		z = C.z,
		y = self:_floor() + C.up,
		up = 6,
		reach = C.reach + 20,
		fn = function()
			self:Load()
		end,
	}
end

function Shot:Load()
	if self.mine or self.asks or self.Mount:Busy() then
		return
	end
	self.asks = true
	local ok, said = self.ctx.Net:Request("Cannon", { shot = false })
	self.asks = false
	if not ok or not said.ok or self.Mount:Busy() then
		self.ctx.Stage.Sound:Play("nope")
		return
	end
	local size = self.Mount:Size()
	self.Mount:Take("cannon")
	self.mine =
		{ phase = "in", t = 0, from = self.Mount:Place(), size = size, tall = Big.SIZES[size + 1].studs }
	self.carry = { hero = nil, body = self.mine.from, pose = "ride", studs = self.mine.tall }
	self.ctx.Stage.Sound:Play("jump", { at = self.mine.from.Position })
	local Camera = self.ctx.Stage.Camera
	self.film = Camera:Take({
		name = "ToonCannon",
		priority = 6,
		blend = 0.5,
		step = function()
			local mine = self.mine
			local body = self.carry.body.Position
			local a = mine and mine.angle or C.turn
			local out = Vector3.new(math.sin(a), 0, math.cos(a))
			if not mine or mine.phase ~= "flies" then
				-- Over the cannon's shoulder, so that one sees where it looks.
				local base = Vector3.new(C.x, self:_floor(), C.z)
				return Camera.look(
					base - out * 62 + Vector3.new(0, 48, 0),
					base + out * 90 + Vector3.new(0, 24, 0)
				),
					70,
					body
			end
			local back = 24 + mine.tall * 2.4
			return Camera.look(
				body - out * back + Vector3.new(0, 7 + mine.tall, 0),
				body + Vector3.new(0, mine.tall * 0.4, 0)
			),
				78,
				body
		end,
	})
end

function Shot:Press()
	local mine = self.mine
	if mine and mine.phase == "waits" and not mine.pressed then
		mine.pressed = self.ctx.Stage.LandBeat()
		self.ctx.Stage.Sound:Play("press")
	end
end

function Shot:_bang(size: number, beat: number, mine: boolean)
	local x, y, z = Cannon.muzzle(beat, self:_floor())
	local at = Vector3.new(x, y, z)
	self.kick = 1
	local Stage = self.ctx.Stage
	Stage.Sound:Play("launch", { at = at, pitch = 1.25 - size * 0.18 })
	Stage.Sound:Play("bang", { at = at, pitch = 1.1 - size * 0.12 })
	Stage.Fx:Burst("rocket", at, { size = 4 + size * 1.5 })
	Stage.Fx:Burst("confetti", at, { size = 4 + size })
	Stage.Camera:Shake(if mine then 0.7 else 0.35, at)
	if mine then
		Stage.Buzz("heavy")
	end
end

function Shot:Fact(fact: any)
	if fact.user == self.ctx.Player.UserId then
		return -- I have seen it already
	end
	if fact.what == "load" then
		self.gulp = 1
		self.ctx.Stage.Sound:Play("gulp", { at = Vector3.new(C.x, self:_floor() + C.up, C.z) })
	elseif fact.what == "shot" then
		self:_bang(fact.size, self.ctx.Stage.LandBeat(), false)
	end
end

function Shot:_mine(dt: number, beat: number)
	local mine = self.mine
	mine.t += dt
	local floor = self:_floor()
	if mine.phase ~= "flies" then
		mine.angle = Cannon.angle(beat)
		local out = Vector3.new(math.sin(mine.angle), 0, math.cos(mine.angle))
		local x, y, z = Cannon.muzzle(beat, floor)
		local seat = CFrame.lookAlong(
			Vector3.new(x, y - mine.tall * 0.4, z) - out * DEEP[mine.size + 1],
			out + Vector3.yAxis * 0.5
		)
		if mine.phase == "in" then
			local s = math.min(mine.t / IN, 1)
			local from = mine.from
			self.carry.body = from:Lerp(seat, s) + Vector3.new(0, 4 * 14 * s * (1 - s), 0)
			if s >= 1 then
				mine.phase, mine.loaded, mine.tick = "waits", beat, math.floor(beat)
				self.gulp = 1
				self.ctx.Stage.Sound:Play("gulp", { at = seat.Position })
			end
		else
			self.carry.body = seat
			if math.floor(beat) > mine.tick then
				mine.tick = math.floor(beat)
				self.ctx.Stage.Sound:Play(
					"tick",
					{ at = seat.Position, pitch = 1 + 0.12 * (beat - mine.loaded) }
				)
				self.ctx.Stage.Fx:Burst(
					"sparks",
					Vector3.new(C.x, floor + C.up + 10, C.z) - out * 10,
					{ size = 1.6 }
				)
			end
			local goes = Cannon.goes(mine.loaded, beat, mine.pressed)
			if goes then
				local Land = self.Land
				mine.flight = Cannon.shot(mine.size, goes, floor, function(gx, gz)
					return math.max(Land:Height(gx, gz), Land:Water(gx, gz))
				end)
				mine.phase, mine.t = "flies", 0
				self:_bang(mine.size, goes, true)
				task.spawn(function()
					self.ctx.Net:Request("Cannon", { shot = true })
				end)
			end
		end
	else
		local flight = mine.flight
		local x, y, z = Cannon.at(flight, mine.t)
		local nx, ny, nz = Cannon.at(flight, math.min(mine.t + 0.05, flight.seconds))
		local way = Vector3.new(nx - x, ny - y, nz - z)
		mine.way = if way.Magnitude > 0.01 then way else mine.way or Vector3.zAxis
		self.carry.body = CFrame.lookAlong(Vector3.new(x, y, z), mine.way)
	end
	self.Mount:Carry(self.carry)
	local pet = self.Mount:Body()
	self.carry.hero = pet and pet:Local("back") or self.carry.body
	self.tells:Step(dt, self.carry.body)
	if mine.phase == "flies" and mine.t >= mine.flight.seconds then
		self:_down()
	end
end

function Shot:_down()
	local mine, flight = self.mine, self.mine.flight
	local at = Vector3.new(flight.bx, flight.by, flight.bz)
	local flat = mine.way * Vector3.new(1, 0, 1)
	self.carry.body = CFrame.lookAlong(at, if flat.Magnitude > 0.01 then flat else Vector3.zAxis)
	self.carry.speed = 26 -- she runs on
	self.mine = nil
	self.film:Release(0.7)
	self.Mount:Give("cannon")
	self.Mount:Fling(34)
	local Stage = self.ctx.Stage
	Stage.Sound:Play("land", { at = at, pitch = 1.2 - mine.size * 0.2 })
	Stage.Fx:Burst("land", at, { size = 2 + mine.size * 2 })
	Stage.Camera:Shake(0.3 + mine.size * 0.2, at)
end

function Shot:Step(dt: number, _: Vector3, beat: number, near: boolean)
	if self.mine then
		self:_mine(dt, beat)
	elseif not near then
		return
	end
	self.row = self.row or self:_row()
	if not self.row then
		return
	end
	self.kick = math.max(0, self.kick - dt * 1.6)
	self.gulp = math.max(0, self.gulp - dt * 3)
	-- It turns with everything on it, jumps back when it goes off, and swallows with its whole body.
	local out = Vector3.new(math.sin(C.turn), 0, math.cos(C.turn))
	local back = self.kick * self.kick
	local hop = math.sin(self.kick * math.pi) * 3 + math.sin(self.gulp * math.pi) * 1.4
	self.Land:Lay(
		self.row,
		CFrame.new(C.x, hop, C.z)
			* CFrame.Angles(0, Cannon.angle(beat) - C.turn, 0)
			* CFrame.new(-C.x - out.X * back * KICK, 0, -C.z - out.Z * back * KICK)
	)
end

function Shot:_row(): any
	for _, row in self.Land:All("toon") do
		if row.recipe == "toon/decor_cannon" and not row.on and math.abs(row.x - C.x) < 5 then
			return row
		end
	end
	return nil
end

return Shot
