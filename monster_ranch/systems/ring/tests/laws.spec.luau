-- A weather is a law in the ring under it (design/wild/NUMBERS.md 21.2).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Ring", "Rules")
	local Laws = t.Shared("Ring", "Laws")
	local Brains = t.Shared("Ring", "Brains")
	local Tricks = t.Shared("Ring", "Tricks")
	local Skies = t.Content("Skies")
	local Meadow = require("./Meadow")(t)

	local function a(body: number, off: number?, use: boolean?)
		return { body = body, off = off or 0, use = use }
	end
	local function own(options: any?)
		return Rules.side({ { line = "staticat", power = "bolt" } }, options)
	end
	local function wild(most: number)
		return Rules.side(
			{ { line = "budling" } },
			{ shrinks = true, need = Rules.SHAKE, most = most, act = 1 }
		)
	end
	local function fight(coat: string, me, foe)
		local new = Rules.fight({ u = me }, foe, Laws.ByCoat[coat])
		new.owner = "u"
		return new
	end

	describe("Laws", function()
		it("each is a weather one can make or a rule of a cup, and a cup's rule is named once", function()
			local seen = {}
			for _, law in Laws.List do
				expect(law.coat ~= nil or law.cup ~= nil).toBe(true)
				expect(law.coat == nil or Skies.ByCoat[law.coat] ~= nil).toBe(true)
				expect(Laws.ById[law.id]).toBe(law)
				if law.cup then
					expect(seen[law.cup]).toBeNil()
					seen[law.cup] = true
				end
			end
		end)

		it("golden: behind is who has more stars round the head; a wild one never is", function()
			local me, foe = own(), own()
			local f = fight("golden", me, foe)
			expect(Rules.behind(f, "u")).toBe(false)
			expect(Rules.behind(f, "foe")).toBe(false)
			Rules.step(f, { u = a(1), foe = a(2) })
			expect(Rules.behind(f, "u")).toBe(true)
			expect(Rules.behind(f, "foe")).toBe(false)
			local it_ = wild(3)
			f = fight("golden", own(), it_)
			Rules.step(f, { u = a(2), foe = a(1) })
			expect(Rules.behind(f, "foe")).toBe(false)
		end)

		it("thunder: a power is ready after one beat", function()
			local me = own({ load = Rules.WILD })
			local f = fight("thunder", me, wild(3))
			expect((Rules.ready(me))).toBe(false)
			Rules.step(f, { u = a(1), foe = a(2) })
			expect((Rules.ready(me))).toBe(true)
			local told = Rules.step(f, { u = a(2, 0, true), foe = a(1) }).sides.u
			expect(told.law).toBe(true) -- without it she would have waited one more
		end)

		it("candy: a tie counts for both, and nobody is asked for a tap", function()
			local me, foe = own(), own()
			local f = fight("candy", me, foe)
			local answers = { u = a(2, 0.4), foe = a(2, 0.1) }
			expect(#Rules.nose(f, answers)).toBe(0)
			local told = Rules.step(f, answers).sides.u
			expect(told.gain).toBe(1)
			expect(told.got).toBe(1)
			expect(told.even).toBe(true)
			expect(told.law).toBe(true)
			expect(me.team[1].stars).toBe(1)
			expect(foe.team[1].stars).toBe(1)
			-- both at their last star: both laugh
			me.team[1].stars, foe.team[1].stars = 2, 2
			expect(Rules.step(f, { u = a(1), foe = a(1) }).over).toBe("both")
		end)

		it("frost: whoever was hit is that body in the next beat, too", function()
			local me, foe = own(), wild(3)
			local f = fight("frost", me, foe)
			Rules.step(f, { u = a(2), foe = a(1) })
			expect(Rules.bodies(foe, 1)).toEqual({ 1 })
			expect(#Rules.bodies(me, 1)).toBe(3)
			local told = Rules.step(f, { u = a(3), foe = a(1) }).sides.u
			expect(told.law).toBe(true)
			-- it has popped: out of the ice, everything is open again
			expect(#Rules.bodies(foe, 1) > 1).toBe(true)
			Rules.step(f, { u = a(1), foe = a(2) })
			expect(Rules.bodies(me, 1)).toEqual({ 1 })
			Rules.step(f, { u = a(1), foe = a(0) })
			expect(#Rules.bodies(me, 1)).toBe(3)
		end)

		it("prism: the last body stands beside her and hits what it beats, for one beat", function()
			local me, foe = own(), own()
			local f = fight("prism", me, foe)
			Rules.step(f, { u = a(3), foe = a(3) }) -- nose to nose; both leave a hill of glass
			local told = Rules.step(f, { u = a(1), foe = a(2) }).sides.u
			expect(told.won).toBe(-1)
			expect(told.sprung).toBe(3) -- hers beats the house
			expect(told.gain).toBe(1)
			expect(told.got).toBe(2) -- its hill of glass beats her horse, too
			expect(me.trap).toBe(1)
			expect(foe.trap).toBe(2)
			-- the same body is no hit for glass
			me.team[1].stars, foe.team[1].stars = 0, 0
			told = Rules.step(f, { u = a(2), foe = a(1) }).sides.u
			expect(told.sprung).toBeNil()
		end)

		it("without a law nothing of this is there", function()
			local me, foe = own(), own()
			local f = Rules.fight({ u = me }, foe)
			Rules.step(f, { u = a(3), foe = a(2) })
			expect(me.trap).toBe(-1)
			expect(#Rules.bodies(foe, 1)).toBe(3)
			expect(#Rules.nose(f, { u = a(1), foe = a(1) })).toBe(1)
		end)
	end)

	describe("The turned rules of the cups", function()
		local function rng(seed: number)
			return t.Package("Rng").new(seed)
		end
		-- Two play under a law: how often of `games` the first one wins.
		local function duel(
			law,
			first: string,
			second: string,
			games: number,
			seen: { [number]: number }?
		): number
			local dice, wins = rng(7), 0
			for _ = 1, games do
				local me, foe = own(), own()
				local f = Rules.fight({ u = me }, foe, law)
				f.owner = "u"
				local was = { u = -1, foe = -1 }
				for beat = 1, 60 do
					local function pick(side, other: string, name: string)
						return Brains.pick(if name == "old" then "even" else name, {
							bodies = Rules.bodies(side, 1),
							last = side.last,
							most = Rules.limit(side),
							beat = beat,
							mine = was[other],
							law = if name == "old" then nil else law.id,
						}, dice)
					end
					local x, y = pick(me, "foe", first), pick(foe, "u", second)
					if seen then
						seen[x] = (seen[x] or 0) + 1
					end
					Rules.step(f, { u = a(x, dice:Next()), foe = a(y, dice:Next()) })
					was.u, was.foe = x, y
					if f.over then
						break
					end
				end
				wins += if f.over == "us" then 1 else 0
			end
			return wins / games
		end

		it(
			"who beats whom is a circle under every law: nobody always wins, and what a beats does not beat a",
			function()
				for _, law in Laws.List do
					for x = 0, 3 do
						local good, bad = 0, 0
						for y = 0, 3 do
							expect(Rules.beats(law, x, y)).toBe(-Rules.beats(law, y, x))
							if bit32.btest(law.bodies or 15, bit32.lshift(1, y)) then
								good += if Rules.beats(law, x, y) > 0 then 1 else 0
								bad += if Rules.beats(law, x, y) < 0 then 1 else 0
							end
						end
						if bit32.btest(law.bodies or 15, bit32.lshift(1, x)) then
							expect(good > 0 and bad > 0).toBe(true)
						end
					end
				end
			end
		)

		it("small beats big: what has always won loses, for whoever plays as always too", function()
			local law = Laws.ByCup[1]
			local me, foe = own(), own()
			local f = Rules.fight({ u = me }, foe, law)
			expect(Rules.step(f, { u = a(1), foe = a(3) }).sides.u.won).toBe(1)
			expect(Rules.step(f, { u = a(2), foe = a(0) }).sides.u.won).toBe(1)
			expect(Rules.step(f, { u = a(0), foe = a(1) }).sides.u.won).toBe(1)
			-- An exact solver says 68 of 100.
			local won = duel(law, "even", "old", 3000)
			expect(won > 0.64 and won < 0.72).toBe(true)
		end)

		it("no horses: nobody becomes one, whatever is asked, and the house catches the kitten", function()
			local law = Laws.ByCup[2]
			local me, foe = own(), own()
			local f = Rules.fight({ u = me }, foe, law)
			expect(Rules.bodies(me, 1)).toEqual({ 0, 2, 3 })
			expect(Rules.step(f, { u = a(2), foe = a(0) }).sides.u.won).toBe(1)
			expect(Rules.bodies(me, 1)).toEqual({ 0, 3 })
			expect(Rules.bodies(foe, 1)).toEqual({ 2, 3 })
			foe.small = 1 -- thrown into the air it comes down as a kitten or a horse: there is only the kitten
			expect(Rules.bodies(foe, 1)).toEqual({ 0 })
			local seen = {}
			duel(law, "even", "even", 300, seen)
			expect(seen[1]).toBeNil()
			for _, body in { 0, 2, 3 } do
				expect(seen[body] > 200).toBe(true)
			end
		end)

		it(
			"everybody is jelly: whoever was hit may stay, every time, and nobody keeps another stuff",
			function()
				local law = Laws.ByCup[5]
				local me = Rules.side({ { line = "staticat", stuff = "ink" } })
				local foe = Rules.side({ { line = "budling", stuff = "foil" } })
				local f = Rules.fight({ u = me }, foe, law)
				expect(me.team[1].stuff .. foe.team[1].stuff).toBe("jellyjelly")
				Rules.step(f, { u = a(1), foe = a(2) })
				expect(Rules.bodies(me, 1)).toEqual({ 0, 1, 2, 3 })
				expect(Rules.bodies(foe, 1)).toEqual({ 0, 1, 3 })
				Rules.step(f, { u = a(1), foe = a(3) })
				expect(Rules.bodies(me, 1)).toEqual({ 0, 1, 2, 3 })
				local won = duel(law, "even", "old", 3000)
				expect(won > 0.55).toBe(true)
			end
		)

		it(
			"one monster does it all: whoever comes in stays in, five stars, and its power is there again and again",
			function()
				local law = Laws.ByCup[6]
				local function three()
					return Rules.side({
						{ line = "staticat", power = "bolt" },
						{ line = "inklet", power = "comet" },
						{ line = "budling", power = "lasso" },
					}, { act = 0 })
				end
				local me, foe = three(), three()
				local f = Rules.fight({ u = me }, foe, law)
				f.owner = "u"
				for index = 1, 3 do
					expect(Rules.may(me, index)).toBe(true)
				end
				Rules.step(
					f,
					{ u = { body = 1, off = 0, monster = 2 }, foe = { body = 0, off = 0, monster = 3 } }
				)
				expect(Rules.may(me, 2)).toBe(true)
				expect(Rules.may(me, 1) or Rules.may(me, 3)).toBe(false)
				-- A rope pulls in the same one, as a kitten: there is nobody else.
				Rules.step(f, { u = { body = 0, off = 0 }, foe = { body = 1, off = 0 } })
				Rules.step(
					f,
					{ u = { body = 1, off = 0 }, foe = { body = 2, off = 0, use = true, pull = 1 } }
				)
				expect(me.act).toBe(2)
				expect(Rules.bodies(me, 2)).toEqual({ 0 })
				local used = 0
				for beat = 1, 12 do
					if f.over then
						break
					end
					local ready = Rules.ready(me, 2)
					used += if ready then 1 else 0
					local mine, its = Rules.bodies(me, 2)[1], Rules.bodies(foe, 3)
					Rules.step(f, {
						u = { body = mine, off = 0, use = ready },
						foe = { body = its[beat % #its + 1], off = 0.5 },
					})
				end
				expect(used >= 2).toBe(true)
				expect(f.over ~= nil).toBe(true)
				expect(math.max(me.team[2].stars, foe.team[3].stars)).toBe(5)
				expect(me.team[1].stars + me.team[3].stars + foe.team[1].stars + foe.team[2].stars).toBe(0)
			end
		)

		it(
			"Big is used up: every body costs its lights, the hill all of them, and whoever comes in has a full collar",
			function()
				local law = Laws.ByCup[11]
				local me = Rules.side({ { line = "staticat" }, { line = "budling" } }, { act = 0, most = 3 })
				local foe = Rules.side({ { line = "staticat" } }, { act = 1, most = 3, need = 9 })
				local f = Rules.fight({ u = me }, foe, law)
				f.owner = "u"
				expect(Rules.bodies(me, 1)).toEqual({ 0, 1, 2, 3 })
				Rules.step(f, { u = { body = 2, off = 0, monster = 1 }, foe = { body = 3, off = 0 } })
				expect({ me.team[1].lights, foe.team[1].lights }).toEqual({ 5, 0 })
				expect(Rules.why(me, 1, 3)).toBe("lights")
				expect(Rules.bodies(me, 1)).toEqual({ 0, 1 }) -- no house twice
				expect(Rules.bodies(foe, 1)).toEqual({ 0 })
				Rules.step(f, { u = { body = 1, off = 0 }, foe = { body = 0, off = 0 } })
				Rules.step(f, { u = { body = 2, off = 0 }, foe = { body = 0, off = 0 } })
				expect(me.team[1].lights).toBe(1)
				expect(Rules.bodies(me, 1)).toEqual({ 0, 1 })
				expect(Rules.limit(me, 2)).toBe(3)
				-- Who plays well does not burn them all at once.
				local most = 0
				local rng = t.Package("Rng").new(5)
				for _ = 1, 400 do
					local view = {
						bodies = { 0, 1, 2, 3 },
						last = -1,
						mine = -1,
						most = 3,
						over = 3,
						beat = 1,
						law = law.id,
					}
					most += if Brains.pick("even", view, rng) == 3 then 1 else 0
				end
				expect(most < 12).toBe(true)
				-- A place nobody plays well has ever come to is played all the same.
				for last = -1, 3 do
					for its = -1, 3 do
						for own = 0, 3 do
							for over = 0, 3 do
								local view = {
									bodies = { 0 },
									last = last,
									mine = its,
									most = own,
									over = over,
									beat = 2,
									law = law.id,
								}
								expect(Brains.pick("even", view, rng)).toBe(0)
							end
						end
					end
				end
			end
		)

		it("powers only as duets: two of the team at once, and nobody who is alone", function()
			local law = Laws.ByCup[3]
			local function ring(first: string, second: string?)
				local list = { { line = "staticat", power = first } }
				if second then
					list[2] = { line = "budling", power = second, stars = 3 } -- it sits already, and plays along
				end
				local me = Rules.side(list, { act = 1 })
				local foe = Rules.side({ { line = "inklet" }, { line = "inklet" } }, { act = 1 })
				local f = Rules.fight({ u = me }, foe, law)
				f.owner = "u"
				Rules.step(f, { u = { body = 1, off = 0 }, foe = { body = 0, off = 0 } })
				Rules.step(f, { u = { body = 0, off = 0 }, foe = { body = 1, off = 0 } })
				return f, me, foe
			end
			local _, alone = ring("comet")
			expect((Rules.ready(alone, 1))).toBe(false)
			-- Comet and rope: two stars, and a kitten stands there.
			local f, me, foe = ring("comet", "lasso")
			expect((Rules.ready(me, 1))).toBe(true)
			expect(foe.team[1].stars).toBe(1)
			local told = Rules.step(f, { u = { body = 1, off = 0, use = true }, foe = { body = 0, off = 0 } })
			expect({ told.sides.u.power, told.sides.u.with }).toEqual({ "comet", "lasso" })
			expect(told.sides.u.gain).toBe(2)
			expect({ me.team[1].uses, me.team[2].uses, me.team[1].charge }).toEqual({ 1, 1, 0 })
			f, me, foe = ring("lasso", "bubble")
			told = Rules.step(f, { u = { body = 2, off = 0, use = true }, foe = { body = 3, off = 0 } })
			expect(told.sides.u.got).toBe(0) -- the bubble of the other one
			-- Each with each, also where one of them has nothing to do: nothing breaks.
			for one in Tricks.Powers do
				for other in Tricks.Powers do
					f, me, foe = ring(one, other)
					local ready, fits = Rules.ready(me, 1)
					if ready then
						told = Rules.step(f, {
							u = { body = fits[1], off = 0, use = true },
							foe = { body = Rules.bodies(foe, 1)[1], off = 0 },
						})
						expect(told.sides.u.with).toBe(other)
					end
				end
			end
		end)

		it(
			"whoever plays by the champion's table for a law wins what the solver says against one who plays as always",
			function()
				-- law, largest body, stars, the solver's word (design/wild/solver/laws.py)
				local rows = {
					{ "small", 3, 3, 68.1 },
					{ "jellies", 3, 3, 58.7 },
					{ "frost", 3, 3, 77.4 },
					{ "pairs", 2, 5, 61.9 },
					{ "pairs", 3, 5, 61.2 },
					{ "burn", 3, 3, 68.4 },
				}
				for _, row in rows do
					local id, most, need, says = table.unpack(row)
					local law, rng = Laws.ById[id], t.Package("Rng").new(7)
					local won, fights = 0, 2500
					for _ = 1, fights do
						local me = Rules.side(
							{ { stuff = law.stuff } },
							{ most = most, act = 1, need = need }
						)
						local foe = Rules.side(
							{ { stuff = law.stuff } },
							{ most = most, act = 1, need = need }
						)
						local f = Rules.fight({ u = me }, foe, law)
						f.owner = "u"
						local function pick(side, other, by: string?)
							local body = Brains.pick("even", {
								bodies = Rules.bodies(side, 1),
								last = side.last,
								most = Rules.limit(side, 1),
								over = Rules.limit(other, 1),
								beat = f.beat,
								mine = other.last,
								law = by,
							}, rng)
							return { body = body, off = rng:Next() }
						end
						while not f.over do
							Rules.step(f, { u = pick(me, foe, id), foe = pick(foe, me) })
						end
						won += if f.over == "us" then 1 elseif f.over == "both" then 0.5 else 0 -- both hit at once: a draw
					end
					local share = won / fights * 100
					if math.abs(share - says) > 3.5 then
						error(string.format("%s: %.1f of 100, the solver says %.1f", id, share, says))
					end
				end
			end
		)

		it("in a ring: the lights, the bodies and the stuff of its week", function()
			local function cup(law: number, own: any?)
				local m = Meadow.new({ weather = "thunder" })
				local p = m:Join(own, 1)
				m.Ring:Start({ p }, {
					key = "f_cup",
					line = "budling",
					stuff = "ink",
					size = 1,
					kind = "rival",
					brain = "even",
					cup = 3,
					law = law,
				})
				return m, p, m:Row(p), m:Row(p).sides["u" .. p.UserId]
			end
			local m, p, row, mine = cup(1)
			expect({ row.law, row.foe.max, mine.most, mine.may }).toEqual({ "small", 3, 3, 15 })
			m, p, row, mine = cup(2)
			expect({ row.law, mine.may }).toEqual({ "horseless", 13 })
			local said = m.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = 1 })
			expect(said.ok).toBe(false)
			m, p, row, mine = cup(3)
			expect({ row.law, mine.with }).toEqual({ "duets", 0 }) -- alone
			m, p, row, mine = cup(3, { { line = "staticat" }, { line = "budling" } })
			expect(mine.with).toBe(2) -- whose power would sound along
			m, p, row, mine = cup(11)
			expect({ mine.most, mine.team[1].lights, row.foe.team[1].lights }).toEqual({ 3, 8, 8 })
			-- A master whose monster has used up its lights sends in the next one.
			m = Meadow.new()
			p = m:Join({ { line = "staticat" }, { line = "budling" } }, 1)
			local other = { line = "budling", stuff = "ink", brain = "giantkitten" }
			m.Ring:Start({ p }, {
				key = "f_cup",
				line = "budling",
				stuff = "ink",
				size = 1,
				kind = "champion",
				brain = "giantkitten",
				hops = true,
				cup = 3,
				law = 11,
				team = { other, table.clone(other), table.clone(other) },
			})
			local fresh = false
			for _ = 1, 8 do
				row = m:Row(p)
				if not row or row.over then
					break
				end
				local first = row.foe.team[1]
				fresh = fresh or row.foe.act ~= 1 and first.lights == 0 and first.stars < row.foe.need - 1
				m.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = (row.beat + 1) % 2 })
				m:Next(p)
			end
			expect(fresh).toBe(true)
			m, p, row, mine = cup(12)
			expect({ row.law, row.foe.need, mine.most }).toEqual({ "pairs", 5, 2 })
			m, p, row = cup(4)
			expect(row.law).toBe("frost")
			m, p, row = cup(6)
			expect({ row.law, row.foe.need }).toEqual({ "alone", 5 })
			m, p, row, mine = cup(5)
			expect({ row.law, row.foe.stuff, mine.stuff, mine.team[1].stuff, mine.most }).toEqual({
				"jellies",
				"jelly",
				"jelly",
				"jelly",
				2,
			})
		end)
	end)

	describe("A ring under a weather", function()
		local function begin(weather: string, size: number, lights: number)
			local m = Meadow.new({ weather = weather })
			local p = m:Join(nil, lights)
			m.h:Call(p, "Ring.Challenge", { key = m:Wild({ size = size }) })
			return m, p
		end

		it("golden: hit once she has a light more, and it goes home when the fight is over", function()
			local BigRules = t.Content("Big")
			local m, p = begin("golden", 3, BigRules.cost(3) - 1) -- one light is missing for a hill
			local uid = "u" .. p.UserId
			expect(m:Row(p).law).toBe("golden")
			expect(m:Seen(p).sides[uid].most).toBe(2)
			local had = 0
			for _ = 1, 40 do
				local row = m:Seen(p)
				if not row or row.over then
					break
				end
				local mine = row.sides[uid]
				if row.foe.max == 3 then -- later its lights are hers, and she is as large without the sky
					expect(mine.most).toBe(if mine.stars > row.foe.stars then 3 else 2)
					had += if mine.most == 3 then 1 else 0
				end

				local size = if mine.stars == 0
					then m:Wrong(p)
					elseif mine.most == 3 and row.foe.body ~= 0 and mine.body ~= 3 then 3
					else m:Right(p)
				m.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = size })
				m:Next(p)
			end
			m.h:Advance(4)
			expect(m:Row(p)).toBeNil()
			expect(had > 0).toBe(true)
			expect(#m.used > 0).toBe(true)
			expect(m.used[1].coat).toBe("golden")
			local free = m.Big:Free(p) -- what the sky has lent has gone already
			m.Big:Shine(p, 0, "ring")
			expect(m.Big:Free(p)).toBe(free)
		end)

		it("shadow: nobody hears what the wild one becomes before the clash", function()
			local m, p = begin("shadow", 2, 6)
			expect(m:Row(p).hidden).toBe(true)
			for _ = 1, 4 do
				local row = m:Row(p)
				if not row or row.over then
					break
				end
				expect(row.foe.turn).toBe(0)
				expect(row.foe.yawns).toBe(false)
				m.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = row.beat % 2 + 1 })
				local beat = row.beat
				for _ = 1, 200 do
					m:Shoves()
					row = m:Row(p)
					if not row or row.over or row.beat > beat then
						break
					end
					expect(row.foe.turn).toBe(0)
					m.h:Advance(0.05)
				end
			end
		end)

		it("a fight of the story has none, and a clear sky neither", function()
			local m, p = begin("clear", 1, 4)
			expect(m:Row(p).law).toBe(false)
			m = Meadow.new({ weather = "thunder" })
			p = m:Join(nil, 1)
			m.Ring:Start(
				{ p },
				{ key = "first", line = "budling", stuff = "ink", size = 2, kind = "wild", brain = "first" }
			)
			expect(m:Row(p).law).toBe(false)
			expect(m:Row(p).hidden).toBe(false)
		end)

		it(
			"a rival with a brain of its own fights under the law its cup names, whatever the sky does",
			function()
				local m = Meadow.new({ weather = "thunder" })
				local p = m:Join(nil, 1)
				m.Ring:Start({ p }, {
					key = "f_cup",
					line = "budling",
					stuff = "ink",
					size = 2,
					kind = "rival",
					brain = "even",
					cup = 3,
					law = 7,
				})
				expect(m:Row(p).law).toBe("shadow")
				expect(m:Row(p).hidden).toBe(true)
			end
		)

		it("the page of the book hears when it was good for something", function()
			local m, p = begin("thunder", 3, 6)
			for _ = 1, 40 do
				local row = m:Seen(p)
				if not row or row.over or #m.used > 0 then
					break
				end
				local mine = row.sides["u" .. p.UserId]
				m.h:Invoke(p, "Ring.Answer", { fight = row.id, beat = row.beat, size = m:Right(p) })
				if mine.can > 0 then
					m.h:Invoke(p, "Ring.Power", { fight = row.id, beat = row.beat })
				end
				m:Next(p)
			end
			expect(#m.used > 0).toBe(true)
			expect(m.used[1].coat).toBe("thunder")
			expect(m.used[1].player).toBe(p)
		end)
	end)
end
