--!native
--[[
	Lost Property: a flying saucer comes to bring back what it has taken. A light goes down, and in it a cow. The little pilot
	looks at the list. No. The cow goes up again, much astonished, and this time it is she.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, max, pi = math.sin, math.max, math.pi
local at, soft, into = Ease.at, Ease.soft, Ease.into
local CARD = { line = 0, tones = false }

local STOP, COW, MOO, BACK, UP, SHE, DOWN, OFF = 0.5, 0.62, 1.12, 1.5, 1.9, 2.05, 2.6, 2.9
local HIGH = 8.6

local function saucer(kit: any): any
	return Toon.thing(kit, "saucer.ship", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		for side = -1, 1, 2 do
			card:Line({ { side * 1.5, -0.5 }, { side * 1.9, -1.1 } }, 0.26, k.ink, 1)
			card:Fill(Toon.oval(side * 1.94, -1.16, 0.3, 0.2), k.ink)
			card:Fill(Toon.oval(side * 1.94, -1.14, 0.2, 0.11), k.glow)
		end
		local belly = Toon.oval(0, -0.52, 1.5, 0.5)
		card:Rim(belly, 0.14, k.ink)
		card:Fill(belly, mix(k.main, k.ink, 0.35))
		card:Fill(Toon.oval(0, -0.74, 0.95, 0.2), 0xFFF3A8)
		local disc = Toon.oval(0, 0, 3.6, 0.85)
		card:Rim(disc, 0.15, k.ink)
		card:Fill(disc, k.main)
		card:Fill(Toon.oval(0, 0.16, 3.2, 0.56), mix(k.main, 0xFFFFFF, 0.24))
		card:Fill(Toon.oval(0, 0.3, 1.86, 0.36), mix(k.main, k.ink, 0.3))
		card:Fill(Toon.oval(-1.9, 0.3, 0.7, 0.12, -0.14), 0xFFFFFF)
		for i = -3, 3 do
			local u = i * 0.92
			local v = -0.42 + 0.34 * (u / 3.4) ^ 2
			card:Fill(Toon.oval(u, v, 0.27, 0.22), k.ink)
			card:Fill(Toon.oval(u, v, 0.19, 0.15), if i % 2 == 0 then k.glow else 0xFFFFFF)
		end
		return card.shape
	end, CARD)
end

-- The pilot in the glass dome, waist at 0: 1 glad, 2 with the list, 3 waves
local function pilot(kit: any, kind: number): any
	return Toon.thing(kit, "saucer.pilot" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local skin = 0x8FE06A
		local dome = Toon.Brush.smooth({
			{ -1.5, 0 },
			{ -1.42, 0.9 },
			{ -0.8, 1.72 },
			{ 0, 1.98 },
			{ 0.8, 1.72 },
			{ 1.42, 0.9 },
			{ 1.5, 0 },
			{ 0, -0.24 },
		}, true, 3)
		card:Rim(dome, 0.13, k.ink)
		card:Fill(dome, 0xCDEFFF)
		for side = -1, 1, 2 do
			card:Line({ { side * 0.3, 1.24 }, { side * 0.42, 1.6 } }, 0.1, k.ink, 1)
			card:Fill(Toon.oval(side * 0.44, 1.64, 0.13, 0.13), k.ink)
			card:Fill(Toon.oval(side * 0.44, 1.64, 0.08, 0.08), k.glow)
		end
		local body = Pals.box(-0.42, -0.24, 0.42, 0.5, 0.2)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, k.accent)
		local head = Toon.Brush.smooth({
			{ -0.72, 0.94 },
			{ -0.42, 0.42 },
			{ 0, 0.3 },
			{ 0.42, 0.42 },
			{ 0.72, 0.94 },
			{ 0.42, 1.32 },
			{ 0, 1.42 },
			{ -0.42, 1.32 },
		}, true, 3)
		card:Rim(head, 0.09, k.ink)
		card:Fill(head, skin)
		for side = -1, 1, 2 do
			if kind == 1 then
				card:Line(
					{ { side * 0.52, 0.86 }, { side * 0.32, 1.0 }, { side * 0.14, 0.84 } },
					0.11,
					k.ink,
					3
				)
			else
				card:Fill(Toon.oval(side * 0.32, 0.9, 0.2, 0.26, side * -0.35), k.ink)
				card:Fill(Toon.oval(side * 0.32 - 0.05, if kind == 2 then 0.8 else 1.0, 0.07, 0.08), 0xFFFFFF)
			end
		end
		if kind == 2 then
			card:Fill(Toon.oval(0, 0.54, 0.09, 0.08), k.ink)
			-- The list: a cow, crossed out?
			local list = Pals.box(-1.16, -0.2, -0.36, 0.76, 0.07)
			card:Rim(list, 0.08, k.ink)
			card:Fill(list, 0xFFFFFF)
			card:Fill(Toon.oval(-0.92, 0.5, 0.1, 0.1), k.main)
			card:Fill(Toon.oval(-0.92, 0.14, 0.1, 0.1), 0x5FC458)
			card:Line({ { -0.74, 0.5 }, { -0.48, 0.5 } }, 0.07, k.ink, 1)
			card:Line({ { -0.74, 0.14 }, { -0.48, 0.14 } }, 0.07, k.ink, 1)
		else
			card:Line({ { -0.16, 0.56 }, { 0, 0.48 }, { 0.16, 0.56 } }, 0.08, k.ink, 3)
			if kind == 3 then
				card:Line({ { 0.42, 0.24 }, { 0.92, 0.42 }, { 1.0, 0.86 } }, 0.28, k.ink, 2)
				card:Fill(Toon.oval(1.0, 0.94, 0.21, 0.21), k.ink)
				card:Line({ { 0.42, 0.24 }, { 0.92, 0.42 }, { 1.0, 0.86 } }, 0.14, skin, 2)
				card:Fill(Toon.oval(1.0, 0.94, 0.14, 0.14), skin)
			end
		end
		card:Line({ { -1.2, 0.6 }, { -1.08, 1.16 }, { -0.76, 1.54 } }, { 0.04, 0.17, 0.04 }, 0xFFFFFF, 3)
		return card.shape
	end, CARD)
end

local function beam(kit: any): any
	local thing = Toon.thing(kit, "saucer.beam", function(w)
		local card = Toon.card(w)
		card:Fill({ -0.34, 0, 0.34, 0, 1, -1, -1, -1 }, 0xFFF3A8)
		card:Fill({ -0.2, 0, 0.2, 0, 0.6, -1, -0.6, -1 }, 0xFFFBDC)
		return card.shape
	end, CARD)
	thing.part.Transparency = 0.42
	return thing
end

local function pool(kit: any): any
	return Toon.thing(kit, "saucer.pool", function(w)
		local card = Toon.card(w)
		card:Fill(Toon.oval(0, 0, 1, 1), 0xFFF3A8)
		card:Fill(Toon.oval(0, 0, 0.72, 0.72), 0xFFFBDC)
		return card.shape
	end, CARD)
end

-- Its feet at 0. 1 chews, 2 is astonished
local function cow(kit: any, kind: number): any
	return Toon.thing(kit, "saucer.cow" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local hide, spot, nose = 0xFFFFFF, 0x4A4266, 0xFFB3BE
		card:Line({ { 1.1, 1.7 }, { 1.62, 1.5 }, { 1.7, 0.9 } }, 0.2, k.ink, 3)
		card:Fill(Toon.oval(1.7, 0.78, 0.2, 0.26), k.ink)
		for _, u in { -0.86, -0.36, 0.4, 0.88 } do
			local out = if kind == 2 then u * 0.3 else 0
			card:Line({ { u, 0.8 }, { u + out, 0.12 } }, 0.5, k.ink, 1)
			card:Line({ { u, 0.8 }, { u + out, 0.2 } }, 0.3, hide, 1)
			card:Line({ { u + out, 0.16 }, { u + out, 0.02 } }, 0.32, spot, 1)
		end
		local body = Pals.box(-1.2, 0.56, 1.2, 2.06, 0.6)
		card:Rim(body, 0.12, k.ink)
		card:Fill(body, hide)
		card:Fill(
			Toon.Brush.smooth(
				{ { 0.3, 2.0 }, { 0.9, 2.02 }, { 1.12, 1.6 }, { 0.72, 1.24 }, { 0.3, 1.5 } },
				true,
				3
			),
			spot
		)
		card:Fill(Toon.oval(-0.1, 0.86, 0.36, 0.26), spot)
		for side = -1, 1, 2 do
			local ear = Toon.oval(-0.5 + side * 0.98, 2.34, 0.34, 0.2, side * -0.3)
			card:Rim(ear, 0.09, k.ink)
			card:Fill(ear, if side == 1 then spot else hide)
			local horn = Toon.Brush.smooth(
				{ { -0.5 + side * 0.34, 2.76 }, { -0.5 + side * 0.62, 3.2 }, { -0.5 + side * 0.66, 2.7 } },
				true,
				3
			)
			card:Rim(horn, 0.08, k.ink)
			card:Fill(horn, 0xFFE9B8)
		end
		local head = Pals.box(-1.24, 1.36, 0.24, 2.86, 0.62)
		card:Rim(head, 0.11, k.ink)
		card:Fill(head, hide)
		card:Fill(Toon.oval(-0.12, 2.46, 0.32, 0.36), spot)
		card:Fill(Toon.oval(-0.5, 1.62, 0.74, 0.4), k.ink)
		card:Fill(Toon.oval(-0.5, 1.62, 0.65, 0.32), nose)
		for side = -1, 1, 2 do
			card:Fill(Toon.oval(-0.5 + side * 0.24, 1.7, 0.09, 0.07), 0xC8596E)
			local u = -0.5 + side * 0.36
			if kind == 1 then
				card:Fill(Toon.oval(u, 2.32, 0.15, 0.17), k.ink)
				card:Fill(Toon.oval(u - 0.04, 2.38, 0.05, 0.06), 0xFFFFFF)
			else
				card:Fill(Toon.oval(u, 2.36, 0.25, 0.28), k.ink)
				card:Fill(Toon.oval(u, 2.36, 0.19, 0.22), 0xFFFFFF)
				card:Fill(Toon.oval(u, 2.36, 0.07, 0.08), k.ink)
			end
		end
		if kind == 2 then
			card:Fill(Toon.oval(-0.5, 1.44, 0.16, 0.14), k.ink)
		else
			card:Line({ { -0.72, 1.46 }, { -0.5, 1.4 }, { -0.28, 1.46 } }, 0.07, k.ink, 3)
			card:Line({ { -0.24, 1.44 }, { 0.16, 1.24 } }, 0.09, 0x5FC458, 1)
			card:Fill(Toon.oval(0.2, 1.2, 0.12, 0.12), k.glow)
		end
		-- The bell.
		card:Fill(Toon.oval(-0.5, 1.08, 0.24, 0.24), k.ink)
		card:Fill(Toon.oval(-0.5, 1.09, 0.16, 0.16), k.glow)
		return card.shape
	end, CARD)
end

return {
	id = "saucer",
	slot = "entrance",
	name = "Lost Property",
	line = "They bring back a cow. Then they look at the list again.",
	tier = 4,
	seconds = 3.7,
	channels = { "main", "accent", "glow" },
	budget = { particles = 30, parts = 12, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, come = Come.new(kit) }
		state.ship, state.beam, state.pool = saucer(kit), beam(kit), pool(kit)
		state.pilot = Toon.flip(kit, { pilot(kit, 1), pilot(kit, 2), pilot(kit, 3) })
		Toon.rest()
		state.cow = Toon.flip(kit, { cow(kit, 1), cow(kit, 2) })
		state.spot = kit:Point()
		state.spot.Size = V(2.4, 5, 1)
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 30,
			rate = 22,
			life = { 0.5, 0.9 },
			speed = { 1, 3 },
			size = { { 0, 0 }, { 0.25, 0.44 }, { 1, 0 } },
			colour = { kit.colours.glow, 0xFFFFFF, kit.colours.accent },
			from = "ball",
			gravity = -5,
			spin = { -90, 90 },
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local hero = kit.hero

		-- It sweeps in, brakes, hangs a little askew. At the end it is gone before one has waved.
		local come_, go = at(t, 0, STOP), at(t, OFF + 0.12, OFF + 0.5)
		local x = 13 * (1 - Ease.out(come_)) - 0.6 * sin(at(t, OFF, OFF + 0.12) * pi) - 18 * into(go)
		local y = HIGH + 4 * (1 - Ease.out(come_)) + 0.16 * sin(t * 3.1) + 7 * into(go)
		local tilt = 0.34 * sin(come_ * pi) + 0.05 * sin(t * 2.3) + 0.4 * into(go)
		if go < 1 then
			local own = come:At(x, y, -0.6) * CFrame.Angles(0, 0, tilt)
			state.ship:Put(own, V(1, 1, 0.3))
			state.pilot:Show(
				if t < MOO + 0.1 then 1 elseif t < UP then 2 elseif t < DOWN then 1 else 3,
				own * CFrame.new(0, 0.42, 0.2),
				V(1, 1 + 0.03 * sin(t * 12), 0.3)
			)
		else
			state.ship:Hide()
			state.pilot:Hide()
		end

		-- The light goes on, off for a blink while it reads, on again.
		local lit =
			max(Ease.bump(t, COW - 0.1, BACK + 0.45, 0.08), Ease.bump(t, SHE - 0.12, DOWN + 0.14, 0.08))
		if lit > 0.02 then
			local long = y - 1.1
			state.beam:Put(come:At(x, y - 0.95, -0.9), V(2.9 * lit, long, 0.3))
			state.pool:Put(
				CFrame.new(come.ground + V(0, 0.05, 0)) * CFrame.Angles(pi / 2, 0, 0),
				V(2.9 * lit, 2.0 * lit, 0.05)
			)
			kit:Put(state.spot, come:At(0, 3, 0.4))
			state.stars:Rate(1)
		else
			state.beam:Hide()
			state.pool:Hide()
			state.stars:Rate(0)
		end

		-- The cow: down, one look round, and up again with all four legs out.
		if t > COW and t < UP then
			local down, up = at(t, COW, MOO), at(t, BACK, UP)
			local high = 5.6 * (1 - soft(down)) + 5.8 * into(up)
			local small = Ease.pop(t - COW, 0.8) * (1 - into(at(t, UP - 0.12, UP)))
			local wide, tall = Ease.squash(t - MOO, 0.25)
			state.cow:Show(
				if up > 0 then 2 else 1,
				come:At(0.3, high, 0)
					* CFrame.Angles(
						0,
						0,
						0.12 * sin(t * 7) * (if down < 1 or up > 0 then 1 else 0) + 0.8 * into(up)
					),
				V(wide, tall, 0.3) * max(small, 0.01)
			)
		else
			state.cow:Hide()
		end

		-- And she.
		if t >= SHE and t < DOWN then
			local s = at(t, SHE, DOWN)
			come:She(
				0,
				5.4 * (1 - soft(s)),
				CFrame.Angles(0, 2 * pi * (1 - soft(s)), 0.12 * sin(t * 6) * (1 - s))
			)
		elseif t >= DOWN and hero.Shift then
			come:Home()
		end

		if come:Once("fly", 0.02) then
			come:Sound("whoosh")
		elseif come:Once("light", COW - 0.08) then
			come:Sound("charge", 0.6)
		elseif come:Once("moo", MOO) then
			come:Sound("moo")
		elseif come:Once("list", MOO + 0.14) then
			come:Sound("page")
		elseif come:Once("no", BACK) then
			come:Sound("nope")
		elseif come:Once("again", SHE) then
			come:Here("float", "surprised", 0.7)
			come:Sound("charge", 0.6)
		elseif come:Once("down", DOWN) then
			hero:Pose("land")
			come:Sound("bounce", 0.7)
			come:Sound("ding")
		elseif come:Once("bye", OFF) then
			hero:Pose("wave")
			hero:Face("laugh", 0.9)
			come:Sound("whoosh")
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
