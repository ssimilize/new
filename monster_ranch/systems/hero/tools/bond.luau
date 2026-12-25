--!native
--!optimize 2
--[[
	Hero and monster together, in seconds and without a browser: her real shape, fur map and movement (Kit), his real ride
	(core/client/Hero/Ride). For looking at a pose, a pop, a gallop while it is being made; the last word has tools/shot.py.

		lune run systems/hero/tools/bond seats <line,line|all> <size 0..3> [out] [yaw]       everybody sits still
		lune run systems/hero/tools/bond film <line> "<script>" [pictures] [yaw] [out] [zoom]
			script: size:0..3  go:<share of its speed>  turn:<radians a second>  jump:<studs>  pop:<row>  at:<ahead,right,up>  do:<deed>  is:<climbs glides swims ducks no>  mood:<won lost>  calm:<so long it has stood still>  and seconds as numbers:
			"size:0 0.6 go:1 1.2 size:1 2 jump:9 1.2 go:0 1"
		                off:1  she gets off  on:1  and up again  walk:<studs a second>  brow:<studs high>  over the brow
		                of a hill with what she has on her back (HERO=storm: wings; BY=cape|umbrella|leaf)
		TRACE=1 .. film ..      only the numbers, light enough to run beside everything
		lune run systems/hero/tools/bond hold <line> "<deed> seconds <deed> seconds .." [pictures] [yaw] [out] [zoom]
			a kitten in her arms, she stands on the ground: "hold 1 holdrub 1.5 holdsneeze 2"
			POSE=sit: she sits on the ground instead
		lune run systems/hero/tools/bond fond <line> <size 0..3> "<scene or deed> seconds .." [pictures] [yaw] [out] [zoom]
			on her own feet beside it, as near as her hands are long (tools/flank first): "beckon 1.3 nosehorse 1.35 fondhorse 3"
			FROM=<degrees from its nose over its right>: where she stands (default 25)
	HERO=<look> (default storm; born12 = whom the dice of user 12 make), ONLY=hero hides the monster: can one tell from him alone what he rides?
	yaw: 180 from the front, 90 from her right side, 0 from behind. Pictures land in build/shots/<out>.png
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Loader = require("../../../scripts/runtime/Loader")
local png = require("./png")

local V3, CFrame = roblox.Vector3, require("../../../scripts/runtime/FixedCFrame")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Bodies = require("./bodies")
local Canvas = require("./canvas")
local Wear = Loader.get("Packages.Wear")
local Fur = Loader.get("ClientCore.Hero.Fur")
local Ride = Loader.get("ClientCore.Hero.Ride")
local Deed = Loader.get("ClientCore.Hero.Deed")
local Feet = Loader.get("ClientCore.Hero.Feet")
local Forms = Loader.get("ClientCore.Critters.Kit.Forms")
local Player = Loader.get("ClientCore.Critters.Kit.Player")
local Solver = Loader.get("ClientCore.Critters.Kit.Solver")(CFrame, V3)
local Stunts = Loader.get("ClientCore.Critters.Stunts")
local SIZES = Loader.get("Content.Big").SIZES
local Figure = Wear.Figure
local rad = math.rad

-- ─── The hero ────────────────────────────────────────────────────────────────────────

local systems = {}
for _, folder in fs.readDir("systems") do
	if string.sub(folder, 1, 4) == "hero" and fs.isDir("systems/" .. folder .. "/src/shared/Wear") then
		table.insert(systems, folder)
	end
end
table.sort(systems)
local function piece(path: string): any
	for _, system in systems do
		if fs.isFile("systems/" .. system .. "/src/shared/Wear/" .. path .. ".luau") then
			local name = string.gsub("_" .. system, "_(%l)", string.upper)
			return Loader.get("Systems." .. name .. ".Wear." .. string.gsub(path, "/", "."))
		end
	end
	error("no system hero* has a piece " .. path, 0)
end
local wanted = process.env.HERO or "storm"
local look = Loader.get("Systems.Hero.Looks")[wanted]
local born = string.match(wanted, "^born(%d+)$")
if born then
	local Look = Loader.get("Systems.HeroStudio.Look")
	look = Look.dress(Look.born(tonumber(born)))
end
if not look then
	for _, system in systems do
		if fs.isFile("systems/" .. system .. "/preview/looks/" .. wanted .. ".luau") then
			look = require("../../" .. system .. "/preview/looks/" .. wanted)(
				Wear,
				piece,
				Loader.get("Systems.Hero.Looks")
			)
			break
		end
	end
end
local hero = Wear.dress(look, piece, false, 256)
local painted, faces = {}, {}

local function pictures(face: any): (any) -> buffer?
	return function(group)
		if group.name == "face" then
			local which = face or "neutral"
			faces[which] = faces[which] or Wear.Face.paint(hero.face, which, 256)
			return faces[which]
		elseif group.sheet then
			local one = painted[group.sheet]
			if not one then
				one = hero.sheets[group.sheet]:Paint(function(value)
					return value // 65536 / 255, value // 256 % 256 / 255, value % 256 / 255
				end, function() end)
				painted[group.sheet] = one
			end
			return one
		end
		return nil
	end
end

-- ─── The monster: what Critters gives, as far as Ride asks for it ────────────────────

local Beast = {}
Beast.__index = Beast

local shapes = {}
local function shape(line: string, size: number): any
	local stage = size + 1
	while stage > 1 and not Bodies.rig(line, stage) do
		stage -= 1
	end
	local key = line .. stage
	local one = shapes[key]
	if not one then
		local rig = Bodies.rig(line, stage)
		local solver = Forms.tune(Solver.new(rig), rig.form)
		solver.back = Forms.back(rig.form) or rig.marks.back[2]
		local index, p = {}, {}
		for i, bone in rig.bones do
			index[bone.name], p[i] = i, V3.new(bone.at[1], bone.at[2], bone.at[3])
		end
		one = {
			rig = rig,
			solver = solver,
			index = index,
			p = p,
			parts = Bodies.parts(line, stage),
			clips = Stunts.clips(Forms.clips(rig.form, rig), solver, rig.outline),
		}
		shapes[key] = one
	end
	return one
end

function Beast.new(line: string, size: number): any
	local self = setmetatable({
		line = line,
		place = CFrame.new(),
		speed = 0,
		turn = 0,
		body = { scale = V3.new(1, 1, 1), at = {} },
	}, Beast)
	self:Size(size, true)
	return self
end

function Beast:Size(size: number, now: boolean?)
	self.size = size
	self.shape = shape(self.line, size)
	local s = self.shape
	self.body.rig = { index = s.index, p = s.p, head = s.index.head, core = {} }
	self.goal = SIZES[size + 1].studs
	if now then
		self.k = self.goal
	end
	self.player = Player.new(s.solver, s.clips, { seed = 5 })
	self.player.life, self.player.calm = Forms.life(s.rig.form), Forms.calm(s.rig.form)
	table.clear(s.solver.state)
	self.home = V3.zero
end

function Beast:Step(dt: number, moved: any)
	self.k += (self.goal - self.k) * (1 - math.exp(-dt * 11))
	local s, k = self.shape, self.k
	local pace = (3 / k) ^ 0.5 -- a big one is slow
	self.home += moved / k
	self.player:Move(self.speed / (s.solver.leg * k * pace), math.deg(self.turn) / pace)
	local home = self.place.Rotation + self.home
	s.solver.floor = if self.air then self.home.Y - 4 else nil
	self.player:Step(dt * pace, home)
	local back = home:Inverse()
	local bones = {}
	for i, bone in s.rig.bones do
		bones[i] = back * s.solver.M[bone.name]
	end
	self.bones = bones
	self.body.at, self.body.k, self.body.body = bones, k, CFrame.new()
	self.body.scale = V3.new(1, 1, 1)
end

-- Pose.on takes the bone's frame as it is here: at the joint, turned; the rest places are in rig.p.

-- ─── Both, moved ─────────────────────────────────────────────────────────────────────

local function pair(line: string, size: number): any
	local mover = Wear.Poses.new("stand")
	return {
		beast = Beast.new(line, size),
		mover = mover,
		ride = Ride.new(mover, { seed = tonumber(process.env.SEED) or 3 }),
		sway = Wear.Sway.new(hero.chains),
		deed = Deed.new({
			-- what the game makes of light, here only lines and a ball
			Set = function(rope, points, strength, ball, size)
				rope.points, rope.strength, rope.ball, rope.size = points, strength, ball, size
			end,
		}),
		k = SIZES[size + 1].hero,
		y = 0,
		vy = 0,
		go = 0,
		mood = Wear.Mood.new(3),
		pride = 0,
		out = Figure.rest(),
	}
end

local MOUNT = require("../../mount/src/shared/Config").FOOT

-- The hero as far as Feet asks for her.
local function feet(p: any): any
	return Feet.new({
		_mover = p.mover,
		_k = p.k,
		_look = if process.env.BY then { pieces = { process.env.BY .. "/some" } } else look,
		Wind = function(_, way)
			p.wind = way
		end,
	})
end

-- Where Mount would have her on her own feet.
local function strolls(p: any, dt: number): (CFrame, string, number)
	local foot = p.foot
	local open = p.feet.Open
	local want = if foot.air and open then 34 elseif foot.air then foot.speed else p.walk or 0
	foot.speed += (want - foot.speed) * (1 - math.exp(
		-dt * (if foot.air then 1.6 elseif want == 0 then 9 else 7)
	))
	foot.turn += ((p.turn or 0) - foot.turn) * (1 - math.exp(-dt * 5))
	p.stand *= CFrame.Angles(0, foot.turn * dt, 0)
	local at = p.stand.Position + p.stand.LookVector * foot.speed * dt
	if foot.air then
		-- As Mount does it: Motion, Config.FOOT.
		at += p.aside * dt
		p.aside *= math.exp(-dt * 1.2)
		local g = 140 * (if foot.vy > 0 then 1 elseif open then 0.35 else 1.25)
		foot.vy = math.max(foot.vy - g * dt, if open then -MOUNT.glide.fall[1] else -MOUNT.feel.fall)
		foot.glides = p.sails and foot.vy < 0
		at += V3.new(0, foot.vy * dt, 0)
		if at.Y <= 0 then
			at = V3.new(at.X, 0, at.Z)
			foot.air = false
			p.mover:Press(math.clamp((-foot.vy - 10) / 60, 0.15, 1.05))
			foot.vy = 0
		end
	end
	p.stand = p.stand.Rotation + at
	local flat = foot.speed
	if foot.air then
		return p.stand, if foot.vy > -26 then "hop" else "fall", 1
	end
	return p.stand, if flat > 8.5 then "run" elseif flat > 1.2 then "walk" else "stand", 1
end

local function step(p: any, dt: number)
	local beast = p.beast
	local rule = SIZES[beast.size + 1]
	beast.speed += (p.go * rule.speed - beast.speed) * (1 - math.exp(-dt * (if p.go == 0 then 9 else 3)))
	beast.turn += ((p.turn or 0) - beast.turn) * (1 - math.exp(-dt * 5))
	local was = beast.place.Position
	beast.place *= CFrame.Angles(0, beast.turn * dt, 0)
	local at = was + beast.place.LookVector * beast.speed * dt
	if p.air then
		p.vy -= 190 * dt
		p.y += p.vy * dt
		if p.y <= 0 then
			p.y, p.vy, p.air = 0, 0, false
		end
	end
	beast.air = p.air
	at = V3.new(at.X, p.y, at.Z)
	beast.place = beast.place.Rotation + at
	beast:Step(dt, at - was)
	p.k += (rule.hero - p.k) * (1 - math.exp(-dt * 14))

	local fur = Fur.of(beast.line, beast.size + 1)
	local frame, stud = Fur.frame(beast, fur)
	local now = {
		critter = beast,
		fur = fur,
		frame = frame,
		stud = stud,
		k = p.k,
		size = beast.size,
		speed = beast.speed,
		full = rule.speed,
		turn = beast.turn,
		vy = p.vy,
		air = p.air,
		climbs = p.is == "climbs",
		glides = p.is == "glides",
		swim = if p.is == "swims" then 1 else 0,
		flat = p.is == "ducks",
	}
	local place, shift, name, share, grown
	p.wind = nil
	if p.foot then
		place, name, share = strolls(p, dt)
		place, shift, name, share, grown = p.feet:Step(dt, place, p.foot, name, share)
		p.k = grown or 1
	else
		if p.leaps then
			p.ride:Leap(now, p.leaps)
			p.leaps = nil
		end
		place, shift, name = p.ride:Step(dt, now)
	end
	local mover = p.mover
	mover.Speed = if p.foot then p.foot.speed else nil
	mover:Set(name, share)
	mover:Step(dt)
	local root = mover:Root(if shift then place * shift else place)
	local angles = table.clone(mover.angles)
	if not p.foot then
		p.ride:More(angles)
	end
	if p.spirit then -- how the last fight went (Hero:Spirit)
		local busy = p.deed.Now or p.ride.row.lay or p.ride.Flying or not Wear.Mood.Quiet(mover.face)
		local want = if busy then 0 elseif p.spirit == "won" then 1 else -1
		p.pride += (want - p.pride) * (1 - math.exp(-dt * (if busy then 6 else 1.6)))
		p.time = (p.time or 0) + dt
		p.wings = Wear.Mood.Bear(angles, p.pride, p.time, mover.wings)
		p.mood:Step(dt, { look = mover.face, spirit = p.spirit })
	end
	p.ride.Free = p.deed.Free
	p.deed:Step(dt, place, p.k, if p.foot then nil else p.ride)
	p.deed:More(angles)
	local out = p.out
	-- as she is at size 1 around the place
	Figure.solve(root, angles, out)
	p.about = place.Position
	if not p.foot then
		p.ride:Solve(out, p.about, dt)
	end
	p.deed:Solve(out, p.about, dt)
	p.sway:Step(
		dt,
		out,
		{ wings = p.wings or mover.wings, hands = p.deed:Hands(mover.hands), wind = p.wind or p.ride.wind }
	)
	p.name = name .. (if p.deed.Now then "+" .. p.deed.Now else "")
	p.place = place
end

local function draw(p: any, canvas: any, hides: boolean?)
	local beast = p.beast
	if not hides then
		canvas:Beast(beast.shape.parts, beast.shape.rig, beast.bones, beast.place, beast.k)
	end
	local warps = table.clone(p.sway.warps)
	for i = 1, #Figure.JOINTS do
		warps[i] = Figure.warp(p.out, CFrame.new(), i)
	end
	canvas:Hero(
		hero,
		warps,
		Figure.INDEX,
		p.about,
		p.k,
		pictures(p.deed:Face(if p.spirit then p.mood.shown else p.mover.face))
	)
	local rope = p.deed.rope
	if rope.points and rope.strength > 0 then
		for i = 2, #rope.points do
			canvas:Line(rope.points[i - 1], rope.points[i], 0.09 * p.k * rope.strength ^ 0.5)
		end
	end
	if rope.ball and rope.size > 0.02 then
		canvas:Ball(rope.ball, rope.size)
	end
	if p.thing then
		canvas:Ball(p.thing, 0.7 * p.k, 0xD84A3A)
	end
end

local function camera(p: any, canvas: any, yaw: number, zoom: number, whole: boolean?)
	local beast = p.beast
	local k = p.k
	local middle = p.place.Position + V3.new(0, 1.7 * k, 0)
	local tall = 8.6 * k * zoom
	if whole then
		middle = beast.place.Position + V3.new(0, beast.k * 0.75, 0)
		tall = beast.k * 1.9 * zoom
	end
	local far = tall / 2 / math.tan(rad(15))
	local _, heading = beast.place:ToOrientation()
	canvas:Camera(
		CFrame.new(middle)
			* CFrame.Angles(0, heading + rad(yaw), 0)
			* CFrame.Angles(rad(-9), 0, 0)
			* CFrame.new(0, 0, far),
		30
	)
	canvas:Floor(0)
end

local function sheet(list: { buffer }, wide: number, tall: number, columns: number, out: string)
	local rows = math.ceil(#list / columns)
	local all = buffer.create(columns * wide * rows * tall * 4)
	for i, one in list do
		local x, y = (i - 1) % columns * wide, (i - 1) // columns * tall
		for r = 0, tall - 1 do
			buffer.copy(all, ((y + r) * columns * wide + x) * 4, one, r * wide * 4, wide * 4)
		end
	end
	png("build/shots/" .. out .. ".png", all, columns * wide, rows * tall)
	print("build/shots/" .. out .. ".png")
end

-- She stands, and has it in her arms.
local function arms(line: string, script: string, pictures_: number, yaw: number, out: string, zoom: number)
	local p = pair(line, 0)
	local beast = p.beast
	local low, high = V3.new(9, 9, 9), V3.new(-9, -9, -9)
	for _, part in beast.shape.parts do
		for i = 1, #part.places do
			low, high = low:Min(part.places[i]), high:Max(part.places[i])
		end
	end
	local size = (high - low) * SIZES[1].studs
	local critter = {
		height = SIZES[1].studs,
		Bounds = function()
			return CFrame.new(), size
		end,
	}
	local words, long = string.split(script, " "), 0
	for _, word in words do
		long += tonumber(word) or 0
	end
	local place = CFrame.new()
	local mover, out_, list = p.mover, p.out, {}
	p.k, p.place, p.about = 1, place, V3.zero
	local function one(dt: number)
		mover:Set(process.env.POSE or "stand")
		mover:Step(dt)
		local angles = table.clone(mover.angles)
		p.deed:Step(dt, place, 1, nil)
		p.deed:More(angles)
		Figure.solve(mover:Root(place), angles, out_)
		p.deed:Solve(out_, V3.zero, dt)
		p.sway:Step(dt, out_, { wings = mover.wings, hands = p.deed:Hands(mover.hands) })
		beast.place = p.deed.Cradle or CFrame.new(0, -50, 0)
		beast:Step(dt, V3.zero)
	end
	local time, next = 0, 0
	for _, word in words do
		local seconds = tonumber(word)
		if not seconds then
			assert(p.deed:Do(word, { critter = critter }), word)
			continue
		end
		local ends = time + seconds
		while time < ends - 1e-6 do
			one(1 / 60)
			time += 1 / 60
			if time >= next - 1e-6 and #list < pictures_ then
				next += long / pictures_
				local canvas = Canvas.new(270, 270)
				canvas:Camera(
					CFrame.new(0, 3, -0.3)
						* CFrame.Angles(0, rad(yaw), 0)
						* CFrame.Angles(rad(-7), 0, 0)
						* CFrame.new(0, 0, 13.5 * zoom),
					30
				)
				canvas:Floor(0)
				draw(p, canvas, process.env.ONLY == "hero")
				table.insert(list, canvas:Done())
			end
		end
	end
	sheet(list, 270, 270, math.min(8, pictures_), out)
end

-- She stands beside it, and strokes it.
local function strokes(
	line: string,
	size: number,
	script: string,
	pictures_: number,
	yaw: number,
	out: string,
	zoom: number
)
	local p = pair(line, size)
	local beast, mover, out_, list = p.beast, p.mover, p.out, {}
	beast.place = CFrame.new()
	for _ = 1, 20 do
		beast:Step(1 / 60, V3.zero)
	end
	local fond = Wear.Poses.Fond
	local critter = { body = beast.body, place = beast.place, height = beast.k, line = line, form = size + 1 }
	local a = rad(tonumber(process.env.FROM) or 25)
	local way = V3.new(math.sin(a), 0, -math.cos(a))
	local function side(from: any): (number, any)
		local spot, _, gap = Fur.side(critter, from)
		assert(spot, "run tools/flank first")
		return gap, spot
	end
	local far = beast.k * 1.2
	far -= (side(way * far + V3.new(0, 3.5, 0))) - fond.REACH[size + 1] + 0.5
	local at = way * far
	local place = CFrame.lookAt(at, V3.zero)
	print(
		string.format(
			"she stands %.1f from its middle, %.2f from its fur",
			far,
			(side(at + V3.new(0, 3.5, 0)))
		)
	)
	p.k, p.place, p.about = 1, place, at
	local words, long = string.split(script, " "), 0
	for _, word in words do
		long += tonumber(word) or 0
	end
	local time, next, name = 0, 0, "stand"
	local dip, touch = nil, nil -- its nose on the way to hers, as client/Fond does it
	local function meets()
		local rig = beast.shape.rig
		local head, mark = beast.shape.index.head, rig.marks.mouth
		local mouth = beast.place
			* (
				(
					beast.bones[head]
					* (V3.new(mark[1], mark[2], mark[3]) - V3.new(table.unpack(rig.bones[head].at)))
				) * beast.k
			)
		local face = Figure.warp(out_, CFrame.new(), Figure.INDEX.neck) * Figure.M.head
		local back, event = fond.meet(touch, 1 / 60, mouth, face, place.LookVector, mover._back)
		mover.Back = back
		if event == "touch" then
			if size > 0 then
				dip.ending = dip.ending or dip.away
			end
			local way = mouth - face
			print(
				string.format(
					"%.2f: they touch: %.2f aside, %.2f up from the middle of her head (never nearer than %.2f), pushed %.2f",
					time,
					math.sqrt(way.X ^ 2 + way.Z ^ 2),
					way.Y,
					touch.least,
					mover._back
				)
			)
		elseif event == "gone" then
			print(string.format("%.2f: apart", time))
			touch, mover.Back = nil, 0
		end
	end
	for _, word in words do
		local seconds = tonumber(word)
		if not seconds then
			name = word
			p.deed:Stop()
			if string.sub(word, 1, 4) == "nose" then
				dip = beast.player:Play(
					if size > 0 then "nose" else "boop",
					{ speed = if size > 0 then (beast.k / 3) ^ 0.5 else 1 }
				)
				touch = {}
			end
			if fond.LIST[word] then
				p.deed:Do(word, {
					critter = critter,
					seconds = math.huge,
					at = function()
						local _, spot = side(at + V3.new(0, 3.5, 0))
						return spot
					end,
				})
			end
			continue
		end
		local ends = time + seconds
		while time < ends - 1e-6 do
			local dt = 1 / 60
			beast:Step(dt, V3.zero)
			mover:Set(name)
			mover:Step(dt)
			local angles = table.clone(mover.angles)
			p.deed:Step(dt, place, 1, nil)
			p.deed:More(angles)
			Figure.solve(mover:Root(place), angles, out_)
			p.deed:Solve(out_, at, dt)
			p.sway:Step(dt, out_, { wings = mover.wings, hands = p.deed:Hands(mover.hands) })
			if touch then
				meets()
			end
			time += dt
			if time >= next - 1e-6 and #list < pictures_ then
				next += long / pictures_
				local canvas = Canvas.new(300, 300)
				canvas:Camera(
					CFrame.new(at - way * 0.8 + V3.new(0, 2.6, 0))
						* place.Rotation
						* CFrame.Angles(0, rad(yaw), 0)
						* CFrame.Angles(rad(-6), 0, 0)
						* CFrame.new(0, 0, 15 * zoom),
					30
				)
				canvas:Floor(0)
				draw(p, canvas, process.env.ONLY == "hero")
				table.insert(list, canvas:Done())
			end
		end
	end
	sheet(list, 300, 300, math.min(6, pictures_), out)
end

-- Two heroes before each other who do the same thing: the second one is the first, turned round the place halfway.
local function two(name: string, away: number, pictures_: number, yaw: number, out: string, zoom: number)
	local p, list = pair("staticat", 0), {}
	local place = CFrame.new(0, 0, away / 2)
	local halfway = V3.new(0, tonumber(process.env.HIGH) or 4.15, 0)
	p.k, p.place, p.about = 1, place, place.Position
	local round = CFrame.Angles(0, math.pi, 0)
	local dt, time, next = 1 / 60, 0, 0
	local long = Wear.Poses.Deeds.LIST[name].long
	for _ = 1, 20 do
		p.mover:Step(dt)
	end
	p.deed:Do(name, { at = halfway })
	while #list < pictures_ do
		p.mover:Set(Wear.Poses.Deeds.LIST[name].whole)
		p.mover:Step(dt)
		local angles = table.clone(p.mover.angles)
		p.deed:Step(dt, place, 1, nil)
		p.deed:More(angles)
		Figure.solve(p.mover:Root(place), angles, p.out)
		p.deed:Solve(p.out, p.about, dt)
		p.sway:Step(dt, p.out, { wings = p.mover.wings, hands = p.deed:Hands(p.mover.hands) })
		time += dt
		if time >= next - 1e-6 then
			next += long / pictures_
			local palm = Wear.Reach.palm(p.out, 1)
			print(
				string.format(
					"%.2f: her palm is %.2f from the place halfway",
					time,
					(palm - halfway).Magnitude
				)
			)
			local canvas = Canvas.new(300, 300)
			canvas:Camera(
				CFrame.new(0, 3, 0)
					* CFrame.Angles(0, rad(yaw), 0)
					* CFrame.Angles(rad(-6), 0, 0)
					* CFrame.new(0, 0, 15 * zoom),
				30
			)
			canvas:Floor(0)
			local warps = table.clone(p.sway.warps)
			for i = 1, #Figure.JOINTS do
				warps[i] = Figure.warp(p.out, CFrame.new(), i)
			end
			local face = pictures(p.deed:Face(p.mover.face))
			canvas:Hero(hero, warps, Figure.INDEX, p.about, 1, face)
			for i, warp in warps do
				warps[i] = round * warp
			end
			canvas:Hero(hero, warps, Figure.INDEX, round * p.about, 1, face)
			table.insert(list, canvas:Done())
		end
	end
	sheet(list, 300, 300, math.min(6, pictures_), out)
end

local args = process.args
local began = os.clock()
if args[1] == "seats" then
	local lines = if args[2] == "all" then Bodies.lines() else string.split(args[2], ",")
	local size = tonumber(args[3]) or 1
	local yaw = tonumber(args[5]) or 120
	local list, names = {}, {}
	for _, line in lines do
		local p = pair(line, size)
		p.go = tonumber(process.env.GO) or 0
		for _ = 1, 70 do
			step(p, 1 / 60)
		end
		local canvas = Canvas.new(300, 300)
		camera(p, canvas, yaw, tonumber(process.env.ZOOM) or 1, process.env.WHOLE ~= nil)
		draw(p, canvas, process.env.ONLY == "hero")
		table.insert(list, canvas:Done())
		table.insert(names, line)
		shapes = {}
	end
	print(table.concat(names, " "))
	sheet(list, 300, 300, math.min(6, #list), args[4] or "bond_seats")
elseif args[1] == "fond" then
	strokes(
		args[2],
		tonumber(args[3]) or 1,
		args[4],
		tonumber(args[5]) or 6,
		tonumber(args[6]) or 100,
		args[7] or "bond_fond",
		tonumber(args[8]) or 1
	)
elseif args[1] == "two" then
	two(
		args[2],
		tonumber(args[3]) or 3.4,
		tonumber(args[4]) or 6,
		tonumber(args[5]) or 90,
		args[6] or "bond_two",
		tonumber(args[7]) or 1
	)
elseif args[1] == "hold" then
	arms(
		args[2],
		args[3],
		tonumber(args[4]) or 16,
		tonumber(args[5]) or 150,
		args[6] or "bond_hold",
		tonumber(args[7]) or 1
	)
else
	local pictures, yaw, zoom = tonumber(args[4]) or 16, tonumber(args[5]) or 120, tonumber(args[7]) or 1
	local words, long, first = string.split(args[3], " "), 0, 0
	for _, word in words do
		long += tonumber(word) or 0
	end
	first = tonumber(string.match(args[3], "size:(%d)")) or 0
	local p = pair(args[2], first)
	for _ = 1, 40 do
		step(p, 1 / 60)
	end
	local list, time, next, said = {}, 0, 0, {}
	for _, word in words do
		local key, value = string.match(word, "^(%w+):(%S+)$")
		if key == "size" then
			if tonumber(value) ~= p.beast.size then
				p.beast:Size(tonumber(value) :: number)
			end
		elseif key == "go" then
			p.go = tonumber(value)
		elseif key == "turn" then
			p.turn = tonumber(value)
		elseif key == "jump" then
			p.vy, p.air = math.sqrt(2 * 190 * (tonumber(value) :: number)), true
		elseif key == "mood" then
			p.spirit = value
		elseif key == "is" then
			p.is = value
		elseif key == "calm" then
			p.ride.calm = tonumber(value)
		elseif key == "pop" then
			p.ride:Pop(value)
		elseif key == "walk" then
			p.walk = tonumber(value)
		elseif key == "off" or key == "brow" then
			local seat, size = p.ride.place, if key == "brow" then 3 else p.beast.size
			local hop, level = MOUNT.off[size + 1], p.beast.place.Rotation
			p.feet = feet(p)
			p.foot = { speed = hop[3], turn = 0, vy = hop[1], air = true, glides = false }
			p.feet:Off(seat, p.beast, size)
			p.aside, p.sails = level.RightVector * hop[2], key == "brow"
			local from = seat.Position
			p.stand = level
				+ (if key == "brow" then V3.new(from.X, tonumber(value) :: number, from.Z) else from)
		elseif key == "on" then
			p.leaps, p.foot = p.stand, nil
		elseif key == "at" then
			-- a thing in the world, from where she is now: ahead, to her right, up
			local n = string.split(value, ",")
			p.thing = p.place
				* V3.new(
					(tonumber(n[2]) or 0) * p.k,
					(tonumber(n[3]) or 0) * p.k,
					-(tonumber(n[1]) or 6) * p.k
				)
		elseif key == "do" then
			if value == "none" then
				p.deed:Stop()
			else
				local name, count = string.match(value, "^(%w+),?(%d*)$")
				assert(p.deed:Do(name, { at = p.thing, count = tonumber(count) or 1 }), value)
			end
		else
			local ends = time + (tonumber(word) :: number)
			while time < ends - 1e-6 do
				step(p, 1 / 60)
				time += 1 / 60
				if time >= next - 1e-6 and #list < pictures then
					next += long / pictures
					if process.env.TRACE then -- only numbers: where she is, how she is turned, what her hands are doing
						local at, up, face = p.place.Position, p.place.UpVector, p.place.LookVector
						table.insert(list, false)
						print(
							string.format(
								"%.2f %-14s at %6.1f %6.1f %6.1f  up %.2f %.2f %.2f  look %.2f %.2f  k %.2f  beast %6.1f %6.1f %6.1f  %s",
								time,
								p.name,
								at.X,
								at.Y,
								at.Z,
								up.X,
								up.Y,
								up.Z,
								face.X,
								face.Z,
								p.k,
								p.beast.place.Position.X,
								p.beast.place.Position.Y,
								p.beast.place.Position.Z,
								if p.foot
									then string.format(
										"v %.0f %.0f %s",
										p.foot.speed,
										p.foot.vy,
										tostring(p.feet.Open)
									)
									else ""
							)
						)
						continue
					end
					local canvas = Canvas.new(270, 270)
					camera(p, canvas, yaw, zoom, process.env.WHOLE ~= nil)
					draw(p, canvas, process.env.ONLY == "hero")
					table.insert(list, canvas:Done())
					table.insert(said, string.format("%.2f %s", time, p.name))
				end
			end
		end
	end
	if process.env.TRACE then
		process.exit(0)
	end
	print(table.concat(said, " | "))
	sheet(list, 270, 270, math.min(8, pictures), args[6] or "bond_film")
end
print(string.format("%.1f s", os.clock() - began))
