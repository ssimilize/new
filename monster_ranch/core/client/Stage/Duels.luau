--!strict
--[[
	Duels: the twelve powers in the ring. There a power falls together with the hit, so the ones of Wilds.luau would drown: these are
	short (under a second), loud where a phone is loud, need at most eight voices, and each has a gesture nobody can confuse, the same
	as in the picture (systems/ring Magic.luau):

	  bolt       down, in four steps, and it buzzes        updraft    up, two octaves with one breath; set down at 1.38
	  comet      a whistle that falls, whump at 0.21       bubble     one slow round bloop; what is in it hums; pop at 1.14
	  float      no beginning: a chord hangs and trembles  blackhole  backwards, down and in, a gulp at 1.12
	  slam       a drum that runs out flat to both sides   lasso      whirr, crack, and it is pulled in with a boing
	  bloom      a harp opens; at 1.2 snap, it is shut     cloud      a dull pad, and it drips
	  copy       the same two notes twice, two shutters    echo       one note, four waves, each paler and lower

	  ring.power   power, body, slid, at       with the hit. slid: aimed at foil, it runs along the mirror and is off
	  ring.ready   power, at                   it goes with this beat: the beginning of the same gesture, quiet
	  ring.stuff   stuff, body, at             what one is made of shows itself, for each of the nine
	The seconds are those of the pictures (Magic, Spells, Traits). NOBODY HAS HEARD IT YET.
]]

local Phrase = require(script.Parent.Phrase)
local line, notes, bar, ring = Phrase.line, Phrase.notes, Phrase.bar, Phrase.ring
local snap, thump, deep, plop = Phrase.snap, Phrase.thump, Phrase.deep, Phrase.plop

type Draw = (n: number, take: number) -> { any }

