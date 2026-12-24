--[[
	Sheep: the giant of the Block Meadow, the only round one. At home he sits on his hill and hopes that nobody notices: eight corners
	of foam hang on him. There is only one of him; a moment tells him where he is and how he feels.

		Sheep.New(place, scale) -> sheep                 Sheep.RADIUS   of his body, at scale 1, wool and all
		Sheep.Pose(sheep, middle, { look, corners, spin, squash })      middle: his middle, front +z. look = "shy" "joy";
		                          corners = 0 on him, more = how far they have flown (1 = 60 studs at scale 1), false = without them;
		                          squash = 1 as he is, 0.9 = lower and wider
		Sheep.Build(place, middle, scale)      the one who lives here   Sheep.Step(place, beat)
		Sheep.Lend(place, { at, share, look, corners, squash })        for this frame. share 0 = at home, 1 = there
]]

type Any = any

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -6000, 0)
local TAU = 2 * math.pi

local Sheep = {}
Sheep.RADIUS = 29.5

function Sheep.New(place: Any, scale: number): Any
	local at = place:At(0.5, 0, 0)
	local function put(name: string, size: number): any
		local thing, life = place:Put(
			"meadow/" .. name,
			at,
			{ scale = scale * size, shadow = false, stay = true, live = { far = 3000 } }
		)
		return { thing = thing, life = life }
	end
	local sheep: Any = { scale = scale, corners = {} }
	sheep.body, sheep.head = put("sheep", 1), put("sheep_head", 1)
	sheep.shy, sheep.joy = put("sheep_shy", 1), put("sheep_joy", 1)
	for index = 1, 8 do
		sheep.corners[index] = put("corner", 1.15)
	end
	return sheep
end

-- What Life moves is told to Life; with reduced motion, or in a picture without one, the thing itself is moved.
local function move(one: any, cframe: CFrame, size: Vector3?)
	if one.life then
		one.life:Move(cframe)
		one.life:Stretch(size or Vector3.one)
	else
		one.thing:PivotTo(cframe)
	end
end

-- The eight corners: which way each one points, and the turn (never a mirror) that takes (1, 1, 1) there.
local CORNERS = {}
for index = 0, 7 do
	local quarter, low = index % 4, index > 3
	-- Four around the top; for the bottom the whole thing is laid on its side once, which swaps up and down.
	local turn = A(0, quarter * math.pi / 2, 0) * (if low then A(0, 0, -math.pi / 2) else CFrame.identity)
	CORNERS[index + 1] = { turn * Vector3.new(1, 1, 1), turn }
end

function Sheep.Pose(sheep: Any, middle: CFrame, options: Any)
	local s, o = sheep.scale, options
	local tall = o.squash or 1
	local wide = 1 / math.sqrt(math.max(0.3, tall))
	local size = Vector3.new(wide, tall, wide)
	move(sheep.body, middle, size)
	move(sheep.head, middle, size)
	move(sheep.shy, if o.look == "shy" then middle else AWAY, size)
	move(sheep.joy, if o.look == "joy" then middle else AWAY, size)
	local flown = o.corners
	for index, corner in sheep.corners do
		if flown == false then
			move(corner, AWAY)
		else
			local way, turn = CORNERS[index][1], CORNERS[index][2]
			local far = flown or 0
			-- He is a cube 53 wide, as far as he is concerned. They fly off turning, and sink.
			local spot = way * (26.5 + 40 * far) * s + Vector3.new(0, -50 * far * far * s, 0)
			move(corner, middle * C(spot) * A(far * 5 + index * far, far * 4, 0) * turn)
		end
	end
end

function Sheep.Build(place: Any, middle: CFrame, scale: number)
	place.Data.sheep = { sheep = Sheep.New(place, scale), at = middle, lent = {} }
end

function Sheep.Lend(place: Any, lent: Any)
	if place.Data.sheep then
		table.insert(place.Data.sheep.lent, lent)
	end
end

function Sheep.Step(place: Any, beat: number)
	local data = place.Data.sheep
	if not data then
		return
	end
	local to = (place:Eye() - data.at.Position) * Vector3.new(1, 0, 1)
	local turn = if to.Magnitude > 1 then math.atan2(to.X, to.Z) else 0
	data.turn = if data.turn
		then data.turn + math.clamp((turn - data.turn + math.pi) % TAU - math.pi, -0.03, 0.03)
		else turn
	-- At home he holds still like a cube. He only breathes.
	local at = C(data.at.Position) * A(0, data.turn, 0.02 * math.sin(beat * math.pi))
	local look, corners, squash = "shy", 0, 1 + 0.012 * math.sin(beat * math.pi)
	for _, lent in data.lent do
		at = at:Lerp(lent.at, lent.share)
		if lent.share > 0.3 then
			look, corners, squash = lent.look or look, lent.corners, lent.squash or 1
			if corners == nil then
				corners = 0
			end
		end
	end
	table.clear(data.lent)
	Sheep.Pose(data.sheep, at, { look = look, corners = corners, squash = squash })
end

return Sheep
