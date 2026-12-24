--!native
--[[
	Red Carpet: it unrolls behind her, and the photographers are there already. A duck with sunglasses walks along it and is quite
	sure that all this is about the duck.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, abs, max, floor, pi = math.sin, math.abs, math.max, math.floor, math.pi
local CARD = { line = 0, tones = false }

local function carpet(kit: any): any
	return Toon.thing(kit, "carpet.piece", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, k.ink)
		card:Fill({ -0.46, 0.02, 0.46, 0.02, 0.46, -1.02, -0.46, -1.02 }, k.glow)
		card:Fill({ -0.36, 0.02, 0.36, 0.02, 0.36, -1.02, -0.36, -1.02 }, 0xD92B45)
		card:Fill({ -0.2, 0.02, 0.2, 0.02, 0.2, -1.02, -0.2, -1.02 }, 0xEB4A60)
		card:Fill(Toon.Brush.star(0, -0.5, 0.12, 0.45, 5), k.glow)
		return card.shape
	end, CARD)
end

-- The roll that is not unrolled yet: it lies across, v = 0 is where the carpet comes out.
local function roll(kit: any): any
	return Toon.thing(kit, "carpet.roll", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local tube = Pals.box(-0.56, -0.32, 0.56, 0.1, 0.08)
		card:Rim(tube, 0.045, k.ink)
		card:Fill(tube, 0xB51F38)
		card:Fill({ -0.36, 0.06, 0.36, 0.06, 0.36, -0.04, -0.36, -0.04 }, 0xEB4A60)
		for side = -1, 1, 2 do
			card:Fill({ side * 0.4, 0.1, side * 0.5, 0.1, side * 0.5, -0.32, side * 0.4, -0.32 }, k.glow)
		end
		return card.shape
	end, CARD)
end

local function duck(kit: any, step: number): any
	return Toon.thing(kit, "carpet.duck" .. step, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		for side = -1, 1, 2 do
			local up = if (side == 1) == (step == 1) then 0.18 else 0
			card:Line(
				{ { side * 0.24, -0.5 }, { side * 0.28, -0.84 + up }, { side * 0.5, -0.88 + up } },
				0.2,
				k.ink,
				1
			)
			card:Line(
				{ { side * 0.24, -0.5 }, { side * 0.28, -0.84 + up }, { side * 0.5, -0.88 + up } },
				0.1,
				0xFF8A34,
				1
			)
		end
		local body = Toon.oval(0, -0.2, 0.62, 0.52)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, 0xFFD94A)
		-- The boa.
		for i = -3, 3 do
			card:Fill(Toon.oval(i * 0.19, 0.2 - 0.07 * (3 - abs(i)) * 0.8, 0.2, 0.18), k.ink)
		end
		for i = -3, 3 do
			card:Fill(
				Toon.oval(i * 0.19, 0.2 - 0.07 * (3 - abs(i)) * 0.8, 0.14, 0.12),
				if i % 2 == 0 then k.main else w.Colour.mix(k.main, 0xFFFFFF, 0.45)
			)
		end
		local wing = Toon.Brush.smooth(
			{ { 0.5, 0.06 }, { 0.94, if step == 1 then 0.44 else 0.24 }, { 0.98, 0.1 }, { 0.6, -0.26 } },
			true,
			3
		)
		card:Rim(wing, 0.08, k.ink)
		card:Fill(wing, 0xF2AE2C)
		Pals.head(card, w, { kind = "duck", y = 0.72, size = 0.7, mood = "smile", ink = k.ink })
		for side = -1, 1, 2 do
			card:Fill(Toon.oval(side * 0.31, 0.8, 0.28, 0.22), k.ink)
			card:Fill(Toon.oval(side * 0.31, 0.8, 0.2, 0.14), 0x4B3B78)
			card:Line({ { side * 0.31 - 0.12, 0.76 }, { side * 0.31 - 0.02, 0.88 } }, 0.05, 0xFFFFFF, 1)
		end
		card:Line({ { -0.12, 0.84 }, { 0.12, 0.84 } }, 0.09, k.ink, 1)
		return card.shape
	end, CARD)
end

