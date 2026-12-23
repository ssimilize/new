--!native
--[[
	Tricks: what a crew pet shows. What a trick does is the Tally's; here is only the picture. Every act is the same
	three breaths: she leaps from the back past the flyer and grows to her real size, does her thing, and hops back on.

		local tricks = Tricks.new({ stage, things, items, flyer, kg, twin, parent })
		tricks:Start(use, line)
		tricks:Step(dt, scene)     scene = { now, leg, at(t, studs), frame, body }
		tricks:Clear()

	One row a trick: `spot` = where she stands (studs ahead, share of her height aside, up; true: in the middle of the
	way), `act` = what her body does, `on(self, act, scene)` once, `run(self, act, scene, dt)` every frame, `off`.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TrickRows = require(ReplicatedStorage.Content.Tricks)
local Laws = require(ReplicatedStorage.Content.Laws)

local Tricks = {}
Tricks.__index = Tricks

local LEAP, BACK = 0.34, 0.42 -- seconds
local SMALL, GIANT = 7.5, 34 -- studs: even a baby is a star now, and the biggest still fits the sky
local STREAKS = 12
local AWAY = CFrame.new(0, -5000, 0)
local TURNED = CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(30), 0, 0) -- she looks back at the flyer

local sin, cos, min, max, clamp, pi = math.sin, math.cos, math.min, math.max, math.clamp, math.pi

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- A line of light through the points, with the streaks from `first` on.
local function line(self: any, first: number, points: { Vector3 }, thick: number, colour: Color3)
	for index = 1, #points - 1 do
		local part = self._streaks[first + index - 1]
		if not part then
			return
		end
		local a, b = points[index], points[index + 1]
		local far = (b - a).Magnitude
		if far > 0.01 then
			part.Color = colour
			part.Size = Vector3.new(thick, thick, far + thick * 0.6)
			part.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end
end

local function hide(self: any, first: number, count: number)
	for index = first, min(first + count - 1, STREAKS) do
		self._streaks[index].CFrame = AWAY
	end
end

local ROWS: { [string]: any } = {
	-- A living bolt: she races ahead on the ring line and pulls the flyer along on lightning.
	bolt = {
		colour = rgb(0xFFE14A),
		spot = { 15, 0, 0, true },
		act = "fly",
		on = function(self)
			self.stage.Fx:Lines(0.9)
			self.stage.Camera:Kick({ fov = 14 })
		end,
		run = function(self, act, scene)
			local points = table.create(6)
			local from, to = scene.body.Position, act.place.Position
			local right, up = scene.frame.XVector, scene.frame.YVector
			for index = 0, 5 do
				local u = index / 5
				local wild = if index == 0 or index == 5 then 0 else 1.7
				local a, b =
					math.noise(self.time * 19, index * 3.7), math.noise(self.time * 19, index * 3.7, 9)
				points[index + 1] = from:Lerp(to, u) + right * (a * 2 * wild) + up * (b * 2 * wild)
			end
			line(self, 1, points, 0.34, act.row.colour)
		end,
		off = function(self)
			hide(self, 1, 5)
			self.stage.Fx:Lines(0)
		end,
	},
	-- A gust from below: she takes a deep breath behind the flyer, three rings of wind shoot past.
	updraft = {
		colour = rgb(0xDDF7FF),
		spot = { 6, 0.75, 0.1 },
		act = "proud",
		gusts = true,
		on = function(self, act, scene)
			self.stage.Camera:Kick({ fov = 12 })
			self.stage.Fx:Burst("feathers", scene.body, { size = 2.4 })
			for index = 1, 3 do
				act.things[index] = self.things:Take("gust", "flight/gust", nil, 6)
			end
		end,
		run = function(self, act, scene)
			for index = 1, 3 do
				local thing = act.things[index]
				if thing then
					local u = clamp((act.age - LEAP * 0.5 - index * 0.11) / 0.55, 0, 1)
					local studs = -16 + 74 * u
					local frame = scene.at(scene.now, studs) * CFrame.new(scene.leg.X, scene.leg.Y, 0)
					self.things:Move(thing, frame, if u <= 0 or u >= 1 then 0.02 else 0.5 + 1.1 * sin(u * pi))
				end
			end
		end,
	},
	-- On fire: she bursts into flames beside the flyer, and so does everything.
	comet = {
		colour = rgb(0xFF7A2E),
		spot = { 14, 0.8, 0.2 },
		act = "roll",
		on = function(self, act)
			act.loop = self.stage.Fx:Loop(
				"comet",
				self.flyer.Folder:FindFirstChild("Scarf") or act.friend.critter:Anchor("back"),
				{ size = 1.6 }
			)
			self.stage.Fx:Flash(rgb(0xFFB04A), 0.2, 0.35)
		end,
	},
	-- She blows a bubble: it closes around the flyer and stays until something has popped in it.
	bubble = {
		colour = rgb(0x9FF3FF),
		spot = { 13, 0.8, 0.25 },
		act = "cheer",
		stays = true,
		run = function(self, act, scene)
			local tally, left = scene.leg.Tally, 0
			for _, bubble in tally.bubbles do
				if scene.now <= bubble.to then
					left += bubble.left
				end
			end
			local grow = clamp((act.age - LEAP) / 0.3, 0, 1)
			act.over = act.age > LEAP + 0.4 and left == 0
			local size = (7.4 + 0.35 * sin(self.time * 5))
				* (if grow < 1 then grow * (2.4 - 1.4 * grow) else 1)
			self.bubble.Size = Vector3.one * max(size, 0.1)
			self.bubble.CFrame = CFrame.new(self.flyer.Middle().Position)
		end,
		off = function(self)
			self.stage.Fx:Burst("bubbles", self.flyer.Middle().Position, { size = 1.4 })
			self.stage.Sound:Play("bubble")
			self.bubble.CFrame = AWAY
		end,
	},
	-- She puffs up like a balloon, and all hoops with her.
	float = {
		colour = rgb(0xFF9AD5),
		spot = { 20, 0.8, 0.35 },
		act = "proud",
		stays = true,
		on = function(self, act)
			self.items.Grow = TrickRows.FLOAT_SCALE[act.use.strength]
		end,
		run = function(self, act)
			act.friend.critter:Squash(-0.12 + 0.12 * sin(self.time * 9))
		end,
		off = function(self)
			self.items.Grow = 1
		end,
	},
	-- She yawns, and her yawn is a hole in the sky that eats every star.
	blackhole = {
		colour = rgb(0xB46BFF),
		spot = { 30, 0.9, 0.3 },
		act = "yawn",
		stays = true,
		on = function(self, act)
			act.things[1] = self.things:Take("hole", "flight/hole", nil, 2)
			self.stage.Fx:Edge(rgb(0x4A1E8C), 0.45)
		end,
		run = function(self, act, scene)
			local thing = act.things[1]
			if thing then
				local grow = clamp(act.age / 0.4, 0, 1) * clamp((act.lasts - act.age) / 0.3, 0.02, 1)
				local frame = scene.at(scene.now, 26)
					* CFrame.new(0, 5, 0)
					* CFrame.Angles(-0.6, 0.35, self.time * 4)
				self.things:Move(thing, frame, max(0.02, grow * (1.25 + 0.08 * sin(self.time * 12))))
			end
		end,
		off = function(self)
			self.stage.Fx:Edge(rgb(0x4A1E8C), 0)
		end,
	},
	-- Belly first, at her full weight, right in front of the flyer: nothing in the way survives.
	slam = {
		colour = rgb(0xFF5A3C),
		spot = { 19, 0, 0, true },
		act = "tumble",
		stays = true,
		on = function(self)
			self.stage.Camera:Shake(0.5)
		end,
	},
	-- A rope from her mouth around the next hoops: they come by themselves.
	lasso = {
		colour = rgb(0xFFC46B),
		spot = { 16, 0.8, 0.3 },
		act = "cheer",
		stays = true,
		run = function(self, act, scene)
			act.over = act.age > LEAP + 0.5 and scene.leg.Tally.lasso <= 0
			local from = act.friend.critter:Anchor("mouth").WorldPosition
			local to = self.items:Next()
			local points = table.create(7)
			local far = if to then to.Position else scene.at(scene.now, 45).Position
			for index = 0, 5 do
				local u = index / 5
				local sag = sin(u * pi) * 2.4 * sin(self.time * 7 + u * 5)
				points[index + 1] = from:Lerp(far, u) + scene.frame.YVector * sag
			end
			line(self, 7, points, 0.3, act.row.colour)
		end,
		off = function(self)
			hide(self, 7, 5)
		end,
	},
	-- She lies down on the air like on a cushion, and time does the same.
	cloud = {
		colour = rgb(0xCFE6FF),
		spot = { 15, 0.75, 0.3 },
		act = "doze",
		stays = true,
		on = function(self, act)
			act.cancel = self.stage.Slow(0.5, act.lasts)
			self.stage.Fx:Edge(rgb(0xBFE0FF), 0.55)
			act.things[1] = self.things:Take("bed", self.items:Look(1).hazard, nil, 2)
		end,
		run = function(self, act)
			local thing = act.things[1]
			if thing then
				local size = act.size / 6
				self.things:Move(
					thing,
					act.place * CFrame.new(0, -size * 1.2, 0) * CFrame.Angles(0, pi, 0),
					max(0.02, size)
				)
			end
		end,
		off = function(self, act)
			act.cancel()
			self.stage.Fx:Edge(rgb(0xBFE0FF), 0)
		end,
	},
	-- She shakes herself, and the sky is a meadow.
	bloom = {
		colour = rgb(0xFF8FC4),
		spot = { 15, 0.8, 0.25 },
		act = "dance",
		stays = true,
		on = function(self, act, scene)
			act.loop = self.stage.Fx:Loop("petals", self.flyer.Folder:FindFirstChild("Scarf"), { size = 2 })
			self.stage.Fx:Burst("petals", scene.at(scene.now, 30), { size = 5 })
			self.stage.Fx:Edge(rgb(0xFF9BCB), 0.4)
		end,
		off = function(self)
			self.stage.Fx:Edge(rgb(0xFF9BCB), 0)
		end,
	},
	-- She holds a mirror up: another you, made of light, does everything the other way round.
	echo = {
		colour = rgb(0x7FFFE0),
		spot = { 17, 0.8, 0.3 },
		act = "trick",
		stays = true,
		on = function(self)
			self.twin(true)
		end,
		off = function(self)
			self.twin(false)
		end,
	},
}
Tricks.ROWS = ROWS

function Tricks.new(options: any)
	local self = setmetatable({
		stage = options.stage,
		things = options.things,
		items = options.items,
		flyer = options.flyer,
		kg = options.kg,
		twin = options.twin,
		time = 0,
		_acts = {},
		_streaks = {},
		_folder = Instance.new("Folder"),
	}, Tricks)
	self._folder.Name = "Tricks"
	self._folder.Parent = options.parent
	for index = 1, STREAKS + 1 do
		local part = Instance.new("Part")
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow =
			true, false, false, false, false
		part.Material = Enum.Material.Neon
		part.CFrame = AWAY
		if index > STREAKS then
			part.Name = "Bubble"
			part.Shape = Enum.PartType.Ball
			part.Material = Enum.Material.SmoothPlastic
			part.Color = rgb(0xA8F0FF)
			part.Transparency = 0.68
			part.Reflectance = 0.12
			self.bubble = part
		else
			part.Name = "Streak"
			part.Size = Vector3.one * 0.3
			self._streaks[index] = part
		end
		part.Parent = self._folder
	end
	return self
end

function Tricks:_seconds(use: any): number
	local row = TrickRows.ById[use.id]
	local seconds = if row.by == "time" then use.amount else 1.5
	if use.duet and row.by == "time" then
		seconds *= TrickRows.DUET_LONGER
	end
	return seconds
end

function Tricks:Start(use: any, line_: string)
	local friend = self.flyer.Friends[use.slot]
	local row = ROWS[use.id]
	if not friend or not row then
		return
	end
	for _, act in self._acts do
		if act.friend == friend then
			self:_end(act)
		end
	end
	local tall = clamp(Laws.bodyStuds(self.kg(line_)), SMALL, GIANT)
	local act = {
		use = use,
		row = row,
		friend = friend,
		age = 0,
		lasts = if row.stays then max(self:_seconds(use), 1.4) else 1.5,
		tall = tall,
		size = self.flyer:Kitten(),
		side = if #self._acts > 0 then -self._acts[#self._acts].side else (if self.right then 1 else -1),
		place = self.flyer:Seat(use.slot),
		things = {},
	}
	self.right = act.side < 0
	friend.lent = true
	local critter = friend.critter
	critter:Stop()
	critter:Resize(tall, LEAP + 0.1)
	if row.act then
		critter:Do(row.act)
	end
	critter:Mood("excited")
	self.stage.Sound:Play("trick." .. use.id, { at = nil })
	if use.duet then
		self.stage.Sound:Play("duet")
		self.stage.Fx:Flash(row.colour, 0.18, 0.3)
	end
	table.insert(self._acts, act)
	act.fresh = true
end

function Tricks:_end(act: any)
	if act.closed then
		return
	end
	act.closed = true
	act.back = 0
	act.from = act.place
	if act.row.off then
		act.row.off(self, act)
	end
	for _, thing in act.things do
		self.things:Give(thing)
	end
	table.clear(act.things)
	if act.loop then
		act.loop:Stop()
	end
	local critter = act.friend.critter
	critter:Stop()
	critter:Resize(self.flyer:Kitten(), BACK)
	critter:Do("fly")
	critter:Mood("happy")
end

local function arc(share: number): number
	return share * share * (3 - 2 * share)
end

function Tricks:Step(dt: number, scene: any)
	self.time += dt
	for index = #self._acts, 1, -1 do
		local act = self._acts[index]
		local row, friend = act.row, act.friend
		if act.closed then
			act.back += dt
			local u = clamp(act.back / BACK, 0, 1)
			local home = self.flyer:Seat(friend.slot)
			if u >= 1 then
				friend.lent = false
				table.remove(self._acts, index)
			else
				local e = arc(u)
				friend.critter:Place(act.from:Lerp(home, e) * CFrame.new(0, sin(u * pi) * 3, 0))
			end
			continue
		end
		if act.fresh then
			act.fresh = nil
			if row.on then
				row.on(self, act, scene)
			end
		end
		act.age += dt
		local window = act.use.window
		if row.stays and window then -- a duet made it longer
			act.lasts = max(act.lasts, act.age + (window.to - scene.now))
			if scene.now > window.to then
				act.over = true
			end
		end
		local u = clamp(act.age / LEAP, 0, 1)
		act.size = self.flyer:Kitten() + (act.tall - self.flyer:Kitten()) * u
		local spot, tall = row.spot, act.size
		local x, y
		if spot[4] then
			x, y = scene.leg.X * 0.9, scene.leg.Y * 0.9 - tall * 0.35
		else
			x, y = act.side * (5 + tall * spot[2]), tall * spot[3] - tall * 0.5 + 2
		end
		local sway = CFrame.new(cos(self.time * 2.6) * 0.5, sin(self.time * 3.3) * 0.6, 0)
		local goal = scene.at(scene.now, spot[1] * 0.55 + tall * (if spot[4] then 0.6 else 1))
			* CFrame.new(x, y, 0)
			* sway
		goal *= if spot[4] then CFrame.Angles(-0.35, 0, 0) else TURNED
		if u < 1 then
			local from = self.flyer:Seat(friend.slot)
			local e = arc(u)
			goal = from:Lerp(goal, e) * CFrame.Angles(-(1 - e) * pi * 2, 0, 0)
		end
		act.place = goal
		friend.critter:Place(goal)
		if row.run then
			row.run(self, act, scene, dt)
		end
		if act.over or act.age >= act.lasts then
			self:_end(act)
		end
	end
end

-- How many are out at the moment.
function Tricks:Count(): number
	return #self._acts
end

function Tricks:Clear()
	for _, act in table.clone(self._acts) do
		self:_end(act)
		act.friend.lent = false
	end
	table.clear(self._acts)
	hide(self, 1, STREAKS)
	self.bubble.CFrame = AWAY
end

function Tricks:Destroy()
	self:Clear()
	self._folder:Destroy()
end

return Tricks
