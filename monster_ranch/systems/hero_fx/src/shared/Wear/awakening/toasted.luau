--!native
--[[
	Golden Brown. A kitchen in the morning. She and a slice of bread sit in the toaster as others sit in a hot tub; the bread has
	a towel on its head. A pat of butter jumps on the lever. Down they go; it is warm; it is nice. The butter finds the dial, and
	turns it, and turns it. The wires go white, she gathers all of it, the toaster hops through the kitchen. Then it stands still.
	Ping, very small. And she is through the roof: a morning sky, a rainbow of bacon, wings of toast, and the sun is a fried egg
	that wears dark glasses. Down in the kitchen the bread lands beside her, black as coal and very happy, and the butter melts.
]]
local Build = script.Parent.Parent.Parent.Build
local Away = require(Build.Away)
local Ease = require(Build.Ease)
local Glory = require(Build.Glory)
local Reel = require(Build.Reel)
local Toast = require(Build.Toast)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, rad, exp, abs, min, max, pi =
	math.sin, math.cos, math.rad, math.exp, math.abs, math.min, math.max, math.pi
local at, soft, into, out3, pop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop

local HALL, PUSH, INN, DIAL, HOT, OUT = 0.46, 1.06, 1.44, 1.98, 2.5, 2.98
local STILL, PING, BORN, NAME = 3.42, 3.64, 4.0, 4.75
local HOME, FALL, MELT, SHUT, DAY = 5.85, 6.18, 6.5, 7.15, 7.3
local TX, TZ = 0, 1.2 -- where the toaster stands
local SHE, HE = -1.35, 1.55 -- where the two sit in it

-- ─── The cameras ─────────────────────────────────────────────────────────────────────

local function hall(t: number): (Vector3, Vector3, number)
	return V(0.6 - 0.2 * t, 4.4, 13.8 - 0.8 * t), V(0.3, 4.0, 0), 48
end
local function inn(t: number): (Vector3, Vector3, number)
	return V(0.1, 2.9, 10.4 - 0.7 * t), V(0.1, 3.0, 0), 48
end
local function hot(t: number): (Vector3, Vector3, number)
	return V(-0.5, 2.2, 9.6 - 2.0 * t), V(-0.4, 3.3, 0), 50
end
local function out(t: number): (Vector3, Vector3, number)
	return V(0.8, 3.0, 14.6 - 1.2 * soft(at(t, 0.44, 1.0))), V(0.7, 3.4, 0), 48
end
local function born(t: number): (Vector3, Vector3, number)
	local s = 1 - exp(-t * 3.2)
	return V(1.4 - 1.0 * t, 0.2 + 1.2 * s, 9 + 9.6 * s - 0.6 * t), V(0, 7.4 - 0.2 * s, 0), 60
end
local function home(t: number): (Vector3, Vector3, number)
	return V(0.6, 3.6, 13.2 - 0.6 * t), V(0.7, 3.5, 0), 48
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

local piece: any = {
	id = "toasted",
	slot = "awakening",
	name = "Golden Brown",
	line = "It is lovely and warm in the toaster. Then the butter finds the dial.",
	set = "toasted",
	tier = 5,
	seconds = 8.1,
	channels = { "main", "hair" },
	budget = { particles = 110, parts = 95, lights = 0 },
	stop = Reel.stop,
}

function piece.awake(own: any, mix: any): any
	local new = table.clone(own)
	local c = table.clone(own.colours)
	c.hair, c.tip = mix(c.hair, 0xFFB23A, 0.8), mix(c.tip, 0xFFF08A, 0.9)
	c.main, c.second = mix(c.main, 0xFFC857, 0.72), mix(c.second, 0xFFF4D8, 0.7)
	c.metal, c.glow = mix(c.metal, 0xFFE08A, 0.7), mix(c.glow, 0xFFB040, 0.7)
	new.colours, new.awake = c, true
	new.face = table.clone(own.face or {})
	new.face.eye, new.face.eye2 = 0xF08A20, 0xFFE46A
	return new
end

