--[[
	Camera: who films. The highest priority films; with nobody, the normal Roblox camera follows the player.

		local handle = camera:Take({
			name = "Flight", priority = 10, blend = 0.6,
			step = function(dt) return cframe, fov, focus, size, who end,
			subject = part | Vector3 | function() return position, size, who end,      who the picture is about
			through = function(thing) return true end,  this solid thing is seen through just now, so it is in nobody's way
			film = true,                                a written shot: the guard sets it right at once, not softly
			horizon = true | function() return bool end, the eye stays above her head, the sky line free over it (on a hill)
		})
		handle:Release(0.8)      gives it back, blending over 0.8 seconds
		handle.Filming()         Live: is it this one that films?

		step      runs every frame in stage time (0 while the picture is held), also while a higher one films.
		          It films what stands where in this frame, so move your things first: add your OnStep before you Take
		focus     what must stay in sight (Vector3). The camera then slides in front of a wall between them

		size      how tall she is whom it follows, who = her critter: the guard keeps the eye out of her fur
		camera:Solids(fn)        who knows the solid things: fn(from, way, far, fat, fn(thing, distance, broad)); nil = nobody
		camera:Blind() -> reason | nil, name          does the picture show nothing right now, and whose picture is it
		camera:Stands(at?) -> boolean                 does the camera (or this place) stand above the land? The cover waits for it
		In the open world Guard.luau has the last word over every picture: never under the ground, never inside a thing or a
		body, the subject in sight. Say your `subject`; without one it only keeps the eye out of ground and fur.

		camera:Shake(strength, where?)   0..1: trauma. Adds up, fades, stays bounded; with `where` weaker by distance
		camera:Kick({ fov = 26, roll = 6, push = 2 })   degrees, degrees, studs towards the picture; springs back
		camera:Play(track) -> handle     a prepared shot:
			{ name, priority, blend, release, hold = false,
			  { time = 0, position = where, target = where, fov = 60 },
			  { time = 2, position = where, target = where, fov = 50, curve = "inOutCubic" } }
			position and target are any place of Where.luau and are asked every frame. Without curves the camera
			flies through the keys in one smooth line; a key with a curve is reached along it, and rests.
			handle.Done   Live, true at the end; hold = true keeps the last picture until Release
		camera.look(from, at) -> CFrame  looks at a point, upright, never quite straight up or down

	A change of camera is not a crossfade of two pictures: the new one films from the first frame, plus what the old
	one was away from it, and that rest runs out to zero, keeping the speed the picture had. Heading, tilt and lean run
	out one by one, so the horizon stays level. Reduced motion: no shake, no kick, no lean.
]]

local Players = game:GetService("Players")

local Packages = game:GetService("ReplicatedStorage").Packages
local Ease = require(Packages.Ease)
local Live = require(Packages.Live)
local Spring = require(Packages.Spring)
local Trace = require(Packages.Trace)

local Guard = require(script.Parent.Guard)
local Where = require(script.Parent.Where)

local FOV = 70
local STEEPEST = math.rad(80)
local FASTEST = 200 -- studs a second that a blend takes over from the camera before
local PAST = 0.2 -- how far that speed carries, of speed * length: the highest point of the curve in _blended
local WALL = 0.7 -- radius of the ball that must fit between camera and focus
local FADE = 1.3 -- trauma a second
local SHAKE = { move = 0.8, turn = math.rad(1.6), roll = math.rad(2.6), pace = 13 }
local MOST = { fov = 32, roll = math.rad(12), push = 6 } -- of all kicks together
local KICK_SPEED, KICK_DAMPING = 2.2, 0.6
-- Speed that brings a spring at rest to a peak of 1, for the two numbers above.
local ROOT = math.sqrt(1 - KICK_DAMPING ^ 2)
local PUNCH = 2 * math.pi * KICK_SPEED * math.exp(KICK_DAMPING / ROOT * math.atan2(ROOT, KICK_DAMPING))

local ABOVE = 0.5 -- studs over the ground at least

local Camera = {}
Camera.__index = Camera

type Pose = { at: Vector3, pitch: number, yaw: number, roll: number, fov: number }

local function wrap(angle: number): number
	return (angle + math.pi) % (2 * math.pi) - math.pi
