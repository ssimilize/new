--# selene: allow(mixed_table)
--[[
	Film: a fashion show of sixteen seconds, cut to the music, for whoever keeps the screen running. Out of Gulp's mouth, down
	its tongue, the shoes, the face, the back with its wings, eight beats of her dance, a leap, and the picture for the cover.

		local film = Film.new(ctx, room, look, { done })      look = the look she wears (shared/Look); done() at the end
		film:Step(dt)                      the room asks it every frame: room.director = film
		film.place, film.floor             where she is, in the space of the stage, and how high the floor is there
		film.eye, film.lens                the camera, in the same space
		film.Title                         true as soon as her name belongs on the picture
		film:Skip()                        goes to the last picture
		film:Stop()                        lets her go: she stands where she always stands
		Film.floor(z)                      how high tongue and stage are, z studs before the middle

	All times are beats (120 a minute) from the next bar of the music on.
]]

local V3 = Vector3.new
local FRONT = CFrame.Angles(0, math.pi, 0)
local exp, sin, cos, rad, clamp = math.exp, math.sin, math.cos, math.rad, math.clamp

local Film = {}
Film.__index = Film

-- The tongue comes out of the mouth, falls to the floor and lies on it to its tip (shared/Kit, gulp_tongue).
function Film.floor(z: number): number
	local along = z + 4.4
	if along > 11.5 then
		return 0.05
	end
	local high = if along < 2 then 2.55 else 0.42 + 2.13 * exp(-((along - 2) ^ 2) * 0.55)
	return high + 0.16 - math.max(0, along - 10.6) * 0.55
end

local GOES = 6 -- where her walk ends
local END = 32

-- { from beat, to beat, camera at the start { where, looks at, lens }, camera at the end; with = it goes along with her }
local CUTS = {
	{ 0, 3, { V3(1.2, 1.5, 21), V3(0, 4.6, 0), 40 }, { V3(0.6, 1.3, 17), V3(0, 4.2, 0), 38 } },
	{
		3,
		5,
		{ V3(3.6, 0.5, 3.4), V3(0, 0.75, 0.4), 34 },
		{ V3(3.2, 0.9, 4.4), V3(0, 1.1, 0.4), 34 },
		with = true,
	},
	{
		5,
		8,
		{ V3(-3.4, 2.2, 9.4), V3(0, 3.1, 0), 38 },
		{ V3(-1.2, 3.2, 8.6), V3(0, 3.4, 0), 38 },
		with = true,
	},
	{
		8,
		12,
		{ V3(2.1, 3.5, 6.2), V3(0, 3.7, 0), 32 },
		{ V3(-1.3, 3.75, 5), V3(0, 3.8, 0), 30 },
		with = true,
	},
	{
		12,
		16,
		{ V3(0.8, 0.9, 12), V3(0, 2.4, 0), 40 },
		{ V3(-0.8, 4.3, 13.4), V3(0, 3.2, 0), 40 },
		with = true,
	},
	{ 16, 20, { V3(0, 2.4, 13), V3(0, 3, 0), 38 }, { V3(-4.4, 2, 11.6), V3(0, 3, 0), 38 }, with = true },
	{ 20, 24, { V3(4.6, 1, 9.8), V3(0, 3.1, 0), 44 }, { V3(1, 1.2, 10), V3(0, 3.1, 0), 42 }, with = true },
	{
		24,
		27,
		{ V3(-1.4, 0.7, 9), V3(0, 3.4, 0), 47 },
		{ V3(-0.8, 0.6, 10), V3(0, 4.3, 0), 49 },
		with = true,
	},
	{
		27,
		END,
		{ V3(0.4, 2.4, 12), V3(0, 2.7, 0), 40 },
		{ V3(0, 2.6, 10.8), V3(0, 2.65, 0), 40 },
		with = true,
	},
}

-- { beat, pose or scene, face?, seconds? }
local ACTS = {
	{ 0, "walk", "smug" },
	{ 6.4, "stand", "smug" },
	{ 7, "flex", "determined", 0.6 },
	{ 8, "stand", "happy" },
	{ 9.4, "wave", "wink", 0.8 },
	{ 12, "tryback" },
	{ 16, "dance", "joy" },
	{ 24, "ready", "determined" },
	{ 25, "leap", "joy" },
	{ 27, "last", "joy" },
}

local function ease(u: number): number
	return u * u * (3 - 2 * u)
end

