--!strict
--[[
	Days: the small things that happen every day. NOBODY HAS HEARD THEM YET.

	  crumb       stuff, body, at      a crumb of a stuff flies into the bag: tiny, five a minute, sometimes three at once
	  hop.off     body, at             she gets down (HERO.md 7): out of the grass beside a kitten; a leg over a horse; down over ear and
	                                   shoulder of a house; over the brow of a hill, three steps and hup (she is in the air at 0.55 s)
	  hop.open    kind, at             what she wears on her back opens in the jump: wings, cape, umbrella, leaf (or nothing: the leaf)
	  hop.flap    at                   one beat of the wings on the way down        hop.down   at      she lands and runs on
	  hop.on      body, at             she runs, leaps up, it ducks and is glad (she sits at 0.45 s)
	  hop.catch   body, at             it comes at a gallop and picks her up
	  morning     at                   she wakes up at home: a blanket, a small stretch, and the sun is there (2.6 s)
	  morning.tells  count 1..4, at    what has happened overnight says so, one after the other
	  learnt      count 2..4           the trick of a stuff is told: one tone for each picture of the strip, then aha
	  learnt.again                     the strip stands over a head that one knows
	  cap.up      at                   sunrise: a nightcap flies up and hangs there like a kite; a yawn that becomes a whistle. From afar
	                                   softer and later, so give `at` to everybody
	  cap.wake    body, at             whoever lay under it wakes
	  dizzy       body, at             it cannot hold this size any longer: it wobbles, and hic. The sinking itself is `size`
	  stitch      count 1..40, at      one stitch at the hem of the folded land; ten in a row climb
	  egg.knock   count 1..3, at       somebody in there knocks: once, twice, and at last impatiently
	  chain.bow  chain.flags  chain.paw    the first link gets its bow; the flags over the gate; the paw that catches the greatest row
]]

local Phrase = require(script.Parent.Phrase)
local line, notes, bar, ring = Phrase.line, Phrase.notes, Phrase.bar, Phrase.ring
local snap, thump, deep, plop = Phrase.snap, Phrase.thump, Phrase.deep, Phrase.plop

local function body(given: any): number
	return math.clamp(math.round(tonumber(given.body) or 1), 0, 3)
end

local function feet(list: string, gain: number, pitch: number): { any }
	local out = {}
	for index, at in string.split(list, " ") do
		out[index] = thump(tonumber(at) or 0, gain, pitch + 0.12 * (index % 2))
	end
	return out
end

local function with(list: { any }, more: { any }): { any }
	for _, layer in more do
		table.insert(list, layer)
	end
	return list
end

-- n climbs a little with each take, so three at once are a chord.
local Crumbs: { [string]: (number) -> { any } } = {
	ink = function(n)
		return { plop(n, 0, 0.7, 12, 0.05) }
	end,
	jelly = function(n)
		return {
			line("sine", n, 0.6, { { 0, 0, 4 }, { 0.015, 1, 0 }, { 0.2, 0, 0 } }, { vibrato = { 2, 15, 0 } }),
		}
	end,
	clay = function(n)
		return { bar(n - 12, 0, 0.7, 0.03), thump(0, 0.25, 1.9) }
	end,
	plush = function(n)
		return {
			line("hiss", 0.8, 0.5, { { 0, 0.5, 0, 900 }, { 0.09, 0, 0, 500 } }),
			line("nose", n, 0.12, { { 0.01, 0, -3 }, { 0.04, 1, 2 }, { 0.09, 0, 0 } }),
		}
	end,
	foil = function(n)
		return { ring(n + 5, 0, 0.3, 0.07, { twin = { 5.3, 0.5 } }) }
	end,
	paint = function(n)
		return { plop(n, 0, 0.6, -10, 0.07) }
	end,
	film = function(n)
		return { bar(n, 0, 0.6, 0.02), bar(n + 5, 0.05, 0.5, 0.02) }
	end,
	fluff = function(n)
		return {
			line("pipe", n - 12, 0.25, { { 0, 0, -2, 1200 }, { 0.05, 1, 0, 1500 }, { 0.16, 0, 1, 900 } }),
		}
	end,
	moon = function(n)
		return { ring(n, 0, 0.35, 0.16, { twin = { 12.04, 0.4 } }) }
	end,
}

