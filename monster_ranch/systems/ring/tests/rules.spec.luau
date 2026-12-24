-- What the solver does not know of: the wild one that shrinks, several against one, a shrinking one with ink, the habits.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Brains = t.Shared("Ring", "Rules"), t.Shared("Ring", "Brains")
	local Rng = t.Package("Rng")

	local function wild(size: number, stuff: string?)
		return Rules.side(
			{ { id = "it", stuff = stuff } },
			{ most = size, need = Rules.SHAKE, shrinks = true, act = 1 }
		)
	end
	local function own(power: string?, stuff: string?)
		return Rules.side({ { id = "m", power = power, stuff = stuff } }, { act = 1 })
	end
	local function a(body: number, off: number?, use: boolean?)
		return { body = body, off = off or 0.1, use = use }
	end

	describe("A wild one", function()
		it("becomes one body smaller after two stars, and rests as a kitten after one more", function()
			local foe, me = wild(1), own()
			local fight = Rules.fight({ u = me }, foe)
			expect(Rules.step(fight, { u = a(2), foe = a(1) }).shaken).toBe(0)
			local result = Rules.step(fight, { u = a(1), foe = a(0) })
			expect(result.shaken).toBe(1)
			expect(foe.most).toBe(0)
			expect(foe.team[1].stars).toBe(0)
			expect(fight.over).toBeNil()
			Rules.step(fight, { u = a(2, 0.1), foe = a(0) }) -- a kitten beats a house
			expect(me.team[1].stars).toBe(1)
			expect(foe.need).toBe(1)
			result = Rules.step(fight, { u = a(1), foe = a(0) })
			expect(result.over).toBe("us")
		end)

		it(
			"loses to friends together: two right answers are two stars, a third counts for the next body",
			function()
				local foe = wild(2)
				local fight = Rules.fight({ a = own(), b = own(), c = own() }, foe)
				local result = Rules.step(fight, { a = a(0), b = a(0), c = a(3), foe = a(2) })
				expect(result.shaken).toBe(1)
				expect(foe.most).toBe(1)
				expect(foe.team[1].stars).toBe(1)
				expect(result.lost).toBe(3)
			end
		)

		it("friends bring it down to its last star, the pop is the owner's", function()
			local foe = wild(2)
			local fight = Rules.fight({ a = own(), b = own(), c = own() }, foe)
			fight.owner = "a"
			-- a loses, both others are right: two stars would be a pop
			local result = Rules.step(fight, { a = a(1), b = a(0), c = a(3), foe = a(2) })
			expect(result.shaken).toBe(0)
			expect(result.lost).toBe(1)
			expect(result.sides.b.gain + result.sides.c.gain).toBe(1)
			expect(foe.team[1].stars).toBe(1)
			result = Rules.step(fight, { a = a(0), b = a(1), c = a(1), foe = a(2) })
			expect(result.shaken).toBe(1) -- hers
			expect(result.lost).toBe(1)
			expect(foe.most).toBe(1)
		end)

		it("is never shaken out of its last body in the beat that brought it there", function()
			local foe = wild(1)
			local sides, go = {}, { foe = a(1) }
			for i = 1, 4 do
				sides["u" .. i], go["u" .. i] = own(), a(2)
			end
			local result = Rules.step(Rules.fight(sides, foe), go)
			expect(result.over).toBeNil()
			expect(foe.most).toBe(0)
			expect(foe.team[1].stars).toBe(0)
		end)

		it("with ink fights on for one beat, but only as a kitten", function()
			local foe = wild(1, "ink")
			local fight = Rules.fight({ u = own() }, foe)
			Rules.step(fight, { u = a(2), foe = a(1) })
			expect(Rules.step(fight, { u = a(1), foe = a(0) }).shaken).toBe(1)
			expect(Rules.step(fight, { u = a(0, 0.1), foe = a(0, 0.9) }).over).toBeNil()
			expect(Rules.step(fight, { u = a(2), foe = a(0) }).over).toBe("us")
		end)
	end)

	describe("A power in the wild", function()
		it("is ready after two beats, and its hit counts one star more", function()
			local me = Rules.side({ { id = "m", power = "slam" } }, { act = 1, load = Rules.WILD })
			local foe = Rules.side({ { id = "it" } }, { most = 3, need = Rules.OLD, shrinks = true, act = 1 })
			local fight = Rules.fight({ u = me }, foe)
			Rules.step(fight, { u = a(0), foe = a(1) })
			expect((Rules.ready(me, 1))).toBe(false)
			Rules.step(fight, { u = a(1), foe = a(2) })
			expect((Rules.ready(me, 1))).toBe(true)
			expect(foe.team[1].stars).toBe(0)
			local result = Rules.step(fight, { u = a(3, 0.1, true), foe = a(2) })
			expect(result.lost).toBe(2)
			expect(me.team[1].charge).toBe(0)
		end)

		it("against people it takes three, and a hit is one star", function()
			local me, foe = own("slam"), own()
			local fight = Rules.fight({ u = me }, foe)
			Rules.step(fight, { u = a(0), foe = a(1) })
			Rules.step(fight, { u = a(1), foe = a(2) })
			expect((Rules.ready(me, 1))).toBe(false)
			me.team[1].stars, me.team[1].charge = 0, 3
			expect(Rules.step(fight, { u = a(3, 0.1, true), foe = a(2) }).lost).toBe(1)
		end)

		it("one that bounces off foil wins nothing more", function()
			local me = Rules.side({ { id = "m", power = "slam" } }, { act = 1, load = Rules.WILD })
			me.team[1].charge = 2
			local foe = wild(2, "foil")
			local fight = Rules.fight({ u = me }, foe)
			expect(Rules.step(fight, { u = a(3, 0.1, true), foe = a(2) }).lost).toBe(1)
		end)

		it("an old hill that has become a kitten needs one star, however many it was before", function()
			local foe = Rules.side({ { id = "it" } }, { most = 1, need = Rules.OLD, shrinks = true, act = 1 })
			foe.team[1].stars = 2
			local fight = Rules.fight({ u = own() }, foe)
			expect(Rules.step(fight, { u = a(2), foe = a(1) }).shaken).toBe(1)
			expect(foe.need).toBe(1)
		end)
	end)

	describe("Nobody has tapped", function()
		it("it stays as it is, unless a power does not let it", function()
			local me = own()
			expect(Rules.stay(me, 1, 2)).toBe(2) -- it has fought in no body yet: the one it came in
			me.last = 3
			expect(Rules.stay(me, 1)).toBe(3)
			me.small = 1
			expect(Rules.stay(me, 1)).toBe(1)
			me.small, me.most = 0, 2
			expect(Rules.stay(me, 1)).toBe(2)
			me.mask = 8 -- held where it is, and the lights for that are gone
			expect(Rules.stay(me, 1)).toBe(0)
		end)
	end)

	describe("A habit", function()
		it("is what somebody has done after what, and is played as she plays", function()
			local habit = table.create(68, 0)
			for _ = 1, 200 do
				Brains.learn(habit, 0, 2, 3) -- after a kitten that has tickled a house she makes a hill
				Brains.learn(habit, -1, -1, 1)
			end
			for _, n in habit do
				expect(n <= 64).toBe(true)
			end
			local rng, hills, horses = Rng.new(4), 0, 0
			for _ = 1, 200 do
				local view = { bodies = { 1, 2, 3 }, last = 0, mine = 2, most = 3, beat = 2, habit = habit }
				hills += if Brains.pick("herself", view, rng) == 3 then 1 else 0
				view.last, view.mine, view.bodies = -1, -1, { 0, 1, 2, 3 }
				horses += if Brains.pick("herself", view, rng) == 1 then 1 else 0
			end
			expect(hills > 180 and horses > 180).toBe(true)
		end)
	end)

	describe("Both at once", function()
		it("gives the tap to the one with more stars", function()
			local me, foe = own(), own()
			me.team[1].stars = 1
			local fight = Rules.fight({ u = me }, foe)
			expect(Rules.step(fight, { u = a(1, 0.31), foe = a(1, 0.3) }).sides.u.won).toBe(1)
		end)

		it("is a draw when the last two sit down in the same beat", function()
			local me, foe = own(nil, "ink"), own()
			me.team[1].stars, foe.team[1].stars = 2, 2
			local fight = Rules.fight({ u = me }, foe)
			expect(Rules.step(fight, { u = a(1), foe = a(2) }).over).toBeNil() -- ink has not noticed yet
			expect(Rules.step(fight, { u = a(2), foe = a(1) }).over).toBe("both")
		end)
	end)

	describe("A comet", function()
		it("leaves its second star for the next one of the team", function()
			local me = own("comet")
			local foe = Rules.side({ { id = "x" }, { id = "y" } }, { act = 1 })
			foe.team[1].stars, me.team[1].charge = 2, 3
			local fight = Rules.fight({ u = me }, foe)
			local result = Rules.step(fight, { u = a(3, 0.1, true), foe = a(2) })
			expect(result.rests.foe).toBe(1)
			expect(foe.spill).toBe(true)
			Rules.step(fight, { u = a(0), foe = { body = 3, off = 0.5, monster = 2 } })
			expect(foe.team[2].stars).toBe(2) -- the one that was left over, and the tickle
			expect(foe.spill).toBe(false)
		end)
	end)

	-- How often a habit is beaten by somebody who knows it. The better of the two bodies that beat it, every beat.
	describe("The habits", function()
		local function plays(name: string, fights: number, me: (any, any, any) -> number): (number, number)
			local rng = Rng.new(7)
			local won, beats = 0, 0
			for _ = 1, fights do
				local foe, mine = Rules.side({ { id = "x" } }, { act = 1 }), own()
				local fight = Rules.fight({ u = mine }, foe)
				local view = { beat = 0, hit = false, up = false }
				while not fight.over and fight.beat < 60 do
					view.beat += 1
					view.bodies, view.last, view.most, view.mine =
						Rules.bodies(foe, 1), foe.last, 3, mine.last
					local body = Brains.pick(name, view, rng)
					local before = foe.last
					local result = Rules.step(fight, {
						u = a(me(mine, view, rng), rng:Next()),
						foe = a(body, rng:Next()),
					})
					view.hit, view.up = result.lost > 0, body > before
					beats += 1
				end
				won += if fight.over == "us" then 1 else 0
			end
			return won / fights, beats / fights
		end

		it(
			"a champion is not to be guessed: whoever plays one plan against it wins no more than half",
			function()
				local plans = {
					random = function(mine, _, rng)
						local list = Rules.bodies(mine, 1)
						return list[rng:Int(1, #list)]
					end,
					bighead = function(mine)
						local list = Rules.bodies(mine, 1)
						return list[#list]
					end,
					small = function(mine)
						return Rules.bodies(mine, 1)[1]
					end,
					answers = function(mine, view)
						local list = Rules.bodies(mine, 1)
						for _, body in list do
							if view.last >= 0 and Rules.clash(body, view.last) > 0 then
								return body
							end
						end
						return list[1]
					end,
				}
				for name, plan in plans do
					local share = plays("even", 2500, plan)
					if share > 0.53 then
						error(
							string.format(
								"%s wins %.0f %% of the fights against a champion",
								name,
								share * 100
							)
						)
					end
				end
			end
		)

		it("ten thousand fights of champions among each other are even", function()
			local share, beats = plays("even", 10000, function(mine, view, rng)
				return Brains.pick("even", {
					bodies = Rules.bodies(mine, 1),
					last = mine.last,
					most = 3,
					beat = view.beat,
					mine = view.last,
				}, rng)
			end)
			expect(math.abs(share - 0.5) < 0.02).toBe(true)
			expect(beats > 4 and beats < 9).toBe(true)
		end)
	end)
end
