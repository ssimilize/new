--!native
--[[
	Director's Cut: a film unrolls from its reel and is still being shown while it runs. A cat runs, a cat runs, a cat sees the
	banana skin too late. Every picture is one of six, so the story begins again and again.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, cos, abs, min, pi = math.sin, math.cos, math.abs, math.min, math.pi
local CARD = { line = 0, tones = false }

local function strip(kit: any, kind: number): any
	return Toon.thing(kit, "reel.strip" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill({ -0.5, 0.02, 0.5, 0.02, 0.5, -1.02, -0.5, -1.02 }, 0x2A2338)
		for side = -1, 1, 2 do
			for i = 0, 3 do
				local v = -0.125 - i * 0.25
				card:Fill(
					Pals.box(side * 0.43 - 0.035, v - 0.06, side * 0.43 + 0.035, v + 0.06, 0.02),
					0xFFFFFF
				)
			end
		end
		local sky = ({
			0xBFE9FF,
			w.Colour.mix(k.accent, 0xFFFFFF, 0.72),
			w.Colour.mix(k.main, 0xFFFFFF, 0.78),
		})[kind]
		card:Fill(Pals.box(-0.35, -0.95, 0.35, -0.05, 0.05), 0xFFFFFF)
		card:Fill(Pals.box(-0.325, -0.92, 0.325, -0.08, 0.04), sky)
		return card.shape
	end, CARD)
end

-- It runs to the left: 1 to 4 as cats run, 5 the skin, 6 the end of the story.
local function cat(kit: any, step: number): any
	return Toon.thing(kit, "reel.cat" .. step, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local coat, dark = 0xFFB45E, 0xD98534
		local function limb(points: any, colour: number)
			card:Line(points, 0.3, k.ink, 2)
			card:Line(points, 0.16, colour, 2)
		end
		if step == 6 then
			-- On its back, all four up.
			for _, u in { -0.1, 0.2, 0.62, 0.9 } do
				limb({ { u, -0.4 }, { u + 0.06, 0.24 } }, coat)
			end
			local body = Toon.oval(0.4, -0.46, 0.72, 0.36)
			card:Rim(body, 0.09, k.ink)
			card:Fill(body, coat)
			card:Fill(Toon.oval(0.4, -0.3, 0.46, 0.16), 0xFFE2B8)
			Pals.head(
				card,
				w,
				{ kind = "cat", x = -0.52, y = -0.36, size = 0.5, mood = "blink", ink = k.ink }
			)
			for i = 0, 2 do
				local a = 0.5 + i * 1.05
				local u, v = -0.52 + cos(a) * 0.86, 0.36 + sin(a) * 0.32
				card:Fill(Toon.Brush.star(u, v, 0.24, 0.45, 5), k.ink)
				card:Fill(Toon.Brush.star(u, v, 0.16, 0.45, 5), k.glow)
			end
			return card.shape
		end
		local slip = step == 5
		local legs = ({
			{ { -0.36, -0.94, -0.82 }, { 0.42, 0.98, -0.8 } },
			{ { -0.3, -0.42, -0.9 }, { 0.4, 0.3, -0.9 } },
			{ { -0.3, 0.12, -0.84 }, { 0.36, -0.06, -0.84 } },
			{ { -0.34, -0.66, -0.9 }, { 0.42, 0.66, -0.9 } },
			{ { -0.36, -0.96, -0.36 }, { 0.42, 0.0, -0.7 } },
		})[step]
		local lift = ({ 0.12, 0, -0.08, 0.04, 0.16 })[step]
		card:Line(
			{ { 0.6, lift }, { 1.0, 0.3 + lift }, { 0.92, 0.8 + (if slip then 0.2 else 0) } },
			0.27,
			k.ink,
			3
		)
		card:Line(
			{ { 0.6, lift }, { 1.0, 0.3 + lift }, { 0.92, 0.8 + (if slip then 0.2 else 0) } },
			0.14,
			dark,
			3
		)
		for i, leg in legs do
			for n = -1, 1, 2 do
				limb(
					{ { leg[1], -0.2 + lift }, { leg[2] + n * 0.13, leg[3] + (if n == 1 then 0.1 else 0) } },
					if n == i then dark else coat
				)
			end
		end
		local body = Toon.oval(0.06, -0.06 + lift, 0.74, 0.38, if slip then 0.35 else 0)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, coat)
		for i = 0, 2 do
			card:Line(
				{ { 0.12 + i * 0.2, 0.28 + lift }, { 0.14 + i * 0.2, 0.06 + lift } },
				{ 0.1, 0.03 },
				dark,
				1
			)
		end
		Pals.head(card, w, {
			kind = "cat",
			x = -0.56,
			y = 0.36 + lift,
			size = 0.5,
			mood = if slip then "oh" else "happy",
			ink = k.ink,
		})
		if step >= 4 then
			-- The skin of the banana.
			local x = if slip then -0.7 else -1.3
			for _, a in { -0.34, 0, 0.36 } do
				card:Line({ { x, -0.62 }, { x + a, -0.96 } }, { 0.2, 0.26, 0.12 }, k.ink, 2)
			end
			for _, a in { -0.34, 0, 0.36 } do
				card:Line({ { x, -0.62 }, { x + a, -0.96 } }, { 0.1, 0.15, 0.05 }, 0xFFE14A, 2)
			end
		end
		return card.shape
	end, CARD)
end

local function reel(kit: any): any
	return Toon.thing(kit, "reel.reel", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.oval(0, 0, 1.3, 1.3), k.ink)
		card:Fill(Toon.oval(0, 0, 1.18, 1.18), k.metal)
		card:Fill(Toon.oval(0, 0, 0.98, 0.98), w.Colour.mix(k.metal, 0xFFFFFF, 0.5))
		for i = 0, 4 do
			local a = i / 5 * 2 * pi + 0.3
			card:Fill(Toon.oval(cos(a) * 0.68, sin(a) * 0.68, 0.32, 0.32), k.ink)
			card:Fill(Toon.oval(cos(a) * 0.68, sin(a) * 0.68, 0.24, 0.24), k.main)
		end
		card:Fill(Toon.oval(0, 0, 0.24, 0.24), k.ink)
		card:Fill(Toon.oval(0, 0, 0.13, 0.13), k.glow)
		return card.shape
	end, CARD)
