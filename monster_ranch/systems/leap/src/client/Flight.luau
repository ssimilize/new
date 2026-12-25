--!native
--[[
	Flight: one leap from the tap to the first step in the other land. It knows nothing of the server, so that a scene can film it.

		local leap = Flight.new(world, board, options)
			world    = { stage, kit, parent?, ground = { Height }, steer = fn() -> -1..1, host }
			options  = { studs = her height, speed = her run, size, plan = fn(off) -> Rules.Flight, thrown = fn(flight, off), 
		             soon = fn(flight, stars), done = fn(flight, stars) }      soon: half a second before the ground
		leap:Tap()               before the throw: now! In the air: a trick
		leap:Goal(flight)        the server's word: from now on she flies there
		leap:Step(dt) -> boolean        false = over
		leap:Stop()
		leap.phase "jump" | "air" | "over"      leap.stars, leap.tricks      leap.at

	host moves the two bodies, whoever draws them:
		host:Player(cframe, pose, share)     feet of the player           host:Pet(cframe, studs, speed?)     her feet; speed: her legs run
		host:Seat() -> cframe | nil          where one sits on her, seen from her feet
		host:Act(name, options)              she does something (Critter:Do)

	What one sees: she runs up and jumps on the far end as large as she is, a ring closes round the board, one is thrown; she becomes a kitten,
	catches up and holds on to one's back; stars in lines; before the ground she pops under one again, and both run on.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Rules = require(ReplicatedStorage.Systems.Leap.Rules)

local V = Vector3.new
local sin, cos, min, max, clamp, pi = math.sin, math.cos, math.min, math.max, math.clamp, math.pi
local UP = Vector3.yAxis
local AWAY = CFrame.new(0, -5000, 0)
local ICE, SKY, ROSE =
	Color3.fromRGB(225, 250, 255), Color3.fromRGB(80, 200, 255), Color3.fromRGB(255, 120, 200)
local STARS = { Color3.fromRGB(185, 130, 255), Color3.fromRGB(130, 255, 190), ROSE } -- on a blue sky and on snow

local Flight = {}
Flight.__index = Flight

local SHOWN, REACH = 26, 5.5 -- stars out at once; how near one has to pass
local TRICK = 0.62
local TRICKS = { "roll", "loop", "spin", "star" }
local UNDER = 0.9 -- seconds before the ground in which she is under one again

function Flight.new(world: any, board: any, options: any): any
	local studs = options.studs
	board:Size(studs)
	local self = setmetatable({
		world = world,
		board = board,
		options = options,
		phase = "jump",
		t = 0,
		jump = 1.05 + 0.2 * options.size, -- from the tap until she lands on the board
		off = nil,
		stars = 0,
		tricks = 0,
		aside = 0,
		speed = 0,
		trick = 0,
		turn = 0,
		bank = 0,
		_shown = {},
		at = board:Low().Position,
	}, Flight)
	local ring = Instance.new("Folder")
	ring.Name = "Leap"
	ring.Parent = world.parent or Workspace
	self.folder = ring
	self.ring = {}
	for i = 1, 14 do
		self.ring[i] = self:_bit(ICE)
	end
	local top = board:HighAt(0)
	self.top = top
	world.host:Pet(
		board.base * CFrame.new(-board.half - studs * 1.4 - 8, 0, 0) * CFrame.Angles(0, -pi / 2, 0),
		studs
	)
	world.host:Act("jump", { seconds = self.jump, to = top, height = studs * 0.7 + 9, crouch = 0.3 })
	world.stage.Sound:Play("whoosh", { at = top, volume = 0.6 })
	local stage = world.stage
	self.shot = stage.Camera:Take({
		name = "Leap",
		priority = 25,
		blend = 0.25,
		step = function()
			return self:_film()
		end,
		subject = function() -- who comes down on the far end; then she in the air, and at the end the large one under her
			local who = if world.host.Who then world.host:Who() else nil
			if self.phase == "jump" then
				return self.top + UP * studs * 0.5, studs, who
			end
			return self.at + UP * (self.big or 2) * 0.3, self.big or 2, who
		end,
	})
	return self
end

function Flight:_bit(colour: Color3): any
	local part = Instance.new("Part")
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow =
		true, false, false, false, false
	part.Material, part.Color, part.CFrame = Enum.Material.Neon, colour, AWAY
	part.Parent = self.folder
	return part
end

-- ─── the camera ──────────────────────────────────────────────────────────────────────

function Flight:_film(): (CFrame, number, Vector3)
	local board, studs = self.board, self.options.studs
	if self.phase == "jump" then
		-- Low behind the player's shoulder: one looks up at what is coming down.
		local low = board:Low().Position
		local back, side = board.base.RightVector, board.base.LookVector
		local far = 7 + studs * 0.28
		local eye = low + back * far + side * far * 0.55 + UP * (3 + studs * 0.05)
		return CFrame.lookAt(eye, self.top + UP * studs * 0.55), 66, low
	end
	local flight = self.flight
	local ahead = Rules.heading(flight)
	local u = clamp(self.t / flight.seconds, 0, 1)
	local way = (Rules.at(flight, self.t + 0.25, self.aside) - Rules.at(flight, self.t, self.aside)) * 4
	local dive = clamp(way.Y / max(20, V(way.X, 0, way.Z).Magnitude), -0.75, 0.75)
	local out = clamp((u - 0.8) / 0.2, 0, 1) * (6 + studs * 0.9) -- when she is large again there has to be room
	local eye = self.at
		- ahead * (15 + out)
		+ UP * (5.5 + out * 0.75 - dive * 7)
		- self.right * self.aside * 0.35
	local look = self.at + ahead * 26 + UP * (dive * 16 + 1)
	return CFrame.lookAt(eye, look) * CFrame.Angles(0, 0, -self.bank * 0.16), 74 + 10 * (1 - u) ^ 4, self.at
end

-- ─── before the throw ────────────────────────────────────────────────────────────────

function Flight:Tap()
	if self.phase == "jump" then
		if not self.off and self.t > 0.25 then
			self.off = clamp(math.round((self.t - self.jump) * 1000), -998, 998)
			self.world.stage.Sound:Play("tick", { volume = 0.8 })
		end
	elseif self.phase == "air" and self.trick <= 0 and self.t < self.flight.seconds - UNDER - TRICK then
		self.tricks += 1
		self.trick = TRICK
		self.kind = TRICKS[(self.tricks - 1) % #TRICKS + 1]
		self.world.stage.Fx:Burst(
			"sparkle",
			self.at,
			{ size = 0.8, colour = if self.tricks % 2 == 0 then ROSE else SKY }
		)
		self.world.stage.Sound:Play("whoosh", { pitch = 1 + 0.12 * min(self.tricks, 6), volume = 0.7 })
	end
end

-- The ring stands upright round the far end, so that one sees it round from one's own, and touches her in the moment she lands.
function Flight:_ring()
	local left = clamp((self.jump - self.t) / (self.jump - 0.25), 0, 1)
	local studs = self.options.studs
	local r = studs * 0.62 + 0.6 + left * (7 + studs * 1.1)
	local across, middle = self.board.base.LookVector, self.top + UP * studs * 0.5
	local shown = self.phase == "jump" and self.t > 0.25
	local near = 1 - left
	for i, part in self.ring do
		if shown then
			local a = i / #self.ring * 2 * pi + self.t
			local thick = (0.3 + near * 0.3) * (1 + studs * 0.06)
			part.Size = V(thick, thick, 2 * pi * r / #self.ring * 0.55)
			part.Color = if self.off then ROSE else SKY:Lerp(ICE, near)
			local p = middle + across * cos(a) * r + UP * sin(a) * r
			part.CFrame = CFrame.lookAt(p, p - across * sin(a) + UP * cos(a), self.board.base.RightVector)
		else
			part.CFrame = AWAY
		end
	end
end

function Flight:_throw()
	local world, studs = self.world, self.options.studs
	local off = self.off or 999
	local flight = self.options.plan(off)
	-- The body is seen where the end of the board is; the course begins at the middle.
	self.flight, self.phase, self.t = flight, "air", 0
	local ahead = Rules.heading(flight)
	self.right = V(-ahead.Z, 0, ahead.X)
	self.start = self.board:Low().Position - Rules.at(flight, 0, 0)
	self.course = Rules.stars(flight)
	self.next = 1
	self.board:Hit(clamp(0.35 + self.options.size * 0.2, 0, 1), 0.4)
	self.board:Snap()
	local stage = world.stage
	stage.Moment(
		({ "land.light", "land.heavy", "land.heavy", "land.giant" })[self.options.size + 1],
		self.top
	)
	stage.Camera:Kick({ fov = 20, push = -1 })
	stage.Camera:Shake(0.25 + self.options.size * 0.15)
	stage.Sound:Play("launch", { volume = 1 })
	stage.Fx:Lines(0.8)
	if flight.quality == 1 then
		stage.Fx:Burst(
			"ring",
			self.board:Low().Position + UP * 3,
			{ size = 1.4 + studs * 0.05, colour = ICE, normal = UP }
		)
		stage.Fx:Burst("sparkle", self.board:Low().Position + UP * 3, { size = 1.4, colour = ROSE })
	end
	self.pet = self.top
	world.host:Act("fly", {})
	self.options.thrown(flight, off)
end

-- How much is left of the way she was on before the server's word: 1 -> 0.
function Flight:_bent(): number
	local u = clamp((self.t - self.bendAt) / self.bendFor, 0, 1)
	return 1 - u * u * (3 - 2 * u)
end

function Flight:Goal(flight: any)
	local mine = self.flight
	if not mine then
		return
	end
	-- Mostly the same numbers. If not (a friend's Hill threw her: another end, height and time), she stays where she is in this frame, and
	-- what lies between the two ways fades while nobody can tell; before the ground at the latest.
	local away = Rules.at(mine, self.t, self.aside) - Rules.at(flight, self.t, self.aside)
	self.bend = if self.bend then away + self.bend * self:_bent() else away
	self.bendAt, self.bendFor = self.t, clamp((flight.seconds - self.t) * 0.8, 0.1, 2.5)
	local seconds = mine.seconds
	self.flight = table.clone(flight)
	if flight.seconds ~= seconds or flight.seed ~= mine.seed or flight.quality ~= mine.quality then
		self.course = Rules.stars(self.flight)
		self.next = 1
		while self.course[self.next] and self.course[self.next].t < self.t do
			self.next += 1
		end
	end
end

-- ─── in the air ──────────────────────────────────────────────────────────────────────

function Flight:_stars()
	local flight = self.flight
	for index = self.next, min(#self.course, self.next + SHOWN - 1) do
		local star = self.course[index]
		local part = self._shown[index]
		if not part then
			part = self.world.kit:Put(
				"toon/leap_star",
				AWAY,
				{ colour = STARS[star.line % 3 + 1], parent = self.folder, shadow = false }
			)
			self._shown[index] = part
		end
		local wait = star.t - self.t
		if wait <= 0 then
			self.next = index + 1
			self._shown[index] = nil
			self.world.kit:Drop(part)
			local stage = self.world.stage
			if math.abs(self.aside - star.aside) <= REACH then
				self.stars += 1
				self.row = if self.line == star.line then self.row + 1 else 1
				self.line = star.line
				local colour = STARS[star.line % 3 + 1]
				stage.Fx:Burst("sparkle", self.at + UP * 2, { size = 0.5, colour = colour })
				stage.Sound:Play(
					"star",
					{ pitch = 2 ^ (({ 0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 26 })[min(self.row, 12)] / 12) }
				)
				if self.row == 12 then -- a whole line
					stage.Fx:Burst(
						"ring",
						self.at + UP * 2,
						{ size = 1.6, colour = colour, normal = Rules.heading(flight) }
					)
				end
			end
		else
			local at = Rules.at(flight, star.t, star.aside) + UP * (2.6 + star.up)
			local grow = clamp((4.2 - wait) / 0.5, 0, 1)
			-- Upright and towards whoever comes, so that it is a star and not a splinter; it only rocks.
			local rock =
				CFrame.Angles(0, sin(self.clock * 3 + index) * 0.5, sin(self.clock * 2 + index) * 0.25)
			part:PivotTo(
				if grow > 0
					then CFrame.lookAlong(at - UP * (1 - grow) * 3, Rules.heading(flight)) * rock
					else AWAY
			)
		end
	end
end

function Flight:_air(dt: number)
	local world, flight, studs = self.world, self.flight, self.options.studs
	self.t += dt
	local left = flight.seconds - self.t
	-- She steers with some weight, and comes back to the middle for the landing by the course itself.
	local want = clamp(world.steer(), -1, 1)
	self.speed += (want * 30 - self.speed) * (1 - math.exp(-7 * dt))
	self.aside = clamp(self.aside + self.speed * dt, -Rules.SIDE, Rules.SIDE)
	if math.abs(self.aside) >= Rules.SIDE then
		self.speed = 0
	end
	self.bank += (self.speed / 30 * 0.75 - self.bank) * (1 - math.exp(-8 * dt))
	local at = Rules.at(flight, self.t, self.aside)
	if self.t < 0.5 then
		at += self.start * (1 - self.t / 0.5)
	end
	if self.bend then
		at += self.bend * self:_bent()
	end
	self.at = at
	local way = Rules.at(flight, self.t + 0.05, self.aside) - Rules.at(flight, self.t - 0.05, self.aside)
	local ahead = Rules.heading(flight)
	local slope = math.atan2(way.Y, max(0.01, V(way.X, 0, way.Z).Magnitude))
	local body = CFrame.lookAlong(at, ahead)
	local turn = CFrame.identity
	local pose, share = "fly", 1
	if self.trick > 0 then
		self.trick -= dt
		local u = 1 - max(0, self.trick) / TRICK
		u = u * u * (3 - 2 * u) * 2 * pi
		if self.kind == "roll" then
			turn = CFrame.Angles(0, 0, -u)
		elseif self.kind == "loop" then
			turn, pose = CFrame.Angles(u, 0, 0), "tuck"
		elseif self.kind == "spin" then
			turn = CFrame.Angles(0, u * 2, 0)
		else
			turn, pose = CFrame.Angles(0, 0, u), "star"
		end
	end
	local under = left < UNDER
	if under then
		pose = "sit"
	elseif self.t < 0.45 then
		pose = "hop"
	end
	local tilt = if under then 0 else slope * 0.7
	local frame = body
		* CFrame.Angles(tilt, 0, -self.bank)
		* CFrame.new(0, 1.6, 0)
		* turn
		* CFrame.new(0, -1.6, 0)
	-- Her: first where she jumped, then a kitten that hurries after, then on one's back, at the end large under one.
	local petAt, petStuds
	if under then
		local u = clamp((UNDER - left) / 0.34, 0, 1)
		local pop = 1 - (1 - u) ^ 2 * cos(u * 6)
		petStuds = max(2, studs * pop)
		local ground = world.ground.Height(at.X, at.Z)
		petAt = body.Rotation + V(at.X, max(ground, at.Y - petStuds * 0.62 * u), at.Z)
		if not self.popped then
			self.popped = true
			world.stage.Fx:Burst("ring", at, { size = 1.5 + studs * 0.12, colour = ICE, normal = UP })
		end
		local seat = world.host:Seat()
		frame = petAt * (seat or CFrame.new(0, petStuds * 0.72, 0))
		frame = CFrame.lookAlong(frame.Position, ahead)
		pose = if self.options.size == 3 then "stand" else "sit"
	else
		local catch = clamp((self.t - 0.15) / 1.1, 0, 1)
		catch = catch * catch * (3 - 2 * catch)
		petStuds = 2 + (studs - 2) * (1 - clamp(self.t / 0.22, 0, 1))
		petAt = frame * CFrame.new(0, 1.9, 1) -- on the back, over the shoulders
		if catch < 1 then
			petAt = petAt.Rotation + self.pet:Lerp(petAt.Position, catch) + UP * sin(catch * pi) * 5
		end
	end
	self.big = petStuds
	world.host:Player(frame, pose, share)
	world.host:Pet(petAt, petStuds, if under then self.options.speed or studs * 2 else nil) -- she gallops before she touches
	self:_stars()
	if self.t > 1.2 and self.lines ~= true then
		self.lines = true
		world.stage.Fx:Lines(0.25)
	end
	if left <= 0.5 and not self.told and flight.id ~= 0 then
		self.told = true
		self.options.soon(flight, self.stars)
	end
	if left <= 0 then
		self:_land()
	end
end

function Flight:_land()
	local world = self.world
	self.phase = "over"
	world.stage.Fx:Lines(0)
	world.stage.Moment(
		({ "land.light", "land.heavy", "land.heavy", "land.giant" })[self.options.size + 1],
		self.at
	)
	world.host:Act("land", { force = 0.4 })
	self.shot:Release(0.9)
	self.shot = nil
	self.options.done(self.flight, self.stars)
end

function Flight:Step(dt: number): boolean
	self.clock = (self.clock or 0) + dt
	self.board:Step(dt)
	if self.phase == "jump" then
		self.t += dt
		local low = self.board:Low()
		self.at = low.Position
		self.world.host:Player(
			CFrame.lookAlong(low.Position, -self.board.base.RightVector),
			if self.t > self.jump - 0.35 then "brace" else "ready",
			1
		)
		self.board:Glow(clamp(self.t / self.jump, 0, 1))
		self:_ring()
		-- Whoever is a little late still counts: the board hangs through for a moment before it throws.
		if self.t >= self.jump + 0.13 or (self.off and self.t >= self.jump) then
			self:_throw()
			self:_ring()
		end
	elseif self.phase == "air" then
		self:_air(dt)
	end
	if self.phase == "over" then
		self:Stop()
		return false
	end
	return true
end

function Flight:Stop()
	if self.shot then
		self.shot:Release(0.6)
		self.shot = nil
		self.world.stage.Fx:Lines(0)
	end
	for _, star in self._shown do
		self.world.kit:Drop(star)
	end
	table.clear(self._shown)
	self.board:Rest()
	self.folder:Destroy()
end

return Flight