end

local function poseOf(cframe: CFrame, fov: number): Pose
	local pitch, yaw, roll = cframe:ToOrientation()
	return { at = cframe.Position, pitch = pitch, yaw = yaw, roll = roll, fov = fov }
end

local function cframeOf(pose: Pose): CFrame
	return CFrame.new(pose.at) * CFrame.fromOrientation(pose.pitch, pose.yaw, pose.roll)
end

-- a - b, and a + b * k, for all that a pose is
local function minus(a: Pose, b: Pose): Pose
	return {
		at = a.at - b.at,
		pitch = a.pitch - b.pitch,
		yaw = wrap(a.yaw - b.yaw),
		roll = wrap(a.roll - b.roll),
		fov = a.fov - b.fov,
	}
end
local function plus(a: Pose, b: Pose, k: number): Pose
	return {
		at = a.at + b.at * k,
		pitch = a.pitch + b.pitch * k,
		yaw = a.yaw + b.yaw * k,
		roll = a.roll + b.roll * k,
		fov = a.fov + b.fov * k,
	}
end
local ZERO: Pose = { at = Vector3.zero, pitch = 0, yaw = 0, roll = 0, fov = 0 }

function Camera.look(from: Vector3, at: Vector3, yaw: number?): CFrame
	local way = at - from
	local flat = math.sqrt(way.X * way.X + way.Z * way.Z)
	local heading = if flat > 0.01 then math.atan2(-way.X, -way.Z) else yaw or 0
	local tilt = math.clamp(math.atan2(way.Y, flat), -STEEPEST, STEEPEST)
	return CFrame.new(from) * CFrame.fromOrientation(tilt, heading, 0)
end

-- scene() -> what Guard asks, or nil where nobody has to watch
function Camera.new(steps: any, speed: () -> number, prefs: any, scene: (() -> any)?)
	return setmetatable({
		_steps = steps,
		_speed = speed,
		_prefs = prefs,
		_scene = scene,
		_solids = nil :: any,
		_guard = {} :: any,
		_below = nil :: any,
		_under = false,
		_shot = {} :: any,
		_takes = {}, -- highest first
		_order = 0,
		_blend = nil :: any,
		_pose = nil :: Pose?, -- what was filmed last, without shake and kicks
		_before = nil :: Pose?, -- and the picture before, with the time between them
		_gap = 0,
		_pull = 1, -- share of the way from the focus that is free
		_trauma = 0,
		_clock = 0, -- of the shake
		_fov = Spring.new(0, KICK_SPEED, KICK_DAMPING),
		_roll = Spring.new(0, KICK_SPEED, KICK_DAMPING),
		_push = Spring.new(0, KICK_SPEED, KICK_DAMPING),
		_job = nil :: any,
		_normal = nil :: any, -- { zoom, fov } of the Roblox camera while somebody films
		_wrote = nil :: any, -- what we left in the normal camera: { cframe, fov, clean }
	}, Camera)
end

-- The job runs only while there is something to film or to shake. Taking the camera moves it to the end of the
-- line, behind everything that moves things.
function Camera:_wake(last: boolean?)
	if self._job and last then
		self._job:Disconnect()
		self._job = nil
	end
	if not self._job then
		self._job = self._steps:Add(function(dt)
			self:_step(dt)
		end, { name = "Stage.Camera" })
	end
end

-- ─── Who films ──────────────────────────────────────────────────────────────────────

local function root(): BasePart?
	local character = (Players.LocalPlayer :: any).Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

-- The way back: behind the player, where the Roblox camera will take over.
local function homeStep(self: any): () -> (CFrame?, number, Vector3?)
	local pose = self._pose
	local yaw = pose.yaw
	local pitch = math.clamp(pose.pitch, math.rad(-35), math.rad(-8))
	local normal = self._normal
	return function()
		local part = root()
		if not part then
			return nil, normal.fov
		end
		local focus = part.Position + Vector3.yAxis * 1.5
		local turn = CFrame.fromOrientation(pitch, yaw, 0)
		return CFrame.new(focus - turn.LookVector * normal.zoom) * turn, normal.fov, focus
	end
end

