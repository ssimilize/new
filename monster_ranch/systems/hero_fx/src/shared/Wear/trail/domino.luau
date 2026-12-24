--!native
--[[
	Chain Reaction: she sets up dominoes as she goes, one behind the other, and each of them sees it coming. Tock, tock, tock. The
	snail at the end has built half of it and has just turned round.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, abs, min, max = math.sin, math.abs, math.min, math.max
local CARD = { line = 0, tones = false }

-- Its foot at 0. mood: smile, oh when the next one leans, blink when it lies
local function stone(kit: any, kind: number, mood: string): any
	return Toon.thing(kit, "domino.stone" .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local colour = ({ 0xFFFFFF, Pals.bright(w, k.glow), Pals.bright(w, k.main) })[kind]
		local side = Pals.box(-0.42, 0, 0.74, 1.94, 0.16)
		card:Rim(side, 0.1, k.ink)
		card:Fill(side, w.Colour.mix(colour, k.ink, 0.35))
		local face = Pals.box(-0.56, 0, 0.56, 2.0, 0.16)
		card:Rim(face, 0.05, k.ink)
		card:Fill(face, colour)
		card:Line({ { -0.4, 0.92 }, { 0.4, 0.92 } }, 0.07, k.ink, 1)
		local dots = ({
			{ { 0, 0.46 } },
			{ { -0.22, 0.64 }, { 0.22, 0.28 } },
			{ { -0.24, 0.66 }, { 0, 0.46 }, { 0.24, 0.26 } },
		})[kind]
		for _, p in dots do
			card:Fill(Toon.oval(p[1], p[2], 0.12, 0.12), k.ink)
		end
		Pals.face(card, w, { y = 1.5, size = 0.58, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

local function snail(kit: any, mood: string): any
	return Toon.thing(kit, "domino.snail" .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local skin = 0xFFD9A0
		for side = -1, 1, 2 do
			card:Line({ { -0.6 + side * 0.16, 0.8 }, { -0.62 + side * 0.34, 1.34 } }, 0.15, k.ink, 1)
			card:Fill(Toon.oval(-0.62 + side * 0.35, 1.38, 0.14, 0.14), k.ink)
		end
		local foot = Toon.Brush.smooth({
			{ -0.9, 0 },
			{ -1.02, 0.5 },
			{ -0.9, 0.94 },
			{ -0.5, 1.04 },
			{ -0.2, 0.8 },
			{ -0.16, 0.4 },
			{ 0.9, 0.3 },
			{ 1.3, 0 },
			{ 0.2, -0.08 },
		}, true, 3)
		card:Rim(foot, 0.1, k.ink)
		card:Fill(foot, skin)
		card:Fill(Toon.oval(0.32, 0.76, 0.72, 0.68), k.ink)
		card:Fill(Toon.oval(0.32, 0.76, 0.62, 0.58), k.accent)
		card:Line({
			{ 0.8, 0.62 },
			{ 0.6, 1.16 },
			{ 0.0, 1.1 },
			{ -0.06, 0.6 },
			{ 0.38, 0.44 },
			{ 0.5, 0.78 },
			{ 0.26, 0.82 },
		}, 0.1, k.ink, 4)
		Pals.face(card, w, { x = -0.58, y = 0.66, size = 0.46, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "domino",
	slot = "trail",
	name = "Chain Reaction",
	line = "It took the snail a week to set them up. It took you one second.",
	set = "windup",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 14, parts = 40, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, stones = {} }
		state.wake = Wake.new(
			kit,
			{ every = 1.55, long = if kit.own then 20 else 15, flow = 7.5, from = 2, low = 0.9 }
		)
		for i = 1, if kit.own then 12 else 10 do
			local kind = i % 3 + 1
			state.stones[i] = Toon.flip(
				kit,
				{ stone(kit, kind, "smile"), stone(kit, kind, "oh"), stone(kit, kind, "blink") }
			)
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.snail = Toon.flip(kit, { snail(kit, "smile"), snail(kit, "oh") })
		state.spot = kit:Point()
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 14,
			life = { 0.3, 0.55 },
			speed = { 3, 6 },
			size = { { 0, 0.2 }, { 0.3, 0.42 }, { 1, 0 } },
			colour = { kit.colours.glow, 0xFFFFFF },
			from = "ball",
			spin = { -120, 120 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale, long = kit.time, wake.scale, wake.long
		-- Up to here they stand; the fall runs along with them, so that there is always one that has just been hit.
		local edge = (if wake.near > 0.5 then 2.2 else 7) * scale
		local lay = 1.5 * scale
		wake:Each(state.stones, function(one, mark, share)
			local over = (mark.s - edge) / lay
			local fall = Ease.into(min(max(over, 0), 1))
			-- It lies on the next one, and gives a small jump when it gets there.
			local angle = -1.18 * fall
				+ (if over > 1 then 0.12 * math.exp(-(over - 1) * 3) * abs(sin((over - 1) * 9)) else 0)
			local shiver = if over > -1.2 and over < 0 then 0.05 * sin(t * 40) else 0
			local foot = wake:Upright(mark.s)
				* CFrame.new(
					0,
					-0.5 * scale,
					-0.12 - (if wake.near > 0.5 then 0.04 * mark.s / scale else 0.02 * (mark.id % 3))
				)
			-- Which way is back in this picture.
			local way = foot:VectorToObjectSpace(-mark.y)
			local lean = if way.X > 0 then -angle else angle
			one:Show(
				if over > 0.9 then 3 elseif over > -1.2 then 2 else 1,
				foot * CFrame.Angles(0, 0, lean + shiver),
				V(0.94, 0.94, 0.3) * max(min(share, 1.15), 0.01) * scale
			)
			if over >= 1 and not mark.hit then
				mark.hit = true
				kit:Put(state.spot, foot * CFrame.new(0, 1.4 * scale, -0.2))
				state.stars:Burst(4)
			end
		end)
		local seat = if wake.near > 0.5 then 4.4 else max(long / scale - 1.9, 0)
		local size = wake:Seat(seat)
		if size > 0 and long > edge then
			local start = abs(sin(t * 5))
			state.snail:Show(
				if t % 3 < 1.8 then 2 else 1,
				wake:Upright(
					seat * scale,
					(if wake.near > 0.5 then 1.25 else 0) * scale,
					((if wake.near > 0.5 then -0.4 else 0.3) + 0.12 * start) * scale
				)
					* CFrame.new(0, 0, -0.5)
					* CFrame.Angles(0, 0, 0.06 * sin(t * 5)),
				V(1, 1, 0.3) * size
			)
		else
			state.snail:Hide()
		end
	end,
}
