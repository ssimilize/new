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
		it("becomes one body smaller after two stars, and rests as a kitten after two more", function()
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
			Rules.step(fight, { u = a(1), foe = a(0) })
			result = Rules.step(fight, { u = a(0, 0.1), foe = a(0, 0.5) })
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

		it("is never shaken out of its last body in the beat that brought it there", function()
			local foe = wild(1)
			local sides, go = {}, { foe = a(1) }
			for i = 1, 4 do
				sides["u" .. i], go["u" .. i] = own(), a(2)
			end
			local result = Rules.step(Rules.fight(sides, foe), go)
			expect(result.over).toBeNil()
			expect(foe.most).toBe(0)
			expect(foe.team[1].stars).toBe(1)
		end)

		it("with ink fights on for one beat, but only as a kitten", function()
			local foe = wild(1, "ink")
			local fight = Rules.fight({ u = own() }, foe)
			Rules.step(fight, { u = a(2), foe = a(1) })
			expect(Rules.step(fight, { u = a(1), foe = a(0) }).shaken).toBe(1)
			Rules.step(fight, { u = a(0, 0.1), foe = a(0, 0.9) })
			expect(Rules.step(fight, { u = a(1), foe = a(0) }).over).toBeNil()
			expect(Rules.step(fight, { u = a(2), foe = a(0) }).over).toBe("us")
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
