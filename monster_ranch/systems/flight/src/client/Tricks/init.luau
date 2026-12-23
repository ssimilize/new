--!native
--[[
	Tricks: what a crew pet shows. What a trick does is the Tally's; here is only the picture. Every line has her own show,
	one file each (Tricks/<line>.luau), played with the hands of Act.luau.

		local tricks = Tricks.new({ stage, things, items, flyer, kg, twin, parent })
		tricks:Start(use, line) -> act?     act.finale.name: what two of them make together (Duets.luau)
		tricks:Step(dt, scene)     scene = { now, leg, at(t, studs), frame, body, real }
		tricks:Count()             pets that are out        tricks:Clear()

	The way of a show, at most Tricks.MOST seconds: she leaps from the back and grows (LEAP), does it (`seconds` of her
	file), winks, and hops back on (BACK). Beside it runs the gift: what the rule gives, seen for as long as it is on.

	A line file returns
	  seconds     how long she is out between leap and wink, at most 1.6
	  show(s)     every frame while she is out; s is an Act
	  gift(s, t, left)     every frame while the rule is on: t seconds since it began, left until it ends (or a count)
	  shield      with a bubble: her own way to swallow, called with (s, where)
	Gifts.lua has what all lines of one trick share (big hoops, slow time, the twin); it runs before the gift of the line.
	A line that copies plays her own show and gives the gift of the one she copied, in her own colour.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Glow = require(ReplicatedStorage.Packages.Craft.Glow)
local Lines = require(ReplicatedStorage.Content.Lines)
local TrickRows = require(ReplicatedStorage.Content.Tricks)
local Laws = require(ReplicatedStorage.Content.Laws)
local Sky = require(ReplicatedStorage.Content.Sky)

local Act = require(script.Act)
local Duets = require(script.Duets)
local Gifts = require(script.Gifts)

local Tricks = {}
Tricks.__index = Tricks

local LEAP, WINK, BACK = 0.3, 0.26, 0.3 -- seconds
local SMALL, GIANT = 9, 34 -- studs: even a baby is a star now, and the biggest still fits the sky
local STREAKS = 64
local AWAY = Act.AWAY
Tricks.LEAP, Tricks.WINK, Tricks.BACK, Tricks.MOST = LEAP, WINK, BACK, 2.5

local sin, max, min, clamp, pi = math.sin, math.max, math.min, math.clamp, math.pi

local shows: { [string]: any } = {}
local function showOf(line: string): any
	local row = shows[line]
	if not row then
		row = (require :: any)((script :: any)[line])
		shows[line] = row
	end
	return row
end
Tricks.Of = showOf

function Tricks.new(options: any)
	local self = setmetatable({
		stage = options.stage,
		things = options.things,
		items = options.items,
		flyer = options.flyer,
		kg = options.kg,
		twin = options.twin,
		approach = Sky.APPROACH,
		eye = CFrame.new(),
		tan = 0.7,
		scene = nil,
		leaving = {}, -- things that shrink away
		_rel = nil, -- where the eye is, seen from the window
		_acts = {},
		_idle = {}, -- streaks nobody uses
		_made = 0,
		_parts = {},
		_cframes = {},
		_moved = 0,
		_folder = Instance.new("Folder"),
	}, Tricks)
	self._folder.Name = "Tricks"
	self._folder.Parent = options.parent
	return self
end

-- ─── Streaks of light ────────────────────────────────────────────────────────────────

local function streak(self: any): any
	local free = table.remove(self._idle)
	if free then
		return free
	elseif self._made >= STREAKS then
		return nil
	end
	self._made += 1
	local part = Instance.new("Part")
	part.Name = "Streak"
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow =
		true, false, false, false, false
	part.Material = Enum.Material.Neon
	part.Size = Vector3.one * 0.3
	part.CFrame = AWAY
	part.Parent = self._folder
	return { part = part, size = part.Size, colour = nil :: any }
end

function Tricks:_move(part: any, cframe: CFrame)
	local count = self._moved + 1
	self._moved = count
	self._parts[count], self._cframes[count] = part, cframe
end

-- A line of light through the points; `list` keeps its pieces from frame to frame.
function Tricks:Draw(list: { any }, points: { Vector3 }, thick: number, colour: Color3)
	local count = #points - 1
	for index = 1, count do
		local one = list[index]
		if not one then
			one = streak(self)
			if not one then
				break
			end
			list[index] = one
		end
		local a, b = points[index], points[index + 1]
		local far = (b - a).Magnitude
		if far < 0.01 then
			self:_move(one.part, AWAY)
			continue
		end
		if one.colour ~= colour then
			one.colour = colour
			one.part.Color = Glow.colour(colour, true)
		end
		local long = far + thick * 0.6
		local was = one.size
		if math.abs(was.X - thick) > thick * 0.06 or math.abs(was.Z - long) > long * 0.04 then
			one.size = Vector3.new(thick, thick, long)
			one.part.Size = one.size
		end
		self:_move(one.part, CFrame.lookAt((a + b) / 2, b))
	end
	for index = count + 1, #list do
		self:_move(list[index].part, AWAY)
	end
end

function Tricks:Return(list: { any })
	for _, one in list do
		self:_move(one.part, AWAY)
		table.insert(self._idle, one)
	end
	table.clear(list)
end

-- ─── A show ──────────────────────────────────────────────────────────────────────────

-- Until when the rule is on (course time), or how much of it is left.
local function left(act: any, scene: any): number
	local use, tally = act.use, scene.leg.Tally
	if use.window then
		return use.window.to - scene.now
	elseif use.id == "comet" then
		return tally.fever - scene.now
	elseif use.id == "lasso" then
		return tally.lasso
	elseif use.id == "bubble" then
		local count = 0
		for _, bubble in tally.bubbles do
			count += if scene.now <= bubble.to then bubble.left else 0
		end
		return count
	end
	return 1 - act.life -- a gust
end

function Tricks:Start(use: any, line: string)
	local friend = self.flyer.Friends[use.slot]
	if not friend then
		return
	end
	local other = nil
	for _, act in self._acts do
		if act.friend == friend then
			self:_finish(act)
		elseif not act.landed then
			other = act
		end
	end
	local row = Lines.ById[line]
	local tall = clamp(Laws.bodyStuds(self.kg(line)), SMALL, GIANT)
	-- The thumb is on the right: alone she is on the left, and two of them stand face to face.
	local act: any = Act.new(self, use, friend, row, if other then -other.side else -1, tall)
	act.show = showOf(line)
	act.copied = row.trick == "copy"
	local giver = if act.copied then self._last or line else line
	act.gift = if act.copied and Lines.ById[giver].trick == use.id then showOf(giver) else act.show
	if not act.copied then
		self._last = line
	end
	act.common = Gifts[use.id]
	act.from = self.flyer:Seat(use.slot)
	friend.lent = true
	local critter = friend.critter
	act.outfit = critter.outfit
	critter:Dress(nil) -- a scarf in the wind would hide what her paws do
	critter:Stop()
	critter:Resize(tall, LEAP + 0.08)
	critter:Mood("excited")
	critter:Do("fly")
	-- Lit from the camera and with a rim in her own colour: a face is never dark.
	act.rim = Instance.new("Highlight")
	act.rim.FillTransparency, act.rim.OutlineColor, act.rim.OutlineTransparency = 1, act.light, 0
	act.rim.DepthMode = Enum.HighlightDepthMode.Occluded
	act.rim.Adornee = critter.model
	act.rim.Parent = self._folder
	act.lamp = Instance.new("Part")
	act.lamp.Name = "Lamp"
	act.lamp.Size, act.lamp.Transparency = Vector3.one * 0.05, 1
	act.lamp.Anchored, act.lamp.CanCollide, act.lamp.CanTouch, act.lamp.CanQuery = true, false, false, false
	act.lamp.CFrame = AWAY
	local light = Instance.new("PointLight")
	light.Color, light.Brightness, light.Range = Color3.fromRGB(255, 248, 235), 1.3, min(60, tall * 2.4)
	light.Shadows = false
	light.Parent = act.lamp
	act.lamp.Parent = self._folder

	local sound = self.stage.Sound
	local own = "trick." .. line
	act:Sound(if self:_has(own) then own else "trick." .. row.trick)
	if use.duet then
		sound:Play("duet")
		if other then
			act.finale = Duets.Of(act, other)
			self:_watch(act)
			self:_watch(other)
		end
	end
	table.insert(self._acts, act)
	return act
end

local names: { [string]: boolean }? = nil
function Tricks:_has(name: string): boolean
	local known = names
	if not known then
		known = {}
		for _, one in self.stage.Sound:Names() do
			(known :: any)[one] = true
		end
		names = known
	end
	return (known :: any)[name] == true
end

-- In a duet both put their own things away, step aside and watch: the sky belongs to what they made together.
local AUDIENCE = {
	show = function(s)
		local pull = min(1, s.dt * 11)
		s.grow += (0.74 - s.grow) * pull
		s.x += (s.home + 0.1 - s.x) * pull
		s.y += (-0.1 - s.y) * pull
		s.yaw += (-42 - s.yaw) * pull
		s.roll *= 1 - pull
		s.pitch += (8 - s.pitch) * pull
		s.lift += (0.1 * math.abs(sin(s.life * 9 + s.side)) - s.lift) * pull
	end,
}

function Tricks:_watch(act: any)
	act:_release("show")
	act.show = { seconds = max(0, act.t) + Duets.SECONDS - 0.7, show = AUDIENCE.show }
	if act.life > LEAP then
		act.critter:Resize(act.tall, 0.15)
		act.critter:Do("hop")
	end
	act.critter:Mood("excited")
end

-- She is back on the back; nothing of her show is left.
function Tricks:_home(act: any)
	if act.landed then
		return
	end
	act.landed = true
	act.friend.lent = false
	act.rim:Destroy()
	act.lamp:Destroy()
	act:_release("show")
	act.critter:Resize(self.flyer:Kitten(), 0.05)
	act.critter:Dress(act.outfit)
	act.critter:Do("fly")
	act.critter:Mood("happy")
	act.critter:LookAt(nil)
end

-- The gift is over.
function Tricks:_over(act: any)
	if act.done then
		return
	end
	act.done = true
	if act.given then
		if act.common and act.common.off then
			act.common.off(act)
		end
		if act.gift.over then
			act._owner = "gift"
			act.gift.over(act)
		end
	end
	act:_release("gift")
end

function Tricks:_finish(act: any)
	if act.finale then
		act.finale:Close()
		act.finale = nil
	end
	self:_home(act)
	self:_over(act)
	act:_release()
	local index = table.find(self._acts, act)
	if index then
		table.remove(self._acts, index)
	end
end

local function arc(share: number): number
	return share * share * (3 - 2 * share)
end

function Tricks:_play(act: any)
	local seconds = act.show.seconds or 1.5
	local critter = act.critter
	act.was, act.t = act.t, act.life - LEAP
	act._owner = "show"
	if act.t < 0 then -- out of the back, over head and heels, and suddenly large
		local u = arc(act.life / LEAP)
		local seat = self.flyer:Seat(act.friend.slot)
		local goal = act:Place()
		critter:Place(
			seat:Lerp(goal, u)
				* CFrame.new(0, sin(u * pi) * act.tall * 0.3, 0)
				* CFrame.Angles(-(1 - u) * pi * 2, 0, 0)
		)
	elseif act.t < seconds then
		if act.was < 0 then
			critter:Stop()
			act.was = -1
		end
		act.show.show(act)
		critter:Place(act:Place())
	elseif act.t < seconds + WINK then
		if act.was < seconds then
			act:_release("show")
			critter:Stop()
			critter:Do("wink")
			critter:LookAt(self.eye.Position)
			self.stage.Sound:Play("tap", { pitch = 1.4 })
		end
		act.yaw *= 0.7
		act.roll *= 0.7
		act.pitch *= 0.7
		critter:Place(act:Place())
	else
		local u = (act.t - seconds - WINK) / BACK
		if act.was < seconds + WINK then
			critter:Resize(self.flyer:Kitten(), BACK)
			critter:Do("fly")
			act.from = act:Place()
			self.stage.Fx:Burst("stars", act:Her(0, 0).Position, { size = act.tall / 9, colour = act.glow })
		end
		if u >= 1 then
			self:_home(act)
			return
		end
		critter:Place(
			act.from:Lerp(self.flyer:Seat(act.friend.slot), arc(u)) * CFrame.Angles(u * pi * 2, 0, 0)
		)
	end
	act.lamp.CFrame = CFrame.new(act:Her(-0.3, 0.35, 1).Position)
end

function Tricks:Step(dt: number, scene: any)
	self.scene = scene
	local camera = Workspace.CurrentCamera
	-- The camera moves after us: where it was, seen from the window of that moment, holds for this one too.
	if self._frame then
		self.eye = scene.frame * (self._frame:Inverse() * camera.CFrame)
	else
		self.eye = camera.CFrame
	end
	self._frame = scene.frame
	self.tan = math.tan(math.rad(camera.FieldOfView) / 2)
	local real = scene.real or dt
	local stage = false -- a finale is on: the things of the gifts wait until it is over
	for _, act in self._acts do
		stage = stage or act.finale ~= nil
	end
	for index = #self._acts, 1, -1 do
		local act = self._acts[index]
		act.dt = real
		act.eye = self.eye
		act.life += real
		act:_age(real)
		if not act.landed then
			self:_play(act)
		end
		if not act.done then
			local rest = left(act, scene)
			act._owner = "gift"
			if not act.given then
				act.given, act.since = true, 0
				if act.common and act.common.on then
					act.common.on(act)
				end
			end
			act.since += real
			if rest <= 0 then
				self:_over(act)
			else
				if act.common and act.common.run then
					act.common.run(act, act.since, rest)
				end
				if act.gift.gift and not stage then
					act.gift.gift(act, act.since, rest)
				elseif stage then
					act:_clear("gift", "gust")
				end
			end
		end
		if act.finale then
			act._owner = "finale"
			if act.finale:Step() then
				act.finale:Close()
				act.finale = nil
				act:_release("finale")
			end
		end
		if act.landed and act.done and not act.finale then
			table.remove(self._acts, index)
		end
	end
	for index = #self.leaving, 1, -1 do
		local entry = self.leaving[index]
		entry.left -= real
		if entry.left <= 0 then
			self.things:Give(entry.thing)
			table.remove(self.leaving, index)
		else
			self.things:Move(entry.thing, entry.at, max(0.03, entry.scale * entry.left / 0.16))
		end
	end
	self:_flush()
end

function Tricks:_flush()
	local count = self._moved
	if count > 0 then
		for index = count + 1, #self._parts do
			self._parts[index], self._cframes[index] = nil, nil
		end
		Workspace:BulkMoveTo(self._parts, self._cframes, Enum.BulkMoveMode.FireCFrameChanged)
		self._moved = 0
	end
end

-- Something in the way was swallowed or smashed: the one who did it answers.
function Tricks:Hit(what: string, where: Vector3)
	for _, act in self._acts do
		if not act.done and act.gift.shield and (act.use.id == "bubble" or act.use.id == "slam") then
			act._owner = "gift"
			act.gift.shield(act, where, what)
			return
		end
	end
end

-- How many are out at the moment.
function Tricks:Count(): number
	local count = 0
	for _, act in self._acts do
		count += if act.landed then 0 else 1
	end
	return count
end

function Tricks:Clear()
	for _, act in table.clone(self._acts) do
		self:_finish(act)
	end
	for _, entry in self.leaving do
		self.things:Give(entry.thing)
	end
	table.clear(self.leaving)
	self:_flush()
	self._frame = nil
end

function Tricks:Destroy()
	self:Clear()
	self._folder:Destroy()
end

Tricks.Rows = TrickRows
return Tricks
