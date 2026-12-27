-- Where the light on her shoulder flies when nothing happens.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Pull, Config = t.Shared("Story", "Pull"), t.Shared("Story", "Config")

	local function state(change: any): any
		local s = {
			seen = { mama = true, horse = true, bridge = true, friend = true },
			hearts = 0,
			step = 0,
			at = { x = 0, z = 300 },
			site = { x = -552, z = -117 },
			day = 3,
			paid = {},
			open = {
				near = { kind = "bridge", x = 40, z = 300 },
				far = { kind = "gate", x = 300, z = 300 },
				mouse = { kind = "hole", x = 10, z = 300 },
				glad = { kind = "plate", x = 1, z = 300, till = 99 },
			},
		}
		for key, value in change do
			s[key] = value
		end
		return s
	end
	local function id(change: any): string?
		local there = Pull.where(state(change))
		return there and there.id
	end
	local function after(step: string): any
		local seen = {}
		for _, row in Config.STEPS do
			seen[row.id] = true
			if row.id == step then
				break
			end
		end
		return seen
	end

	describe("What pulls", function()
		it("goes through the first evening in its order", function()
			expect(id({ seen = {} })).toBe(nil) -- the film
			local S = Config.SNEEZE
			expect(id({ seen = after("mama"), at = { x = S.x, z = S.z } })).toBe(nil) -- the hand shows the silhouette
			expect(id({ seen = after("mama"), at = { x = S.x + 12, z = S.z - 12 } })).toBe(nil)
			expect(id({ seen = after("mama") })).toBe("bridge") -- she has walked off as a kitten
			expect(id({ seen = after("horse") })).toBe("bridge")
			expect(id({ seen = after("bridge") })).toBe("friend")
			expect(id({})).toBe("hideout")
			expect(id({ seen = after("hideout") })).toBe("place")
			expect(id({ seen = after("team") })).toBe("touch")
			expect(id({ seen = after("touch") })).toBe("gap")
			expect(id({ seen = after("gap") })).toBe("hole")
			expect(id({ seen = after("hole") })).toBe("pocket")
			expect(id({ seen = after("pocket") })).toBe("work")
			expect(id({ seen = after("giant"), minutes = 20 })).toBe("eye")
			expect(id({ seen = after("giant"), minutes = 19 }) ~= "eye").toBe(true) -- he sleeps: nobody is sent home for nothing
			local early = after("giant")
			early.hill = nil
			expect(id({ seen = early, minutes = 40 }) ~= "eye").toBe(true)
		end)

		it("sends her to the nearest one that comes along after one fight, until she is three", function()
			local seen = after("place")
			local rare, plain = nil, nil
			for _, row in t.Content("Lines").List do
				rare = rare or row.rarity == 4 and row.id
				plain = plain or row.rarity == 1 and row.id ~= "budling" and row.id
			end
			local wild = {
				{ line = "budling", x = 5, z = 300, size = 1 }, -- she has one
				{ line = rare, x = 20, z = 300, size = 1 },
				{ line = plain, x = 30, z = 300, size = 3 }, -- a hill
				{ line = plain, x = 300, z = 300, size = 1 },
			}
			local now = { seen = seen, wild = wild, book = { budling_plain = 1 } }
			local goal = Pull.where(state(now))
			expect({ goal.id, goal.line, goal.x }).toEqual({ "team", plain, 300 })
			expect(Pull.icon(goal)).toBe("paw")
			expect((Pull.still(state(now), goal))).toBe("on")
			now.book = { budling_plain = 1, [plain .. "_plain"] = 1 }
			expect((Pull.still(state(now), goal))).toBe("done")
			expect(Pull.where(state({ seen = seen }))).toBe(nil) -- none near by: then nothing, and no detour
		end)

		it("lets nothing else call while the beginning lasts", function()
			local much = {
				hill = { x = 0, z = 300 },
				cloud = { x = 0, z = 300, y = 90 },
				body = 2,
				cap = { id = "race", x = 0, z = 300 },
				quiet = 99,
				waits = true,
			}
			for _, step in { "friend", "hideout" } do
				much.seen = after(step)
				expect(id(much)).toBe(if step == "friend" then "hideout" else "place")
			end
			much.seen, much.pour = after("friend"), "asks"
			expect(id(much)).toBe(nil) -- a friend asks for her light
			much.seen, much.pour = after("team"), false
			expect(id(much)).toBe("hill")
		end)

		it("takes the nearest task that is open and not paid today", function()
			local seen = after("touch")
			expect(Pull.where(state({ seen = seen })).x).toBe(40)
			expect(Pull.where(state({ seen = seen, paid = { near = 3 } })).x).toBe(300)
			expect(Pull.where(state({ seen = seen, paid = { near = 2 } })).x).toBe(40)
		end)

		it("lets an old one that is awake come first, but not before she has a home", function()
			expect(id({ hill = { x = 365, z = -75 }, seen = after("team") })).toBe("hill")
			expect(id({ hill = { x = 365, z = -75 }, seen = after("horse") })).toBe("bridge")
			expect(id({ hill = { x = 365, z = -75 } })).toBe("hideout")
			expect(id({ hill = { x = 365, z = 2600 }, seen = after("team") }) ~= "hill").toBe(true)
		end)

		it(
			"goes on when the evening is over: the washing, who was in it, the footprint, tasks, the next land",
			function()
				local all = after("eye")
				expect(id({ seen = all })).toBe("task")
				expect(id({ seen = all, hearts = 2 })).toBe("pants")
				expect(id({ seen = all, hearts = 3, step = 5 })).toBe("stolen")
				expect(id({ seen = all, hearts = 8, step = 6 })).toBe("print")
				expect(id({ seen = all, hearts = 8, step = 6, print = true })).toBe("task")
				local none = Pull.where(state({ seen = all, step = 6, open = {} }))
				expect(none.id).toBe("over")
				expect(none.z > 600).toBe(true) -- she stands in the south: the south border is the nearest
			end
		)

		it(
			"shows a hill the nearest cloud, whatever else there is; an old one that gets up is more",
			function()
				local wool = { x = 300, z = 40, y = 130 }
				local there = Pull.where(state({ cloud = wool, seen = after("giant"), waits = true }))
				expect(there.id).toBe("cloud")
				expect(there.y).toBe(130)
				expect(id({ cloud = wool, hill = { x = 365, z = -75 }, seen = after("giant") })).toBe("hill")
			end
		)

		it("goes from rope to rope, and with the lights to the mill", function()
			local C = Config.TOON.PLACES
			local all = after("eye")
			local near = { x = C.rope.x + 30, z = C.rope.z }
			local function deed(change: any): any
				change.seen, change.hearts, change.at = all, 2, near
				return Pull.where(state(change))
			end
			local first = deed({})
			expect({ first.id, first.rope, first.size, first.x }).toEqual({ "pants", "rope", 1, C.rope.x })
			local now = state({ seen = all, hearts = 2, at = near, did = { rope = true } })
			expect((Pull.still(now, first))).toBe("done")
			expect(deed({ did = { rope = true } }).rope).toBe("mole")
			local three = { rope = true, snail = true, mole = true }
			expect(deed({ did = three }).id ~= "pants").toBe(true) -- nobody of hers can make such a wind yet
			expect(deed({ did = three, wind = true }).rope).toBe("wind")
			expect(Pull.blows({ { line = "budling", holds = 1 } })).toBe(false)
			expect(Pull.blows({ { line = "budling", holds = 2 } })).toBe(true)
			local down = deed({ step = 4 })
			expect(down.x).toBe(Config.WASHING.x)
			local up = state({ seen = all, hearts = 2, at = near, step = 4, pants = 0 })
			expect((Pull.still(up, down))).toBe("done")
			expect(Pull.where(up).x).toBe(Config.MILL.x)
			expect((Pull.still(up, Pull.where(up)))).toBe("on")
		end)

		it("calls back to the story of Toon only when nothing is left in the land where she plays", function()
			local Lands = t.Content("Lands")
			local jelly = Lands.ById.jelly
			local here = { x = jelly.x + 100, z = jelly.z }
			local open = { sweet = { kind = "bridge", x = here.x + 200, z = here.z } }
			local there = state({ seen = after("eye"), hearts = 3, step = 5, at = here, open = open })
			expect(Pull.where(there).task).toBe("sweet")
			there.paid = { sweet = 3 }
			expect(Pull.where(there).id).toBe("stolen")
			expect((Pull.still(there, Pull.where(there)))).toBe("on")
		end)

		it("leads home first when something waits there, then to the land with a new family", function()
			local all = after("eye")
			local there = Pull.where(state({ seen = all, waits = true, came = { "jelly" } }))
			expect(there.id).toBe("home")
			expect(there.x).toBe(-552)
			expect(id({ seen = all, waits = true, site = false })).toBe("task") -- she has no ranch here
			expect(id({ seen = all, came = { "jelly" } })).toBe("came")
			expect(id({ seen = all, came = { "toon" } })).toBe("task") -- it came to where she stands
			expect(id({ seen = after("touch"), waits = true })).toBe("gap") -- the first evening knows its way
		end)

		it("knows what waits: a ripe egg, finished work, a present, somebody in a sack", function()
			local has = {
				eggs = {
					e1 = { bed = "ink", till = 50 },
					e2 = { bed = "ink", till = 500 },
					e3 = { bed = false, till = 0 },
				},
				guests = { g1 = { gift = false }, g2 = { gift = { kind = "treat" } } },
				morning = false,
				sack = false,
			}
			expect(Pull.waits(has, 100)).toEqual({ ["egg e1"] = true, ["gift g2"] = true })
			expect(Pull.waits({ morning = { works = {} }, sack = { who = "bo" } }, 100)).toEqual({
				work = true,
				sack = true,
			})
			expect(Pull.waits({}, 100)).toEqual({})
		end)

		it("leads to the open door of a Hollow until today's egg is found", function()
			local Hills, Calendar = t.Shared("Hills", "Config"), t.Content("Calendar")
			local now = 1000 * 86400
			local row = Hills.ByKey.g_toon_1
			local open = { key = row.key, till = now + 300 }
			local door, found = Pull.door(open, { g_toon_2 = Calendar.day(now) - 1 }, now)
			expect({ door.x, door.z, door.key, found }).toEqual({ row.door[1], row.door[2], row.key, false })
			expect(Pull.door(open, nil, now + 250)).toBe(nil) -- it shuts before she is there
			expect(Pull.door(false, nil, now)).toBe(nil)
			expect({ Pull.door(open, { g_plush_1 = Calendar.day(now) }, now) }).toEqual({ nil, true })

			local seen = after("hill")
			local goal = Pull.where(state({ seen = seen, door = door }))
			expect({ goal.id, goal.x, goal.most }).toEqual({ "hollow", door.x, 1 })
			expect(id({ seen = after("friend"), door = door })).toBe("hideout") -- she has not got so far yet
			expect(id({ seen = seen, door = door, shown = { hollow = 9 } }) ~= "hollow").toBe(true)
			expect(id({ seen = seen, door = door, at = { x = -1600, z = 0 } }) ~= "hollow").toBe(true) -- too far
			expect(id({ seen = seen, door = door, hill = { x = 0, z = 300 } })).toBe("hill")
			expect((Pull.still(state({ seen = seen, door = door }), goal))).toBe("on")
			expect((Pull.still(state({ seen = seen, door = door, under = row.key }), goal))).toBe("done")
			expect((Pull.still(state({ seen = seen, egged = true }), goal))).toBe("done")
			expect((Pull.still(state({ seen = seen }), goal))).toBe("gone") -- somebody has shut it
		end)

		it("knows when her home can grow, by the rule of home itself", function()
			local Grows, Rules = t.Shared("Story", "Grows"), t.Shared("Home", "Rules")
			local stuff = { ink = 500, plush = 500, jelly = 500 }
			local cost = Rules.cost(2, stuff, 0)
			local function rich(stars: number, more: any?): any
				local has = { step = 1, bag = { star = { all = stars }, stuff = stuff }, stones = 0 }
				for name, value in more or {} do
					has[name] = value
				end
				return Grows(has)
			end
			expect(rich(cost.stars)).toBe(2)
			expect(rich(cost.stars - 1)).toBe(nil)
			expect(rich(cost.stars, { held = "He is still asleep." })).toBe(nil) -- she has not been under a Hill yet
			expect(rich(cost.stars, { bag = { star = { all = cost.stars } } })).toBe(nil) -- stars alone are not enough
			expect(rich(1e9, { step = #t.Shared("Home", "Config").STEPS })).toBe(nil) -- larger than that he does not grow
			expect(Grows({})).toBe(nil) -- nothing of her home has come yet

			local all = after("eye")
			local goal = Pull.where(state({ seen = all, house = 1, grows = 2 }))
			expect({ goal.id, goal.x, goal.step }).toEqual({ "grow", -552, 2 })
			local sign = { x = -520, z = -240 }
			expect(Pull.where(state({ seen = all, house = 1, grows = 2, sign = sign })).x).toBe(-520) -- to the sign, when it stands
			expect(id({ seen = after("gap"), house = 1, grows = 2 })).toBe("hole") -- the first evening knows its way
			expect(id({ seen = all, house = 1, grows = 2, shown = { grow = 9 } }) ~= "grow").toBe(true)
			expect((Pull.still(state({ seen = all, house = 1, grows = 2 }), goal))).toBe("on") -- also when she stands there
			expect((Pull.still(state({ seen = all, house = 2 }), goal))).toBe("done")
			expect((Pull.still(state({ seen = all, house = 1 }), goal))).toBe("gone") -- she has spent it on something else
		end)

		it("shows whoever holds borrowed lights the nearest thing that wants just that body", function()
			local seen = after("touch")
			local open = {
				near = { kind = "hole", x = 5, z = 300 },
				torn = { kind = "bridge", x = 300, z = 300 },
				street_look = { kind = "lookout", x = 400, z = 300 },
			}
			for _, place in t.Shared("Tasks", "Rules").places() do
				if place.kind == "bridge" and Pull.wants(place.id) == 2 then
					open[place.id], open.torn = { kind = "bridge", x = 300, z = 300 }, nil
					break
				end
			end
			expect(open.torn).toBe(nil) -- there is a brook for a house
			local house = Pull.where(state({ seen = seen, open = open, body = 2 }))
			expect(house.id).toBe("wants")
			expect(house.x).toBe(300)
			expect(Pull.where(state({ seen = seen, open = open, body = 3 })).x).toBe(400)
			expect(id({ seen = after("team"), open = open, body = 2 })).toBe("touch") -- first her hands learn it
			expect(id({ seen = seen, open = open })).toBe("gap")
		end)

		it("knows from the loans what she can be with them", function()
			local lent = { { n = 3, back = 90 } }
			expect(Pull.borrowed(lent, 3, 0, 50)).toBe(2)
			expect(Pull.borrowed(lent, 0, 2, 50)).toBe(2)
			expect(Pull.borrowed({ { n = 8, back = 90 } }, 5, 2, 50)).toBe(3)
			expect(Pull.borrowed(lent, 3, 0, 91)).toBe(nil) -- over
			expect(Pull.borrowed({ { n = -3, back = 90 } }, 3, 0, 50)).toBe(nil) -- lent by her
			expect(Pull.borrowed({ { n = 1, back = 90 } }, 1, 0, 50)).toBe(nil) -- a horse she always is
			expect(Pull.borrowed(nil, 8, 0, 50)).toBe(nil)
		end)

		it(
			"goes to the cap over the land after what is short, and passes over who is still asleep",
			function()
				local all, cap = after("eye"), { id = "race", x = 100, z = 0 }
				expect(id({ seen = all, cap = cap, waits = true })).toBe("cap")
				expect(id({ seen = all, cap = cap, hill = { x = 365, z = -75 } })).toBe("hill")
				local open =
					{ dog = { kind = "race", x = 10, z = 300 }, far = { kind = "gate", x = 300, z = 300 } }
				local asleep = { been = {}, woken = {} }
				expect(Pull.where(state({ seen = all, open = open, caps = asleep })).x).toBe(300)
				expect(Pull.where(state({ seen = all, open = open, caps = { been = { race = true } } })).x).toBe(
					10
				)
				expect(Pull.where(state({ seen = all, open = open, caps = { woken = { race = 2 } } })).x).toBe(
					10
				)
				expect(Pull.where(state({ seen = all, open = open })).x).toBe(10)
				expect(#Pull.sight(state({ seen = all, open = open, caps = asleep, cap = cap }), 330)).toBe(2)
			end
		)

		it("counts what one could go to from here", function()
			local list = Pull.sight(state({}), 320)
			expect(list[1].id).toBe("mouse")
			expect(#list).toBe(4) -- three tasks and the bank; the glad one waits for nobody
		end)

		it("never offers a third one with the verb of the last two while something else is near", function()
			local Tasks = t.Shared("Tasks", "Config").KINDS
			local seen = after("eye")
			local open = {
				near = { kind = "bridge", x = 40, z = 300 },
				other = { kind = "race", x = 300, z = 300 },
			}
			local function x(hands: any): number
				return Pull.where(state({ seen = seen, step = 9, open = open, hands = hands })).x
			end
			local fit = Tasks.bridge.verb
			expect(fit ~= Tasks.race.verb).toBe(true)
			expect(x(nil)).toBe(40)
			expect(x({ fit })).toBe(40)
			expect(x({ fit, "fight" })).toBe(40)
			expect(x({ fit, fit })).toBe(300)
			open.other.x = 600 -- too far away: then a third one
			expect(x({ fit, fit })).toBe(40)
			expect(Pull.verb("Tasks.Done", { kind = "bridge" })).toBe(fit)
			expect(Pull.verb("Leap.Landed", {})).toBe("leap")
			expect(Pull.after(Pull.after(nil, "leap"), "fit")).toEqual({ "fit", "leap" })
		end)

		it("goes from heart to heart, to a champion, and to the three stones", function()
			local Hearts = t.Content("Hearts")
			local function patch(...: string): any
				local bits = 0
				for _, piece in { ... } do
					bits = Hearts.sew(bits, piece)
				end
				return { toon = bits }
			end
			local all = after("eye")
			local open = {
				again = { kind = "race", x = 40, z = 300 },
				hole = { kind = "hole", x = 200, z = 300 },
				old = { kind = "hole", x = 100, z = 300 },
			}
			local function go(change: any): any
				change.seen, change.step, change.open, change.need = all, 9, open, change.need or 6
				return Pull.where(state(change))
			end
			-- The heart of "a game that only this land has" is in one of those that tasks names and not in a race (NUMBERS.md 22.15).
			local only = {}
			for kind in t.Shared("Tasks", "Config").OWN.toon do
				table.insert(only, kind)
			end
			table.sort(only)
			local fresh = {
				race = { kind = "race", x = 20, z = 300 },
				own = { kind = only[1], x = 260, z = 300 },
			}
			local first = Pull.where(state({ seen = all, step = 9, need = 6, sewn = patch(), open = fresh }))
			expect(first.id .. " " .. first.x).toBe("task 260")
			-- The race gave its heart long ago, and through the nearer hole she has been already: on another day, it would pay again.
			local there = go({ sewn = patch("game", "hole1"), paid = { old = 1 } })
			expect(there.id .. " " .. there.x).toBe("task 200")
			there = go({
				sewn = patch("game", "hole1", "hole2", "hole3", "hole4", "hole5", "hole6"),
				paid = { old = 1 },
				shown = { champion = 3 },
			})
			expect(there.id .. " " .. there.x).toBe("task 40") -- nothing gives one any more: what is nearest
			-- Two hearts, and Madame Honk takes her seriously; three looks, and it is something else's turn.
			local two = patch("game", "shape")
			expect(go({ sewn = two }).id).toBe("champion")
			expect(go({ sewn = two, shown = { champion = 3 } }).id).toBe("task")
			expect(go({ sewn = patch("game", "shape", "champion1") }).id).toBe("task") -- Baa wants four hearts
			-- Happy enough: the stones, before everything else, until he is her friend.
			local rich = patch("game", "shape", "hill", "champion1", "champion2", "baron")
			local call = go({ sewn = rich })
			expect(call.id).toBe("stones")
			local heard = state({ seen = all, sewn = rich, heard = { call.key } })
			expect((Pull.still(heard, call))).toBe("done") -- he has heard it: the light need not stand there until he has his turn
			expect(Pull.where(heard).id ~= "stones").toBe(true)
			expect((Pull.still(state({ seen = all, sewn = rich, up = call.key }), call))).toBe("done") -- or he gets up at once
			expect(go({ sewn = rich, need = 7 }).id).toBe("champion") -- six hearts: now Grandpa Bean gets up as well
			expect(go({ sewn = rich, friends = { toon = true } }).id ~= "stones").toBe(true)
		end)

		it("leaves a footprint of hers alone until it is full of water", function()
			local open =
				{ pond = { kind = "pond", x = 20, z = 300 }, plug = { kind = "plug", x = 90, z = 300 } }
			local function go(full: number?): any
				local change: any =
					{ seen = after("team"), step = 9, open = open, quiet = 61, paid = { x = 1 } }
				change.ponds = full and { pond = { size = 1, at = 0, play = 0, full = full } }
				return Pull.where(state(change)).what
			end
			expect(go(nil)).toBe("pond")
			expect(go(4)).toBe("plug")
			expect(go(10)).toBe("pond")
		end)

		it("calls her to what she has never done, when nothing has been new for a minute", function()
			local all = after("team")
			local open = {
				race = { kind = "race", x = 20, z = 300 },
				race2 = { kind = "race", x = 10, z = 320 },
				copy = { kind = "copy", x = 400, z = 300 },
				far = { kind = "hat", x = 1400, z = 300 },
			}
			local function go(change: any): any
				change.seen, change.step, change.open = all, 9, open
				change.paid = change.paid or { race = 1 }
				change.wild = { { line = "budling", x = 60, z = 300, size = 1 } }
				change.book = change.book or { budling_plain = 1 }
				return state(change)
			end
			expect(Pull.where(go({ quiet = 30 })).id ~= "new").toBe(true)
			local one = Pull.where(go({ quiet = 61 }))
			expect(one.id .. " " .. one.what .. " " .. one.x).toBe("new copy 400") -- she has raced, and the hat is too far away
			local tired = { ["new copy"] = 3 }
			one = Pull.where(go({ quiet = 61, book = {}, shown = tired }))
			expect(one.what).toBe("wild budling") -- a face she has perhaps never seen: when there is nothing else, and once
			tired["new wild budling"] = 1
			expect(Pull.where(go({ quiet = 61, book = {}, shown = tired })).id ~= "new").toBe(true)
			-- A footprint she has stamped is done until it is full: the light does not go on shining on it.
			local soft = { quiet = 61, first = { { id = "pond", x = 90, z = 300 } } }
			one = Pull.where(go(soft))
			expect({ one.what, one.x }).toEqual({ "pond", 90 })
			soft.ponds = { soft_ground = { size = 1, at = 0, play = 0, full = 3 } }
			expect((Pull.still(go(soft), one))).toBe("done")
			expect((Pull.where(go(soft)) or {}).what == "pond").toBe(false)
			one = Pull.where(go({ quiet = 61, first = { { id = "stalk", x = 90, z = 300 } } }))
			expect(one.what).toBe("stalk")
			one = Pull.where(go({ quiet = 61, shown = { ["new copy"] = 3 } })) -- it asks, it does not nag
			expect(one.id ~= "new").toBe(true)
			-- With nothing of that around her: what lies in another land, the nearest first, a family only as company of the day.
			local beyond = {
				{ id = "plays", x = 1500, z = 300, away = true },
				{ id = "hill g_plush_1", x = 1300, z = 300, away = true },
				{ id = "wild inklet", x = 1200, z = 300, away = true },
			}
			local function out(change: any): any
				change.quiet, change.first = 61, beyond
				change.shown = change.shown or {}
				change.shown["new copy"] = 3
				return Pull.where(go(change))
			end
			expect(Pull.where(go({ quiet = 61, first = beyond })).what).toBe("copy") -- what is near comes first
			one = out({})
			expect(one.id .. " " .. one.what .. " " .. tostring(one.whom)).toBe("new wild inklet wild inklet")
			expect(out({ company = { ["wild boolet"] = true } }).what).toBe("hill g_plush_1")
			expect(out({ book = { budling_plain = 1, inklet_ink = 1 } }).what).toBe("hill g_plush_1")
			one = out({ company = { ["wild boolet"] = true }, shown = { ["new hill g_plush_1"] = 3 } })
			expect(one.what).toBe("plays")
			one = out({
				company = { ["wild boolet"] = true },
				shown = { ["new hill g_plush_1"] = 3 },
				caps = { woken = { plays = 1 } },
			})
			expect(one.id ~= "new").toBe(true)
			-- Whatever becomes known changes the number; the same race on the next day does not.
			local knows = Pull.known(go({}))
			expect(Pull.known(go({ paid = { race = 2 } }))).toBe(knows)
			expect(Pull.known(go({ paid = { race = 1, copy = 1 } })) > knows).toBe(true)
			expect(Pull.known(go({ book = { budling_plain = 1, inklet_plain = 1 } })) > knows).toBe(true)
			expect(Pull.known(go({ caps = { woken = { stalk = 1 } } })) > knows).toBe(true)
		end)

		it("marks the cap for today, and for this week a blanket or the hem of the next land", function()
			local Lands = t.Content("Lands")
			local at, cap = { x = 0, z = 0 }, { id = "race", x = 50, z = 60 }
			local first = Pull.marks({ seen = after("friend"), at = at, cap = cap })
			expect(first.today).toEqual({ icon = "moon", x = 50, z = 60 })
			expect(first.week).toBe(nil)
			Lands.choose(Lands.FIRST)
			local late = Pull.marks({ seen = after("eye"), at = at })
			local land = Lands.ById[Lands.NEXT[1]]
			expect(late.today).toBe(nil)
			expect(
				math.abs(late.week.x - land.x) <= Lands.SIDE / 2
					and math.abs(late.week.z - land.z) <= Lands.SIDE / 2
			).toBe(true)
			expect(math.abs(late.week.x) + math.abs(late.week.z) < math.abs(land.x) + math.abs(land.z)).toBe(
				true
			) -- its hem
			local under = {
				a = { x = 5, z = 6, knots = 2 },
				b = { x = 7, z = 8, knots = 1 },
				c = { x = 9, z = 9, knots = 5 },
			}
			expect(Pull.marks({ seen = after("eye"), at = at, blankets = under }).week.x).toBe(7)
			expect(Pull.marks({ seen = after("eye"), at = at, blankets = { c = under.c } }).week.icon).toBe(
				"lock"
			)
		end)

		it("knows who would light the last dark lamps on the giant's collar", function()
			local wild = {
				{ line = "mossbun", x = 0, z = 310, size = 1 }, -- its land is still under the cloud
				{ line = "staticat", x = 0, z = 320, size = 1 }, -- lives with her
				{ line = "inklet", x = 0, z = 340, size = 3 }, -- too large to be won
				{ line = "bubblin", x = 0, z = 390, size = 0 },
			}
			local function go(lit: number, giant: number?, shown: any?): any
				return Pull.where(state({
					seen = after("eye"),
					step = 9,
					open = { a = { kind = "race", x = 40, z = 300 } },
					lamps = { lit = lit, giant = giant or 0 },
					wild = wild,
					book = { staticat_ink = 1 },
					shown = shown,
				}))
			end
			expect(go(7).id .. " " .. go(7).z).toBe("lamp 390")
			expect(go(4).id).toBe("task") -- a long way still: nothing to run after
			expect(go(8).id).toBe("task")
			expect(go(7, 1).id).toBe("task")
			expect(go(7, 0, { lamp = 3 }).id).toBe("task")
		end)

		it("flies to one guest or new family a day, and to the next one after a heart", function()
			local function go(change: any): any
				change.seen = after("eye")
				change.step = 9
				change.open = { a = { kind = "race", x = 40, z = 300 } }
				return Pull.where(state(change))
			end
			local one = go({ waits = "gift mossbun" })
			expect(one.id .. " " .. one.whom).toBe("home gift mossbun")
			local company = { [one.whom] = true }
			expect(go({ waits = "gift mossbun", company = company }).id).toBe("home") -- still the same one
			expect(go({ waits = "gift boolet", company = company }).id).toBe("task")
			expect(go({ waits = "gift boolet", company = company, got = 1 }).id).toBe("home")
			expect(go({ waits = true, company = company }).id).toBe("home") -- her own egg is no guest
			expect(go({ came = { "plush" } }).whom).toBe("came plush")
			expect(go({ came = { "plush" }, company = company }).id).toBe("task")
			company["came plush"] = true
			expect(go({ waits = "gift boolet", company = company, got = 1 }).id).toBe("task")
			-- The land has all its hearts: nothing it could keep her from, so every new face is welcome; and what is left of its patch is no heart.
			local all = { toon = 2 ^ 40 - 1 }
			expect(go({ waits = "gift boolet", company = company, sewn = all }).id).toBe("home")
			local wild = { { line = "mossbun", stuff = "ink", x = 60, z = 300, size = 0 } }
			expect(go({ wild = wild, quiet = 99, paid = { a = 1 }, company = company, got = 1 }).id).toBe(
				"task"
			)
			local new =
				go({ wild = wild, quiet = 99, paid = { a = 1 }, company = company, got = 1, sewn = all })
			expect(new.id .. " " .. new.what).toBe("new wild mossbun")
		end)

		it("shows her once what the world does today, before what she knows, after the next heart", function()
			local wonder = { land = "toon", at = 0, till = 9 }
			local giant = { giant = "king", land = "toon" }
			expect(#Pull.shows(wonder, {}, giant, {})).toBe(2)
			expect(#Pull.shows(wonder, { toon = 4 }, giant, { king = 1 })).toBe(0)
			expect(#Pull.shows(false, nil, false, nil)).toBe(0)
			local function go(sewn: number, shows: any, shown: any?): string
				return Pull.where(state({
					seen = after("eye"),
					step = 9,
					open = { a = { kind = "bridge", x = 40, z = 300 } },
					sewn = { toon = sewn },
					shows = shows,
					shown = shown,
				})).id
			end
			local all = 2 ^ 40 - 1
			expect(go(all, Pull.shows(wonder, {}, false, {}))).toBe("show")
			expect(go(all, Pull.shows(wonder, { toon = 4 }, false, {}))).toBe("task")
			expect(go(all, Pull.shows(wonder, {}, false, {}), { show = 3 })).toBe("task")
			expect(go(0, Pull.shows(wonder, {}, false, {}))).toBe("task") -- there is a heart in the bridge
		end)

		it("never asks for silver, and does not go out when everything is sewn", function()
			local sewn = {}
			for _, land in t.Content("Lands").List do
				sewn[land.id] = 2 ^ 40 - 1
			end
			local there = Pull.where(state({
				seen = after("eye"),
				step = 9,
				hearts = 10,
				print = true,
				sewn = sewn,
				friends = { toon = true },
				open = {
					race = { kind = "race", x = 300, z = 300 }, -- its silver is still there to be had
					near = { kind = "gate", x = 40, z = 300 },
				},
			}))
			expect(there.id .. " " .. there.x).toBe("task 40")
		end)

		it(
			"leads to a face she knows in a stuff she has never met, when no heart is left and not after a match",
			function()
				local sewn = {}
				for _, land in t.Content("Lands").List do
					sewn[land.id] = 2 ^ 40 - 1
				end
				local function go(more: any): any
					local s: any = {
						seen = after("eye"),
						step = 9,
						hearts = 10,
						print = true,
						sewn = sewn,
						friends = { toon = true },
						open = { near = { kind = "gate", x = 40, z = 300 } },
						book = { budling_ink = 1, inklet_jelly = 1 },
						wild = {
							{ line = "budling", stuff = "ink", x = 5, z = 300, size = 0 }, -- in her book
							{ line = "pengling", stuff = "ink", x = 6, z = 300, size = 0 }, -- a family she has not: once a day, elsewhere
							{ line = "budling", stuff = "plush", x = 7, z = 300, size = 1, way = "yawn" }, -- of a chord: nobody can challenge it
							{ line = "inklet", stuff = "ink", x = 90, z = 300, size = 1 },
							{ line = "budling", stuff = "jelly", x = 60, z = 300, size = 1 },
						},
					}
					for key, value in more or {} do
						s[key] = value
					end
					return Pull.where(state(s))
				end
				local goal = go()
				expect({ goal.id, goal.line, goal.stuff }).toEqual({ "page", "budling", "jelly" })
				expect(Pull.key(goal)).toBe("page budling_jelly")
				expect(Pull.icon(goal)).toBe("paw")
				expect(go({ hands = { "fight" } }).id).toBe("task")
				expect(go({ shown = { ["page budling_jelly"] = 9 } }).line).toBe("inklet")
				-- Nothing new for a minute: before what lies over the hills, but not before a heart that is still to be had here.
				local far = { { id = "tug", x = 1500, z = 300, away = true } }
				local none =
					{ near = { kind = "gate", x = 40, z = 300 }, own = { kind = "gate", x = 30, z = 300 } }
				local quiet: any = { quiet = 99, first = far, open = none, caps = { woken = { gate = 1 } } }
				quiet.wild = { { line = "budling", stuff = "jelly", x = 60, z = 300, size = 1 } }
				expect(go(quiet).id).toBe("page")
				quiet.hands = { "fight" }
				expect({ go(quiet).id, go(quiet).what }).toEqual({ "new", "tug" })
				-- The page may lie far away as well, and is still a goal when she comes near it.
				quiet.first = { { id = "page inklet_plush", x = 1500, z = 300, away = true } }
				local over = go(quiet)
				expect({ over.id, over.line, over.stuff, Pull.icon(over) }).toEqual({
					"new",
					"inklet",
					"plush",
					"paw",
				})
				quiet.first = far
				quiet.hands, quiet.sewn = nil, {}
				quiet.open = { near = { kind = "hole", x = 40, z = 300 } }
				quiet.caps = { woken = { hole = 1 } }
				expect(go(quiet).id).toBe("new")
				-- He strolls away, she follows; the same face in another stuff is not him; and with him in her book it is done.
				local function still(wild: any, book: any): string
					return (Pull.still(state({ seen = after("eye"), wild = wild, book = book }), goal))
				end
				local book = { budling_ink = 1 }
				expect(still({ { line = "budling", stuff = "jelly", x = 99, z = 310, size = 1 } }, book)).toBe(
					"on"
				)
				expect(still({ { line = "budling", stuff = "ink", x = 60, z = 300, size = 1 } }, book)).toBe(
					"gone"
				)
				expect(still({}, { budling_ink = 1, budling_jelly = 1 })).toBe("done")
			end
		)

		it("knows no nose while the Hill it belongs to is up, or his door stands open", function()
			local nose, open = nil, {}
			for _, place in t.Shared("Tasks", "Config").PLACES.plush do
				nose = if place.kind == "sneeze" then place else nose
			end
			open[nose.id] = { kind = "sneeze", land = "plush", x = 40, z = 300 }
			local function go(up: string?, gapes: string?): string
				local got = Pull.where(state({
					seen = after("eye"),
					step = 9,
					hearts = 10,
					print = true,
					open = open,
					up = up,
					gapes = gapes,
				}))
				return got and got.task or "-"
			end
			expect(go(nil)).toBe(nose.id)
			expect(go("g_toon_9")).toBe(nose.id)
			expect(go(nose.hill)).toBe("-")
			expect(go(nil, Pull.gapes({ key = nose.hill, till = 100 }, 40))).toBe("-")
			expect(go(nil, Pull.gapes({ key = nose.hill, till = 100 }, 140))).toBe(nose.id) -- it has shut
			expect(Pull.gapes(false, 40)).toBe(nil)
		end)

		it("has a picture only for what one word would say, too", function()
			local function of(id: string, what: string?, whom: string?): string
				return Pull.icon({ id = id, what = what, whom = whom }) or "light"
			end
			expect(of("bridge") .. of("place") .. of("cloud")).toBe("fighthomecloud")
			expect(of("home", nil, "gift bo") .. of("home")).toBe("gifthome")
			expect(of("new", "wild budling") .. of("new", "rival") .. of("new", "stalk")).toBe(
				"pawfightlight"
			)
			expect(of("hill") .. of("cap") .. of("champion") .. of("lamp")).toBe("flaghangercrownflame")
			expect(of("task") .. of("hole")).toBe("lightlight")
		end)

		it("shows the cord of a land before a new family, and after what lies right before her", function()
			local function go(more: any): string
				local s =
					{ seen = after("eye"), step = 9, hearts = 10, print = true, cord = { x = 0, z = 20 } }
				for key, value in more do
					s[key] = value
				end
				return (Pull.where(state(s)) or { id = "-" }).id
			end
			expect(go({})).toBe("cord")
			expect(go({ came = { "jelly" }, got = 9 })).toBe("cord")
			expect(go({ hill = { x = 200, z = 200 } })).toBe("hill")
		end)
	end)
end
