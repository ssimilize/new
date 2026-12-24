--!native
--[[
	Upstream: a brook flows through the sky behind her, and two koi swim up it after her as if there were nothing else to do.
	Now and then one of them jumps, because it can, and the other one has to jump too.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, min, max, floor, pi = math.sin, math.min, math.max, math.floor, math.pi
local CARD = { line = 0, tones = false }

local function water(kit: any, kind: number): any
	return Toon.thing(kit, "koi.water" .. kind, function(w)
		local card = Toon.card(w)
		local function band(half: number, wave: number, colour: number)
			local right, left = {}, {}
			for i = 0, 8 do
				local v = -i / 8
				local much = wave * sin(-v * 2 * pi + kind * 1.7) * sin(-v * pi)
				table.insert(right, { half + much, if i == 0 then 0.02 elseif i == 8 then -1.02 else v })
				table.insert(left, 1, { -half + much, if i == 0 then 0.02 elseif i == 8 then -1.02 else v })
			end
			local path = {}
			for _, list in { right, left } do
				for _, p in list do
					table.insert(path, p[1])
					table.insert(path, p[2])
				end
			end
			card:Fill(path, colour)
		end
		band(0.5, 0.05, 0x1D3E8C)
		band(0.46, 0.05, 0xFFFFFF)
		band(0.4, 0.05, 0x3FA8F0)
		band(0.27, 0.05, 0x6CC8FF)
		for i = 1, 3 do
			local u, v = (Wake.hash(i, kind) - 0.5) * 0.5, -0.12 - 0.27 * i + 0.1 * Wake.hash(i, kind + 4)
			card:Line(
				{ { u - 0.05, v }, { u, v - 0.07 }, { u + 0.05, v - 0.14 } },
				{ 0.008, 0.032, 0.008 },
				0xFFFFFF,
				3
			)
		end
		return card.shape
	end, CARD)
end

-- Where the brook begins and ends: a round pool.
local function pool(kit: any): any
	return Toon.thing(kit, "koi.pool", function(w)
		local card = Toon.card(w)
		local function round(half: number, colour: number)
			local path = { half, 0.04, -half, 0.04 }
			for i = 0, 10 do
				local a = pi + i / 10 * pi
				local r = half * (1 + 0.05 * sin(i * 2.6))
				table.insert(path, math.cos(a) * r)
				table.insert(path, 0.9 * sin(a) * r)
			end
			card:Fill(path, colour)
		end
		round(0.5, 0x1D3E8C)
		round(0.46, 0xFFFFFF)
		round(0.4, 0x3FA8F0)
		round(0.27, 0x6CC8FF)
		return card.shape
	end, CARD)
end

-- Seen from above, it swims to +v. side = where the tail is.
local function koi(kit: any, kind: number, side: number): any
	return Toon.thing(kit, "koi.koi" .. kind .. side, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local first, second = if kind == 1 then 0xFFFDF6 else k.accent, if kind == 1 then k.main else 0xFFFDF6
		local x = 0.2 * side
		local tail = Toon.Brush.smooth(
			{ { x * 0.6, -0.9 }, { x * 2.6 + 0.4, -1.7 }, { x * 1.6, -1.42 }, { x * 2.6 - 0.4, -1.75 } },
			true,
			3
		)
		local fins = {}
		for s = -1, 1, 2 do
			table.insert(
				fins,
				Toon.Brush.smooth({
					{ s * 0.32, 0.42 },
					{ s * 0.92, 0.18 - 0.1 * side * s },
					{ s * 0.8, -0.12 },
					{ s * 0.36, 0.08 },
				}, true, 3)
			)
		end
		local body = Toon.Brush.smooth({
			{ 0, 1.2 },
			{ 0.3, 1.0 },
			{ 0.44, 0.5 },
			{ 0.36, -0.2 },
			{ x + 0.12, -0.85 },
			{ x - 0.12, -0.85 },
			{ -0.36, -0.2 },
			{ -0.44, 0.5 },
			{ -0.3, 1.0 },
		}, true, 4)
		for _, one in { tail, fins[1], fins[2], body } do
			card:Rim(one, 0.08, k.ink)
		end
		card:Fill(tail, mix(second, 0xFFFFFF, 0.25))
		card:Fill(fins[1], mix(second, 0xFFFFFF, 0.25))
		card:Fill(fins[2], mix(second, 0xFFFFFF, 0.25))
		card:Fill(body, first)
		card:Fill(Toon.oval(0.06, 0.18, 0.25, 0.3, 0.3), second)
		card:Fill(Toon.oval(-0.08, -0.36, 0.16, 0.2), second)
		card:Fill(Toon.oval(0, 0.86, 0.17, 0.15), if kind == 1 then 0xE8443A else k.glow)
		for s = -1, 1, 2 do
			card:Fill(Toon.oval(s * 0.27, 0.84, 0.095, 0.11), k.ink)
			card:Fill(Toon.oval(s * 0.27 - 0.02, 0.88, 0.035, 0.04), 0xFFFFFF)
			card:Fill(Toon.oval(s * 0.3, 0.62, 0.07, 0.05), 0xFF8FA8)
			-- Two threads of a beard.
			card:Line({ { s * 0.13, 1.12 }, { s * 0.26, 1.28 }, { s * 0.2, 1.42 } }, 0.045, k.ink, 3)
		end
		return card.shape
	end, CARD)
end

local function ripple(kit: any): any
	return Toon.thing(kit, "koi.ripple", function(w)
		local card = Toon.card(w)
		card:Ring(Toon.oval(0, 0, 0.9, 0.9), 0.14, 0xFFFFFF)
		card:Ring(Toon.oval(0, 0, 0.5, 0.5), 0.1, 0xE6F7FF)
		return card.shape
	end, CARD)
end

return {
	id = "koi",
	slot = "trail",
	name = "Upstream",
	line = "A brook runs after you, and two fish have an opinion about it.",
	set = "foxlantern",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 34, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, water = {}, koi = {}, rings = {}, jumps = { 0, 0 } }
		state.wake = Wake.new(kit, { every = 2.2, long = if kit.own then 20 else 15, flow = 13, from = 2 })
		for i = 1, if kit.own then 11 else 9 do
			state.water[i] = water(kit, i % 3 + 1)
		end
		Toon.rest()
		for i = 1, 2 do
			state.koi[i] = Toon.flip(kit, { koi(kit, i, 1), koi(kit, i, -1) })
			state.rings[i] = ripple(kit)
		end
		state.pools = { pool(kit), pool(kit) }
		state.spots, state.drops = {}, {}
		for i = 1, 2 do
			state.spots[i] = kit:Point()
			state.drops[i] = kit:Spray(state.spots[i], {
				sprite = "drop",
				n = 17,
				life = { 0.4, 0.8 },
				speed = { 4, 9 },
				size = { { 0, 0.3 }, { 0.5, 0.42 }, { 1, 0 } },
				colour = { 0x6CC8FF, 0xFFFFFF, 0xBFE9FF },
				from = "ball",
				gravity = 16,
				aim = true,
			})
		end
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale, long = kit.time, wake.scale, wake.long
		local last = max(long - 1.1 * scale, 0)
		wake:Band(state.water, { wide = 2.5, to = last })
		wake:End(state.pools[1], 0, 2.5)
		wake:End(state.pools[2], last, 2.5)
		for i, one in state.koi do
			local room = long / scale
			local s = (if i == 1 then 2.7 else 5.6) + 0.5 * sin(t * 1.1 + i * 2)
			local size = min(1, max(0, room - s - 0.5) / 1.5) * scale
			if size < 0.03 or wake.shown == 0 then
				one:Hide()
				state.rings[i]:Hide()
				continue
			end
			-- First the one, and then the other as well.
			local p = (t - i * 0.55 + 1) % 3.1
			local j = Ease.at(p, 0, 0.75)
			local up = Ease.hop(j)
			local side = 0.42 * sin(t * 1.7 + i * pi)
			local place = wake:At((s - 1.1 * up) * scale)
			local own = place
				* CFrame.new(-side * scale, 0, 0)
				* CFrame.Angles(0, 0, 0.14 * sin(t * 11 + i) - 0.3 * sin(t * 1.7 + i * pi + pi / 2))
			one:Show(
				floor(t * 7 + i * 0.5) % 2 + 1,
				own * CFrame.new(0, 0, -0.12 - 1.3 * up * scale) + V(0, 1.2 * up * scale, 0),
				V(1, 1, 0.3) * size * (0.95 + 0.3 * up)
			)
			kit:Put(state.spots[i], own)
			local count = floor((t - i * 0.55 + 1) / 3.1) * 2 + (if p > 0.75 then 1 else 0)
			if count ~= state.jumps[i] then
				state.jumps[i] = count
				state.drops[i]:Burst(8)
				state.at = state.at or {}
				state.at[i] = s
			end
			local since = if p > 0.75 then p - 0.75 else p
			local wide = 0.4 + 2.2 * Ease.out(min(since / 0.6, 1))
			if since < 0.6 and state.at and state.at[i] then
				local back = (state.at[i] + since * wake.flow / scale) * scale
				if back < long * 0.9 then
					state.rings[i]:Put(
						wake:At(back) * CFrame.new(-side * scale, 0, -0.06),
						V(wide * 0.45, wide * 0.45, 0.2) * scale
					)
				else
					state.rings[i]:Hide()
				end
			else
				state.rings[i]:Hide()
			end
		end
	end,
}
