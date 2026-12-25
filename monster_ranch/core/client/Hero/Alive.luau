--!native
--[[
	Alive: her face from frame to frame. Mood (packages/Wear) says which face, where the eyes go and how far the lids are down;
	here it is painted ahead, in slices, and written into her one live picture: the rows of a face when it changes, else only the
	two small squares of the eyes, one a frame, and nothing at all while they stand still or she shows her back.

		local alive = Alive.new(hero)
		alive:Step(dt)                          every frame, before she is solved
		alive:Fresh()                           other clothes, perhaps another skin: all is written again

	What others may say (Hero): hero:Feel(name), hero:Say(seconds), hero:Face(name, seconds?), hero.Still = true (as painted, no
	eye moves: for a picture), hero:_gaze(x, y) (where the eyes go: x -1 left as seen .. 1 right, y -1 down .. 1 up; nil: she
	looks around by herself). alive.mood.out.head = how the head would come after such a glance, degrees { left, up }.
]]

local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Packages = game:GetService("ReplicatedStorage").Packages
local Wear = require(Packages.Wear)
local Make = require(script.Parent.Make)

type Any = any

local Alive = {}
Alive.__index = Alive

local floor, min, max, exp, clamp, deg, atan2 =
	math.floor, math.min, math.max, math.exp, math.clamp, math.deg, math.atan2

-- Further away than this nobody sees where somebody else looks.
local SEEN = 45
local FACES = 110 -- studs for one of size 1: beyond that her head is less than twenty points wide
-- Painted ahead, so that no change waits.
local QUICK =
	{ "neutral", "happy", "determined", "joy", "smile", "surprised", "laugh", "gale", "gale2", "power" }

local seeds = 0

local function slices(): () -> ()
	local began = os.clock()
	return function()
		if os.clock() - began > 0.003 then
			RunService.Heartbeat:Wait()
			began = os.clock()
		end
	end
end

function Alive.new(hero: Any): Any
	seeds += 1
	return setmetatable({
		hero = hero,
		mood = Wear.Mood.new(if hero.Own then 0 else seeds),
		state = {}, -- what Mood is told
		was = {}, -- per eye: the lids as they were written last
		keys = {}, -- per eye: what was written last
		lid = nil, -- how far both are down in the picture
		turn = 0,
		speed = 0,
		fall = 0,
		odd = false,
		ahead = 0,
	}, Alive)
end

function Alive:Fresh()
	self.shown = nil
	self.was, self.keys, self.lid = {}, {}, nil
end

-- Writes a face into her picture: the rows it has of its own, and the plain ones where the last face had some or an eye has
-- moved since.
local function show(live: Any, plain: Any, face: Any)
	local side, last = live.side, live.shows
	live.shows = if face == plain then nil else face
	local from, to = side, 0
	if live.fresh then -- other clothes, perhaps another skin
		live.fresh = false
		from, to = 0, side
	else
		for _, one in { if face == plain then false else face, last or false } do
			if one then
				from, to = min(from, one.from), max(to, one.from + one.count)
			end
		end
		if live.low then
			from, to = min(from, live.low), max(to, live.high)
		end
	end
	live.low, live.high = nil, nil
	if to <= from then
		return
	end
	local count, pixels = to - from, face.pixels
	if from ~= face.from or count ~= face.count then
		pixels = buffer.create(count * side * 4)
		buffer.copy(pixels, 0, plain.pixels, from * side * 4, count * side * 4)
		if face ~= plain then
			buffer.copy(pixels, (face.from - from) * side * 4, face.pixels)
		end
	end
	live.image:WritePixelsBuffer(Vector2.new(0, from), Vector2.new(side, count), pixels)
end

-- How she moves, from where she was: turns, speed over the ground, how fast she falls.
function Alive:_feel(dt: number): Any
	local hero, state = self.hero, self.state
	local place = hero._place
	local last = self.last
	self.last = place
	if last and dt > 0 then
		local way = (place.Position - last.Position) / dt
		if way.Magnitude < 400 then -- else she was put somewhere
			local share = 1 - exp(-dt * 6)
			local look, before = place.LookVector, last.LookVector
			local turn = deg(
				atan2(before.Z * look.X - before.X * look.Z, before.X * look.X + before.Z * look.Z)
			) / dt
			self.speed += (Vector2.new(way.X, way.Z).Magnitude - self.speed) * share
			self.fall += (-way.Y - self.fall) * share
			self.turn += (clamp(turn, -240, 240) - self.turn) * share
		end
	end
	local mover = hero._mover
	state.look, state.held =
		hero._look_ or (hero._deed and hero._deed:Face(mover.face) or mover.face) or "neutral",
		hero._look_ ~= nil
	state.x, state.y = hero.gazeX, hero.gazeY
	state.speed, state.fall, state.turn = self.speed, self.fall, self.turn
	state.air = mover._row ~= nil and mover._row.ground == false
	state.idle = (hero.Doing or mover.name) == "stand" and self.speed < 1
	state.awake = hero.Lift
	state.spirit, state.glad = hero._spirit, hero._glad
	return state
