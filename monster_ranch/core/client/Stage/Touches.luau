--!strict
--[[
	Touches: a finger on a body, a paw on a cloud. NOBODY HAS HEARD THEM YET.

	  poke           stuff, body, at     a finger: nine stuffs (none: a warm body), short; an octave lower with each size
	  cloud.pat      stuff, at           a hill bats a cloud: soft and huge, and what it is made of answers
	  cloud.take  cloud.drop    at       between her paws; let go again
	  cloud.drink    count 1..8, at      one gulp a second while it drinks: a glass that is filled from below. The eighth: full, hic
	  cloud.wring    at                  1.2 s: twisted, and it gives everything
	  cloud.front    at                  the wall of colour runs past: it comes, is here after 1.1 s, and is gone
	  cloud.meet     at                  two of them meet: thunder, but of wool
	  cloud.thanks   count 1..12, at     a heart flies up to whoever made the weather
]]

local Phrase = require(script.Parent.Phrase)
local Sizes = require(script.Parent.Sizes)
local line, notes, bar, ring = Phrase.line, Phrase.notes, Phrase.bar, Phrase.ring
local snap, thump, deep, plop = Phrase.snap, Phrase.thump, Phrase.deep, Phrase.plop
local NOTE = Sizes.NOTE

type Draw = (n: number, b: number, take: number) -> { any }

-- n: the note of the body, never below C4 (a phone); b: its size; s: how long, longer the larger it is.
local function long(b: number): number
	return 0.09 + 0.06 * b
end

local Pokes: { [string]: Draw } = {
	none = function(n, b, take)
		return { thump(0, 0.6, 1.5 - 0.25 * b), plop(n + ({ 0, 2, 4 })[take], 0, 0.4, 5, long(b)) }
	end,
	ink = function(n, b, take) -- the cap of a pen
		return {
			snap(0, 1, 1.7 - 0.25 * b, 1200 - 200 * b),
			plop(n + ({ 7, 12, 4 })[take], 0.01, 0.8, 9, 0.05 + 0.03 * b),
		}
	end,
	jelly = function(n, b, take) -- and it trembles after
		local far = 0.45 + 0.25 * b
		return {
			plop(n, 0, 0.6, 7, 0.06 + 0.03 * b),
			line("sine", n + ({ 0, 4, 7 })[take], 0.7, { { 0.03, 0, 0 }, { 0.06, 1, 0 }, { far, 0, 0 } }, {
				vibrato = { 2.4, 9 - 1.8 * b, 0 },
				shake = { 9 - 1.8 * b, 0.5 },
			}),
		}
	end,
	clay = function(n, b, take) -- a dent that stays
		return {
			thump(0, 1, 1.05 - 0.17 * b),
			line("hiss", 0.6, 0.6, { { 0, 1, 0, 900 - 120 * b }, { long(b) + 0.03 * take, 0, 0, 350 } }),
			line("horn", n, 0.35, { { 0, 1, 0, 700 }, { long(b) * 1.4, 0, -4, 300 } }),
		}
	end,
	plush = function(n, b, take)
		local s = long(b)
		return {
			line("hiss", 0.6, 0.8, { { 0, 1, 0, 1000 - 150 * b }, { s, 0, 0, 400 } }),
			line("nose", n + ({ 7, 9, 4 })[take], 0.35, {
				{ s * 0.3, 0, -5, 800 },
				{ s * 0.7, 1, 3, 2000 - 250 * b },
				{ s * 1.2, 0.3, 0, 1100 },
				{ s * 1.6, 0.7, 2, 1500 },
				{ s * 2.2, 0, -4, 600 },
			}),
		}
	end,
	foil = function(n, b, take)
		return {
			line(
				"hiss",
				1.7,
				0.7,
				{ { 0, 1, 0, 4200 - 500 * b }, { long(b) * 1.3, 0, 0, 2800 } },
				{ shake = { 44 - 6 * b, 0.95 } }
			),
			ring(n + 12 + ({ 2, 6, 9 })[take], 0.01, 0.3, 0.1 + 0.08 * b, { twin = { 5.4, 0.5 } }),
		}
	end,
	paint = function(n, b, take) -- smack
		return {
			line("water", 1.5 - 0.15 * b, 0.9, { { 0, 1, 0, 2400 - 300 * b }, { long(b) * 1.2, 0, 0, 700 } }),
			plop(n + ({ 4, 0, 7 })[take], 0.02, 0.7, -9, 0.06 + 0.03 * b),
			plop(n + 12, 0.13 + 0.06 * b, 0.25, -7, 0.05),
		}
	end,
	film = function(n, b, take) -- the reel clicks on by one picture
		return {
			snap(0, 1, 1.3 - 0.15 * b, 900),
			bar(n + 12, 0, 0.5, 0.02),
			bar(n + ({ 7, 9, 5 })[take], 0.06 + 0.02 * b, 0.6, 0.03),
			line(
				"hiss",
				1.1,
				0.35,
				{ { 0.02, 1, 0, 1800 }, { 0.16 + 0.05 * b, 0, 0, 1300 } },
				{ shake = { 24, 1 } }
			),
		}
	end,
	fluff = function(n, b, take)
		return {
			line(
				"hiss",
				0.8,
				0.8,
				{ { 0, 0.3, 0, 600 }, { long(b) * 0.7, 1, 0, 1100 }, { long(b) * 2, 0, 0, 500 } }
			),
			line(
				"pipe",
				n + ({ 4, 7, 2 })[take],
				0.2,
				{ { 0.02, 0, 0, 900 }, { long(b), 1, 1, 900 }, { long(b) * 2, 0, 0, 500 } }
			),
		}
	end,
	moon = function(n, b, take) -- far down somebody has a bell
		return {
			line(
				"sine",
				n - 12 + ({ 0, 4, 7 })[take],
				0.7,
				{ { 0, 0, 0 }, { 0.02, 1, 0 }, { 0.1, 0.6, 0 }, { 0.7 + 0.2 * b, 0, 0 } },
				{
					twin = { 12.05, 0.6 },
				}
			),
			ring(n + 19, 0.02, 0.14, 0.2 + 0.05 * b),
		}
	end,
}

