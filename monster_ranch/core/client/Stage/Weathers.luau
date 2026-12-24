--!strict
--[[
	Weathers: a weather is a law (design/wild/NUMBERS.md 21.2), and one bar says which one it is before anybody looks up. Two seconds
	each, in the key of the song, and each says what it does: NOBODY HAS HEARD THEM YET.

	  law.golden   a warm chord opens, and three fat crumbs fall           law.shadow   the light goes down three steps, somebody hoots
	  law.aurora   nothing has a beginning, and it bounces far too slowly  law.thunder  a roll, and one blow larger than you thought
	  law.comet    a whistle from the top of the sky, and two lights more  law.candy    skipping, three pops and a kiss
	  law.frost    glass, and somebody slides                              law.ember    crackling, and warm air that lifts
	  law.rainbow  seven notes up, all of them wet                         law.prism    each note has a glass one beside it

	To everybody whom the front has just passed, without `at`. The noise of the weather itself is not here (systems/land Sky).
]]

local Phrase = require(script.Parent.Phrase)
local line, notes, bar, ring = Phrase.line, Phrase.notes, Phrase.bar, Phrase.ring
local snap, thump, deep, plop = Phrase.snap, Phrase.thump, Phrase.deep, Phrase.plop

local Laws: { [string]: (number) -> { any } } = {
	golden = function(take)
		return {
			line(
				"horn",
				60,
				0.5,
				{ { 0, 0, 0, 400 }, { 0.3, 1, 0, 1700 }, { 2, 0, 0, 450 } },
				{ twin = { 7.02, 0.8 } }
			),
			line("horn", 64, 0.4, { { 0.15, 0, 0, 400 }, { 0.5, 1, 0, 1700 }, { 2, 0, 0, 450 } }),
			line("horn", 72, 0.3, { { 0.3, 0, 0, 400 }, { 0.7, 1, 0, 1900 }, { 1.9, 0, 0, 450 } }),
			plop(67, 0.8, 0.8, 7, 0.12),
			plop(64 + ({ 0, 3, 8 })[take], 1.05, 0.8, 7, 0.12),
			plop(72, 1.3, 0.9, 7, 0.14),
			bar(84, 0.88, 0.5),
			bar(88, 1.13, 0.5),
			bar(91, 1.38, 0.6),
		}
	end,
	shadow = function(take)
		return {
			notes(
				"sine",
				72,
				0.5,
				"0 0.35 7 0.9 1 | 0.35 0.35 3 0.9 1 | 0.7 0.9 0 1 1",
				{ vibrato = { 0.3, 4, 0.1 } }
			),
			line(
				"horn",
				60,
				0.45,
				{ { 0, 0.4, 7, 1500 }, { 0.35, 0.8, 3, 1000 }, { 0.75, 1, 0, 600 }, { 1.9, 0, 0, 300 } },
				{
					twin = { 3, 0.6 },
				}
			),
			line("pipe", 60, 0.55, { -- hoo, hoo-hoo
				{ 0.95, 0, 6, 800 },
				{ 1.02, 1, 7, 900 },
				{ 1.25, 0, 6, 700 },
				{ 1.42, 0, 7, 800 },
				{ 1.47, 0.8, 7, 900 },
				{ 1.55, 0, 7, 700 },
				{ 1.6, 0, 7, 800 },
				{ 1.67, 1, 7, 900 },
				{ 2.1, 0, 5, 600 },
			}),
			line("hiss", 0.6, 0.4, { { 0, 0.5, 0, 2200 }, { 0.8, 0.4, 0, 500 }, { 1.4, 0, 0, 300 } }),
			ring(91 + ({ 0, 3, 5 })[take], 1.25, 0.12, 0.4), -- the first star
		}
	end,
	aurora = function(take)
		return {
			line(
				"sine",
				72,
				0.35,
				{ { 0, 0, -2 }, { 0.7, 1, 0 }, { 1.5, 0.8, 7 }, { 2.3, 0, 12 } },
				{ twin = { 7.02, 0.8 }, shake = { 3, 0.4 } }
			),
			line("vowel", 60, 0.4, { { 0, 0, 0, 600 }, { 0.9, 1, 0, 1900 }, { 2.3, 0, 0, 700 } }, {
				vibrato = { 0.4, 3, 0 },
				twin = { ({ 14, 11, 9 })[take], 0.6 },
			}),
			line("horn", 60, 0.45, { -- up, and up, and it takes for ever to come down
				{ 0.1, 0, 0, 500 },
				{ 0.16, 1, 0, 1000 },
				{ 0.5, 0.5, 12, 1300 },
				{ 0.95, 0.4, 0, 700 },
				{ 1, 1, 0, 1000 },
				{ 1.5, 0.5, 14, 1300 },
				{ 2.2, 0, 2, 500 },
			}),
			ring(96, 0.5, 0.12, 0.5),
			ring(98, 1.5, 0.12, 0.6),
		}
	end,
	thunder = function(take)
		return {
			{
				sample = "rumble",
				gain = 0.8,
				pitch = 0.75 + 0.05 * take,
				long = 1.8,
				release = 0.6,
				swell = { { 0, 0.15 }, { 0.8, 0.9 }, { 0.95, 0.3 }, { 1, 1 }, { 1.8, 0.2 } },
				filter = { "Lowpass12dB", 1200 },
			},
			line(
				"hiss",
				0.6,
				0.7,
				{ { 0, 0.1, 0, 400 }, { 0.92, 1, 0, 1500 }, { 0.96, 0, 0, 900 } },
				{ shake = { 14, 0.9 } }
			),
			line(
				"reed",
				48,
				0.6,
				{ { 0, 0.2, 0, 500 }, { 0.92, 1, 5, 1400 }, { 0.96, 0, 5, 900 } },
				{ shake = { 14, 0.9 } }
			),
			snap(1, 1.2, 1, 800),
			thump(1, 1.2, 0.65),
			deep(1, 0.7, 0.6, 0.8),
			line(
				"reed",
				60,
				0.6,
				{ { 1, 0, -5, 900 }, { 1.05, 1, 0, 2000 }, { 1.9, 0, 0, 500 } },
				{ twin = { 7.02, 0.8 } }
			), -- larger
		}
	end,
	comet = function(take)
		return {
			line(
				"sine",
				72,
				0.5,
				{ { 0, 0, 24 }, { 0.15, 0.7, 23 }, { 0.8, 1, 7 }, { 0.95, 0, 0 } },
				{ vibrato = { 0.4, 9, 0 } }
			),
			line("hiss", 1.5, 0.4, { { 0, 0.1, 0, 4000 }, { 0.8, 1, 0, 1800 }, { 1.1, 0, 0, 900 } }),
			bar(76, 1, 0.9),
			ring(88, 1, 0.3, 0.35),
			bar(79 + ({ 0, 5, 0 })[take], 1.25, 0.9),
			ring(91 + ({ 0, 5, 0 })[take], 1.25, 0.3, 0.45),
			line(
				"horn",
				60,
				0.45,
				{ { 0.98, 0, 0, 500 }, { 1.05, 1, 0, 1600 }, { 2.1, 0, 0, 500 } },
				{ twin = { 4, 0.8 } }
			),
		}
	end,
	candy = function(take)
		local tune = ({
			"0 0.09 0 1 | 0.25 0.09 4 1 | 0.375 0.09 7 1 | 0.5 0.09 4 1 | 0.75 0.09 9 1 | 0.875 0.09 7 1 | 1 0.12 12 1",
			"0 0.09 7 1 | 0.25 0.09 4 1 | 0.375 0.09 0 1 | 0.5 0.09 4 1 | 0.75 0.09 7 1 | 0.875 0.09 9 1 | 1 0.12 12 1",
			"0 0.09 0 1 | 0.25 0.09 7 1 | 0.375 0.09 4 1 | 0.5 0.09 9 1 | 0.75 0.09 7 1 | 0.875 0.09 4 1 | 1 0.12 12 1",
		})[take]
		return {
			notes("sine", 72, 0.6, tune),
			notes("nose", 72, 0.18, tune),
			plop(72, 1.12, 0.7, 12, 0.07),
			plop(76, 1.24, 0.7, 12, 0.07),
			plop(79, 1.36, 0.8, 12, 0.07),
			snap(1.62, 0.5, 2, 1800), -- mwah
			line(
				"nose",
				79,
				0.35,
				{ { 1.56, 0, 0, 1300 }, { 1.61, 1, 2, 900 }, { 1.68, 0.8, 9, 2200 }, { 1.76, 0, 12, 1500 } }
			),
			line(
				"horn",
				60,
				0.3,
				{ { 1, 0, 0, 500 }, { 1.1, 1, 0, 1200 }, { 2, 0, 0, 500 } },
				{ twin = { 7.02, 0.7 } }
			),
		}
	end,
	frost = function(take)
		return {
			ring(84, 0, 0.35, 0.3, { twin = { 7.02, 0.6 } }),
			ring(91, 0.18, 0.3, 0.3),
			ring(86 + ({ 0, 2, 5 })[take], 0.36, 0.3, 0.45),
			snap(0.5, 0.6, 2.6, 2200),
			snap(0.58, 0.5, 2.1, 2000),
			snap(0.72, 0.6, 2.8, 2300),
			line(
				"sine",
				72,
				0.5,
				{ { 0.95, 0, 14 }, { 1.05, 1, 12 }, { 1.7, 0.7, 0 }, { 1.85, 0, 2 } },
				{ vibrato = { 0.3, 11, 0 } }
			),
			line("hiss", 1.6, 0.6, { { 0.95, 0, 0, 3600 }, { 1.2, 1, 0, 2800 }, { 1.85, 0, 0, 1700 } }),
			thump(1.86, 0.5, 1.5),
			line("pipe", 60, 0.3, { { 0, 0, 0, 700 }, { 0.3, 1, 0, 1100 }, { 1.9, 0, 0, 500 } }),
		}
	end,
	ember = function(take)
		local list = {
			line(
				"horn",
				60,
				0.5,
				{ { 0, 0, -5, 400 }, { 0.5, 0.8, -5, 1000 }, { 1.4, 1, 7, 1600 }, { 2.1, 0, 12, 700 } },
				{ twin = { 7.02, 0.7 } }
			),
			line(
				"hiss",
				0.8,
				0.6,
				{ { 0, 0, 0, 500 }, { 0.6, 0.5, 0, 700 }, { 1.4, 1, 0, 2100 }, { 2.1, 0, 0, 1400 } }
			),
			bar(79 + ({ 0, 5, 3 })[take], 1.5, 0.5),
		}
		for index, at in { 0.02, 0.13, 0.19, 0.41, 0.52, 0.8 } do
			table.insert(list, snap(at, 0.55 + 0.15 * (index % 2), 1.5 + 0.25 * (index % 3), 1300))
		end
		return list
	end,
	rainbow = function(take)
		local list = {
			line("water", 1, 0.6, { { 0, 0, 0, 700 }, { 0.9, 1, 0, 1900 }, { 2, 0, 0, 900 } }),
			line(
				"horn",
				60,
				0.35,
				{ { 0.7, 0, 0, 500 }, { 0.95, 1, 0, 1500 }, { 2, 0, 0, 500 } },
				{ twin = { 4, 0.8 } }
			),
		}
		for index, semis in { 0, 2, 4, 7, 9, 12, ({ 16, 14, 19 })[take] } do
			table.insert(list, plop(72 + semis, 0.13 * (index - 1), 0.65, 3, 0.11))
		end
		return list
	end,
	prism = function(take)
		local list = {
			line(
				"vowel",
				60,
				0.25,
				{ { 0, 0, 0, 700 }, { 0.6, 1, 0, 1700 }, { 2, 0, 0, 600 } },
				{ twin = { 7.02, 0.7 } }
			),
		}
		for index, semis in { 0, 4, ({ 7, 9, 12 })[take] } do
			local at = 0.5 * (index - 1)
			table.insert(list, bar(72 + semis, at, 0.9))
			table.insert(list, ring(84 + semis, at + 0.2, 0.35, 0.3, { twin = { 0.2, 0.9 } })) -- the same, of glass
		end
		return list
	end,
}

return function(Make: { [string]: any })
	for id, make in Laws do
		Make["law." .. id] = function(_, take)
			return {
				key = "law." .. id,
				vary = 0,
				big = true,
				far = 400,
				duck = { 0.35, 1.9 },
				layers = make(take),
			}
		end
	end
end