end

return {
	id = "reel",
	slot = "trail",
	name = "Director's Cut",
	line = "A film about a cat. It has a banana in it, and a very artistic ending.",
	set = "streamcat",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 12, parts = 26, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, strips = {}, cats = {} }
		state.wake = Wake.new(kit, { every = 2.3, long = if kit.own then 20 else 15, flow = 9, from = 2.6 })
		for i = 1, 12 do
			state.strips[i] = strip(kit, i % 3 + 1)
		end
		Toon.rest()
		for i = 1, 12 do
			state.cats[i] = cat(kit, (i - 1) % 6 + 1)
			if i % 3 == 0 then
				Toon.rest()
			end
		end
		state.reel = reel(kit)
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale, long = kit.time, wake.scale, wake.long
		wake:Band(state.strips, { wide = 2.7 })
		local from = wake.first
		wake:Each(state.cats, function(one, mark, share)
			-- Each in the middle of its picture: half a step before its mark.
			local s = mark.s - 1.15 * scale
			if s < 0.5 * scale then
				one:Hide()
				return
			end
			local size = min(share, 1) * scale * (if wake.near > 0.5 then 0.84 else 0.92)
			one:Put(
				wake:Upright(s, 0, 0.05 * scale * abs(sin(t * 7 + mark.id)))
					* CFrame.new(0, 0, -0.14)
					* CFrame.Angles(0, 0, 0.05 * sin(t * 9 + mark.id * 2)),
				V(1, 1, 0.3) * size
			)
		end)
		local size = min(1, long / (4 * scale)) * scale
		if wake.shown > 0 and size > 0.05 and from then
			state.reel:Put(
				Toon.upright(kit, from.place) * CFrame.new(0, 0, -0.3) * CFrame.Angles(0, 0, -t * 5),
				V(0.95, 0.95, 0.3) * size
			)
		else
			state.reel:Hide()
		end
	end,
}