-- n: C5 for the small bodies, C4 for the large ones.
local Hits: { [string]: Draw } = {
	bolt = function(n, take)
		return {
			snap(0, 1.4, 1.5, 1200),
			notes(
				"reed",
				n + 12,
				0.9,
				`0 0.06 {17 + take} 1 | 0.06 0.06 12 1 | 0.12 0.06 7 1 | 0.18 0.07 3 1 | 0.25 0.3 0 1`,
				{ shake = { 34, 0.8 }, filter = { "Bandpass", 1900, 0.8 } }
			),
			line(
				"horn",
				n,
				0.6,
				{ { 0.24, 0, 0, 700 }, { 0.28, 1, 0, 1700 }, { 0.7, 0, 0, 600 } },
				{ shake = { 50, 0.6 } }
			),
		}
	end,
	updraft = function(n, take)
		return {
			line("hiss", 1, 0.9, { { 0, 0.3, 0, 300 }, { 0.45, 1, 0, 2400 }, { 0.62, 0, 0, 3200 } }),
			line(
				"sine",
				n,
				0.75,
				{ { 0, 0.4, -12 }, { 0.1, 0.8, -9 }, { 0.5, 1, 10 + take }, { 0.64, 0, 14 } }
			),
			line(
				"horn",
				n,
				0.35,
				{ { 0, 0.3, -12, 500 }, { 0.5, 1, 10 + take, 2200 }, { 0.62, 0, 14, 2200 } }
			),
			bar(n + 12, 0.56, 0.6),
			bar(n + 19, 0.64, 0.5),
			line("sine", n, 0.3, { { 0.95, 0, 12 }, { 1.05, 1, 9 }, { 1.36, 0.6, 0 }, { 1.38, 0, 0 } }), -- and down
			thump(1.38, 0.5, 1),
		}
	end,
	copy = function(n, _)
		local list = {}
		for _, at in { 0.03, 0.34 } do -- exactly the same
			table.insert(list, snap(at, 1.1, 1.8, 1500))
			table.insert(list, bar(n + 12, at, 1))
			table.insert(list, bar(n + 19, at + 0.11, 1))
		end
		table.insert(
			list,
			notes(
				"sine",
				n,
				0.5,
				"0.03 0.1 0 1 | 0.14 0.16 7 1 | 0.34 0.1 0 1 | 0.45 0.2 7 1",
				{ twin = { 12.03, 0.4 } }
			)
		)
		return list
	end,
	comet = function(n, take)
		return {
			line(
				"sine",
				n + 12,
				0.75,
				{ { 0, 0.4, 19 + take }, { 0.16, 1, 9 }, { 0.21, 0.5, 0 }, { 0.23, 0, 0 } }
			),
			deep(0.21, 0.8, 0.75, 0.6),
			line("horn", n - 5, 0.95, { { 0.21, 0, 5, 1800 }, { 0.25, 1, 0, 1500 }, { 0.7, 0, -3, 400 } }),
			line("hiss", 1.1, 0.7, { { 0.02, 0.1, 0, 2600 }, { 0.21, 1, 0, 1300 }, { 0.9, 0, 0, 2200 } }, {
				shake = { 17, 0.5 },
			}),
			thump(0.21, 0.9, 0.7),
		}
	end,
	bubble = function(n, take)
		return {
			line("sine", n, 0.95, { { 0, 0, -14 }, { 0.12, 1, -7 }, { 0.32, 0.9, 1 }, { 0.38, 0, 5 } }),
			plop(n + 12, 0.36, 0.5, 9, 0.1),
			plop(n + 7, 1.14, 0.9, 14, 0.07),
			line("water", 0.8, 0.5, { { 0, 0, 0, 500 }, { 0.15, 1, 0, 1000 }, { 0.42, 0, 0, 700 } }),
			line("horn", n + ({ 4, 2, 7 })[take], 0.35, { -- somebody in there says something
				{ 0.42, 0, 0, 350 },
				{ 0.48, 1, 2, 500 },
				{ 0.62, 0.6, -2, 400 },
				{ 0.72, 1, 1, 500 },
				{ 0.85, 0, 0, 300 },
			}),
		}
	end,
	float = function(n, take)
		local list = {}
		for index, semis in { 0, 7, ({ 14, 11, 16 })[take] } do
			table.insert(
				list,
				line("sine", n + semis, 0.4, {
					{ 0.03 * index, 0, -1 },
					{ 0.2, 1, 0 },
					{ 0.48, 0.9, 0.4 },
					{ 0.55, 0.7, 0 }, -- the balloons let go
					{ 0.68, 0, -9 },
				}, { shake = { 6 + index, 0.5 } })
			)
		end
		table.insert(
			list,
			line(
				"vowel",
				n,
				0.5,
				{ { 0, 0, 0, 600 }, { 0.25, 1, 0, 1800 }, { 0.5, 0.8, 0, 1500 }, { 0.68, 0, -7, 700 } },
				{
					vibrato = { 0.4, 5, 0 },
					twin = { 7.02, 0.7 },
				}
			)
		)
		table.insert(list, plop(n + 24, 0.5, 0.4, 7, 0.05))
		table.insert(list, thump(0.68, 0.8, 0.9))
		return list
	end,
	blackhole = function(n, take)
		return {
			line(
				"hiss",
				0.9,
				0.9,
				{ { 0, 0.05, 0, 3000 }, { 0.7, 0.5, 0, 1200 }, { 1.08, 1, 0, 450 }, { 1.1, 0, 0, 450 } }
			),
			line("sine", n, 0.7, { { 0, 0.3, 12 }, { 0.7, 0.6, 3 }, { 1.08, 1, -12 }, { 1.1, 0, -14 } }, {
				vibrato = { 1.4, 8 + take, 0 },
			}),
			line(
				"reed",
				n - 12,
				0.6,
				{ { 0, 0.3, 7, 1800 }, { 0.8, 0.7, 0, 1100 }, { 1.08, 1, -5, 700 }, { 1.1, 0, -7, 500 } },
				{
					shake = { 22, 0.5 },
				}
			),
			plop(n, 1.12, 0.95, -12, 0.12),
			thump(1.12, 0.7, 0.8),
		}
	end,
	slam = function(n, take)
		local list = { deep(0, 0.9, 0.6, 0.7), thump(0, 1.1, 0.75) }
		for index, semis in { 7, 4, 0, -3, -8 } do
			table.insert(list, bar(n + semis, 0.07 + index * 0.085, 1.15 - 0.12 * index, 0.07))
		end
		table.insert(
			list,
			line(
				"reed",
				n - 12,
				0.6,
				{ { 0, 0, 5, 900 }, { 0.03, 1, 0, 1000 }, { 0.6 + 0.03 * take, 0, -7, 400 } },
				{
					shake = { 12, 0.9 },
				}
			)
		)
		return list
	end,
	lasso = function(n, take)
		return {
			line("hiss", 1.1, 0.9, { { 0, 0.4, 0, 1000 }, { 0.15, 1, 0, 2200 }, { 0.17, 0, 0, 900 } }, {
				shake = { 15 + take, 0.95 },
			}),
			snap(0.17, 1.6, 1.3, 900),
			line(
				"reed",
				n,
				0.7,
				{ { 0.21, 0, -5, 700 }, { 0.25, 1, 0, 1500 }, { 0.46, 0.9, 12, 2000 }, { 0.5, 0, 14, 1500 } }
			),
			line(
				"sine",
				n + 12,
				0.75,
				{ { 0.48, 0, 0 }, { 0.5, 1, 0 }, { 0.91, 0, -3 } },
				{ vibrato = { 5, 13, 0 } }
			),
			thump(0.49, 0.8, 1),
		}
	end,
	cloud = function(n, take)
		return {
			line(
				"horn",
				n - 5,
				0.7,
				{ { 0, 0, 0, 300 }, { 0.12, 1, 0, 800 }, { 0.5, 0.8, -1, 600 }, { 0.95, 0, -2, 300 } },
				{
					twin = { 7.02, 0.7 },
					vibrato = { 0.3, 3, 0 },
				}
			),
			line("hiss", 1.2, 0.5, { { 0.05, 0, 0, 1500 }, { 0.3, 1, 0, 2200 }, { 0.95, 0, 0, 1300 } }),
			plop(n + ({ 19, 16, 21 })[take], 0.16, 0.7, -7, 0.06),
			plop(n + 14, 0.34, 0.6, -7, 0.06),
			plop(n + 17, 0.46, 0.7, -7, 0.06),
			plop(n + 9, 0.68, 0.6, -7, 0.06),
		}
	end,
	bloom = function(n, take)
		local list = {}
		local open = ({ { 0, 4, 7, 12 }, { 0, 7, 9, 16 }, { 4, 7, 12, 19 } })[take]
		for index, semis in open do
			table.insert(list, bar(n + semis, (index - 1) * 0.06, 0.8, 0.12))
		end
		table.insert(
			list,
			line("pipe", n, 0.55, {
				{ 0, 0, -5, 700 },
				{ 0.2, 1, open[4], 1900 },
				{ 0.36, 0.6, open[4], 1500 },
				{ 0.38, 0, 0, 700 },
			})
		)
		table.insert(list, snap(1.2, 1.6, 0.8, 600)) -- shut
		table.insert(list, plop(n + 7, 1.2, 0.9, -12, 0.1))
		return list
	end,
	echo = function(n, take)
		local down = ({ -2, -3, -5 })[take]
		local list = { ring(n + 12, 0, 0.6, 0.12), bar(n + 12, 0, 1) }
		for index, at in { 0, 0.14, 0.28, 0.42 } do -- four waves, each paler and lower
			local loud = 0.9 * 0.68 ^ (index - 1)
			local mouth = 2600 - 520 * index
			table.insert(
				list,
				line("pipe", n + 12 + down * (index - 1), loud, {
					{ at, 0, 0, mouth },
					{ at + 0.02, 1, 0, mouth },
					{ at + (if index == 4 then 0.4 else 0.13), 0, 0, mouth * 0.6 },
				})
			)
		end
		return list
	end,
}