-- Somebody else films from now on, `seconds` until it is all theirs.
-- With reduced motion nobody flies: it is a cut, and the first picture comes out of a short shade (Soften, Stage/init).
function Camera:_cut(seconds: number)
	local flies = self._pose and seconds > 0
	if flies and not self._prefs.Motion() then
		flies = false
		if self.Soften then
			self.Soften()
		end
	end
	if flies then
		local speed = if self._before and self._gap > 0
			then plus(ZERO, minus(self._pose, self._before), 1 / self._gap)
			else ZERO
		self._blend = { length = seconds, time = 0, from = self._pose, speed = speed, frame = 0 }
	else
		self._blend = nil
		self._guard = {} -- a cut: right from the first picture on
	end
end

function Camera:Solids(fn: any?)
	self._solids = fn
end

-- fn(x, z, more?) -> the lowest an eye may be there, or nil: things have a black line around them, and nobody looks out of it.
function Camera:Ink(fn: any?)
	self._ink = fn
end

-- fn() -> nil | height(x, z): she is in a burrow, a cave or a dream, and the ground there is another one than that of the land. Without it
-- the guard lifts the eye of whoever sits 240 studs below a meadow up into the grass (first play in Studio, 25 Dec 2026).
function Camera:Below(fn: any?)
	self._below = fn
end

function Camera:_asks(): any
	local scene = self._scene and self._scene()
	if scene then
		local below = self._below and self._below()
		if below then
			scene.height = below
		end
		if (below ~= nil) ~= self._under then
			self._under = below ~= nil
			self._guard = {} -- another world is a cut: nothing of the old one is waited out
		end
		scene.cast, scene.ink = self._solids, self._ink
	end
	return scene
end

-- The last word (Guard.luau).
function Camera:_guarded(
	top: any,
	clean: CFrame,
	fov: number,
	dt: number,
	focus: Vector3?,
	size: number?,
	who: any
): CFrame
	local shot = self._shot
	shot.name, shot.film, shot.subject, shot.size, shot.who = top.name, top.film, focus, size, who
	local subject = top.subject
	if type(subject) == "function" then
		shot.subject, shot.size, shot.who = subject()
	elseif typeof(subject) == "Vector3" then
		shot.subject = subject
	elseif subject then
		shot.subject, shot.size = subject.Position, subject.Size.Y
	end
	-- Things only for who says its subject: a camera that gives nothing but a focus finds its own way round them.
	shot.things, shot.through, shot.bodies = subject ~= nil, top.through, top.bodies
	shot.horizon = if type(top.horizon) == "function" then top.horizon() else top.horizon
	local scene = self:_asks()
	return if scene then Guard.step(self._guard, scene, shot, clean, fov, dt) else clean
end

-- Does the camera (or this place) stand above the land? Where there is no land, always.
function Camera:Stands(at: Vector3?): boolean
	local scene = self:_asks()
	if not scene or not scene.height then
		return true
	end
	local eye = at or workspace.CurrentCamera.CFrame.Position
	local ground = scene.height(eye.X, eye.Z)
	return ground == nil or eye.Y > ground + ABOVE
end

function Camera:Blind(): (string?, string?)
	local top, scene = self:_top(), self:_asks()
	if not top or not scene then
		return nil, nil
	end
	local camera = workspace.CurrentCamera
	local view = camera.ViewportSize
	return Guard.blind(scene, self._shot, camera.CFrame, camera.FieldOfView, view.X / math.max(view.Y, 1)),
		top.name
end

function Camera:_top(): any
	return self._takes[1] or self._home
end

