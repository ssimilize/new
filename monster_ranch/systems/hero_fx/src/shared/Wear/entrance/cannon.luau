--!native
--[[
	Dramatic Pause: a circus cannon rolls in, a duck lights the fuse and holds its ears. Pff: a small flag comes out. The cannon
	squints at it, breathes in, sneezes - and there she flies.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, clamp, max, pi = math.sin, math.cos, math.exp, math.clamp, math.max, math.pi
local at, soft, into, hop = Ease.at, Ease.soft, Ease.into, Ease.hop
local CARD = { line = 0, tones = false }

local IN, BURN, PFF, WONDER, BREATHE, BANG, DOWN, AWAY = 0.45, 0.5, 1.05, 1.25, 1.55, 2.0, 2.65, 2.35
-- Where the cannon stands, and where its mouth is, from the middle of its wheel.
local STAND, TURN = V(-4.3, 1.5, 0), math.rad(38)
local LONG = 3.5

-- Along +u, its middle at 0. 1 bold, 2 squints at the flag, 3 full of air, 4 has sneezed
local function barrel(kit: any, kind: number): any
	return Toon.thing(kit, "cannon.barrel" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local fat = if kind == 3 then 1.62 else 1.25
		local tube = Toon.Brush.smooth({
			{ -1.5, 0 },
			{ -1.3, fat * 0.72 },
			{ -0.4, fat },
			{ 0.8, fat * 0.94 },
			{ 2.2, 0.92 },
			{ 3.0, 0.98 },
			{ 3.0, -0.98 },
			{ 2.2, -0.92 },
			{ 0.8, -fat * 0.94 },
			{ -0.4, -fat },
			{ -1.3, -fat * 0.72 },
		}, true, 3)
		card:Fill(Toon.oval(-1.76, 0, 0.42, 0.42), k.ink)
		card:Fill(Toon.oval(-1.76, 0, 0.29, 0.29), k.glow)
		card:Rim(tube, 0.15, k.ink)
		card:Fill(tube, k.main)
		card:Fill(
			Toon.Brush.smooth({
				{ -1.1, fat * 0.5 },
				{ -0.4, fat * 0.8 },
				{ 0.8, fat * 0.76 },
				{ 2.4, 0.7 },
				{ 2.4, 0.48 },
				{ 0.8, fat * 0.5 },
				{ -0.4, fat * 0.52 },
			}, true, 3),
			mix(k.main, 0xFFFFFF, 0.42)
		)
		card:Fill(
			Toon.Brush.smooth({
				{ -1.1, -fat * 0.62 },
				{ -0.4, -fat * 0.92 },
				{ 0.8, -fat * 0.86 },
				{ 2.8, -0.9 },
				{ 2.8, -0.6 },
				{ 0.8, -fat * 0.62 },
				{ -0.4, -fat * 0.66 },
			}, true, 3),
			mix(k.main, k.ink, 0.35)
		)
		-- Two stripes with stars, and the thick lip.
		for _, u in { -0.72, 1.7 } do
			local high = if u < 0 then fat * 0.97 else 1.0
			card:Fill({ u - 0.2, high, u + 0.2, high, u + 0.2, -high, u - 0.2, -high }, k.ink)
			card:Fill(
				{ u - 0.13, high - 0.03, u + 0.13, high - 0.03, u + 0.13, 0.03 - high, u - 0.13, 0.03 - high },
				k.glow
			)
		end
		local lip = Pals.box(2.7, -1.2, 3.3, 1.2, 0.26)
		card:Rim(lip, 0.14, k.ink)
		card:Fill(lip, k.glow)
		card:Fill(Pals.box(2.78, 0.3, 2.94, 1.04, 0.07), 0xFFFFFF)
		if kind == 4 then
			for _, p in { { 2.2, 0.5, 0.3 }, { 2.4, -0.4, 0.24 }, { 3.0, 0.1, 0.34 } } do
				card:Fill(Toon.oval(p[1], p[2], p[3], p[3] * 0.8), mix(k.main, 0x241F33, 0.75))
			end
		end
		return card.shape
	end, CARD)
end

local function face(card: any, w: any, _c: any, mood: string)
	local plate = Toon.oval(0, -0.04, 1.02, 0.78)
	card:Rim(plate, 0.1, 0x2A1B3D)
	card:Fill(plate, 0xFFF3DC)
	Pals.face(card, w, { size = 1.5, mood = mood, ink = 0x2A1B3D })
end

local function wheel(kit: any): any
	return Toon.thing(kit, "cannon.wheel", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.oval(0, 0, 1.5, 1.5), k.ink)
		card:Fill(Toon.oval(0, 0, 1.36, 1.36), k.accent)
		card:Fill(Toon.oval(0, 0, 1.06, 1.06), k.ink)
		card:Fill(Toon.oval(0, 0, 0.96, 0.96), w.Colour.mix(k.accent, 0x2A1B3D, 0.55))
		for i = 0, 2 do
			local a = i / 3 * pi
			local x, y = cos(a) * 1.12, sin(a) * 1.12
			card:Line({ { -x, -y }, { x, y } }, 0.36, k.ink, 1)
			card:Line({ { -x, -y }, { x, y } }, 0.2, k.glow, 1)
		end
		card:Fill(Toon.oval(0, 0, 0.42, 0.42), k.ink)
		card:Fill(Toon.Brush.star(0, 0, 0.34, 0.5, 5), 0xFFFFFF)
		return card.shape
	end, CARD)
end

-- Its stick comes out of the mouth: from 0 along +u.
local function flag(kit: any): any
	return Toon.thing(kit, "cannon.flag", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Line({ { -1, 0 }, { 1.7, 0 } }, 0.2, k.ink, 1)
		card:Line({ { -1, 0 }, { 1.7, 0 } }, 0.09, 0xFFFFFF, 1)
		local cloth = Toon.Brush.smooth({
			{ 0.5, 0.04 },
			{ 1.7, 0.04 },
			{ 1.62, -0.6 },
			{ 1.7, -1.16 },
			{ 1.1, -1.06 },
			{ 0.46, -1.2 },
			{ 0.56, -0.6 },
		}, true, 2)
		card:Rim(cloth, 0.1, k.ink)
		card:Fill(cloth, 0xFFFFFF)
		card:Fill(Toon.Brush.star(1.08, -0.56, 0.42, 0.5, 5), k.main)
		return card.shape
	end, CARD)
end

local function smoke(kit: any): any
	return Toon.thing(kit, "cannon.smoke", function(w)
		local card = Toon.card(w)
		local rim, balls = 0x8D86A8, {}
		for i = 0, 8 do
			local a = i / 9 * 2 * pi
			table.insert(balls, { cos(a) * 0.72, sin(a) * 0.72, 0.42 + 0.08 * sin(i * 2.3) })
		end
		for _, b in balls do
			card:Fill(Toon.oval(b[1], b[2], b[3] + 0.09, b[3] + 0.09), rim)
		end
		for _, b in balls do
			card:Fill(Toon.oval(b[1], b[2], b[3], b[3]), 0xF6F2FF)
		end
		card:Fill(Toon.oval(0, 0, 0.8, 0.8), 0xF6F2FF)
		card:Fill(Toon.Brush.star(0, 0, 0.86, 0.5, 9), 0xFFD84A)
		card:Fill(Toon.Brush.star(0, 0, 0.5, 0.5, 9), 0xFFFFFF)
		return card.shape
	end, CARD)
end

-- 1 with a match, 2 wings over its ears, 3 glad. Its feet at 0
local function duck(kit: any, kind: number): any
	return Toon.thing(kit, "cannon.duck" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat, dark = 0xFFD94A, 0xF2AE2C
		for side = -1, 1, 2 do
			card:Line(
				{ { side * 0.22, 0.4 }, { side * 0.24, 0.06 }, { side * 0.42, 0.02 } },
				0.15,
				0xFF8A34,
				1
			)
		end
		local body = Toon.oval(0, 0.68, 0.6, 0.5)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, coat)
		card:Line({ { -0.3, 1.12 }, { 0, 1.0 }, { 0.3, 1.12 } }, 0.22, k.main, 2)
		Pals.head(
			card,
			w,
			{ kind = "duck", y = 1.62, size = 0.64, mood = ({ "smile", "sulk", "happy" })[kind], ink = k.ink }
		)
		for side = -1, 1, 2 do
			local wing
			if kind == 2 then
				wing = Toon.Brush.smooth({
					{ side * 0.5, 0.86 },
					{ side * 0.98, 1.2 },
					{ side * 0.86, 1.78 },
					{ side * 0.5, 1.84 },
					{ side * 0.6, 1.36 },
				}, true, 3)
			elseif kind == 1 and side == -1 then
				wing = Toon.Brush.smooth(
					{ { -0.42, 0.92 }, { -1.0, 1.1 }, { -1.08, 0.82 }, { -0.5, 0.56 } },
					true,
					3
				)
				card:Line({ { -0.98, 0.94 }, { -1.5, 1.24 } }, 0.15, k.ink, 1)
				card:Line({ { -0.98, 0.94 }, { -1.5, 1.24 } }, 0.06, 0xF2D9A8, 1)
				card:Fill(Toon.oval(-1.56, 1.34, 0.18, 0.24), 0xFF8A34)
				card:Fill(Toon.oval(-1.56, 1.32, 0.09, 0.14), 0xFFF0A8)
			else
				wing = Toon.Brush.smooth({
					{ side * 0.46, 0.92 },
					{ side * 0.88, 0.72 },
					{ side * 0.74, 0.36 },
					{ side * 0.44, 0.5 },
				}, true, 3)
			end
			card:Rim(wing, 0.08, k.ink)
			card:Fill(wing, dark)
		end
		-- A small top hat: it is a circus.
		card:Fill(Pals.box(-0.3, 2.18, 0.3, 2.74, 0.08), k.ink)
		card:Fill(Pals.box(-0.5, 2.08, 0.5, 2.24, 0.08), k.ink)
		card:Fill({ -0.3, 2.26, 0.3, 2.26, 0.3, 2.4, -0.3, 2.4 }, k.main)
		return card.shape
	end, CARD)
