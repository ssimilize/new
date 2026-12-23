--!native
--[[
	Forty Sneakers: a caterpillar has put on all its running shoes and comes after her. The front has no trouble. The end finds
	that the front could have asked.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, cos, min, max = math.sin, math.cos, math.min, math.max
local CARD = { line = 0, tones = false }

-- A ball with a pair of shoes; step 1 the left one is up, 2 the right one. kind: 1, 2 the body, 3 the head, 4 the end.
local function ring(kit: any, kind: number, step: number): any
	return Toon.thing(kit, "shoes.ring" .. kind .. step, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local colour = if kind == 2 then k.glow elseif kind == 1 then k.accent else mix(k.accent, k.glow, 0.5)
		for side = -1, 1, 2 do
			local up = if (side == -1) == (step == 1) then 0.3 else 0
			local u = side * 0.42
			card:Line({ { side * 0.32, -0.6 }, { u, -1.0 + up } }, 0.2, k.ink, 1)
			local shoe = Toon.Brush.smooth({
				{ u - 0.2, -0.92 + up },
				{ u + 0.16, -0.92 + up },
				{ u + side * 0.36, -1.16 + up },
				{ u + side * 0.38, -1.34 + up },
				{ u - side * 0.26, -1.34 + up },
				{ u - side * 0.26, -1.05 + up },
			}, true, 3)
			card:Rim(shoe, 0.07, k.ink)
			card:Fill(shoe, k.main)
			card:Fill({
				u - 0.24 + (side - 1) * 0.06,
				-1.25 + up,
				u + 0.3 + (side - 1) * 0.06,
				-1.25 + up,
				u + 0.3 + (side - 1) * 0.06,
				-1.36 + up,
				u - 0.24 + (side - 1) * 0.06,
				-1.36 + up,
			}, 0xFFFFFF)
			card:Line({ { u - 0.05, -1.04 + up }, { u + side * 0.16, -1.1 + up } }, 0.05, 0xFFFFFF, 1)
		end
		if kind == 3 then
			for side = -1, 1, 2 do
				card:Line({ { side * 0.3, 0.7 }, { side * 0.42, 1.15 }, { side * 0.66, 1.3 } }, 0.1, k.ink, 3)
				card:Fill(Toon.oval(side * 0.68, 1.32, 0.16, 0.16), k.ink)
				card:Fill(Toon.oval(side * 0.68, 1.32, 0.1, 0.1), k.main)
			end
		end
		local body = Toon.oval(0, 0, 0.9, 0.86)
		card:Rim(body, 0.09, k.ink)
		card:Fill(body, colour)
		card:Fill(Toon.oval(0, -0.3, 0.58, 0.42), mix(colour, 0xFFFFFF, 0.45))
		card:Fill(Toon.oval(-0.42, 0.46, 0.2, 0.11, 0.6), mix(colour, 0xFFFFFF, 0.7))
		if kind == 4 then
			-- The end has a face as well, and a flag: it is far away from everything.
			Pals.face(
				card,
				w,
				{ y = 0.12, size = 0.86, mood = if step == 1 then "oh" else "sulk", ink = k.ink }
			)
		elseif kind == 3 then
			Pals.face(card, w, { y = 0.12, size = 0.86, mood = "happy", ink = k.ink })
		else
			for i = -1, 1 do
				card:Fill(
					Toon.oval(i * 0.42, 0.22 - 0.06 * math.abs(i), 0.12, 0.12),
					mix(colour, k.ink, 0.25)
				)
			end
		end
		return card.shape
	end, CARD)
end

return {
	id = "shoes",
	slot = "trail",
	name = "Forty Sneakers",
	line = "A caterpillar runs after you. Its last feet did not vote for this.",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 18, parts = 22, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, rings = {} }
		state.wake = Wake.new(kit, { every = 1.8, long = if kit.own then 20 else 15, flow = 14, from = 2.6 })
		local count = if kit.own then 10 else 7
		for i = 1, count do
			local kind = if i == 1 then 3 elseif i == count then 4 else i % 2 + 1
			state.rings[i] = Toon.flip(kit, { ring(kit, kind, 1), ring(kit, kind, 2) })
			Toon.rest()
		end
		state.spot = kit:Point()
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 18,
			rate = 16,
			life = { 0.35, 0.7 },
			speed = { 1, 4 },
			size = { { 0, 0.4 }, { 0.4, 0.8 }, { 1, 0 } },
			see = { { 0, 0.1 }, { 1, 1 } },
			colour = { 0xFFFFFF, 0xEFE6DA },
			from = "ball",
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local room = wake.long / scale
		local count = #state.rings
		-- From behind there is not room for all of them: they come closer, and the end stays in the picture.
		local gap = min(1.45, max(room - 1.2, 0) / count)
		local far = wake.shown > 0 and room > 2
		for i, one in state.rings do
			-- A wave runs through it from the front to the end.
			local late = i * 0.75
			local up = 0.4 * sin(t * 11 - late)
			local s = (0.2 + (i - 1) * gap + (if i == count then 0.35 + 0.3 * sin(t * 2.3) else 0)) * scale
			local size = scale * min(1, room / 6) * (if i == 1 or i == count then 1.08 else 0.92)
			-- Seen from behind only every other ring has a place.
			if not far or wake.near > 0.5 and i > 1 and i < count and i % 2 == 0 then
				one:Hide()
				continue
			end
			local own = wake:Upright(s, 0.25 * scale * cos(t * 5.5 - late), up * scale)
				* CFrame.Angles(0, 0, 0.1 * cos(t * 11 - late))
			-- Who is nearer to us lies before the others.
			local wide, tall = 1 + 0.07 * sin(t * 22 - late), 1 - 0.07 * sin(t * 22 - late)
			one:Show(
				if sin(t * 11 - late) > 0 then 1 else 2,
				own
					* CFrame.new(
						0,
						0,
						if wake.near > 0.5 then -0.06 * i else 0.05 * i - (if i == count then 0.8 else 0)
					),
				V(wide, tall, 0.25) * size
			)
			if i == count then
				kit:Put(state.spot, own * CFrame.new(0, -1.2 * scale, 0.2))
			end
		end
		state.dust:Rate(if far then 1 else 0)
	end,
}