function Camera:Take(options: any): any
	assert(type(options.step) == "function", "Camera:Take needs step = function(dt) return cframe, fov end")
	local camera = workspace.CurrentCamera
	self._order += 1
	local take = {
		name = options.name or "?",
		priority = options.priority or 0,
		order = self._order,
		step = options.step,
		subject = options.subject,
		through = options.through,
		bodies = options.bodies,
		horizon = options.horizon,
		film = if options.film ~= nil then options.film else (options.priority or 0) >= 40,
		Filming = Live.Value(false),
	}
	if not self._normal then
		local part = root()
		local clean = if self._wrote and camera.CFrame == self._wrote.cframe then self._wrote.clean else nil
		self._normal = {
			zoom = if part
				then math.clamp((camera.CFrame.Position - part.Position).Magnitude, 6, 20)
				else 12.5,
			fov = if clean then clean.fov else camera.FieldOfView,
		}
		self._pose = poseOf(if clean then clean.cframe else camera.CFrame, self._normal.fov)
		self._before = nil
		self._wrote = nil
	end
	local top = self:_top()
	table.insert(self._takes, take)
	table.sort(self._takes, function(a, b)
		return if a.priority ~= b.priority then a.priority > b.priority else a.order > b.order
	end)
	if self:_top() ~= top then
		self._home = nil
		self:_cut(options.blend or 0.5)
	end
	self:_wake(true)
	self:_filming()

	local handle: any = { Filming = take.Filming }
	function handle.Release(_, blend: number?)
		local index = table.find(self._takes, take)
		if not index then
			return
		end
		table.remove(self._takes, index)
		if index == 1 then
			if #self._takes == 0 then
				self._home = { step = homeStep(self), home = true }
			end
			self:_cut(blend or 0.5)
		end
		self:_wake()
		self:_filming()
	end
	function handle.Destroy()
		handle:Release()
	end
	return handle
end

function Camera:_filming()
	for index, take in self._takes do
		local on = index == 1
		if take.on ~= on then
			take.on = on
			take.Filming(on)
		end
	end
end

-- ─── Shake and kicks ────────────────────────────────────────────────────────────────

function Camera:Shake(strength: number, where: any?)
	if not self._prefs.Motion() then
		return
	end
	if where then
		strength /= 1 + (Where.distance(where) / 70) ^ 2
	end
	if strength > 0.02 then
		self._trauma = math.min(1, self._trauma + strength)
		self:_wake()
	end
end

function Camera:Kick(kick: { fov: number?, roll: number?, push: number? })
	if not self._prefs.Motion() then
		return
	end
	self._fov:Kick((kick.fov or 0) * PUNCH)
	self._roll:Kick(math.rad(kick.roll or 0) * PUNCH)
	self._push:Kick((kick.push or 0) * PUNCH)
	self:_wake()
end

local function spring(it: any, dt: number, most: number): number
	it:Step(dt)
	if math.abs(it.Position) > most then
		it.Position = math.clamp(it.Position, -most, most)
		it.Velocity *= 0.5
	end
	if math.abs(it.Position) < 1e-3 and math.abs(it.Velocity) < 1e-2 then
		it:Set(0)
	end
	return it.Position
end

-- What is added to a clean picture right now, or nil when it is at rest.
function Camera:_shaken(dt: number, turns: boolean): (CFrame?, number)
	if not self._prefs.Motion() then
		self._trauma = 0
		self._fov:Set(0)
		self._roll:Set(0)
		self._push:Set(0)
		return nil, 0
	end
	self._trauma = math.max(0, self._trauma - FADE * dt)
	self._clock += dt
	local fov = spring(self._fov, dt, MOST.fov)
	local roll = spring(self._roll, dt, MOST.roll)
	local push = spring(self._push, dt, MOST.push)
	if self._trauma == 0 and fov == 0 and roll == 0 and push == 0 then
		return nil, 0
	end
	local strong = self._trauma ^ 2
	local t = self._clock * SHAKE.pace
	local function noise(row: number): number
		return math.clamp(math.noise(t, row * 17.31, 0.5) * 2, -1, 1) * strong
	end
	local turn = if turns then SHAKE.turn else 0
	return CFrame.new(noise(1) * SHAKE.move, noise(2) * SHAKE.move, -push) * CFrame.fromOrientation(
		noise(3) * turn,
		noise(4) * turn,
		noise(5) * SHAKE.roll + roll
	),
		fov
end

-- ─── Every frame ────────────────────────────────────────────────────────────────────

