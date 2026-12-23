-- Milestones, rules: the book is whole, steps go up, metals and cups are fair, codes are read kindly.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Medals, Rules = t.Shared("Milestones", "Medals"), t.Shared("Milestones", "Rules")
	local Text, Kit = t.Shared("Milestones", "Text"), t.Shared("Milestones", "Kit")

	describe("Milestones rules", function()
		it("about ninety medals in nine families, each with words in three languages and a cup", function()
			expect(#Medals.List).toBe(9)
			expect(Medals.Count >= 80 and Medals.Count <= 100).toBe(true)
			for _, family in Medals.List do
				expect(Kit["toon/mile_cup_" .. family.id] ~= nil).toBe(true)
				for _, text in { family.text, family.ladders[1].text } do
					expect(Text.es[text] ~= nil and Text.pt[text] ~= nil).toBe(true)
				end
				for _, ladder in family.ladders do
					expect(Text.es[ladder.text] ~= nil and Text.pt[ladder.text] ~= nil).toBe(true)
					for index = 2, #ladder.steps do
						expect(ladder.steps[index] > ladder.steps[index - 1]).toBe(true)
					end
				end
			end
			for _, stat in Medals.FIRSTS do
				expect(Medals.ByStat[stat] ~= nil).toBe(true)
			end
		end)

		it("a step is reached at its number, not before", function()
			expect(Rules.reached("kg", 99.9)).toBe(0)
			expect(Rules.reached("kg", 100)).toBe(1)
			expect(Rules.reached("kg", 1e30)).toBe(8)
			expect(Rules.reached("lines", 0)).toBe(0)
		end)

		it("metals go from bronze to a star, a cup from the first medal to the last", function()
			expect({ Rules.metal(1, 1), Rules.metal(2, 1), Rules.metal(2, 2) }).toEqual({ 3, 1, 3 })
			expect({ Rules.metal(8, 1), Rules.metal(8, 8) }).toEqual({ 1, 4 })
			expect({
				Rules.cup(0, 10),
				Rules.cup(1, 10),
				Rules.cup(4, 10),
				Rules.cup(7, 10),
				Rules.cup(10, 10),
			}).toEqual({
				0,
				1,
				2,
				3,
				4,
			})
			local all = {}
			for stat, ladder in Medals.ByStat do
				all[stat] = #ladder.steps
			end
			expect(Rules.cups(all)).toBe("444444444")
			expect(Rules.count(all)).toBe(Medals.Count)
			expect(Rules.cups({})).toBe("000000000")
		end)

		it("a code may be typed with spaces and small letters", function()
			expect(Rules.code(" big-mama ")).toBe("BIGMAMA")
			expect(Rules.code("")).toBeNil()
			expect(Rules.code("!!")).toBeNil()
			expect(Rules.code(string.rep("a", 40))).toBeNil()
		end)
	end)
end