local function press(kit: any, kind: string, flash: boolean): any
	return Toon.thing(kit, "carpet." .. kind .. (if flash then 1 else 0), function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat = ({ bear = 0xB9794A, mouse = 0xB4B8CC, frog = 0x6FCF5E })[kind]
		local body = Pals.box(-0.5, -0.9, 0.5, 0.1, 0.36)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, 0x5B5F86)
		card:Fill({ -0.14, 0.08, 0.14, 0.08, 0, -0.34 }, 0xFFFFFF)
		Pals.head(card, w, { kind = kind, y = 0.56, size = 0.64, mood = "happy", ink = k.ink })
		for side = -1, 1, 2 do
			card:Line({ { side * 0.5, -0.24 }, { side * 0.66, 0.1 }, { side * 0.38, 0.3 } }, 0.27, k.ink, 2)
			card:Line({ { side * 0.5, -0.24 }, { side * 0.66, 0.1 }, { side * 0.38, 0.3 } }, 0.14, coat, 2)
		end
		local box = Pals.box(-0.46, 0.1, 0.46, 0.62, 0.1)
		card:Rim(box, 0.08, k.ink)
		card:Fill(box, 0x3D3A55)
		card:Fill(Pals.box(-0.38, 0.62, -0.02, 0.82, 0.05), k.ink)
		card:Fill(Toon.oval(0.06, 0.35, 0.25, 0.25), k.ink)
		card:Fill(Toon.oval(0.06, 0.35, 0.19, 0.19), 0x8FD8FF)
		card:Fill(Toon.oval(0.0, 0.42, 0.06, 0.06), 0xFFFFFF)
		if flash then
			card:Fill(Toon.Brush.star(-0.2, 0.8, 0.72, 0.35, 8), k.glow)
			card:Fill(Toon.Brush.star(-0.2, 0.8, 0.46, 0.4, 8), 0xFFFFFF)
		end
		return card.shape
	end, CARD)
end

return {
	id = "carpet",
	slot = "trail",
	name = "Red Carpet",
	line = "For you. The duck has not been told.",
	set = "gemqueen",
	tier = 4,
	channels = { "main", "glow" },
	budget = { particles = 14, parts = 24, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, carpet = {}, press = {} }
		state.wake = Wake.new(kit, { every = 2.3, long = if kit.own then 20 else 15, flow = 11, from = 2 })
		for i = 1, if kit.own then 11 else 9 do
			state.carpet[i] = carpet(kit)
		end
		state.roll = roll(kit)
		state.duck = Toon.flip(kit, { duck(kit, 1), duck(kit, 2) })
		Toon.rest()
		for i, kind in if kit.own then { "bear", "frog", "mouse" } else { "bear", "mouse" } do
			state.press[i] = Toon.flip(kit, { press(kit, kind, false), press(kit, kind, true) })
			Toon.rest()
		end
		state.spot = kit:Point()
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 14,
			rate = 8,
			life = { 0.6, 1.1 },
			speed = { 1, 4 },
			size = { { 0, 0 }, { 0.3, 0.4 }, { 1, 0 } },
			colour = { kit.colours.glow, 0xFFFFFF },
			from = "ball",
			spin = { -90, 90 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local behind = wake.near > 0.5
		local last = max(wake.long - 0.6 * scale, 0)
		wake:Band(state.carpet, { wide = 2.3, to = last })
		wake:End(state.roll, last, 2.3 * (1 + 0.02 * sin(t * 20)), 0.08)
		local size = wake:Seat(2.7)
		if size > 0 then
			local walk = t * 4.6
			local own = wake:Upright(
				(2.7 + 0.3 * sin(t * 0.9)) * scale,
				0,
				(0.3 + 0.1 * abs(sin(walk * pi))) * scale
			) * CFrame.new(0, 0, -0.3) * CFrame.Angles(0, 0, 0.13 * sin(walk * pi))
			state.duck:Show(floor(walk) % 2 + 1, own, V(1.08, 1.08, 0.3) * size)
			kit:Put(state.spot, own)
			state.stars:Rate(1)
		else
			state.duck:Hide()
			state.stars:Rate(0)
		end
		for i, one in state.press do
			local s = if behind then 2.6 + 0.95 * i else 3.2 + 2.6 * i
			local room = wake:Seat(s)
			if room == 0 then
				one:Hide()
				continue
			end
			-- Never two at the same time, each one every two seconds.
			local p = (t + i * 0.7) % 2.1
			local flash = p < 0.16
			local own = wake:Upright(
				s * scale,
				(if i % 2 == 0 then 1.42 else -1.42) * scale,
				(0.12 + 0.1 * abs(sin(t * 6 + i))) * scale
			) * CFrame.new(0, 0, -0.2 - 0.05 * i)
			one:Show(
				if flash then 2 else 1,
				own * CFrame.Angles(0, 0, 0.06 * sin(t * 3 + i * 2)),
				V(0.86, 0.86 * (if flash then 0.92 else 1), 0.3) * room
			)
		end
	end,
}
