--[[
	Invite: one of the large things calls her, once (shared/Calls has the rows). Nothing to read, nothing to press, and she can go on with what she does.

	  local invite = Invite.new(ctx, { id, x?, z? }, height)      x, z = where it is; height(x, z) -> the ground there
	  invite:Step(dt) -> boolean                                  false: it is over
	  invite:Destroy()

	A letter: waits until its pieces are here, flies up in a bow, hangs before her eye, opens, shows what is in it, and flies ahead to where that is.
	A light: a spark runs from her to where it is, there it rises over the horizon, or over the crest of the hill between, and it goes when she has looked at it for LOOKS seconds.
	Both are drawn near the eye and as much smaller, like the caps (Rules.CLOSE), so nothing hides them from somebody who is a hill.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Calls = require(ReplicatedStorage.Systems.Caps.Calls)
local Rules = require(ReplicatedStorage.Systems.Caps.Rules)
local Wide = require(script.Parent.Wide)

local PATIENT = 6 -- seconds it waits for its pieces; then it comes with what there is
local COMES, OPENS, STAYS, GOES = 2.2, 0.7, 4.6, 1.5 -- a letter, seconds
local RUNS, RISES, LOOKS, SINKS = 1.5, 1.4, 4.5, 1.1 -- a light
local WAITS = 45 -- seconds a light stands there at most when she never looks
local NEAR = 15 -- studs from the eye to a letter
local LETTER, LIGHT = 0.3, 0.3 -- so much of the height of the screen it fills
local V3, UP = Vector3.new, Vector3.yAxis
local STEEP = 0.25 -- studs up for each stud there: over a steeper hill it would leave her screen, so it stays in front of it
local STRIDE, AGAIN = 16, 0.3 -- studs and seconds between two looks at the hills
local WIDE = 4 -- a row of shared/Calls is about so wide

local Invite = {}
Invite.__index = Invite

local function part(name: string, parent: Instance): any
	local it = Instance.new("Part")
	it.Name, it.Size, it.Transparency = name, V3(0.2, 0.2, 0.2), 1
	it.Anchored, it.CanCollide, it.CanQuery, it.CanTouch, it.CastShadow = true, false, false, false, false
	it.Parent = parent
	return it
end

local function hex(colour: number): Color3
	return Color3.fromHex(string.format("%06X", colour))
end

function Invite.new(ctx: any, call: any, height: (number, number) -> number): any
	local row = Calls.of(call.id)
	local folder = Instance.new("Folder")
	folder.Name = "Invite"
	folder.Parent = workspace
	local self = setmetatable({
		ctx = ctx,
		row = row,
		height = height,
		folder = folder,
		things = {}, -- { thing, show, x, y, z }
		wrap = nil,
		time = 0,
		waits = 0,
		phase = "waits",
		since = 0,
		looked = 0,
	}, Invite) :: any
	local eye = workspace.CurrentCamera.CFrame
	if call.x then
		self.goal = V3(call.x, height(call.x, call.z), call.z)
	else -- nobody can say where: straight ahead
		self.goal = eye.Position + eye.LookVector * V3(1, 0, 1) * 400
	end
	return self
end

function Invite:_make()
	local Folk = self.ctx:Get("Folk")
	local function thing(name: string, colour: number?): any
		local one = Folk:Thing(name, self.folder, { colour = if colour then hex(colour) else nil })
		one:Show(false)
		return one
	end
	if self.row.wrap then
		self.wrap = thing(self.row.wrap)
	end
	for _, show in self.row.shows do
		table.insert(self.things, { thing = thing(show.name, show.colour), show = show, x = 0, y = 0, z = 0 })
		local main = #self.things
		for _, more in show.with or {} do
			local own = if type(more) == "table" then more else { more, 0, 0, 0 }
			table.insert(self.things, {
				thing = thing(own[1]),
				show = show,
				x = own[2],
				y = own[3],
				z = own[4],
				tilt = CFrame.Angles(own[5] or 0, own[6] or 0, own[7] or 0),
				of = main,
			})
		end
	end
	self.glow = part("Glow", self.folder)
	local Fx = self.ctx.Stage.Fx
	self.trail = Fx:Trail(self.glow, { width = 0.5, life = 0.8, colour = hex(self.row.colour) })
	self.sparks = Fx:Loop("comet", self.glow, { size = 0.5, colour = hex(self.row.colour) })
end

local MOVES: { [string]: (number, number) -> CFrame } = {
	sway = function(t)
		return CFrame.Angles(0.06 * math.sin(t * 1.3), 0.3 * math.sin(t * 0.9), 0.1 * math.sin(t * 1.7))
	end,
	swing = function(t)
		return CFrame.new(0, 1.6, 0)
			* CFrame.Angles(0.05 * math.sin(t * 1.9), 0.2 * math.sin(t * 0.8), 0.2 * math.sin(t * 2.4))
			* CFrame.new(0, -1.6, 0)
	end,
	nod = function(t)
		return CFrame.new(0, 0.12 * math.abs(math.sin(t * 3)), 0)
			* CFrame.Angles(0.12 * math.sin(t * 3), 0, 0.08 * math.sin(t * 1.5))
	end,
	spin = function(t)
		return CFrame.Angles(0, t * 1.6, 0)
	end,
	shiver = function(t)
		local much = 0.4 + 0.6 * math.max(0, math.sin(t * 2.2)) -- in fits
		return CFrame.new(0.06 * much * math.sin(t * 43), 0, 0)
			* CFrame.Angles(0, 0, 0.09 * much * math.sin(t * 31))
	end,
	bob = function(t)
		return CFrame.new(0, 0.14 * math.sin(t * 1.8), 0) * CFrame.Angles(0, 0, 0.04 * math.sin(t * 1.1))
	end,
	-- Away from her first; then she has noticed.
	looks = function(t, since)
		local round = Ease.outCubic(math.clamp((since - 0.9) / 0.9, 0, 1))
		return CFrame.Angles(0.05 * math.sin(t * 1.4), -1.15 * (1 - round), 0.1 * round * math.sin(t * 1.6))
	end,
}

-- All of it at a frame whose front is +z; `much` = studs for one unit of its row.
function Invite:_show(frame: CFrame, much: number, squash: Vector3?)
	for n, one in self.things do
		local main = self.things[one.of or n]
		if not main.wide or main.rows ~= main.thing.rows then -- its real form is here now
			main.wide, main.middle = Wide.of(main.thing)
			main.rows = main.thing.rows
		end
		local show = one.show
		local move = MOVES[show.move or "sway"](self.time + (one.of or n) * 1.7, self.since)
		local scale = show.wide / main.wide * much
		local at = frame
			* CFrame.new(V3(show.x or 0, show.y or 0, show.z or 0) * much)
			* CFrame.Angles(0, math.rad(show.turn or 0), 0)
			* CFrame.new(move.Position * much)
			* move.Rotation
			* CFrame.new((V3(one.x, one.y, one.z) - main.middle) * scale)
			* (one.tilt or CFrame.identity)
		one.thing:Show(much > 0.001)
		one.thing:At(at, math.max(scale, 0.0001), squash)
	end
end

function Invite:_to(phase: string)
	self.phase, self.since = phase, 0
end

function Invite:_quiet()
	if self.trail then
		self.trail:Stop()
		self.sparks:Stop()
		self.trail, self.sparks = nil, nil
	end
end

local function flat(v: Vector3): Vector3
	local one = V3(v.X, 0, v.Z)
	return if one.Magnitude > 0.01 then one.Unit else -Vector3.zAxis
end

-- Before her eye, a little aside to where it is.
function Invite:_letter(eye: CFrame, lens: number): boolean
	local Stage, t = self.ctx.Stage, self.since
	local much = 2 * NEAR * math.tan(math.rad(lens) / 2) * LETTER / WIDE
	local ahead = eye.LookVector
	local there = flat(self.goal - eye.Position)
	local side = if eye.RightVector:Dot(there) >= 0 then 1 else -1
	local spot = eye.Position + ahead * NEAR + eye.UpVector * much * 1.7 + eye.RightVector * side * much * 3.2
	self.spot = if self.spot then self.spot:Lerp(spot, self.ease) else spot
	spot = self.spot
	local face = CFrame.lookAlong(spot, -flat(eye.Position - spot)) -- its back to where she looks, its front (+z) to her
	local from = eye.Position + there * 120 + UP * 40
	if self.phase == "comes" then
		local share = Ease.outCubic(math.min(1, t / COMES))
		local at = from:Lerp(spot, share) + UP * math.sin(share * math.pi) * 10
		local size = much * (0.5 + 0.5 * share)
		local frame = CFrame.new(at)
			* face.Rotation
			* CFrame.Angles(0, (1 - share) * 6, 0.35 * math.sin(self.time * 7) * (1 - share * 0.6))
		if self.wrap then
			if not self.wrapWide or self.wrapRows ~= self.wrap.rows then
				self.wrapWide, self.wrapMiddle = Wide.of(self.wrap)
				self.wrapRows = self.wrap.rows
			end
			local flap = 1 + 0.12 * math.sin(self.time * 11)
			local scale = 2.8 / self.wrapWide * size
			self.wrap:Show(true)
			self.wrap:At(frame * CFrame.new(-self.wrapMiddle * scale), scale, V3(flap, 2 - flap, 1))
		else
			self:_show(frame, size)
		end
		self.glow.CFrame = CFrame.new(at)
		if t >= COMES then
			self:_quiet()
			self:_to("opens")
			if self.wrap then
				self.wrap:Show(false)
			end
			Stage.Fx:Burst(self.row.fx, spot, { size = much * 0.5, colour = hex(self.row.colour) })
			Stage.Sound:Play(self.row.opens, { at = spot, volume = 0.8 })
		end
	elseif self.phase == "opens" then
		local share = math.min(1, t / OPENS)
		self:_show(
			face,
			much * (if self.wrap then Ease.outBack(share) else 1 + 0.18 * math.sin(share * math.pi))
		)
		if t >= OPENS then
			self:_to("stays")
		end
	elseif self.phase == "stays" then
		self:_show(face, much)
		if t >= STAYS then
			self:_to("goes")
			local Fx = Stage.Fx
			self.glow.CFrame = CFrame.new(spot)
			self.trail = Fx:Trail(self.glow, { width = 0.5, life = 1.1, colour = hex(self.row.colour) })
			self.sparks = Fx:Loop("comet", self.glow, { size = 0.5, colour = hex(self.row.colour) })
			Stage.Sound:Play("whoosh", { at = spot, pitch = 1.2, volume = 0.6 })
		end
	else -- ahead to where it is
		local share = math.min(1, t / GOES)
		local fast = share * share
		local at = spot:Lerp(eye.Position + there * 260 + UP * 50, fast) + UP * math.sin(share * math.pi) * 8
		self:_show(CFrame.new(at) * face.Rotation * CFrame.Angles(0, share * 7, 0), much * (1 - 0.6 * share))
		self.glow.CFrame = CFrame.new(at)
		return share < 1
	end
	return true
end

-- What the hills between leave free: how far away it may stand, and how steeply she looks up to the highest crest before that.
function Invite:_free(eye: Vector3, there: Vector3, far: number): (number, number)
	local crest = 0
	for d = STRIDE, far, STRIDE do
		local slope = (self.height(eye.X + there.X * d, eye.Z + there.Z * d) - eye.Y) / d
		if slope > STEEP then
			return math.max(d - STRIDE, STRIDE), crest
		end
		crest = math.max(crest, slope)
	end
	return far, crest
end

function Invite:_light(eye: CFrame, lens: number, dt: number): boolean
	local Stage, t = self.ctx.Stage, self.since
	local way = self.goal - eye.Position
	local there = flat(way)
	local far = math.clamp((way * V3(1, 0, 1)).Magnitude, 70, Rules.CLOSE)
	if self.time >= (self.asks or 0) then
		self.asks = self.time + AGAIN
		self.free, self.crest = self:_free(eye.Position, there, far)
		self.drawn, self.up = self.drawn or self.free, self.up or self.crest
	end
	self.drawn += (self.free - self.drawn) * self.ease
	self.up += (self.crest - self.up) * self.ease
	far = self.drawn
	local much = 2 * far * math.tan(math.rad(lens) / 2) * LIGHT / WIDE
	local high = eye.Position + there * far + UP * (far * math.max(0.08, self.up + 0.03) + much * 1.9)
	local low = high - UP * much * 5.5
	local face = CFrame.lookAlong(high, there)
	if self.phase == "comes" then
		-- The spark begins where she looks, so that her eye goes along.
		local share = Ease.inOutSine(math.min(1, t / RUNS))
		local from = eye.Position + eye.LookVector * 16
		local at = from:Lerp(high, share * share)
		self.glow.CFrame = CFrame.new(at + UP * math.sin(share * math.pi) * far * 0.06)
		if t >= RUNS then
			self:_quiet()
			self:_to("rises")
			Stage.Fx:Burst(self.row.fx, high, { size = much, colour = hex(self.row.colour) })
			Stage.Sound:Play(self.row.opens, { at = eye.Position + there * 30, volume = 0.8 })
		end
	elseif self.phase == "rises" then
		local share = Ease.outBack(math.min(1, t / RISES))
		self:_show(CFrame.new(low:Lerp(high, share)) * face.Rotation, much)
		if t >= RISES + 1 then
			self.phase = "stays" -- `since` goes on: her head is still turning
		end
	elseif self.phase == "stays" then
		self:_show(face, much)
		if eye.LookVector:Dot((high - eye.Position).Unit) > 0.8 then
			self.looked += dt
		end
		if self.looked >= LOOKS or t >= WAITS then
			self:_to("goes")
		end
	else
		local share = math.min(1, t / SINKS)
		self:_show(CFrame.new(high:Lerp(low, share * share)) * face.Rotation, much)
		return share < 1
	end
	return true
end

function Invite:Step(dt: number): boolean
	local camera = workspace.CurrentCamera
	local eye, lens = camera.CFrame, camera.FieldOfView
	self.time += dt
	self.since += dt
	self.ease = 1 - math.exp(-dt * 9)
	if self.phase == "waits" then
		if eye.Position.Y < -100 then
			return true -- in a dream or under the ground: it comes when she is back
		end
		self.waits += dt
		if self.waits < PATIENT and not self.ctx.World.Kit:Expect(Calls.names(self.row)) then
			return true
		end
		self:_make()
		self:_to("comes")
		self.ctx.Stage.Sound:Play(
			self.row.sound,
			{ at = eye.Position + flat(self.goal - eye.Position) * 40, volume = 0.8 }
		)
	end
	if self.row.way == "letter" then
		return self:_letter(eye, lens)
	end
	return self:_light(eye, lens, dt)
end

function Invite:Destroy()
	self:_quiet()
	for _, one in self.things do
		one.thing:Destroy()
	end
	table.clear(self.things)
	if self.wrap then
		self.wrap:Destroy()
		self.wrap = nil
	end
	self.folder:Destroy()
end

return Invite
