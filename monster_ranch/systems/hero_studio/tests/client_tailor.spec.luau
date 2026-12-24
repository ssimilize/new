-- HeroStudio in the open world: the fitting, and no picture says the name of the account.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Look = t.Shared("HeroStudio", "Look")
	local Rows = t.Shared("HeroStudio", "Rows")
	local start, FRAME = require("./lib/Wild")(t), 1 / 15

	describe("HeroStudio client in the open world", function()
		it("the tailor pins it on for nothing and sews it for the stuff of his land", function()
			-- where she stands: in Toon Meadows
			local w = start({
				known = true,
				stubs = {
					Mount = {
						Where = function()
							return { land = "toon", x = 0, y = 0, z = 0 }
						end,
					},
				},
			})
			local bag = w.h:System("Bag")
			local row = Rows.From["tailor/toon"][1]
			w.own:Tailor("toon")
			w.c:Advance(1, FRAME)
			local name = "Piece_" .. row.slot .. "_" .. row.id
			w.click(name, 1)
			w.click("Sew", 0.5) -- without any: he shakes his head
			expect(w.h:System("HeroStudio"):Has(w.p, row.path)).toBe(false)
			bag:Add(w.p, "stuff", "ink", row.way.n + 5, "test")
			w.c:Advance(0.5, FRAME)
			w.click("Sew", 4)
			expect(w.h:System("HeroStudio"):Has(w.p, row.path)).toBe(true)
			expect(bag:Count(w.p, "stuff", "ink")).toBe(5)
			expect(Look.read(w.h:System("HeroStudio"):Code(w.p)).wear[row.slot]).toBe(row.id)
			expect(w.find(name)).toBeNil() -- the next one of the set hangs there
			w.click("Close", 1)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("neither the picture nor the show says the name of the account", function()
			local w = start({ known = true })
			w.own:Open("outfit")
			w.c:Advance(1, FRAME)
			w.click("Shoot", 1)
			for _, frame in { "instant", "cover", "card" } do
				w.click("Tray_frame", 0.3)
				if not w.find("Frame_" .. frame) then
					w.click("Tray_frame", 0.3)
				end
				w.click("Frame_" .. frame, 0.5)
				for _, one in w.c.playerGui:GetDescendants() do
					if one:IsA("TextLabel") then
						for _, name in { w.p.Name, w.p.DisplayName } do
							expect(name ~= "" and string.find(one.Text, name, 1, true) ~= nil).toBe(false)
						end
					end
				end
			end
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)
	end)
end
