--[[
	Shot: the hat cannon. It looks about by itself; whoever climbs in flies where it looks when it goes off, on a beat: at the next one after
	a press, or when the fuse is down. A hill does not fit: she sits on it like a plug, every beat pumps her a little higher, and then it is
	the cannon that flies, over and over, while she tumbles down before it.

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
local HALF = 7 -- studs from the foot of the cannon to the middle it turns over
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
		away = nil :: number?, -- seconds since a hill has sent it off
		asks = false,
		tells = Tells.new(ctx),
	}, Shot)
end

function Shot:_floor(): number
	return self.Land:Height(C.x, C.z)
end

function Shot:Offer(at: Vector3): any
	local dx, dz = at.X - C.x, at.Z - C.z
	local reach = C.reach + (if self.Mount:Size() == 3 then C.wide else 0)
	if self.mine or self.away or self.asks or self.Mount:Busy() or dx * dx + dz * dz > reach * reach then
		return nil
	end
	return {
		what = "cannon",
		icon = "jump",
		x = C.x,
		z = C.z,
		y = self:_floor() + C.up,
		up = 6,
		reach = reach + 20,
		fn = function()
			self:Load()
		end,
	}
end

function Shot:Load()
	if self.mine or self.away or self.asks or self.Mount:Busy() then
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
	self.Mount:Take("cannon", function()
		self:_lost()
	end)
	self.mine =
		{ phase = "in", t = 0, from = self.Mount:Place(), size = size, tall = Big.SIZES[size + 1].studs }
	self.carry = { hero = nil, body = self.mine.from, pose = "ride", studs = self.mine.tall }
	if size == 3 then
		local pet = self.Mount:Body()
		self.sits = pet and pet:Do("sit")
	end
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
			if mine and mine.size == 3 then
				-- From the side, and far enough for both: what flies here is the cannon.
				local base = Vector3.new(C.x, self:_floor(), C.z)
				local side = Vector3.new(out.Z, 0, -out.X)
				return Camera.look(
					base + side * 230 + out * 60 + Vector3.new(0, 64, 0),
					base + out * 6 + Vector3.new(0, 74, 0)
				),
					64,
					body
			elseif not mine or mine.phase ~= "flies" then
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
	if size == 3 then
		self.away = 0
		Stage.Sound:Play("whoosh", { at = at, pitch = 0.6 })
		Stage.Sound:Play("spin", { at = at, pitch = 0.7 })
		Stage.Fx:Burst("poof", at, { size = 9 })
	end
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
		local seat
		if mine.size == 3 then
			-- On top of it. It blows into her with every beat; she rises, and trembles more and more.
			local since = if mine.phase == "waits" then beat - mine.loaded else 0
			local up = math.floor(since) + math.min(1, since % 1 * 4)
			local shiver = 0.012 * since * math.sin(mine.t * 46)
			seat = CFrame.lookAlong(Vector3.new(C.x, floor + C.plug + up * C.pumps, C.z), out)
				* CFrame.Angles(shiver, 0, shiver * 1.6)
		else
			seat = CFrame.lookAlong(
				Vector3.new(x, y - mine.tall * 0.4, z) - out * DEEP[mine.size + 1],
				out + Vector3.yAxis * 0.5
			)
		end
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
				if mine.size == 3 then
					self.gulp = 1
					self.ctx.Stage.Sound:Play(
						"creak",
						{ at = seat.Position, pitch = 0.6 + 0.1 * (beat - mine.loaded) }
					)
				end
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
		self.carry.body = CFrame.lookAlong(
			Vector3.new(x, y, z),
			if mine.size == 3
				then Vector3.new(mine.way.X, 0, mine.way.Z)
					+ Vector3.yAxis * 0.001 -- upright, still sitting: she has not understood it yet
				else mine.way
		)
	end
	self.Mount:Carry(self.carry)
	local pet = self.Mount:Body()
	self.carry.hero = pet and pet:Local("back") or self.carry.body
	self.tells:Step(dt, self.carry.body)
	if mine.phase == "flies" and mine.t >= mine.flight.seconds then
		self:_down()
	end
end

-- Somebody else has her now (a fight, a hand): the cannon lets go of her and of the picture.
function Shot:_lost()
	if self.mine then
		self.mine = nil
		self.film:Release(0.5)
		if self.sits then
			self.sits:Stop()
			self.sits = nil
		end
	end
end

function Shot:_down()
	local mine, flight = self.mine, self.mine.flight
	local at = Vector3.new(flight.bx, flight.by, flight.bz)
	local flat = mine.way * Vector3.new(1, 0, 1)
	self.carry.body = CFrame.lookAlong(at, if flat.Magnitude > 0.01 then flat else Vector3.zAxis)
	self.carry.speed = 26 -- she runs on
	self.mine = nil
	self.film:Release(if mine.size == 3 then 2.2 else 0.7)
	if self.sits then
		self.sits:Stop()
		self.sits = nil
	end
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
		self.away = nil
		return
	end
	self.kick = math.max(0, self.kick - dt * 1.6)
	self.gulp = math.max(0, self.gulp - dt * 3)
	if self.away and self:_away(dt, beat) then
		return
	end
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

-- The cannon flies: backwards, over and over, and down again on its place.
function Shot:_away(dt: number, beat: number): boolean
	local before = self.away
	self.away += dt
	local back, up, turned = Cannon.loop(self.away)
	local floor = self:_floor()
	local Stage = self.ctx.Stage
	if not back then
		self.away = nil
		self.kick, self.gulp = 0, 1
		local at = Vector3.new(C.x, floor, C.z)
		Stage.Sound:Play("thud", { at = at, pitch = 0.7 })
		Stage.Sound:Play("jump", { at = at, pitch = 0.6 })
		Stage.Fx:Burst("land", at, { size = 6 })
		Stage.Camera:Shake(0.4, at)
		return false
	end
	local out = Vector3.new(math.sin(C.turn), 0, math.cos(C.turn))
	local side = Vector3.new(out.Z, 0, -out.X)
	local middle = Vector3.new(C.x, floor + HALF, C.z)
	local yaw = Cannon.angle(beat) - C.turn
	if math.floor(before * 9) < math.floor(self.away * 9) then
		Stage.Fx:Burst("poof", middle - out * back + Vector3.new(0, up, 0), { size = 3 })
	end
	self.Land:Lay(
		self.row,
		CFrame.new(middle - out * back + Vector3.new(0, up, 0))
			* CFrame.Angles(0, yaw, 0)
			* CFrame.fromAxisAngle(side, -turned)
			* CFrame.new(-middle)
	)
	return true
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
