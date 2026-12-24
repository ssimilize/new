--[[
	Cat: the ground of Fluff Peaks is a cat. She has curled up around the necks of the llamas, as large as a village, and sleeps
	on nothing at all: whoever climbs up to her sees a cream belly and two paws that knead. She hears the flyer long before.
	First one eye opens, then the other, and then her head goes with them wherever they fly.

	The way goes through between her rump and her nose, and there lies her tail. Half a second before the flyer is there she
	lifts it out of the way like a barrier, and lets it fall behind them.
]]

type Any = any

local TAU = 2 * math.pi
local SIZE = 2.3 -- the recipe is drawn smaller than she is
local RING = 103 * SIZE
local REACH = 760 -- studs up and down in which she moves
local BREATH = 8 -- beats: the whole world breathes together
local SOON = 0.62 -- seconds before the flyer is there
local HEAD = math.rad(47) -- where her head lies, seen from the tower, from the middle of the way
local RUMP = math.rad(-47)
local TAIL = { count = 9, long = 40, scale = 1.95 }
local EYES = { x = 18.6, y = 3, z = 21.4 }

local Cat = {}

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function add(place: Any, name: string, scale: number, live: Any?): Any
	return place:Put(name, CFrame.new(0, -4000, 0), { scale = scale, shadow = false, live = live })
end

-- The frame of the ground: +z goes to where the way comes through.
local function ground(place: Any): CFrame
	return CFrame.new(0, place.Floor, 0) * CFrame.Angles(0, place.Data.cat.yaw, 0)
end

local function around(angle: number, radius: number, up: number): Vector3
	return Vector3.new(math.sin(angle) * radius, up, math.cos(angle) * radius)
end

-- Her tail from the root to the tip, `lift` from -1 (hangs) over 0 (lies across the way) to 1 (stands).
local function wag(place: Any, home: CFrame, lift: number, clock: number)
	local cat = place.Data.cat
	local angle, up = RUMP, 6
	local from = around(angle, cat.radius, up)
	for index, ring in cat.tail do
		local share = index / TAIL.count
		local pitch = lift * math.rad(66 + 64 * share)
			+ 0.13 * math.sin(clock * 1.9 - share * 5) * (0.3 + share)
		local wide = 0.16 * math.sin(clock * 1.3 - share * 4) * share + 0.5 * lift * share
		angle += math.cos(pitch) * TAIL.long / cat.radius
		up += math.sin(pitch) * TAIL.long
		local to = around(angle, cat.radius + wide * 60, up)
		local along = (to - from).Unit
		local side = along:Cross(from.Unit).Unit
		ring:PivotTo(home * CFrame.fromMatrix((from + to) / 2, side, along, side:Cross(along)))
		from = to
	end
end

local function pose(place: Any, beat: number)
	local cat = place.Data.cat
	local home = ground(place)
	local lung = math.sin(beat / BREATH * TAU)
	-- Asleep her chin lies on her paws; awake her face goes to the flyer, as far as a neck allows.
	local rest = CFrame.new(around(HEAD, RING * 0.99, 17 + 3 * lung))
		* CFrame.Angles(0, HEAD - math.rad(118), 0)
	local head = home * rest
	local want = head:PointToObjectSpace(cat.eye)
	local turn = math.clamp(math.atan2(want.X, want.Z), -0.75, 0.75)
	local nod = math.clamp(math.atan2(want.Y, math.sqrt(want.X ^ 2 + want.Z ^ 2)), -0.95, 1)
	cat.turn += (turn - cat.turn) * cat.pull
	cat.nod += (nod - cat.nod) * cat.pull
	local awake = soft(cat.awake)
	head *= CFrame.Angles(0, cat.turn * awake, 0) * CFrame.Angles(
		-cat.nod * awake + 0.12 * (1 - awake),
		0,
		0.09 * math.sin(beat / 4) * awake
	)
	cat.head:PivotTo(head)
	for index, lid in cat.lids do
		-- One eye first: she would rather not.
		local open = soft(cat.awake * 1.8 - (if index == 1 then 0 else 0.8))
		local side = if index == 1 then 1 else -1
		lid:PivotTo(
			head
				* CFrame.new(side * EYES.x * SIZE, (EYES.y + 13 * open) * SIZE, (EYES.z - 12 * open) * SIZE)
				* CFrame.Angles(-0.5 * open, side * 0.3, 0)
		)
	end
	for index, paw in cat.paws do
		-- Left, right, left, right: nobody has taught her.
		local press = 0.5 + 0.5 * math.sin(beat / 4 * TAU + index * math.pi)
		paw:PivotTo(
			home
				* CFrame.new(around(math.rad(34 + 5 * index), RING - 34 + 34 * index, -30 - 14 * press))
				* CFrame.Angles(0, HEAD - math.rad(118), 0)
				* CFrame.Angles(0.25 + 0.35 * press, 0, 0)
		)
	end
	wag(place, home, cat.lift, cat.clock)