-- The old picture runs out: h0 falls from 1 to 0, h1 carries on its speed; both arrive at rest.
function Camera:_blended(pose: Pose, dt: number): Pose
	local blend = self._blend
	blend.time += dt
	blend.frame += 1
	if blend.frame == 1 then
		-- Where the old camera would have been in this frame, seen from the new one.
		blend.rest = minus(plus(blend.from, blend.speed, dt), pose)
		blend.time = 0
	elseif blend.frame == 2 and dt > 0 then
		local own = plus(ZERO, minus(pose, blend.first), 1 / dt)
		local rest = minus(blend.speed, own)
		rest.yaw = blend.speed.yaw - own.yaw
		if rest.at.Magnitude > FASTEST then
			rest.at = rest.at.Unit * FASTEST
		end
		-- A camera that fell must not swing on through the ground: it sinks at most 40 percent of the way, or 4 studs.
		local fall = math.max(4, blend.rest.at.Magnitude * 0.4) / (PAST * blend.length)
		rest.at = Vector3.new(rest.at.X, math.max(rest.at.Y, -fall), rest.at.Z)
		for _, key in { "pitch", "yaw", "roll" } do
			(rest :: any)[key] = math.clamp((rest :: any)[key], -4, 4)
		end
		blend.fade = rest
	elseif blend.frame == 2 then
		blend.frame = 1 -- the picture is held
		return plus(pose, blend.rest, 1)
	end
	blend.first = pose
	local u = blend.time / blend.length
	if u >= 1 then
		self._blend = nil
		return pose
	end
	local u3 = u * u * u
	local result = plus(pose, blend.rest, 1 - u3 * (10 - 15 * u + 6 * u * u))
	if blend.fade then
		result = plus(result, blend.fade, blend.length * (u - u3 * (6 - 8 * u + 3 * u * u)))
	end
	return result
end

local params: RaycastParams

-- Slides towards the focus when something solid is in the way: in at once, out slowly.
function Camera:_clear(pose: Pose, focus: Vector3, dt: number): Vector3
	if not params then
		params = RaycastParams.new()
		params.RespectCanCollide = true
		params.FilterType = Enum.RaycastFilterType.Exclude
	end
	local character = (Players.LocalPlayer :: any).Character
	params.FilterDescendantsInstances = if character then { character } else {}
	local way = pose.at - focus
	local distance = way.Magnitude
	if distance < 1 then
		return pose.at
	end
	local hit = workspace:Spherecast(focus, WALL, way, params)
	local free = if hit then math.clamp((hit :: any).Distance / distance, 0.08, 1) else 1
	self._pull = if free < self._pull
		then free
		else math.min(free, self._pull + dt * math.max(0.3, (1 - self._pull) * 3))
	return focus + way * self._pull
end

function Camera:_step(real: number)
	local dt = real * self._speed()
	local camera = workspace.CurrentCamera
	local top = self:_top()
	if not top then
		return self:_onNormal(camera, dt)
	end

	local cframe, fov, focus, size, who
	for _, take in table.clone(self._takes) do
		local ok, a, b, c, d, e = xpcall(take.step, Trace, dt)
		if not ok then
			error(string.format("camera %s: %s", take.name, tostring(a)), 0)
		end
		if take == top then
			cframe, fov, focus, size, who = a, b, c, d, e
		end
	end
	local held = false
	if top.home then
		cframe, fov, focus = top.step()
		if cframe and not self:Stands(cframe.Position) then
			-- Whoever filmed has let go and the player is still under the land (he waits there until he is put somewhere):
			-- the last picture stays until there is something to see. Bus 3 showed the land from below for 16 seconds.
			cframe, focus, held = nil, nil, true
		end
	end
	local done = top.home and not held and (self._blend == nil or cframe == nil)

	local pose: Pose
	if cframe then
		pose = poseOf(cframe, fov or FOV)
		if not self._prefs.Motion() then
			pose.roll = 0
		end
		if self._blend then
			pose = self:_blended(pose, dt)
			done = top.home and self._blend == nil
		end
	else
		pose = self._pose or poseOf(camera.CFrame, camera.FieldOfView)
		if top.home and not held then
			pose.fov = self._normal.fov
		end
	end
	if dt > 0 then
		self._before, self._gap = self._pose, dt
	end
	self._pose = pose

	local clean = cframeOf(pose)
	if focus then
		clean = clean.Rotation + self:_clear(pose, focus, dt)
	else
		self._pull = 1
	end
	if not top.home and cframe then
		clean = self:_guarded(top, clean, pose.fov, dt, focus, size, who)
	end
	if done then
		self._home, self._normal, self._pose, self._before, self._blend = nil, nil, nil, nil, nil
		self._pull = 1
	end
	local shaken, extra = self:_shaken(dt, true)
	local kind = if done then Enum.CameraType.Custom else Enum.CameraType.Scriptable
	if camera.CameraType ~= kind then
		camera.CameraType = kind
	end
	camera.CFrame = if shaken then clean * shaken else clean
	camera.Focus = CFrame.new(focus or clean * Vector3.new(0, 0, -20))
	camera.FieldOfView = math.clamp(pose.fov + extra, 20, 115)
