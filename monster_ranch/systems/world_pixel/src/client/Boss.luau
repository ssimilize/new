--[[
	Boss: the giant of Pixel Land, the final boss nobody ever reached. He is a sprite: he moves in steps, eight to a beat, and never in between.
	There is only one of him; a moment tells him where he is and how he feels.

		Boss.New(place, scale) -> boss
		Boss.Pose(boss, foot, { look, hop, nod, left, right, umbrella })      foot: where he stands, front +z. look = "mean" "joy" "shut";
		                          hop = dots he is off the ground; nod = dots his head has sunk; left, right = { x, y } where his
		                          claws are, in dots from his chest, outwards and up
		Boss.Build(place, foot, scale)       the one who lives here         Boss.Step(place, beat)
		Boss.Lend(place, { foot, share, look, left, right, hop, umbrella })  for this frame. share 0 = at home, 1 = there
		Boss.Grid(x, n) -> x in steps of 1/n
]]

type Any = any

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, 0, 40000)
local TAU = 2 * math.pi
local LOOKS = { "mean", "joy", "shut" }

local Boss = {}
Boss.BIG = 2.2 -- how large the one who lives here is

function Boss.Grid(x: number, n: number): number
	return math.floor(x * n + 0.5) / n
end

function Boss.New(place: Any, scale: number): Any
	local at = place:At(0.5, 0, 0)
	local function put(name: string): any
		local thing, life = place:Put(
			"pixel/" .. name,
			at,
			{ scale = scale, shadow = false, stay = true, live = { far = 3000 } }
		)
		return { thing = thing, life = life }
	end
	local boss: Any = { scale = scale, looks = {} }
	boss.body, boss.head = put("boss_body"), put("boss_head")
	for _, look in LOOKS do
		boss.looks[look] = put("boss_" .. look)
	end
	boss.left, boss.right = put("boss_hand"), put("boss_hand")
	boss.umbrella = put("umbrella")
	return boss
end

-- What Life moves is told to Life; with reduced motion, or in a picture without one, the thing itself is moved.
local function move(one: any, cframe: CFrame)
	if one.life then
		one.life:Move(cframe)
	else
		one.thing:PivotTo(cframe)
	end
end

function Boss.Pose(boss: Any, foot: CFrame, options: Any)
	local s, o = boss.scale, options
	local function dot(x: number): number
		return math.round(x) * s
	end
	local body = foot * C(0, dot(o.hop or 0), 0)
	move(boss.body, body)
	local head = body * C(dot(o.tilt or 0), dot(21 - (o.nod or 0)), s * 2)
	move(boss.head, head)
	for _, look in LOOKS do
		move(boss.looks[look], if o.look == look then head else AWAY)
	end
	for side = -1, 1, 2 do
		local hand = (if side < 0 then o.left else o.right) or { 24, 8 }
		move(
			if side < 0 then boss.left else boss.right,
			body * C(side * dot(hand[1]), dot(hand[2]), dot(hand[3] or 7)) * A(0, 0, hand[4] or 0)
		)
	end
	move(
		boss.umbrella,
		if o.umbrella
			then body * C(dot((o.right or { 24 })[1]), dot((o.right or { 0, 8 })[2] + 2), dot(4))
			else AWAY
	)
end

function Boss.Build(place: Any, foot: CFrame, scale: number)
	place.Data.boss = { boss = Boss.New(place, scale), foot = foot, lent = {} }
end

function Boss.Lend(place: Any, lent: Any)
	if place.Data.boss then
		table.insert(place.Data.boss.lent, lent)
	end
end

function Boss.Step(place: Any, beat: number)
	local data = place.Data.boss
	if not data then
		return
	end
	-- At home he has fallen asleep on duty; somebody comes, and he shows his teeth at once. He turns in sixteenths of a circle.
	local to = (place:Eye() - data.foot.Position) * Vector3.new(1, 0, 1)
	local turn = if to.Magnitude > 1 then math.atan2(to.X, to.Z) else 0
	local foot = C(data.foot.Position) * A(0, Boss.Grid(turn, 16 / TAU), 0)
	local eighth = math.floor(beat * 8)
	local bob = if eighth % 8 < 4 then 0 else 1
	local pose: Any = {
		look = "mean",
		nod = bob,
		left = { 25, 6 + bob },
		right = { 25, 7 - bob },
	}
	for _, lent in data.lent do
		if lent.share > 0.05 then
			foot = if lent.share >= 1 then lent.foot else foot:Lerp(lent.foot, Boss.Grid(lent.share, 12))
			if lent.share > 0.3 then
				pose = lent
			end
		end
	end
	table.clear(data.lent)
	Boss.Pose(data.boss, foot, pose)
end

return Boss
