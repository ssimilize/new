--!native
--[[
	Just One More: she has unpacked something and left the bubble wrap in the sky. A frog and a mouse have found it. Before them
	every bubble is whole, behind them none is.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, cos, min, max, floor = math.sin, math.cos, math.min, math.max, math.floor
local CARD = { line = 0, tones = false }

local function sheet(kit: any, whole: boolean): any
	return Toon.thing(kit, "wrap.sheet" .. (if whole then 1 else 0), function(w)
		local card = Toon.card(w)
		local mix = w.Colour.mix
		local tone = 0xC4E6FB
		local rim = 0x6E9CC8
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, rim)
		card:Fill({ -0.465, 0.02, 0.465, 0.02, 0.465, -1.02, -0.465, -1.02 }, tone)
		for i = -1, 1 do
			for j = 0, 1 do
				local u, v = i * 0.3, -0.25 - j * 0.5
				if whole then
					card:Fill(Toon.oval(u, v, 0.138, 0.2), rim)
					card:Fill(Toon.oval(u, v, 0.118, 0.172), 0xE4F5FF)
					card:Fill(Toon.oval(u + 0.02, v - 0.03, 0.082, 0.12), 0xFFFFFF)
					card:Fill(Toon.oval(u - 0.045, v + 0.07, 0.034, 0.05), 0xFFFFFF)
				else
					-- Flat, with folds.
					card:Fill(Toon.oval(u, v, 0.12, 0.17), mix(tone, rim, 0.3))
					for n = 0, 2 do
						local a = n * 1.1 + i + j
						card:Line({
							{ u - cos(a) * 0.08, v - sin(a) * 0.12 },
							{ u + cos(a) * 0.08, v + sin(a) * 0.12 },
						}, { 0.008, 0.024, 0.008 }, rim, 1)
					end
				end
			end
		end
		return card.shape
	end, CARD)
end

-- Its feet at -0.9. step 1 comes down with both feet, 2 in the air
local function jumper(kit: any, kind: string, step: number): any
	return Toon.thing(kit, "wrap." .. kind .. step, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat = if kind == "frog" then 0x6FCF5E else 0xB4B8CC
		local paw = if kind == "frog" then 0x4FAE48 else 0xFF9CB4
		if kind == "mouse" then
			card:Line({ { 0.4, -0.5 }, { 0.9, -0.44 }, { 1.06, 0 } }, 0.18, k.ink, 3)
			card:Line({ { 0.4, -0.5 }, { 0.9, -0.44 }, { 1.06, 0 } }, 0.08, 0xFF9CB4, 3)
		end
		for side = -1, 1, 2 do
			if step == 1 then
				card:Line({ { side * 0.3, -0.5 }, { side * 0.34, -0.86 } }, 0.3, k.ink, 1)
				card:Line({ { side * 0.44, -0.12 }, { side * 0.86, -0.3 } }, 0.27, k.ink, 1)
				card:Line({ { side * 0.44, -0.12 }, { side * 0.86, -0.3 } }, 0.13, coat, 1)
				card:Fill(Toon.oval(side * 0.4, -0.88, 0.3, 0.15), k.ink)
				card:Fill(Toon.oval(side * 0.4, -0.87, 0.21, 0.08), paw)
			else
				card:Line(
					{ { side * 0.3, -0.5 }, { side * 0.66, -0.62 }, { side * 0.56, -0.86 } },
					0.28,
					k.ink,
					2
				)
				card:Fill(Toon.oval(side * 0.6, -0.9, 0.26, 0.17), k.ink)
				card:Fill(Toon.oval(side * 0.6, -0.89, 0.18, 0.1), paw)
				card:Line({ { side * 0.42, -0.1 }, { side * 0.82, 0.3 } }, 0.27, k.ink, 1)
				card:Line({ { side * 0.42, -0.1 }, { side * 0.82, 0.3 } }, 0.13, coat, 1)
			end
		end
		local body = Pals.box(-0.52, -0.76, 0.52, 0.24, 0.4)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, coat)
		card:Fill(Toon.oval(0, -0.36, 0.32, 0.32), 0xF2F4E4)
		Pals.head(
			card,
			w,
			{ kind = kind, y = 0.56, size = 0.68, mood = if step == 1 then "happy" else "open", ink = k.ink }
		)
		return card.shape
	end, CARD)
end

return {
	id = "wrap",
	slot = "trail",
	name = "Just One More",
	line = "Bubble wrap, a mile of it. Two friends have cancelled everything else.",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 26, parts = 30, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, whole = {}, flat = {}, beats = { 0, 0 } }
		state.wake = Wake.new(kit, { every = 2.4, long = if kit.own then 20 else 15, flow = 10, from = 2 })
		for i = 1, 11 do
			state.whole[i], state.flat[i] = sheet(kit, true), sheet(kit, false)
		end
		Toon.rest()
		state.pair = {
			Toon.flip(kit, { jumper(kit, "frog", 1), jumper(kit, "frog", 2) }),
			Toon.flip(kit, { jumper(kit, "mouse", 1), jumper(kit, "mouse", 2) }),
		}
		state.spots, state.pops = {}, {}
		for i = 1, 2 do
			state.spots[i] = kit:Point()
			state.pops[i] = kit:Spray(state.spots[i], {
				sprite = if i == 1 then "star" else "bubble",
				n = 13,
				life = { 0.3, 0.55 },
				speed = { 5, 9 },
				size = { { 0, 0.2 }, { 0.3, 0.46 }, { 1, 0 } },
				colour = { 0xFFFFFF, kit.colours.glow },
				from = "ball",
				drag = 2,
			})
		end
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		-- Where the last whole bubble is.
		local edge = if wake.near > 0.5 then 2.7 else 5.2
		wake:Band(state.whole, { wide = 2.6, to = edge * scale })
		wake:Band(state.flat, { wide = 2.6, from = edge * scale })
		for i, one in state.pair do
			local s = edge + (if i == 1 then -0.2 else 0.5)
			local size = wake:Seat(s)
			if size == 0 then
				one:Hide()
				continue
			end
			local beat = t * 2.5 + i * 0.5
			local p = beat % 1
			local up = 1 - (2 * p - 1) ^ 2
			local own = wake:Upright(
				s * scale,
				(if i == 1 then -0.72 else 0.72) * scale,
				(0.5 + 0.95 * up) * scale
			) * CFrame.new(0, 0, -0.2 - 0.1 * i)
			local flat = max(0, 1 - min(p, 1 - p) * 9)
			one:Show(
				if p < 0.14 or p > 0.88 then 1 else 2,
				own * CFrame.Angles(0, 0, 0.1 * sin(beat * 2)),
				V(1 + 0.2 * flat, 1 - 0.22 * flat, 0.3) * size * 0.98
			)
			kit:Put(state.spots[i], own * CFrame.new(0, -(0.9 + 0.95 * up) * scale, 0))
			if floor(beat) ~= state.beats[i] then
				state.beats[i] = floor(beat)
				state.pops[i]:Burst(6)
			end
		end
	end,
}