function Film.new(ctx: any, room: any, look: any, options: any?): any
	local o = options or {}
	local self: any = setmetatable({
		ctx = ctx,
		room = room,
		hero = room.Hero,
		look = look,
		done = o.done,
		began = math.ceil(ctx.Stage.Beat() / 4) * 4,
		beat = -4,
		act = 0,
		at = -4.2,
		yaw = 0,
		place = CFrame.new(0, Film.floor(-4.2), -4.2) * FRONT,
		floor = Film.floor(-4.2),
		eye = CFrame.lookAt(CUTS[1][3][1], CUTS[1][3][2]),
		lens = CUTS[1][3][3],
		Title = false,
	}, Film)
	self.dance = look.wear.dance or "starshuffle"
	self.last = look.wear.pose or "victory"
	room.gulp.jawTo = -0.9 -- wide open
	return self
end

function Film:_does(row: any)
	local room, stage = self.room, self.ctx.Stage
	local name = row[2]
	if name == "dance" then
		name = self.dance
	elseif name == "last" then
		name = self.last
	end
	room:Pose(name, row[3], row[4] or 60)
	local middle = self.hero:Middle().Position
	if row[2] == "tryback" then
		room.gulp.jawTo = 0
		stage.Sound:Play("whoosh")
	elseif row[2] == "leap" then
		stage.Fx:Burst("rare", middle, { size = 1 })
		stage.Sound:Play("jump")
	elseif row[2] == "last" then
		-- The picture for the cover: a flash, everybody shouts.
		self.Title = true
		stage.Light:Push("flash", { exposure = 1.4 }, 0.02):Release(0.45)
		stage.Fx:Burst("legendary", middle, { size = 1 })
		stage.Sound:Play("legendary")
		stage.Buzz("heavy")
		room:Love()
	end
end

function Film:Step(dt: number)
	local beat = if self.held then self.beat + dt * 2 else self.ctx.Stage.Beat() - self.began
	self.beat = math.min(beat, END + 8)
	beat = math.max(0, beat)
	-- Down the tongue, a step on every beat.
	local before = self.at
	self.at = -4.2 + (GOES + 4.2) * clamp(beat / 6.4, 0, 1)
	local mover = self.hero._mover
	mover.Speed = if beat < 6.4 and dt > 0 then (self.at - before) / dt else nil
	while ACTS[self.act + 1] and beat >= ACTS[self.act + 1][1] do
		self.act += 1
		self:_does(ACTS[self.act])
	end
	-- She turns her back for her wings, and round again in time.
	local turn = if beat >= 12 and beat < 16
		then 160 * ease(clamp((beat - 12) / 0.9, 0, 1))
		elseif beat >= 16 then 360
		else 0
	if beat >= 15 and beat < 16 then
		turn = 160 + 200 * ease(beat - 15)
	end
	self.floor = Film.floor(self.at)
	self.place = CFrame.new(0, self.floor, self.at) * FRONT * CFrame.Angles(0, rad(turn), 0)
	self.back = beat >= 12 and beat < 15.4
	-- The camera
	local cut = CUTS[#CUTS]
	for _, one in CUTS do
		if beat >= one[1] and beat < one[2] then
			cut = one
			break
		end
	end
	local u = clamp((beat - cut[1]) / (cut[2] - cut[1]), 0, 1)
	u = if cut == CUTS[#CUTS] then 1 - (1 - u) ^ 3 else u * 0.7 + ease(u) * 0.3
	local from, to = cut[3], cut[4]
	local where, sees = from[1]:Lerp(to[1], u), from[2]:Lerp(to[2], u)
	local lens = from[3] + (to[3] - from[3]) * u
	if cut.with then
		local her = V3(0, self.floor - 0.4, self.at)
		where, sees = where + her, sees + her
	end
	-- A hand holds it: it breathes, and in the dance it nods with the beat.
	local time = beat * 0.5
	where += V3(sin(time * 1.3) * 0.05, sin(time * 1.9 + 1) * 0.04, 0)
	if beat >= 16 and beat < 24 then
		lens *= 1 - 0.035 * exp(-(beat % 1) * 4)
	end
	local camera = workspace.CurrentCamera
	local size = if camera then camera.ViewportSize else Vector2.new(568, 320)
	lens *= math.max(1, math.min(1.5, 1.6 / (size.X / math.max(1, size.Y)))) -- a tall screen sees as much of her
	self.eye = CFrame.lookAt(where, sees)
		* CFrame.Angles(0, 0, rad(if beat >= 24 and beat < 27 then -5 else cos(time) * 0.5))
	self.lens = lens
	if beat >= END and self.done then
		local done = self.done
		self.done = nil
		done()
	end
end

function Film:Skip()
	if self.beat < 27 then
		self.held, self.beat = true, 27
		self.act = #ACTS - 1
	end
end

function Film:Stop()
	self.hero._mover.Speed = nil
	self.room.gulp.jawTo = 0
	self.room:Pose(nil, "happy", 1)
end

Film.CUTS, Film.ACTS, Film.END = CUTS, ACTS, END
Film.Seconds = END / 2

return Film
