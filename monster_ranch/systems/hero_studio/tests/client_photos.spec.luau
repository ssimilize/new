-- HeroStudio, client: every photo on the lines is taken, whatever piece it is.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local start = require("./lib/Client")(t)

	describe("HeroStudio client, photos", function()
		it("the hair page: one photo after the other, none stays empty", function()
			local w = start()
			local Portrait = w.c:require(w.own.Portrait)
			Portrait.Budget = 5
			w.own:Open("hair")
			for _ = 1, 40 do
				w.c:Advance(0.2, 1 / 15)
				if Portrait.waiting() == 0 then
					break
				end
			end
			expect(Portrait.waiting()).toBe(0)
			local empty, full = 0, 0
			for _, thing in w.find("Line"):GetDescendants() do
				if thing:IsA("ViewportFrame") then
					empty += if thing.CurrentCamera then 0 else 1
					full += if thing.CurrentCamera then 1 else 0
				end
			end
			expect(empty).toBe(0)
			expect(full > 0).toBe(true)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it(
			"a head in the shade until the picture is there; the last forty are kept, and she is always dressed",
			function()
				local w = start()
				local Portrait = w.c:require(w.own.Portrait)
				local Look, Slots = t.Shared("HeroStudio", "Look"), t.Shared("HeroStudio", "Slots")
				-- As long as nobody draws, every card shows a head in the shade.
				local into, calls = Portrait.into, {}
				Portrait.into = function(...)
					table.insert(calls, { ... })
				end
				Portrait.KEEP, Portrait.Budget = 3, 5
				w.own:Open("hair")
				w.c:Advance(1.2, 1 / 15)
				local cards, shades = 0, 0
				for _, thing in w.find("Line"):GetDescendants() do
					if thing.Name == "Shadow" then
						shades += 1
						for _, round in thing:GetChildren() do -- inside by itself: a card that swings cuts nothing off
							local low = round.AbsolutePosition.Y + round.AbsoluteSize.Y
							expect(low <= thing.AbsolutePosition.Y + thing.AbsoluteSize.Y).toBe(true)
						end
					end
					cards += if thing.Name == "Picture" then 1 else 0
				end
				expect(cards > 0 and shades == cards).toBe(true)
				expect(#calls).toBe(cards) -- asked once each, however the screen comes in
				Portrait.into = into
				for _, call in calls do
					into(table.unpack(call))
				end
				for _ = 1, 40 do
					w.c:Advance(0.2, 1 / 15)
					if Portrait.waiting() == 0 then
						break
					end
				end
				expect(w.find("Line"):FindFirstChild("Shadow", true) == nil).toBe(true)
				expect(Portrait.kept() <= 3).toBe(true)
				for _, slot in Slots.LIST do
					local row = t.Shared("HeroStudio", "Rows").Slot[slot.id][1]
					if row and slot.kind ~= "fx" then
						local wears = Look.read(Portrait.key(Look.first(1), row.path)).wear
						expect(wears.top ~= nil and wears.bottom ~= nil).toBe(true)
					end
				end
			end
		)

		it("the pictures of the next question are there when she has answered", function()
			local w = start()
			local Portrait = w.c:require(w.own.Portrait)
			Portrait.Budget = 5
			w.own:First()
			for _ = 1, 60 do
				w.c:Advance(0.2, 1 / 15)
				if Portrait.waiting() == 0 then
					break
				end
			end
			expect(Portrait.kept()).toBe(9) -- three, and for each of them two more heads of hair: the first is the one she has
			w.click("Pick_2", 1.2)
			expect(w.find("Cards"):FindFirstChild("Shadow", true) == nil).toBe(true)
		end)
	end)
end
