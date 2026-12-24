--[[
	Palette: the ground of the Painted Forest is what its painter holds in her hands. She is a fox, as large as a hill; from below
	one sees wood, two paws and her face over the edge, from above every colour of the world in one fat heap each.

	The way goes through the thumb hole. A skin of wet paint is stretched over it: whoever goes through takes all of it along,
	the heaps jump, she waves the paw she has free, and holds the next skin ready.
]]

type Any = any

local TAU = 2 * math.pi
local V = Vector3.new
local SIZE = 2.6 -- the recipe is drawn smaller than it is
local HOLE = 91 * SIZE -- from the middle of the palette to the middle of its hole
local REACH = 760 -- studs up and down in which she moves
local BEATS = 4
local FACE = math.rad(41) -- where she looks over the edge, seen from the tower, from the middle of the way
local PAWS = { math.rad(21), math.rad(64) }
local COLOURS = { 0xFF4A38, 0xFF9326, 0xFFD834, 0x4CC86A, 0x3796F2, 0x9A5CEB }
local HEAPS = { 96, 142, 188, 234, 280, 322 } -- degrees from the hole

local Palette = {}

local function colour(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function around(angle: number, radius: number, up: number): Vector3
	return V(math.sin(angle) * radius, up, math.cos(angle) * radius)
end

-- The frame of the palette: +z goes to where the way comes through.
local function ground(place: Any): CFrame
	local own = place.Data.palette
	return CFrame.new(0, place.Floor, 0) * CFrame.Angles(0, own.yaw, 0) * CFrame.new(0, 0, own.off)
end

local function add(place: Any, name: string, scale: number, more: Any?): Any
	local options = more or {}
	options.scale, options.shadow = scale, false
	return place:Put(name, CFrame.new(0, 0, 40000), options)
end

local function pose(place: Any, beat: number)
	local own = place.Data.palette
	local home = ground(place)
	local rest = home
		* CFrame.new(around(FACE, 372, 34 + 5 * math.sin(beat / 8 * TAU)))
		* CFrame.Angles(0, FACE + math.pi - 0.5, 0)
	-- Her face goes with whoever flies here, as far as a neck allows.
	local want = rest:PointToObjectSpace(own.eye)
	local turn = math.clamp(math.atan2(want.X, want.Z), -0.8, 0.8)
	local nod = math.clamp(math.atan2(want.Y, math.sqrt(want.X ^ 2 + want.Z ^ 2)), -0.9, 1)
	own.turn += (turn - own.turn) * own.pull
	own.nod += (nod - own.nod) * own.pull
	own.head:PivotTo(
		rest
			* CFrame.Angles(0, own.turn, 0)
			* CFrame.Angles(-own.nod, 0, 0.07 * math.sin(beat / BEATS * TAU / 2))
	)
	-- The one paw holds, the other waves when somebody has come through.
	for index, paw in own.paws do
		local lift = if index == 1 and own.since
			then soft(own.since / 0.3) * (1 - soft((own.since - 1.7) / 0.6))
			else 0
		local tap = 0.5 + 0.5 * math.sin(beat / 2 * TAU + index * 2)
		paw:PivotTo(
			home
				* CFrame.new(around(PAWS[index], 336 + 20 * lift, 12 + 5 * tap + 64 * lift))
				* CFrame.Angles(0, PAWS[index] + math.pi, 0)
				* CFrame.Angles(-1.35 * lift, 0, 0.5 * lift * math.sin((own.since or 0) * 14))
		)
	end
end

function Palette.Build(place: Any)
	local own = {
		yaw = 0,
		off = 0,
		turn = 0,
		nod = 0,
		pull = 1,
		eye = Vector3.zero,
		board = add(place, "painted/palette", SIZE),
		skin = add(place, "painted/film", SIZE * 1.02),
		head = add(place, "painted/fox_head", 2.25),
		paws = { add(place, "painted/fox_paw", 2.2), add(place, "painted/fox_paw", 2.2) },
		heaps = {},
	} :: Any
	for index, tone in COLOURS do
		-- Body and face are one: same phase, same turn, same hop.
		for _, name in { "painted/heap", "painted/heap_face" } do
			local thing, life = add(place, name, 2.1 + 0.3 * math.sin(index * 2.4), {
				colour = if name == "painted/heap" then colour(tone) else nil,
				live = { breathe = 0.035, period = BEATS, phase = index / 6, far = 1000 },
			})
			table.insert(own.heaps, { thing = thing, life = life, angle = math.rad(HEAPS[index]) })
		end
	end
	place.Data.palette = own
	Palette.Gate(place, V(HOLE, 0, 0))
	own.built = true
end

-- It is held so that the hole lies under the way.
function Palette.Gate(place: Any, at: Vector3)
	local own = place.Data.palette
	own.yaw = math.pi / 2 - math.atan2(at.Z, at.X)
	own.off = math.clamp(math.sqrt(at.X * at.X + at.Z * at.Z), HOLE * 0.75, HOLE * 1.25) - HOLE
	local home = ground(place)
	place:Carry(own.board, home)
	place:Carry(own.skin, home * CFrame.new(0, 0, HOLE))
	for _, heap in own.heaps do
		local spot = around(heap.angle, 88 * SIZE, 9)
		-- They look at the hole: that is where everything interesting comes from.
		local look = V(0, 9, HOLE) - spot
		place:Carry(heap.thing, home * CFrame.new(spot) * CFrame.Angles(0, math.atan2(look.X, look.Z), 0))
	end
	own.eye = home * V(0, 0, HOLE)
	pose(place, 0)
end

function Palette.Step(place: Any, beat: number, dt: number)
	local own = place.Data.palette
	if not (own and own.built) then
		return
	end
	local eye = place:Eye()
	if math.abs(eye.Y - place.Floor) > REACH then
		return
	end
	own.eye = eye
	own.pull = 1 - math.exp(-5 * dt)
	if own.since then
		own.since += dt
		if own.since > 2.6 then
			own.since = nil
			place:Carry(own.skin, ground(place) * CFrame.new(0, 0, HOLE))
		end
	end
	pose(place, beat)
end

function Palette.Burst(place: Any, cframe: CFrame, up: boolean)
	local own = place.Data.palette
	local fx, sound = place.Stage.Fx, place.Stage.Sound
	if own and own.built then
		own.since = 0
		place:Carry(own.skin, CFrame.new(0, 0, 40000))
	end
	for index, tone in COLOURS do
		local a = index / #COLOURS * TAU
		fx:Burst("paint", cframe.Position + V(math.cos(a), 0, math.sin(a)) * 26, {
			colour = colour(tone),
			size = if up then 3.6 else 2.6,
		})
	end
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
	if sound then
		sound:Play("splat", { at = cframe.Position, volume = 0.9, pitch = 0.8 })
		sound:Play("splash", { at = cframe.Position, volume = 0.7 })
	end
end

return Palette
