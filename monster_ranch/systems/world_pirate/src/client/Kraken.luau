--[[
	Kraken: the giant of the Pirate Sky. He hangs in the middle of it with a ship in his arms, half asleep, until somebody comes; a moment
	tells him where he is and where his arms go. There is only one of him.

		Kraken.New(place, scale) -> kraken
		Kraken.Pose(kraken, body, { look, mouth, squash, arms })      body: where his arms begin, front +z. look = "sleepy" "big" "happy";
		                          mouth = "smile" "open"; squash = 1 as he is; arms = eight of { points, inner }: five points of the world
		                          the arm runs through, root first, and the spot its suckers look at
		Kraken.Arms(body, scale, beat, reach) -> arms       how he holds them at home: two round his ship, two that wave, four that hang.
		                          reach = 0 to 1, how much the waving ones wave
		Kraken.Build(place, body, scale)     the one who lives here, with his ship       Kraken.Step(place, beat)
		Kraken.Lend(place, { body, look, mouth, squash, arms, share })      for this frame. share 0 = at home, 1 = there; an arm that is
		                          missing in arms stays as he holds it at home, seen from the new place
]]

type Any = any

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -6000, 0)
local ARMS, LINKS = 8, 13
local THICK, THIN = 1.24, 0.44 -- first and last piece of an arm
local STEPS = 20 -- samples of a curve

local Kraken = {}

function Kraken.New(place: Any, scale: number): Any
	local at = place:At(0.5, 0, 0)
	local function put(name: string, size: number?): any
		local thing, life = place:Put(
			"pirate/kraken_" .. name,
			at,
			{ scale = (size or 1) * scale, shadow = false, stay = true, live = { far = 3000 } }
		)
		return { thing = thing, life = life, size = size or 1 }
	end
	local kraken: Any = { scale = scale, arms = {}, looks = {}, mouths = {} }
	kraken.head, kraken.hat = put("head"), put("hat")
	for _, name in { "sleepy", "big", "happy" } do
		kraken.looks[name] = put(name)
	end
	for _, name in { "smile", "open" } do
		kraken.mouths[name] = put(name)
	end
	for i = 1, ARMS do
		local arm = {}
		for k = 1, LINKS do
			arm[k] = put(if k == LINKS then "tip" else "link", THICK + (THIN - THICK) * (k - 1) / (LINKS - 1))
		end
		kraken.arms[i] = arm
	end
	return kraken
end

-- What Life moves is told to Life; with reduced motion, or in a picture without one, the thing itself is moved.
local function move(one: any, cframe: CFrame, size: Vector3?)
	if one.life then
		one.life:Move(cframe)
		if size then
			one.life:Stretch(size)
		end
	else
		one.thing:PivotTo(cframe)
	end
end

local function curve(p: { Vector3 }, t: number): Vector3
	local n = #p
	local x = t * (n - 1)
	local i = math.clamp(math.floor(x) + 1, 1, n - 1)
	local u = x - (i - 1)
	local b, c = p[i], p[i + 1]
	local a = if i > 1 then p[i - 1] else b * 2 - c
	local d = if i + 2 <= n then p[i + 2] else c * 2 - b
	local m, k = (c - a) * 0.5, (d - b) * 0.5
	local u2, u3 = u * u, u * u * u
	return b * (2 * u3 - 3 * u2 + 1) + m * (u3 - 2 * u2 + u) + c * (3 * u2 - 2 * u3) + k * (u3 - u2)
end

local sizes, total = {}, 0
for k = 1, LINKS do
	sizes[k] = THICK + (THIN - THICK) * (k - 1) / (LINKS - 1)
	total += sizes[k]
end

-- Lays the pieces of an arm along its curve; an arm that has to reach far grows long like rubber.
local function lay(kraken: any, arm: { any }, points: { Vector3 }, inner: Vector3)
	local s = kraken.scale
	local spots, far = { points[1] }, { 0 }
	for i = 1, STEPS do
		spots[i + 1] = curve(points, i / STEPS)
		far[i + 1] = far[i] + (spots[i + 1] - spots[i]).Magnitude
	end
	local long = far[STEPS + 1]
	local grow = long / (total * 9 * s)
	local at, i = 0, 1
	for k, one in arm do
		while i < STEPS and far[i + 1] < at do
			i += 1
		end
		local u = (at - far[i]) / math.max(1e-6, far[i + 1] - far[i])
		local spot = spots[i]:Lerp(spots[i + 1], u)
		local y = (spots[i + 1] - spots[i]).Unit
		if i < STEPS and u > 0.5 then
			y = y:Lerp((spots[i + 2] - spots[i + 1]).Unit, u - 0.5).Unit
		end
		local x = y:Cross(inner - spot)
		if x.Magnitude < 1e-3 then
			x = Vector3.new(1, 0, 0)
		end
		x = x.Unit
		move(
			one,
			CFrame.fromMatrix(spot, x, y, x:Cross(y)),
			Vector3.new(1, if k == LINKS then 1 else math.max(0.8, grow), 1)
		)
		at += sizes[k] * 9 * s * grow
	end
end