-- The beginning of each gesture, for the beat before.
local Ready: { [string]: Draw } = {
	bolt = function(n)
		return {
			line(
				"reed",
				n + 12,
				0.4,
				"0 0 0 | 0.02 1 0 | 0.07 0 0 | 0.13 0 5 | 0.15 1 5 | 0.2 0 5",
				{ shake = { 40, 0.8 } }
			),
		}
	end,
	updraft = function(n)
		return {
			line("sine", n, 0.5, "0 0 -5 | 0.08 0.8 -3 | 0.26 0 7"),
			line("hiss", 1, 0.3, "0 0 0 400 | 0.2 1 0 1600 | 0.28 0 0 1800"),
		}
	end,
	copy = function(n)
		return { bar(n + 12, 0, 0.7), bar(n + 12, 0.13, 0.7) }
	end,
	comet = function(n)
		return {
			line("hiss", 1.1, 0.5, "0 0 0 900 | 0.18 1 0 1900 | 0.3 0 0 1000", { shake = { 17, 0.6 } }),
			bar(n + 7, 0, 0.5),
		}
	end,
	bubble = function(n)
		return { plop(n, 0, 0.5, 9, 0.12), plop(n + 5, 0.14, 0.4, 9, 0.1) }
	end,
	float = function(n)
		return {
			line(
				"sine",
				n + 7,
				0.4,
				"0 0 0 | 0.15 1 0 | 0.4 0 0.5",
				{ twin = { 7.02, 0.7 }, shake = { 7, 0.5 } }
			),
		}
	end,
	blackhole = function(n)
		return { line("sine", n, 0.5, "0 0.05 7 | 0.24 1 -3 | 0.26 0 -5", { vibrato = { 1.2, 9, 0 } }) }
	end,
	slam = function(n)
		return { thump(0, 0.6, 1), thump(0.14, 0.7, 0.85), bar(n - 5, 0.14, 0.5) }
	end,
	lasso = function(_)
		return {
			line("hiss", 1.1, 0.7, "0 0.3 0 900 | 0.26 1 0 1900 | 0.3 0 0 900", { shake = { 13, 0.95 } }),
		}
	end,
	cloud = function(n)
		return { plop(n + 14, 0, 0.5, -7, 0.06), plop(n + 9, 0.15, 0.5, -7, 0.06) }
	end,
	bloom = function(n)
		return { bar(n, 0, 0.6), bar(n + 4, 0.06, 0.6), bar(n + 7, 0.12, 0.6) }
	end,
	echo = function(n)
		return {
			line("pipe", n + 12, 0.5, "0 0 0 | 0.02 1 0 | 0.1 0 0 | 0.16 0 -2 | 0.18 0.5 -2 | 0.28 0 -2"),
		}
	end,
}

