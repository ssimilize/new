-- Postcards, server: a stamp for each world that is open, once; the laziest cheat asks for all nine.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local ALL = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "milestones", "postcards" }
	local function world()
		local h = t.TestKernel.new({ systems = ALL })
		return h, h:Join()
	end

	describe("Postcards server", function()
		it("the first picture on a paper gives its stamp, the second one nothing new", function()
			local h, p = world()
			local heard = {}
			h.kernel.Bus:Subscribe("Postcards.Taken", function(_, detail)
				table.insert(heard, detail)
			end)
			expect(h:Call(p, "Postcards.Taken", { place = 1 }).new).toBe(true)
			h:Advance(2)
			expect(h:Call(p, "Postcards.Taken", { place = 1 }).new).toBe(false)
			expect(heard).toEqual({ { place = 1, places = 1 }, { place = 1, places = 1 } })
			expect(h:System("Postcards"):Stamps(p)).toEqual({ 1 })
			expect(h:Section(p, "Postcards").taken).toBe(2)
			p = h:Rejoin(p, 60)
			expect(h:System("Postcards"):Stamps(p)).toEqual({ 1 })
		end)

		it("a cheat who asks for all nine gets the open ones", function()
			local h, p = world()
			h:Section(p, "Worlds").open = 3
			for place = 1, 9 do
				h:Invoke(p, "Postcards.Taken", { place = place })
				h:Advance(2)
			end
			expect(h:System("Postcards"):Stamps(p)).toEqual({ 1, 2, 3 })
			for _, wrong in
				{
					{ place = 0 },
					{ place = 10 },
					{ place = 1.5 },
					{ place = "1" },
					{},
					{ place = 1, open = 9 },
				}
			do
				local answer = h:Invoke(p, "Postcards.Taken", wrong)
				expect(answer.ok == true and answer.data.new == true).toBe(false)
				h:Advance(2)
			end
			expect(h:System("Postcards"):Stamps(p)).toEqual({ 1, 2, 3 })
		end)

		it("asking a hundred times a second is refused", function()
			local h, p = world()
			local refused = 0
			for _ = 1, 100 do
				refused += if h:Invoke(p, "Postcards.Taken", { place = 1 }).ok then 0 else 1
			end
			expect(refused > 90).toBe(true)
		end)

		it("the shelf gets its medal for the first stamp", function()
			local h, p = world()
			h:Call(p, "Postcards.Taken", { place = 1 })
			h:Advance(2)
			expect(h:Section(p, "Milestones").got.photos).toBe(1)
		end)
	end)
end