function Kraken.Pose(kraken: Any, body: CFrame, o: Any)
	local s, tall = kraken.scale, o.squash or 1
	local size = Vector3.new(1 / math.sqrt(tall), tall, 1 / math.sqrt(tall))
	move(kraken.head, body, size)
	for name, one in kraken.looks do
		move(one, if name == o.look then body else AWAY, size)
	end
	for name, one in kraken.mouths do
		move(one, if name == (o.mouth or "smile") then body else AWAY, size)
	end
	-- On the side of his mantle, like a gentleman.
	move(kraken.hat, body * C(-6 * s, 73.4 * s * tall, -4 * s) * A(0.3, 0, 0.34), Vector3.one)
	for i, arm in kraken.arms do
		lay(kraken, arm, o.arms[i].points, o.arms[i].inner)
	end
end

-- Five points each, seen from his body at scale 1, for the left side; the right one is the mirror. { inner }, five points.
local HOLD = {
	{ { 6, 14, 40 }, { -13, -1, 18 }, { -30, -14, 34 }, { -40, 2, 62 }, { -33, 21, 56 }, { -21, 17, 42 } },
	{ { -30, 60, 40 }, { -21, 2, 7 }, { -46, -8, 8 }, { -66, 10, 6 }, { -67, 38, 6 }, { -52, 58, 14 } },
	{
		{ -20, -40, 60 },
		{ -17, 2, -12 },
		{ -36, -14, -22 },
		{ -48, -42, -14 },
		{ -40, -70, 0 },
		{ -18, -80, 10 },
	},
	{ { 0, -40, 70 }, { -7, -3, 16 }, { -15, -24, 24 }, { -24, -52, 22 }, { -16, -80, 14 }, { 2, -88, 8 } },
}

function Kraken.Arms(body: CFrame, scale: number, beat: number, reach: number): Any
	local arms = {}
	for i, row in HOLD do
		for side = 1, 2 do
			local x = if side == 1 then 1 else -1
			local function world(p: { number }, far: number): Vector3
				-- A slow wave runs through the arm, larger towards its end.
				local wave = math.sin(beat * math.pi / 2 - far * 1.1 + i * 1.7 + side * 1.3)
				local wide = if i == 1 then 0.6 elseif i == 2 then 2.2 + 3 * reach else 2.4
				return (body * C(
					(p[1] * x + wave * wide * far) * scale,
					(p[2] + (if i == 2 then 6 * reach * far * 0.5 * wave else 0)) * scale,
					(p[3] + wave * 0.8 * far) * scale
				)).Position
			end
			local points = {}
			for k = 1, 5 do
				points[k] = world(row[k + 1], k - 1)
			end
			arms[(i - 1) * 2 + side] = { points = points, inner = world(row[1], 0) }
		end
	end
	return arms
end

function Kraken.Build(place: Any, body: CFrame, scale: number)
	place.Data.kraken = { kraken = Kraken.New(place, scale), body = body, lent = {}, awake = 0 }
	place.Data.kraken.ship =
		place:Put("pirate/ship", body, { scale = scale * 0.92, shadow = false, stay = true })
end

function Kraken.Lend(place: Any, lent: Any)
	if place.Data.kraken then
		table.insert(place.Data.kraken.lent, lent)
	end
end

function Kraken.Step(place: Any, beat: number)
	local data = place.Data.kraken
	if not data then
		return
	end
	local s, eye = data.kraken.scale, place:Eye()
	-- He turns to whoever flies round him, ship and all.
	local to = (eye - data.body.Position) * Vector3.new(1, 0, 1)
	local turn = if to.Magnitude > 1 then math.atan2(to.X, to.Z) else 0
	data.turn = if data.turn
		then data.turn + math.clamp((turn - data.turn + math.pi) % (2 * math.pi) - math.pi, -0.03, 0.03)
		else turn
	local swing = math.sin(beat * math.pi / 4)
	local home = C(data.body.Position + Vector3.new(0, 3 * swing * s, 0))
		* A(0, data.turn, 0)
		* A(0.03 * swing, 0, 0.04 * math.sin(beat * math.pi / 8))
	data.ship:PivotTo(home * C(0, 0, 44 * s) * A(0, math.pi / 2, 0) * A(0, 0, 0.05 * swing))
	local body, squash = home, 1 + 0.02 * math.sin(beat * math.pi / 2)
	local look, mouth, share, arms = "sleepy", "smile", 0, nil
	for _, lent in data.lent do
		body = body:Lerp(lent.body, lent.share)
		if lent.share > 0.3 then
			look, mouth = lent.look or "big", lent.mouth or "smile"
			squash = lent.squash or squash
		end
		share, arms = lent.share, lent.arms
	end
	table.clear(data.lent)
	local held = Kraken.Arms(body, s, beat, share)
	if arms then
		for i, own in held do
			local wanted = arms[i]
			if wanted then
				for k = 1, 5 do
					own.points[k] = if k == 1
						then own.points[1]
						else own.points[k]:Lerp(wanted.points[k], share)
				end
				own.inner = own.inner:Lerp(wanted.inner, share)
			end
		end
	end
	Kraken.Pose(data.kraken, body, { look = look, mouth = mouth, squash = squash, arms = held })
end

return Kraken
