--[[
	Medusa: the ground of Jelly Lagoon is a jellyfish as large as a village, and the tower stands on her head like a hat. From below
	one sees her light, four ribbons and all the arms that hang from her skirt; from above her face, wide awake, looking up.

	The way goes through her mouth. A bubble of gum closes it: whoever comes bursts it, her eyes squeeze shut, a wave runs through
	all her arms, and two seconds later she blows the next one.
]]

type Any = any

local TAU = 2 * math.pi
local V = Vector3.new
local SIZE = 2.6 -- the recipe is drawn smaller than she is
local HOLE = 91 * SIZE -- from her middle to the middle of her mouth
local LIP = 41 -- how high her mouth lies over her skirt
local REACH = 760 -- studs up and down in which she moves
local ARMS, RIBBONS = 11, 4
local AGAIN = 2.2 -- seconds until the next bubble
local TINTS = { Color3.fromRGB(255, 122, 196), Color3.fromRGB(125, 245, 234), Color3.fromRGB(255, 208, 234) }

local Medusa = {}

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function around(angle: number, radius: number, up: number): Vector3
	return V(math.sin(angle) * radius, up, math.cos(angle) * radius)
end

-- Her frame: +z goes to where the way comes through.
local function ground(place: Any): CFrame
	local own = place.Data.medusa
	return CFrame.new(0, place.Floor, 0) * CFrame.Angles(0, own.yaw, 0) * CFrame.new(0, 0, own.off)
end

local function add(place: Any, name: string, scale: number, more: Any?): Any
	local options = more or {}
	options.scale, options.shadow = scale, false
	return place:Put(name, CFrame.new(0, 0, 40000), options)
end

-- Drawn on her back: turned over.
local OVER = CFrame.Angles(-math.pi / 2, 0, 0)

local function pose(place: Any, beat: number)
	local own = place.Data.medusa
	-- She pulses, four beats a stroke: her skirt sinks a little while her arms still rise.
	local pulse = math.sin(beat / 4 * TAU)
	local home = ground(place) * CFrame.new(0, 4 * pulse - LIP, 0)
	local gulp = if own.since then math.exp(-own.since * 2.4) * math.sin(own.since * 11) else 0
	local body = home
		* CFrame.Angles(0.02 * math.sin(beat / 8 * TAU) + 0.03 * gulp, 0, 0.02 * math.cos(beat / 8 * TAU))
	local turned = body * OVER
	own.bell:PivotTo(turned)
	own.light:PivotTo(turned)
	-- Asleep she is never; her lids come down when somebody flies through, and once in a while by themselves.
	local shut = own.since ~= nil and own.since < 0.7 or beat % 16 > 15.7
	own.lids:PivotTo(if shut then turned else CFrame.new(0, 0, 40000))
	for index, arm in own.arms do
		local late = math.sin((beat - index * 0.21) / 4 * TAU)
		local blow = if own.since
			then math.exp(-own.since * 1.3) * math.sin(own.since * 7 - arm.far * 0.012) * soft(own.since * 3)
			else 0
		arm.thing:PivotTo(
			body
				* CFrame.new(around(arm.angle, arm.radius, arm.up))
				* CFrame.Angles(0, arm.angle, 0)
				* CFrame.Angles(
					0.12 - 0.1 * late + 0.5 * blow,
					0,
					0.09 * math.sin(beat / 8 * TAU + index * 1.7)
				)
		)
	end
	-- The bubble: it swells out of her mouth, and trembles.
	local grown = if own.since then soft((own.since - AGAIN) / 0.9) else 1
	own.gum:PivotTo(
		if grown > 0
			then body
				* CFrame.new(0, LIP - 46 * (1 - grown) + 1.6 * math.sin(beat * math.pi), HOLE)
				* CFrame.Angles(0, beat * 0.2, 0.06 * math.sin(beat * math.pi / 2))
			else CFrame.new(0, 0, 40000)
	)
end

function Medusa.Build(place: Any)
	local own = {
		yaw = 0,
		off = 0,
		bell = add(place, "jelly/bell", SIZE),
		light = add(place, "jelly/bell_light", SIZE),
		lids = add(place, "jelly/bell_lids", SIZE),
		gum = add(place, "jelly/gum", 2.1),
		arms = {},
	} :: Any
	for index = 1, ARMS do
		-- None where the way comes in.
		local angle = math.rad(34 + (index - 1) / (ARMS - 1) * 292)
		table.insert(own.arms, {
			thing = add(place, "jelly/tentacle", 1.5 + 0.35 * (index % 3), { colour = TINTS[index % 3 + 1] }),
			angle = angle,
			radius = 118 * SIZE,
			up = -8,
			far = (around(angle, 118 * SIZE, 0) - V(0, 0, HOLE)).Magnitude,
		})
	end
	for index = 1, RIBBONS do
		local angle = (index - 0.5) / RIBBONS * TAU
		table.insert(own.arms, {
			thing = add(place, "jelly/ribbon", 1.7),
			angle = angle,
			radius = 74,
			up = 62,
			far = (around(angle, 74, 0) - V(0, 0, HOLE)).Magnitude,
		})
	end
	place.Data.medusa = own
	Medusa.Gate(place, V(HOLE, 0, 0))
	own.built = true
end

-- She turns so that her mouth is under the way.
function Medusa.Gate(place: Any, at: Vector3)
	local own = place.Data.medusa
	own.yaw = math.pi / 2 - math.atan2(at.Z, at.X)
	own.off = math.clamp(math.sqrt(at.X * at.X + at.Z * at.Z), HOLE * 0.75, HOLE * 1.25) - HOLE
	pose(place, 0)
end

function Medusa.Step(place: Any, beat: number, dt: number)
	local own = place.Data.medusa
	if not (own and own.built) then
		return
	end
	if math.abs(place:Eye().Y - place.Floor) > REACH then
		return
	end
	if own.since then
		own.since += dt
		if own.since > AGAIN + 1 then
			own.since = nil
		end
	end
	pose(place, beat)
end

function Medusa.Burst(place: Any, cframe: CFrame, up: boolean)
	local own = place.Data.medusa
	local fx, sound = place.Stage.Fx, place.Stage.Sound
	if own and own.built then
		own.since = 0
	end
	fx:Burst("splash", cframe.Position, { colour = place.Colours.second, size = if up then 6 else 4 })
	fx:Burst("bubbles", cframe.Position, { size = if up then 5 else 3 })
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
	if sound then
		sound:Play("pop", { at = cframe.Position, volume = 1, pitch = 0.6 })
		sound:Play("wobble", { at = cframe.Position, volume = 0.8 })
	end
end

return Medusa
