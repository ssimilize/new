--!native
--[[
	Coloured In. The printed back of a page is slapped over the picture and turned away: an empty page, and she is only a line on
	it. Above her comes the nib of a pen as large as a house, and it has been dipped too deep. One drop. She holds out a hand, it
	misses her, and the ink runs over the page in every direction and will not stay a blot: it draws hills, a house, flowers, a
	crooked sun with a face, a dog that sleeps. Then the dots come, too large, right, too small to see, and that is colour. She gets
	hers last, from the feet up. The pen writes her name, everybody runs through the picture, and the page is turned.
	What stays: the page she got up from stands behind her, with the sun looking over its edge.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Inkwell = require(Build.Inkwell)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, min, floor, pi, clamp =
	math.sin, math.cos, math.exp, math.min, math.floor, math.pi, math.clamp
local at, soft, out, into, pop, hop = Ease.at, Ease.soft, Ease.out, Ease.into, Ease.pop, Ease.hop

local HALL, NIB, SWELL, FALL, HIT, DRAW = 0.28, 0.95, 1.2, 1.5, 2.05, 2.16
local DOTS, SMALL, FINE, FULL = 3.2, 3.46, 3.7, 3.9
local RISE, BORN, NAME, TURN, DAY, END = 4.0, 4.3, 4.6, 6.02, 6.34, 7.3

-- Who runs through the picture when everything has a colour: when, how fast, how far back, how large.
local RUNNERS = {
	{ kind = "dog", from = 4.46, speed = 21, z = -3.4, size = 1.7, pace = 9, hop = 0.4 },
	{ kind = "bird", from = 4.74, speed = 21, z = -4.2, size = 1.6, pace = 7, hop = 0.2 },
	{ kind = "fish", from = 5.02, speed = 21, z = -3.2, size = 1.7, pace = 8, hop = 0.15 },
	-- (last to come, and through in half the time)
	{ kind = "snail", from = 5.3, speed = 42, z = -2.4, size = 1.5, pace = 13, hop = 0.05 },
}

local function first(t: number): (Vector3, Vector3, number)
	return V(0.8 - 0.6 * t, 3.4, 12.4 - 0.7 * t), V(0, 3.0, 0), 44
end
-- From below: how large the pen is, and how small she.
local function under(t: number): (Vector3, Vector3, number)
	local s = soft(clamp(t / 0.45, 0, 1))
	return V(2.0 - 0.8 * t, 1.6, 13.2 + 0.5 * t), V(0, 3.4 + 2.9 * s, -0.5), 48 + 16 * s
end
local function land(t: number): (Vector3, Vector3, number)
	local s = out(clamp(t / 0.9, 0, 1))
	return V(1.0 - 1.0 * s, 1.8 + 2.6 * s, 13.4 + 1.7 * s + 0.35 * t), V(0.3 * s, 6.2 - 0.6 * s, -3), 63
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 5)
	return V(0.8 - 0.5 * t, 2.7, 9.4 + 2.2 * s + 0.3 * t), V(0, 3.6 + 0.3 * s, 0), 58
end

local piece: any = {
	id = "stillwet",
	slot = "awakening",
	name = "Coloured In",
	line = "An empty page, and you are only a line. Then somebody dips the pen.",
	set = "stillwet",
	tier = 5,
	seconds = END,
	channels = { "main", "second", "accent", "metal", "glow", "tip" },
	budget = { particles = 80, parts = 75, lights = 0 },
}

function piece.awake(look: any, mix: any): any
	local new = table.clone(look)
	local c = table.clone(look.colours)
	-- Fresh from the printer: every colour as strong as on the first day.
	c.main = mix(c.main, 0xFFFFFF, 0.5)
	c.tip, c.glow = mix(c.tip, 0x39C6FF, 0.55), mix(c.glow, 0x8CF0FF, 0.35)
	c.metal, c.accent = mix(c.metal, 0xFFDC3C, 0.5), mix(c.accent, 0xFF3D3D, 0.35)
	new.colours, new.awake = c, true
	new.face = table.clone(look.face or {})
	new.face.eye2 = 0xFFF3A0
	return new
end

function piece.start(kit: any): any
	local c = kit.colours
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.spot.Size = V(1.4, 0.2, 1.4)
	state.drop, state.crown = Inkwell.drop(kit, "open"), Inkwell.crown(kit)
	state.sun = Inkwell.sun(kit)
	state.ink = kit:Spray(state.spot, {
		sprite = "drop",
		n = if film then 26 else 8,
		life = { 0.5, 1.0 },
		speed = if film then { 10, 22 } else { 6, 12 },
		size = { { 0, 0.5 }, { 0.7, 0.42 }, { 1, 0 } },
		colour = { c.second, c.glow },
		from = "up",
		spread = 62,
		gravity = 36,
		glow = 0,
	})
	state.bits = {}
	for i, colour in { c.metal, c.accent, c.glow } do
		state.bits[i] = kit:Spray(state.spot, {
			sprite = "drop",
			n = if film then 14 else 4,
			life = { 0.6, 1.2 },
			speed = if film then { 9, 20 } else { 5, 11 },
			size = { { 0, 0.5 }, { 0.8, 0.44 }, { 1, 0 } },
			colour = colour,
			from = "ball",
			drag = 1.6,
			gravity = 8,
			glow = 0,
			behind = 1.4,
		})
	end
	if not film then
		state.page = Inkwell.page(kit)
		return state
	end
	state.reel = Reel.new(kit, { HALL, HIT, { TURN, DAY } })
	Toon.rest()
	state.sheet, state.stroke, state.nib = Inkwell.sheet(kit), Inkwell.stroke(kit), Inkwell.nib(kit)
	state.pen = Inkwell.nib(kit)
	state.white, state.bright = Inkwell.white(kit), Inkwell.bright(kit)
	state.land, state.lawn = Inkwell.land(kit), Inkwell.lawn(kit)
	state.she, state.dog, state.run = Inkwell.she(kit), Inkwell.asleep(kit), Inkwell.run(kit)
	state.rows = Inkwell.rows(kit)
	state.runners = {}
	for i, row in RUNNERS do
		state.runners[i] = Inkwell.runner(kit, row.kind)
		Toon.rest()
	end
	state.all = {
		state.white,
		state.bright,
		state.land,
		state.lawn,
		state.she,
		state.dog,
		state.run,
		state.rows,
		state.runners,
		state.nib,
		state.pen,
		state.stroke,
		state.drop,
		state.crown,
		state.sun,
	}
	return state
end

-- The whole film in one page behind her: a drop, a blot, a line, dots, colour.
local function short(state: any, t: number)
	local kit = state.kit
	local flight = state.as == "flight"
	local own = Toon.upright(kit, kit.hero:Feet().Position)
	local size = if flight then 0.74 else 1
	local hit, line, dots, full = 0.34, 0.5, 0.68, 0.84
	if flight then
		hit, line, dots, full = 0.24, 0.34, 0.45, 0.55
	end
	local last = if flight then 1.28 else 1.52
	local gone = 1 - into(at(t, last, last + 0.24))
	local foot = if flight then 0.8 else 0
	local n = if t < hit then 1 elseif t < line then 2 elseif t < dots then 3 elseif t < full then 4 else 5
	local since = t - ({ 0, hit, line, dots, full })[n]
	local jump = if n > 1 then 0.07 * exp(-since * 9) * cos(since * 30) else 0
	local open = min(pop(t - 0.02, 0.8), 1.12) * gone
	if open > 0.04 then
		-- (it goes as a page goes: it is turned)
		state.page:Show(
			n,
			own * CFrame.new(0, foot, 1.9) * CFrame.Angles(0, 0, 0.045 + 0.012 * sin(t * 5)),
			V(size * open * (1 + jump), size * (0.25 + 0.75 * min(open, 1)) * (1 + jump), 0.3)
		)
	else
		state.page:Hide()
	end
	-- The sun was drawn over the edge.
	if n > 2 and open > 0.04 then
		local much = size * 1.12 * min(pop(t - line, 0.7), 1.15) * gone
		state.sun:Show(
			if n == 3 then 3 elseif n == 4 then 4 elseif floor(t * 9) % 4 == 0 and not flight then 6 else 5,
			own * CFrame.new(-2.75 * size, foot + 5.75 * size, 1.5) * CFrame.Angles(0, 0, 0.1 * sin(t * 6)),
			V(much, much, 0.3)
		)
	else
		state.sun:Hide()
	end
	if t < hit then
		local s = at(t, 0.04, hit)
		state.drop:Put(
			own * CFrame.new(0, foot + size * (3.4 + 7 * (1 - s * s)), 1.2),
			V(1.1, 1.4, 0.3) * size
		)
	else
		state.drop:Hide()
	end
	state.crown:Hide()
	kit:Put(state.spot, own * CFrame.new(0, foot + 3.6 * size, 1.0))
	if t >= hit and not state.done then
		state.done = true
		state.ink:Burst(8)
	end
	if t >= full and state.done == true then
		state.done = "all"
		for _, bits in state.bits do
			bits:Burst(4)
		end
	end
end

function piece.step(state: any, dt: number)
	local kit = state.kit
	local hero, t = kit.hero, state.t
	state.t = t + dt
	if state.as ~= "film" then
		return short(state, t)
	end
	local reel = state.reel
	reel:Step(t)
	local function spot(x: number, up: number, near: number?): CFrame
		return reel:Spot(x, up, near)
	end
	local inside = t >= HALL and t < DAY

	-- The back of a page over the picture: slapped on and turned away; at the end it comes over from the right and flies off.
	local eye = reel.eye
	if eye and (t < HALL + 0.42 or t > TURN and t < DAY + 0.42) then
		local begins = t < 2
		local cover = if begins then at(t, 0.03, 0.2) else at(t, TURN, DAY - 0.05)
		local leave = if begins
			then soft(at(t, HALL + 0.06, HALL + 0.42))
			else soft(at(t, DAY + 0.04, DAY + 0.42))
		local place, far = nil, 1.5 / reel.lens
		if begins then
			local fall = 1 - out(cover)
			place = CFrame.new(-2.2, 2.6 * fall, -far)
				* CFrame.Angles(0, 0, 0.3 * fall)
				* CFrame.Angles(0, 1.62 * leave, 0)
		else
			place = CFrame.new(-2.2 - 4.8 * leave, 0.7 * leave, -far)
				* CFrame.Angles(0, 0, 0.35 * leave)
				* CFrame.Angles(0, 1.62 * (1 - out(cover)), 0)
		end
		if cover > 0 and leave < 0.99 then
			-- (seen from the front its right is -X)
			state.sheet:Put(eye.CFrame * place * CFrame.Angles(0, pi, 0), V(1, 1, 0.1))
		else
			state.sheet:Hide()
		end
	else
		state.sheet:Hide()
	end

	if inside and t < BORN then
		if state.seen ~= 0 then
			state.seen = 0
			hero:Show(0)
		end
	elseif state.seen == 0 then
		state.seen = 1
		hero:Show(1)
	end
	if not inside then
		Reel.hide(state.all)
		return
	end

	-- ─── The page ───
	if t < FULL then
		state.white:Put(reel.ground)
		state.bright:Hide()
	else
		state.white:Hide()
		state.bright:Put(reel.ground)
	end
	local stage = 0
	if t >= FULL then
		stage = Inkwell.LINES + 4
	elseif t >= FINE then
		stage = Inkwell.LINES + 3
	elseif t >= SMALL then
		stage = Inkwell.LINES + 2
	elseif t >= DOTS then
		stage = Inkwell.LINES + 1
	elseif t >= DRAW then
		stage = min(floor((t - DRAW) / 0.12) + 1, Inkwell.LINES)
	end
	local since = if t >= FULL
		then t - FULL
		elseif t >= FINE then t - FINE
		elseif t >= SMALL then t - SMALL
		else t - DOTS
	local beat = if t >= DOTS then 0.035 * exp(-since * 10) * cos(since * 32) else 0
	state.land:Show(stage, spot(0, 0.03, -11), V(1, 1 + beat, 1))
	state.lawn:Show(if t < DOTS or t >= FULL then 0 elseif t < SMALL then 1 else 2, spot(0, 0.04, 0))
	local boil = floor(t * 7) % 2

	-- The sun is drawn last, and looks at her.
	local sun = if t < DRAW + 0.44
		then 0
		elseif t < DRAW + 0.58 then 1
		elseif t < DRAW + 0.72 then 2
		elseif t < DOTS then 3
		elseif t < FINE then 4
		elseif t > 5.2 and t < 5.6 then 6
		else 5
	local round = 2.5 * (1 + 2.4 * beat)
	state.sun:Show(
		sun,
		spot(9.4, 12.6, -10) * CFrame.Angles(0, 0, 0.09 * sin(t * 2.6) + 0.12),
		V(round, round, 0.3)
	)

	-- Somebody sleeps through all of it.
	if t >= DRAW + 0.3 then
		local breath = 0.05 * sin(t * 4.4)
		local size = 1.5 * min(pop(t - DRAW - 0.3, 0.8), 1.12)
		local up = t > NAME + 0.4 and t < NAME + 1.1
		state.dog:Show(
			if t < FINE then 1 + boil elseif up then 4 else 3,
			spot(-6.2, 0.03, 0.4),
			V(size * (1 - breath * 0.5), size * (1 + breath + 2 * beat), 0.3)
		)
	else
		state.dog:Hide()
	end

	-- ─── The pen, the drop ───
	local tip = V(2.3, 8.4, -0.9)
	if t > NIB and t < DRAW + 0.5 then
		local down = min(pop(t - NIB, 0.42), 1.08)
		local up = into(at(t, HIT - 0.1, DRAW + 0.4))
		local shake = 0.09 * sin(t * 40) * Ease.bump(t, SWELL, FALL, 0.1)
		state.nib:Put(
			spot(tip.X + shake + 1.5 * up, tip.Y + 13 * (1 - down) + 14 * up, tip.Z)
				* CFrame.Angles(0, 0, 0.12 - 0.02 * sin(t * 5)),
			V(1.15, 1.15, 0.3)
		)
	else
		state.nib:Hide()
	end
	if t > SWELL and t < HIT then
		local size = 1.35 * soft(at(t, SWELL, FALL))
		local s = at(t, FALL, HIT)
		local long = 1 + 0.35 * s
		state.drop:Put(
			spot(tip.X + 0.1, tip.Y - 0.75 * size + (0.9 - tip.Y) * s * s * (0.35 + 0.65 * s), -0.5),
			V(size / long ^ 0.5, size * long, 0.3)
		)
	else
		state.drop:Hide()
	end
	local wet = t - HIT
	if wet >= 0 and wet < 0.45 then
		local n = min(floor(wet / 0.13) + 1, 3)
		state.crown:Show(n, spot(tip.X, 0, -0.45), V(3.0, if n == 3 then 2.4 else 2.7, 0.3))
	else
		state.crown:Hide()
	end
	-- It runs off in every direction, and what it leaves behind is drawn.
	if wet >= 0 and t < DOTS then
		local size = 1.5 + 17 * out(at(wet, 0, 0.6))
		local dry = 1 - into(at(t, DRAW + 0.3, DOTS - 0.1))
		if dry > 0.05 then
			state.run:Put(
				spot(tip.X * dry, 0.07, 0.2) * CFrame.Angles(0, 0.3, 0),
				V(size * dry, 1, size * dry)
			)
		else
			state.run:Hide()
		end
	else
		state.run:Hide()
	end

	-- ─── She ───
	if t < BORN then
		local up = 0
		local wide, tall = 1, 1
		if wet > 0 then
			up = 1.1 * hop(at(wet, 0, 0.36))
			wide, tall = Ease.squash(wet - 0.36, 0.3)
		end
		local looks = t > NIB + 0.12 and t < DRAW + 0.5 or t > DOTS
		state.she:Show(
			(if looks then 3 else 1) + boil,
			spot(0, 0.03 + up, 0) * CFrame.Angles(0, 0, 0.02 * sin(t * 5)),
			V(wide, tall, 0.3)
		)
	else
		state.she:Hide()
	end
	-- Her colours, from the feet up.
	if t > RISE and t < BORN + 0.6 then
		state.rows:Sweep(t, RISE, BORN, function(up, near)
			return spot(0, up, near)
		end)
	else
		state.rows:Hide()
	end

	-- ─── Everybody ───
	for i, flip in state.runners do
		local row = RUNNERS[i]
		local s = t - row.from
		local x = -17 + row.speed * s
		if s > 0 and x < 20 then
			local paces = t * row.pace
			flip:Show(
				floor(paces) % 2 + 1,
				spot(x, 0.03 + row.hop * math.abs(sin(paces * pi / 2)), row.z)
					* CFrame.Angles(0, 0, -0.07 * sin(paces * pi)),
				V(row.size, row.size, 0.3)
			)
		else
			flip:Hide()
		end
	end

	-- Her name is underlined by whoever drew her.
	if t > NAME + 0.12 and t < TURN + 0.06 then
		local s = soft(at(t, NAME + 0.12, NAME + 0.62))
		local long = 2.5 * s
		reel:Over(state.stroke, -1.25, -0.9, V(math.max(s, 0.01), 0.4 + 0.6 * s, 0.1), 0, 0)
		local fly = into(at(t, NAME + 0.66, NAME + 1.0))
		if fly < 1 then
			reel:Over(
				state.pen,
				-1.25 + long + 1.6 * fly,
				-0.89 + 0.03 * sin(s * 13) + 0.5 * fly,
				V(0.046, 0.046, 0.02),
				1.22,
				1
			)
		else
			state.pen:Hide()
		end
	else
		state.stroke:Hide()
		state.pen:Hide()
	end

	kit:Put(state.spot, if t < DOTS then spot(tip.X, 0.4, -0.4) else spot(0, 3, -0.4))
end

function piece.stop(state: any)
	Reel.stop(state)
	if state.as == "film" then
		state.kit.hero:Show(1)
	end
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s.hero:Face("surprised")
			s:Duck(0.08, 7)
			s:Aura(0)
		end,
	},
	Reel.sound(0.06, "page"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "stillwet.first", first)
			s:Sound("slide")
		end,
	},
	Reel.sound(0.7, "blip"),
	{
		NIB,
		function(s)
			Away.camera(s, "stillwet.under", under)
			s:Sound("whoosh")
		end,
	},
	{
		NIB + 0.16,
		function(s)
			s:Sound("thud")
			s:Shake(0.25)
		end,
	},
	Reel.sound(SWELL + 0.04, "bubble"),
	Reel.sound(FALL, "fall"),
	{
		HIT,
		function(s)
			s:Sound("splat")
			s:Sound("splash")
			s:Shake(0.5)
			s.state.ink:Burst(26)
			Away.camera(s, "stillwet.land", land)
		end,
	},
	Reel.sound(DRAW + 0.1, "rustle"),
	Reel.sound(DRAW + 0.5, "slide"),
	{
		DOTS,
		function(s)
			s:Sound("pop")
			s:Shake(0.15)
		end,
	},
	Reel.sound(BORN - 1 + 0.02, "charge"),
	Reel.sound(SMALL, "pop"),
	Reel.sound(FINE, "pop"),
	{
		FULL,
		function(s)
			s:Sound("perfect")
			s:Shake(0.2)
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("star")
			s.hero:Face("joy")
			Away.camera(s, "stillwet.born", born)
			s:Lift(0.8, 0.15)
			s:Flash(0xFFF6D8, 0.1, 0.3)
			s:Shake(0.6)
			s:Sound("legendary")
			for _, bits in s.state.bits do
				bits:Burst(14)
			end
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, TURN - NAME - 0.02, -0.5)
			s:Sound("cheer")
		end,
	},
	Reel.sound(NAME + 0.14, "slide"),
	{
		5.2,
		function(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh")
			s:Sound("ding")
		end,
	},
	Reel.sound(TURN, "page"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("star")
			s.hero:Face("wink", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Duck(0, 0.6)
			s:Sound("pop")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.55, { "splat", "legendary" }, "surprised"),
	budget = { particles = 36, parts = 18, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.84, { "splat", "legendary" }, "surprised"),
	budget = { particles = 24, parts = 18, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
