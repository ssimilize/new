--[[
	King: the giant of the Sugar Kingdom, a pudding. He stands on his plate and wobbles: his whole body is stretched and bent around his
	foot, and crown and cherry come a moment later. There is only one of him; a moment tells him where he is and how he feels.

		King.New(place, scale) -> king
		King.Pose(king, foot, { squash, lean, turn, look, left, right, hop, sceptre })    foot: where he stands, front +z.
		                          squash 1 = as he was made, 0.8 = flat and wide; lean, turn = radians to his right and to the lens;
		                          look = "stern" "laugh"; left, right = radians his arms are lifted; hop = how high crown and cherry are
		King.Build(place, foot, scale)     the one who lives here       King.Step(place, beat)
		King.Lend(place, { foot, share, look, wobble, hop, cherry })    for this frame. share 0 = at home, 1 = there; wobble 0 to 1 = how much
		                          he shakes; cherry = false: somebody else has it
]]

type Any = any

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, 0, 40000)
local TAU = 2 * math.pi

local King = {}

function King.New(place: Any, scale: number): Any
	local at = place:At(0.5, 0, 0)
	local function put(name: string): any
		local thing, life = place:Put(
			"sugar/" .. name,
			at,
			{ scale = scale, shadow = false, stay = true, live = { far = 3000 } }
		)
		return { thing = thing, life = life }
	end
	return {
		scale = scale,
		body = put("king"),
		stern = put("king_stern"),
		laugh = put("king_laugh"),
		crown = put("king_crown"),
		cherry = put("cherry"),
		left = put("king_arm"),
		right = put("king_arm"),
		sceptre = put("king_sceptre"),
		plate = put("king_plate"),
	}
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

function King.Pose(king: Any, foot: CFrame, options: Any)
	local s, o = king.scale, options
	local tall = o.squash or 1
	local wide = 1 / math.sqrt(math.max(0.3, tall))
	local size = Vector3.new(wide, tall, wide)
	local body = foot * A(o.turn or 0, 0, -(o.lean or 0))
	move(king.plate, foot)
	move(king.body, body, size)
	move(king.stern, if o.look == "stern" then body else AWAY, size)
	move(king.laugh, if o.look == "laugh" then body else AWAY, size)
	-- What stands on his head is late, and hops.
	local hop = o.hop or 0
	local head = body * C(0, (41.6 * tall + hop * 9) * s, 0) * A(-(o.turn or 0) * 0.6, 0, (o.lean or 0) * 0.7)
	move(king.crown, head)
	move(
		king.cherry,
		if o.cherry == false
			then AWAY
			else head * C(0, (13.4 + hop * 12) * s, 0) * A(0, 0, math.sin(hop * 5) * 0.4)
	)
	for side = -1, 1, 2 do
		local lift = (if side < 0 then o.left else o.right) or 0
		local shoulder = body
			* C(side * 23.4 * wide * s, 17 * tall * s, 9 * wide * s)
			* A(0, side * 0.72, 0)
			* A(0.2 - lift, 0, 0)
		move(if side < 0 then king.left else king.right, shoulder)
		if side > 0 then
			move(king.sceptre, shoulder * C(0.6 * s, 0.4 * s, 16 * s) * A(lift * 0.85 - 0.1, 0, -0.16))
		end
	end
end

function King.Build(place: Any, foot: CFrame, scale: number)
	place.Data.king = { king = King.New(place, scale), foot = foot, lent = {} }
end

function King.Lend(place: Any, lent: Any)
	if place.Data.king then
		table.insert(place.Data.king.lent, lent)
	end
end

function King.Step(place: Any, beat: number)
	local data = place.Data.king
	if not data then
		return
	end
	-- At home he looks at whoever comes, and breathes.
	local to = (place:Eye() - data.foot.Position) * Vector3.new(1, 0, 1)
	local turn = if to.Magnitude > 1 then math.atan2(to.X, to.Z) else 0
	data.turn = if data.turn
		then data.turn + math.clamp((turn - data.turn + math.pi) % TAU - math.pi, -0.03, 0.03)
		else turn
	local foot = C(data.foot.Position) * A(0, data.turn, 0)
	local look, wobble, hop, cherry = "stern", 0.12, 0, true
	for _, lent in data.lent do
		foot = foot:Lerp(lent.foot, lent.share)
		if lent.share > 0.3 then
			look, wobble, hop = lent.look or look, lent.wobble or wobble, lent.hop or 0
			cherry = lent.cherry ~= false
		end
	end
	table.clear(data.lent)
	-- Twice a beat up and down, once to each side: a pudding, not a ball.
	local wave = beat * TAU
	King.Pose(data.king, foot, {
		squash = 1 + 0.17 * wobble * math.sin(wave * 2),
		lean = 0.2 * wobble * math.sin(wave + 0.6),
		turn = 0.1 * wobble * math.sin(wave * 2 + 1),
		look = look,
		left = 0.35 + 0.7 * wobble * math.sin(wave * 2 + 0.4),
		right = 0.75 + 0.5 * wobble * math.sin(wave * 2 - 0.4),
		hop = hop,
		cherry = cherry,
	})
end

return King