local function far(b: number): number
	return ({ 30, 60, 110, 260 })[b + 1]
end

return function(Make: { [string]: any }, Tries: { [string]: { any } })
	Make.poke = function(given, take)
		local b = math.clamp(math.round(tonumber(given.body) or 1), 0, 3)
		local id = if Pokes[given.stuff or ""] then given.stuff else "none"
		return {
			key = "poke/" .. b,
			stuff = id, -- the shelf has a row for each stuff of each size
			vary = 0.03,
			far = far(b),
			layers = Pokes[id](math.max(NOTE[b + 1], 60), b, take),
		}
	end
	Tries.poke = {}
	for b = 0, 3 do
		for _, id in { "none", "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" } do
			table.insert(Tries.poke, { body = b, stuff = id })
		end
	end

	Make["cloud.pat"] = function(given, take)
		local id = if Pokes[given.stuff or ""] then given.stuff else "fluff"
		local layers = {
			deep(0, 0.6, 0.45 + 0.03 * take, 0.8),
			line("hiss", 0.5, 1, { { 0, 0.5, 0, 500 }, { 0.08, 1, 0, 1000 }, { 0.75, 0, 0, 300 } }),
			line("horn", 60, 0.5, { -- boing, of a mattress as large as a field
				{ 0, 0, -9, 400 },
				{ 0.06, 1, -2, 900 },
				{ 0.35, 0.8, ({ 3, 5, 1 })[take], 800 },
				{ 0.95, 0, 0, 350 },
			}, { vibrato = { 0.7, 5, 0 } }),
		}
		for _, layer in Pokes[id](60, 3, take) do
			table.insert(layers, layer)
		end
		return { key = "cloud.pat", stuff = id, vary = 0.03, big = true, far = 500, layers = layers }
	end
	Tries["cloud.pat"] = {}
	for _, id in { "ink", "plush", "jelly", "clay", "foil", "paint", "film", "fluff", "moon" } do
		table.insert(Tries["cloud.pat"], { stuff = id })
	end

	Make["cloud.take"] = function(_, take)
		return {
			key = "cloud.take",
			vary = 0,
			far = 300,
			layers = {
				line("hiss", 0.6, 0.8, { { 0, 0, 0, 400 }, { 0.2, 1, 0, 1100 }, { 0.6, 0, 0, 500 } }),
				line("nose", 60, 0.35, { -- oh!
					{ 0.05, 0, 0, 500 },
					{ 0.15, 1, 4, 1300 },
					{ 0.35, 0.7, ({ 9, 7, 12 })[take], 1600 },
					{ 0.55, 0, 7, 700 },
				}),
				thump(0.08, 0.6, 0.6),
			},
		}
	end
	Make["cloud.drop"] = function(_, take)
		return {
			key = "cloud.drop",
			vary = 0,
			far = 300,
			layers = {
				line("hiss", 0.6, 0.8, { { 0, 0.6, 0, 1000 }, { 0.15, 1, 0, 800 }, { 0.8, 0, 0, 400 } }),
				line(
					"horn",
					60,
					0.4,
					{ { 0, 0, 5, 800 }, { 0.08, 1, ({ 5, 7, 4 })[take], 1000 }, { 0.8, 0, 0, 400 } }
				),
			},
		}
	end

	Make["cloud.drink"] = function(given, take)
		local count = math.clamp(math.round(given.count or 1), 1, 8)
		local n = 60 + ({ 0, 2, 4, 7, 9, 12, 14, 19 })[count]
		local layers = { -- the fuller the glass, the higher it sings
			line("water", 0.8 + 0.05 * count, 0.7, {
				{ 0, 0.2, 0, 450 + 130 * count },
				{ 0.3, 1, 0, 550 + 170 * count },
				{ 0.75, 0, 0, 650 + 200 * count },
			}),
			line(
				"sine",
				n,
				0.5,
				{ { 0, 0, -3 }, { 0.12, 1, -1 }, { 0.6, 0.7, 1 }, { 0.8, 0, 2 } },
				{ shake = { 7 + count, 0.5 } }
			),
			plop(n, 0.12 + 0.03 * take, 0.6, 8, 0.12),
			plop(n + 4, 0.46, 0.5, 8, 0.1),
		}
		if count == 8 then
			table.insert(layers, bar(84, 0.8, 0.8))
			table.insert(layers, bar(91, 0.88, 0.7))
			table.insert(
				layers,
				line("nose", 72, 0.4, { { 1.15, 0, 0, 700 }, { 1.18, 1, 9, 1800 }, { 1.24, 0, 12, 1200 } })
			) -- hic
		end
		return {
			key = if count == 8 then "cloud.drink/full" else "cloud.drink",
			vary = 0,
			far = 300,
			layers = layers,
		}
	end
	Tries["cloud.drink"] = { { count = 1 }, { count = 5 }, { count = 8 } }

	Make["cloud.wring"] = function(_, take)
		return {
			key = "cloud.wring",
			vary = 0,
			big = true,
			far = 600,
			duck = { 0.45, 1.6 },
			layers = {
				line("reed", 48, 0.7, { -- twisted, tighter and tighter
					{ 0, 0, 0, 500 },
					{ 0.15, 0.7, 2, 900 },
					{ 0.8, 1, ({ 12, 10, 14 })[take], 1700 },
					{ 0.98, 0, 14, 1200 },
				}, { shake = { 16, 0.85 } }),
				line("nose", 60, 0.25, { { 0.2, 0, 0, 900 }, { 0.8, 1, 12, 2000 }, { 0.96, 0, 16, 1600 } }),
				line("water", 0.8, 1, { -- and out it comes
					{ 0.5, 0, 0, 1200 },
					{ 1, 1, 0, 2000 },
					{ 1.7, 0.7, 0, 1400 },
					{ 2.8, 0, 0, 800 },
				}),
				line(
					"horn",
					60,
					0.6,
					{ { 0.95, 0, 0, 500 }, { 1.05, 1, 0, 1600 }, { 2.4, 0, 0, 500 } },
					{ twin = { 7.02, 0.8 } }
				),
				ring(84, 1.05, 0.2, 0.6, { twin = { 4, 0.7 } }),
				deep(1, 0.7, 0.6, 0.8),
			},
		}
	end

	Make["cloud.front"] = function(_, take)
		return {
			key = "cloud.front",
			vary = 0,
			big = true,
			far = 400,
			duck = { 0.5, 1.8 },
			layers = {
				line(
					"wind",
					0.9,
					1,
					{ { 0, 0.1, 0, 500 }, { 1.1, 1, 0, 1700 }, { 1.5, 0.6, 0, 1000 }, { 2.7, 0, 0, 350 } }
				),
				line(
					"hiss",
					1.2,
					0.5,
					{ { 0.4, 0, 0, 1500 }, { 1.1, 1, 0, 3200 }, { 1.9, 0, 0, 1500 } },
					{ shake = { 9, 0.4 } }
				),
				line(
					"horn",
					60,
					0.45,
					{ { 0.1, 0, -2, 400 }, { 1.1, 1, 0, 1500 }, { 2.6, 0, 0, 400 } },
					{ twin = { 7.02, 0.8 } }
				),
				bar(84, 1.1, 0.6),
				bar(84 + ({ 4, 7, 2 })[take], 1.2, 0.6),
				bar(91, 1.3, 0.6),
				ring(96, 1.4, 0.15, 0.4),
			},
		}
	end

	Make["cloud.meet"] = function(_, take)
		return {
			key = "cloud.meet",
			vary = 0.03,
			big = true,
			far = 900,
			duck = { 0.4, 1.8 },
			layers = {
				thump(0, 1.1, 0.6),
				line("hiss", 0.5, 1, { { 0, 1, 0, 1100 }, { 0.5, 0, 0, 400 } }),
				{
					sample = "rumble",
					gain = 1,
					pitch = 0.6 + 0.04 * take,
					delay = 0.12,
					long = 1.9,
					release = 0.8,
					swell = { { 0, 0.2 }, { 0.15, 1 }, { 0.5, 0.5 }, { 0.8, 0.9 }, { 1.9, 0.15 } },
					filter = { "Lowpass12dB", 900 },
				},
				line(
					"reed",
					48,
					0.5,
					{ { 0.1, 0, 5, 700 }, { 0.2, 1, 0, 1100 }, { 1.7, 0, -7, 350 } },
					{ shake = { 13, 0.8 } }
				),
				snap(0.14, 0.8, 0.9, 700),
			},
		}
	end

	Make["cloud.thanks"] = function(given, take)
		local count = math.clamp(math.round(given.count or 1), 1, 12)
		local up = ({ 0, 2, 4, 7, 9, 12, 12, 14, 16, 16, 19, 19 })[count]
		return {
			key = "cloud.thanks",
			vary = 0,
			far = 200,
			layers = {
				thump(0, 0.6, 0.8),
				thump(0.12, 0.45, 0.65),
				line(
					"sine",
					72 + up,
					0.4,
					{ { 0.05, 0, -12 }, { 0.15, 1, -7 }, { 0.6, 0.7, 5 }, { 0.8, 0, 7 } },
					{ vibrato = { 0.4, 7, 0 } }
				),
				notes(
					"sine",
					72 + up,
					0.35,
					`0.7 0.12 {({ 4, 0, 7 })[take]} 0.8 | 0.84 0.4 7 1`,
					{ twin = { 12.03, 0.3 } }
				),
			},
		}
	end
end
