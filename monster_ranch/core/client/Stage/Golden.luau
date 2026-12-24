--!strict
--[[
	Golden: the sound of Big, the golden light: the sound of the whole game. Warm and bright, and always the same ladder: the first
	light is the root, three are a chord, eight stand two octaves above it, twelve are everything. So the ear counts along: one more
	step up the ladder is one light more, and where the chord is full a body is full: 1 a horse, 3 a house, 8 a hill.
	NOBODY HAS HEARD IT YET.

	  light        count 1..12, at       one light arrives as the how manieth. At 1, 3 and 8 it rings longer: that body is full
	  light.pour   count, over, at       so many are poured into something, all in one sound: the way there, the run up the ladder, the
	                                     chord that stays. over = seconds until the first one arrives (default 0.35; the balls of Big
	                                     follow each other within 0.3 s, so eight single `light` would be mud)
	  light.fly    count, at             lights leave: a hand opens, air and gold
	  light.lies   at                    a drop that lies in the grass glints. Quiet, one of three little answers; for the nearest drop
	                                     every two or three seconds
	  heart.fly    count, over, at       a heart leaves a foe that is loved: two beats, a kiss that whistles up, and it lands (over, 0.62 s).
	                                     count: the how manieth heart, each a step higher
	  giant.look  giant.stand  giant.step  giant.breath   at        whoever lies under the home: one eye opens; it gets up; one of its
	                                     steps, heard from its back; it breathes and all the crockery with it
]]

local Phrase = require(script.Parent.Phrase)
local line, notes, bar, ring = Phrase.line, Phrase.notes, Phrase.bar, Phrase.ring
local thump, deep, plop = Phrase.thump, Phrase.deep, Phrase.plop

local RISE = { 60, 64, 67, 72, 76, 79, 84, 88, 91, 96, 98, 100 }

-- Warm: a horn whose mouth opens and closes again.
local function warm(midi: number, delay: number, gain: number, long: number, open: number, more: any?): any
	return line("horn", midi, gain, {
		{ delay, 0, 0, 350 },
		{ delay + 0.05, 0.8, 0, open },
		{ delay + long * 0.35, 1, 0, open * 0.8 },
		{ delay + long, 0, 0, 350 },
	}, more)
end