local Off: { (number) -> { any } } = {
	function(take) -- she stands up out of the grass
		return {
			line(
				"hiss",
				1.3,
				0.7,
				{ { 0, 0.2, 0, 1400 }, { 0.12, 1, 0, 2600 }, { 0.34, 0, 0, 1500 } },
				{ shake = { 17, 0.7 } }
			),
			plop(72 + 2 * take, 0.16, 0.6, 9, 0.1),
			thump(0.3, 0.35, 1.7),
		}
	end,
	function(take) -- a leg over
		return {
			line("hiss", 0.9, 0.6, { { 0, 0, 0, 700 }, { 0.14, 1, 0, 1600 }, { 0.28, 0, 0, 900 } }),
			line("sine", 72, 0.35, { { 0.05, 0, 3 + take }, { 0.1, 1, 5 }, { 0.28, 0, -7 } }),
			thump(0.3, 0.6, 1.45),
			thump(0.38, 0.4, 1.6),
		}
	end,
	function(take) -- down over ear and shoulder, two bumps on the way
		return {
			line("sine", 72, 0.5, {
				{ 0, 0, 12 },
				{ 0.06, 1, 12 + take },
				{ 0.26, 0.8, 7 },
				{ 0.32, 1, 9 },
				{ 0.55, 0.8, 2 },
				{ 0.72, 0, -5 },
			}, { vibrato = { 0.5, 9, 0 } }),
			line("hiss", 0.9, 0.6, { { 0, 0.4, 0, 1100 }, { 0.3, 1, 0, 1500 }, { 0.72, 0, 0, 700 } }),
			plop(67, 0.28, 0.4, 7, 0.06),
			thump(0.74, 0.7, 1.35),
			thump(0.84, 0.45, 1.5),
		}
	end,
	function(take) -- three steps over the brow, and hup
		return with(feet("0 0.17 0.33 0.49", 0.6, 1.4), {
			line("nose", 72, 0.3, { { 0.5, 0, 0, 900 }, { 0.56, 1, 5 + take, 2000 }, { 0.78, 0, 12, 1500 } }),
			line("hiss", 0.9, 0.9, { { 0.5, 0, 0, 600 }, { 0.8, 1, 0, 1900 }, { 1.4, 0, 0, 900 } }),
			line(
				"horn",
				60,
				0.5,
				{ { 0.52, 0, 0, 500 }, { 0.7, 1, 7, 1500 }, { 1.4, 0, 12, 600 } },
				{ twin = { 7.02, 0.7 } }
			),
		})
	end,
}

local Opens: { [string]: (number) -> { any } } = {
	wings = function(take) -- two sheets of silk, and light under them
		return {
			line("hiss", 0.8, 1, { { 0, 0.2, 0, 500 }, { 0.09, 1, 0, 1900 }, { 0.4, 0, 0, 800 } }),
			thump(0.09, 0.7, 0.9),
			line(
				"horn",
				60,
				0.5,
				{ { 0.05, 0, 0, 500 }, { 0.16, 1, 0, 1600 }, { 1.1, 0, 0, 500 } },
				{ twin = { 7.02, 0.8 } }
			),
			bar(84, 0.12, 0.6),
			bar(84 + ({ 4, 7, 2 })[take], 0.2, 0.6),
			bar(91, 0.28, 0.6),
		}
	end,
	cape = function(take)
		return {
			line(
				"hiss",
				0.6,
				1,
				{ { 0, 0.3, 0, 500 }, { 0.08, 1, 0, 1400 }, { 0.9, 0, 0, 700 } },
				{ shake = { 11 + take, 0.7 } }
			),
			snap(0.08, 0.7, 0.8, 700),
			line(
				"horn",
				60,
				0.45,
				{ { 0.05, 0, 0, 500 }, { 0.16, 1, 0, 1300 }, { 1, 0, 0, 500 } },
				{ twin = { 7.02, 0.7 } }
			),
		}
	end,
	umbrella = function(take) -- fopp
		return {
			snap(0, 0.6, 1.5, 1100),
			plop(60, 0.04, 1, 12, 0.09),
			line("hiss", 0.7, 0.8, { { 0.04, 1, 0, 1300 }, { 0.35, 0, 0, 700 } }),
			line(
				"sine",
				72,
				0.4,
				{ { 0.12, 0, 7 }, { 0.2, 1, 7 + take }, { 1, 0, 0 } },
				{ vibrato = { 0.5, 4, 0 } }
			),
		}
	end,
	leaf = function(take)
		return {
			line(
				"hiss",
				1.4,
				0.7,
				{ { 0, 0.3, 0, 2000 }, { 0.06, 1, 0, 3000 }, { 0.8, 0, 0, 1500 } },
				{ shake = { 23, 0.8 } }
			),
			line(
				"pipe",
				72,
				0.45,
				{ { 0.03, 0, -5, 800 }, { 0.14, 1, take, 1600 }, { 0.9, 0, 0, 700 } },
				{ vibrato = { 0.5, 5, 0 } }
			),
		}
	end,
}

