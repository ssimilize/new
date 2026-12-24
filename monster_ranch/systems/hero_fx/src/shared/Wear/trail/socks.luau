--!native
--[[
	Going South: here they are, all the socks that were ever missing after washing day. They have wings now and fly in order, like
	geese. No two of them are a pair, except the last two, and those have not noticed yet.
]]
local Build = script.Parent.Parent.Parent.Build
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, pi = math.sin, math.pi
local CARD = { line = 0, tones = false }

local function sock(kit: any, kind: number, beat: number, mood: string): any
	return Toon.thing(kit, "socks.s" .. kind .. beat .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local colour = Pals.bright(w, ({ k.main, 0xFFFFFF, k.accent, 0x7BC8F0, k.glow })[kind])
		local other = ({ k.glow, k.main, 0xFFFFFF, 0xFFFFFF, mix(k.main, 0xFFFFFF, 0.2) })[kind]
		-- The wing behind.
		local up = if beat == 1 then 1 else -0.55
		local function wing(x: number, y: number, side: number, tone: number)
			local path = Toon.Brush.smooth({
				{ x, y },
				{ x + side * 0.34, y + 0.7 * up },
				{ x + side * 0.98, y + 1.0 * up },
				{ x + side * 0.9, y + 0.56 * up },
				{ x + side * 1.04, y + 0.34 * up },
				{ x + side * 0.74, y + 0.12 * up },
				{ x + side * 0.3, y - 0.14 },
			}, true, 3)
			card:Rim(path, 0.09, k.ink)
			card:Fill(path, tone)
		end
		wing(0.34, 0.24, 1, 0xDCE6F6)
		wing(-0.34, 0.24, -1, 0xFFFFFF)
		-- The sock: it looks out of the leg, the foot hangs to the right.
		local shape = Toon.Brush.smooth({
			{ -0.46, 0.84 },
			{ 0.46, 0.84 },
			{ 0.44, 0.0 },
			{ 0.56, -0.3 },
			{ 1.0, -0.42 },
			{ 1.08, -0.74 },
			{ 0.8, -0.94 },
			{ 0.1, -0.92 },
			{ -0.36, -0.66 },
			{ -0.46, -0.1 },
		}, true, 3)
		card:Rim(shape, 0.1, k.ink)
		card:Fill(shape, colour)
		if kind % 2 == 1 then
			card:Fill({ -0.44, -0.06, 0.44, -0.06, 0.48, -0.26, -0.44, -0.26 }, other)
			card:Fill(
				Toon.Brush.smooth(
					{ { 0.72, -0.4 }, { 1.0, -0.44 }, { 1.06, -0.74 }, { 0.8, -0.92 }, { 0.66, -0.9 } },
					true,
					2
				),
				other
			)
		else
			for _, p in { { -0.22, -0.2 }, { 0.2, -0.36 }, { -0.1, -0.62 }, { 0.46, -0.72 }, { 0.82, -0.6 } } do
				card:Fill(Toon.oval(p[1], p[2], 0.1, 0.1), other)
			end
		end
		local cuff = Pals.box(-0.54, 0.7, 0.54, 1.06, 0.1)
		card:Rim(cuff, 0.09, k.ink)
		card:Fill(cuff, other)
		for i = -2, 2 do
			card:Line({ { i * 0.2, 0.78 }, { i * 0.2, 0.98 } }, 0.05, mix(other, k.ink, 0.35), 1)
		end
		Pals.face(card, w, { y = 0.4, size = 0.54, mood = mood, ink = k.ink })
		return card.shape
	end, CARD)
end

return {
	id = "socks",
	slot = "trail",
	name = "Going South",
	line = "Every sock you ever lost. They are fine. They have wings now.",
	set = "dragonlord",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 14, parts = 18, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, socks = {} }
		state.wake = Wake.new(kit, { every = 2.4, long = if kit.own then 19 else 15, flow = 10, from = 2 })
		for i, kind in if kit.own then { 1, 2, 3, 4, 5, 5 } else { 1, 2, 3, 4 } do
			local mood = if i == 1 then "smile" elseif i == 4 then "sleep" else "happy"
			state.socks[i] = Toon.flip(kit, { sock(kit, kind, 1, mood), sock(kit, kind, 2, mood) })
			Toon.rest()
		end
		state.spot = kit:Point()
		state.down = kit:Spray(state.spot, {
			sprite = "feather",
			n = 14,
			rate = 7,
			life = { 1, 1.6 },
			speed = { 1, 3 },
			size = { { 0, 0 }, { 0.1, 0.44 }, { 0.8, 0.44 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xDCE6F6 },
			from = "ball",
			gravity = 3,
			spin = { -90, 90 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		local behind = wake.near > 0.5
		for i, one in state.socks do
			-- A wedge: one in front, then two and two, wider and wider.
			local row = i // 2
			local side = if i == 1 then 0 else (if i % 2 == 0 then 1 else -1)
			local s = 2.2 + row * (if behind then 1.55 else 4.0) + (if side < 0 then 0.5 else 0)
			local size = wake:Seat(s)
			if size == 0 then
				one:Hide()
				continue
			end
			local late = i * 0.8
			local beat = t * 3.4 - late
			local own = wake:Upright(
				s * scale,
				side * (if behind then 0.62 + 0.42 * row else 0.7 + 0.55 * row) * scale,
				0.16 * sin(beat * 2 * pi + 0.8) * scale
			) * CFrame.new(0, 0, -0.14 - (if behind then 0.1 * row else 0.05 * row) - 0.03 * i) * CFrame.Angles(
				0,
				0,
				0.12 * sin(t * 2.4 - late)
			)
			one:Show(
				if beat % 1 < 0.5 then 1 else 2,
				own,
				V(0.86, 0.86 * (1 + 0.05 * sin(beat * 2 * pi)), 0.3) * size
			)
			if i == 2 then
				kit:Put(state.spot, own)
			end
		end
		state.down:Rate(if wake.shown > 0 then 1 else 0)
	end,
}