end

-- Nobody films: only shake and kicks on top of the Roblox camera. It reads its heading from the last picture, so
-- that is never touched, only place, lean and lens.
function Camera:_onNormal(camera: any, dt: number)
	local wrote = self._wrote
	local untouched = wrote and camera.CFrame == wrote.cframe
	local clean = {
		cframe = if untouched then wrote.clean.cframe else camera.CFrame,
		fov = if wrote then wrote.clean.fov else camera.FieldOfView,
	}
	local shaken, extra = self:_shaken(dt, false)
	if not shaken then
		if wrote then
			camera.FieldOfView = clean.fov
			if untouched then
				camera.CFrame = clean.cframe
			end
		end
		self._wrote = nil
		self._job:Disconnect()
		self._job = nil
		return
	end
	camera.CFrame = clean.cframe * shaken
	camera.FieldOfView = math.clamp(clean.fov + extra, 20, 115)
	self._wrote = { cframe = camera.CFrame, clean = clean }
end

-- ─── Prepared shots ─────────────────────────────────────────────────────────────────

-- The value of a list of keys at a time: a smooth line through all of them (cubic Hermite, the speed at a key is the
-- mean over its neighbours), or a curve into a key that has one. get(key) gives the value of a key now.
local function along(keys: { any }, time: number, get: (any) -> any): any
	local count = #keys
	if time <= keys[1].time then
		return get(keys[1])
	end
	if time >= keys[count].time then
		return get(keys[count])
	end
	local i = 1
	while time >= keys[i + 1].time do
		i += 1
	end
	local a, b = keys[i], keys[i + 1]
	local span = b.time - a.time
	local u = (time - a.time) / span
	local from, to = get(a), get(b)
	if b.curve then
		return Ease.lerp(from, to, (Ease :: any)[b.curve](u))
	end
	local function speed(index: number): any
		if index == 1 or index == count or keys[index].curve or keys[index + 1].curve then
			return from * 0
		end
		return (get(keys[index + 1]) - get(keys[index - 1]))
			* (1 / (keys[index + 1].time - keys[index - 1].time))
	end
	local u2, u3 = u * u, u * u * u
	return from * (2 * u3 - 3 * u2 + 1)
		+ to * (3 * u2 - 2 * u3)
		+ speed(i) * ((u3 - 2 * u2 + u) * span)
		+ speed(i + 1) * ((u3 - u2) * span)
end

function Camera:Play(track: any): any
	local keys = {}
	for index, key in ipairs(track) do
		assert(index == 1 or key.time > track[index - 1].time, "Camera:Play: keys in order of time")
		keys[index] = key
	end
	assert(#keys > 0, "Camera:Play needs at least one key")
	local time, over = 0, false
	local length = keys[#keys].time
	local heading: number? = nil
	local done = Live.Value(false)
	local handle: any
	local function position(key: any): Vector3
		return Where.position(key.position)
	end
	local function target(key: any): Vector3
		return Where.position(key.target)
	end
	local function fov(key: any): number
		return key.fov or FOV
	end
	handle = self:Take({
		name = track.name or "Track",
		priority = track.priority or 50,
		blend = track.blend,
		step = function(dt)
			time += dt
			local at = along(keys, time, target)
			local cframe = Camera.look(along(keys, time, position), at, heading)
			local _, yaw = cframe:ToOrientation()
			heading = yaw
			if time >= length and not over then
				over = true
				task.defer(function()
					if not track.hold then
						handle:Release(track.release)
					end
					done(true)
				end)
			end
			return cframe, along(keys, time, fov), at
		end,
	})
	handle.Done = done
	return handle
end

return Camera