-- What one is made of plays its trick: at most seven voices beside the clash.
local Shows: { [string]: Draw } = {
	ink = function(n, take) -- it is a puddle at 0.12, and stands again from 0.5 on
		return {
			line("water", 0.7, 0.8, { { 0, 0.2, 0, 1300 }, { 0.12, 1, 0, 600 }, { 0.4, 0, 0, 350 } }),
			line("sine", n, 0.7, { { 0, 0.6, 7 }, { 0.12, 1, -7 }, { 0.3, 0, -9 } }),
			line(
				"horn",
				n,
				0.5,
				{ { 0.48, 0, -12, 400 }, { 0.62, 1, -2, 1200 }, { 0.85, 0, ({ 5, 7, 4 })[take], 900 } }
			),
			plop(n + 7, 0.5, 0.7, 12, 0.12),
		}
	end,
	jelly = function(n, take)
		return {
			line(
				"sine",
				n,
				0.9,
				{ { 0, 0, 5 }, { 0.03, 1, 0 }, { 0.5, 0.6, 0 }, { 1.2, 0, 0 } },
				{ vibrato = { 3.5, 3, 0 } }
			),
			line(
				"horn",
				n + ({ 7, 4, 9 })[take],
				0.4,
				{ { 0, 0, 0, 900 }, { 0.05, 1, 0, 1400 }, { 1.1, 0, 0, 500 } },
				{
					vibrato = { 3, 3, 0 },
					shake = { 6, 0.6 },
				}
			),
			plop(n, 0, 0.6, 10, 0.1),
		}
	end,
	clay = function(n, take) -- the rolling pin, and pop, round again
		return {
			thump(0.16, 0.9, 0.8),
			line(
				"reed",
				n - 12,
				0.6,
				{ { 0.16, 0, 0, 500 }, { 0.22, 1, 0, 900 }, { 0.6, 0, 3, 600 } },
				{ shake = { 11 + take, 0.95 } }
			),
			line(
				"hiss",
				0.6,
				0.5,
				{ { 0, 0.3, 0, 500 }, { 0.16, 1, 0, 700 }, { 0.62, 0, 0, 1100 } },
				{ shake = { 11 + take, 0.8 } }
			),
			plop(n + 5, 0.76, 0.95, 14, 0.1),
			bar(n + 12, 0.78, 0.6),
		}
	end,
	plush = function(n, take) -- wool holds it back
		return {
			line(
				"hiss",
				0.5,
				0.8,
				{ { 0, 0.4, 0, 500 }, { 0.12, 1, 0, 1100 }, { 0.5, 0, 0, 600 } },
				{ shake = { 19, 0.5 } }
			),
			line("horn", n, 0.6, {
				{ 0, 0, 0, 500 },
				{ 0.05, 1, 0, 800 },
				{ 0.4, 0.7, ({ 5, 4, 7 })[take], 900 },
				{ 0.6, 0, 0, 400 },
			}),
			plop(n + 12, 0.42, 0.4, -7, 0.08),
		}
	end,
	foil = function(n, take) -- a mirror
		return {
			ring(n + 24, 0.05, 0.5, 0.3, { twin = { 7.02, 0.5 } }),
			ring(n + 31, 0.09 + 0.02 * take, 0.25, 0.25),
			bar(n + 24, 0.05, 0.8),
			line("hiss", 1.7, 0.4, { { 0, 0.5, 0, 3200 }, { 0.3, 0, 0, 2400 } }, { shake = { 31, 0.8 } }),
		}
	end,
	paint = function(n, take)
		local list = {}
		for index, at in { 0.02, 0.08, 0.14 } do
			table.insert(
				list,
				plop(n + ({ { 0, 7, 4 }, { 4, 0, 9 }, { 7, 4, 0 } })[take][index], at, 0.9, -9, 0.07)
			)
		end
		table.insert(
			list,
			line("water", 1.1, 0.8, { { 0.02, 1, 0, 1500 }, { 0.16, 0.8, 0, 900 }, { 0.5, 0, 0, 500 } })
		)
		return list
	end,
	film = function(n, take) -- the projector runs
		return {
			line(
				"hiss",
				1,
				0.7,
				{ { 0, 0.3, 0, 1800 }, { 0.1, 1, 0, 2200 }, { 0.7, 0, 0, 1500 } },
				{ shake = { 22 + take, 1 } }
			),
			line(
				"reed",
				n - 12,
				0.4,
				{ { 0, 0, 0, 700 }, { 0.1, 1, 0, 1100 }, { 0.7, 0, -5, 600 } },
				{ shake = { 22 + take, 0.9 } }
			),
			bar(n + 12, 0, 0.6, 0.03),
			bar(n + 12, 0.72, 0.6, 0.03),
		}
	end,
	fluff = function(n, take)
		return {
			line("hiss", 0.8, 1, { { 0, 0, 0, 500 }, { 0.1, 1, 0, 1400 }, { 0.7, 0, 0, 700 } }),
			line(
				"pipe",
				n,
				0.5,
				{ { 0.06, 0, -3, 600 }, { 0.14, 1, ({ 4, 7, 5 })[take], 1100 }, { 0.6, 0, 0, 600 } }
			),
		}
	end,
	moon = function(n, take)
		return {
			ring(n + 12, 0, 0.5, 0.4, { twin = { 7.02, 0.6 } }),
			ring(n + 19, 0.2, 0.35, 0.4),
			line(
				"sine",
				n + 12,
				0.5,
				{ { 0.1, 0, 12 }, { 0.25, 1, 9 }, { 1.05, 0, ({ -5, -3, -7 })[take] } },
				{ -- a slow star
					vibrato = { 0.3, 4, 0 },
				}
			),
			bar(n + 12, 0, 0.5),
		}
	end,
}

