-- A weather is a law in the ring under it (design/wild/NUMBERS.md 21.2).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Ring", "Rules")
	local Laws = t.Shared("Ring", "Laws")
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
		it("each is a weather one can make, and a cup's rule is named once", function()
			local seen = {}
			for _, law in Laws.List do
				expect(Skies.ByCoat[law.coat] ~= nil).toBe(true)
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
