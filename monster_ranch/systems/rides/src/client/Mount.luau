--[[
	Mount: a pet with somebody on her head, one's own or a friend's. She carries carefully (the head's bobbing is taken
	out for the rider), ducks under washing, wades, looks up when nothing happens, sleeps with the rider on top.

		local mount = Mount.new(world, { line, kg, coat, body = critter?, at = CFrame? })
		mount:Go(to, speed)     on her way there; asked again and again while it changes      mount:Stand()
		mount:Seat(place, count) -> CFrame     where rider 1 or 2 sits: the bottom, looking ahead
		mount:Do("hop" | "nap" | "wake" | "spray", way?)       way: a hop forwards, in the world
		mount:Step(dt)          mount:Destroy()
		mount.Body  mount.Lean  how far the riders lie back, 0 to 1      mount.Wet  she stands in water
]]

local replicated = game:GetService("ReplicatedStorage")
local Sky = require(replicated.Content.Sky)
local shared = replicated.Systems.Rides
local Config = require(shared.Config)
local Spots = require(shared.Spots)

local Mount = {}
Mount.__index = Mount

local STEER = 0.12 -- seconds between two words to her legs
local UP = Vector3.yAxis
local WATER = Color3.fromRGB(110, 200, 255)

local function soft(dt: number, rate: number): number
	return 1 - math.exp(-dt * rate)
end

function Mount.new(world: any, options: any)
	local ctx = world.ctx
	local body = options.body
	local own = body ~= nil
	if not body then
		body = ctx.Critters.New({
			line = options.line,
			kg = options.kg,
			coat = options.coat or nil,
			parent = world.folder,
		})
		body:Place(options.at)
	end
	body.still = true
	return setmetatable({
		world = world,
		Body = body,
		own = own,
		Lean = 0,
		Wet = false,
		lean = 0,
		steerIn = 0,
		rel = nil :: Vector3?,
		idle = 0,
		looks = false,
		asleep = false,
		splashIn = 0,
		sprayIn = 1.2,
		zzz = 0,
	}, Mount)
end

function Mount:Go(to: Vector3, speed: number)
	local body = self.Body
	self.idle = 0
	if self.asleep then
		self:Do("wake")
	end
	if self.looks then
		self.looks = false
		body:LookAt(nil)
		body:Mood("happy")
	end
	if self.steerIn > 0 or body:Doing() == "jump" then
		return
	end
	self.steerIn = STEER
	body:WalkTo(to, { speed = if self.Wet then speed * 0.55 else speed })
	self.goes = true
end

function Mount:Stand()
	if self.goes then
		self.goes = false
		if self.Body:Doing() ~= "jump" then
			self.Body:Stop()
		end
	end
end

function Mount:Seat(place: number, count: number): CFrame
	local body = self.Body
	local rel = self.rel or body.place:PointToObjectSpace((body.place * body:Local("head")).Position)
	local side = if count > 1 then (if place == 1 then 1.15 else -1.15) else 0
	return body.place * CFrame.new(rel + Vector3.new(side, -0.03 * body.height, 0))
end

-- ─── What she does ──────────────────────────────────────────────────────────────────

-- Everybody small around is lifted off the ground.
local function ripple(self: any, force: number)
	local world, body = self.world, self.Body
	local ctx = world.ctx
	local at = body.place.Position
	for _, other in ctx.Critters.List() do
		if other ~= body and not other.gone and not other:Doing() and other.height < body.height then
			local far = (other.place.Position - at).Magnitude
			if far < 3 * body.height + 10 then
				task.delay(far / 90, function()
					if not other.gone and not other:Doing() then
						other:Do("jump", {
							to = other.place.Position,
							height = force * (1 - far / (3 * body.height + 14)) * 5,
							seconds = 0.55,
							crouch = 0.05,
						})
					end
				end)
			end
		end
	end
end