return function(Make: { [string]: any }, Tries: { [string]: { any } })
	Make["ring.power"] = function(given, take)
		local id = if Hits[given.power or ""] then given.power else "bolt"
		local n = if (given.body or 1) >= 2 then 60 else 72
		local layers = Hits[id](n, take)
		if given.slid then -- off, over everybody's heads
			layers = {
				ring(n + 24, 0.1, 0.5, 0.2, { twin = { 7.02, 0.5 } }),
				line(
					"sine",
					n + 12,
					0.7,
					{ { 0.1, 1, 0 }, { 0.2, 0.8, 5 }, { 0.6, 0, 19 } },
					{ vibrato = { 0.6, 14, 0 } }
				),
				snap(0.1, 1, 1.8, 1800),
				layers[1],
			}
		end
		return {
			key = if given.slid then "ring.power/slid" else "ring.power/" .. id,
			vary = 0,
			big = true,
			far = 200,
			duck = { 0.3, 0.9 },
			layers = layers,
		}
	end
	Tries["ring.power"] = {}
	Make["ring.ready"] = function(given, take)
		local id = if Ready[given.power or ""] then given.power else "bolt"
		return { key = "ring.ready/" .. id, vary = 0.02, far = 120, layers = Ready[id](72, take) }
	end
	Tries["ring.ready"] = {}
	Make["ring.stuff"] = function(given, take)
		local id = if Shows[given.stuff or ""] then given.stuff else "jelly"
		local n = if (given.body or 1) >= 2 then 60 else 72
		return {
			key = "ring.stuff/" .. id,
			stuff = "none",
			vary = 0,
			big = true,
			far = 160,
			layers = Shows[id](n, take),
		}
	end
	Tries["ring.stuff"] = {}
	for _, id in { "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" } do
		table.insert(Tries["ring.stuff"], { stuff = id, body = 1 })
	end
	for id in Hits do
		table.insert(Tries["ring.power"], { power = id, body = 1 })
		table.insert(Tries["ring.ready"], { power = id })
	end
	local function order(a, b)
		return a.power < b.power
	end
	table.sort(Tries["ring.power"], order)
	table.sort(Tries["ring.ready"], order)
	table.insert(Tries["ring.power"], { power = "bolt", body = 1, slid = true })
end
