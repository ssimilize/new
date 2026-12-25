--[[
	Hot Big as one sees it: the ball that hops from head to head, how it makes large, its ears that fold back, the sneeze, the flight.
	The rules: shared/Games/Hot. A game module of Lawn: see there.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Hot = require(ReplicatedStorage.Systems.Plays.Games.Hot)
local Ball = require(script.Parent.Parent.Ball)

local Game = {}
Game.__index = Game

local SIGN = 9 -- how large it stands in the middle: a house
local HEAD = { 1.25, 2.1, 5, 13 } -- and on a head, by the size of the holder
local GOLD, HOTTER = Color3.fromRGB(255, 226, 92), Color3.fromRGB(255, 122, 66)
local FAR = { 0, 6, 22, 74 } -- studs further away, by the largest body near by

function Game.new(view: any): any
	return setmetatable(
		{ view = view, ctx = view.ctx, ball = Ball.new(view.ctx), LONG = Hot.LONG, scale = SIGN, size = 0 },
		Game
	)
end

local function headOf(body: any): CFrame
	-- on top of it, upright, looking where the body looks (a recipe looks to +z)
	return body.at * CFrame.new(0, body.tall * 0.97, 0) * CFrame.Angles(0, math.pi, 0)
end

function Game:Sign(dt: number, _now: number, row: any, at: CFrame, scale: number, landed: boolean)
	self.scale = SIGN
	if landed then
		self.ball:Squash(1)
	end
	self.ball:Step(dt, at, SIGN * scale, {
		sniff = if row.phase == "idle" then 4.5 else 1.8,
		near = self.view:Near(),
	})
end

function Game:Photo(dt: number, _now: number, _row: any, at: CFrame, high: number)
	self.scale += (high / 1.86 - self.scale) * math.min(dt * 8, 1)
	self.ball:Step(dt, at, self.scale, {})
end

function Game:Rest()
	self:_down()
	self.hold, self.fly, self.jump = nil, nil, nil
end

function Game:_now(row: any): any
	return row.now or {}
end

function Game:Points(key: string, now: number, row: any): number
	local hold = self:_now(row).hold
	local n = row.who[key].points
	if hold and hold.key == key then
		n += Hot.points(now - hold.since)
	end
	return n
end

-- how much stands on that head already
function Game:Over(key: string, _now: number, row: any): number
	local state = self:_now(row)
	return if state.hold and state.hold.key == key then self.scale * 2.7 else 0
end

function Game:Look(key: string, now: number, row: any): any
	local hold = self:_now(row).hold
	local size, mine = 0, false
	if hold then
		size = Hot.size(now - hold.since)
		mine = hold.key == key
	end
	local pace = Hot.pace(if mine then size else 0, mine)
	local holder = hold and not mine and self.view:Body(hold.key)
	local speed = Big.SIZES[(if mine then size else 0) + 1].speed
	return {
		far = FAR[size + 1] * (if mine then 1 else 0.6),
		share = if mine then 0.12 else 0.25,
		start = if holder and row.phase == "play" then { id = row.round, to = holder.at.Position } else nil,
		pace = math.clamp((1 - pace / speed) * 2, 0, 1), -- world.air: 1 is half as fast
	}
end

-- ─── What has just happened ──────────────────────────────────────────────────────────

function Game:_taken(row: any, hold: any)
	local view, Stage = self.view, self.ctx.Stage
	local body = view:Body(hold.key)
	if not body then
		return
	end
	local at = body.at.Position + Vector3.new(0, body.tall, 0)
	self.size = 0
	self.ball:Squash(0.8)
	Stage.Sound:Play("jump", { at = at })
	Stage.Sound:Play("pop", { at = at, pitch = 1.2 })
	Stage.Fx:Burst("smack", at, { size = 2.4 })
	Stage.Fx:Burst("stars", at, { size = 2.2, colour = GOLD })
	body.critter:Do("hop")
	body.critter:Mood(if body.mine then "excited" else "surprised" and "excited")
	if body.mine then
		Stage.Buzz("heavy")
		Stage.Camera:Kick({ fov = 6 })
	end
	local last = self.hold
	if last and last.key ~= hold.key and row.who[last.key] then
		local got = Hot.points(hold.since - last.since)
		if got > 0 then
			view:Pop("+" .. got, last.key, { colour = GOLD, size = 1.1, up = 4 })
			if last.key == view.my then
				Stage.Sound:Play("star", { pitch = 1.1 })
			end
		end
	end
end

function Game:_grown(body: any, size: number)
	local Stage = self.ctx.Stage
	local at = body.at.Position
	Stage.Sound:Play("grow", { at = at, pitch = 1.35 - size * 0.25 })
	Stage.Fx:Burst("impact", at, { size = 2 + size * 3 })
	Stage.Fx:Burst("dust", at, { size = 2 + size * 3 })
	Stage.Camera:Shake(0.12 + size * 0.14, at)
	self.ball:Squash(0.5)
	if body.mine then
		Stage.Buzz("medium")
	end
end

function Game:_ears(body: any, key: string)
	local Stage = self.ctx.Stage
	Stage.Sound:Play("breath", { at = body.at.Position, pitch = 0.9 })
	Stage.Sound:Play("alarm", { at = body.at.Position, pitch = 1.4, volume = 0.5 })
	self.view:Pop(self.ctx.UI.Say("Aah... aaah..."), key, { colour = HOTTER, size = 1.3, life = 1.3, up = 7 })
	if body.mine then
		body.critter:Mood("scared")
		Stage.Buzz("medium")
	end
end

function Game:_sneeze(row: any, fly: any)
	local view, Stage = self.view, self.ctx.Stage
	local at = Vector3.new(fly.x, fly.y + 2, fly.z)
	local size = 5 + fly.size * 4
	Stage.Sound:Play("sneeze", { at = at, pitch = 1.1 - fly.size * 0.12, volume = 1.3 })
	Stage.Sound:Play("launch", { at = at, pitch = 1.2 - fly.size * 0.1 })
	Stage.Fx:Burst("poof", at, { size = size })
	Stage.Fx:Burst("skyburst", at, { size = size * 0.7, colour = GOLD })
	Stage.Fx:Burst("wave", at, { size = size, ground = view.at.y })
	Stage.Camera:Shake(0.45 + fly.size * 0.1, at)
	if view:Near() then
		Stage.Fx:Pop(
			self.ctx.UI.Say("ACHOO!"),
			at + Vector3.new(0, 6 + fly.size * 3, 0),
			{ colour = HOTTER, size = 2.1, life = 1.3 }
		)
	end
	if fly.lost > 0 then
		view:Pop(
			"-" .. fly.lost,
			fly.key,
			{ colour = Color3.fromRGB(255, 120, 140), size = 1, up = 9, life = 1.6 }
		)
	end
	for _, one in view.cast.all do
		one.critter:LookAt(function()
			local body = view:Body(fly.key)
			return body and body.at.Position or at
		end)
	end
	local who = row.who[fly.key]
	if who and fly.key == view.my then
		self:_up(fly)
	end
end

-- ─── My flight ───────────────────────────────────────────────────────────────────────

function Game:_up(fly: any)
	local view, Stage = self.view, self.ctx.Stage
	if not view.Mount:Take("plays", function()
		self.flight = nil
		view.eye:Film(nil)
	end) then
		return
	end
	self.flight = { fly = fly, whoosh = false }
	Stage.Buzz("heavy")
	local way = Vector3.new(fly.tx - fly.x, 0, fly.tz - fly.z).Unit
	local side = Vector3.new(way.Z, 0, -way.X)
	view.eye:Film(function()
		local flight = self.flight
		local body = flight and flight.at or view.base
		local t = flight and flight.t or 1
		-- from behind her when she goes up, round her at the top, where one sees her face and all the others far below
		local a = math.rad(200 - 170 * math.clamp((t - 0.05) / 0.8, 0, 1))
		local out = way * math.cos(a) + side * math.sin(a)
		local up = 2 + 7 * math.sin(math.pi * t)
		local from = body.Position + out * (13 + 5 * math.sin(math.pi * t)) + Vector3.new(0, up, 0)
		return Stage.Camera.look(from, body.Position + Vector3.new(0, 0.6 - 2 * math.sin(math.pi * t), 0)),
			66,
			body.Position
	end)
end

function Game:_pose(fly: any, now: number): (CFrame, number)
	local x, y, z, t, turns = Hot.flight(fly, now)
	local yaw = math.atan2(-(fly.tx - fly.x), -(fly.tz - fly.z))
	-- two somersaults, quick at the ends and lazy at the top; feet first at the end, bottom first really
	local spin = turns * 2 * math.pi
	local middle = CFrame.new(x, y + 1, z)
		* CFrame.Angles(0, yaw, 0)
		* CFrame.Angles(-spin, 0, 0.25 * math.sin(t * 9))
	return middle * CFrame.new(0, -1, 0), t
end

function Game:_flights(now: number, row: any)
	local fly = self:_now(row).fly
	local view, Stage = self.view, self.ctx.Stage
	local flight = self.flight
	if flight then
		local at, t = self:_pose(flight.fly, now)
		flight.at, flight.t = at, t
		local body = view.Mount:Body()
		view.Mount:Carry({
			body = at,
			hero = if body then at * body:Local("back") else at,
			pose = "ride",
			studs = Big.SIZES[1].studs,
			speed = 8,
		})
		if t > 0.42 and not flight.whoosh then
			flight.whoosh = true
			Stage.Sound:Play("giggle", { at = at.Position })
			if body then
				body:Mood("happy")
			end
		end
		if t >= 1 then
			self:_down()
		end
	end
	if fly and now < fly.till and not row.who[fly.key].user then
		view.cast:Hold(fly.key, (self:_pose(fly, now)))
		self.held = fly.key
	elseif self.held then
		view.cast:Hold(self.held, nil)
		self.held = nil
	end
	if fly and now >= fly.till and self.fell ~= fly.at then
		self.fell = fly.at
		self:_landed(fly, row)
	end
end

function Game:_down()
	local flight = self.flight
	if not flight then
		return
	end
	self.flight = nil
	local view, fly = self.view, flight.fly
	view.eye:Film(nil)
	view.Mount:Give("plays")
	-- off the cushion again, onto the grass
	local way = Vector3.new(view.at.x - fly.tx, 0, view.at.z - fly.tz).Unit
	view.Mount:Fling(46, way.X * 22, way.Z * 22)
end

function Game:_landed(fly: any, _row: any)
	local view, Stage = self.view, self.ctx.Stage
	local at = Vector3.new(fly.tx, fly.ty, fly.tz)
	view:Cushion(fly.cushion, 5)
	Stage.Sound:Play("bounce", { at = at, pitch = 0.8 })
	Stage.Sound:Play("poof", { at = at })
	Stage.Fx:Burst("feathers", at, { size = 4 })
	Stage.Fx:Burst("dizzy", at + Vector3.new(0, 2, 0), { size = 2 })
	if fly.key == view.my then
		Stage.Camera:Shake(0.25, at)
		Stage.Buzz("medium")
	end
	for key, one in view.cast.all do -- everybody laughs, and so does whoever flew
		one.critter:LookAt(nil)
		if key ~= fly.key and not one.held then
			one.critter:Do("cheer")
		end
	end
	Stage.Sound:Play("giggle", { at = view.base.Position, volume = 0.8 })
end

-- ─── Every frame of a round ──────────────────────────────────────────────────────────

function Game:Step(dt: number, now: number, row: any)
	local view, state = self.view, self:_now(row)
	local hold, fly = state.hold, state.fly
	if fly and (not self.fly or self.fly ~= fly.at) then
		self.fly = fly.at
		if now - fly.at < 1.5 then
			self:_sneeze(row, fly)
		else
			self.fell = fly.at
		end
	end
	if hold and (not self.hold or self.hold.key ~= hold.key or self.hold.since ~= hold.since) then
		self:_taken(row, hold)
		self.hold = { key = hold.key, since = hold.since }
		self.warned = nil
	elseif not hold and self.hold then
		self.hold = nil
	end
	self:_flights(now, row)
	-- how large everybody is: the folk here, the players by themselves
	for key in view.cast.all do
		local size = if hold and hold.key == key then Hot.size(now - hold.since) else 0
		view.cast:Size(key, Big.SIZES[size + 1].studs)
	end
	local body = hold and view:Body(hold.key)
	if body then
		local held = now - hold.since
		local size = Hot.size(held)
		if size > self.size then
			self:_grown(body, size)
		end
		self.size = size
		if hold.sneeze and not self.warned then
			self.warned = true
			self:_ears(body, hold.key)
		end
		self.scale += (HEAD[size + 1] - self.scale) * math.min(dt * 9, 1)
		local old = now - (state.born or now)
		self.ball:Step(dt, headOf(body), self.scale, {
			ah = if hold.sneeze then 1 else 0,
			sniff = math.clamp(3.2 - old * 0.17, 0.7, 3.2), -- more and more often, and one gets nervous
			near = view:Near(),
		})
		local second = math.floor(held)
		if second ~= self.second and second > 0 then
			self.second = second
			local rate = Hot.RATE[Hot.size(second - 1) + 1]
			view:Pop(
				"+" .. rate,
				hold.key,
				{ colour = GOLD, size = 0.55 + rate * 0.06, life = 0.7, up = self.scale * 2.2 + 2 }
			)
			if body.mine then
				self.ctx.Stage.Sound:Play("coin", { pitch = 0.9 + math.min(second, 14) * 0.05, volume = 0.6 })
			end
		end
	elseif state.jump then
		local to = view:Body(state.jump.to)
		local tx, ty, tz = view.at.x, view.at.y, view.at.z
		if to then
			local p = headOf(to).Position
			tx, ty, tz = p.X, p.Y, p.Z
		end
		local x, y, z, t = Hot.jump(state.jump, now, tx, ty, tz)
		self.scale += (HEAD[1] * (1 + 2.2 * math.sin(math.pi * t)) - self.scale) * math.min(dt * 7, 1)
		self.ball:Step(dt, CFrame.new(x, y, z) * CFrame.Angles(0, now * 9 % (2 * math.pi), 0), self.scale, {})
	elseif state.fly then
		self.ball:Hide()
	end
end

function Game:Clear()
	self:_down()
	self.ball:Destroy()
end

return Game