end

-- What is being painted for a template, one thing after the other.
local function paint(template: Any, name: string)
	if template.painting then
		return
	end
	template.painting = true
	task.spawn(function()
		local rest = slices()
		local fine, problem = pcall(function()
			if template.rows[name] == nil then
				Make.rows(template, name, rest)
			end
			if template.eyes[name] == nil then
				Make.eyes(template, name, rest)
			end
		end)
		template.painting = false
		if not fine then
			-- Never again, and she keeps the face she has.
			template.rows[name] = template.rows[name] or false
			template.eyes[name] = false
			warn("Hero: the face " .. name .. " is not painted: " .. tostring(problem))
		end
	end)
end

-- One eye, if anything of it has changed.
function Alive:_write(live: Any, eye: Any, i: number, face: Any)
	local s = face
	s.lid = face.blink[i]
	local key = s.lid
	if key < 2 then
		-- Steps nobody sees are not worth a picture.
		key = floor(s.x * eye.rx + 0.5) * 7
			+ floor(s.y * eye.ry + 0.5) * 311
			+ floor(s.sx * 40) * 13007
			+ floor(s.sy * 40) * 190027
			+ floor(s.turn * 24) * 1000003
			+ floor(s.roll * 24) * 15485863
			+ floor(s.jx * eye.scale + 0.5) * 0.01
			+ floor(s.jy * eye.scale + 0.5) * 0.0007
			+ floor(s.shine * 14) * 0.13
			+ s.lid * 0.3
	end
	if self.keys[i] == key then
		return
	end
	self.keys[i] = key
	local pixels, x, y, wide, tall, now = eye:Write(s, self.was[i])
	self.was[i] = now
	live.low, live.high = min(live.low or y, y), max(live.high or 0, y + tall)
	live.image:WritePixelsBuffer(Vector2.new(x, y), Vector2.new(wide, tall), pixels)
end

function Alive:Step(dt: number)
	local hero = self.hero
	local part, template, live = hero._facePart, hero._template, hero._mask
	if not part then
		return
	end
	if hero._lookEnds and hero._time > hero._lookEnds then
		hero._look_, hero._lookEnds = nil, nil
	end
	local state = self:_feel(dt)
	local camera = Workspace.CurrentCamera
	local head = hero:Head()
	local way = if camera then camera.CFrame.Position - head.Position else Vector3.zero
	local far = way.Magnitude
	if self.shown and far > FACES * hero._k and not hero.Own then
		return -- nobody can tell from there what kind of face it is: she keeps the one she has
	end
	local eyes = template.eyes
	local now = eyes and self.shown and eyes[self.shown]
	state.pupil = now and now.pupil
	local face = self.mood:Step(dt, state)
	local name = if hero.Still then state.look else face.look

	if not live then
		-- No memory for a live picture: baked ones, a blink is one of them.
		if face.blink[1] == 2 and (name == "neutral" or name == "determined" or name == "happy") then
			name = "blink"
		end
		local baked = template.faces[name]
		if baked == nil then
			task.spawn(Make.face, template, name, slices())
		elseif baked and name ~= self.shown then
			self.shown = name
			Make.bare(part, baked)
		end
		return
	end

	local rows = template.rows
	if name ~= self.shown then
		local row = rows[name]
		if row then
			self.shown = name
			-- Both eyes come back in this frame.
			self.was, self.keys, self.lid = {}, {}, nil
			show(live, rows.neutral, row)
			Make.use(template, name)
		elseif row == nil then
			paint(template, name)
		end
	end
	if hero.Still then
		return
	end

	-- Her eyes, as long as somebody can see them.
	now = eyes[self.shown]
	local seen = far < (if hero.Own then 150 else SEEN)
		and (far < 0.1 or way.Unit:Dot(head.LookVector) > -0.25)
	if now == nil then
		if seen and self.shown then
			paint(template, self.shown)
		end
	elseif now and seen then
		self.odd = not self.odd
		local lid = face.blink[1]
		local both = lid ~= self.lid
		self.lid = lid
		if hero.Own or both or floor(hero._time * 24) ~= floor((hero._time - dt) * 24) then
			for i = 1, 2 do
				if now[i].moves and (both or (i == 1) == self.odd) then
					self:_write(live, now[i], i, face)
				end
			end
		end
	end

	-- One face after the other is painted ahead.
	if hero.Own and not hero._far and self.ahead < #QUICK and hero._time > 0.3 + self.ahead * 0.35 then
		if not template.painting then
			self.ahead += 1
			local next = QUICK[self.ahead]
			if rows[next] == nil or eyes[next] == nil then
				paint(template, next)
			end
		end
	end
end

return Alive