end

return {
	id = "cannon",
	slot = "entrance",
	name = "Dramatic Pause",
	line = "Three, two, one, pff. Wait for it.",
	tier = 4,
	seconds = 3.6,
	channels = { "main", "accent", "glow" },
	budget = { particles = 40, parts = 18, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit) }
		state.barrel = Toon.flip(kit, { barrel(kit, 1), barrel(kit, 3), barrel(kit, 4) })
		Toon.rest()
		state.face = Pals.moods(kit, "cannon.face", { "happy", "oh", "sulk", "blink", "grr" }, face)
		state.wheel, state.flag, state.ring = wheel(kit), flag(kit), smoke(kit)
		Toon.rest()
		state.duck = Toon.flip(kit, { duck(kit, 1), duck(kit, 2), duck(kit, 3) })
		state.fuse, state.mouth, state.trail = kit:Point(), kit:Point(), kit:Point()
		state.sparks = kit:Spray(state.fuse, {
			sprite = "star",
			n = 12,
			rate = 26,
			life = { 0.2, 0.35 },
			speed = { 3, 6 },
			size = { { 0, 0.5 }, { 1, 0 } },
			colour = { 0xFFD84A, 0xFFFFFF, 0xFF8A34 },
			from = "ball",
		})
		state.sparks:Rate(0)
		state.paper = kit:Spray(state.mouth, {
			sprite = "paper",
			n = 28,
			life = { 0.9, 1.5 },
			speed = { 9, 18 },
			size = { { 0, 0.2 }, { 0.15, 0.5 }, { 0.8, 0.46 }, { 1, 0 } },
			colour = { kit.colours.main, kit.colours.glow, kit.colours.accent, 0xFFFFFF },
			from = "ball",
			gravity = 9,
			drag = 2.4,
			spin = { -260, 260 },
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local hero = kit.hero

		-- In, stop, kick, out.
		local rolled = Ease.out(at(t, 0, IN))
		local kick = if t > BANG then 1.5 * exp(-(t - BANG) * 3.4) * sin(clamp((t - BANG) * 9, 0, pi)) else 0
		local out = into(at(t, AWAY, AWAY + 0.75))
		local x = STAND.X - 9 * (1 - rolled) - kick - 11 * out
		local gone = out >= 1
		local breath = into(at(t, BREATHE, BANG))
		local shiver = if t > BREATHE and t < BANG then 0.07 * sin(t * 70) * breath else 0
		local turn = TURN * (0.55 + 0.45 * soft(at(t, 0.25, IN + 0.15)))
			+ 0.2 * breath
			+ shiver
			- (if t > BANG then 0.24 * exp(-(t - BANG) * 6) else 0)
		local middle = come:At(x, STAND.Y + 0.9, 0.5)
		local own = middle * CFrame.Angles(0, 0, -turn)
		local function along(u: number, v: number, near: number): CFrame
			return own * CFrame.new(-u, v, -near)
		end
		if gone then
			for _, thing in { state.barrel, state.face, state.wheel, state.flag } do
				thing:Hide()
			end
		else
			local squeeze = if t > BANG
				then 0.3 * exp(-(t - BANG) * 8) * cos((t - BANG) * 26)
				else -0.05 * breath
			state.barrel:Show(
				if t > BANG then 3 elseif t > BREATHE + 0.1 then 2 else 1,
				own,
				V(1 - squeeze, 1 + squeeze * 0.8, 0.3)
			)
			state.wheel:Put(
				come:At(x - 0.35, STAND.Y - 0.25, 0.95) * CFrame.Angles(0, 0, x / 1.25),
				V(0.83, 0.83, 0.3)
			)
			-- Its face sits on the barrel and stays upright.
			state.face:Show(
				if t < PFF
					then "happy"
					elseif t < WONDER then "blink"
					elseif t < BREATHE then "oh"
					elseif t < BANG then "grr"
					elseif t < BANG + 0.4 then "oh"
					else "sulk",
				along(0.62, 0.1, 0.55) * CFrame.Angles(0, 0, turn * 0.7),
				V(1, 1, 0.3) * (1 + 0.15 * breath)
			)
			-- The flag: out with a click, and it nods.
			if t > PFF and t < BANG then
				local s = Ease.pop(t - PFF, 1)
				state.flag:Put(
					along(3.6 + 0.9 * s - 0.9, 0, -0.1)
						* CFrame.Angles(0, 0, 0.1 * sin(t * 13) * exp(-(t - PFF) * 2)),
					V(1.5, 1.5, 0.3) * max(s, 0.01)
				)
			else
				state.flag:Hide()
			end
		end

		-- The fuse burns down.
		local burn = at(t, BURN, PFF - 0.04)
		if burn > 0 and burn < 1 then
			kit:Put(state.fuse, along(-1.9 + 0.3 * burn, 1.5 - 1.1 * burn, 0.5))
			state.sparks:Rate(1)
		else
			state.sparks:Rate(0)
		end

		-- The duck.
		local leave = into(at(t, 3.1, 3.5))
		if leave < 1 then
			local jump = if t > BANG
				then 0.8 * hop(at(t, BANG, BANG + 0.35))
				else 0.3 * hop(at(t, PFF, PFF + 0.18))
			state.duck:Show(
				if t < BURN + 0.1
					then 1
					elseif t < PFF + 0.15 then 2
					elseif t < BREATHE then 1
					elseif t < BANG + 0.5 then 2
					else 3,
				come:At(
					-7.1 - 5 * (1 - Ease.out(at(t, 0.05, 0.4))),
					jump + 0.12 * math.abs(sin(t * 12)) * (if t < 0.4 then 1 else 0),
					1.1
				),
				V(0.9, 0.9, 0.3) * (1 - leave)
			)
		else
			state.duck:Hide()
		end

		-- Bang.
		local b = t - BANG
		local muzzle = V(STAND.X + cos(TURN) * LONG, STAND.Y + 0.9 + sin(TURN) * LONG, 0)
		if b > 0 and b < 0.5 then
			local wide = 0.7 + 1.9 * Ease.out(b / 0.5)
			state.ring:Put(
				come:At(muzzle.X + 0.4, muzzle.Y + 0.3, 0.7) * CFrame.Angles(0, 0, b * 2),
				V(wide, wide, 0.3) * (1 - into(at(b, 0.3, 0.5)))
			)
		else
			state.ring:Hide()
		end
		if t < BANG then
			kit:Put(state.mouth, come:At(muzzle.X, muzzle.Y, 0.2))
		end
		if t >= BANG and t < DOWN then
			local s = at(t, BANG, DOWN)
			come:She(
				muzzle.X * (1 - s),
				(muzzle.Y - 2.6) * (1 - s) + 5.2 * hop(clamp(s, 0.001, 0.999)),
				CFrame.Angles(-2 * pi * soft(clamp(s * 1.1, 0, 1)), 0, 0)
			)
		elseif t >= DOWN and hero.Shift then
			come:Home()
		end

		if come:Once("roll", 0.02) then
			come:Sound("roll")
		elseif come:Once("fuse", BURN) then
			come:Sound("sizzle", 0.7)
		elseif come:Once("pff", PFF) then
			come:Sound("poof", 0.6)
		elseif come:Once("wonder", WONDER) then
			come:Sound("near", 0.6)
		elseif come:Once("breathe", BREATHE) then
			come:Sound("breath")
		elseif come:Once("bang", BANG) then
			come:Here("tuck", "laugh", 0.9)
			state.paper:Burst(26)
			come:Sound("sneeze")
			come:Sound("bang")
		elseif come:Once("down", DOWN) then
			hero:Pose("land")
			come:Sound("bounce", 0.7)
		elseif come:Once("bow", DOWN + 0.32) then
			hero:Pose("cheer")
			hero:Face("joy", 1)
			come:Sound("cheer", 0.8)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