function piece.start(kit: any): any
	local as = kit.as or "film"
	local film = as == "film"
	local state: any = { kit = kit, as = as, t = 0 }
	state.spot = kit:Point()
	state.spot.Size = V(if film then 4 else 2, 1, 1)
	state.crumbs = kit:Spray(state.spot, {
		sprite = "crumb",
		n = if film then 40 else 12,
		life = if as == "flight" then { 0.3, 0.5 } else { 0.8, 1.6 },
		speed = if film then { 9, 20 } elseif as == "flight" then { 2, 5 } else { 4, 8 },
		size = {
			{ 0, 0.1 },
			{ 0.2, if film then 0.6 else 0.3 },
			{ 0.8, if film then 0.5 else 0.26 },
			{ 1, 0 },
		},
		colour = { 0xFFD27A, 0xC8752C, 0xFFF0C0 },
		from = "up",
		gravity = 14,
		drag = 0.8,
		spin = { -240, 240 },
	})
	state.wings = { Toast.wing(kit, 1), Toast.wing(kit, -1) }
	Toon.rest()
	state.sun = Toon.flip(kit, { Toast.sun(kit, "cool"), Toast.sun(kit, "wink") })
	Toon.rest()
	if not film then
		return state
	end
	state.smoke = kit:Spray(state.spot, {
		sprite = "smoke",
		n = 20,
		rate = 16,
		life = { 0.7, 1.3 },
		speed = { 2, 5 },
		size = { { 0, 0.4 }, { 0.5, 1.5 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0xE8D8D0 },
		from = "up",
		gravity = -3,
	})
	state.smoke.Enabled = false
	state.steam = kit:Spray(state.spot, {
		sprite = "puff",
		n = 12,
		rate = 7,
		life = { 0.8, 1.3 },
		speed = { 1, 2.4 },
		size = { { 0, 0.2 }, { 0.5, 0.8 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0xFFF4E4 },
		from = "up",
		gravity = -2,
	})
	state.steam.Enabled = false
	state.reel = Reel.new(kit, { HALL, INN, HOT, OUT, BORN, HOME, { SHUT, DAY } })
	local rooms = {}
	for i = 1, 4 do
		rooms[i] = Toast.room(kit, i)
		Toon.rest()
	end
	state.rooms = Toon.flip(kit, rooms)
	state.toaster = Toon.flip(kit, {
		Toast.toaster(kit, "smile"),
		Toast.toaster(kit, "oh"),
		Toast.toaster(kit, "grr"),
		Toast.toaster(kit, "sleep"),
	})
	Toon.rest()
	state.slot, state.lever = Toast.slot(kit), Toast.lever(kit)
	state.slice = Toon.flip(kit, {
		Toast.slice(kit, 1, "happy", 0),
		Toast.slice(kit, 1, "oh", 0),
		Toast.slice(kit, 2, "smile", 0),
		Toast.slice(kit, 3, "oh", 0),
		Toast.slice(kit, 3, "happy", 0),
		Toast.slice(kit, 4, "happy", 0),
	})
	Toon.rest()
	state.towel = Toast.towel(kit)
	state.butter = Toon.flip(kit, {
		Toast.butter(kit, "smile", 1),
		Toast.butter(kit, "wink", 1),
		Toast.butter(kit, "oh", 2),
		Toast.butter(kit, "flat", 1),
		Toast.butter(kit, "happy", 2),
	})
	state.egg = Toon.flip(kit, { Toast.egg(kit, "happy", 1), Toast.egg(kit, "happy", 2) })
	state.dial, state.hand, state.plate = Toast.dial(kit), Toast.hand(kit), Toast.plate(kit)
	Toon.rest()
	state.cakes = { Toast.cakes(kit), Toast.cakes(kit) }
	state.bites = { Toast.bite(kit), Toast.bite(kit), Toast.bite(kit) }
	state.all = {
		state.wings,
		state.sun,
		state.toaster,
		state.slot,
		state.lever,
		state.slice,
		state.towel,
		state.butter,
		state.egg,
		state.dial,
		state.hand,
		state.plate,
		state.cakes,
	}
	return state
end

local function wings(state: any, own: CFrame, size: number, t: number, wide: number?)
	local beat = 0.16 * sin(t * 7.5)
	for i, wing in state.wings do
		local side = if i == 1 then 1 else -1
		if size > 0.03 then
			wing:Put(
				own * CFrame.new(-side * 0.35 * size, 0, 0) * CFrame.Angles(0, 0, side * (beat + 0.06)),
				V(size * (wide or 1), size, 0.3)
			)
		else
			wing:Hide()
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
	local up = if flight then 2.7 else 2.4
	kit:Put(state.spot, own * CFrame.new(0, up, 0))
	if s > 0.05 and not state.done then
		state.done = true
		state.crumbs:Burst(12)
	end
	local open = if s > 0 then max(min(pop(s, 0.5), 1.15), 0) * gone else 0
	wings(state, own * CFrame.new(0, up, 0.8), (if flight then 0.55 else 0.85) * open, t)
	local sun = (if flight then 0 else 1.45) * (if s > 0.1 then min(pop(s - 0.1, 0.5), 1.12) else 0) * gone
	if sun > 0.03 then
		state.sun:Show(
			if t > 1.15 and t < 1.4 then 2 else 1,
			own * CFrame.new(0, 8.9 + 0.12 * sin(t * 5), 1.6) * CFrame.Angles(0, 0, 0.1 * sin(t * 3)),
			V(sun, sun, 0.3)
		)
	else
		state.sun:Hide()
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

	-- The picture is eaten: one bite, two bites, all.
	for i, bite in state.bites do
		local size, x, y = 0, ({ -1.15, 1.05, 0 })[i], ({ 0.4, -0.3, 0 })[i]
		local full = ({ 1.0, 1.2, 2.75 })[i]
		local a = if t < SHUT - 1 then HALL else SHUT
		local when = a - ({ 0.36, 0.23, 0.1 })[i]
		local gone = if a == HALL then HALL else DAY
		if t > when and t < gone + 0.3 then
			size = full * (0.75 + 0.25 * out3(at(t, when, when + 0.08)))
			if t > gone then
				size = if i == 3 then full * (1 - into(at(t, gone + 0.02, gone + 0.26))) else 0
			end
		end
		if size > 0.03 then
			reel:Over(bite, x, y, size, 0.3 * i, i)
		else
			bite:Hide()
		end
	end

	local place = if t < INN
		then 1
		elseif t < HOT then 2
		elseif t < OUT then 3
		elseif t < BORN then 1
		elseif t < HOME then 4
		else 1
	state.rooms:Show(if inside then place else 0, reel.ground)
	if not inside then
		Reel.hide(state.all)
		state.smoke.Enabled, state.steam.Enabled = false, false
		return
	end
	local s = t - BORN
	local bath, coal = t < INN, t >= HOME

	-- ─── She ───
	local x, up, z, turn = SHE, 0, 0, 0
	local down = soft(at(t, PUSH, PUSH + 0.3))
	if bath then
		up = 1.75 + 0.06 * sin(t * 3) - 6.5 * down
		turn = -12
	elseif t < HOT then
		turn = -10
		up = 0.05 * abs(sin(t * 5))
	elseif t < OUT then
		x = -0.7 + 0.04 * sin(t * 81)
		up = 0.15 + 0.3 * at(t, HOT, OUT) + 0.04 * sin(t * 73)
	elseif t < BORN then
		up = -7
	elseif place == 4 then
		x = 0
		up = -9 + 10.4 * out3(at(s, 0, 0.42)) + 0.22 * sin(s * 3)
	else
		x, turn = 0.2, -8
		up = 0.5
	end
	Away.walk(hero, x, up, z, turn)
	Away.gaze(
		hero,
		if coal and t > FALL + 0.2 then nil elseif place == 4 or bath then reel.eye else nil,
		0.6,
		4
	)

	-- ─── The toaster ───
	if place == 1 then
		local tx, ty, tz, size, roll, which = TX, 0, TZ, 1, 0, 1
		local w, h = 1, 1
		if t >= PUSH and t < INN then
			w, h = Ease.squash(t - PUSH - 0.1, 0.12)
			which = 4
		elseif t >= OUT and t < BORN then
			if t < STILL then
				-- It hops through the kitchen.
				local e = t - OUT
				ty = 0.55 * abs(sin(e * 17))
				tx = 0.5 * sin(e * 17 / 2)
				roll = 0.11 * sin(e * 17 / 2)
				w, h = 1 + 0.05 * sin(e * 61), 1 - 0.05 * sin(e * 61)
				which = 3
			else
				which = if t < PING then 2 else 1
				local e = t - PING
				if e > 0 then
					w, h = 1 + 0.05 * exp(-e * 8) * sin(e * 40), 1 + 0.06 * exp(-e * 8) * sin(e * 40)
				end
				if t > BORN - 0.12 then
					h, w = 0.9, 1.06
				end
			end
		elseif coal then
			tx, tz, size, which = -5.0, -3.4, 0.95, 4
			w, h = 1 + 0.015 * sin(t * 5), 1 - 0.015 * sin(t * 5)
		end
		local own = spot(tx, ty, tz) * CFrame.Angles(0, 0, roll)
		state.toaster:Show(which, own, V(size * w, size * h, 0.3))
		state.slot:Put(own * CFrame.new(0, 0, if coal then 0.5 else 2.4), V(size * w, size * h, 0.3))
		local low = if bath then down elseif t < BORN then 1 else 0
		state.lever:Put(
			own * CFrame.new(-3.33 * size * w, (3.75 - 2.0 * low) * size * h, -0.4),
			V(size, size, 0.3)
		)
	else
		Reel.hide({ state.toaster, state.slot, state.lever })
	end

	-- ─── The bread ───
	local bx, by, bz, bs, broll, tone, hat = HE, 0, 0, 1.55, 0, 1, true
	if bath then
		by = 4.15 + 0.07 * sin(t * 3 + 1) - 7 * down
		tone = if t > PUSH then 2 else 1
	elseif t < HOT then
		bx, bs = 1.9, 1.7
		by = 0.05 * abs(sin(t * 5 + 1))
		broll = 0.05 * sin(t * 4)
		tone = if t < INN + 0.42 then 1 else 3
	elseif t < OUT then
		bx, bs = 2.4 + 0.05 * sin(t * 67), 1.7
		tone = 4
		broll = 0.05 * sin(t * 59)
	elseif t < BORN then
		by = -9
	elseif place == 4 then
		-- It has never been so happy: a loop round her.
		local a = s * 3.1 - 0.6
		bx, by, bz = 7.4 * sin(a), 6.4 + 3.6 * cos(a * 0.9 + 2.4), 2.5 * cos(a)
		broll, bs, tone = -s * 5, 1.25, 5
	else
		local e = at(t, FALL - 0.22, FALL)
		bx, bs, tone = 3.9, 1.45, 6
		by = 9 * (1 - e * e)
		if t > FALL then
			local w, h = Ease.squash(t - FALL, 0.3)
			bs = 1.45
			state.slice:Show(tone, spot(bx, 0.1, 0.4), V(bs * w, bs * h, 0.3))
			by = 0.1 - 2.2 * bs * (1 - h)
		end
	end
	if by > -8 then
		if not (coal and t > FALL) then
			state.slice:Show(tone, spot(bx, by, bz) * CFrame.Angles(0, 0, broll), V(bs, bs, 0.3))
		end
		hat = not (place == 4 or t > MELT)
		if hat and t > HALL then
			-- The towel comes down after it: it never leaves without.
			local late = if coal then 5 * (1 - out3(at(t, FALL - 0.1, FALL + 0.12))) else 0
			state.towel:Put(
				spot(bx, by, bz + 0.12)
					* CFrame.Angles(0, 0, broll)
					* CFrame.new(0, 2.14 * bs + late, 0)
					* CFrame.Angles(0, 0, 0.05 * sin(t * 4)),
				V(1.1 * bs, 1.1 * bs, 0.3)
			)
		else
			state.towel:Hide()
		end
	else
		state.slice:Hide()
		state.towel:Hide()
	end

	-- ─── The butter ───
	if bath then
		-- Along the top of the toaster, and on the lever with both feet.
		local e = at(t, HALL + 0.18, PUSH - 0.18)
		local jump = at(t, PUSH - 0.18, PUSH)
		local px = 6.2 - 2.6 * soft(e)
		local py = 0.1 + 0.25 * abs(sin(e * 14))
		if jump > 0 then
			px = 3.6
			py = 0.1 + 3.9 * jump + 1.6 * sin(jump * pi) - 2.0 * down
		end
		state.butter:Show(if t > PUSH then 2 else 1, spot(px, py, TZ + 0.9), V(1.1, 1.1, 0.3))
	elseif t > DIAL and t < OUT then
		local e = t - DIAL
		local inn_ = min(pop(e, 0.3), 1.12) * (1 - into(at(t, OUT - 0.14, OUT)))
		-- Three turns, one harder than the other.
		local much = 0.34 * soft(at(e, 0.14, 0.24))
			+ 0.33 * soft(at(e, 0.32, 0.42))
			+ 0.33 * soft(at(e, 0.5, 0.6))
		local shake = if much > 0.9 then 0.012 * sin(t * 90) else 0
		local dx, dy = 1.2 + shake, 0.4 - shake
		if inn_ > 0.03 then
			reel:Over(state.dial, dx, dy, 0.5 * inn_, 0, 1)
			reel:Over(state.hand, dx, dy, 0.5 * inn_, rad(-120 + 240 * much), 2)
			-- It jumps at every turn.
			local jump = 0
			for _, when in { 0.14, 0.32, 0.5 } do
				jump += sin(at(e, when - 0.05, when + 0.12) * pi)
			end
			state.butter:Hide()
			reel:Over(
				state.butter.things[if much > 0.95 then 2 else 1],
				dx - 0.66,
				dy - 0.62 + 0.2 * jump,
				0.42 * inn_,
				-0.2 * jump,
				3
			)
		else
			state.dial:Hide()
			state.hand:Hide()
			state.butter:Hide()
		end
	elseif t >= OUT and t < BORN then
		-- That is not what it wanted. (It is.)
		state.butter:Show(if t < PING then 3 else 2, spot(6.0, 0.1, 1.6), V(1.1, 1.1, 0.3))
	elseif place == 4 then
		local jump = abs(sin(s * 8))
		state.butter:Show(5, spot(-7.2, 4.3 + 0.3 * sin(s * 2) + 0.9 * jump, 1.4), V(1.3, 1.3, 0.3))
	elseif coal then
		local e = at(t, MELT - 0.24, MELT)
		if e <= 0 then
			state.butter:Show(1, spot(6.4, 0.1, 0.8), V(1.0, 1.0, 0.3))
		elseif e < 1 then
			state.butter:Show(
				5,
				spot(6.4 - 2.5 * e, 0.1 + 3.2 * e + 1.5 * sin(e * pi), 0.8),
				V(1.0, 1.0, 0.3)
			)
		else
			-- It is warm. It is so warm.
			local m = t - MELT
			local w = 1 + 0.25 * exp(-m * 5) * sin(m * 22)
			state.butter:Show(4, spot(3.9, 0.1 + 2.02 * 1.45, 0.8), V(1.25 * w, 1.3 / w, 0.3))
		end
	else
		state.butter:Hide()
	end
	if not (t > DIAL and t < OUT) then
		state.dial:Hide()
		state.hand:Hide()
	end

	-- ─── The sky ───
	if place == 4 then
		local open = min(pop(s - 0.1, 0.55), 1.16)
		wings(state, spot(0, up + 2.9, -0.7), if s > 0.1 then 1.36 * open else 0, t)
		local rise = out3(at(s, 0.05, 0.7))
		local big = 6.6 + 0.14 * sin(s * 5)
		state.sun:Show(
			if s > 1.25 and s < 1.6 then 2 else 1,
			spot(0, -8 + 26.5 * rise, -13) * CFrame.Angles(0, 0, 0.08 * sin(s * 2.4)),
			V(big, big, 0.3)
		)
		for i, cake in state.cakes do
			local side = if i == 1 then -1 else 1
			local e = min(pop(s - 0.2 - 0.1 * i, 0.5), 1.1)
			if s > 0.2 + 0.1 * i then
				cake:Put(
					spot(side * 7.4, 3.2 + 0.3 * sin(s * 2 + i), 1) * CFrame.Angles(0, 0, side * 0.05),
					V(1.15, 1.15, 0.3) * e
				)
			else
				cake:Hide()
			end
		end
		if s > 0.3 then
			state.egg:Show(
				1 + math.floor(s * 8) % 2,
				spot(7.2, 4.4 + 0.3 * sin(s * 2 + 2) + 0.7 * abs(sin(s * 8 + 1)), 1.4),
				V(1.2, 1.2, 0.3)
			)
		else
			state.egg:Hide()
		end
	else
		Reel.hide({ state.wings, state.sun, state.cakes, state.egg })
	end
	if coal then
		state.plate:Put(spot(0.2, 0.62, -0.3), V(0.66, 0.9, 0.3))
	else
		state.plate:Hide()
	end

	-- ─── Steam, smoke, crumbs ───
	state.steam.Enabled = bath and t < PUSH
	state.smoke.Enabled = (t > OUT and t < STILL) or (coal and t > FALL)
	kit:Put(
		state.spot,
		if bath
			then spot(0.2, 5.4, 0.4)
			elseif t < BORN then spot(0, 5.2, 0)
			elseif place == 4 then spot(0, up + 1, 0.4)
			else spot(3.9, 3.4, 0.2)
	)
	if state.want then
		state.want -= 1
		if state.want == 0 then
			state.want = nil
			state.crumbs:Burst(40)
		end
	end
end

piece.rows = {
	{
		0,
		function(s)
			Away.here(s)
			s.hero:Pose("stand")
			s.hero:Face("yawn")
			s:Duck(0.12, 7)
			s:Aura(0)
		end,
	},
	Reel.sound(0.1, "eat"),
	Reel.sound(0.23, "eat"),
	Reel.sound(0.36, "gulp"),
	{
		HALL,
		function(s)
			Away.go(s)
			Away.camera(s, "toast.hall", hall)
			s.hero:Pose("stand")
			s.hero:Face("happy")
			s:Sound("breath")
			s:Sound("bubble")
		end,
	},
	Reel.sound(PUSH - 0.18, "jump"),
	{
		PUSH,
		function(s)
			s:Sound("clunk")
			s:Sound("ratchet")
			s:Shake(0.25)
			s.hero:Face("surprised")
		end,
	},
	{
		INN,
		function(s)
			Away.camera(s, "toast.inn", inn)
			s:Sound("sizzle")
			s.hero:Pose("clasp")
			s.hero:Face("happy")
		end,
	},
	Reel.sound(DIAL + 0.14, "toggle"),
	{
		DIAL + 0.32,
		function(s)
			s:Sound("toggle")
			s.hero:Face("o")
		end,
	},
	{
		HOT,
		function(s)
			Away.camera(s, "toast.hot", hot)
			s:Sound("toggle")
			s:Sound("sizzle")
			s:Sound("charge")
			s:Shake(0.45)
			s:Lift(0.9, 0.1)
			s.hero:Pose("power")
			s.hero:Face("power")
		end,
	},
	{
		OUT,
		function(s)
			Away.camera(s, "toast.out", out)
			s:Lift(0, 0.05)
			s:Sound("thud")
			s:Sound("rustle")
			s:Shake(0.4)
		end,
	},
	Reel.sound(BORN - 1, "rise.toasted"),
	Reel.sound(OUT + 0.2, "thud"),
	Reel.sound(OUT + 0.38, "thud"),
	{
		STILL,
		function(s)
			s:Duck(0, 0.7)
		end,
	},
	Reel.sound(PING, "plink"),
	{
		BORN,
		function(s)
			s:Awake()
			s.hero:Pose("fly")
			s.hero:Face("laugh")
			Away.camera(s, "toast.born", born)
			s:Flash(0xFFF0C0, 0.1, 0.35)
			s:Shake(0.7)
			s:Lift(0.8, 0.2)
			s:Sound("awake.toasted")
			s.state.want = 3
		end,
	},
	{
		BORN + 0.32,
		function(s)
			s.hero:Pose("float")
			s:Sound("flap")
		end,
	},
	{
		NAME,
		function(s)
			Away.title(s, HOME - NAME - 0.05, 0.84)
			s.hero:Face("joy")
			s:Sound("cheer")
		end,
	},
	Reel.sound(BORN + 1.25, "ding"),
	{
		HOME,
		function(s)
			Away.camera(s, "toast.home", home)
			s:Lift(0, 0.05)
			s.hero:Pose("royal")
			s.hero:Face("smug")
			s:Sound("land")
			s:Sound("clink")
		end,
	},
	{
		FALL,
		function(s)
			s:Sound("bump")
			s:Sound("sizzle")
			s:Shake(0.2)
			s.hero:Pose("caught")
			s.hero:Face("surprised")
		end,
	},
	Reel.sound(MELT - 0.24, "jump"),
	{
		MELT,
		function(s)
			s:Sound("splat")
			s:Sound("heart")
			s.hero:Face("laugh")
		end,
	},
	Reel.sound(SHUT - 0.36, "eat"),
	Reel.sound(SHUT - 0.23, "eat"),
	Reel.sound(SHUT - 0.1, "gulp"),
	{
		DAY,
		function(s)
			Away.home(s)
			s.hero:Pose("cheer")
			s.hero:Face("laugh", 0.8)
			s:Aura(0.8)
			s:Lift(0.25, 0.4)
			s:Sound("burp")
		end,
	},
}

piece.flight = {
	seconds = 1.6,
	rows = Reel.short(0.35, { "ding", "awake.toasted" }),
	budget = { particles = 40, parts = 8, lights = 0 },
}
piece.far = {
	seconds = 1.9,
	rows = Reel.short(0.55, { "ding", "awake.toasted" }),
	budget = { particles = 24, parts = 8, lights = 0 },
}

piece.aura = Glory.of(piece)
return piece
