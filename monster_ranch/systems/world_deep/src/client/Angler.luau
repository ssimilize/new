--[[
	Angler: the giant of the Midnight Sea. At home he sits in his bed, an open shell, the blanket at his chin and the lamp on, and looks
	at whoever comes, because he cannot sleep. There is only one of him; a moment tells him where he is and how he feels.

		Angler.New(place, scale) -> fish
		Angler.Pose(fish, at, { look, jaw, lamp, swing, flap, shiver, dark, plush })       at: the middle of his body, front +z. look =
		                          "scared" "glad"; jaw = 0 shut, 1 open as wide as it goes; lamp = "on" "off"; swing = radians the lamp swings;
		                          flap = fins up; shiver = how much he trembles; dark = one sees his eyes and his lamp and nothing else;
		                          plush = false: he has left the whale at home
		Angler.Build(place, at, scale)          the one who lives here, at = the 0 of his bed       Angler.Step(place, beat)
		Angler.Lend(place, { at, share, ... })  for this frame, with everything Pose knows. share 0 = at home, 1 = there
]]

type Any = any

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -6000, 0)
local TAU = 2 * math.pi

local Angler = {}
Angler.Lying = 21 -- his middle over the 0 of the bed, in studs of the kit

function Angler.New(place: Any, scale: number): Any
	local at = place:At(0.5, 0, 0)
	local function put(name: string): any
		local thing, life = place:Put(
			"deep/" .. name,
			at,
			{ scale = scale, shadow = false, stay = true, live = { far = 3000 } }
		)
		return { thing = thing, life = life }
	end
	return {
		scale = scale,
		body = put("angler"),
		jaw = put("angler_jaw"),
		scared = put("angler_scared"),
		glad = put("angler_glad"),
		on = put("lamp"),
		off = put("lamp_off"),
		cap = put("nightcap"),
		left = put("angler_fin"),
		right = put("angler_fin"),
		plush = put("plush"),
	}
end

-- What Life moves is told to Life; with reduced motion, or in a picture without one, the thing itself is moved.
local function move(one: any, cframe: CFrame)
	if one.life then
		one.life:Move(cframe)
	else
		one.thing:PivotTo(cframe)
	end
end

function Angler.Pose(fish: Any, at: CFrame, options: Any)
	local s, o = fish.scale, options
	local open = o.jaw or 0
	-- When the mouth opens, the head goes back.
	local head = at * A(-0.2 * open, 0, 0)
	local seen = not o.dark
	move(fish.body, if seen then head else AWAY)
	move(fish.jaw, if seen then at * C(0, -4 * s, -8 * s) * A(0.52 * open, 0, 0) else AWAY)
	move(fish.scared, if o.look == "scared" then head else AWAY)
	move(fish.glad, if o.look == "glad" then head else AWAY)
	local lamp = head * C(0, 13.4 * s, 3 * s) * A(o.nod or 0, 0, o.swing or 0)
	move(fish.on, if o.lamp == "off" then AWAY else lamp)
	move(fish.off, if o.lamp == "off" then lamp else AWAY)
	move(fish.cap, if seen then head * C(0, 12.4 * s, -5.6 * s) * A(-0.3, 0, -0.12) else AWAY)
	for side = -1, 1, 2 do
		local root = at
			* C(side * 12.4 * s, -3 * s, 1 * s)
			* A(0, if side < 0 then math.pi else 0, 0)
			* A(0, 0, -0.3 + (o.flap or 0))
		move(if side > 0 then fish.left else fish.right, if seen then root else AWAY)
	end
	move(
		fish.plush,
		if seen and o.plush ~= false then at * C(11 * s, -6.4 * s, 12 * s) * A(0.1, -0.5, 0.25) else AWAY
	)
end

function Angler.Build(place: Any, at: CFrame, scale: number)
	local put = { scale = scale, shadow = false, stay = true }
	place.Data.angler = {
		fish = Angler.New(place, scale),
		at = at,
		bed = place:Put("deep/bed", at, put),
		quilt = place:Put("deep/quilt", at, put),
		lent = {},
	}
end

function Angler.Lend(place: Any, lent: Any)
	if place.Data.angler then
		table.insert(place.Data.angler.lent, lent)
	end
end

function Angler.Step(place: Any, beat: number)
	local data = place.Data.angler
	if not data then
		return
	end
	local to = (place:Eye() - data.at.Position) * Vector3.new(1, 0, 1)
	local turn = if to.Magnitude > 1 then math.atan2(to.X, to.Z) else 0
	data.turn = if data.turn
		then data.turn + math.clamp((turn - data.turn + math.pi) % TAU - math.pi, -0.03, 0.03)
		else turn
	-- The bed drifts on the current, and turns with him.
	local bed = C(data.at.Position) * C(0, 2 * math.sin(beat * math.pi / 4), 0) * A(0, data.turn, 0)
	data.bed:PivotTo(bed)
	data.quilt:PivotTo(bed)
	local at = bed * C(0, Angler.Lying * data.fish.scale, 0)
	-- Awake, of course: teeth that chatter very softly, a lamp that swings.
	local pose: Any = {
		look = "scared",
		jaw = 0.05 + 0.05 * math.abs(math.sin(beat * TAU)),
		swing = 0.07 * math.sin(beat * math.pi / 2),
		flap = 0.1 * math.sin(beat * math.pi / 2),
	}
	for _, lent in data.lent do
		at = at:Lerp(lent.at, lent.share)
		if lent.share > 0.3 then
			pose = lent
		end
	end
	table.clear(data.lent)
	if pose.shiver then
		at *= C(0.7 * pose.shiver * math.sin(beat * TAU * 6), 0, 0)
	end
	Angler.Pose(data.fish, at, pose)
end

return Angler