end

function Cat.Build(place: Any)
	local breathing = { breathe = 0.014, period = BREATH, phase = 0, far = 1200 }
	local cat = {
		yaw = 0,
		radius = RING,
		lift = 0,
		awake = 0,
		turn = 0,
		nod = 0,
		pull = 1,
		clock = 0,
		eye = Vector3.zero,
		body = add(place, "fluff/cat", SIZE, breathing),
		head = add(place, "fluff/cat_head", SIZE),
		lids = { add(place, "fluff/cat_lid", SIZE), add(place, "fluff/cat_lid", SIZE) },
		paws = { add(place, "fluff/cat_paw", SIZE * 0.86), add(place, "fluff/cat_paw", SIZE * 0.86) },
		tail = {},
		-- What lies in her arms: the cloud the llamas stand on, and somebody who is not afraid of her.
		bed = add(place, "fluff/bank", 5.4, { breathe = 0.02, period = BREATH, phase = 0.4, far = 1200 }),
		pal = add(place, "fluff/cria", 3.4, breathing),
	} :: Any
	for index = 1, TAIL.count do
		cat.tail[index] =
			add(place, if index == TAIL.count then "fluff/tail_tip" else "fluff/tail", TAIL.scale)
	end
	place.Data.cat = cat
	Cat.Gate(place, Vector3.new(RING, 0, 0))
	cat.built = true
end

-- She lies so that the way goes through between her rump and her nose.
function Cat.Gate(place: Any, at: Vector3)
	local cat = place.Data.cat
	cat.yaw = math.pi / 2 - math.atan2(at.Z, at.X)
	cat.radius = math.clamp(math.sqrt(at.X * at.X + at.Z * at.Z), RING * 0.8, RING * 1.15)
	local home = ground(place)
	place:Carry(cat.body, home)
	place:Carry(cat.bed, home * CFrame.new(0, -22, 0))
	place:Carry(
		cat.pal,
		home * CFrame.new(around(math.rad(-150), RING, 46)) * CFrame.Angles(0, math.rad(-150), 0)
	)
	cat.eye = home * Vector3.new(0, 0, RING)
	pose(place, 0)
end

function Cat.Step(place: Any, beat: number, dt: number)
	local cat = place.Data.cat
	if not (cat and cat.built) then
		return
	end
	local eye = place:Eye()
	local away = eye.Y - place.Floor
	if math.abs(away) > REACH then
		return
	end
	cat.clock += dt
	cat.eye = eye
	cat.pull = 1 - math.exp(-5 * dt)
	local gate = ground(place) * Vector3.new(0, 0, cat.radius)
	local far = (eye - gate).Magnitude
	local speed = if cat.far and dt > 0 then (cat.far - far) / dt else 0
	cat.far = far
	if not cat.since and speed > 60 and far < 420 and far / speed < SOON then
		Cat.Lift(place, away)
	end
	if cat.since then
		cat.since += dt
		cat.held = (cat.held or 0) + dt
		if far < 180 and cat.held < 5 then
			-- Whoever hangs in the hole for a beat, or flies slowly, finds it open until they are gone.
			cat.since = math.min(cat.since, 1.4)
		end
		-- Up in a third of a second, down again when the flyer has gone; it bounces.
		local up = soft(cat.since / 0.34) * (1 - soft((cat.since - 1.5) / 0.8))
		local late = math.max(cat.since - 2.3, 0)
		cat.lift = cat.way * (up + 0.12 * math.exp(-2.4 * late) * math.sin(late * 8))
		if cat.since > 5 then
			cat.since, cat.lift = nil, 0
		end
	end
	local near = (eye - cat.head:GetPivot().Position).Magnitude < 560
	cat.awake = math.clamp(cat.awake + (if near then 1.6 else -0.5) * dt, 0, 1)
	pose(place, beat)
	local breath = math.floor(beat / BREATH)
	if cat.awake <= 0 and breath ~= cat.breath then
		cat.breath = breath
		place.Stage.Fx:Burst("zzz", cat.head:GetPivot().Position + Vector3.yAxis * 80, { size = 9 })
	end
end

function Cat.Lift(place: Any, away: number)
	local cat = place.Data.cat
	cat.since, cat.held = 0, 0
	cat.way = if away > 0 then -1 else 1
	if place.Stage.Sound then
		place.Stage.Sound:Play("purr")
	end
end

function Cat.Burst(place: Any, cframe: CFrame, up: boolean)
	local cat = place.Data.cat
	if cat and cat.built and not cat.since then
		Cat.Lift(place, if up then -1 else 1)
	end
	local fx = place.Stage.Fx
	fx:Burst("feathers", cframe.Position, { size = if up then 7 else 4 })
	fx:Burst("poof", cframe.Position, { size = if up then 5 else 3 })
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
end

return Cat