function Mount:Do(kind: string, way: Vector3?)
	local body, ctx = self.Body, self.world.ctx
	local Stage = ctx.Stage
	self.idle = 0
	if kind == "hop" then
		if body:Doing() == "jump" then
			return
		end
		self.asleep, self.goes = false, false
		local tall = body.height
		local to = Spots.free(body.place.Position + (way or Vector3.zero) * tall * 0.9, Config.REACH)
		body:Do("jump", {
			to = to,
			height = 0.55 * tall,
			seconds = 0.6 + 0.13 * math.sqrt(tall),
			crouch = 0.2,
		}):Then(function(handle)
			if handle.Cut or body.gone then
				return
			end
			local at = body.place.Position
			Stage.Moment(
				if tall < 12 then "land.light" elseif tall < 22 then "land.heavy" else "land.giant",
				at,
				{ size = math.clamp(tall / 12, 0.5, 2) }
			)
			if self.Wet then
				Stage.Fx:Burst("splash", at + UP, { colour = WATER, size = tall / 5 })
				Stage.Sound:Play("splash", { at = at })
			end
			ripple(self, math.clamp(tall / 12, 0.5, 1.6))
		end)
	elseif kind == "nap" then
		self.asleep, self.goes, self.zzz = true, false, 0.8
		body:LookAt(nil)
		body:Stop()
		body:Do("sleep")
		Stage.Sound:Play("yawn", { at = body.place.Position, pitch = math.clamp(8 / body.height, 0.5, 1.2) })
	elseif kind == "wake" then
		if self.asleep then
			self.asleep = false
			body:Stop()
			body:Mood("happy")
			Stage.Sound:Play("surprised", { at = body.place.Position, volume = 0.5 })
		end
	elseif kind == "spray" then
		-- A mouthful of pond, straight up; what goes up comes down on the rider.
		body:Do("sneeze")
		local mouth = body:Anchor("mouth")
		for index = 0, 2 do
			task.delay(0.35 + index * 0.16, function()
				if not body.gone then
					local up = mouth.WorldPosition + UP * body.height * (0.35 + 0.4 * index)
					Stage.Fx:Burst("splash", up, { colour = WATER, size = body.height / 5, count = 1.4 })
				end
			end)
		end
		task.delay(1, function()
			if not body.gone then
				local top = self:Seat(1, 1).Position + UP * 3
				Stage.Fx:Burst("bubbles", top, { size = body.height / 6 })
				Stage.Fx:Burst("splash", top, { colour = WATER, size = 1.6 })
				Stage.Sound:Play("giggle", { at = top, volume = 0.6 })
			end
		end)
		Stage.Sound:Play("splash", { at = body.place.Position })
	end
end

-- Under the washing: she makes herself small, whoever sits on top lies back.
function Mount:Duck(on: boolean)
	self.lean = if on then 1 else 0
end

local function water(self: any, dt: number)
	local body, Stage = self.Body, self.world.ctx.Stage
	local at = body.place.Position
	local pond = Sky.plot(Spots.slot(at)) * Spots.POND
	local far = Vector3.new(at.X - pond.X, 0, at.Z - pond.Z).Magnitude
	local wet = far < Spots.POND_RADIUS + 0.12 * body.height and at.Y < 1.5
	if wet ~= self.Wet then
		self.Wet = wet
		self.sprayIn = 1.2
		if wet then
			Stage.Fx:Burst("splash", at + UP, { colour = WATER, size = body.height / 4 })
			Stage.Sound:Play("splash", { at = at })
		elseif self.goes == false and body:Doing() == nil then
			body:Do("shake")
		end
	end
	if not wet then
		return
	end
	if self.goes then
		self.splashIn -= dt
		if self.splashIn <= 0 then
			self.splashIn = 0.34
			local side = body.place.RightVector * body.height * 0.2 * (if self.left then 1 else -1)
			self.left = not self.left
			Stage.Fx:Burst("splash", at + side + UP * 0.6, { colour = WATER, size = body.height / 8 })
			Stage.Sound:Play("splash", { at = at, volume = 0.35, pitch = 1.25 })
		end
	elseif self.own and not self.asleep then
		self.sprayIn -= dt
		if self.sprayIn <= 0 and body:Doing() == nil then
			self.sprayIn = 5
			self.world.trick("spray")
		end
	end
end

function Mount:Step(dt: number)
	local body = self.Body
	if body.gone then
		return
	end
	self.steerIn = math.max(0, self.steerIn - dt)
	local now = body.place:PointToObjectSpace((body.place * body:Local("head")).Position)
	self.rel = if self.rel then self.rel:Lerp(now, soft(dt, if body:Doing() then 20 else 7)) else now
	self.Lean += (self.lean - self.Lean) * soft(dt, 9)
	if self.lean > 0 then
		body:Squash(2.4 * dt)
	end
	water(self, dt)
	if self.goes or body:Doing() == "jump" then
		return
	end
	self.idle += dt
	if self.asleep then
		self.zzz -= dt
		if self.zzz <= 0 then
			self.zzz = 1.7
			self.world.ctx.Stage.Fx:Burst("zzz", body:Anchor("head"), { size = body.height / 6 })
		end
	elseif self.idle > Config.IDLE and not self.looks then
		self.looks = true
		body:Mood("happy")
		body:LookAt(function()
			return (body.place * CFrame.new(0, body.height * 2.4, -body.height * 0.9)).Position
		end)
		self.world.ctx.Stage.Fx:Burst(
			"hearts",
			body:Anchor("head"),
			{ size = math.max(0.6, body.height / 9), count = 3 }
		)
		self.world.ctx.Stage.Sound:Play("purr", { at = body.place.Position })
	end
end

function Mount:Destroy()
	if not self.own then
		local at = self.Body.place.Position + UP * self.Body.height * 0.4
		self.world.ctx.Stage.Fx:Burst("dust", at, { size = self.Body.height / 5 })
		self.Body:Destroy()
	end
end

return Mount