return function(Make: { [string]: any }, Tries: { [string]: { any } })
	local function many(given: any, most: number): number
		return math.clamp(math.round(given.count or 1), 1, most)
	end

	Make.light = function(given, take)
		local count = many(given, 12)
		local n = RISE[count]
		local full = count == 1 or count == 3 or count == 8 or count == 12
		local layers = {
			bar(n + (if n < 72 then 12 else 0), 0, 0.6),
			ring(n + 12, 0.005, if n > 84 then 0.09 else 0.16, 0.13 + 0.03 * take),
			ring(n, 0, 0.3, if full then 0.4 else 0.2),
			warm(if n > 79 then n - 12 else n, 0, 0.32, if full then 0.7 else 0.34, 1500),
		}
		if full and count > 1 then
			table.insert(layers, warm(60, 0.02, 0.26, 0.8, 1300, { twin = { 7.02, 0.8 } }))
		end
		return { key = "light/" .. (if full then "full" else "one"), vary = 0, far = 60, layers = layers }
	end
	Tries.light = { { count = 2 }, { count = 3 } }

	Make["light.pour"] = function(given, take)
		local count = many(given, 12)
		local at = math.clamp(given.over or 0.35, 0.05, 1.5)
		local gap = math.clamp(0.36 / count, 0.04, 0.1)
		local steps = {}
		for index = 1, count do
			local semis = RISE[index] - 60
			table.insert(steps, { at + (index - 1) * gap, gap * 1.5, semis, 0.6 + 0.4 * index / count, -2 })
		end
		-- One voice climbs: every note but the last is cut by the next.
		local points = {}
		for index, step in steps do
			local stop = if index < count then gap * 0.96 else 0.34
			table.insert(points, { step[1], 0, step[3] - 2 })
			table.insert(points, { step[1] + 0.012, step[4], step[3] })
			table.insert(points, { step[1] + stop * 0.5, step[4] * 0.75, step[3] })
			table.insert(points, { step[1] + stop, 0, step[3] })
		end
		local done = at + (count - 1) * gap
		local stay = 0.55 + 0.09 * count
		local layers = {
			line("hiss", 1.5, 0.22, {
				{ 0, 0, 0, 1500 },
				{ at * 0.8, 0.6, 0, 2600 + 80 * take },
				{ done, 0.8, 0, 3600 },
				{ done + 0.12, 0, 0, 2000 },
			}),
			line("sine", 72, 0.5, points),
			bar(RISE[count] + (if count < 4 then 12 else 0), done, 0.75),
			ring(RISE[count], done, 0.22, 0.16 + 0.04 * count, { twin = { 12.03, 0.3 } }),
			warm(60, at, 0.34, done - at + stay, 1100 + 90 * count, { twin = { 7.02, 0.8 } }),
		}
		if count >= 3 then -- a house: the third makes it a chord
			table.insert(layers, warm(64, at + 2 * gap, 0.3, done - at + stay * 0.9, 1500))
		end
		if count >= 8 then -- a hill: the ground opens under it
			table.insert(layers, warm(48, done - 0.03, 0.42, stay, 900))
			table.insert(layers, deep(done, 0.35, 0.7, 0.7))
			table.insert(layers, ring(88, done + 0.03, 0.1, 0.55, { shake = { 6, 0.4 } }))
		end
		return {
			key = "light.pour/" .. (if count >= 8 then 8 elseif count >= 3 then 3 else 1),
			vary = 0,
			far = 60 + 20 * count,
			big = count >= 3,
			duck = if count >= 8 then { 0.4, 1.4 } else nil,
			layers = layers,
		}
	end
	Tries["light.pour"] = { { count = 1 }, { count = 3 }, { count = 8 } }

	Make["light.fly"] = function(given, take)
		local count = many(given, 12)
		local high = RISE[math.min(count + 2, 9)] - 60
		return {
			key = "light.fly",
			vary = 0.02,
			far = 50,
			layers = {
				plop(72, 0, 0.35, 7, 0.07),
				line("sine", 72, 0.3, {
					{ 0.02, 0, 0 },
					{ 0.07, 1, high * 0.5 },
					{ 0.2, 0.5, high + ({ 0, 2, 4 })[take] },
					{ 0.34, 0, high + 5 },
				}, { twin = { 7.02, 0.35 } }),
				line("hiss", 1.6, 0.3, { { 0, 0.1, 0, 1200 }, { 0.09, 1, 0, 2600 }, { 0.36, 0, 0, 4200 } }),
				warm(60, 0, 0.16, 0.36, 1200),
			},
		}
	end
	Tries["light.fly"] = { { count = 3 } }

	Make["light.lies"] = function(_, take)
		local tune = ({
			"0 0.3 7 0.7 0 | 0.12 0.4 12 1 0",
			"0 0.3 4 0.8 0 | 0.15 0.45 7 1 0",
			"0 0.25 12 0.6 0 | 0.1 0.25 7 0.7 0 | 0.22 0.4 16 1 0",
		})[take]
		return {
			key = "light.lies",
			vary = 0,
			far = 14,
			layers = {
				notes("sine", 72, 0.3, tune),
				warm(60, 0, 0.12, 0.6, 900, { twin = { 7.02, 0.6 } }),
			},
		}
	end

	Make["heart.fly"] = function(given, take)
		local count = many(given, 5)
		local up = ({ 0, 2, 4, 7, 12 })[count]
		local over = math.clamp(given.over or 0.62, 0.3, 1.2)
		return {
			key = "heart.fly",
			vary = 0,
			big = true,
			far = 120,
			duck = { 0.5, 1.2 },
			layers = {
				thump(0, 0.9, 0.62), -- bu-bumm
				thump(0.13, 0.65, 0.5),
				line("nose", 72, 0.2, { { 0.1, 0, 3, 1400 }, { 0.13, 1, 0, 900 }, { 0.17, 0, 5, 2200 } }), -- a kiss
				line("sine", 72 + up, 0.42, {
					{ 0.16, 0, -8 },
					{ 0.22, 1, -3 },
					{ over * 0.75, 0.8, 7 + ({ 0, 2, 5 })[take] },
					{ over, 0.2, 0 },
					{ over + 0.02, 0, 0 },
				}, { vibrato = { 0.5, 8, 0.05 } }),
				bar(72 + up, over, 0.8),
				bar(76 + up, over + 0.08, 0.7),
				warm(60 + up, over, 0.4, 0.9, 1400, { twin = { 4, 0.8 } }),
				ring(84 + up, over + 0.08, 0.2, 0.35),
			},
		}
	end

	Make["giant.look"] = function(_, take)
		return {
			key = "giant.look",
			vary = 0,
			big = true,
			far = 200,
			layers = {
				line("water", 0.5, 0.5, { { 0, 0, 0, 400 }, { 0.12, 1, 0, 900 }, { 0.3, 0, 0, 500 } }), -- a lid as large as a door
				plop(48, 0.16, 0.7, 14, 0.2),
				line("horn", 48, 0.5, { -- hm?
					{ 0.42, 0, -3, 300 },
					{ 0.6, 0.8, 0, 700 },
					{ 0.95, 1, ({ 2, 0, 3 })[take], 800 },
					{ 1.4, 0.7, 7, 1100 },
					{ 1.7, 0, 8, 500 },
				}, { shake = { 11, 0.45 }, twin = { 12.03, 0.4 } }),
				ring(72, 0.3, 0.12, 0.7, { twin = { 7.02, 0.6 } }),
			},
		}
	end

	Make["giant.stand"] = function(_, take)
		return {
			key = "giant.stand",
			vary = 0,
			big = true,
			far = 600,
			duck = { 0.3, 3 },
			layers = {
				{
					sample = "rumble",
					gain = 0.75,
					pitch = 0.7,
					long = 1.9,
					release = 0.6,
					swell = { { 0, 0.1 }, { 0.9, 1 }, { 1.9, 0.5 } },
					filter = { "Bandpass", 700, 0.6 },
					shake = { 8, 0.5 },
				},
				line("reed", 43, 0.75, { -- it lifts, and one hears how heavy one is
					{ 0.2, 0, -5, 300 },
					{ 0.9, 0.8, 0, 700 },
					{ 1.6, 1, ({ 5, 7, 4 })[take], 1200 },
					{ 2.05, 0, 3, 400 },
				}, { shake = { 10, 0.6 }, twin = { 12.02, 0.6 } }),
				bar(88, 0.5, 0.35), -- the cups in the cupboard
				bar(91, 0.62, 0.3),
				bar(86, 0.84, 0.35),
				bar(93, 1.1, 0.3),
				deep(2.05, 0.6, 0.6, 0.9), -- it stands
				warm(60, 2.05, 0.6, 1.4, 1100, { twin = { 12.02, 0.7 } }),
				warm(67, 2.1, 0.4, 1.3, 1200, { twin = { 9, 0.7 } }),
			},
		}
	end

	Make["giant.step"] = function(_, take)
		return {
			key = "giant.step",
			vary = 0.03,
			big = true,
			far = 400,
			layers = {
				deep(0, 0.5, 0.5 + 0.03 * take, 0.9),
				warm(55, 0, 0.4, 0.45, 1000),
				{
					sample = "boom",
					gain = 1,
					pitch = 0.75,
					long = 0.25,
					release = 0.35,
					filter = { "Bandpass", 650, 0.8 },
				},
				bar(84 + ({ 4, 2, 7 })[take], 0.16, 0.3), -- and the cups
				bar(84 + ({ 9, 7, 4 })[take], 0.25, 0.22),
				line("reed", 45, 0.16, { { 0.1, 0, 2, 500 }, { 0.2, 1, 0, 800 }, { 0.42, 0, -2, 400 } }), -- the gate creaks
			},
		}
	end

	Make["giant.breath"] = function(_, take)
		local long = 3 + 0.2 * take
		return {
			key = "giant.breath",
			vary = 0.03,
			far = 150,
			layers = {
				line("wind", 0.8, 0.35, {
					{ 0, 0, 0, 500 },
					{ long * 0.4, 1, 0, 1100 },
					{ long * 0.5, 0.1, 0, 600 },
					{ long * 0.7, 0.8, 0, 800 },
					{ long, 0, 0, 450 },
				}),
				line("horn", 60, 0.2, {
					{ long * 0.5, 0, 0, 400 },
					{ long * 0.7, 1, -2, 600 },
					{ long, 0, -5, 300 },
				}, { shake = { 14, 0.5 } }),
			},
		}
	end
end
