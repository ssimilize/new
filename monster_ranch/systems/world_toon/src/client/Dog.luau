--[[
	Dog: the sausage dog around the meadow (shared/Dog.luau). He sleeps. On the ground one sees him breathe, now and then one of
	his ears twitches, and once in a while he opens one eye to see whether everybody is still there. When somebody falls out
	of the sky he wakes, lifts his head, and his tail beats time until they are down.
]]
local Dog = require(game:GetService("ReplicatedStorage").Systems.WorldToon.Dog)

type Any = any

local TAU = 2 * math.pi
local AWAY = CFrame.new(0, 0, 40000) -- aside, not below: who falls looks down, and what lies far below is still drawn
local WAKES = 60 -- studs above the ground: whoever is higher and falls wakes him
local HIGH = 1300
local OUT = 776 -- his head lies this far from the tower

local Hound = {}

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function inwards(angle: number, radius: number): CFrame
	local a = angle * TAU
	return CFrame.new(math.cos(a) * radius, 0, math.sin(a) * radius) * CFrame.Angles(0, -math.pi / 2 - a, 0)
end

local function pose(place: Any, beat: number)
	local own = place.Data.dog
	local up = own.up
	local breath = math.sin(beat / 8 * TAU)
	own.body:PivotTo(CFrame.new(0, 2 * breath, 0))
	-- Awake his chin is off the grass and his nose follows whoever comes.
	local head = own.home
		* CFrame.new(0, 3 * breath * (1 - up) + 34 * up, 0)
		* CFrame.Angles(0, own.turn * up, 0)
		* CFrame.Angles(-own.tilt * up, 0, 0.05 * up * math.sin(beat / 2 * TAU))
	own.head:PivotTo(head)
	local e = Dog.EYES
	for index, lid in own.lids do
		local side = index * 2 - 3
		-- Asleep: every 40 beats one eye, never the same twice.
		local round = beat % 80
		local peeps = up < 0.1 and round > (index - 1) * 40 + 30 and round < (index - 1) * 40 + 33
		local blink = up > 0.5 and (beat + 1) % 9 < 0.25
		lid:PivotTo(
			if (up < 0.3 and not peeps) or blink
				then head * CFrame.new(side * e.at[1], e.at[2], e.at[3]) * CFrame.Angles(
					0,
					math.rad(side * e.turn),
					0
				) * CFrame.Angles(math.rad(e.tilt), 0, 0)
				else AWAY
		)
	end
	for index, ear in own.ears do
		local side = index * 2 - 3
		local twitch = if (beat + index * 11) % 21 < 0.5 then 0.12 * math.sin(beat * 6 * TAU) else 0
		local flap = 0.3 * up * math.abs(math.sin(beat * math.pi))
		ear:PivotTo(
			head
				* CFrame.new(side * 74, 138, -6)
				* CFrame.Angles(0, side * 1.1, 0)
				* CFrame.Angles(-0.26 - flap - twitch, 0, side * (0.1 + 0.16 * up))
		)
	end
	-- Asleep it moves once in eight beats, as in a dream; awake on every beat.
	local wag = if up > 0.02
		then 0.34 * up * math.sin(beat * math.pi)
		else 0.05 * math.max(0, math.sin(beat / 8 * TAU)) * math.sin(beat * TAU)
	own.tail:PivotTo(own.root * CFrame.Angles(0, wag, 0))
end

function Hound.Build(place: Any)
	local function add(name: string, scale: number?): Any
		return place:Put(name, AWAY, { scale = scale or 1, shadow = false })
	end
	local home = inwards(Dog.HEAD, OUT)
	local own = {
		up = 0,
		turn = 0,
		tilt = 0,
		home = home,
		body = add("toon/dog"),
		head = add("toon/dog_head"),
		tail = add("toon/dog_tail"),
		lids = { add("toon/dog_lid"), add("toon/dog_lid") },
		ears = { add("toon/dog_ear"), add("toon/dog_ear") },
	} :: Any
	for side = -1, 1, 2 do
		place:Put("toon/dog_paw", home * CFrame.new(side * 152, 0, 84) * CFrame.Angles(0, -side * 0.2, 0), {
			scale = 1,
			shadow = false,
		})
	end
	-- His hind paw is turned up: pads for whoever looks across the meadow.
	local x, _, z = Dog.skin(0.952, 0)
	local rump = math.atan2(z, x) / TAU
	place:Put(
		"toon/dog_paw",
		inwards(rump + 0.012, 690) * CFrame.new(0, 34, 0) * CFrame.Angles(math.rad(-78), 0, 0.2),
		{
			scale = 0.95,
			shadow = false,
		}
	)
	-- The tail begins at the rump and goes on around the meadow, towards his nose.
	local ex, _, ez = Dog.skin(0.985, 0.5)
	local end_ = math.atan2(ez, ex)
	own.root = CFrame.new(math.cos(end_) * Dog.RADIUS, 0, math.sin(end_) * Dog.RADIUS)
		* CFrame.Angles(0, -end_, 0)
		* CFrame.Angles(0, -0.1, 0)
	local tx, ty, tz = Dog.skin(0.021, 0.06)
	place:Put(
		"toon/dog_tag",
		CFrame.lookAt(Vector3.new(tx, ty + 34, tz) * Vector3.new(0.975, 1, 0.975), Vector3.new(0, 40, 0))
			* CFrame.Angles(0, math.pi, 0),
		{ scale = 1, shadow = false }
	)
	for index, at in Dog.spots() do
		local out = Vector3.new(at[1], 0, at[3]).Unit
		place:Put(
			"toon/grove",
			CFrame.new(at[1], at[2] - 3, at[3]) * CFrame.Angles(0, index * 2.1, 0) + out * 4,
			{ scale = 0.85 + 0.35 * (index % 3) * 0.5, shadow = false }
		)
	end
	place.Data.dog = own
	pose(place, 0)
end

function Hound.Step(place: Any, beat: number, dt: number)
	local own = place.Data.dog
	if not own then
		return
	end
	local eye = place:Eye()
	-- A camera that is put somewhere else does not fall.
	local step = if own.high then own.high - eye.Y else 1e3
	if math.abs(step) > 60 then
		own.speed = 0
	elseif dt > 0 then
		own.speed += (step / dt - own.speed) * math.min(1, dt * 6)
	end
	own.high = eye.Y
	-- He stays awake until they are down, and a little longer.
	if own.speed > 25 and eye.Y > WAKES and eye.Y < HIGH then
		if own.stay == nil and place.Stage.Sound then
			place.Stage.Sound:Play("yawn", { at = own.home.Position, volume = 1, pitch = 0.55 })
		end
		own.stay = 5
	elseif own.stay then
		own.stay -= dt
		if own.stay <= 0 then
			own.stay = nil
		end
	end
	own.awake = own.stay ~= nil
	own.lift = math.clamp((own.lift or 0) + (if own.awake then dt / 0.5 else -dt / 1.6), 0, 1)
	own.up = soft(own.lift)
	if own.awake then
		local at = own.home:PointToObjectSpace(eye)
		own.turn = math.clamp(math.atan2(at.X, at.Z), -0.5, 0.5)
		own.tilt = math.clamp(math.atan2(at.Y - 120, math.max(60, at.Z)), 0, 0.42)
	end
	pose(place, beat)
end

return Hound
