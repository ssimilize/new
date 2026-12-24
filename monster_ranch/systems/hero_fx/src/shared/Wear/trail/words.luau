--!native
--[[
	Sound Effects: the sky says what one hears, in letters as large as cushions. ZOOM! They pop up behind her one after the
	other, stand there, and then they get tired and fall over.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin = math.sin
local CARD = { line = 0, tones = false }

-- Strokes in a box from -0.5 to 0.5 and 0 to 1.2. A letter with an o in it has a face there.
local GLYPHS: { [string]: { { { number } } } } = {
	Z = {
		{ { -0.42, 1.08 }, { 0.42, 1.08 } },
		{ { 0.4, 1.06 }, { -0.4, 0.14 } },
		{ { -0.42, 0.12 }, { 0.42, 0.12 } },
	},
	M = {
		{ { -0.46, 0.06 }, { -0.4, 1.1 } },
		{ { -0.4, 1.1 }, { 0, 0.42 } },
		{ { 0, 0.42 }, { 0.4, 1.1 } },
		{ { 0.4, 1.1 }, { 0.46, 0.06 } },
	},
	W = {
		{ { -0.48, 1.1 }, { -0.28, 0.1 } },
		{ { -0.28, 0.1 }, { 0, 0.74 } },
		{ { 0, 0.74 }, { 0.28, 0.1 } },
		{ { 0.28, 0.1 }, { 0.48, 1.1 } },
	},
	H = {
		{ { -0.36, 1.12 }, { -0.36, 0.06 } },
		{ { 0.36, 1.12 }, { 0.36, 0.06 } },
		{ { -0.36, 0.6 }, { 0.36, 0.6 } },
	},
	E = {
		{ { -0.3, 1.1 }, { -0.3, 0.1 } },
		{ { -0.3, 1.08 }, { 0.36, 1.08 } },
		{ { -0.3, 0.6 }, { 0.26, 0.6 } },
		{ { -0.3, 0.12 }, { 0.36, 0.12 } },
	},
	["!"] = { { { 0.02, 1.14 }, { 0, 0.5 } }, { { 0, 0.12 }, { 0, 0.1 } } },
}
local WORDS = { { "Z", "O", "O", "M", "!" }, { "W", "H", "E", "E", "!" } }

local function letter(kit: any, sign: string, hue: number): any
	return Toon.thing(kit, "words." .. string.byte(sign) .. hue, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local colour = ({ k.accent, k.glow, w.Colour.mix(k.main, 0xFFFFFF, 0.12) })[hue]
		local light = w.Colour.mix(colour, 0xFFFFFF, 0.5)
		if sign == "O" then
			card:Fill(Toon.oval(0.07, 0.55, 0.72, 0.76), k.ink)
			card:Fill(Toon.oval(0, 0.6, 0.7, 0.74), k.ink)
			card:Fill(Toon.oval(0, 0.6, 0.6, 0.64), colour)
			card:Fill(Toon.oval(-0.3, 0.98, 0.15, 0.08, 0.6), light)
			Pals.face(card, w, { y = 0.66, size = 0.56, mood = "oh", ink = k.ink })
		else
			local lines = GLYPHS[sign]
			-- A thick shadow to the lower right, then the rim, then the colour.
			for _, line in lines do
				card:Line(
					{ { line[1][1] + 0.09, line[1][2] - 0.07 }, { line[2][1] + 0.09, line[2][2] - 0.07 } },
					0.44,
					k.ink,
					1
				)
			end
			for _, line in lines do
				card:Line(line, 0.44, k.ink, 1)
			end
			for _, line in lines do
				card:Line(line, 0.26, colour, 1)
			end
			local line = lines[1]
			local a, b = line[1], line[2]
			card:Line({
				{ a[1] - 0.04, a[2] - 0.02 },
				{ a[1] * 0.6 + b[1] * 0.4 - 0.04, a[2] * 0.6 + b[2] * 0.4 - 0.02 },
			}, 0.06, light, 1)
		end
		return card.shape
	end, CARD)
end

return {
	id = "words",
	slot = "trail",
	name = "Sound Effects",
	line = "Everybody can read how fast you are.",
	set = "comet",
	tier = 3,
	channels = { "main", "accent", "glow" },
	budget = { particles = 24, parts = 18, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, letters = {}, order = {} }
		state.wake = Wake.new(kit, { every = 2.5, long = if kit.own then 21 else 16, flow = 14, from = 3 })
		local hue = 0
		for _, word in WORDS do
			for _, sign in word do
				hue = hue % 3 + 1
				table.insert(state.letters, letter(kit, sign, hue))
				if hue == 3 then
					Toon.rest()
				end
			end
		end
		state.spot = kit:Point()
		state.stars = kit:Spray(state.spot, {
			sprite = "streak",
			n = 24,
			life = { 0.25, 0.4 },
			speed = { 7, 12 },
			size = { { 0, 0.5 }, { 1, 0 } },
			colour = { kit.colours.glow, 0xFFFFFF },
			from = "ball",
			drag = 3,
			aim = true,
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale, long = kit.time, wake.scale, wake.long
		local n = #state.letters
		local used = {}
		if wake.shown > 0 then
			-- One reads from the left, or from above: which end of the word comes first is decided when it begins.
			for _, mark in wake.marks do
				local word = (mark.id - 1) // 5
				local place = (mark.id - 1) % 5
				if state.order[word] == nil then
					local eye = workspace and workspace.CurrentCamera
					local right = if eye then eye.CFrame.RightVector:Dot(wake.way) else 1
					state.order[word] = right > 0.35
					state.order[word - 8] = nil
				end
				local index = (word % 2) * 5 + (if state.order[word] then place + 1 else 5 - place)
				if mark.s < long and not used[index] then
					used[index] = true
					local one = state.letters[index]
					local tired = Ease.at(mark.s, long * 0.62, long)
					local size = Ease.pop(mark.age, 0.8)
						* (1 - Ease.into(tired))
						* scale
						* (1.75 - 0.4 * wake.near)
					local lean = (Wake.hash(mark.id, 1) - 0.5) * 0.5
					local own = wake:Upright(
						mark.s,
						(Wake.hash(mark.id, 5) - 0.5) * 0.7 * scale,
						(-0.9 - 2.4 * Ease.into(tired)) * scale
					) * CFrame.Angles(
						0,
						0,
						lean
							+ 0.06 * sin(t * 6 + mark.id)
							+ (if lean > 0 then 1.6 else -1.6) * Ease.into(tired)
					)
					one:Put(
						own * CFrame.new(0, 0, -0.03 * (mark.id % 5)),
						V(size, size * (1 + 0.05 * sin(t * 9 + mark.id)), 0.3)
					)
				end
			end
			local first = wake.marks[1]
			if first and first.id ~= state.last then
				state.last = first.id
				kit:Put(state.spot, CFrame.new(first.place))
				state.stars:Burst(5)
			end
		end
		for i = 1, n do
			if not used[i] then
				state.letters[i]:Hide()
			end
		end
	end,
}
