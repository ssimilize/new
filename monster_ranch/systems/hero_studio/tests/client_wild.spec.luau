-- HeroStudio in the open world: who one is, what one lacks, and the dances in the tray.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Look = t.Shared("HeroStudio", "Look")
	local Rows = t.Shared("HeroStudio", "Rows")
	local start, FRAME = require("./lib/Wild")(t), 1 / 15

	describe("HeroStudio client in the open world", function()
		it("four questions, only touch, and she is who was chosen", function()
			local w = start()
			expect(w.own:New()).toBe(true)
			local done = false
			w.own:First(function()
				done = true
			end)
			w.c:Advance(1, FRAME)
			local began = w.c.world.now
			for _, n in { 2, 1, 3, 2 } do
				w.click("Pick_" .. n, 1.3)
			end
			w.click("Done", 1.4)
			expect(done).toBe(true)
			expect(w.own:New()).toBe(false)
			expect(Look.read(w.h:System("HeroStudio"):Code(w.p)) ~= nil).toBe(true)
			expect(began == nil or w.c.world.now - began < 90).toBe(true)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("what is not hers yet says where it is, and the shop sells for stars", function()
			local w = start({ known = true })
			w.own:Open("outfit")
			w.c:Advance(1, FRAME)
			local piece = Rows.From.shop[1]
			w.c.world:Run(function()
				w.own.State:Put(Rows.From["tailor/toon"][1].path)
			end)
			w.c:Advance(1, FRAME)
			expect(w.find("Borrowed") ~= nil).toBe(true)
			w.h:System("Bag"):Add(w.p, "star", "all", 100000, "test")
			w.c.world:Run(function()
				w.own.State:Put(piece.path)
				w.own:Buy(piece.path)
			end)
			w.c:Advance(1, FRAME)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("her dances lie in the tray between the thumbs, only while they are asked for", function()
			local w = start({ known = true, clients = { "bag", "hud", "hero", "hero_studio" } })
			local Hud = w.c.kernel:Get("Hud")
			for _ = 1, 60 do
				local mine = w.c.kernel:Get("Hero"):Mine()
				if mine and mine:Ready() then
					break
				end
				w.c:Advance(0.2, FRAME)
			end
			expect(Hud:Find("tray")).toBeNil()
			w.c.world:Run(function()
				-- As on a monster: the tray must not mind that she does not stand.
				local mine = w.c.kernel:Get("Hero"):Of()
				mine.Standing = function()
					return false
				end
				w.own.Moves:Toggle()
			end)
			w.c:Advance(0.6, FRAME)
			local tray = Hud:Find("tray")
			expect(tray ~= nil).toBe(true)
			expect(tray.Size.X.Offset <= 190).toBe(true)
			local dance
			for _, row in Rows.Slot.dance do
				if row.way.kind == "start" then
					dance = dance or row
				end
			end
			w.click("Move_dance_" .. dance.id, 0.6)
			expect(w.c.kernel:Get("Hero"):Of():Dancing()).toBe(dance.id)
			w.c.world:Run(function()
				w.own.Moves:Toggle()
			end)
			w.c:Advance(0.5, FRAME)
			expect(Hud:Find("tray")).toBeNil()
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)
	end)
end
