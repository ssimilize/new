--!native
--[[
	Page One. A page turns, and she stands in a comic of ink and paper, on a roof, being heroic. Something falls through her sky
	and out of the picture. She jumps after it, over the edge, past a cat that sleeps and a mouse that reads, into the next one.
	There it comes: teeth, lines, everything. She holds up one finger. It stops. It sulks, it cracks, and out falls a small comet
	that lost its mother and is the first thing on this page in colour. She hugs it, and the colour runs over the page.
	Afterwards on the roof something very large looks into the picture. It wears curlers.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Comics = require(Build.Comics)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Reel = require(Build.Reel)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, exp, abs, min, max, pi, floor =
	math.sin, math.cos, math.exp, math.abs, math.min, math.max, math.pi, math.floor
local at, soft, into, out3, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop

local HALL, ALARM, LEAP, THERE, FALL = 0.46, 0.98, 1.3, 1.84, 1.9
local STOP, SULK, CRACK, OPEN, HUG, FLOOD = 2.34, 2.72, 2.96, 3.14, 3.42, 3.72
local BORN, NAME = 4.0, 4.75
local HOME, MAMA, KISS, SHUT, DAY = 5.85, 6.16, 6.66, 7.15, 7.3
local NEXT = 26.6 -- how far away the second picture is

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function page(t: number): (Vector3, Vector3, number)
	return V(1.4 - 0.5 * t, 4.4, 18.6 - 2.4 * t), V(1.2 - 0.4 * t, 4.3, 0), 48
end
local function leap(t: number): (Vector3, Vector3, number)
	local s = soft(at(t, 0.02, THERE - LEAP))
	return V(NEXT * s + 0.4, 4.6, 17 + 2.4 * sin(s * pi)), V(NEXT * s + 0.8, 4.4, 0), 50
end
local function fall(t: number): (Vector3, Vector3, number)
	return V(NEXT - 0.6, 2.4, 16.2 - 1.4 * t), V(NEXT + 0.7, 5.0, 0), 50
end
local function poke(t: number): (Vector3, Vector3, number)
	return V(NEXT + 0.4, 4.2, 13.2 - 0.9 * t), V(NEXT + 0.7, 4.8, 0), 46
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 3.2)
	return V(-1.8 + 1.8 * s, 0.2 + 1.3 * s, 8 + 10.8 * s - 0.5 * t), V(0, 7.5 - 0.2 * s, 0), 60
end
local function home(t: number): (Vector3, Vector3, number)
	return V(0.4, 4.2, 16.6 - 0.7 * t), V(0.6, 4.6, 0), 50
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "comet",
	slot = "awakening",
	name = "Page One",
	line = "A meteor falls on the city. You hold up one finger. It is not a meteor, it is somebody's child.",
	set = "comet",
	tier = 5,
	seconds = 8.1,
	channels = { "main", "hair" },
	budget = { particles = 120, parts = 90, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	c.hair, c.tip = mix(c.hair, 0xFF5A1E, 0.92), mix(c.tip, 0xFFE27A, 0.95)
	c.main, c.second = mix(c.main, 0xE8281E, 0.72), mix(c.second, 0xFFD22E, 0.8)
	c.metal, c.glow = mix(c.metal, 0xFFE8A0, 0.6), mix(c.glow, 0xFFD22E, 0.8)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0xF25A12, 0xFFE27A
	return new
end

-- What rains in colour: right, up, near, size, tone, when.
local RAIN = {
	{ -9, 13, -7, 0.9, 1, 0.1 },
	{ 8, 15, -9, 1.0, 2, 0.35 },
	{ -14, 9, -6, 0.8, 3, 0.55 },
	{ 13, 10, -7, 0.85, 1, 0.8 },
	{ 1, 17, -11, 1.0, 3, 1.05 },
}
local MATES = { { "frog", -6.4 }, { "chick", 6.2 }, { "mouse", 9.6 } }

function piece.start(kit: any): any
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.spot.Size = V(if film then 4 else 2, 1, 1)
	state.stars = kit:Spray(state.spot, {
		sprite = "star",
		n = if film then 44 else 12,
		life = if as == "flight" then { 0.3, 0.5 } else { 0.8, 1.7 },
		speed = if film then { 7, 20 } elseif as == "flight" then { 2, 5 } else { 4, 8 },
		size = {
			{ 0, 0 },
			{ 0.2, if film then 0.8 else 0.34 },
			{ 0.8, if film then 0.6 else 0.26 },
			{ 1, 0 },
		},
		colour = { 0xFFD22E, 0xFF7A1E, 0xFFFFFF, 0x46B4F0 },
		drag = 1.4,
		spin = { -160, 160 },
	})
	state.capes = {
		Toon.flip(kit, { Comics.cape(kit, 1, 1), Comics.cape(kit, 1, 2) }),
		Toon.flip(kit, { Comics.cape(kit, -1, 1), Comics.cape(kit, -1, 2) }),
	}
	Toon.rest()
	state.pow = Comics.pow(kit, 2)
	if not film then
		return state
	end
	state.shards = kit:Spray(state.spot, {
		sprite = "shard",
		n = 20,
		life = { 0.5, 1.0 },
		speed = { 6, 14 },
		size = { { 0, 0.9 }, { 0.7, 0.7 }, { 1, 0 } },
		colour = { 0xA8A5A2, 0x74727A, 0xD9D5CC },
		gravity = 24,
		drag = 0.6,
		spin = { -300, 300 },
	})
	state.reel = Reel.new(kit, { HALL, FALL, STOP, BORN, HOME, { SHUT, DAY } })
	state.rooms = Toon.flip(kit, { Comics.room(kit, 1), Comics.room(kit, 2) })
	Toon.rest()
	state.panels = {}
	for i = 1, 5 do
		state.panels[i] = Comics.panel(kit, i)
		Toon.rest()
	end
	local moods = {}
	for i, mood in { "grr", "cross", "sulk", "crack" } do
		moods[i] = Comics.meteor(kit, mood)
	end
	state.meteor = Toon.flip(kit, moods)
	state.tail = Toon.flip(kit, { Comics.tail(kit, 1), Comics.tail(kit, 2) })
	Toon.rest()
	state.baby = Toon.flip(kit, {
		Comics.baby(kit, "cry", 1),
		Comics.baby(kit, "cry", 2),
		Comics.baby(kit, "oh", 1),
		Comics.baby(kit, "smile", 1),
		Comics.baby(kit, "happy", 1),
		Comics.baby(kit, "happy", 2),
	})
	Toon.rest()
	state.says = Toon.flip(
		kit,
		{ Comics.say(kit, "!"), Comics.say(kit, "?"), Comics.say(kit, "heart"), Comics.say(kit, "drop") }
	)
	state.call = Comics.say(kit, "!")
	state.mother = Toon.flip(kit, { Comics.mother(kit, "look"), Comics.mother(kit, "wink") })
	Toon.rest()
	state.flood = Comics.flood(kit)
	state.rain, state.mates = {}, {}
	for i, row in RAIN do
		state.rain[i] = Comics.comet(kit, row[5])
	end
	Toon.rest()
	for i, row in MATES do
		state.mates[i] =
			Toon.flip(kit, { Comics.mate(kit, row[1], "happy", 1), Comics.mate(kit, row[1], "happy", 2) })
	end
	state.leaf = Comics.leaf(kit)
	state.all = {
		state.capes,
		state.pow,
		state.panels,
		state.meteor,
		state.tail,
		state.baby,
		state.says,
		state.call,
		state.mother,
		state.flood,
		state.rain,
		state.mates,
	}
	return state
end

local function capes(state: any, own: CFrame, size: number, t: number)
	local step = 1 + floor(t * 9) % 2
	for i, cape in state.capes do
		local side = if i == 1 then 1 else -1
		if size > 0.03 then
			local beat = 0.07 * sin(t * 5 + i)
			cape:Show(
				step,
				own * CFrame.new(-side * 0.3 * size, 0, 0) * CFrame.Angles(0, 0, side * beat),
				V(size, size * (1 + 0.05 * sin(t * 7)), 0.3)
			)
		else
			cape:Hide()
		end
	end
end

local function short(state: any, t: number)
	local kit = state.kit
	local flight = state.as == "flight"
	local from, last = if flight then 0.3 else 0.45, if flight then 1.25 else 1.5
	local s = t - from
	local gone = 1 - into(at(t, last, last + 0.3))
	local own = Toon.upright(kit, kit.hero:Feet().Position)
	local up = if flight then 2.6 else 2.4
	kit:Put(state.spot, own * CFrame.new(0, up, 0))
	if s > 0.05 and not state.done then
		state.done = true
		state.stars:Burst(12)
	end
	local open = if s > 0 then max(min(pop(s, 0.5), 1.15), 0) * gone else 0
	capes(state, own * CFrame.new(0, up + 0.3, 0.8), (if flight then 0.5 else 0.8) * open, t)
	-- POW, and it means it.
	local size = (if s > -0.12 then min(pop(s + 0.12, 0.3), 1.12) else 0) * (1 - into(at(s, 0.55, 0.85)))
	if size > 0.03 then
		local wide = (if flight then 2.2 else 4.0) * size
		state.pow:Put(
			own * CFrame.new(0, up + 0.4, 1.6) * CFrame.Angles(0, 0, floor(t * 10) * 0.12),
			V(wide * 1.1, wide * 0.94, 0.3)
		)
	else
		state.pow:Hide()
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
	local function spot(x: number, y: number, z: number): CFrame
		return reel:Spot(x, y, z)
	end
	local inside = t >= HALL and t < DAY

	-- The page is turned.
	local turn = if t < 2 then at(t, 0.1, 0.86) else at(t, SHUT - 0.3, DAY + 0.34)
	if turn > 0 and turn < 1 then
		local mid = if t < 2 then (HALL - 0.1) / 0.76 else (DAY - 0.02 - SHUT + 0.3) / (0.64 + DAY - SHUT)
		local x = if turn < mid then 4.2 * (1 - soft(turn / mid)) else -4.2 * soft((turn - mid) / (1 - mid))
		reel:Over(state.leaf, x, 0.03 * abs(x), 1, 0.02 * x, 3)
	else
		state.leaf:Hide()
	end

	local sky = t >= BORN and t < HOME
	local after = t >= HOME
	state.rooms:Show(if not inside then 0 elseif sky then 2 else 1, reel.ground)
	if not inside then
		Reel.hide(state.all)
		return
	end
	local s = t - BORN

	-- ─── She ───
	local x, up, z, face = 0, 0, 0, 0
	if t < LEAP then
		x = -1.2
	elseif t < THERE then
		local e = at(t, LEAP, THERE - 0.06)
		x = -1.2 + (NEXT - 0.6) * soft(e)
		up = 5.6 * sin(e * pi)
		face = -28 * sin(e * pi)
	elseif t < BORN then
		x = NEXT - 1.8
	elseif sky then
		up = -9 + 11.2 * out3(at(s, 0, 0.42)) + 0.24 * sin(s * 2.8)
	else
		x = -2.0 - 0.5 * soft(at(t, MAMA, MAMA + 0.2))
	end
	Away.walk(hero, x, up, z, face)
	Away.gaze(hero, if sky or (t < ALARM) or (after and t < MAMA) then reel.eye else nil, 0.6, 4)

	-- ─── The page ───
	local panels = state.panels
	if not sky then
		-- Paper trembles when somebody jumps over it.
		local thud = if t > THERE and t < THERE + 0.5
			then 0.12 * exp(-(t - THERE) * 9) * sin((t - THERE) * 50)
			else 0
		if after then
			panels[1]:Hide()
			panels[5]:Put(spot(0, 0, -2.2), V(1.06, 1.06, 0.2))
		else
			panels[5]:Hide()
			panels[1]:Put(spot(0, 0, -2.2), V(1, 1, 0.2))
		end
		panels[2]:Put(spot(NEXT, thud, -2.2), V(1, 1, 0.2))
		panels[3]:Put(spot(14, -1.4, -2.2), V(0.92, 1, 0.2))
		panels[4]:Put(spot(14, 4.6, -2.2), V(0.92, 1, 0.2))
	else
		Reel.hide(panels)
	end

	-- ─── What falls ───
	local step = 1 + floor(t * 12) % 2
	if t > ALARM - 0.16 and t < LEAP + 0.1 then
		-- Far away, over the city.
		local e = at(t, ALARM - 0.16, LEAP + 0.1)
		local px, py = 1.4 + 9.5 * e, 9.2 - 4.4 * e
		state.meteor:Show(1, spot(px, py, -1.6), V(0.62, 0.62, 0.2))
		state.tail:Show(step, spot(px, py, -1.8) * CFrame.Angles(0, 0, -1.08), V(0.56, 0.62, 0.2))
	elseif t >= FALL and t < OPEN then
		local px, py, size, mood = NEXT + 2.1, 6.9, 2.6, 1
		if t < STOP then
			local e = at(t, FALL - 0.12, STOP)
			px, py, size = NEXT + 2.1 + 5.0 * (1 - e), 6.9 + 6.6 * (1 - e), 1.5 + 1.1 * e
		else
			local e = t - STOP
			mood = if t < SULK then 2 elseif t < CRACK then 3 else 4
			-- A finger is a finger.
			py += 0.3 * exp(-e * 7) * cos(e * 34)
			if t >= SULK then
				px += 0.07 * sin(t * 60)
			end
		end
		local w, h = 1, 1
		if t >= STOP and t < STOP + 0.4 then
			w, h = Ease.squash(t - STOP, 0.2)
		end
		state.meteor:Show(mood, spot(px, py, -0.7), V(size * w, size * h, 0.2))
		local flame = if t < STOP then 1 else 1 - out3(at(t, STOP, SULK))
		if flame > 0.05 then
			state.tail:Show(
				step,
				spot(px, py, -1.2) * CFrame.Angles(0, 0, -0.58),
				V(size, size * 1.15 * flame, 0.2)
			)
		else
			state.tail:Hide()
		end
	else
		state.meteor:Hide()
		state.tail:Hide()
	end

	-- ─── Who was in it ───
	if t >= OPEN then
		local bx, by, bz, size, mood, roll = NEXT + 1.75, 0, 0.5, 1.3, step, 0
		if t < HUG then
			-- Down it comes, howling.
			local e = at(t, OPEN, OPEN + 0.22)
			by = 5.6 * (1 - e * e) + 0.1
			size = 1.3 * min(pop(t - OPEN, 0.3), 1.1)
		elseif t < BORN then
			local e = soft(at(t, HUG, HUG + 0.16))
			bx, by, bz = NEXT + 1.75 - 3.35 * e, 0.1 + 1.0 * e, 0.5 + 1.1 * e
			size = 1.3 - 0.2 * e
			mood = if t < HUG + 0.12 then 3 else 4
		elseif sky then
			local a = s * 4.2 + 0.6
			bx, by, bz = 5.2 * sin(a), up + 4.2 + 1.2 * cos(a * 0.7), 2.2 * cos(a)
			size, mood, roll = 1.15, 4 + step, 0.3 * sin(a)
		else
			bx, bz = 1.6, 0.6
			by = 0.5 * abs(sin(t * 10))
			mood = 4 + step
			if t > MAMA and t < MAMA + 0.3 then
				mood, by = 3, 0
			end
		end
		state.baby:Show(mood, spot(bx, by, bz) * CFrame.Angles(0, 0, roll), V(size, size, 0.3))
	else
		state.baby:Hide()
	end

	-- ─── What is said ───
	local what, sx, sy, since = 0, 0, 0, 0
	if t > ALARM and t < LEAP then
		what, sx, sy, since = 1, 0.7, 5.9, t - ALARM
	elseif t > STOP + 0.12 and t < SULK + 0.1 then
		what, sx, sy, since = 2, NEXT - 3.4, 5.7, t - STOP - 0.12
	elseif t > HUG + 0.12 and t < BORN then
		what, sx, sy, since = 3, NEXT + 1.0, 5.4, t - HUG - 0.12
	elseif t > MAMA + 0.02 and t < KISS - 0.06 then
		what, sx, sy, since = 1, -3.2, 5.8, t - MAMA
	elseif t > KISS then
		what, sx, sy, since = 3, 1.8, 2.9, t - KISS
	end
	if what > 0 then
		local size = 0.95 * min(pop(since, 0.9), 1.14)
		state.says:Show(what, spot(sx, sy, 0.4) * CFrame.Angles(0, 0, 0.05 * sin(t * 9)), V(size, size, 0.2))
	else
		state.says:Hide()
	end
	-- The mouse has read on.
	if t > ALARM + 0.1 and t < FALL then
		local size = 0.8 * min(pop(t - ALARM - 0.1, 0.9), 1.14)
		state.call:Put(spot(15.4, 7.8, -1.4), V(size, size, 0.2))
	else
		state.call:Hide()
	end

	-- ─── Colour ───
	if t > FLOOD and t < BORN then
		local e = into(at(t, FLOOD, BORN - 0.02))
		local size = 1.5 + 30 * e
		state.flood:Put(spot(NEXT - 0.8, 3, -1.5) * CFrame.Angles(0, 0, t * 0.8), V(size, size, 0.1))
	else
		state.flood:Hide()
	end

	if sky then
		capes(state, spot(0, up + 3.1, -0.8), if s > 0.08 then 1.5 * min(pop(s - 0.08, 0.55), 1.16) else 0, t)
		local size = 8.4 * min(pop(s, 0.4), 1.14)
		state.pow:Put(
			spot(0, 6.8, -9) * CFrame.Angles(0, 0, floor(t * 8) * 0.11),
			V(size * 1.16, size * 0.92, 0.2)
		)
		for i, comet in state.rain do
			local row = RAIN[i]
			local e = (s - row[6]) / 0.85
			if e > 0 then
				-- One after the other, and round again.
				local fell = e % 1.5
				if fell < 1 then
					comet:Put(
						spot(row[1] + 9 * (0.5 - fell), row[2] + 6 * (0.5 - fell), row[3])
							* CFrame.Angles(0, 0, 0.08 * sin(t * 20)),
						V(row[4], row[4], 0.2) * min(4 * fell, 4 * (1 - fell), 1)
					)
				else
					comet:Hide()
				end
			else
				comet:Hide()
			end
		end
		for i, mate in state.mates do
			local row = MATES[i]
			local e = s - 0.25 - 0.1 * i
			if e > 0 then
				local hop = abs(sin(s * 6 + i))
				mate:Show(
					1 + floor(s * 9 + i) % 2,
					spot(row[2], -4 + 4 * out3(at(e, 0, 0.3)) + 0.9 * hop, 1.6),
					V(1.5, 1.5, 0.3)
				)
			else
				mate:Hide()
			end
		end
	else
		Reel.hide({ state.capes, state.pow, state.rain, state.mates })
	end

	-- ─── Good evening ───
	if after and t > MAMA then
		local e = min(pop(t - MAMA, 0.5), 1.08)
		local lean = if t > KISS then 0.6 * soft(at(t, KISS, KISS + 0.3)) else 0
		state.mother:Show(
			if t > KISS then 2 else 1,
			spot(12.4 - 6.0 * e - lean, 13.4 - 5.4 * e - lean + 0.12 * sin(t * 6), -1.2)
				* CFrame.Angles(0, 0, -0.16 + 0.05 * sin(t * 5)),
			V(3.7, 3.7, 0.2)
		)
	else
		state.mother:Hide()
	end

	kit:Put(
		state.spot,
		if sky then spot(0, up + 2.6, 0.4) elseif after then spot(1.6, 2, 0.8) else spot(NEXT + 2.1, 6.9, 0.4)
	)
	if state.want then
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			if t < HUG then
				state.shards:Burst(16)
			else
				state.stars:Burst(if sky then 44 else 10)
			end
		end
	end
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s.hero:Face("smile")
			s:Duck(0.08, 7)
			s:Aura(0)
		end,
	},
	Reel.sound(0.12, "page"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "comic.page", page)
			s.hero:Pose("royal")
			s.hero:Face("smug")
			s:Sound("wind")
		end,
	},
	{
		ALARM - 0.1,
		function(s)
			s:Sound("fall")
			s.hero:Face("surprised")
		end,
	},
	{
		ALARM,
		function(s)
			s:Sound("alarm")
			s.hero:Pose("brace")
			s.hero:Face("determined")
		end,
	},
	{
		LEAP,
		function(s)
			Away.camera(s, "comic.leap", leap)
			s:Sound("jump")
			s:Sound("whoosh")
			s.hero:Pose("leap")
			s.hero:Face("power")
		end,
	},
	{
		THERE,
		function(s)
			s:Sound("land")
			s:Shake(0.3)
			s.hero:Pose("land")
		end,
	},
	{
		FALL,
		function(s)
			Away.camera(s, "comic.fall", fall)
			s:Sound("rocket")
			s:Shake(0.4)
			s.hero:Pose("halt")
			s.hero:Face("calm")
		end,
	},
	{
		STOP,
		function(s)
			-- That was all.
			Away.camera(s, "comic.poke", poke)
			s:Sound("plink")
			s.hero:Face("tease")
		end,
	},
	Reel.sound(SULK, "sad"),
	{
		CRACK,
		function(s)
			s:Sound("crack")
			s.hero:Face("o")
		end,
	},
	Reel.sound(BORN - 1, "rise.comet"),
	{
		OPEN,
		function(s)
			s:Sound("shatter")
			s:Sound("squeak")
			s.state.want = 1
			s.hero:Pose("clasp")
			s.hero:Face("surprised")
		end,
	},
	{
		HUG,
		function(s)
			s:Sound("heart")
			s.hero:Pose("hug")
			s.hero:Face("love")
		end,
	},
	{
		FLOOD,
		function(s)
			s:Sound("grow")
			s:Lift(0.7, 0.3)
			s.hero:Face("happy")
		end,
	},
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("onward")
			s.hero:Face("laugh")
			Away.camera(s, "comic.born", born)
			s:Flash(0xFFE27A, 0.1, 0.35)
			s:Shake(0.7)
			s:Sound("awake.comet")
			s.state.want = 3
		end,
	},
	Reel.sound(BORN + 0.4, "thunder"),
	{
		NAME,
		function(s)
			Away.title(s, HOME - NAME - 0.05, 0.3)
			s.hero:Pose("cheer")
			s.hero:Face("joy")
			s:Sound("cheer")
		end,
	},
	{
		HOME,
		function(s)
			Away.camera(s, "comic.home", home)
			s:Lift(0, 0.05)
			s.hero:Pose("flex")
			s.hero:Face("smug")
			s:Sound("page")
			s:Duck(0, 0.6)
		end,
	},
	{
		MAMA,
		function(s)
			s:Sound("thunder")
			s:Shake(0.25)
			s.hero:Pose("caught")
			s.hero:Face("surprised")
		end,
	},
	{
		KISS,
		function(s)
			s:Sound("heart")
			s.hero:Pose("salute")
			s.hero:Face("laugh")
			s.state.want = 2
		end,
	},
	Reel.sound(SHUT - 0.26, "page"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Sound("pop")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.35, { "charge", "awake.comet" }),
	budget = { particles = 40, parts = 8, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "charge", "awake.comet" }),
	budget = { particles = 24, parts = 8, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