return function(Make: { [string]: any }, Tries: { [string]: { any } })
	Make.crumb = function(given, take)
		local id = if Crumbs[given.stuff or ""] then given.stuff else "clay"
		return {
			key = "crumb",
			stuff = id,
			vary = 0,
			far = 20,
			layers = Crumbs[id](84 + ({ 0, 4, 7 })[take]),
		}
	end
	Tries.crumb = {}
	for _, id in { "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" } do
		table.insert(Tries.crumb, { stuff = id })
	end

	Make["hop.off"] = function(given, take)
		local b = body(given)
		return {
			key = "hop.off/" .. b,
			vary = 0.02,
			far = ({ 25, 40, 70, 200 })[b + 1],
			layers = Off[b + 1](take),
		}
	end
	Make["hop.on"] = function(given, take)
		local b = body(given)
		local layers = with(feet("0 0.1 0.2", 0.4, 1.5), {
			line("sine", 72, 0.4, { { 0.2, 0, -5 }, { 0.25, 1, 0 }, { 0.42, 0, 9 + take } }),
			line("hiss", 0.9, 0.5, { { 0.2, 0, 0, 900 }, { 0.32, 1, 0, 1800 }, { 0.46, 0, 0, 900 } }),
			thump(0.45, 0.7, 1.2 - 0.15 * b), -- it ducks, and up again
			line("horn", 60, 0.4, {
				{ 0.45, 0, 0, 400 },
				{ 0.5, 0.8, -3, 800 },
				{ 0.72 + 0.08 * b, 1, ({ 4, 5, 7 })[take], 1200 },
				{ 0.95 + 0.12 * b, 0, 0, 500 },
			}),
		})
		if b >= 2 then
			table.insert(layers, deep(0.45, 0.35, 0.75, 0.5))
		end
		return { key = "hop.on/" .. b, vary = 0.02, far = 40 + 40 * b, layers = layers }
	end
	Tries["hop.off"] = { { body = 0 }, { body = 1 }, { body = 2 }, { body = 3 } }
	Tries["hop.on"] = Tries["hop.off"]

	Make["hop.catch"] = function(given, take)
		local b = body(given)
		return {
			key = "hop.catch",
			vary = 0.02,
			big = true,
			far = 80,
			layers = with(feet("0 0.09 0.24 0.33 0.48", 0.7, 1.1 - 0.12 * b), {
				line("hiss", 0.8, 0.8, { { 0.1, 0, 0, 600 }, { 0.48, 1, 0, 2000 }, { 0.85, 0, 0, 900 } }),
				line(
					"sine",
					72,
					0.45,
					{ { 0.46, 0, 0 }, { 0.52, 1, 4 }, { 0.8, 0, 12 + take } },
					{ vibrato = { 0.4, 9, 0 } }
				),
				bar(79, 0.55, 0.6),
				bar(84, 0.63, 0.6),
			}),
		}
	end

	Make["hop.open"] = function(given, take)
		local id = if Opens[given.kind or ""] then given.kind else "leaf"
		return {
			key = "hop.open/" .. id,
			vary = 0,
			big = true,
			far = 200,
			duck = { 0.6, 0.8 },
			layers = Opens[id](take),
		}
	end
	Tries["hop.open"] = { { kind = "wings" }, { kind = "cape" }, { kind = "umbrella" }, { kind = "leaf" } }

	Make["hop.flap"] = function(_, take)
		return {
			key = "hop.flap",
			vary = 0.04,
			far = 90,
			layers = {
				line(
					"hiss",
					0.7 + 0.05 * take,
					0.8,
					{ { 0, 0.1, 0, 500 }, { 0.08, 1, 0, 1300 }, { 0.3, 0, 0, 600 } }
				),
				line("horn", 60, 0.2, { { 0, 0, -4, 500 }, { 0.08, 1, 0, 900 }, { 0.28, 0, 2, 500 } }),
			},
		}
	end
	Make["hop.down"] = function(_, take)
		return {
			key = "hop.down",
			vary = 0.02,
			far = 60,
			layers = with(feet("0 0.13 0.25 0.36", 0.6, 1.3 + 0.03 * take), {
				line("hiss", 1, 0.5, { { 0, 1, 0, 1500 }, { 0.3, 0, 0, 700 } }),
				plop(72 + ({ 0, 4, 2 })[take], 0.02, 0.4, 7, 0.08),
			}),
		}
	end

	Make.morning = function(_, take)
		return {
			key = "morning",
			vary = 0,
			big = true,
			far = 120,
			layers = {
				line(
					"hiss",
					0.6,
					0.35,
					{ { 0, 0, 0, 500 }, { 0.2, 1, 0, 1000 }, { 0.6, 0, 0, 500 } },
					{ shake = { 7, 0.6 } }
				),
				line("nose", 67, 0.2, { -- a small stretch
					{ 0.3, 0, -3, 500 },
					{ 0.6, 1, 3, 1200 },
					{ 0.85, 0.8, 7, 1400 },
					{ 1.15, 0, -2, 500 },
				}),
				line(
					"horn",
					60,
					0.4,
					{ { 0.7, 0, 0, 350 }, { 1.4, 1, 0, 1500 }, { 2.6, 0, 0, 400 } },
					{ twin = { 7.02, 0.8 } }
				),
				line("horn", 64, 0.3, { { 1, 0, 0, 350 }, { 1.6, 1, 0, 1500 }, { 2.5, 0, 0, 400 } }),
				notes( -- somebody is up already
					"sine",
					84,
					0.3,
					({
						"1.1 0.12 7 1 -3 | 1.26 0.12 4 1 -3 | 1.42 0.3 12 1 -4",
						"1.1 0.12 4 1 -3 | 1.26 0.12 7 1 -3 | 1.42 0.3 9 1 -4",
						"1.1 0.12 12 1 -3 | 1.26 0.12 7 1 -3 | 1.42 0.3 16 1 -4",
					})[take]
				),
				bar(72, 1.4, 0.5),
				bar(79, 1.55, 0.5),
				bar(84, 1.7, 0.5),
			},
		}
	end

	Make["morning.tells"] = function(given, take)
		local up = ({ 0, 4, 7, 12 })[math.clamp(math.round(given.count or 1), 1, 4)]
		return {
			key = "morning.tells",
			vary = 0,
			far = 150,
			layers = {
				plop(72 + up, 0, 0.5, 7, 0.08),
				bar(72 + up, 0.08, 0.7),
				ring(84 + up, 0.09, 0.15, 0.2 + 0.03 * take),
				line(
					"horn",
					60 + up,
					0.25,
					{ { 0.06, 0, 0, 500 }, { 0.12, 1, 0, 1300 }, { 0.6, 0, 0, 500 } }
				),
			},
		}
	end

	Make.learnt = function(given, take)
		local count = math.clamp(math.round(given.count or 3), 2, 4)
		local layers = {}
		for index = 1, count do -- a question for each picture
			table.insert(layers, plop(67 + ({ 0, 2, 5, 4 })[index], (index - 1) * 0.17, 0.6, 5, 0.1))
			table.insert(layers, bar(67 + ({ 0, 2, 5, 4 })[index], (index - 1) * 0.17, 0.5, 0.06))
		end
		local at = count * 0.17 + 0.08
		table.insert(
			layers,
			line(
				"horn",
				60,
				0.45,
				{ { at, 0, 0, 500 }, { at + 0.05, 1, 0, 1700 }, { at + 0.9, 0, 0, 500 } },
				{ twin = { 4, 0.8 } }
			)
		)
		table.insert(layers, bar(84, at, 0.8))
		table.insert(layers, ring(91, at + 0.07, 0.25, 0.3 + 0.03 * take))
		return { key = "learnt", vary = 0, big = true, far = 60, layers = layers }
	end
	Tries.learnt = { { count = 2 }, { count = 4 } }
	Make["learnt.again"] = function(_, take)
		return {
			key = "learnt.again",
			vary = 0,
			far = 60,
			layers = { plop(72, 0, 0.5, 5, 0.07), plop(76 + ({ 0, 3, 1 })[take], 0.1, 0.5, 5, 0.07) },
		}
	end

	Make["cap.up"] = function(given, take)
		local studs = math.clamp(tonumber(given.studs) or 0, 0, 3000)
		local away = if studs >= 1300 then 2 elseif studs >= 350 then 1 else 0 -- near, across the land, at its rim
		local wait = 0.04 * away
		local loud = 1 - 0.25 * away
		local layers = {
			line("vowel", 60, 0.5 * loud, { -- the yawn
				{ wait, 0, 0, 400 },
				{ wait + 0.35, 1, 5, 1300 - 250 * away },
				{ wait + 0.8, 0.7, 2, 900 },
				{ wait + 1.05, 0, 7, 600 },
			}),
			line("sine", 72, 0.4 * loud, { -- and the whistle it becomes
				{ wait + 0.75, 0, -5 },
				{ wait + 1, 0.8, 0 },
				{ wait + 1.6, 1, 12 },
				{ wait + 2.2, 0.7, ({ 7, 9, 4 })[take] },
				{ wait + 3, 0, ({ 7, 9, 4 })[take] },
			}, { vibrato = { 0.5, 5, 0.3 } }),
			line(
				"horn",
				60,
				0.22,
				{ { wait + 1.2, 0, 0, 350 }, { wait + 1.9, 1, 0, 1100 }, { wait + 3.2, 0, 0, 350 } },
				{
					twin = { 7.02, 0.8 },
				}
			),
		}
		if away == 0 then
			table.insert(
				layers,
				line("hiss", 0.9, 0.5, { { 0.6, 0, 0, 700 }, { 1.2, 1, 0, 1900 }, { 1.9, 0, 0, 1000 } })
			)
			table.insert(layers, bar(84, 1.65, 0.4)) -- its bobble
		end
		return { key = "cap.up/" .. away, vary = 0, far = 3000, layers = layers }
	end
	Tries["cap.up"] = { { studs = 0 }, { studs = 500 }, { studs = 1500 } }

	Make["cap.wake"] = function(given, take)
		local b = body(given)
		return {
			key = "cap.wake/" .. b,
			vary = 0.02,
			far = 60 + 60 * b,
			layers = {
				line("nose", 72 - 4 * b, 0.35, {
					{ 0, 0, -5, 400 },
					{ 0.3 + 0.06 * b, 1, 2, 1200 },
					{ 0.55 + 0.08 * b, 0.6, -2, 700 },
					{ 0.7 + 0.08 * b, 0, -5, 400 },
				}),
				plop(72, 0.62 + 0.08 * b, 0.6, 12, 0.08), -- eyes open
				bar(79, 0.72 + 0.08 * b, 0.6),
				bar(84 + ({ 0, 4, 3 })[take], 0.8 + 0.08 * b, 0.6),
				line(
					"horn",
					60,
					0.3,
					{ { 0.62, 0, 0, 500 }, { 0.8, 1, 0, 1300 }, { 1.5, 0, 0, 500 } },
					{ twin = { 7.02, 0.8 } }
				),
			},
		}
	end
	Tries["cap.wake"] = Tries["hop.off"]

	Make.dizzy = function(given, take)
		local b = body(given)
		local n = 72 - 4 * b
		local s = 1 + 0.12 * b
		return {
			key = "dizzy/" .. b,
			vary = 0,
			far = 40 + 50 * b,
			layers = {
				line(
					"sine",
					n,
					0.5,
					{ { 0, 0, 0 }, { 0.1, 1, 2 }, { 0.7 * s, 0.8, -3 }, { 0.85 * s, 0, -5 } },
					{ vibrato = { 1.8, 5, 0 } }
				),
				line(
					"horn",
					60,
					0.25,
					{ { 0, 0, 0, 400 }, { 0.2, 1, 0, 1000 }, { 0.85 * s, 0, -2, 400 } },
					{ shake = { 5, 0.8 } }
				),
				line("nose", n, 0.5, { -- hic
					{ 0.95 * s, 0, 0, 700 },
					{ 0.95 * s + 0.03, 1, 9 + take, 2000 },
					{ 0.95 * s + 0.09, 0, 13, 1400 },
				}),
				plop(n + 12, 0.95 * s + 0.05, 0.6, 7, 0.06),
			},
		}
	end
	Tries.dizzy = { { body = 1 }, { body = 2 }, { body = 3 } }

	Make.stitch = function(given, take)
		local step = (math.max(1, math.round(given.count or 1)) - 1) % 10
		local n = 72 + ({ 0, 2, 4, 7, 9, 12, 14, 16, 19, 24 })[step + 1]
		return {
			key = "stitch",
			vary = 0,
			far = 50,
			layers = {
				snap(0, 0.35, 2.4, 2200), -- the needle
				line(
					"hiss",
					1.6,
					0.6,
					{ { 0.02, 0, 0, 1700 }, { 0.12, 1, 0, 3000 + 150 * take }, { 0.15, 0, 0, 2500 } },
					{
						shake = { 37, 0.7 },
					}
				),
				bar(n, 0.15, 0.7, 0.08),
				line("sine", n, 0.25, { { 0.14, 0, -2 }, { 0.17, 1, 0 }, { 0.4, 0, 0 } }),
			},
		}
	end
	Tries.stitch = { { count = 1 }, { count = 6 } }

	Make["egg.knock"] = function(given, take)
		local count = math.clamp(math.round(given.count or 1), 1, 3)
		local layers = {}
		for index, at in ({ { 0, 0.16 }, { 0, 0.15, 0.42 }, { 0, 0.11, 0.22, 0.42, 0.53 } })[count] do
			table.insert(layers, {
				sample = "tap",
				attack = 0.004,
				gain = 0.9 - 0.08 * (index % 2),
				pitch = 1.1 + 0.05 * take + 0.12 * (index % 2),
				delay = at,
			})
			table.insert(layers, plop(67 + 3 * (index % 2), at, 0.4, -4, 0.05)) -- it is hollow
		end
		if count == 3 then
			table.insert(
				layers,
				line("nose", 79, 0.2, { { 0.62, 0, -2, 600 }, { 0.68, 1, 5, 1100 }, { 0.8, 0, 7, 800 } })
			) -- hello?
		end
		return { key = "egg.knock/" .. count, vary = 0, far = 40, layers = layers }
	end
	Tries["egg.knock"] = { { count = 1 }, { count = 2 }, { count = 3 } }

	Make["chain.bow"] = function(_, take)
		return {
			key = "chain.bow",
			vary = 0,
			far = 60,
			layers = {
				line(
					"hiss",
					1.5,
					0.6,
					{ { 0, 0, 0, 2200 }, { 0.18, 1, 0, 3400 }, { 0.22, 0, 0, 2500 } },
					{ shake = { 29, 0.7 } }
				),
				line(
					"hiss",
					1.5,
					0.6,
					{ { 0.26, 0, 0, 2200 }, { 0.42, 1, 0, 3600 }, { 0.46, 0, 0, 2500 } },
					{ shake = { 31, 0.7 } }
				),
				line("sine", 72, 0.4, {
					{ 0, 0, 0 },
					{ 0.16, 1, 5 },
					{ 0.22, 0, 7 },
					{ 0.26, 0, 4 },
					{ 0.4, 1, 9 },
					{ 0.46, 0, 12 },
				}),
				bar(84, 0.48, 0.8),
				bar(84 + ({ 4, 7, 4 })[take], 0.54, 0.6),
			},
		}
	end
	Make["chain.flags"] = function(_, take)
		local layers = {
			line(
				"hiss",
				1.1,
				0.6,
				{ { 0, 0.3, 0, 1600 }, { 0.5, 1, 0, 2600 }, { 1.2, 0, 0, 1500 } },
				{ shake = { 13, 0.9 } }
			),
		}
		for index, semis in { 0, 4, 7, 12, ({ 16, 14, 19 })[take] } do
			table.insert(layers, plop(72 + semis, 0.09 * (index - 1), 0.5, 5, 0.07))
		end
		return { key = "chain.flags", vary = 0, far = 120, layers = layers }
	end
	Make["chain.paw"] = function(_, take)
		return {
			key = "chain.paw",
			vary = 0,
			big = true,
			far = 500,
			duck = { 0.4, 1.4 },
			layers = {
				line("hiss", 0.5, 0.9, { { 0, 0, 0, 400 }, { 0.3, 1, 0, 1300 }, { 0.36, 0, 0, 700 } }), -- it comes out of the sky
				line("hiss", 0.5, 0.8, { { 0.35, 1, 0, 900 }, { 0.7, 0, 0, 400 } }),
				deep(0.35, 0.6, 0.6, 0.7),
				thump(0.35, 0.9, 0.8),
				line("horn", 60, 0.6, { -- hm-hm, got you
					{ 0.6, 0, 0, 400 },
					{ 0.7, 1, 4, 1100 },
					{ 0.85, 0.3, 2, 700 },
					{ 0.98, 1, ({ 7, 9, 5 })[take], 1200 },
					{ 1.4, 0, 4, 400 },
				}, { shake = { 12, 0.4 } }),
				bar(84, 1, 0.6),
				bar(91, 1.08, 0.6),
			},
		}
	end
end
