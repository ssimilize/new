--[[
	King: King Pudding from the Sugar Kingdom, out for a walk. His whole body is stretched and bent around his foot, and crown and cherry come
	a moment later.

		King.Names() -> { recipe }         what he is made of
		King.new(ctx, scale) -> figure
		figure:Pose(foot, how)             foot: where he stands, front +z. how = { now, mood, squash, share = of his wish, hop, bare = without cherry }
		figure:Destroy()
]]

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, 0, 40000)

local King = {}
King.__index = King

function King.Names(): { string }
	return {
		"dusk/king",
		"dusk/king_stern",
		"dusk/king_laugh",
		"dusk/king_crown",
		"dusk/king_arm",
		"dusk/king_sceptre",
		"dusk/king_plate",
		"dusk/cherry",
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

local function pose(king: any, foot: CFrame, o: any)
	local s = king.scale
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

function King.new(ctx: any, scale: number): any
	local self = setmetatable({ ctx = ctx, things = {} }, King)
	local function put(name: string): any
		local thing = ctx.World.Kit:Put("dusk/" .. name, C(0, -4000, 0), { scale = scale })
		table.insert(self.things, thing)
		return { thing = thing, life = ctx.World.Life:Add(thing, { far = 4000 }) }
	end
	self.king = {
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
	return self
end

function King:Pose(foot: CFrame, how: any)
	local now, mood = how.now, how.mood
	local happy = mood == "glad" or mood == "joy" or mood == "goes"
	local wobble = if mood == "joy" then 0.7 elseif happy then 0.5 else 0.14 + 0.6 * how.share
	local wave = now * 5.6
	pose(self.king, foot, {
		squash = how.squash * (1 + 0.07 * wobble * math.sin(wave * 2)),
		lean = 0.13 * wobble * math.sin(wave),
		turn = 0.09 * math.sin(now * 0.7),
		look = if happy or how.share > 0.55 then "laugh" else "stern",
		left = if happy
			then 1.5 + 0.4 * math.sin(wave)
			else (how.open or 0) * 0.9 + 0.35 + 0.5 * wobble * math.sin(wave),
		right = if happy
			then 1.5 - 0.4 * math.sin(wave)
			else (how.open or 0) * 0.9 + 0.7 + 0.4 * wobble * math.sin(wave + 1),
		hop = how.hop,
		cherry = not how.bare,
	})
end

function King:Destroy()
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
end

return King
