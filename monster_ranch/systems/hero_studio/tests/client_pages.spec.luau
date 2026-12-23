-- HeroStudio, client: everything can be tapped, and somebody who leaves in the middle.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rows = t.Shared("HeroStudio", "Rows")
	local start, FRAME = require("./lib/Client")(t), 1 / 15

	describe("HeroStudio client, all of it", function()
		it("every page, every slot, every piece can be tapped", function()
			local w = start()
			w.own:Open()
			w.c:Advance(0.6, FRAME)
			for _, page in t.Shared("HeroStudio", "Slots").PAGES do
				w.click("Page_" .. page.id, 0.3)
				for _, slot in page.slots do
					if #Rows.Slot[slot] > 0 then
						w.click("Slot_" .. slot, 0.2)
						for _, row in Rows.Slot[slot] do
							local cell = w.find("Piece_" .. slot .. "_" .. row.id)
							if cell then
								w.c:Click(cell)
								w.c:Advance(0.2, FRAME)
							end
						end
					end
				end
			end
			w.c:Advance(1, FRAME)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("somebody who leaves in the middle comes home as they were", function()
			local w = start()
			local code = w.h:System("HeroStudio"):Code(w.p)
			w.own:Open("sets")
			w.c:Advance(0.6, FRAME)
			w.click("Set_stormstar", 0.6)
			w.h:Leave(w.p)
			local p = w.h:Rejoin(w.p, 5)
			expect(w.h:System("HeroStudio"):Code(p)).toBe(code)
		end)
	end)
end
